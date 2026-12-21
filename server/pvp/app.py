"""PVP account & arena API. Configure host/port/TLS via OLYMPUS_PVP_* environment variables."""
import collections
import hashlib
import hmac
import json
import os
import secrets
import sqlite3
import ssl
import threading
import time
import arena
from contextlib import closing
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

DB = os.environ.get("OLYMPUS_PVP_DB", os.path.join(os.path.dirname(__file__), "pvp_dev.sqlite3"))
DEFAULT_HOST = os.environ.get("OLYMPUS_PVP_HOST", "127.0.0.1")
DEFAULT_PORT = int(os.environ.get("OLYMPUS_PVP_PORT", os.environ.get("PORT", "8765")))
SESSION_TTL = max(300, int(os.environ.get("OLYMPUS_PVP_SESSION_TTL", "86400")))
CORS_ORIGIN = os.environ.get("OLYMPUS_PVP_CORS_ORIGIN", "")
TRUST_PROXY = os.environ.get("OLYMPUS_PVP_TRUST_PROXY", "0") == "1"
RATE_LIMIT_MAX = max(1, int(os.environ.get("OLYMPUS_PVP_AUTH_RATE_LIMIT", "20")))
RATE_LIMIT_WINDOW = max(10, int(os.environ.get("OLYMPUS_PVP_AUTH_RATE_WINDOW", "60")))
ADMIN_TOKEN = os.environ.get("OLYMPUS_PVP_ADMIN_TOKEN", "")

_rate_lock = threading.Lock()
_rate_buckets = collections.defaultdict(collections.deque)


def _allow_auth_request(client_ip):
    now = time.monotonic()
    with _rate_lock:
        bucket = _rate_buckets[client_ip]
        while bucket and now - bucket[0] > RATE_LIMIT_WINDOW:
            bucket.popleft()
        if len(bucket) >= RATE_LIMIT_MAX:
            return False
        bucket.append(now)
        return True


def connect():
    db = sqlite3.connect(DB, timeout=10)
    db.row_factory = sqlite3.Row
    db.execute("CREATE TABLE IF NOT EXISTS accounts (name TEXT PRIMARY KEY COLLATE NOCASE, salt BLOB NOT NULL, password BLOB NOT NULL)")
    db.execute("CREATE TABLE IF NOT EXISTS sessions (token_hash BLOB PRIMARY KEY, name TEXT NOT NULL, expires INTEGER NOT NULL)")
    db.execute("CREATE TABLE IF NOT EXISTS player_stats (name TEXT PRIMARY KEY COLLATE NOCASE, rating INTEGER NOT NULL DEFAULT 1000, wins INTEGER NOT NULL DEFAULT 0, losses INTEGER NOT NULL DEFAULT 0)")
    db.execute("CREATE TABLE IF NOT EXISTS presence (name TEXT PRIMARY KEY COLLATE NOCASE, last_seen INTEGER NOT NULL)")
    return db


def digest(password, salt):
    return hashlib.scrypt(password.encode(), salt=salt, n=16384, r=8, p=1)


class Handler(BaseHTTPRequestHandler):
    timeout = 10

    def session_hash(self):
        auth = self.headers.get("Authorization", "")
        token = auth[7:] if auth.startswith("Bearer ") else ""
        return hashlib.sha256(token.encode()).digest()

    def client_ip(self):
        if TRUST_PROXY:
            forwarded = self.headers.get("X-Forwarded-For", "").split(",")[0].strip()
            if forwarded:
                return forwarded
        return self.client_address[0] if self.client_address else "unknown"

    def respond(self, status, data):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        if CORS_ORIGIN:
            self.send_header("Access-Control-Allow-Origin", CORS_ORIGIN)
            self.send_header("Access-Control-Allow-Headers", "Authorization, Content-Type")
            self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.respond(204 if CORS_ORIGIN else 404, {})

    def do_POST(self):
        if self.path in ("/admin/validators", "/admin/disputes/resolve"):
            if not ADMIN_TOKEN:
                return self.respond(403, {"error": "admin_disabled"})
            auth = self.headers.get("Authorization", "")
            provided = auth[7:] if auth.startswith("Bearer ") else ""
            if not hmac.compare_digest(provided, ADMIN_TOKEN):
                return self.respond(401, {"error": "unauthorized"})
            try:
                length = int(self.headers.get("Content-Length", "0"))
                if not 0 < length <= 4096:
                    raise ValueError()
                data = json.loads(self.rfile.read(length))
                if not isinstance(data, dict):
                    raise ValueError()
                with closing(connect()) as db, db:
                    db.execute("BEGIN IMMEDIATE")
                    if self.path == "/admin/validators":
                        arena.register_validator(db, data.get("id"), data.get("pubkey"))
                        return self.respond(200, {"ok": True, "id": data.get("id")})
                    result = arena.resolve_dispute(
                        db, data.get("match_id"), data.get("validator_id"),
                        data.get("outcome"), data.get("signature"),
                    )
                    return self.respond(200, result)
            except ValueError:
                return self.respond(400, {"error": "invalid_request"})
            except arena.Refused as error:
                return self.respond(409, {"error": str(error)})
        if self.path == "/arena":
            try:
                length = int(self.headers.get("Content-Length", "0"))
                if not 0 < length <= 4096:
                    raise ValueError()
                data = json.loads(self.rfile.read(length))
                if not isinstance(data, dict) or not isinstance(data.get("id", ""), str):
                    raise ValueError()
                with closing(connect()) as db, db:
                    db.execute("BEGIN IMMEDIATE")
                    row = db.execute("SELECT name FROM sessions WHERE token_hash=? AND expires>?",
                                     (self.session_hash(), int(time.time()))).fetchone()
                    if not row:
                        return self.respond(401, {"error": "unauthorized"})
                    state = arena.command(db, row[0], data)
            except ValueError:
                return self.respond(400, {"error": "invalid_request"})
            except arena.Refused as error:
                return self.respond(409, {"error": str(error)})
            return self.respond(200, state)
        if self.path == "/heartbeat":
            auth = self.headers.get("Authorization", "")
            token = auth[7:] if auth.startswith("Bearer ") else ""
            now = int(time.time())
            with closing(connect()) as db, db:
                row = db.execute("SELECT name FROM sessions WHERE token_hash = ? AND expires > ?", (hashlib.sha256(token.encode()).digest(), now)).fetchone()
                if row:
                    db.execute("INSERT INTO presence VALUES (?, ?) ON CONFLICT(name) DO UPDATE SET last_seen = excluded.last_seen", (row[0], now))
            return self.respond(200, {"ok": True}) if row else self.respond(401, {"error": "unauthorized"})
        if self.path == "/logout":
            auth = self.headers.get("Authorization", "")
            token = auth[7:] if auth.startswith("Bearer ") else ""
            with closing(connect()) as db, db:
                row = db.execute("SELECT name FROM sessions WHERE token_hash = ? AND expires > ?", (hashlib.sha256(token.encode()).digest(), int(time.time()))).fetchone()
                deleted = db.execute("DELETE FROM sessions WHERE token_hash = ? AND expires > ?", (hashlib.sha256(token.encode()).digest(), int(time.time()))).rowcount
                if row and not db.execute("SELECT 1 FROM sessions WHERE name = ? AND expires > ?", (row[0], int(time.time()))).fetchone():
                    db.execute("DELETE FROM waiting WHERE name=?", (row[0],))
                    db.execute("DELETE FROM invitations WHERE sender=? OR recipient=?", (row[0], row[0]))
                    game = arena.active(db, row[0])
                    if game and not game["started"]:
                        arena.finish(db, game, "cancelled", int(time.time()))
                    db.execute("DELETE FROM presence WHERE name = ?", (row[0],))
            return self.respond(200, {"ok": True}) if deleted else self.respond(401, {"error": "unauthorized"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
            if length < 1 or length > 4096:
                raise ValueError()
            data = json.loads(self.rfile.read(length))
            name, password = data["username"], data["password"]
            if not isinstance(name, str) or not isinstance(password, str):
                raise ValueError()
            if not 3 <= len(name) <= 24 or not name.isascii() or not all(c.isalnum() or c == "_" for c in name) or not 8 <= len(password) <= 128:
                raise ValueError()
        except (ValueError, KeyError, TypeError, json.JSONDecodeError):
            return self.respond(400, {"error": "invalid_request"})
        if self.path not in ("/register", "/login"):
            return self.respond(404, {"error": "not_found"})
        if not _allow_auth_request(self.client_ip()):
            return self.respond(429, {"error": "rate_limited"})
        with closing(connect()) as db, db:
            if self.path == "/register":
                salt = secrets.token_bytes(16)
                try:
                    db.execute("INSERT INTO accounts VALUES (?, ?, ?)", (name, salt, digest(password, salt)))
                    db.execute("INSERT INTO player_stats (name) VALUES (?)", (name,))
                except sqlite3.IntegrityError:
                    db.rollback()
                    return self.respond(409, {"error": "username_taken"})
                db.commit()
                return self.respond(201, {"username": name})
            row = db.execute("SELECT name, salt, password FROM accounts WHERE name = ?", (name,)).fetchone()
            if row is None or not hmac.compare_digest(digest(password, row[1]), row[2]):
                return self.respond(401, {"error": "invalid_credentials"})
            token = secrets.token_urlsafe(32)
            db.execute("INSERT INTO sessions VALUES (?, ?, ?)", (hashlib.sha256(token.encode()).digest(), row[0], int(time.time()) + SESSION_TTL))
            db.commit()
            return self.respond(200, {"token": token, "username": row[0]})

    def do_GET(self):
        if self.path == "/health":
            return self.respond(200, {"status": "ok"})
        if self.path not in ("/session", "/profile", "/ranking", "/friends", "/history", "/ledger", "/ice-servers"):
            return self.respond(404, {"error": "not_found"})
        auth = self.headers.get("Authorization", "")
        token = auth[7:] if auth.startswith("Bearer ") else ""
        with closing(connect()) as db, db:
            row = db.execute("SELECT name FROM sessions WHERE token_hash = ? AND expires > ?", (hashlib.sha256(token.encode()).digest(), int(time.time()))).fetchone()
            if row and self.path == "/ice-servers":
                stun = [u.strip() for u in os.environ.get("OLYMPUS_STUN_URLS", "stun:stun.l.google.com:19302").split(",") if u.strip()]
                servers = [{"urls": stun}]
                turn_url = os.environ.get("OLYMPUS_TURN_URL", "").strip()
                if turn_url:
                    entry = {"urls": [turn_url]}
                    if os.environ.get("OLYMPUS_TURN_USER"):
                        entry["username"] = os.environ["OLYMPUS_TURN_USER"]
                    if os.environ.get("OLYMPUS_TURN_PASS"):
                        entry["credential"] = os.environ["OLYMPUS_TURN_PASS"]
                    servers.append(entry)
                return self.respond(200, {"iceServers": servers})
            if row and self.path in ("/friends", "/history", "/ledger"):
                return self.respond(200, arena.listing(db, row[0], self.path))
            if row and self.path == "/ranking":
                rows = db.execute("SELECT a.name, COALESCE(s.rating, 1000), COALESCE(s.wins, 0), COALESCE(s.losses, 0) FROM accounts a LEFT JOIN player_stats s ON a.name = s.name ORDER BY COALESCE(s.rating, 1000) DESC, a.name COLLATE NOCASE ASC LIMIT 100").fetchall()
                return self.respond(200, {"players": [{"username": r[0], "rating": r[1], "wins": r[2], "losses": r[3]} for r in rows]})
            if row and self.path == "/profile":
                db.execute("INSERT OR IGNORE INTO player_stats (name) VALUES (?)", (row[0],))
                stats = db.execute("SELECT rating, wins, losses FROM player_stats WHERE name = ?", (row[0],)).fetchone()
                presence = db.execute("SELECT last_seen FROM presence WHERE name = ?", (row[0],)).fetchone()
                return self.respond(200, {"username": row[0], "rating": stats[0], "wins": stats[1], "losses": stats[2], "online": bool(presence and presence[0] > int(time.time()) - 60)})
        if not row:
            return self.respond(401, {"error": "unauthorized"})
        self.respond(200, {"username": row[0]})


def make_server(port=None, host=None):
    bind_host = DEFAULT_HOST if host is None else host
    bind_port = DEFAULT_PORT if port is None else port
    with closing(connect()) as db:
        arena.initialize(db)
    server = ThreadingHTTPServer((bind_host, bind_port), Handler)
    cert_path = os.environ.get("OLYMPUS_PVP_TLS_CERT", "")
    key_path = os.environ.get("OLYMPUS_PVP_TLS_KEY", "")
    if cert_path and key_path:
        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        context.load_cert_chain(certfile=cert_path, keyfile=key_path)
        server.socket = context.wrap_socket(server.socket, server_side=True)
    return server


if __name__ == "__main__":
    with make_server() as server:
        server.serve_forever()

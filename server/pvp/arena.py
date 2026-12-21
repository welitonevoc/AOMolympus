"""Arena local 1x1. Todos os comandos de escrita usam a mesma transação SQLite."""
import hashlib
import json
import secrets
import time
import ed25519

GENESIS_HASH = "0" * 64
ELO_K_FACTOR = 32
ELO_TABLE = (
    500, 529, 557, 585, 613, 640, 666, 691, 715, 738,
    760, 780, 799, 817, 834, 849, 863, 876, 888, 899,
    909, 918, 926, 934, 941, 947, 952, 957, 962, 966,
    969, 973, 975, 978, 980, 983, 984, 986, 988, 989, 990,
)


def expected_high_milli(diff):
    distance = abs(diff)
    if distance >= 800:
        return 990
    idx = distance // 20
    rem = distance % 20
    return ELO_TABLE[idx] + ((ELO_TABLE[idx + 1] - ELO_TABLE[idx]) * rem + 10) // 20


def calculate_elo_deltas(elo_host, elo_guest, outcome):
    expected = expected_high_milli(elo_host - elo_guest) if elo_host >= elo_guest else 1000 - expected_high_milli(elo_host - elo_guest)
    score = {"host": 1000, "draw": 500, "guest": 0}.get(outcome, -1)
    if score < 0:
        return 0
    numerator = ELO_K_FACTOR * (score - expected)
    delta = (numerator + 500) // 1000 if numerator >= 0 else -((-numerator + 500) // 1000)
    if outcome == "host" and delta == 0:
        delta = 1
    elif outcome == "guest" and delta == 0:
        delta = -1
    return max(-elo_host, min(elo_guest, delta))


def initialize(db):
    db.executescript("""
        CREATE TABLE IF NOT EXISTS links (
            sender TEXT, recipient TEXT, accepted INTEGER DEFAULT 0,
            PRIMARY KEY(sender, recipient));
        CREATE TABLE IF NOT EXISTS invitations (
            sender TEXT PRIMARY KEY, recipient TEXT, expires INTEGER);
        CREATE TABLE IF NOT EXISTS waiting (
            name TEXT PRIMARY KEY, mode TEXT, entered INTEGER, seen INTEGER);
        CREATE TABLE IF NOT EXISTS games (
            id TEXT PRIMARY KEY, host TEXT, guest TEXT, mode TEXT, seed INTEGER,
            created INTEGER, port INTEGER DEFAULT 0, started INTEGER, ended INTEGER,
            host_ready INTEGER DEFAULT 0, guest_ready INTEGER DEFAULT 0,
            host_report TEXT, guest_report TEXT, outcome TEXT, delta INTEGER DEFAULT 0);
        CREATE TABLE IF NOT EXISTS ledger_events (
            seq INTEGER PRIMARY KEY AUTOINCREMENT,
            match_id TEXT NOT NULL,
            event_type TEXT NOT NULL,
            payload TEXT NOT NULL,
            prev_hash TEXT NOT NULL,
            hash TEXT NOT NULL,
            created INTEGER NOT NULL);
        CREATE TABLE IF NOT EXISTS validators (
            id TEXT PRIMARY KEY,
            pubkey TEXT NOT NULL,
            active INTEGER DEFAULT 1);
        CREATE TABLE IF NOT EXISTS disputes (
            match_id TEXT PRIMARY KEY,
            status TEXT NOT NULL,
            opened_at INTEGER NOT NULL,
            resolved_by TEXT,
            resolution TEXT,
            resolved_at INTEGER);
        CREATE TABLE IF NOT EXISTS signals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            match_id TEXT NOT NULL,
            sender TEXT NOT NULL,
            recipient TEXT NOT NULL,
            kind TEXT NOT NULL,
            payload TEXT NOT NULL,
            created INTEGER NOT NULL);
        CREATE TABLE IF NOT EXISTS checkpoints (
            match_id TEXT NOT NULL,
            tick INTEGER NOT NULL,
            submitted_by TEXT NOT NULL,
            state_hash TEXT NOT NULL,
            created INTEGER NOT NULL,
            PRIMARY KEY(match_id, tick, submitted_by));
        CREATE INDEX IF NOT EXISTS signals_recipient ON signals(match_id, recipient, id);
        CREATE INDEX IF NOT EXISTS games_active ON games(ended);
        CREATE INDEX IF NOT EXISTS games_host ON games(host, created);
        CREATE INDEX IF NOT EXISTS games_guest ON games(guest, created);
        CREATE INDEX IF NOT EXISTS ledger_match ON ledger_events(match_id);
        INSERT OR IGNORE INTO player_stats(name) SELECT name FROM accounts;
    """)


def _ledger_hash(seq, prev_hash, event_type, payload):
    raw = f"v1|{seq}|{prev_hash}|{event_type}|{payload}".encode("utf-8")
    return hashlib.sha256(raw).hexdigest()


def append_ledger(db, match_id, event_type, payload, now):
    row = db.execute("SELECT seq, hash FROM ledger_events ORDER BY seq DESC LIMIT 1").fetchone()
    prev_hash = row[1] if row else GENESIS_HASH
    seq = (row[0] + 1) if row else 0
    if not isinstance(payload, str):
        payload = ";".join(str(p) for p in payload)
    entry_hash = _ledger_hash(seq, prev_hash, event_type, payload)
    db.execute(
        "INSERT INTO ledger_events(seq, match_id, event_type, payload, prev_hash, hash, created) VALUES(?,?,?,?,?,?,?)",
        (seq, match_id, event_type, payload, prev_hash, entry_hash, now),
    )
    return entry_hash


def verify_ledger(db):
    prev_hash = GENESIS_HASH
    count = 0
    for row in db.execute("SELECT seq, event_type, payload, prev_hash, hash FROM ledger_events ORDER BY seq ASC"):
        seq, event_type, payload, row_prev, row_hash = row
        if row_prev != prev_hash or _ledger_hash(seq, row_prev, event_type, payload) != row_hash:
            return {"ok": False, "entries_checked": count, "broken_at": seq}
        prev_hash = row_hash
        count += 1
    return {"ok": True, "entries_checked": count, "head_hash": prev_hash}


class Refused(Exception):
    pass


def require(condition, reason):
    if not condition:
        raise Refused(reason)


def active(db, name):
    return db.execute("SELECT * FROM games WHERE ended IS NULL AND ? IN (host,guest)", (name,)).fetchone()


def pair(db, host, guest, mode, now):
    require(host != guest and not active(db, host) and not active(db, guest), "busy")
    db.execute("DELETE FROM waiting WHERE name IN (?,?)", (host, guest))
    db.execute("DELETE FROM invitations WHERE sender IN (?,?) OR recipient IN (?,?)",
               (host, guest, host, guest))
    db.execute("INSERT INTO games(id,host,guest,mode,seed,created) VALUES(?,?,?,?,?,?)",
               (secrets.token_hex(16), host, guest, mode, secrets.randbelow(900000)+100000, now))


def finish(db, game, outcome, now):
    host, guest = game["host"], game["guest"]
    delta = 0
    if outcome in ("host", "guest", "draw"):
        if game["mode"] == "ranked":
            ratings = dict(db.execute("SELECT name,rating FROM player_stats WHERE name IN (?,?)", (host, guest)))
            delta = calculate_elo_deltas(int(ratings[host]), int(ratings[guest]), outcome)
        for name, side, other, change in [(host, "host", "guest", delta), (guest, "guest", "host", -delta)]:
            db.execute("UPDATE player_stats SET rating=rating+?,wins=wins+?,losses=losses+? WHERE name=?",
                       (change, side == outcome, other == outcome, name))
        winner = host if outcome == "host" else (guest if outcome == "guest" else "draw")
        append_ledger(db, game["id"], "MATCH_RESOLVED", f"{game['id']};{winner};{delta};{-delta};server;100;{now}", now)
    elif outcome == "disputed":
        db.execute("INSERT OR REPLACE INTO disputes(match_id, status, opened_at) VALUES(?, 'open', ?)", (game["id"], now))
        append_ledger(db, game["id"], "MATCH_DISPUTED", f"{game['id']};server;200;{now}", now)
    else:
        append_ledger(db, game["id"], "MATCH_VOID", f"{game['id']};{host};{guest};{outcome};server;{now}", now)
    db.execute("UPDATE games SET ended=?,outcome=?,delta=? WHERE id=?", (now, outcome, delta, game["id"]))


def register_validator(db, validator_id, pubkey_hex):
    require(isinstance(validator_id, str) and len(validator_id) >= 3, "invalid_validator")
    require(isinstance(pubkey_hex, str) and len(pubkey_hex) == 64, "invalid_pubkey")
    db.execute("INSERT OR REPLACE INTO validators(id, pubkey, active) VALUES(?, ?, 1)", (validator_id, pubkey_hex))


def resolve_dispute(db, match_id, validator_id, outcome, signature_hex, now=None):
    now = int(time.time()) if now is None else now
    require(outcome in ("host", "guest", "draw", "void"), "invalid_outcome")
    validator = db.execute("SELECT pubkey FROM validators WHERE id=? AND active=1", (validator_id,)).fetchone()
    require(validator is not None, "unknown_validator")
    dispute = db.execute("SELECT status FROM disputes WHERE match_id=?", (match_id,)).fetchone()
    require(dispute is not None and dispute[0] == "open", "no_open_dispute")
    message = f"{match_id}|{outcome}|{validator_id}"
    require(ed25519.verify(validator[0], message, signature_hex), "invalid_signature")
    game = db.execute("SELECT * FROM games WHERE id=?", (match_id,)).fetchone()
    require(game is not None, "unknown_match")
    db.execute(
        "UPDATE disputes SET status='resolved', resolved_by=?, resolution=?, resolved_at=? WHERE match_id=?",
        (validator_id, outcome, now, match_id),
    )
    finish(db, game, outcome, now)
    return {"match_id": match_id, "outcome": outcome, "resolved_by": validator_id}


def social(db, user, action, target, now):
    row = db.execute("SELECT name FROM accounts WHERE name=?", (target,)).fetchone()
    require(row and row[0] != user, "unknown_player")
    other = row[0]
    link = db.execute("""SELECT * FROM links WHERE (sender=? AND recipient=?)
                         OR (sender=? AND recipient=?)""", (user, other, other, user)).fetchone()
    if action == "add":
        require(not link, "already_linked")
        db.execute("INSERT INTO links(sender,recipient) VALUES(?,?)", (user, other))
    elif action == "accept":
        require(link and not link["accepted"] and link["recipient"] == user, "no_request")
        db.execute("UPDATE links SET accepted=1 WHERE sender=? AND recipient=?", (other, user))
    elif action == "remove":
        require(link, "no_request")
        db.execute("DELETE FROM links WHERE sender=? AND recipient=?", (link["sender"], link["recipient"]))
        db.execute("DELETE FROM invitations WHERE (sender=? AND recipient=?) OR (sender=? AND recipient=?)",
                   (other, user, user, other))
    else:
        require(link and link["accepted"], "not_friends")
        if action == "invite":
            require(not active(db, user) and not active(db, other), "busy")
            require(not db.execute("SELECT 1 FROM waiting WHERE name IN (?,?)", (user, other)).fetchone(), "busy")
            db.execute("INSERT OR REPLACE INTO invitations VALUES(?,?,?)", (user, other, now+90))
        else:
            require(db.execute("DELETE FROM invitations WHERE sender=? AND recipient=?", (other, user)).rowcount, "expired")
            if action == "join":
                pair(db, other, user, "friendly", now)


def game_command(db, user, action, data, now):
    game = active(db, user)
    require(game and game["id"] == data.get("id"), "expired")
    side = "host" if game["host"] == user else "guest"
    other = "guest" if side == "host" else "host"
    if action == "cancel":
        require(not game["started"], "already_started")
        finish(db, game, "cancelled", now)
    elif action == "ready":
        require(not game["started"], "already_started")
        db.execute(f"UPDATE games SET {side}_ready=1 WHERE id=?", (game["id"],))
    elif action == "listen":
        port = data.get("port")
        require(side == "host" and game["host_ready"] and game["guest_ready"] and not game["port"], "not_ready")
        require(type(port) is int and 49152 <= port <= 65535, "invalid_port")
        db.execute("UPDATE games SET port=? WHERE id=?", (port, game["id"]))
    elif action == "start":
        require(side == "host" and game["port"] and not game["started"], "not_ready")
        db.execute("UPDATE games SET started=? WHERE id=?", (now, game["id"]))
    elif action == "resign":
        require(game["started"], "not_started")
        finish(db, game, other, now)
    elif action == "signal":
        kind = data.get("kind")
        payload = data.get("payload")
        require(kind in ("offer", "answer", "ice") and isinstance(payload, str) and 0 < len(payload) <= 3500, "invalid_signal")
        db.execute(
            "INSERT INTO signals(match_id, sender, recipient, kind, payload, created) VALUES(?,?,?,?,?,?)",
            (game["id"], user, game[other], kind, payload, now),
        )
    elif action == "checkpoint":
        require(game["started"], "not_started")
        tick = data.get("tick")
        state_hash = data.get("state_hash")
        require(type(tick) is int and tick >= 0 and isinstance(state_hash, str) and len(state_hash) == 64, "invalid_checkpoint")
        db.execute(
            "INSERT OR REPLACE INTO checkpoints(match_id, tick, submitted_by, state_hash, created) VALUES(?,?,?,?,?)",
            (game["id"], tick, user, state_hash, now),
        )
        peer_row = db.execute(
            "SELECT state_hash FROM checkpoints WHERE match_id=? AND tick=? AND submitted_by=?",
            (game["id"], tick, game[other]),
        ).fetchone()
        if peer_row and peer_row[0] != state_hash:
            finish(db, game, "disputed", now)
    else:
        require(game["started"], "not_started")
        report = data.get("result")
        require(report in ("victory", "defeat", "draw"), "invalid_result")
        outcome = {"victory": side, "defeat": other, "draw": "draw"}[report]
        require(game[side+"_report"] in (None, outcome), "already_reported")
        db.execute(f"UPDATE games SET {side}_report=? WHERE id=?", (outcome, game["id"]))
        previous = game[other+"_report"]
        if previous:
            finish(db, game, outcome if previous == outcome else "disputed", now)


def command(db, user, data):
    now = int(time.time())
    action = data.get("action", "status")
    db.execute("DELETE FROM invitations WHERE expires<=?", (now,))
    db.execute("DELETE FROM waiting WHERE seen<=?", (now-60,))
    db.execute("UPDATE games SET ended=?,outcome='cancelled' WHERE ended IS NULL AND started IS NULL AND created<=?",
               (now, now-120))
    db.execute("""UPDATE games SET ended=?,outcome='abandoned' WHERE ended IS NULL AND started IS NOT NULL
                  AND (started<=? OR (started<=? AND 2>(
                    SELECT COUNT(*) FROM presence WHERE name IN (host,guest) AND last_seen>?)))""",
               (now, now-14400, now-120, now-120))
    db.execute("INSERT OR REPLACE INTO presence VALUES (?,?)", (user, now))
    if action in ("add", "accept", "remove", "invite", "join", "decline"):
        target = data.get("username")
        require(isinstance(target, str), "unknown_player")
        social(db, user, action, target.strip(), now)
    elif action == "queue":
        mode = data.get("mode")
        require(mode in ("quick", "ranked"), "invalid_mode")
        require(not active(db, user), "busy")
        db.execute("DELETE FROM invitations WHERE sender=? OR recipient=?", (user, user))
        db.execute("INSERT OR IGNORE INTO waiting VALUES(?,?,?,?)", (user, mode, now, now))
    elif action == "cancel" and not data.get("id"):
        db.execute("DELETE FROM waiting WHERE name=?", (user,))
    elif action in ("ready", "listen", "start", "cancel", "resign", "report", "signal", "checkpoint"):
        game_command(db, user, action, data, now)
    elif action == "signals":
        game = active(db, user)
        require(game and game["id"] == data.get("id"), "expired")
    else:
        require(action == "status", "invalid_action")

    queued = db.execute("SELECT mode FROM waiting WHERE name=?", (user,)).fetchone()
    if queued:
        db.execute("UPDATE waiting SET seen=? WHERE name=?", (now, user))
        rival = db.execute("""SELECT w.name FROM waiting w JOIN player_stats s ON w.name=s.name
                              JOIN player_stats me ON me.name=? WHERE w.mode=? AND w.name<>?
                              ORDER BY CASE WHEN w.mode='ranked' THEN abs(me.rating-s.rating) ELSE 0 END,
                              w.entered,w.name LIMIT 1""", (user, queued[0], user)).fetchone()
        if rival:
            pair(db, rival[0], user, queued[0], now)
            queued = None
    game = active(db, user)
    state = {"queue": queued[0] if queued else "", "game": {}}
    if game:
        state["game"] = {key: game[key] for key in
                         ("id", "host", "guest", "mode", "seed", "port", "host_ready", "guest_ready", "started")}
        if action == "signals":
            since = data.get("since", 0)
            since_id = since if type(since) is int and since >= 0 else 0
            rows = db.execute(
                "SELECT id, sender, kind, payload FROM signals WHERE match_id=? AND recipient=? AND id>? ORDER BY id ASC LIMIT 50",
                (game["id"], user, since_id),
            ).fetchall()
            state["signals"] = [{"id": r[0], "sender": r[1], "kind": r[2], "payload": r[3]} for r in rows]
    if data.get("id") and not game:
        last = db.execute("SELECT outcome FROM games WHERE id=? AND ? IN (host,guest)", (data["id"], user)).fetchone()
        if last:
            state["outcome"] = last[0]
    return state


def listing(db, user, path):
    if path == "/ledger":
        check = verify_ledger(db)
        rows = db.execute(
            "SELECT seq, match_id, event_type, payload, prev_hash, hash, created FROM ledger_events ORDER BY seq DESC LIMIT 100"
        ).fetchall()
        events = [{
            "seq": r[0], "match_id": r[1], "type": r[2],
            "payload": r[3], "prev_hash": r[4], "hash": r[5], "created": r[6],
        } for r in rows]
        return {"integrity": check, "events": events}
    if path == "/friends":
        rows = db.execute("""SELECT CASE WHEN sender=? THEN recipient ELSE sender END AS player,
                         CASE WHEN accepted THEN 'friend' WHEN sender=? THEN 'sent' ELSE 'received' END AS kind
                         FROM links WHERE sender=? OR recipient=? ORDER BY player COLLATE NOCASE""",
                          (user, user, user, user))
        now = int(time.time())
        friends = []
        for name, kind in rows:
            entry = {"username": name, "kind": kind}
            if kind == "friend":
                game = active(db, name)
                entry["online"] = bool(db.execute("SELECT 1 FROM presence WHERE name=? AND last_seen>?",
                                                  (name, now-60)).fetchone())
                entry["playing"] = bool(game and game["started"] and entry["online"])
                entry["invite"] = bool(db.execute("SELECT 1 FROM invitations WHERE sender=? AND recipient=? AND expires>?",
                                                  (name, user, now)).fetchone())
            friends.append(entry)
        return {"friends": friends}
    history = []
    for game in db.execute("""SELECT * FROM games WHERE ? IN (host,guest) AND ended IS NOT NULL
                              AND started IS NOT NULL ORDER BY ended DESC,rowid DESC LIMIT 50""", (user,)):
        host = user == game["host"]
        result = game["outcome"]
        if result in ("host", "guest"):
            result = "victory" if (result == "host") == host else "defeat"
        history.append({"id": game["id"], "opponent": game["guest" if host else "host"],
                        "result": result, "delta": game["delta"] if host else -game["delta"],
                        "mode": game["mode"], "ended": game["ended"], "map": "acropolis",
                        "duration": game["ended"]-game["started"]})
    return {"history": history}

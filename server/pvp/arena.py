"""Arena local 1x1. Todos os comandos de escrita usam a mesma transação SQLite."""
import secrets
import time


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
        CREATE INDEX IF NOT EXISTS games_active ON games(ended);
        CREATE INDEX IF NOT EXISTS games_host ON games(host, created);
        CREATE INDEX IF NOT EXISTS games_guest ON games(guest, created);
        INSERT OR IGNORE INTO player_stats(name) SELECT name FROM accounts;
    """)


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
            gap = max(-4000, min(4000, ratings[guest] - ratings[host]))
            expected = 1 / (1 + 10 ** (gap / 400))
            delta = round(32 * ({"host": 1, "guest": 0, "draw": 0.5}[outcome] - expected))
            delta = max(-ratings[host], min(ratings[guest], delta))
        for name, side, other, change in [(host, "host", "guest", delta), (guest, "guest", "host", -delta)]:
            db.execute("UPDATE player_stats SET rating=rating+?,wins=wins+?,losses=losses+? WHERE name=?",
                       (change, side == outcome, other == outcome, name))
    db.execute("UPDATE games SET ended=?,outcome=?,delta=? WHERE id=?", (now, outcome, delta, game["id"]))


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
    elif action in ("ready", "listen", "start", "cancel", "resign", "report"):
        game_command(db, user, action, data, now)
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
    if data.get("id") and not game:
        last = db.execute("SELECT outcome FROM games WHERE id=? AND ? IN (host,guest)", (data["id"], user)).fetchone()
        if last:
            state["outcome"] = last[0]
    return state


def listing(db, user, path):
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

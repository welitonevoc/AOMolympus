import http.client
import json
import os
import tempfile
import threading
import unittest
from contextlib import closing

import app
import arena
import ed25519


class AccountFlowTest(unittest.TestCase):
    def test_account_session_and_logout(self):
        with tempfile.TemporaryDirectory() as directory:
            app.DB = os.path.join(directory, "test.sqlite3")
            server = app.make_server(0)
            thread = threading.Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                def request(method, path, data=None, token=None):
                    conn = http.client.HTTPConnection("127.0.0.1", server.server_port, timeout=5)
                    headers = {"Content-Type": "application/json"}
                    if token:
                        headers["Authorization"] = "Bearer " + token
                    conn.request(method, path, json.dumps(data) if data is not None else None, headers)
                    response = conn.getresponse()
                    result = response.status, json.loads(response.read())
                    conn.close()
                    return result

                account = {"username": "Player1", "password": "test-password"}
                self.assertEqual(request("GET", "/health"), (200, {"status": "ok"}))
                self.assertEqual(request("POST", "/register", account)[0], 201)
                self.assertEqual(request("POST", "/register", {"username": "Alpha", "password": "test-password"})[0], 201)
                self.assertEqual(request("POST", "/register", account)[0], 409)
                self.assertEqual(request("POST", "/login", {**account, "password": "incorrect"})[0], 401)
                status, login = request("POST", "/login", account)
                self.assertEqual(status, 200)
                token = login["token"]
                self.assertEqual(request("GET", "/session", token=token), (200, {"username": "Player1"}))
                self.assertEqual(request("GET", "/profile", token=token), (200, {"username": "Player1", "rating": 1000, "wins": 0, "losses": 0, "online": False}))
                self.assertEqual(request("POST", "/heartbeat", token=token)[0], 200)
                self.assertTrue(request("GET", "/profile", token=token)[1]["online"])
                self.assertEqual(request("GET", "/ranking", token=token), (200, {"players": [{"username": "Alpha", "rating": 1000, "wins": 0, "losses": 0}, {"username": "Player1", "rating": 1000, "wins": 0, "losses": 0}]}))
                self.assertEqual(request("POST", "/logout", token=token)[0], 200)
                self.assertEqual(request("GET", "/session", token=token)[0], 401)
                self.assertEqual(request("GET", "/profile", token=token)[0], 401)
                self.assertEqual(request("GET", "/ranking", token=token)[0], 401)
                self.assertEqual(request("POST", "/heartbeat", token=token)[0], 401)
                status, new_login = request("POST", "/login", account)
                self.assertEqual(status, 200)
                self.assertFalse(request("GET", "/profile", token=new_login["token"])[1]["online"])
                self.check_arena(request, new_login["token"])
            finally:
                server.shutdown()
                thread.join()
                server.server_close()

    def check_arena(self, request, first):
        second = request("POST", "/login", {"username": "Alpha", "password": "test-password"})[1]["token"]

        def act(token, action, expected=200, **fields):
            status, body = request("POST", "/arena", {"action": action, **fields}, token)
            self.assertEqual(status, expected, body)
            return body

        act(None, "queue", 401, mode="ranked")
        act(first, "add", username="alpha")
        act(first, "accept", 409, username="Alpha")
        act(second, "accept", username="Player1")
        act(first, "invite", username="Alpha")
        friend = request("GET", "/friends", token=second)[1]["friends"][0]
        self.assertTrue(friend["online"] and friend["invite"])
        match = act(second, "join", username="Player1")["game"]
        self.assertEqual(match["mode"], "friendly")
        act(first, "cancel", id=match["id"])
        act(second, "remove", username="Player1")
        self.assertEqual(request("GET", "/friends", token=first)[1]["friends"], [])
        for mode, result in [("ranked", "victory"), ("quick", "defeat"), ("ranked", "disputed")]:
            self.assertEqual(act(first, "queue", mode=mode)["queue"], mode)
            other = "quick" if mode == "ranked" else "ranked"
            self.assertEqual(act(second, "queue", mode=other)["queue"], other)
            act(second, "cancel")
            match = act(second, "queue", mode=mode)["game"]
            mid = match["id"]
            self.assertEqual(act(first, "status")["game"], match)
            act(first, "report", 409, id=mid, result="victory")
            act(first, "ready", id=mid)
            act(second, "ready", id=mid)
            act(second, "listen", 409, id=mid, port=55000)
            act(first, "listen", id=mid, port=55000)
            act(first, "start", id=mid)
            act(first, "report", id=mid, result="defeat" if result == "defeat" else "victory")
            act(second, "report", id=mid, result="defeat" if result == "victory" else "victory")
            act(first, "report", 409, id=mid, result="victory")
            self.assertEqual(request("GET", "/history", token=first)[1]["history"][0]["result"], result)
            self.assertEqual(request("GET", "/profile", token=first)[1]["rating"], 1016)
            self.assertEqual(request("GET", "/profile", token=second)[1]["rating"], 984)
        ledger = request("GET", "/ledger", token=first)[1]
        self.assertTrue(ledger["integrity"]["ok"])
        self.assertGreaterEqual(ledger["integrity"]["entries_checked"], 4)
        self.check_ed25519_dispute_resolution()
        self.check_signaling_and_checkpoints(request, first)
        self.check_admin_endpoints(request)

    def check_admin_endpoints(self, request):
        prev_token = app.ADMIN_TOKEN
        try:
            app.ADMIN_TOKEN = ""
            self.assertEqual(request("POST", "/admin/validators", {"id": "val2", "pubkey": "aa" * 32})[0], 403)
            app.ADMIN_TOKEN = "secret-admin-token"
            self.assertEqual(request("POST", "/admin/validators", {"id": "val2", "pubkey": "aa" * 32}, token="wrong")[0], 401)
            priv, pub = ed25519.generate_keypair()
            st, body = request("POST", "/admin/validators", {"id": "val2", "pubkey": pub}, token=app.ADMIN_TOKEN)
            self.assertEqual(st, 200, body)
            with closing(app.connect()) as db:
                row = db.execute("SELECT match_id FROM disputes WHERE status='open' LIMIT 1").fetchone()
            self.assertIsNotNone(row)
            mid = row[0]
            sig = ed25519.sign(priv, f"{mid}|draw|val2")
            st, body = request("POST", "/admin/disputes/resolve", {
                "match_id": mid, "validator_id": "val2", "outcome": "draw", "signature": sig,
            }, token=app.ADMIN_TOKEN)
            self.assertEqual(st, 200, body)
            self.assertEqual(body["outcome"], "draw")
        finally:
            app.ADMIN_TOKEN = prev_token

    def check_ed25519_dispute_resolution(self):
        priv, pub = ed25519.generate_keypair()
        msg = "match-x|host|val1"
        sig = ed25519.sign(priv, msg)
        self.assertTrue(ed25519.verify(pub, msg, sig))
        self.assertFalse(ed25519.verify(pub, "match-x|guest|val1", sig))
        with closing(app.connect()) as db, db:
            arena.register_validator(db, "val1", pub)
            row = db.execute("SELECT match_id FROM disputes WHERE status='open' LIMIT 1").fetchone()
            self.assertIsNotNone(row)
            mid = row[0]
            with self.assertRaises(arena.Refused):
                arena.resolve_dispute(db, mid, "val1", "host", "00" * 64)
            valid_sig = ed25519.sign(priv, f"{mid}|host|val1")
            res = arena.resolve_dispute(db, mid, "val1", "host", valid_sig)
            self.assertEqual(res["outcome"], "host")
            self.assertTrue(arena.verify_ledger(db)["ok"])
            self.assertEqual(arena.calculate_elo_deltas(1000, 1000, "host"), 16)
            self.assertEqual(arena.calculate_elo_deltas(1000, 1000, "guest"), -16)
            self.assertEqual(arena.calculate_elo_deltas(1000, 1000, "draw"), 0)

    def check_signaling_and_checkpoints(self, request, first):
        second = request("POST", "/login", {"username": "Alpha", "password": "test-password"})[1]["token"]
        ice = request("GET", "/ice-servers", token=first)
        self.assertEqual(ice[0], 200)
        self.assertTrue(len(ice[1]["iceServers"]) >= 1)

        def act(token, action, expected=200, **fields):
            status, body = request("POST", "/arena", {"action": action, **fields}, token)
            self.assertEqual(status, expected, body)
            return body

        act(first, "queue", mode="ranked")
        match = act(second, "queue", mode="ranked")["game"]
        mid = match["id"]
        act(first, "signal", id=mid, kind="offer", payload="v=0-test-sdp")
        sigs = act(second, "signals", id=mid, since=0)["signals"]
        self.assertEqual(len(sigs), 1)
        self.assertEqual(sigs[0]["kind"], "offer")
        act(first, "ready", id=mid)
        act(second, "ready", id=mid)
        act(first, "listen", id=mid, port=55001)
        act(first, "start", id=mid)
        act(first, "checkpoint", id=mid, tick=60, state_hash="a" * 64)
        act(second, "checkpoint", id=mid, tick=60, state_hash="b" * 64)
        with closing(app.connect()) as db:
            row = db.execute("SELECT outcome FROM games WHERE id=?", (mid,)).fetchone()
            self.assertEqual(row[0], "disputed")


if __name__ == "__main__":
    unittest.main()

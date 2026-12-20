class_name RankedMatchLedger
extends RefCounted

const FORMAT_VERSION: String = "v1"
const GENESIS_PREV_HASH: String = "0000000000000000000000000000000000000000000000000000000000000000"
const INITIAL_ELO: int = 1000
const ELO_K_FACTOR: int = 32
const RECONNECT_WINDOW_MS: int = 60000
const EVENT_PROVISIONAL: String = "MATCH_PROVISIONAL"
const EVENT_DISPUTED: String = "MATCH_DISPUTED"
const EVENT_ABANDONED: String = "MATCH_ABANDONED"
const EVENT_RESOLVED: String = "MATCH_RESOLVED"
const EVENT_VOID: String = "MATCH_VOID"
const CODE_MUTUAL_AGREEMENT: int = 100
const ELO_TABLE = [500,529,557,585,613,640,666,691,715,738,760,780,799,817,834,849,863,876,888,899,909,918,926,934,941,947,952,957,962,966,969,973,975,978,980,983,984,986,988,989,990]

var _entries: Array[Dictionary] = []
var _authorized_ids: Dictionary = {}

func _init(authorized_resolvers: Array[int] = [1]) -> void:
	for id: int in authorized_resolvers:
		if id >= 1:
			_authorized_ids[id] = true

static func sha256_hex(value: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(value.to_utf8_buffer())
	return ctx.finish().hex_encode()

static func make_simulated_signature(player_id: int, match_id: String, replay_hash: String) -> String:
	return sha256_hex("sim|%d|%s|%s" % [player_id, match_id, replay_hash])

static func expected_high_milli(diff: int) -> int:
	var distance: int = absi(diff)
	if distance >= 800:
		return 990
	var idx: int = distance / 20
	var rem: int = distance % 20
	return ELO_TABLE[idx] + ((ELO_TABLE[idx + 1] - ELO_TABLE[idx]) * rem + 10) / 20

static func calculate_elo_deltas(elo_p1: int, elo_p2: int, p1_id: int, p2_id: int, winner_id: int) -> Dictionary:
	var expected: int = expected_high_milli(elo_p1 - elo_p2) if elo_p1 >= elo_p2 else 1000 - expected_high_milli(elo_p1 - elo_p2)
	var score: int = 1000 if winner_id == p1_id else (500 if winner_id == 0 else (0 if winner_id == p2_id else -1))
	if score < 0:
		return {"ok": false}
	var numerator: int = ELO_K_FACTOR * (score - expected)
	var delta: int = (numerator + 500) / 1000 if numerator >= 0 else (numerator - 500) / 1000
	if winner_id == p1_id and delta == 0:
		delta = 1
	elif winner_id == p2_id and delta == 0:
		delta = -1
	return {"ok": true, "p1_delta": delta, "p2_delta": -delta}

func append_provisional(match_id: String, rules_version: int, map_id: String, seed: int, p1_id: int, p2_id: int, p1_claim: int, p2_claim: int, replay_hash: String, p1_sig: String, p2_sig: String, timestamp_ms: int) -> Dictionary:
	return _append(EVENT_PROVISIONAL, ";".join([match_id, str(rules_version), map_id, str(seed), str(p1_id), str(p2_id), str(p1_claim), str(p2_claim), replay_hash, p1_sig, p2_sig, str(timestamp_ms)]))

func append_disputed(match_id: String, opened_by: int, reason_code: int, timestamp_ms: int) -> Dictionary:
	return _append(EVENT_DISPUTED, ";".join([match_id, str(opened_by), str(reason_code), str(timestamp_ms)]))

func append_resolved(match_id: String, winner_id: int, p1_delta: int, p2_delta: int, resolver_id: int, resolution_code: int, timestamp_ms: int) -> Dictionary:
	return _append(EVENT_RESOLVED, ";".join([match_id, str(winner_id), str(p1_delta), str(p2_delta), str(resolver_id), str(resolution_code), str(timestamp_ms)]))

func append_void(match_id: String, p1_id: int, p2_id: int, reason_code: int, resolver_id: int, timestamp_ms: int) -> Dictionary:
	return _append(EVENT_VOID, ";".join([match_id, str(p1_id), str(p2_id), str(reason_code), str(resolver_id), str(timestamp_ms)]))

func verify_chain() -> Dictionary:
	var previous: String = GENESIS_PREV_HASH
	var matches: Dictionary = {}
	var elos: Dictionary = {}
	var last_ts: int = -1
	for index: int in range(_entries.size()):
		var entry: Dictionary = _entries[index]
		if int(entry.get("seq", -1)) != index or str(entry.get("prev_hash", "")) != previous:
			return {"ok": false, "error": "Cadeia quebrada."}
		var hash: String = _hash(index, previous, str(entry["type"]), str(entry["payload"]))
		if hash != str(entry.get("hash", "")):
			return {"ok": false, "error": "Hash inválido."}
		var parts: PackedStringArray = str(entry["payload"]).split(";")
		var kind: String = str(entry["type"])
		var timestamp: int = int(parts[parts.size() - 1])
		if timestamp < last_ts:
			return {"ok": false, "error": "timestamp_ms retrocedeu."}
		last_ts = timestamp
		if kind == EVENT_PROVISIONAL:
			if parts.size() != 12 or matches.has(parts[0]):
				return {"ok": false, "error": "MATCH_PROVISIONAL inválido."}
			matches[parts[0]] = {"state": kind, "p1": int(parts[4]), "p2": int(parts[5]), "c1": int(parts[6]), "c2": int(parts[7])}
			elos[int(parts[4])] = int(elos.get(int(parts[4]), INITIAL_ELO))
			elos[int(parts[5])] = int(elos.get(int(parts[5]), INITIAL_ELO))
		elif kind == EVENT_DISPUTED:
			if parts.size() != 4 or not matches.has(parts[0]):
				return {"ok": false, "error": "MATCH_DISPUTED inválido."}
			matches[parts[0]]["state"] = kind
		elif kind == EVENT_RESOLVED:
			if parts.size() != 7 or not matches.has(parts[0]) or not _authorized_ids.has(int(parts[4])):
				return {"ok": false, "error": "MATCH_RESOLVED inválido."}
			var match_state: Dictionary = matches[parts[0]]
			if match_state["state"] in [EVENT_RESOLVED, EVENT_VOID] or int(parts[2]) + int(parts[3]) != 0:
				return {"ok": false, "error": "Transição ou delta inválido."}
			var calc: Dictionary = calculate_elo_deltas(int(elos[match_state["p1"]]), int(elos[match_state["p2"]]), int(match_state["p1"]), int(match_state["p2"]), int(parts[1]))
			if not calc["ok"] or int(parts[2]) != int(calc["p1_delta"]):
				return {"ok": false, "error": "Delta de Elo inválido."}
			elos[match_state["p1"]] += int(parts[2])
			elos[match_state["p2"]] += int(parts[3])
			match_state["state"] = kind
		elif kind == EVENT_VOID:
			if parts.size() != 6 or not _authorized_ids.has(int(parts[4])):
				return {"ok": false, "error": "MATCH_VOID inválido."}
			matches[parts[0]] = {"state": kind, "p1": int(parts[1]), "p2": int(parts[2])}
		else:
			return {"ok": false, "error": "Evento desconhecido."}
		previous = hash
	return {"ok": true, "entries_checked": _entries.size(), "elos": elos, "matches": matches}

func save_jsonl(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Falha ao abrir ledger."}
	for entry: Dictionary in _entries:
		file.store_line(JSON.stringify({"version": str(entry["version"]), "seq": str(entry["seq"]), "prev_hash": str(entry["prev_hash"]), "type": str(entry["type"]), "payload": str(entry["payload"]), "hash": str(entry["hash"])}))
	file.close()
	return {"ok": true, "entries_saved": _entries.size()}

func get_entries() -> Array[Dictionary]:
	return _entries.duplicate(true)

func _append(kind: String, payload: String) -> Dictionary:
	var previous: String = GENESIS_PREV_HASH if _entries.is_empty() else str(_entries.back()["hash"])
	var entry: Dictionary = {"version": FORMAT_VERSION, "seq": _entries.size(), "prev_hash": previous, "type": kind, "payload": payload}
	entry["hash"] = _hash(int(entry["seq"]), previous, kind, payload)
	_entries.append(entry)
	var audit: Dictionary = verify_chain()
	if not audit["ok"]:
		_entries.pop_back()
	return audit if not audit["ok"] else {"ok": true, "entry": entry}

func _hash(seq: int, previous: String, kind: String, payload: String) -> String:
	return sha256_hex("%s|%d|%s|%s|%s" % [FORMAT_VERSION, seq, previous, kind, payload])

func run_self_tests() -> Dictionary:
	var errors: Array[String] = []
	var ledger: RankedMatchLedger = self
	var replay: String = sha256_hex("replay")
	var sig1: String = make_simulated_signature(10, "m1", replay)
	var sig2: String = make_simulated_signature(20, "m1", replay)
	if not ledger.append_provisional("m1", 1, "alfheim", 42, 10, 20, 1, 1, replay, sig1, sig2, 1000)["ok"]:
		errors.append("provisional rejeitado")
	if not ledger.append_resolved("m1", 10, 16, -16, 999, 100, 1001)["ok"]:
		errors.append("resolved rejeitado")
	var audit: Dictionary = ledger.verify_chain()
	if not audit["ok"] or int(audit["elos"][10]) != 1016:
		errors.append("ELO ou cadeia inválida")
	return {"ok": errors.is_empty(), "errors": errors}

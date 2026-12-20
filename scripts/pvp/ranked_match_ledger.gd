class_name RankedMatchLedger
extends RefCounted

const SAVE_PATH: String = "user://olympus_ranked_ledger.json"
const LEDGER_VERSION: int = 1

var _entries: Array[Dictionary] = []

func _init() -> void:
	_load()
	if _entries.is_empty():
		_append_entry("genesis", {"ledger_version": LEDGER_VERSION})

func create_match(match_id: String, rules: Dictionary) -> bool:
	if match_id.strip_edges().is_empty() or _find_match(match_id) != null:
		return false
	_append_entry("match_created", {"match_id": match_id, "rules": rules.duplicate(true), "state": "created"})
	return true

func submit_result(match_id: String, player_id: String, outcome: String, replay_hash: String) -> bool:
	if _find_match(match_id) == null or player_id.strip_edges().is_empty():
		return false
	if outcome not in ["victory", "defeat", "draw", "abandoned"] or replay_hash.strip_edges().is_empty():
		return false
	_append_entry("result_submitted", {"match_id": match_id, "player_id": player_id, "outcome": outcome, "replay_hash": replay_hash, "state": "provisional"})
	return true

func open_dispute(match_id: String, player_id: String, reason: String, evidence_hash: String) -> bool:
	if _find_match(match_id) == null or reason.strip_edges().is_empty():
		return false
	_append_entry("dispute_opened", {"match_id": match_id, "player_id": player_id, "reason": reason, "evidence_hash": evidence_hash, "state": "disputed"})
	return true

func finalize_match(match_id: String, decision: Dictionary) -> bool:
	if _find_match(match_id) == null or not decision.has("winner"):
		return false
	_append_entry("match_finalized", {"match_id": match_id, "decision": decision.duplicate(true), "state": "finalized"})
	return true

func void_match(match_id: String, reason: String) -> bool:
	if _find_match(match_id) == null or reason.strip_edges().is_empty():
		return false
	_append_entry("match_void", {"match_id": match_id, "reason": reason, "state": "void"})
	return true

func verify_chain() -> bool:
	var previous_hash: String = "0"
	for index: int in range(_entries.size()):
		var entry: Dictionary = _entries[index]
		if int(entry.get("index", -1)) != index or String(entry.get("previous_hash", "")) != previous_hash:
			return false
		var content: Dictionary = entry.duplicate(true)
		content.erase("hash")
		var expected: String = _hash(content)
		if String(entry.get("hash", "")) != expected:
			return false
		previous_hash = expected
	return true

func get_entries() -> Array[Dictionary]:
	return _entries.duplicate(true)

func _append_entry(event_type: String, payload: Dictionary) -> void:
	var entry: Dictionary = {"index": _entries.size(), "previous_hash": "0" if _entries.is_empty() else String(_entries.back().get("hash", "")), "timestamp": Time.get_datetime_string_from_system(true), "event_type": event_type, "payload": payload}
	entry["hash"] = _hash(entry)
	_entries.append(entry)
	_save()

func _hash(value: Dictionary) -> String:
	return JSON.stringify(value, "", false, true).sha256_text()

func _find_match(match_id: String) -> Dictionary:
	for entry: Dictionary in _entries:
		var payload: Dictionary = entry.get("payload", {})
		if String(payload.get("match_id", "")) == match_id:
			return entry
	return {}

func _load() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Array:
		for item: Variant in parsed:
			if item is Dictionary:
				_entries.append(item)

func _save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(_entries, "\t"))

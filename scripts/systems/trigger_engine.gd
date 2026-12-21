class_name TriggerEngine
extends Node

## Motor de gatilhos (triggers) de campanha e cenário (baseado em extraido/trigger2/).

signal trigger_fired(trigger_id: String, payload: Dictionary)

var _triggers: Dictionary = {} # id -> {active, loop, condition: Callable, action: Callable, payload: Dictionary}
var _enabled: bool = true

func set_enabled(enabled: bool) -> void:
	_enabled = enabled

func register_trigger(trigger_id: String, condition: Callable, action: Callable, loop: bool = false, active: bool = true, payload: Dictionary = {}) -> void:
	if trigger_id.is_empty():
		return
	_triggers[trigger_id] = {
		"active": active,
		"loop": loop,
		"condition": condition,
		"action": action,
		"payload": payload,
	}

func set_trigger_active(trigger_id: String, active: bool) -> void:
	if _triggers.has(trigger_id):
		_triggers[trigger_id]["active"] = active

func clear_triggers() -> void:
	_triggers.clear()

func evaluate_all() -> int:
	if not _enabled:
		return 0
	var fired: int = 0
	var keys: Array = _triggers.keys()
	for k: Variant in keys:
		var tid: String = String(k)
		if not _triggers.has(tid):
			continue
		var entry: Dictionary = _triggers[tid]
		if not bool(entry.get("active", false)):
			continue
		var cond: Callable = entry.get("condition", Callable())
		var ok: bool = cond.is_valid() and bool(cond.call())
		if ok:
			if not bool(entry.get("loop", false)):
				entry["active"] = false
			var act: Callable = entry.get("action", Callable())
			if act.is_valid():
				act.call()
			trigger_fired.emit(tid, entry.get("payload", {}))
			fired += 1
	return fired

func _process(_delta: float) -> void:
	evaluate_all()

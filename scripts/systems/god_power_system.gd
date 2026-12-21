class_name GodPowerSystem
extends Node

## Gerenciador de runtime para os 71 poderes divinos de The Titans (extraido/godpowers2/).

signal power_cast(power_id: String, target_pos: Vector3, player_id: int)
signal power_expired(power_id: String, player_id: int)
signal power_granted(power_id: String, player_id: int, charges: int)

const GodPowerCatalogScript = preload("res://scripts/systems/god_power_catalog.gd")

var _catalog: GodPowerCatalog
var _charges: Dictionary = {}   # "player:power_id" -> int
var _cooldowns: Dictionary = {} # "player:power_id" -> float
var _active: Array[Dictionary] = []

func _ready() -> void:
	_catalog = GodPowerCatalogScript.new()
	_catalog.load_catalog()

func _key(player_id: int, power_id: String) -> String:
	return "%d:%s" % [player_id, power_id.to_lower()]

func grant_power(player_id: int, power_id: String, charges: int = 1) -> bool:
	if _catalog == null:
		_catalog = GodPowerCatalogScript.new()
		_catalog.load_catalog()
	var pid: String = power_id.to_lower()
	if not _catalog.has_power(pid):
		return false
	var k: String = _key(player_id, pid)
	_charges[k] = maxi(0, int(_charges.get(k, 0)) + charges)
	power_granted.emit(pid, player_id, int(_charges[k]))
	return true

func can_cast(player_id: int, power_id: String) -> bool:
	var k: String = _key(player_id, power_id)
	return int(_charges.get(k, 0)) > 0 and float(_cooldowns.get(k, 0.0)) <= 0.0

func cast_power(player_id: int, power_id: String, target_pos: Vector3, duration: float = 0.0, cooldown: float = 0.0) -> bool:
	if not can_cast(player_id, power_id):
		return false
	var pid: String = power_id.to_lower()
	var k: String = _key(player_id, pid)
	_charges[k] = int(_charges[k]) - 1
	if cooldown > 0.0:
		_cooldowns[k] = cooldown
	if duration > 0.0:
		_active.append({"id": pid, "player_id": player_id, "remaining": duration})
	power_cast.emit(pid, target_pos, player_id)
	return true

func get_charges(player_id: int, power_id: String) -> int:
	return int(_charges.get(_key(player_id, power_id), 0))

func get_cooldown(player_id: int, power_id: String) -> float:
	return maxf(0.0, float(_cooldowns.get(_key(player_id, power_id), 0.0)))

func _process(delta: float) -> void:
	for k: Variant in _cooldowns.keys():
		var rem: float = float(_cooldowns[k]) - delta
		if rem <= 0.0:
			_cooldowns.erase(k)
		else:
			_cooldowns[k] = rem
	for i: int in range(_active.size() - 1, -1, -1):
		_active[i]["remaining"] = float(_active[i]["remaining"]) - delta
		if float(_active[i]["remaining"]) <= 0.0:
			var done: Dictionary = _active[i]
			_active.remove_at(i)
			power_expired.emit(String(done["id"]), int(done["player_id"]))

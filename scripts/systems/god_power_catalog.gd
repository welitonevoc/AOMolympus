class_name GodPowerCatalog
extends RefCounted

## Catálogo oficial de poderes divinos extraído de extraido/godpowers2/ (The Titans).

const CATALOG_PATH: String = "res://data/god_powers_catalog.json"

var _powers: Dictionary = {}
var _loaded: bool = false

func load_catalog() -> bool:
	if _loaded:
		return true
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return false
	var entries: Array = parsed.get("powers", [])
	for item: Variant in entries:
		if item is Dictionary:
			var pid: String = String(item.get("id", ""))
			if not pid.is_empty():
				_powers[pid] = item
	_loaded = true
	return true

func has_power(power_id: String) -> bool:
	if not _loaded:
		load_catalog()
	return _powers.has(power_id.to_lower())

func get_power(power_id: String) -> Dictionary:
	if not _loaded:
		load_catalog()
	return _powers.get(power_id.to_lower(), {})

func list_power_ids() -> Array[String]:
	if not _loaded:
		load_catalog()
	var ids: Array[String] = []
	for key: Variant in _powers.keys():
		ids.append(String(key))
	ids.sort()
	return ids

func count() -> int:
	if not _loaded:
		load_catalog()
	return _powers.size()

class_name AudioCatalogBridge
extends RefCounted

## Ponte para resolver nomes de SFX de extraido/sounds2/ via data/history_sounds_catalog.json.

const CATALOG_PATH: String = "res://data/history_sounds_catalog.json"

var _by_id: Dictionary = {}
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
	var sounds: Array = parsed.get("sounds", [])
	for item: Variant in sounds:
		if item is Dictionary:
			var sid: String = String(item.get("id", "")).to_lower()
			if not sid.is_empty():
				_by_id[sid] = String(item.get("file", ""))
	_loaded = true
	return true

func resolve_sound_path(sound_name: String) -> String:
	if not _loaded:
		load_catalog()
	var key: String = sound_name.strip_edges().to_lower()
	if _by_id.has(key):
		return String(_by_id[key])
	for k: Variant in _by_id.keys():
		if String(k).contains(key):
			return String(_by_id[k])
	return ""

func count() -> int:
	if not _loaded:
		load_catalog()
	return _by_id.size()

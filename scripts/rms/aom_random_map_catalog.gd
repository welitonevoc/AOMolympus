class_name AomRandomMapCatalog
extends RefCounted
## Catálogo fiel dos 27 Mapas Aleatórios oficiais do Age of Mythology: The Titans.
## Fonte única: res://data/random_maps_catalog.json (gerado de AoM/rm2/randommaps.set,
## AoM/rm2/fastrandom.set, AoM/rm2/*.xml e strings oficiais de AoM/language*.dll).
## Substitui o antigo OlympusRandomMapPresets sem textos ou dados inventados.

const CATALOG_PATH: String = "res://data/random_maps_catalog.json"
const DEFAULT_MAP_ID: String = "mediterranean"

static var _loaded: bool = false
static var _order: Array[String] = []
static var _fast_order: Array[String] = []
static var _maps: Dictionary = {}
static var _random_set: Dictionary = {}
static var _fast_random_set: Dictionary = {}


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_order.clear()
	_fast_order.clear()
	_maps.clear()
	_random_set.clear()
	_fast_random_set.clear()

	if not FileAccess.file_exists(CATALOG_PATH):
		push_warning("AomRandomMapCatalog: arquivo ausente: %s" % CATALOG_PATH)
		return
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		return
	var root: Dictionary = parsed as Dictionary
	if root.get("random_set") is Dictionary:
		_random_set = root["random_set"] as Dictionary
	if root.get("fast_random_set") is Dictionary:
		_fast_random_set = root["fast_random_set"] as Dictionary
		var fm: Variant = _fast_random_set.get("maps", [])
		if fm is Array:
			for raw_id: Variant in (fm as Array):
				_fast_order.append(String(raw_id).strip_edges().to_lower())

	var maps_arr: Variant = root.get("maps", [])
	if maps_arr is Array:
		for raw_entry: Variant in (maps_arr as Array):
			if not (raw_entry is Dictionary):
				continue
			var entry: Dictionary = raw_entry as Dictionary
			var mid: String = String(entry.get("id", "")).strip_edges().to_lower()
			if mid.is_empty():
				continue
			var enriched: Dictionary = entry.duplicate(true)
			# Campos de compatibilidade derivados diretamente dos metadados oficiais
			var details_text: String = String(enriched.get("details", ""))
			enriched["description"] = details_text
			enriched["tagline"] = ""
			enriched["icon"] = String(enriched.get("icon_128", ""))
			enriched["default_biome"] = "mediterranean"
			_maps[mid] = enriched
			_order.append(mid)


static func get_default_preset_id() -> String:
	_ensure_loaded()
	if _maps.has(DEFAULT_MAP_ID):
		return DEFAULT_MAP_ID
	if not _order.is_empty():
		return _order[0]
	return DEFAULT_MAP_ID


static func get_order() -> Array[String]:
	_ensure_loaded()
	return _order


static func get_fast_random_order() -> Array[String]:
	_ensure_loaded()
	return _fast_order


static func get_all_maps() -> Dictionary:
	_ensure_loaded()
	return _maps


static func get_random_set() -> Dictionary:
	_ensure_loaded()
	return _random_set


static func get_fast_random_set() -> Dictionary:
	_ensure_loaded()
	return _fast_random_set


static func resolve_map_id(map_id: String) -> String:
	_ensure_loaded()
	var k: String = map_id.strip_edges().to_lower()
	if _maps.has(k):
		return k
	var spaced: String = k.replace("_", " ")
	if spaced == "megalopolis":
		spaced = "megaopolis"
	if _maps.has(spaced):
		return spaced
	return ""


static func has_map(map_id: String) -> bool:
	return not resolve_map_id(map_id).is_empty()


static func get_map(map_id: String) -> Dictionary:
	_ensure_loaded()
	var resolved: String = resolve_map_id(map_id)
	if not resolved.is_empty():
		return _maps[resolved] as Dictionary
	var fallback: String = get_default_preset_id()
	if _maps.has(fallback):
		return _maps[fallback] as Dictionary
	return {}


static func get_xs_path(map_id: String) -> String:
	var resolved: String = resolve_map_id(map_id)
	if not resolved.is_empty():
		var info: Dictionary = _maps[resolved] as Dictionary
		var p: String = "res://data/rm/%s" % String(info.get("xs_file", "%s.xs" % resolved))
		if FileAccess.file_exists(p):
			return p
	var clean: String = map_id.strip_edges().to_lower()
	var candidates: Array[String] = [
		"res://data/rm/%s.xs" % clean,
		"res://data/rm/%s.xs" % clean.replace("_", " "),
	]
	if clean == "megalopolis" or clean == "megaopolis":
		candidates.append("res://data/rm/megaopolis.xs")
	for c: String in candidates:
		if FileAccess.file_exists(c):
			return c
	return ""


static func get_xml_path(map_id: String) -> String:
	var resolved: String = resolve_map_id(map_id)
	if not resolved.is_empty():
		var info: Dictionary = _maps[resolved] as Dictionary
		var p: String = "res://data/rm/%s" % String(info.get("xml_file", "%s.xml" % resolved))
		if FileAccess.file_exists(p):
			return p
	return ""


static func pick_random_map_id(fast_only: bool = false, map_seed: int = -1) -> String:
	_ensure_loaded()
	var pool: Array[String] = _fast_order if (fast_only and not _fast_order.is_empty()) else _order
	if pool.is_empty():
		return get_default_preset_id()
	var rng := RandomNumberGenerator.new()
	if map_seed >= 0:
		rng.seed = map_seed
	else:
		rng.randomize()
	return pool[rng.randi_range(0, pool.size() - 1)]

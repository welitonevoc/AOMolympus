class_name AomOfficialTables
extends RefCounted

## Tabelas oficiais extraídas de `/sdcard/aom/data/data2.bar` (`techtree101x.xmb`) e `res://data/aom_official/`.

static var _cache: Dictionary = {}
static var active_sea_level: float = -0.3

## Padrão oficial 1v1 do AoM: The Titans (rm2/*.xs)
const MAP_STANDARD_1V1: Dictionary = {
	"arena_size": 258.0,
	"settlements_per_player": 2,
	"starting_gold_mines": 1,
	"starting_gold_amount": 3000.0,
	"starting_berries": 6,
	"starting_forests": 3,
}

## Recursos iniciais oficiais Supremacy (base 250 Alim, 200 Mad, 100 Ouro + modificadores de `techtree101x.xmb`)
const STARTING_RESOURCES_1V1: Dictionary = {
	"food": 250.0,
	"wood": 200.0,
	"gold": 100.0,
	"favor": 0.0,
}

const STARTING_RESOURCES_BY_PANTHEON: Dictionary = {
	"greek": {"food": 250.0, "wood": 155.0, "gold": 100.0, "favor": 0.0},
	"egyptian": {"food": 250.0, "wood": 0.0, "gold": 100.0, "favor": 0.0},
	"norse": {"food": 250.0, "wood": 100.0, "gold": 150.0, "favor": 0.0},
	"atlantean": {"food": 325.0, "wood": 200.0, "gold": 125.0, "favor": 0.0},
	"chinese": {"food": 250.0, "wood": 200.0, "gold": 100.0, "favor": 0.0},
	"aztec": {"food": 250.0, "wood": 200.0, "gold": 100.0, "favor": 0.0},
}

## Unidades iniciais oficiais por civilização (`techtree101x.xmb`, além de 1 Town Center e 4 Torres do `.xs`)
const STARTING_UNITS_BY_PANTHEON: Dictionary = {
	"greek": ["villager", "villager", "villager", "scout"],
	"egyptian": ["villager", "villager", "hero", "priest"],
	"norse": ["villager", "villager", "ox_cart", "infantry"],
	"atlantean": ["villager", "villager", "scout", "scout", "scout"],
	"chinese": ["villager", "villager", "villager", "scout"],
	"aztec": ["villager", "villager", "villager", "scout"],
}


static func set_active_sea_level(level: float) -> void:
	active_sea_level = level


static func get_active_sea_level() -> float:
	return active_sea_level


static func get_starting_resources(pantheon_id: String) -> Dictionary:
	var key: String = pantheon_id.to_lower().strip_edges()
	if STARTING_RESOURCES_BY_PANTHEON.has(key):
		return STARTING_RESOURCES_BY_PANTHEON[key].duplicate()
	return STARTING_RESOURCES_1V1.duplicate()


static func get_starting_units(pantheon_id: String, major_god_id: String = "") -> Array:
	var key: String = pantheon_id.to_lower().strip_edges()
	var units: Array = STARTING_UNITS_BY_PANTHEON.get(key, STARTING_UNITS_BY_PANTHEON["greek"]).duplicate()
	var mg: String = major_god_id.to_lower().strip_edges()
	if key == "egyptian" and mg == "set":
		units.append("scout") # Hiena de Set inicial (`Set Age 1 Critter`)
	return units


static func get_table(table_name: String) -> Dictionary:
	if _cache.has(table_name):
		return _cache[table_name]
	var path: String = "res://data/aom_official/%s.json" % table_name
	if not FileAccess.file_exists(path):
		return {}
	var fa := FileAccess.open(path, FileAccess.READ)
	if fa == null:
		return {}
	var parsed: Variant = JSON.parse_string(fa.get_as_text())
	fa.close()
	if parsed is Dictionary:
		_cache[table_name] = parsed
		return parsed
	return {}


static func clear_cache() -> void:
	_cache.clear()

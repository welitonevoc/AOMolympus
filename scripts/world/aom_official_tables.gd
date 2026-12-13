class_name AomOfficialTables
extends RefCounted

## Carregador sob demanda das tabelas oficiais extraídas do AoM em res://data/aom_official/

static var _cache: Dictionary = {}
static var active_sea_level: float = -0.3

## Padrão oficial 1v1 do AoM: The Titans (Extraido/rm2/*.xs) adaptado para mobile
const MAP_STANDARD_1V1: Dictionary = {
	"arena_size": 220.0,
	"settlements_per_player": 2,
	"starting_gold_mines": 1,
	"starting_gold_amount": 3000.0,
	"starting_berries": 6,
	"starting_forests": 3,
}

## Recursos iniciais oficiais 1v1 (Era Arcaica)
const STARTING_RESOURCES_1V1: Dictionary = {
	"food": 300.0,
	"wood": 200.0,
	"gold": 100.0,
	"favor": 0.0,
}

## Unidades iniciais oficiais por civilização (além de 1 Town Center)
const STARTING_UNITS_BY_PANTHEON: Dictionary = {
	"greek": ["villager", "villager", "villager", "scout"],
	"egyptian": ["villager", "villager", "villager", "hero", "priest"],
	"norse": ["villager", "villager", "villager", "infantry"],
	"atlantean": ["villager", "villager", "scout", "scout", "scout"],
}


static func set_active_sea_level(level: float) -> void:
	active_sea_level = level


static func get_active_sea_level() -> float:
	return active_sea_level


static func get_starting_units(pantheon_id: String) -> Array:
	var key: String = pantheon_id.to_lower()
	if STARTING_UNITS_BY_PANTHEON.has(key):
		return STARTING_UNITS_BY_PANTHEON[key]
	return STARTING_UNITS_BY_PANTHEON["greek"]


static func get_table(table_name: String) -> Dictionary:
	if _cache.has(table_name):
		return _cache[table_name]
	var path := "res://data/aom_official/%s.json" % table_name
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

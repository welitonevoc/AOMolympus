class_name AomOfficialTables
extends RefCounted

## Carregador sob demanda das tabelas oficiais extraídas do AoM em res://data/aom_official/

static var _cache: Dictionary = {}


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

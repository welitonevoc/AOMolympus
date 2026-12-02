class_name AomUiThemeLoader
extends RefCounted

## Carrega o mapa de texturas de UI em res://assets/ui/aom/ui_texture_map.json

static var _map: Dictionary = {}
static var _loaded: bool = false


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var path := "res://assets/ui/aom/ui_texture_map.json"
	if not FileAccess.file_exists(path):
		return
	var fa := FileAccess.open(path, FileAccess.READ)
	if fa == null:
		return
	var parsed: Variant = JSON.parse_string(fa.get_as_text())
	fa.close()
	if parsed is Dictionary:
		_map = parsed


static func get_ui_texture(section: String, culture: String = "", key: String = "") -> Texture2D:
	_ensure_loaded()
	if not _map.has(section):
		return null
	var node: Variant = _map[section]
	if not culture.is_empty() and node is Dictionary and node.has(culture):
		node = node[culture]
	if not key.is_empty() and node is Dictionary and node.has(key):
		node = node[key]
	if node is String and String(node).begins_with("res://") and ResourceLoader.exists(String(node)):
		return load(String(node)) as Texture2D
	return null

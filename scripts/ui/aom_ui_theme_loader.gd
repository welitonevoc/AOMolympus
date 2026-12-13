class_name AomUiThemeLoader
extends RefCounted

## Carrega o mapa de texturas de UI em res://assets/ui/aom/ui_texture_map.json

static var _map: Dictionary = {}
static var _loaded: bool = false

## Artes épicas dedicadas dos menus padrão Olympus (Nano Banana)
const OLYMPUS_MENU_ART: Dictionary = {
	"title": "res://assets/ui/menus/title_bg_olympus.jpg",
	"pre_game": "res://assets/ui/menus/pre_game_bg_olympus.jpg",
	"lobby": "res://assets/ui/menus/lobby_bg_olympus.jpg",
	"emblem": "res://assets/ui/menus/olympus_emblem.jpg",
}


static func get_menu_artwork(key: String) -> Texture2D:
	var path: String = String(OLYMPUS_MENU_ART.get(key, ""))
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


static func apply_olympus_menu_backdrop(parent: Control, key: String, dim_alpha: float = 0.30) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = "OlympusMenuBackdrop_" + key
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.texture = get_menu_artwork(key)
	parent.add_child(rect)
	parent.move_child(rect, 0)
	if dim_alpha > 0.0:
		var dim := ColorRect.new()
		dim.name = "OlympusMenuDim_" + key
		dim.set_anchors_preset(Control.PRESET_FULL_RECT)
		dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dim.color = Color(0.03, 0.04, 0.07, clampf(dim_alpha, 0.0, 0.85))
		parent.add_child(dim)
		parent.move_child(dim, 1)
	return rect


static func make_olympus_panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.11, 0.90)
	sb.border_color = Color(0.83, 0.67, 0.31, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	return sb


static func make_olympus_button_style(is_primary: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.55, 0.39, 0.12, 0.95) if is_primary else Color(0.09, 0.12, 0.19, 0.92)
	sb.border_color = Color(0.96, 0.82, 0.44, 1.0) if is_primary else Color(0.75, 0.60, 0.28, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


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

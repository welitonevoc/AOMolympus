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
	"panel_frame": "res://assets/ui/menus/ui_panel_frame_olympus.jpg",
	"btn_primary": "res://assets/ui/menus/ui_button_primary_olympus.jpg",
	"btn_secondary": "res://assets/ui/menus/ui_button_secondary_olympus.jpg",
	"hud_bottom": "res://assets/ui/menus/hud_bar_bottom_olympus.jpg",
	"hud_top": "res://assets/ui/menus/hud_topbar_olympus.jpg",
	"hud_portrait": "res://assets/ui/menus/hud_portrait_frame_olympus.jpg",
}

const OLYMPUS_FONT_PATH: String = "res://assets/fonts/olympus_ancient.ttf"
static var _olympus_font: Font = null


static func get_olympus_font() -> Font:
	if _olympus_font != null:
		return _olympus_font
	if ResourceLoader.exists(OLYMPUS_FONT_PATH):
		_olympus_font = load(OLYMPUS_FONT_PATH) as Font
	if _olympus_font == null and FileAccess.file_exists(OLYMPUS_FONT_PATH):
		var ff := FontFile.new()
		if ff.load_dynamic_font(ProjectSettings.globalize_path(OLYMPUS_FONT_PATH)) == OK:
			_olympus_font = ff
	return _olympus_font


static var _art_cache: Dictionary = {}


static func get_menu_artwork(key: String) -> Texture2D:
	if _art_cache.has(key):
		return _art_cache[key] as Texture2D
	var path: String = String(OLYMPUS_MENU_ART.get(key, ""))
	if path.is_empty():
		return null
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var raw_img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if raw_img != null and not raw_img.is_empty():
			tex = ImageTexture.create_from_image(raw_img)
	if tex != null and key in ["panel_frame", "btn_primary", "btn_secondary"]:
		var img: Image = tex.get_image()
		if img != null and not img.is_empty():
			if key == "panel_frame":
				img.resize(256, 256, Image.INTERPOLATE_LANCZOS)
			else:
				img.resize(384, 96, Image.INTERPOLATE_LANCZOS)
			tex = ImageTexture.create_from_image(img)
	if tex != null:
		_art_cache[key] = tex
	return tex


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


static func make_olympus_panel_style() -> StyleBox:
	var tex: Texture2D = get_menu_artwork("panel_frame")
	if tex != null:
		var sbt := StyleBoxTexture.new()
		sbt.texture = tex
		sbt.texture_margin_left = 34.0
		sbt.texture_margin_right = 34.0
		sbt.texture_margin_top = 34.0
		sbt.texture_margin_bottom = 34.0
		sbt.content_margin_left = 40.0
		sbt.content_margin_right = 40.0
		sbt.content_margin_top = 38.0
		sbt.content_margin_bottom = 38.0
		sbt.modulate_color = Color(1.0, 1.0, 1.0, 0.96)
		return sbt
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.07, 0.11, 0.90)
	sb.border_color = Color(0.83, 0.67, 0.31, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(14)
	return sb


static func make_olympus_button_style(is_primary: bool = false, is_hover: bool = false) -> StyleBox:
	var key: String = "btn_primary" if is_primary else "btn_secondary"
	var tex: Texture2D = get_menu_artwork(key)
	if tex != null:
		var sbt := StyleBoxTexture.new()
		sbt.texture = tex
		sbt.texture_margin_left = 26.0
		sbt.texture_margin_right = 26.0
		sbt.texture_margin_top = 14.0
		sbt.texture_margin_bottom = 14.0
		sbt.content_margin_left = 22.0
		sbt.content_margin_right = 22.0
		sbt.content_margin_top = 12.0
		sbt.content_margin_bottom = 12.0
		sbt.modulate_color = Color(1.15, 1.12, 1.04, 1.0) if is_hover else Color(1.0, 1.0, 1.0, 0.98)
		return sbt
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


static func build_olympus_theme() -> Theme:
	var t := Theme.new()
	var font: Font = get_olympus_font()
	if font != null:
		t.default_font = font
		t.default_font_size = 15
	t.set_stylebox("panel", "PanelContainer", make_olympus_panel_style())
	t.set_stylebox("panel", "Panel", make_olympus_panel_style())
	t.set_stylebox("normal", "Button", make_olympus_button_style(false, false))
	t.set_stylebox("hover", "Button", make_olympus_button_style(false, true))
	t.set_stylebox("pressed", "Button", make_olympus_button_style(true, false))
	t.set_color("font_color", "Button", Color("#fef3c7"))
	t.set_color("font_hover_color", "Button", Color("#ffffff"))
	t.set_color("font_pressed_color", "Button", Color("#1c1204"))
	t.set_color("font_color", "Label", Color("#f8f3e3"))
	return t


## Efeitos animados em tempo real (60 FPS, leve p/ mobile) para o fundo do Menu Principal:
## câmera viva (Ken Burns), brasas douradas subindo e relâmpagos periódicos de Zeus.
static func attach_olympus_live_fx(parent: Control, hero_rect: TextureRect) -> void:
	if parent == null or hero_rect == null:
		return

	# 1. Câmera viva cinematográfica (zoom + pan lento contínuo)
	hero_rect.pivot_offset = Vector2(640.0, 360.0)
	hero_rect.scale = Vector2(1.04, 1.04)
	var cam_tween: Tween = parent.create_tween().set_loops()
	cam_tween.tween_property(hero_rect, "scale", Vector2(1.10, 1.10), 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tween.parallel().tween_property(hero_rect, "position", Vector2(-18.0, -8.0), 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tween.tween_property(hero_rect, "scale", Vector2(1.04, 1.04), 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cam_tween.parallel().tween_property(hero_rect, "position", Vector2(0.0, 0.0), 14.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 2. Brasas douradas subindo (CPUParticles2D leve, sem bloquear toque)
	var embers := CPUParticles2D.new()
	embers.name = "OlympusGoldenEmbers"
	embers.amount = 36
	embers.lifetime = 6.5
	embers.preprocess = 3.0
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(720.0, 40.0)
	embers.position = Vector2(640.0, 760.0)
	embers.direction = Vector2(0.12, -1.0)
	embers.spread = 22.0
	embers.gravity = Vector2(4.0, -14.0)
	embers.initial_velocity_min = 24.0
	embers.initial_velocity_max = 62.0
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 5.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.85, 0.35, 0.0))
	grad.add_point(0.25, Color(1.0, 0.82, 0.30, 0.75))
	grad.add_point(0.75, Color(1.0, 0.65, 0.20, 0.45))
	grad.set_color(1, Color(1.0, 0.55, 0.15, 0.0))
	embers.color_ramp = grad
	parent.add_child(embers)

	# 3. Relâmpagos periódicos de Zeus iluminando as nuvens do Olimpo
	var flash := ColorRect.new()
	flash.name = "OlympusLightningFlash"
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.color = Color(0.84, 0.92, 1.0, 0.0)
	parent.add_child(flash)

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var bolt_timer := Timer.new()
	bolt_timer.name = "OlympusLightningTimer"
	bolt_timer.one_shot = false
	bolt_timer.wait_time = rng.randf_range(4.5, 8.5)
	bolt_timer.autostart = true
	bolt_timer.timeout.connect(func() -> void:
		if not is_instance_valid(flash) or not is_instance_valid(parent):
			return
		var ft: Tween = parent.create_tween()
		ft.tween_property(flash, "color:a", 0.22, 0.05)
		ft.tween_property(flash, "color:a", 0.03, 0.09)
		ft.tween_property(flash, "color:a", 0.14, 0.04)
		ft.tween_property(flash, "color:a", 0.0, 0.32)
		bolt_timer.wait_time = rng.randf_range(4.5, 9.0)
	)
	parent.add_child(bolt_timer)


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

class_name UIStrategicMapDialog
extends PanelContainer

## Mapa estratégico ampliado (equivalente a uistrategicmap.xmb).

signal closed()

var _map_rect: TextureRect
var _caption_label: Label

func _ready() -> void:
	custom_minimum_size = Vector2(560.0, 420.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.13, 0.92)
	style.border_color = Color("#d4a843")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	add_theme_stylebox_override("panel", style)
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var title := Label.new()
	title.text = "MAPA ESTRATÉGICO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(title)

	_map_rect = TextureRect.new()
	_map_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(_map_rect)

	_caption_label = Label.new()
	_caption_label.text = ""
	_caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_caption_label)

	var btn_close := Button.new()
	btn_close.text = "FECHAR"
	btn_close.custom_minimum_size.y = 42
	btn_close.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(btn_close)

func set_map_texture(tex: Texture2D, caption: String = "") -> void:
	_map_rect.texture = tex
	_caption_label.text = caption

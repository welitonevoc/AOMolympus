class_name UIDefaultLoadingScreen
extends Control

## Tela de carregamento padrão (equivalente a uidefaultloading.xmb).

var _title_label: Label
var _status_label: Label
var _tip_label: Label
var _progress_bar: ProgressBar

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0b2620")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var artwork := TextureRect.new()
	var art_path: String = "res://assets/images/loading_titans.png"
	if ResourceLoader.exists(art_path):
		artwork.texture = load(art_path) as Texture2D
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(artwork)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520.0, 220.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	panel.add_child(root)

	_title_label = Label.new()
	_title_label.text = "CARREGANDO PARTIDA..."
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 22)
	_title_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_title_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.custom_minimum_size.y = 18
	root.add_child(_progress_bar)

	_status_label = Label.new()
	_status_label.text = "Preparando mapa e unidades..."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_status_label)

	_tip_label = Label.new()
	_tip_label.text = "Dica: proteja seus aldeões no início da Era Arcaica."
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_label.add_theme_font_size_override("font_size", 13)
	_tip_label.add_theme_color_override("font_color", Color("#b69a61"))
	root.add_child(_tip_label)

func set_loading_state(title_text: String, progress_pct: float, status_text: String, tip_text: String = "") -> void:
	_title_label.text = title_text
	_progress_bar.value = clampf(progress_pct, 0.0, 100.0)
	_status_label.text = status_text
	if not tip_text.is_empty():
		_tip_label.text = tip_text

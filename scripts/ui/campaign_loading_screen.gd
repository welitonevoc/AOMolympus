class_name CampaignLoadingScreen
extends Control

## Tela original de carregamento de campanha (extraido/data2/uicampaignloading.xmb).

var _titulo_label: Label
var _progresso: ProgressBar

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_montar_ui()

func _montar_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_tex := load("res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png") as Texture2D
	if bg_tex != null:
		bg.texture = bg_tex
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.custom_minimum_size = Vector2(460.0, 140.0)
	root.offset_left = -230.0
	root.offset_top = -70.0
	root.offset_right = 230.0
	root.offset_bottom = 70.0
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	_titulo_label = Label.new()
	_titulo_label.text = "Carregando missão..."
	_titulo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo_label.add_theme_font_size_override("font_size", 20)
	_titulo_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_titulo_label)

	_progresso = ProgressBar.new()
	_progresso.min_value = 0.0
	_progresso.max_value = 100.0
	_progresso.value = 0.0
	root.add_child(_progresso)

func atualizar(texto: String, valor: float) -> void:
	if _titulo_label != null:
		_titulo_label.text = texto
	if _progresso != null:
		_progresso.value = clamp(valor, 0.0, 100.0)

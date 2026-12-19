class_name MPLaunchScreen
extends Control

## Tela original de inicio da partida multiplayer (extraido/data2/uimplaunchscreen.xmb).

signal cancelar_solicitado()

var _status_label: Label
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
	root.custom_minimum_size = Vector2(420.0, 200.0)
	root.offset_left = -210.0
	root.offset_top = -100.0
	root.offset_right = 210.0
	root.offset_bottom = 100.0
	root.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	_status_label = Label.new()
	_status_label.text = "Aguardando jogadores..."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 18)
	_status_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_status_label)

	_progresso = ProgressBar.new()
	_progresso.min_value = 0.0
	_progresso.max_value = 100.0
	_progresso.value = 0.0
	root.add_child(_progresso)

	var btn := Button.new()
	btn.text = "CANCELAR"
	btn.custom_minimum_size = Vector2(160.0, 38.0)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color8(18, 44, 66))
	btn.add_theme_constant_override("outline_size", 0)
	btn.focus_mode = Control.FOCUS_NONE
	var tex := load("res://assets/textures/ui/aom_original/ui_pregame_button.png") as Texture2D
	if tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(0.0, 0.0, tex.get_width() * 0.68, tex.get_height() * 0.5)
		var style := StyleBoxTexture.new()
		style.texture = atlas
		style.texture_margin_left = 10.0
		style.texture_margin_right = 10.0
		style.texture_margin_top = 4.0
		style.texture_margin_bottom = 4.0
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("focus", style)
	btn.pressed.connect(func() -> void: cancelar_solicitado.emit())
	root.add_child(btn)

func atualizar_status(texto: String, valor_progresso: float) -> void:
	if _status_label != null:
		_status_label.text = texto
	if _progresso != null:
		_progresso.value = clamp(valor_progresso, 0.0, 100.0)

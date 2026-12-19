class_name CampaignSetupScreen
extends Control

## Tela original de configuracao de missao de campanha (extraido/data2/uicampaignsetup.xmb).

signal iniciar_solicitado(dificuldade: String)
signal voltar_solicitado()

var _dificuldade_opt: OptionButton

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
	root.custom_minimum_size = Vector2(400.0, 220.0)
	root.offset_left = -200.0
	root.offset_top = -110.0
	root.offset_right = 200.0
	root.offset_bottom = 110.0
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var titulo := Label.new()
	titulo.text = "CONFIGURAR CAMPANHA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 18)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)

	_dificuldade_opt = OptionButton.new()
	_dificuldade_opt.add_item("Fácil")
	_dificuldade_opt.add_item("Moderado")
	_dificuldade_opt.add_item("Difícil")
	_dificuldade_opt.add_item("Titã")
	_dificuldade_opt.selected = 1
	root.add_child(_dificuldade_opt)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 12)
	root.add_child(botoes)

	_add_btn(botoes, "INICIAR", _on_iniciar)
	_add_btn(botoes, "VOLTAR", func() -> void: voltar_solicitado.emit())

func _on_iniciar() -> void:
	iniciar_solicitado.emit(_dificuldade_opt.get_item_text(_dificuldade_opt.selected))

func _add_btn(parent: HBoxContainer, texto: String, acao: Callable) -> void:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(140.0, 38.0)
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color8(18, 44, 66))
	btn.add_theme_color_override("font_hover_color", Color8(10, 28, 48))
	btn.add_theme_constant_override("outline_size", 0)
	btn.focus_mode = Control.FOCUS_NONE
	var n := _estilo_botao("ui_pregame_button.png")
	var h := _estilo_botao("ui_pregame_button_rollover.png")
	var p := _estilo_botao("ui_pregame_button_clicked.png")
	if n != null:
		btn.add_theme_stylebox_override("normal", n)
		btn.add_theme_stylebox_override("focus", n)
	if h != null:
		btn.add_theme_stylebox_override("hover", h)
	if p != null:
		btn.add_theme_stylebox_override("pressed", p)
	btn.pressed.connect(acao)
	parent.add_child(btn)

func _estilo_botao(arquivo: String) -> StyleBox:
	var path := "res://assets/textures/ui/aom_original/" + arquivo
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(0.0, 0.0, tex.get_width() * 0.68, tex.get_height() * 0.5)
	var style := StyleBoxTexture.new()
	style.texture = atlas
	style.texture_margin_left = 10.0
	style.texture_margin_right = 10.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	return style

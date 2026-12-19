class_name MPESOLobbyScreen
extends Control

## Tela original Lobby Online / ESO (baseada em extraido/data2/uimpeso.xmb).

signal criar_sala_solicitado()
signal entrar_sala_solicitado()
signal voltar_solicitado()

var _lista_salas: ItemList
var _chat_log: RichTextLabel
var _chat_input: LineEdit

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
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24.0
	root.offset_top = 20.0
	root.offset_right = -24.0
	root.offset_bottom = -20.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var titulo := Label.new()
	titulo.text = "ENSEMBLE STUDIOS ONLINE (ESO)"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)

	_lista_salas = ItemList.new()
	_lista_salas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_lista_salas)

	_chat_log = RichTextLabel.new()
	_chat_log.custom_minimum_size = Vector2(0.0, 120.0)
	_chat_log.scroll_following = true
	root.add_child(_chat_log)

	var chat_row := HBoxContainer.new()
	chat_row.add_theme_constant_override("separation", 8)
	root.add_child(chat_row)

	_chat_input = LineEdit.new()
	_chat_input.placeholder_text = "Mensagem..."
	_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_row.add_child(_chat_input)

	_add_btn(chat_row, "ENVIAR", _on_enviar_chat)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 12)
	root.add_child(botoes)

	_add_btn(botoes, "CRIAR SALA", func() -> void: criar_sala_solicitado.emit())
	_add_btn(botoes, "ENTRAR", func() -> void: entrar_sala_solicitado.emit())
	_add_btn(botoes, "VOLTAR", func() -> void: voltar_solicitado.emit())

func _on_enviar_chat() -> void:
	var msg := _chat_input.text.strip_edges()
	if msg.is_empty():
		return
	_chat_log.append_text("[color=#f3e5bd]Você:[/color] " + msg + "\n")
	_chat_input.text = ""

func _add_btn(parent: HBoxContainer, texto: String, acao: Callable) -> void:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(130.0, 36.0)
	btn.add_theme_font_size_override("font_size", 11)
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

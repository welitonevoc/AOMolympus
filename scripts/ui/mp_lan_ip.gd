class_name MPLanIPScreen
extends Control

## Tela original LAN / IP Direto (baseada em extraido/data2/uimplanip.xmb).

signal host_solicitado()
signal entrar_solicitado(ip: String)
signal atualizar_solicitado()
signal cancelar_solicitado()

var _ip_input: LineEdit
var _lista_salas: ItemList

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
	root.custom_minimum_size = Vector2(560.0, 380.0)
	root.offset_left = -280.0
	root.offset_top = -190.0
	root.offset_right = 280.0
	root.offset_bottom = 190.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var titulo := Label.new()
	titulo.text = "LAN / IP DIRETO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)

	_lista_salas = ItemList.new()
	_lista_salas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista_salas.custom_minimum_size = Vector2(560.0, 180.0)
	root.add_child(_lista_salas)

	var ip_row := HBoxContainer.new()
	ip_row.add_theme_constant_override("separation", 8)
	root.add_child(ip_row)

	var ip_lbl := Label.new()
	ip_lbl.text = "IP:"
	ip_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	ip_row.add_child(ip_lbl)

	_ip_input = LineEdit.new()
	_ip_input.placeholder_text = "127.0.0.1"
	_ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ip_row.add_child(_ip_input)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 8)
	root.add_child(botoes)

	_add_btn(botoes, "HOST", func() -> void: host_solicitado.emit())
	_add_btn(botoes, "ENTRAR", func() -> void: entrar_solicitado.emit(_ip_input.text.strip_edges()))
	_add_btn(botoes, "ATUALIZAR", func() -> void: atualizar_solicitado.emit())
	_add_btn(botoes, "CONECTAR", func() -> void: entrar_solicitado.emit(_ip_input.text.strip_edges()))
	_add_btn(botoes, "CANCELAR", func() -> void: cancelar_solicitado.emit())

func _add_btn(parent: HBoxContainer, texto: String, acao: Callable) -> void:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(102.0, 36.0)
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

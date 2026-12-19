class_name TitansMenuOverlay
extends Control

## Overlay do menu original de Age of Mythology: The Titans.
##
## Componente de UI independente: canvas 1024x768 com escala uniforme,
## area segura, alvos de toque >= 48 px e 7 botoes principais mais submenus
## originais (Aprender, Campanha, Um jogador, Multijogador, Opcoes, Mais, Sair).
##
## Pode ser instanciado como filho de scenes/title_screen.tscn e ativado/
## desativado independentemente do menu existente em title_screen.gd.

signal menu_opcao_selecionada(opcao: String)
signal tutorial_solicitado()
signal campanha_solicitada()
signal um_jogador_solicitado()
signal multiplayer_solicitado()
signal opcoes_solicitada()
signal mais_solicitado()
signal sair_solicitado()

const CANVAS_LARGURA: float = 1024.0
const CANVAS_ALTURA: float = 768.0
const BOTAO_LARGURA: float = 174.0
const BOTAO_ALTURA_MINIMA: float = 48.0

var _canvas: Control
var _painel_botoes: Control
var _submenus: Dictionary = {}
var _visivel: bool = true

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_montar_canvas()
	_montar_botoes_principais()
	_montar_submenus()
	_aplicar_area_segura()
	esconder_submenus()
	mostrar_menu_principal()

func _montar_canvas() -> void:
	_canvas = Control.new()
	_canvas.name = "TitansMenuCanvas"
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.z_index = 25
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)

	var fundo := TextureRect.new()
	fundo.name = "TitansMenuBackground"
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(fundo)

	var titulo := Label.new()
	titulo.name = "TitansMenuTitle"
	titulo.text = "AGE OF MYTHOLOGY"
	titulo.z_index = 30
	titulo.anchor_left = 0.25
	titulo.anchor_top = 0.055
	titulo.anchor_right = 0.75
	titulo.anchor_bottom = 0.19
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 32)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	titulo.add_theme_color_override("font_outline_color", Color("#24180d"))
	titulo.add_theme_constant_override("outline_size", 4)
	titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(titulo)

	var expansao := Label.new()
	expansao.name = "TitansMenuExpansion"
	expansao.text = "THE TITANS"
	expansao.anchor_left = 0.25
	expansao.anchor_top = 0.19
	expansao.anchor_right = 0.75
	expansao.anchor_bottom = 0.25
	expansao.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	expansao.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	expansao.add_theme_font_size_override("font_size", 20)
	expansao.add_theme_color_override("font_color", Color("#f3e5bd"))
	expansao.add_theme_color_override("font_outline_color", Color("#24180d"))
	expansao.add_theme_constant_override("outline_size", 3)
	expansao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(expansao)

	_painel_botoes = Control.new()
	_painel_botoes.name = "TitansMenuOptionsPanel"
	_painel_botoes.anchor_left = 400.0 / CANVAS_LARGURA
	_painel_botoes.anchor_top = 310.0 / CANVAS_ALTURA
	_painel_botoes.anchor_right = 620.0 / CANVAS_LARGURA
	_painel_botoes.anchor_bottom = 620.0 / CANVAS_ALTURA
	_painel_botoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_painel_botoes)

func _montar_botoes_principais() -> void:
	var botoes: Array[Dictionary] = [
		{"rotulo": "APRENDER A JOGAR", "y": 325.0},
		{"rotulo": "CAMPANHA", "y": 365.0},
		{"rotulo": "UM JOGADOR", "y": 405.0},
		{"rotulo": "MULTIJOGADOR", "y": 445.0},
		{"rotulo": "OPÇÕES", "y": 485.0},
		{"rotulo": "MAIS", "y": 525.0},
		{"rotulo": "SAIR", "y": 573.0},
	]

	for b in botoes:
		var btn := Button.new()
		btn.text = b["rotulo"]
		btn.name = "TitansBtn_" + b["rotulo"].replace(" ", "_")
		btn.anchor_left = 417.0 / CANVAS_LARGURA
		btn.anchor_top = b["y"] / CANVAS_ALTURA
		btn.anchor_right = (417.0 + BOTAO_LARGURA) / CANVAS_LARGURA
		btn.anchor_bottom = (b["y"] + BOTAO_ALTURA_MINIMA) / CANVAS_ALTURA
		_aplicar_estilo_botao_original(btn)
		btn.pressed.connect(Callable(self, "_on_botao_principal").bind(b["rotulo"]))
		_painel_botoes.add_child(btn)

func _montar_submenus() -> void:
	_submenus["aprender"] = _criar_submenu("APRENDER A JOGAR", [
		{"rotulo": "TUTORIAL"},
		{"rotulo": "CINEMÁTICA NÓRDICA"},
		{"rotulo": "CINEMÁTICA EGÍPCIA"},
		{"rotulo": "CINEMÁTICA ATLANTE"},
	])
	_submenus["campanha"] = _criar_submenu("CAMPANHA", [
		{"rotulo": "CAMPANHA DE AGE OF MYTHOLOGY"},
		{"rotulo": "CAMPANHA DE THE TITANS"},
		{"rotulo": "CARREGAR JOGO SALVO"},
	])
	_submenus["um_jogador"] = _criar_submenu("UM JOGADOR", [
		{"rotulo": "MAPA ALEATÓRIO"},
		{"rotulo": "CAMPANHA"},
		{"rotulo": "CARREGAR CENÁRIO"},
		{"rotulo": "JOGOS GRAVADOS"},
	])
	_submenus["multiplayer"] = _criar_submenu("MULTIJOGADOR", [
		{"rotulo": "ONLINE"},
		{"rotulo": "LAN / IP DIRETO"},
		{"rotulo": "CONFIGURAÇÃO RÁPIDA"},
		{"rotulo": "CONFIGURAÇÃO AVANÇADA"},
	])
	_submenus["mais"] = _criar_submenu("MAIS", [
		{"rotulo": "EDITOR"},
		{"rotulo": "HISTÓRIA"},
		{"rotulo": "FILMES"},
		{"rotulo": "SOBRE AGE OF MYTHOLOGY"},
		{"rotulo": "ATUALIZAR AoM"},
	])
	_submenus["filmes"] = _criar_submenu("FILMES", [
		{"rotulo": "CINEMÁTICA DE AGE OF MYTHOLOGY"},
		{"rotulo": "CINEMÁTICA DE THE TITANS"},
		{"rotulo": "CRÉDITOS DE AGE OF MYTHOLOGY"},
		{"rotulo": "CRÉDITOS DE THE TITANS"},
	])

	for chave in _submenus:
		var sub: Control = _submenus[chave] as Control
		_canvas.add_child(sub)
		sub.visible = false

func _criar_submenu(titulo_texto: String, entries: Array[Dictionary]) -> PanelContainer:
	var modal := _criar_modal_base(titulo_texto, 620.0, 500.0)
	var content := modal.get_node("VBox/Content") as VBoxContainer
	for e in entries:
		var btn := Button.new()
		btn.text = e["rotulo"]
		btn.custom_minimum_size = Vector2(520.0, BOTAO_ALTURA_MINIMA)
		_aplicar_estilo_botao_original(btn)
		btn.pressed.connect(Callable(self, "_on_submenu_opcao").bind(e["rotulo"]))
		content.add_child(btn)
	var separador := HSeparator.new()
	content.add_child(separador)
	var voltar := Button.new()
	voltar.text = "VOLTAR"
	voltar.custom_minimum_size = Vector2(520.0, BOTAO_ALTURA_MINIMA)
	_aplicar_estilo_botao_original(voltar)
	voltar.pressed.connect(func(): esconder_submenus(); mostrar_menu_principal())
	content.add_child(voltar)
	return modal

func _criar_modal_base(titulo_texto: String, largura: float, altura: float) -> PanelContainer:
	var modal := PanelContainer.new()
	modal.name = "TitansSubmenu_" + titulo_texto
	modal.set_anchors_preset(Control.PRESET_CENTER)
	modal.custom_minimum_size = Vector2(largura, altura)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 12)
	modal.add_child(vbox)
	var lbl := Label.new()
	lbl.text = titulo_texto
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	lbl.add_theme_color_override("font_outline_color", Color("#24180d"))
	lbl.add_theme_constant_override("outline_size", 2)
	vbox.add_child(lbl)
	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 8)
	vbox.add_child(content)
	return modal

func _aplicar_estilo_botao_original(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#fef3c7"))
	btn.add_theme_color_override("font_hover_color", Color("#fef3c7"))
	btn.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.65))
	btn.add_theme_constant_override("outline_size", 2)
	btn.focus_mode = Control.FOCUS_NONE
	var normal := _estilo_botao("ui_button_main.png")
	var hover := _estilo_botao("ui_button_main_rollover.png")
	var pressed := _estilo_botao("ui_button_main_clicked.png")
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", normal)
	btn.add_theme_stylebox_override("disabled", normal)

func _estilo_botao(arquivo: String) -> StyleBox:
	var caminho := "res://assets/textures/ui/aom_original/" + arquivo
	if ResourceLoader.exists(caminho):
		var tex := load(caminho) as Texture2D
		if tex != null:
			var style := StyleBoxTexture.new()
			style.texture = tex
			style.texture_margin_left = 32.0
			style.texture_margin_right = 32.0
			style.texture_margin_top = 8.0
			style.texture_margin_bottom = 8.0
			style.content_margin_left = 12.0
			style.content_margin_right = 12.0
			style.content_margin_top = 2.0
			style.content_margin_bottom = 2.0
			return style
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.12, 0.10, 0.96)
	style.border_color = Color(0.55, 0.42, 0.22, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)
	return style

func _aplicar_area_segura() -> void:
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x > 0 and safe.size.y > 0:
		var escala_x: float = safe.size.x / CANVAS_LARGURA
		var escala_y: float = safe.size.y / CANVAS_ALTURA
		var escala: float = min(escala_x, escala_y)
		var offset_x: float = (safe.size.x - CANVAS_LARGURA * escala) * 0.5 + safe.position.x
		var offset_y: float = (safe.size.y - CANVAS_ALTURA * escala) * 0.5 + safe.position.y
		anchor_left = offset_x / safe.size.x if safe.size.x > 0 else 0.0
		anchor_top = offset_y / safe.size.y if safe.size.y > 0 else 0.0
		anchor_right = (offset_x + CANVAS_LARGURA * escala) / safe.size.x if safe.size.x > 0 else 1.0
		anchor_bottom = (offset_y + CANVAS_ALTURA * escala) / safe.size.y if safe.size.y > 0 else 1.0

func _on_botao_principal(rotulo: String) -> void:
	menu_opcao_selecionada.emit(rotulo)
	match rotulo:
		"APRENDER A JOGAR": tutorial_solicitado.emit()
		"CAMPANHA": campanha_solicitada.emit()
		"UM JOGADOR": um_jogador_solicitado.emit()
		"MULTIJOGADOR": multiplayer_solicitado.emit()
		"OPÇÕES": opcoes_solicitada.emit()
		"MAIS": mais_solicitado.emit()
		"SAIR": sair_solicitado.emit()

func _on_submenu_opcao(rotulo: String) -> void:
	menu_opcao_selecionada.emit(rotulo)
	match rotulo:
		"TUTORIAL": tutorial_solicitado.emit()
		"CINEMÁTICA NÓRDICA": tutorial_solicitado.emit()
		"CINEMÁTICA EGÍPCIA": tutorial_solicitado.emit()
		"CINEMÁTICA ATLANTE": tutorial_solicitado.emit()
		"CAMPANHA DE AGE OF MYTHOLOGY": campanha_solicitada.emit()
		"CAMPANHA DE THE TITANS": campanha_solicitada.emit()
		"CARREGAR JOGO SALVO": sair_solicitado.emit()
		"MAPA ALEATÓRIO": um_jogador_solicitado.emit()
		"CARREGAR CENÁRIO": tutorial_solicitado.emit()
		"JOGOS GRAVADOS": tutorial_solicitado.emit()
		"ONLINE": tutorial_solicitado.emit()
		"LAN / IP DIRETO": multiplayer_solicitado.emit()
		"CONFIGURAÇÃO RÁPIDA": multiplayer_solicitado.emit()
		"CONFIGURAÇÃO AVANÇADA": multiplayer_solicitado.emit()
		"EDITOR": tutorial_solicitado.emit()
		"HISTÓRIA": tutorial_solicitado.emit()
		"FILMES": mais_solicitado.emit()
		"SOBRE AGE OF MYTHOLOGY": tutorial_solicitado.emit()
		"ATUALIZAR AoM": tutorial_solicitado.emit()
		"CINEMÁTICA DE AGE OF MYTHOLOGY": tutorial_solicitado.emit()
		"CINEMÁTICA DE THE TITANS": tutorial_solicitado.emit()
		"CRÉDITOS DE AGE OF MYTHOLOGY": tutorial_solicitado.emit()
		"CRÉDITOS DE THE TITANS": tutorial_solicitado.emit()

func esconder_submenus() -> void:
	for chave in _submenus:
		(_submenus[chave] as Control).visible = false

func mostrar_menu_principal() -> void:
	esconder_submenus()
	_canvas.visible = true
	_painel_botoes.visible = true

func esconder_tudo() -> void:
	esconder_submenus()
	_canvas.visible = false
	_painel_botoes.visible = false

func esta_visivel() -> bool:
	return _visivel

func alternar_visibilidade(visivel: bool) -> void:
	_visivel = visivel
	if visivel:
		mostrar_menu_principal()
	else:
		esconder_tudo()

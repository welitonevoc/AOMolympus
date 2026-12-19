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
const BOTAO_ALTURA_PRINCIPAL: float = 36.0

var _canvas: Control
var _painel_botoes: VBoxContainer
var _submenus: Dictionary = {}
var _visivel: bool = true
var _lan_screen: MPLanIPScreen
var _login_screen: MPLoginESOScreen
var _eso_screen: MPESOLobbyScreen
var _campaign_screen: CampaignScreen
var _campaign_setup_screen: CampaignSetupScreen
var _campaign_loading_screen: Control
var _options_screen: Control

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.size_changed.connect(_aplicar_area_segura)
	_montar_canvas()
	_montar_botoes_principais()
	_montar_submenus()
	_aplicar_area_segura()
	esconder_submenus()
	mostrar_menu_principal()

func _montar_canvas() -> void:
	_canvas = Control.new()
	_canvas.name = "TitansMenuCanvas"
	_canvas.anchor_left = 0.5
	_canvas.anchor_top = 0.5
	_canvas.anchor_right = 0.5
	_canvas.anchor_bottom = 0.5
	_canvas.offset_left = -256.0
	_canvas.offset_top = -384.0
	_canvas.offset_right = 256.0
	_canvas.offset_bottom = 384.0
	_canvas.z_index = 25
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)

	# Fundo semitransparente do menu original (uipregamenew.json: 395 300 620 680 -> relativo a x=256..768)
	var bg_panel := TextureRect.new()
	bg_panel.name = "BordersBackground"
	bg_panel.z_index = 1
	bg_panel.position = Vector2(395.0 - 256.0, 300.0)
	bg_panel.size = Vector2(620.0 - 395.0, 680.0 - 300.0)
	bg_panel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_panel.stretch_mode = TextureRect.STRETCH_SCALE
	bg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_panel_tex := load("res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png") as Texture2D
	if bg_panel_tex != null:
		bg_panel.texture = bg_panel_tex
	_canvas.add_child(bg_panel)

	# Coluna original de Age of Mythology: The Titans (6 peças + 2 metades do logotipo)
	var pecas_coluna: Array[Dictionary] = [
		{"name": "BordersLeftTop", "arq": "ui_pregame_left_top.png", "pos": Vector2(0.0, 0.0), "z": 3},
		{"name": "BordersRightTop", "arq": "ui_pregame_right_top.png", "pos": Vector2(256.0, 0.0), "z": 3},
		{"name": "BordersLeft", "arq": "ui_pregame_left_middle.png", "pos": Vector2(0.0, 256.0), "z": 3},
		{"name": "BordersRight", "arq": "ui_pregame_right_middle.png", "pos": Vector2(256.0, 256.0), "z": 3},
		{"name": "BordersLeftBottom", "arq": "ui_pregame_left_bottom.png", "pos": Vector2(0.0, 512.0), "z": 3},
		{"name": "BordersRightBottom", "arq": "ui_pregame_right_bottom.png", "pos": Vector2(256.0, 512.0), "z": 3},
		{"name": "BordersLeftTopLogo", "arq": "ui_pregame_aom_titan_logo_left.png", "pos": Vector2(0.0, 0.0), "z": 4},
		{"name": "BordersRightTopLogo", "arq": "ui_pregame_aom_titan_logo_right.png", "pos": Vector2(256.0, 0.0), "z": 4},
	]
	for p in pecas_coluna:
		var path := "res://assets/textures/ui/aom_original/" + String(p["arq"])
		if not ResourceLoader.exists(path):
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		var tr := TextureRect.new()
		tr.name = String(p["name"])
		tr.z_index = int(p["z"])
		tr.position = p["pos"] as Vector2
		tr.size = Vector2(256.0, 256.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.texture = tex
		_canvas.add_child(tr)

	_painel_botoes = VBoxContainer.new()
	_painel_botoes.name = "TitansMenuOptionsPanel"
	_painel_botoes.z_index = 10
	_painel_botoes.position = Vector2(162.0, 330.0)
	_painel_botoes.size = Vector2(172.0, 290.0)
	_painel_botoes.add_theme_constant_override("separation", 6)
	_painel_botoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.add_child(_painel_botoes)

func _montar_botoes_principais() -> void:
	var botoes: Array[Dictionary] = [
		{"rotulo": "APRENDER A JOGAR", "y": 325.0, "sinal": tutorial_solicitado, "submenu": "aprender"},
		{"rotulo": "CAMPANHA", "y": 365.0, "sinal": campanha_solicitada, "submenu": "campanha"},
		{"rotulo": "UM JOGADOR", "y": 405.0, "sinal": um_jogador_solicitado, "submenu": "um_jogador"},
		{"rotulo": "MULTIJOGADOR", "y": 445.0, "sinal": multiplayer_solicitado, "submenu": "multiplayer"},
		{"rotulo": "OPÇÕES", "y": 485.0, "sinal": opcoes_solicitada, "submenu": "options_screen"},
		{"rotulo": "MAIS", "y": 525.0, "sinal": mais_solicitado, "submenu": "mais"},
		{"rotulo": "SAIR", "y": 573.0, "sinal": sair_solicitado, "submenu": ""},
	]

	for b in botoes:
		if String(b["rotulo"]) == "SAIR":
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(0.0, 8.0)
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_painel_botoes.add_child(spacer)
		var btn := Button.new()
		btn.text = b["rotulo"]
		btn.name = "TitansBtn_" + b["rotulo"].replace(" ", "_")
		btn.custom_minimum_size = Vector2(172.0, 36.0)
		_aplicar_estilo_botao_original(btn)
		var sub_key: String = String(b["submenu"])
		var sinal: Signal = b["sinal"] as Signal
		var rotulo: String = String(b["rotulo"])
		if not sub_key.is_empty():
			var cb_sub := func() -> void: mostrar_submenu(sub_key)
			btn.pressed.connect(cb_sub)
		else:
			var cb_sinal := func() -> void: sinal.emit()
			btn.pressed.connect(cb_sinal)
		var cb := func() -> void: menu_opcao_selecionada.emit(rotulo)
		btn.pressed.connect(cb)
		_painel_botoes.add_child(btn)

func _montar_submenus() -> void:
	_submenus["aprender"] = _criar_submenu("APRENDER A JOGAR", [
		{"rotulo": "TUTORIAL", "sinal": tutorial_solicitado},
		{"rotulo": "CINEMÁTICA", "sinal": tutorial_solicitado},
		{"rotulo": "CINEMÁTICA EGÍPCIA", "sinal": tutorial_solicitado},
		{"rotulo": "CINEMÁTICA ATLANTE", "sinal": tutorial_solicitado},
	])
	_submenus["campanha"] = _criar_submenu("CAMPANHA", [
		{"rotulo": "CAMPANHA AoM", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CAMPANHA TITANS", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CARREGAR JOGO", "sinal": um_jogador_solicitado},
	])
	_submenus["um_jogador"] = _criar_submenu("UM JOGADOR", [
		{"rotulo": "MAPA ALEATÓRIO", "sinal": um_jogador_solicitado},
		{"rotulo": "CAMPANHA AoM", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CAMPANHA TITANS", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CARREGAR CENÁRIO", "sinal": um_jogador_solicitado},
		{"rotulo": "CARREGAR JOGO", "sinal": um_jogador_solicitado},
		{"rotulo": "JOGOS GRAVADOS", "sinal": um_jogador_solicitado},
	])
	_campaign_screen = CampaignScreen.new()
	_campaign_screen.visible = false
	_campaign_screen.z_index = 40
	_campaign_screen.missao_selecionada.connect(func(_c: String, _i: int) -> void: _campaign_screen.visible = false; _campaign_setup_screen.visible = true)
	_campaign_screen.voltar_solicitado.connect(func() -> void: _campaign_screen.visible = false; mostrar_submenu("campanha"))
	add_child(_campaign_screen)

	_campaign_setup_screen = CampaignSetupScreen.new()
	_campaign_setup_screen.visible = false
	_campaign_setup_screen.z_index = 40
	_campaign_setup_screen.iniciar_solicitado.connect(func(_d: String) -> void:
		_campaign_setup_screen.visible = false
		_campaign_loading_screen.visible = true
		campanha_solicitada.emit()
	)
	_campaign_setup_screen.voltar_solicitado.connect(func() -> void: _campaign_setup_screen.visible = false; _campaign_screen.visible = true)
	add_child(_campaign_setup_screen)

	var loading_script := preload("res://scripts/ui/campaign_loading_screen.gd")
	_campaign_loading_screen = loading_script.new()
	_campaign_loading_screen.visible = false
	_campaign_loading_screen.z_index = 45
	add_child(_campaign_loading_screen)

	var options_script := preload("res://scripts/ui/options_screen.gd")
	_options_screen = options_script.new()
	_options_screen.visible = false
	_options_screen.z_index = 40
	_options_screen.confirmado.connect(func(_c: Dictionary) -> void: _options_screen.visible = false; mostrar_menu_principal())
	_options_screen.cancelado.connect(func() -> void: _options_screen.visible = false; mostrar_menu_principal())
	add_child(_options_screen)
	_submenus["multiplayer"] = _criar_submenu("MULTIJOGADOR", [
		{"rotulo": "ONLINE", "sinal": multiplayer_solicitado, "submenu": "online_login"},
		{"rotulo": "LAN / IP DIRETO", "sinal": multiplayer_solicitado, "submenu": "lan_ip"},
	])
	_lan_screen = MPLanIPScreen.new()
	_lan_screen.visible = false
	_lan_screen.z_index = 40
	_lan_screen.host_solicitado.connect(func() -> void: multiplayer_solicitado.emit())
	_lan_screen.entrar_solicitado.connect(func(_ip: String) -> void: multiplayer_solicitado.emit())
	_lan_screen.cancelar_solicitado.connect(func() -> void: _lan_screen.visible = false; mostrar_submenu("multiplayer"))
	add_child(_lan_screen)

	_login_screen = MPLoginESOScreen.new()
	_login_screen.visible = false
	_login_screen.z_index = 40
	_login_screen.login_solicitado.connect(func(_u: String) -> void: _login_screen.visible = false; _eso_screen.visible = true)
	_login_screen.cancelar_solicitado.connect(func() -> void: _login_screen.visible = false; mostrar_submenu("multiplayer"))
	add_child(_login_screen)

	_eso_screen = MPESOLobbyScreen.new()
	_eso_screen.visible = false
	_eso_screen.z_index = 40
	_eso_screen.criar_sala_solicitado.connect(func() -> void: multiplayer_solicitado.emit())
	_eso_screen.entrar_sala_solicitado.connect(func() -> void: multiplayer_solicitado.emit())
	_eso_screen.voltar_solicitado.connect(func() -> void: _eso_screen.visible = false; mostrar_submenu("multiplayer"))
	add_child(_eso_screen)
	_submenus["mais"] = _criar_submenu("MAIS", [
		{"rotulo": "JOGOS GRAVADOS", "sinal": tutorial_solicitado},
		{"rotulo": "EDITOR", "sinal": tutorial_solicitado},
		{"rotulo": "HISTÓRIA", "sinal": tutorial_solicitado},
		{"rotulo": "FILMES", "sinal": mais_solicitado, "submenu": "filmes"},
		{"rotulo": "SOBRE O AoM", "sinal": tutorial_solicitado},
		{"rotulo": "ATUALIZAR AoM", "sinal": tutorial_solicitado},
	])
	_submenus["filmes"] = _criar_submenu("FILMES", [
		{"rotulo": "CINEMÁTICA AoM", "sinal": tutorial_solicitado},
		{"rotulo": "CINEMÁTICA TITANS", "sinal": tutorial_solicitado},
		{"rotulo": "CRÉDITOS AoM", "sinal": tutorial_solicitado},
		{"rotulo": "CRÉDITOS TITANS", "sinal": tutorial_solicitado},
	])

	for chave in _submenus:
		var sub: Control = _submenus[chave] as Control
		_canvas.add_child(sub)
		sub.visible = false

func _criar_submenu(titulo_texto: String, entries: Array[Dictionary]) -> Control:
	var modal := _criar_modal_base(titulo_texto, 172.0, 290.0)
	var content := modal.find_child("Content", true, false) as VBoxContainer
	for e in entries:
		var btn := Button.new()
		btn.text = e["rotulo"]
		btn.custom_minimum_size = Vector2(172.0, 34.0)
		_aplicar_estilo_botao_original(btn)
		var sub_key: String = String(e.get("submenu", ""))
		var sinal: Signal = e["sinal"] as Signal
		var rotulo: String = String(e["rotulo"])
		if not sub_key.is_empty():
			var cb_sub := func() -> void: mostrar_submenu(sub_key)
			btn.pressed.connect(cb_sub)
		else:
			var cb_sinal := func() -> void: sinal.emit()
			btn.pressed.connect(cb_sinal)
		var cb := func() -> void: menu_opcao_selecionada.emit(rotulo)
		btn.pressed.connect(cb)
		content.add_child(btn)
	var separador := HSeparator.new()
	content.add_child(separador)
	var voltar := Button.new()
	voltar.text = "MENU PRINCIPAL"
	voltar.custom_minimum_size = Vector2(172.0, 34.0)
	_aplicar_estilo_botao_original(voltar)
	voltar.pressed.connect(func() -> void: esconder_submenus(); mostrar_menu_principal())
	content.add_child(voltar)
	return modal

func _criar_modal_base(titulo_texto: String, largura: float, altura: float) -> Control:
	var root := Control.new()
	root.name = "TitansSubmenu_" + titulo_texto
	root.z_index = 12
	root.position = Vector2(162.0, 330.0)
	root.size = Vector2(largura, altura)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vbox)
	var lbl := Label.new()
	lbl.text = titulo_texto
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	lbl.add_theme_color_override("font_outline_color", Color("#0b1c12"))
	lbl.add_theme_constant_override("outline_size", 2)
	vbox.add_child(lbl)
	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 4)
	vbox.add_child(content)

	return root

func _anexar_bordas_gregas(alvo: Control) -> void:
	var base := "res://assets/textures/ui/aom_original/"
	var corner_size := 24.0
	var edge_thick := 10.0
	var pecas: Array[Dictionary] = [
		{"arq": "ui_ui_border_greek_top_left_corner.png", "al": 0.0, "at": 0.0, "ar": 0.0, "ab": 0.0, "ol": 0.0, "ot": 0.0, "or": corner_size, "ob": corner_size},
		{"arq": "ui_ui_border_greek_top_right_corner.png", "al": 1.0, "at": 0.0, "ar": 1.0, "ab": 0.0, "ol": -corner_size, "ot": 0.0, "or": 0.0, "ob": corner_size},
		{"arq": "ui_ui_border_greek_bottom_left_corner.png", "al": 0.0, "at": 1.0, "ar": 0.0, "ab": 1.0, "ol": 0.0, "ot": -corner_size, "or": corner_size, "ob": 0.0},
		{"arq": "ui_ui_border_greek_bottom_right_corner.png", "al": 1.0, "at": 1.0, "ar": 1.0, "ab": 1.0, "ol": -corner_size, "ot": -corner_size, "or": 0.0, "ob": 0.0},
		{"arq": "ui_ui_border_greek_top_middle.png", "al": 0.0, "at": 0.0, "ar": 1.0, "ab": 0.0, "ol": corner_size, "ot": 0.0, "or": -corner_size, "ob": edge_thick},
		{"arq": "ui_ui_border_greek_bottom_middle.png", "al": 0.0, "at": 1.0, "ar": 1.0, "ab": 1.0, "ol": corner_size, "ot": -edge_thick, "or": -corner_size, "ob": 0.0},
		{"arq": "ui_ui_border_greek_left_middle.png", "al": 0.0, "at": 0.0, "ar": 0.0, "ab": 1.0, "ol": 0.0, "ot": corner_size, "or": edge_thick, "ob": -corner_size},
		{"arq": "ui_ui_border_greek_right_middle.png", "al": 1.0, "at": 0.0, "ar": 1.0, "ab": 1.0, "ol": -edge_thick, "ot": corner_size, "or": 0.0, "ob": -corner_size},
	]
	for p in pecas:
		var path := base + String(p["arq"])
		if not ResourceLoader.exists(path):
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_TILE if String(p["arq"]).contains("middle") else TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.anchor_left = float(p["al"])
		tr.anchor_top = float(p["at"])
		tr.anchor_right = float(p["ar"])
		tr.anchor_bottom = float(p["ab"])
		tr.offset_left = float(p["ol"])
		tr.offset_top = float(p["ot"])
		tr.offset_right = float(p["or"])
		tr.offset_bottom = float(p["ob"])
		alvo.add_child(tr)

func _aplicar_estilo_botao_original(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 12)
	var cor_original := Color8(18, 44, 66)
	btn.add_theme_color_override("font_color", cor_original)
	btn.add_theme_color_override("font_hover_color", Color8(10, 28, 48))
	btn.add_theme_color_override("font_pressed_color", Color8(8, 22, 38))
	btn.add_theme_constant_override("outline_size", 0)
	btn.focus_mode = Control.FOCUS_NONE
	var normal := _estilo_botao("ui_pregame_button.png")
	var hover := _estilo_botao("ui_pregame_button_rollover.png")
	var pressed := _estilo_botao("ui_pregame_button_clicked.png")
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
			if arquivo.begins_with("ui_pregame_button"):
				var atlas := AtlasTexture.new()
				atlas.atlas = tex
				atlas.region = Rect2(0.0, 0.0, tex.get_width() * 0.68, tex.get_height() * 0.5)
				style.texture = atlas
			else:
				style.texture = tex
			style.texture_margin_left = 10.0
			style.texture_margin_right = 10.0
			style.texture_margin_top = 4.0
			style.texture_margin_bottom = 4.0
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
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	if _canvas == null:
		return
	var vs := get_viewport_rect().size
	if vs.x <= 0.0 or vs.y <= 0.0:
		return
	var escala: float = min(vs.x / 512.0, vs.y / 768.0)
	_canvas.pivot_offset = Vector2(256.0, 384.0)
	_canvas.scale = Vector2(escala, escala)

func esconder_submenus() -> void:
	for chave in _submenus:
		(_submenus[chave] as Control).visible = false

func mostrar_submenu(chave: String) -> void:
	esconder_submenus()
	if _lan_screen != null:
		_lan_screen.visible = false
	if _login_screen != null:
		_login_screen.visible = false
	if _eso_screen != null:
		_eso_screen.visible = false
	if _campaign_screen != null:
		_campaign_screen.visible = false
	if _campaign_setup_screen != null:
		_campaign_setup_screen.visible = false
	if _campaign_loading_screen != null:
		_campaign_loading_screen.visible = false
	if _options_screen != null:
		_options_screen.visible = false
	if chave == "options_screen" and _options_screen != null:
		_painel_botoes.visible = false
		_options_screen.visible = true
		return
	if chave == "campaign_select" and _campaign_screen != null:
		_painel_botoes.visible = false
		_campaign_screen.visible = true
		return
	if chave == "lan_ip" and _lan_screen != null:
		_painel_botoes.visible = false
		_lan_screen.visible = true
		return
	if chave == "online_login" and _login_screen != null:
		_painel_botoes.visible = false
		_login_screen.visible = true
		return
	if _submenus.has(chave):
		_painel_botoes.visible = false
		var sub := _submenus[chave] as Control
		sub.visible = true

func mostrar_menu_principal() -> void:
	esconder_submenus()
	visible = true
	_visivel = true
	_canvas.visible = true
	_painel_botoes.visible = true

func esconder_tudo() -> void:
	esconder_submenus()
	visible = false
	_visivel = false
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

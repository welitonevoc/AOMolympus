class_name TitansMenuOverlay
extends Control

const MPGameBrowserScript = preload("res://scripts/ui/mp_game_browser.gd")
const AomScxLoader = preload("res://scripts/world/aom_scx_loader.gd")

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
signal start_requested(config: Dictionary)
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
var _webrtc_screen: Control
var _game_browser: Control
var _pending_network_lobby: bool = false
var _login_screen: MPLoginESOScreen
var _friends_screen: MPFriendsScreen
var _pvp_notice: AcceptDialog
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
	call_deferred("_run_original_boot_sequence")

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
		{"rotulo": "MULTIJOGADOR", "y": 445.0, "sinal": multiplayer_solicitado, "submenu": ""},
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
		if rotulo == "MULTIJOGADOR":
			btn.pressed.connect(_open_submenu_from_main.bind("multiplayer"))
		elif not sub_key.is_empty():
			var cb_sub := func() -> void: _open_submenu_from_main(sub_key)
			btn.pressed.connect(cb_sub)
		else:
			var cb_sinal := func() -> void: sinal.emit()
			btn.pressed.connect(cb_sinal)
		var cb := func() -> void: menu_opcao_selecionada.emit(rotulo)
		btn.pressed.connect(cb)
		_painel_botoes.add_child(btn)

func _montar_submenus() -> void:
	_submenus["aprender"] = _criar_submenu("APRENDER A JOGAR", [
		{"rotulo": "AGE OF MYTHOLOGY (INTRO)", "sinal": tutorial_solicitado, "tutorial_id": "tutorial_cineintr"},
		{"rotulo": "1. HUNT FOR A KILLER", "sinal": tutorial_solicitado, "tutorial_id": "tutorial_aomsp01"},
		{"rotulo": "2. PLEASING THE GODS", "sinal": tutorial_solicitado, "tutorial_id": "tutorial_aomsp02"},
		{"rotulo": "3. UNINVITED GUESTS", "sinal": tutorial_solicitado, "tutorial_id": "tutorial_aomsp03"},
		{"rotulo": "TUTORIAL ATLANTE", "sinal": tutorial_solicitado, "notice": "Cenário oficial (xspc\\aomxtutorial.scx) ainda não possui carregador em runtime."},
	])
	_submenus["campanha"] = _criar_submenu("CAMPANHA", [
		{"rotulo": "CAMPANHA AoM", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CAMPANHA TITANS", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CARREGAR JOGO", "sinal": um_jogador_solicitado, "submenu": "load_save"},
	])
	_submenus["um_jogador"] = _criar_submenu("UM JOGADOR", [
		{"rotulo": "MAPA ALEATÓRIO", "sinal": um_jogador_solicitado, "submenu": "skirmish_setup"},
		{"rotulo": "CAMPANHA AoM", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CAMPANHA TITANS", "sinal": campanha_solicitada, "submenu": "campaign_select"},
		{"rotulo": "CARREGAR CENÁRIO", "sinal": um_jogador_solicitado, "submenu": "load_scenario"},
		{"rotulo": "CARREGAR JOGO", "sinal": um_jogador_solicitado, "submenu": "load_save"},
		{"rotulo": "JOGOS GRAVADOS", "sinal": um_jogador_solicitado, "submenu": "load_replay"},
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
	_options_screen.confirmado.connect(func(config: Dictionary) -> void:
		_apply_options_config(config)
		_options_screen.visible = false
		mostrar_menu_principal()
	)
	_options_screen.cancelado.connect(func() -> void: _options_screen.visible = false; mostrar_menu_principal())
	add_child(_options_screen)

	# VersionString oficial de uipregamenew.xmb (canto inferior esquerdo da tela)
	var version_lbl := Label.new()
	version_lbl.name = "VersionString"
	version_lbl.text = "AoM: The Titans 1.03"
	version_lbl.anchor_left = 0.0
	version_lbl.anchor_top = 1.0
	version_lbl.anchor_right = 0.0
	version_lbl.anchor_bottom = 1.0
	version_lbl.offset_left = 18.0
	version_lbl.offset_top = -38.0
	version_lbl.offset_right = 240.0
	version_lbl.offset_bottom = -10.0
	version_lbl.add_theme_font_size_override("font_size", 14)
	version_lbl.add_theme_color_override("font_color", Color(0.95, 0.90, 0.72, 0.88))
	version_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	version_lbl.z_index = 30
	add_child(version_lbl)

	_submenus["multiplayer"] = _criar_submenu("MULTIJOGADOR", [
		{"rotulo": "PVP / PARTIDAS RANQUEADAS", "sinal": multiplayer_solicitado, "submenu": "online_login"},
		{"rotulo": "LAN / DIRECT IP", "sinal": multiplayer_solicitado, "submenu": "lan_ip"},
		{"rotulo": "CONEXÃO DIRETA WEBRTC", "sinal": multiplayer_solicitado, "submenu": "webrtc"},
		{"rotulo": "LISTA DE AMIGOS", "sinal": multiplayer_solicitado, "submenu": "friends"},
	])
	_webrtc_screen = preload("res://scripts/ui/mp_webrtc_screen.gd").new()
	_webrtc_screen.visible = false
	_webrtc_screen.z_index = 40
	_webrtc_screen.connect("closed", func() -> void: mostrar_submenu("multiplayer"))
	add_child(_webrtc_screen)
	_friends_screen = MPFriendsScreen.new()
	_friends_screen.visible = false
	_friends_screen.z_index = 40
	_friends_screen.fechar_solicitado.connect(func() -> void: _friends_screen.visible = false; mostrar_submenu("multiplayer"))
	add_child(_friends_screen)
	_pvp_notice = AcceptDialog.new()
	_pvp_notice.title = "PVP ONLINE"
	_pvp_notice.dialog_text = "O PVP online terá uma página de login e partidas ranqueadas. Essa área será implementada depois."
	_pvp_notice.confirmed.connect(_return_to_multiplayer_menu)
	_pvp_notice.close_requested.connect(_return_to_multiplayer_menu)
	add_child(_pvp_notice)
	_lan_screen = MPLanIPScreen.new()
	_lan_screen.visible = false
	_lan_screen.z_index = 40
	_lan_screen.host_solicitado.connect(_on_lan_host_requested)
	_lan_screen.entrar_solicitado.connect(_on_lan_join_requested)
	_lan_screen.atualizar_solicitado.connect(_on_lan_refresh_requested)
	_lan_screen.navegador_solicitado.connect(_open_game_browser)
	_lan_screen.cancelar_solicitado.connect(func() -> void: _lan_screen.visible = false; mostrar_submenu("multiplayer"))
	add_child(_lan_screen)
	MultiplayerManager.lan_server_found.connect(_lan_screen.add_lan_room)
	MultiplayerManager.server_created.connect(func() -> void: _lan_screen.show_status("LAN host started. Waiting for players."))
	MultiplayerManager.connection_succeeded.connect(func() -> void:
		_lan_screen.show_status("Connected to the LAN game.")
		if _pending_network_lobby:
			_pending_network_lobby = false
			_open_multiplayer_lobby()
	)
	MultiplayerManager.connection_failed.connect(func() -> void:
		_pending_network_lobby = false
		_lan_screen.show_status("Connection failed. Check the IP and try again.")
	)

	_game_browser = MPGameBrowserScript.new()
	_game_browser.visible = false
	_game_browser.z_index = 41
	_game_browser.host_solicitado.connect(_on_game_browser_host_requested)
	_game_browser.entrar_solicitado.connect(_on_game_browser_join_requested)
	_game_browser.ip_direto_solicitado.connect(_on_game_browser_direct_ip_requested)
	_game_browser.voltar_solicitado.connect(_on_game_browser_back_requested)
	add_child(_game_browser)

	_login_screen = MPLoginESOScreen.new()
	_login_screen.visible = false
	_login_screen.z_index = 40
	_login_screen.login_solicitado.connect(_on_eso_login_requested)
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
		{"rotulo": "JOGOS GRAVADOS", "sinal": um_jogador_solicitado, "submenu": "load_replay"},
		{"rotulo": "EDITOR", "sinal": mais_solicitado, "submenu": "editor_screen"},
		{"rotulo": "HISTÓRIA", "sinal": mais_solicitado, "submenu": "history_screen"},
		{"rotulo": "FILMES", "sinal": mais_solicitado, "submenu": "filmes"},
		{"rotulo": "SOBRE O AoM", "sinal": mais_solicitado, "submenu": "about_box"},
		{"rotulo": "ATUALIZAR AoM", "sinal": mais_solicitado, "notice": "O AutoPatcher é exclusivo do Windows; no Android as atualizações são feitas via APK."},
	])
	_submenus["filmes"] = _criar_submenu("FILMES", [
		{"rotulo": "CINEMÁTICA AoM", "sinal": mais_solicitado, "video": "res://assets/videos/aom_cinematic.ogv"},
		{"rotulo": "CINEMÁTICA TITANS", "sinal": mais_solicitado, "video": "res://assets/videos/aomx_cinematic.ogv"},
		{"rotulo": "CRÉDITOS AoM", "sinal": mais_solicitado, "video": "res://assets/videos/credits.ogv"},
		{"rotulo": "CRÉDITOS TITANS", "sinal": mais_solicitado, "video": "res://assets/videos/xcredits.ogv"},
	])
	_submenus["about_box"] = _criar_about_box()
	var history_screen_script := preload("res://scripts/ui/history_screen.gd")
	var history_ctrl: Control = history_screen_script.new()
	history_ctrl.visible = false
	history_ctrl.z_index = 40
	history_ctrl.closed.connect(func() -> void: history_ctrl.visible = false; mostrar_submenu("mais"))
	add_child(history_ctrl)
	_submenus["history_screen"] = history_ctrl

	var editor_script := preload("res://scripts/ui/scenario_editor_screen.gd")
	var editor_ctrl: Control = editor_script.new()
	editor_ctrl.visible = false
	editor_ctrl.z_index = 40
	editor_ctrl.closed.connect(func() -> void: editor_ctrl.visible = false; mostrar_submenu("mais"))
	add_child(editor_ctrl)
	_submenus["editor_screen"] = editor_ctrl

	var sp_setup_script := preload("res://scripts/ui/ui_singleplayer_setup.gd")
	var sp_setup_ctrl: Control = sp_setup_script.new()
	sp_setup_ctrl.visible = false
	sp_setup_ctrl.z_index = 40
	sp_setup_ctrl.canceled.connect(func() -> void: sp_setup_ctrl.visible = false; mostrar_submenu("um_jogador"))
	sp_setup_ctrl.start_requested.connect(func(cfg: Dictionary) -> void: sp_setup_ctrl.visible = false; start_requested.emit(cfg))
	add_child(sp_setup_ctrl)
	_submenus["skirmish_setup"] = sp_setup_ctrl

	var fb_script := preload("res://scripts/ui/ui_file_browser_dialog.gd")
	for pair: Array in [["load_scenario", "scenario"], ["load_save", "save"], ["load_replay", "replay"]]:
		var fb_key: String = String(pair[0])
		var fb_mode: String = String(pair[1])
		var fb: PanelContainer = fb_script.new()
		fb.visible = false
		fb.canceled.connect(func() -> void: fb.visible = false; mostrar_submenu("um_jogador"))
		fb.file_selected.connect(func(_m: String, _p: String) -> void: fb.visible = false; um_jogador_solicitado.emit())
		fb.visibility_changed.connect(func() -> void:
			if fb.visible:
				fb.open_mode(fb_mode)
		)
		fb.visible = false
		fb.z_index = 40
		add_child(fb)
		_submenus[fb_key] = fb

	for chave in _submenus:
		if chave in ["history_screen", "editor_screen", "skirmish_setup", "load_scenario", "load_save", "load_replay"]:
			continue
		var sub: Control = _submenus[chave] as Control
		_canvas.add_child(sub)
		sub.visible = false
	MultiplayerManager.connection_succeeded.connect(func() -> void:
		if _login_screen.visible:
			_login_screen.show_status("Connected to multiplayer relay.")
	)


func _apply_options_config(config: Dictionary) -> void:
	if OlympusGfxManager != null:
		OlympusGfxManager.set_detail_options(bool(config.get("low_units", false)), bool(config.get("low_textures", false)))
		var tier: OlympusGfxManager.QualityTier = OlympusGfxManager.QualityTier.OLYMPUS_HIGH if bool(config.get("detail_high", true)) else OlympusGfxManager.QualityTier.BATTERY_SAVER
		OlympusGfxManager.set_preset(tier)
	if AudioDirector != null and AudioDirector.has_method("set_sound_quality"):
		AudioDirector.set_sound_quality(bool(config.get("sound_quality_high", true)))
	if GameState != null:
		GameState.camera_scroll_speed = lerpf(0.5, 1.5, clampf(float(config.get("scroll_speed", 50.0)) / 100.0, 0.0, 1.0))
		var option_checks: Dictionary = config.get("checks", {})
		GameState.default_record_game = bool(option_checks.get("Gravar Jogo", GameState.default_record_game))
		GameState.default_common_language = bool(option_checks.get("Filtro de Idioma", GameState.default_common_language))
	var screen_size: String = String(config.get("screen_size", ""))
	var size_parts: PackedStringArray = screen_size.replace(" ", "").split("x")
	if size_parts.size() == 2 and OS.get_name() != "Android":
		var width: int = int(size_parts[0])
		var height: int = int(size_parts[1])
		if width > 0 and height > 0:
			DisplayServer.window_set_size(Vector2i(width, height))
	var brightness: float = clampf(float(config.get("brightness", 50.0)) / 100.0, 0.0, 1.0)
	RenderingServer.global_shader_parameter_set("olympus_brightness", brightness)
	var world_env: WorldEnvironment = get_tree().get_first_node_in_group("world_environment") as WorldEnvironment
	if world_env == null:
		world_env = get_tree().current_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env != null and world_env.environment != null:
		world_env.environment.adjustment_enabled = true
		world_env.environment.adjustment_brightness = lerpf(0.75, 1.25, brightness)
	var master_db: float = linear_to_db(maxf(float(config.get("sound_volume", 85.0)) / 100.0, 0.001))
	var music_db: float = linear_to_db(maxf(float(config.get("music_volume", 70.0)) / 100.0, 0.001))
	var master_bus: int = AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_db(master_bus, master_db)
		AudioServer.set_bus_mute(master_bus, not bool(config.get("sound_on", true)))
	var music_bus: int = AudioServer.get_bus_index("Music")
	if music_bus >= 0:
		AudioServer.set_bus_volume_db(music_bus, music_db)
		AudioServer.set_bus_mute(music_bus, not bool(config.get("music_on", true)))


func _on_lan_host_requested() -> void:
	var player_name: String = "Host"
	if OlympusProfileManager != null:
		player_name = String(OlympusProfileManager.player_name)
	var error_code: Error = MultiplayerManager.host_game(MultiplayerManager.DEFAULT_PORT, player_name, GameState.active_pantheon)
	if error_code != OK:
		_lan_screen.show_status("Could not host LAN game (error %d)." % error_code)
	else:
		MultiplayerManager.local_player_info["ready"] = false
		MultiplayerManager.connected_players[1] = MultiplayerManager.local_player_info.duplicate(true)
		_open_multiplayer_lobby()


func _on_lan_join_requested(ip: String) -> void:
	if ip.is_empty():
		_lan_screen.show_status("Select a LAN room or enter a Direct IP first.")
		return
	var player_name: String = "Player"
	if OlympusProfileManager != null:
		player_name = String(OlympusProfileManager.player_name)
	var host: String = ip
	var port: int = MultiplayerManager.DEFAULT_PORT
	var endpoint: Array = _parse_network_endpoint(ip)
	host = String(endpoint[0])
	port = int(endpoint[1])
	var error_code: Error = MultiplayerManager.join_game(host, port, player_name, GameState.active_pantheon)
	if error_code != OK:
		_lan_screen.show_status("Could not connect (error %d)." % error_code)
	else:
		_pending_network_lobby = true
		_lan_screen.show_status("Connecting to %s:%d..." % [host, port])


func _open_multiplayer_lobby() -> void:
	var error_code: Error = get_tree().change_scene_to_file("res://scenes/mp_lobby.tscn")
	if error_code != OK:
		_lan_screen.show_status("Could not open the room setup (error %d)." % error_code)


func _on_lan_refresh_requested() -> void:
	_lan_screen.clear_lan_rooms()
	_lan_screen.show_status("Searching for LAN games…")
	MultiplayerManager.start_lan_discovery()

func _open_game_browser() -> void:
	mostrar_submenu("game_browser")

func _on_game_browser_back_requested() -> void:
	mostrar_submenu("lan_ip")

func _on_game_browser_host_requested() -> void:
	var player_name: String = _get_multiplayer_player_name("Host")
	MultiplayerManager.match_config["room_name"] = _game_browser.get_host_room_name()
	var error_code: Error = MultiplayerManager.host_game(MultiplayerManager.DEFAULT_PORT, player_name, GameState.active_pantheon)
	if error_code != OK:
		_game_browser.set_status("Não foi possível criar a sala (erro %d)." % error_code)
		return
	MultiplayerManager.local_player_info["ready"] = false
	MultiplayerManager.connected_players[1] = MultiplayerManager.local_player_info.duplicate(true)
	_open_multiplayer_lobby()

func _on_game_browser_join_requested(room_info: Dictionary) -> void:
	var ip: String = String(room_info.get("ip", ""))
	var port: int = int(room_info.get("port", MultiplayerManager.DEFAULT_PORT))
	if ip.is_empty():
		_game_browser.set_status("A sala selecionada não tem um endereço IP válido.")
		return
	if int(room_info.get("players", 0)) >= int(room_info.get("max", MultiplayerManager.MAX_PLAYERS)):
		_game_browser.set_status("Esta sala está cheia.")
		return
	var player_name: String = _get_multiplayer_player_name("Jogador")
	var error_code: Error = MultiplayerManager.join_game(ip, port, player_name, GameState.active_pantheon)
	if error_code != OK:
		_game_browser.set_status("Não foi possível entrar na sala (erro %d)." % error_code)
		return
	_pending_network_lobby = true
	_game_browser.set_status("Conectando à sala %s:%d..." % [ip, port])


func _on_game_browser_direct_ip_requested(ip: String) -> void:
	var player_name: String = _get_multiplayer_player_name("Jogador")
	var host: String = ip
	var port: int = MultiplayerManager.DEFAULT_PORT
	var endpoint: Array = _parse_network_endpoint(ip)
	host = String(endpoint[0])
	port = int(endpoint[1])
	var error_code: Error = MultiplayerManager.join_game(host, port, player_name, GameState.active_pantheon)
	if error_code != OK:
		_game_browser.set_status("Não foi possível entrar no IP informado (erro %d)." % error_code)
		return
	_pending_network_lobby = true
	_game_browser.set_status("Conectando ao IP %s:%d..." % [host, port])

func _get_multiplayer_player_name(fallback: String) -> String:
	if OlympusProfileManager != null:
		return String(OlympusProfileManager.player_name)
	return fallback


func _parse_network_endpoint(address: String) -> Array:
	var host: String = address.strip_edges()
	var port: int = MultiplayerManager.DEFAULT_PORT
	if host.begins_with("[") and host.find("]") > 0:
		var close_bracket: int = host.find("]")
		var parsed_host: String = host.substr(1, close_bracket - 1)
		if host.length() > close_bracket + 1 and host[close_bracket + 1] == ":":
			port = int(host.substr(close_bracket + 2))
		return [parsed_host, port]
	var separator: int = host.rfind(":")
	if separator > 0 and host.count(":") == 1:
		port = int(host.substr(separator + 1))
		host = host.substr(0, separator)
	return [host, port]


func _on_eso_login_requested(username: String) -> void:
	if username == "admin":
		_login_screen.show_status("Sessão local iniciada.")


func _run_original_boot_sequence() -> void:
	# Sequência original AoM: The Titans:
	# 1. splashx.bmp (splash_titans.png)
	# 2. xplaylist.aom (AOM LOGO.bik -> xintrocg.bik)
	# 3. loading800.bmp (loading_titans.png)
	# 4. Menu principal (uipregamenew.xmb)
	await _show_timed_image_overlay("res://assets/images/splash_titans.png", 1.5, false)
	await _play_video_step("res://assets/videos/aom_logo.ogv")
	await _play_video_step("res://assets/videos/aomx_cinematic.ogv")
	await _show_real_loading_overlay("res://assets/images/loading_titans.png")


func _show_real_loading_overlay(img_path: String) -> void:
	var layer := Control.new()
	layer.name = "OriginalLoadingOverlay"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 100
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bg)
	if ResourceLoader.exists(img_path):
		var tex: Texture2D = load(img_path) as Texture2D
		if tex != null:
			var rect := TextureRect.new()
			rect.texture = tex
			rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer.add_child(rect)

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.0, 0.0, 0.0, 0.65)
	bar_bg.anchor_left = 0.0
	bar_bg.anchor_top = 1.0
	bar_bg.anchor_right = 1.0
	bar_bg.anchor_bottom = 1.0
	bar_bg.offset_top = -56.0
	bar_bg.offset_bottom = 0.0
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bar_bg)

	var status_lbl := Label.new()
	status_lbl.text = "Carregando..."
	status_lbl.anchor_left = 0.0
	status_lbl.anchor_top = 1.0
	status_lbl.anchor_right = 1.0
	status_lbl.anchor_bottom = 1.0
	status_lbl.offset_left = 24.0
	status_lbl.offset_right = -24.0
	status_lbl.offset_top = -46.0
	status_lbl.offset_bottom = -22.0
	status_lbl.add_theme_font_size_override("font_size", 14)
	status_lbl.add_theme_color_override("font_color", Color(0.96, 0.92, 0.78, 0.95))
	status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(status_lbl)

	var prog := ProgressBar.new()
	prog.min_value = 0.0
	prog.max_value = 100.0
	prog.value = 0.0
	prog.show_percentage = false
	prog.anchor_left = 0.0
	prog.anchor_top = 1.0
	prog.anchor_right = 1.0
	prog.anchor_bottom = 1.0
	prog.offset_left = 24.0
	prog.offset_right = -24.0
	prog.offset_top = -18.0
	prog.offset_bottom = -8.0
	prog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(prog)

	add_child(layer)

	var checklist: Array[String] = [
		"res://data/aom_official/pregame_menu.json",
		"res://data/aom_official/majorgods.json",
		"res://data/aom_official/minorgods.json",
		"res://data/aom_official/forest.json",
		"res://data/aom_official/clifftypes.json",
		"res://data/aom_official/waterbodies.json",
		"res://data/aom_official/lighting_sets.json",
		"res://data/aom_official/playercolors.json",
		"res://data/aom_official/relics.json",
		"res://data/aom_official/resources.json",
		"res://data/aom_official/anim_states.json",
		"res://data/aom_official/random_map_strings.json",
		"res://data/random_maps_catalog.json",
		"res://data/menu/titans_atlantis.json",
		"res://data/rm/randommaps.set",
		"res://data/rm/fastrandom.set",
	]
	for mid: String in AomRandomMapCatalog.get_order():
		var xs_path: String = AomRandomMapCatalog.get_xs_path(mid)
		if not xs_path.is_empty():
			checklist.append(xs_path)

	var total: int = maxi(1, checklist.size())
	var idx: int = 0
	for path: String in checklist:
		if not is_inside_tree():
			break
		idx += 1
		var ok: bool = FileAccess.file_exists(path)
		var tag: String = "OK" if ok else "AUSENTE"
		status_lbl.text = "Carregando [%s]: %s" % [tag, path.trim_prefix("res://")]
		prog.value = (float(idx) / float(total)) * 100.0
		await get_tree().process_frame

	if is_instance_valid(layer):
		layer.queue_free()


func _show_timed_image_overlay(img_path: String, duration: float, cover: bool) -> void:
	if not ResourceLoader.exists(img_path):
		return
	var tex: Texture2D = load(img_path) as Texture2D
	if tex == null:
		return
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 100
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bg)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	var skipped: Array[bool] = [false]
	var skip_btn := Button.new()
	skip_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	skip_btn.flat = true
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.modulate = Color(1.0, 1.0, 1.0, 0.0)
	skip_btn.pressed.connect(func() -> void: skipped[0] = true)
	layer.add_child(skip_btn)
	add_child(layer)
	var elapsed: float = 0.0
	while elapsed < duration and not skipped[0] and is_inside_tree():
		await get_tree().process_frame
		elapsed += get_process_delta_time()
	if is_instance_valid(layer):
		layer.queue_free()


func _play_video_step(video_path: String) -> void:
	if not ResourceLoader.exists(video_path):
		return
	var stream: VideoStream = load(video_path) as VideoStream
	if stream == null:
		return
	var layer := Control.new()
	layer.name = "IntroCinematicOverlay"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 100
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bg)
	var player := VideoStreamPlayer.new()
	player.stream = stream
	player.expand = true
	player.set_anchors_preset(Control.PRESET_FULL_RECT)
	player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(player)
	var done: Array[bool] = [false]
	var skip_btn := Button.new()
	skip_btn.name = "SkipIntroTapArea"
	skip_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	skip_btn.flat = true
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.modulate = Color(1.0, 1.0, 1.0, 0.0)
	skip_btn.pressed.connect(func() -> void: done[0] = true)
	player.finished.connect(func() -> void: done[0] = true)
	layer.add_child(skip_btn)
	add_child(layer)
	player.play()
	while not done[0] and is_inside_tree():
		await get_tree().process_frame
	if is_instance_valid(player):
		player.stop()
	if is_instance_valid(layer):
		layer.queue_free()


func _start_tutorial(tutorial_id: String) -> void:
	var scenario_file: String = ""
	match tutorial_id:
		"tutorial_cineintr":
			scenario_file = "res://assets/scenarios/spc/cinematics/cineintr.aomscn"
		"tutorial_aomsp01":
			scenario_file = "res://assets/scenarios/spc/aomsp01.aomscn"
		"tutorial_aomsp02":
			scenario_file = "res://assets/scenarios/spc/aomsp02.aomscn"
		"tutorial_aomsp03":
			scenario_file = "res://assets/scenarios/spc/aomsp03.aomscn"
	if not scenario_file.is_empty():
		var loaded: Dictionary = AomScxLoader.load_scenario(scenario_file)
		if not loaded.is_empty():
			Engine.set_meta("aom_tutorial_scenario", loaded)
			print("[AoM Tutorial] Carregado via AomScxLoader: %s (%d objetos)" % [scenario_file, int(loaded.get("object_count", 0))])
		else:
			push_warning("[AoM Tutorial] Falha ao carregar cenário oficial: %s" % scenario_file)
			Engine.set_meta("aom_tutorial_scenario", {})
	if GameState != null:
		GameState.active_campaign_id = tutorial_id
		GameState.active_pantheon = "atlantean"
		GameState.enemy_pantheon = "atlantean"
		GameState.active_biome = "mediterranean"
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _show_info_notice(titulo: String, mensagem: String) -> void:
	var dlg := AcceptDialog.new()
	dlg.title = titulo
	dlg.dialog_text = mensagem
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _play_movie_overlay(video_path: String) -> void:
	if not ResourceLoader.exists(video_path):
		return
	var stream: VideoStream = load(video_path) as VideoStream
	if stream == null:
		return
	var layer := Control.new()
	layer.name = "MoviePlayerOverlay"
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 90
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)
	var player := VideoStreamPlayer.new()
	player.stream = stream
	player.expand = true
	player.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(player)
	var close_btn := Button.new()
	close_btn.text = "FECHAR"
	close_btn.custom_minimum_size = Vector2(120.0, 48.0)
	close_btn.anchor_left = 1.0
	close_btn.anchor_right = 1.0
	close_btn.offset_left = -140.0
	close_btn.offset_right = -20.0
	close_btn.offset_top = 20.0
	close_btn.offset_bottom = 68.0
	var cleanup := func() -> void:
		player.stop()
		layer.queue_free()
		mostrar_submenu("filmes")
	close_btn.pressed.connect(cleanup)
	player.finished.connect(cleanup)
	layer.add_child(close_btn)
	add_child(layer)
	player.play()


func _criar_about_box() -> Control:
	var panel := PanelContainer.new()
	panel.name = "AboutBox"
	panel.visible = false
	panel.z_index = 40
	panel.position = Vector2(154.0, 56.0)
	panel.size = Vector2(717.0, 653.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.09, 0.14, 0.94)
	style.border_color = Color(0.82, 0.68, 0.36, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 24.0
	style.content_margin_right = 24.0
	style.content_margin_top = 20.0
	style.content_margin_bottom = 20.0
	panel.add_theme_stylebox_override("panel", style)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "Age of Mythology: The Titans — Olympus"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.56, 1.0))
	vbox.add_child(title)
	var info := Label.new()
	info.text = "Versão: AoM: The Titans 1.03 (Port Android / Godot 4)\n\nBaseado nos arquivos originais de Age of Mythology: The Titans\n(uipregamenew.xmb, randommaps.set, fastrandom.set, *.xs)."
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", Color(0.90, 0.88, 0.82, 0.95))
	vbox.add_child(info)
	var close_btn := Button.new()
	close_btn.text = "FECHAR"
	close_btn.custom_minimum_size = Vector2(160.0, 48.0)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func() -> void: panel.visible = false; mostrar_submenu("mais"))
	vbox.add_child(close_btn)
	return panel


func abrir_opcoes_oficiais() -> bool:
	if _options_screen == null:
		return false
	esconder_submenus()
	if _painel_botoes != null:
		_painel_botoes.visible = false
	_options_screen.visible = true
	return true


func _criar_submenu(titulo_texto: String, entries: Array[Dictionary]) -> Control:
	var modal := _criar_modal_base(titulo_texto, 172.0, 290.0)
	var content := modal.find_child("Content", true, false) as VBoxContainer
	for e in entries:
		var btn := Button.new()
		btn.text = e["rotulo"]
		btn.custom_minimum_size = Vector2(172.0, 34.0)
		_aplicar_estilo_botao_original(btn)
		var sub_key: String = String(e.get("submenu", ""))
		var video_path: String = String(e.get("video", ""))
		var tutorial_id: String = String(e.get("tutorial_id", ""))
		var notice_msg: String = String(e.get("notice", ""))
		var sinal: Signal = e["sinal"] as Signal
		var rotulo: String = String(e["rotulo"])
		if not tutorial_id.is_empty():
			var cb_tut := func() -> void: _start_tutorial(tutorial_id)
			btn.pressed.connect(cb_tut)
		elif not video_path.is_empty():
			var cb_vid := func() -> void: _play_movie_overlay(video_path)
			btn.pressed.connect(cb_vid)
		elif not notice_msg.is_empty():
			var cb_notice := func() -> void: _show_info_notice(rotulo, notice_msg)
			btn.pressed.connect(cb_notice)
		elif not sub_key.is_empty():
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
	visible = true
	_canvas.visible = true
	esconder_submenus()
	if chave == "skirmish_setup":
		_painel_botoes.visible = false
		var setup: Control = _submenus[chave] as Control
		setup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		setup.visible = true
		return
	if _lan_screen != null:
		_lan_screen.visible = false
	if _webrtc_screen != null:
		_webrtc_screen.visible = false
	if _game_browser != null:
		_game_browser.visible = false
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
		_canvas.visible = false
		_lan_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_lan_screen.visible = true
		_on_lan_refresh_requested()
		return
	if chave == "webrtc" and _webrtc_screen != null:
		_painel_botoes.visible = false
		_canvas.visible = false
		_webrtc_screen.visible = true
		return
	if chave == "game_browser" and _game_browser != null:
		_game_browser.visible = true
		_game_browser.refresh_rooms()
		return
	if chave == "pvp_notice" and _pvp_notice != null:
		_pvp_notice.popup_centered(Vector2i(480, 180))
		return
	if chave == "online_login" and _login_screen != null:
		_painel_botoes.visible = false
		_canvas.visible = false
		_login_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_login_screen.visible = true
		return
	if chave == "friends" and _friends_screen != null:
		_painel_botoes.visible = false
		_canvas.visible = false
		_friends_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_friends_screen.visible = true
		return
	if _submenus.has(chave):
		_painel_botoes.visible = false
		var sub := _submenus[chave] as Control
		_canvas.visible = true
		visible = true
		_visivel = true
		sub.z_index = 40
		sub.visible = true
		print("[TitansMenuOverlay] Submenu aberto: ", chave)


func _open_submenu_from_main(chave: String) -> void:
	mostrar_submenu(chave)

func _return_to_multiplayer_menu() -> void:
	mostrar_submenu("multiplayer")

func _abrir_lobby_multiplayer() -> void:
	var erro: Error = get_tree().change_scene_to_file("res://scenes/mp_lobby.tscn")
	if erro != OK:
		push_error("Não foi possível abrir a sala multiplayer (erro %d)." % erro)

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

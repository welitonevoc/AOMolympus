# Multiplayer Lobby Script - Age of Mythology: Olympus (LAN Local)
# Baseado no fluxo oficial AoM (uimpsetupfinal / uimplanip / game.cfg)
# Godot 4 ENet Multiplayer
extends Control

# Signals
signal signal_host_started(host_pantheon: String, enemy_pantheon: String)
signal signal_player_joined(player_index: int, pantheon: String)
signal signal_game_starting()

const DEFAULT_PORT := 12345
const MAX_PLAYERS := 4

const MAJOR_GODS := [
	{"id": "zeus_major", "label": "Zeus (Grego)", "pantheon": "greek"},
	{"id": "poseidon_major", "label": "Poseidon (Grego)", "pantheon": "greek"},
	{"id": "hades_major", "label": "Hades (Grego)", "pantheon": "greek"},
	{"id": "ra_major", "label": "Rá (Egípcio)", "pantheon": "egyptian"},
	{"id": "isis_major", "label": "Ísis (Egípcio)", "pantheon": "egyptian"},
	{"id": "set_major", "label": "Set (Egípcio)", "pantheon": "egyptian"},
	{"id": "odin_major", "label": "Odin (Nórdico)", "pantheon": "norse"},
	{"id": "thor_major", "label": "Thor (Nórdico)", "pantheon": "norse"},
	{"id": "loki_major", "label": "Loki (Nórdico)", "pantheon": "norse"},
	{"id": "kronos_major", "label": "Kronos (Atlante)", "pantheon": "atlantean"},
	{"id": "oranos_major", "label": "Oranos (Atlante)", "pantheon": "atlantean"},
	{"id": "gaia_major", "label": "Gaia (Atlante)", "pantheon": "atlantean"},
]

const BIOMES := ["mediterranean", "desert", "norse", "atlantis"]
const GAME_MODES := ["Supremacia", "Conquista", "Deathmatch", "Relâmpago"]
const MAP_SIZES := ["Normal", "Grande"]

# Networking
var multiplayer_peer: ENetMultiplayerPeer = null
var is_host: bool = false
var players: Dictionary = {} # peer_id -> { "name": String, "god_idx": int, "team": int, "ready": bool }

var my_god_idx: int = 0
var my_team: int = 1
var my_ready: bool = false
var selected_biome: String = "mediterranean"
var selected_mode_idx: int = 0
var selected_size_idx: int = 0

# UI Refs
var ip_input: LineEdit
var port_input: LineEdit
var status_label: Label
var players_vbox: VBoxContainer
var chat_log: RichTextLabel
var chat_input: LineEdit
var start_btn: Button
var ready_btn: Button
var host_btn: Button
var join_btn: Button
var god_opt: OptionButton
var team_opt: OptionButton
var biome_opt: OptionButton
var mode_opt: OptionButton
var size_opt: OptionButton

func _ready() -> void:
	_build_ui()
	_aplicar_visual_aom_original()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)

func _aplicar_visual_aom_original() -> void:
	var bg_tex_path := "res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png"
	if ResourceLoader.exists(bg_tex_path):
		var bg_tex := load(bg_tex_path) as Texture2D
		if bg_tex != null:
			var bg_rect := TextureRect.new()
			bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
			bg_rect.texture = bg_tex
			bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
			bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(bg_rect)
			move_child(bg_rect, 1)
	var normal := _estilo_botao_aom("ui_pregame_button.png")
	var hover := _estilo_botao_aom("ui_pregame_button_rollover.png")
	var pressed := _estilo_botao_aom("ui_pregame_button_clicked.png")
	_estilizar_botoes_recursivo(self, normal, hover, pressed)

func _estilizar_botoes_recursivo(node: Node, normal: StyleBox, hover: StyleBox, pressed: StyleBox) -> void:
	if node is Button:
		var btn := node as Button
		btn.add_theme_color_override("font_color", Color8(18, 44, 66))
		btn.add_theme_color_override("font_hover_color", Color8(10, 28, 48))
		btn.add_theme_color_override("font_pressed_color", Color8(8, 22, 38))
		btn.add_theme_constant_override("outline_size", 0)
		if normal != null:
			btn.add_theme_stylebox_override("normal", normal)
			btn.add_theme_stylebox_override("focus", normal)
			btn.add_theme_stylebox_override("disabled", normal)
		if hover != null:
			btn.add_theme_stylebox_override("hover", hover)
		if pressed != null:
			btn.add_theme_stylebox_override("pressed", pressed)
	for child in node.get_children():
		_estilizar_botoes_recursivo(child, normal, hover, pressed)

func _estilo_botao_aom(arquivo: String) -> StyleBox:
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
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.07, 0.06, 1.0)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 20
	root.offset_top = 16
	root.offset_right = -20
	root.offset_bottom = -16
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	# Header
	var header := HBoxContainer.new()
	root.add_child(header)

	var back_btn := Button.new()
	back_btn.text = "< Voltar"
	back_btn.pressed.connect(_on_back_pressed)
	header.add_child(back_btn)

	var title := Label.new()
	title.text = "Age of Mythology: Olympus — Sala Multiplayer (LAN)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	header.add_child(title)

	# Connection Bar
	var conn_bar := HBoxContainer.new()
	conn_bar.add_theme_constant_override("separation", 8)
	root.add_child(conn_bar)

	ip_input = LineEdit.new()
	ip_input.text = "127.0.0.1"
	ip_input.placeholder_text = "IP do Host"
	ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conn_bar.add_child(ip_input)

	port_input = LineEdit.new()
	port_input.text = str(DEFAULT_PORT)
	port_input.placeholder_text = "Porta"
	port_input.custom_minimum_size = Vector2(85, 0)
	conn_bar.add_child(port_input)

	host_btn = Button.new()
	host_btn.text = "Criar Sala (Host)"
	host_btn.pressed.connect(_on_host_pressed)
	conn_bar.add_child(host_btn)

	join_btn = Button.new()
	join_btn.text = "Entrar (Cliente)"
	join_btn.pressed.connect(_on_join_pressed)
	conn_bar.add_child(join_btn)

	status_label = Label.new()
	status_label.text = "Escolha Criar Sala ou Entrar para conectar."
	status_label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72))
	root.add_child(status_label)

	# Body (Left: Players + Chat | Right: My Setup + Game Settings)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.3
	left_col.add_theme_constant_override("separation", 12)
	body.add_child(left_col)

	# Players Panel
	var players_panel := _make_panel("Jogadores na Sala (Máx. 4)")
	players_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(players_panel)
	players_vbox = players_panel.get_node("InnerVBox") as VBoxContainer

	# Chat Panel
	var chat_panel := _make_panel("Chat da Sala")
	chat_panel.custom_minimum_size = Vector2(0, 170)
	left_col.add_child(chat_panel)
	var chat_vbox := chat_panel.get_node("InnerVBox") as VBoxContainer

	chat_log = RichTextLabel.new()
	chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_log.scroll_following = true
	chat_vbox.add_child(chat_log)

	var chat_row := HBoxContainer.new()
	chat_vbox.add_child(chat_row)
	chat_input = LineEdit.new()
	chat_input.placeholder_text = "Digite uma mensagem..."
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.text_submitted.connect(_on_chat_submitted)
	chat_row.add_child(chat_input)
	var send_btn := Button.new()
	send_btn.text = "Enviar"
	send_btn.pressed.connect(func(): _on_chat_submitted(chat_input.text))
	chat_row.add_child(send_btn)

	# Right Column: Player & Match Settings
	var settings_panel := _make_panel("Configurações da Partida")
	settings_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(settings_panel)
	var s_vbox := settings_panel.get_node("InnerVBox") as VBoxContainer

	var g_lbl := Label.new()
	g_lbl.text = "Seu Deus Maior:"
	s_vbox.add_child(g_lbl)
	god_opt = OptionButton.new()
	for g in MAJOR_GODS:
		god_opt.add_item(g["label"])
	god_opt.item_selected.connect(_on_god_selected)
	s_vbox.add_child(god_opt)

	var t_lbl := Label.new()
	t_lbl.text = "Seu Time:"
	s_vbox.add_child(t_lbl)
	team_opt = OptionButton.new()
	for t in range(1, 5):
		team_opt.add_item("Time %d" % t)
	team_opt.item_selected.connect(_on_team_selected)
	s_vbox.add_child(team_opt)

	var b_lbl := Label.new()
	b_lbl.text = "Mapa / Bioma:"
	s_vbox.add_child(b_lbl)
	biome_opt = OptionButton.new()
	for b in BIOMES:
		biome_opt.add_item(b.capitalize())
	biome_opt.item_selected.connect(_on_biome_selected)
	s_vbox.add_child(biome_opt)

	var m_lbl := Label.new()
	m_lbl.text = "Modo de Jogo:"
	s_vbox.add_child(m_lbl)
	mode_opt = OptionButton.new()
	for m in GAME_MODES:
		mode_opt.add_item(m)
	mode_opt.item_selected.connect(_on_mode_selected)
	s_vbox.add_child(mode_opt)

	var sz_lbl := Label.new()
	sz_lbl.text = "Tamanho do Mapa:"
	s_vbox.add_child(sz_lbl)
	size_opt = OptionButton.new()
	for sz in MAP_SIZES:
		size_opt.add_item(sz)
	size_opt.item_selected.connect(_on_size_selected)
	s_vbox.add_child(size_opt)

	var res_lbl := Label.new()
	res_lbl.text = "Recursos Iniciais (AoM Padrão):\nMadeira: 300 | Comida: 250 | Ouro: 100"
	res_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.7))
	s_vbox.add_child(res_lbl)

	# Footer
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	root.add_child(footer)

	ready_btn = Button.new()
	ready_btn.text = "Pronto"
	ready_btn.toggle_mode = true
	ready_btn.disabled = true
	ready_btn.custom_minimum_size = Vector2(140, 42)
	ready_btn.toggled.connect(_on_ready_toggled)
	footer.add_child(ready_btn)

	start_btn = Button.new()
	start_btn.text = "Iniciar Partida"
	start_btn.disabled = true
	start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_btn.custom_minimum_size = Vector2(0, 42)
	start_btn.pressed.connect(_on_start_pressed)
	footer.add_child(start_btn)

func _make_panel(heading: String) -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.11, 0.09, 0.95)
	sb.border_color = Color(0.76, 0.60, 0.24, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.name = "InnerVBox"
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	var lbl := Label.new()
	lbl.text = heading
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	vbox.add_child(lbl)
	return panel

func _on_host_pressed() -> void:
	var port := int(port_input.text) if port_input.text.is_valid_int() else DEFAULT_PORT
	multiplayer_peer = ENetMultiplayerPeer.new()
	var err := multiplayer_peer.create_server(port, MAX_PLAYERS)
	if err != OK:
		status_label.text = "Erro ao criar sala na porta %d (código %d)." % [port, err]
		return
	multiplayer.multiplayer_peer = multiplayer_peer
	is_host = true
	my_ready = true
	players.clear()
	players[1] = {"name": "Host", "god_idx": my_god_idx, "team": my_team, "ready": true}
	if MultiplayerManager != null:
		MultiplayerManager.is_multiplayer_active = true
		MultiplayerManager.is_host = true
		MultiplayerManager.local_player_info["faction"] = "player"
		MultiplayerManager.room_code = "OLYM-%04d" % (randi() % 9000 + 1000)
		MultiplayerManager.connected_players = players.duplicate(true)
	_refresh_players_ui()
	start_btn.disabled = false
	ready_btn.disabled = false
	ready_btn.button_pressed = true
	host_btn.disabled = true
	join_btn.disabled = true
	var rcode: String = MultiplayerManager.room_code if MultiplayerManager != null else ""
	status_label.text = "Sala %s criada na porta %d. Aguardando jogadores..." % [rcode, port]
	signal_host_started.emit(MAJOR_GODS[my_god_idx]["pantheon"], "norse")

func _on_join_pressed() -> void:
	var ip := ip_input.text.strip_edges()
	var port := int(port_input.text) if port_input.text.is_valid_int() else DEFAULT_PORT
	multiplayer_peer = ENetMultiplayerPeer.new()
	var err := multiplayer_peer.create_client(ip, port)
	if err != OK:
		status_label.text = "Falha ao conectar em %s:%d (código %d)." % [ip, port, err]
		return
	multiplayer.multiplayer_peer = multiplayer_peer
	is_host = false
	if MultiplayerManager != null:
		MultiplayerManager.is_multiplayer_active = true
		MultiplayerManager.is_host = false
		MultiplayerManager.local_player_info["faction"] = "enemy"
	biome_opt.disabled = true
	mode_opt.disabled = true
	size_opt.disabled = true
	status_label.text = "Conectando a %s:%d..." % [ip, port]

func _on_connected_to_server() -> void:
	status_label.text = "Conectado à sala! Marque Pronto e aguarde o Host."
	host_btn.disabled = true
	join_btn.disabled = true
	ready_btn.disabled = false
	var my_id := multiplayer.get_unique_id()
	_rpc_register_player.rpc(my_id, my_god_idx, my_team, my_ready)
	signal_player_joined.emit(my_id, MAJOR_GODS[my_god_idx]["pantheon"])

func _on_connection_failed() -> void:
	status_label.text = "Falha na conexão com o Host."
	multiplayer.multiplayer_peer = null

func _on_peer_connected(id: int) -> void:
	if is_host:
		_rpc_sync_lobby.rpc_id(id, players, selected_biome, selected_mode_idx, selected_size_idx)

func _on_peer_disconnected(id: int) -> void:
	players.erase(id)
	_refresh_players_ui()

func _on_god_selected(idx: int) -> void:
	my_god_idx = idx
	_send_my_state()

func _on_team_selected(idx: int) -> void:
	my_team = idx + 1
	_send_my_state()

func _on_ready_toggled(pressed: bool) -> void:
	my_ready = pressed
	_send_my_state()

func _send_my_state() -> void:
	if multiplayer.multiplayer_peer != null:
		_rpc_register_player.rpc(multiplayer.get_unique_id(), my_god_idx, my_team, my_ready)

func _on_biome_selected(idx: int) -> void:
	selected_biome = BIOMES[idx]
	_broadcast_settings()

func _on_mode_selected(idx: int) -> void:
	selected_mode_idx = idx
	_broadcast_settings()

func _on_size_selected(idx: int) -> void:
	selected_size_idx = idx
	_broadcast_settings()

func _broadcast_settings() -> void:
	if is_host and multiplayer.multiplayer_peer != null:
		_rpc_sync_lobby.rpc(players, selected_biome, selected_mode_idx, selected_size_idx)

@rpc("any_peer", "call_local", "reliable")
func _rpc_register_player(peer_id: int, god_idx: int, team: int, is_ready: bool) -> void:
	var label_name := "Host" if peer_id == 1 else "Jogador %d" % peer_id
	players[peer_id] = {"name": label_name, "god_idx": god_idx, "team": team, "ready": is_ready}
	_refresh_players_ui()

@rpc("authority", "call_remote", "reliable")
func _rpc_sync_lobby(synced_players: Dictionary, synced_biome: String, synced_mode: int, synced_size: int) -> void:
	players = synced_players
	selected_biome = synced_biome
	selected_mode_idx = synced_mode
	selected_size_idx = synced_size
	var b_idx := BIOMES.find(synced_biome)
	if b_idx >= 0:
		biome_opt.select(b_idx)
	mode_opt.select(synced_mode)
	size_opt.select(synced_size)
	_refresh_players_ui()

func _on_chat_submitted(text: String) -> void:
	var msg := text.strip_edges()
	if msg.is_empty():
		return
	chat_input.clear()
	if multiplayer.multiplayer_peer != null:
		var sender := "Host" if is_host else "Jogador %d" % multiplayer.get_unique_id()
		_rpc_chat_message.rpc(sender, msg)

@rpc("any_peer", "call_local", "reliable")
func _rpc_chat_message(sender: String, msg: String) -> void:
	chat_log.append_text("[b]%s:[/b] %s\n" % [sender, msg])

func _refresh_players_ui() -> void:
	for child in players_vbox.get_children():
		if child is Label and not child.text.begins_with("Jogadores na Sala"):
			child.queue_free()
	for pid in players.keys():
		var info: Dictionary = players[pid]
		var g_idx: int = clampi(int(info.get("god_idx", 0)), 0, MAJOR_GODS.size() - 1)
		var god_name: String = MAJOR_GODS[g_idx]["label"]
		var team_num: int = int(info.get("team", 1))
		var ready_txt := "Pronto" if bool(info.get("ready", false)) else "Aguardando"
		var lbl := Label.new()
		lbl.text = "%s | %s | Time %d | [%s]" % [info.get("name", str(pid)), god_name, team_num, ready_txt]
		players_vbox.add_child(lbl)

func _on_start_pressed() -> void:
	if not is_host:
		return
	for pid in players:
		if not bool(players[pid].get("ready", false)):
			status_label.text = "Aguardando todos os jogadores marcarem PRONTO."
			return
	var shared_seed: int = randi() % 900000 + 100000
	var size_keys: Array[String] = ["compact", "standard", "epic"]
	var size_id: String = size_keys[clampi(selected_size_idx, 0, size_keys.size() - 1)]
	_rpc_start_match.rpc(selected_biome, shared_seed, size_id, GameState.active_random_map_preset, players)

@rpc("authority", "call_local", "reliable")
func _rpc_start_match(biome: String, shared_seed: int, size_id: String, map_preset: String, synced_players: Dictionary) -> void:
	signal_game_starting.emit()
	var god_info: Dictionary = MAJOR_GODS[my_god_idx]
	GameState.active_campaign_id = ""
	GameState.active_pantheon = god_info["pantheon"]
	GameState.active_major_god = god_info["id"]
	GameState.active_biome = biome
	GameState.active_map_size = size_id
	GameState.active_random_map_preset = map_preset
	GameState.map_seed = shared_seed
	if MultiplayerManager != null:
		MultiplayerManager.connected_players = synced_players.duplicate(true)
		MultiplayerManager.reset_net_ids()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_back_pressed() -> void:
	if MultiplayerManager != null:
		MultiplayerManager.cleanup_network()
	elif multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = null
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")

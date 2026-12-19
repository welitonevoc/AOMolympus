# Multiplayer Lobby Script - Age of Mythology: Olympus (LAN Local)
# Baseado no fluxo oficial AoM (uimpsetupfinal / uimplanip / game.cfg)
# Godot 4 ENet Multiplayer
extends Control

# Signals
signal signal_host_started(host_pantheon: String, enemy_pantheon: String)
signal signal_player_joined(player_index: int, pantheon: String)
signal signal_game_starting()

const ChoicePicker = preload("res://scripts/ui/mp_choice_picker.gd")
var _god_picker: ChoicePicker
var _map_picker: ChoicePicker
var _god_button: Button
var _map_button: Button

const DEFAULT_PORT := 7777
const MAX_PLAYERS := 12
const MAP_PRESET_IDS: Array[String] = [
	"acropolis", "alfheim", "anatolia", "archipelago", "erebus", "ghost lake", "highland", "islands",
	"jotunheim", "king of the hill", "land unknown", "mediterranean", "marsh", "megaopolis", "midgard",
	"nomad", "oasis", "river nile", "savannah", "sea of worms", "sudden death", "team migration", "tundra",
	"valley of kings", "vinlandsaga", "watering hole", "the unknown",
]
const MODE_IDS: Array[String] = ["supremacy", "conquest", "lightning", "deathmatch"]
const MODE_LABELS: Array[String] = ["Supremacia", "Conquista", "Relâmpago", "Mata-mata"]
const MAP_SIZE_IDS: Array[String] = ["standard", "epic"]
const MAP_SIZE_LABELS: Array[String] = ["Normal", "Grande"]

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
var color_opt: OptionButton
var visibility_opt: OptionButton
var size_opt: OptionButton
var _map_preview: TextureRect
var _map_description: Label
var _player_rows: Dictionary = {}
var _room_config_controls: Array[Control] = []
var _selected_map_id: String = "mediterranean"
var _ready_guard: bool = false

func _ready() -> void:
	_build_ui()
	_aplicar_visual_aom_original()
	if MultiplayerManager != null:
		if MultiplayerManager.is_multiplayer_active:
			is_host = MultiplayerManager.is_host
			my_god_idx = _god_index_for_player(MultiplayerManager.local_player_info)
			my_team = int(MultiplayerManager.local_player_info.get("team_id", 1))
			god_opt.select(my_god_idx)
			team_opt.select(clampi(my_team - 1, 0, MAX_PLAYERS - 1))
		port_input.text = str(MultiplayerManager.DEFAULT_PORT)
		MultiplayerManager.start_lan_discovery()
		if not MultiplayerManager.lan_server_found.is_connected(_on_lan_server_found):
			MultiplayerManager.lan_server_found.connect(_on_lan_server_found)
		if not MultiplayerManager.server_created.is_connected(_on_manager_server_created):
			MultiplayerManager.server_created.connect(_on_manager_server_created)
		if not MultiplayerManager.connection_succeeded.is_connected(_on_manager_connection_succeeded):
			MultiplayerManager.connection_succeeded.connect(_on_manager_connection_succeeded)
		if not MultiplayerManager.connection_failed.is_connected(_on_manager_connection_failed):
			MultiplayerManager.connection_failed.connect(_on_manager_connection_failed)
		if not MultiplayerManager.player_connected.is_connected(_on_manager_player_connected):
			MultiplayerManager.player_connected.connect(_on_manager_player_connected)
		if not MultiplayerManager.player_disconnected.is_connected(_on_manager_player_disconnected):
			MultiplayerManager.player_disconnected.connect(_on_manager_player_disconnected)
		if not MultiplayerManager.lobby_updated.is_connected(_on_manager_lobby_updated):
			MultiplayerManager.lobby_updated.connect(_on_manager_lobby_updated)
		if not MultiplayerManager.chat_message_received.is_connected(_on_manager_chat_message):
			MultiplayerManager.chat_message_received.connect(_on_manager_chat_message)
		if not MultiplayerManager.match_starting.is_connected(_on_manager_match_starting):
			MultiplayerManager.match_starting.connect(_on_manager_match_starting)
		if not MultiplayerManager.match_config_updated.is_connected(_on_manager_room_settings_changed):
			MultiplayerManager.match_config_updated.connect(_on_manager_room_settings_changed)
		_on_manager_lobby_updated(MultiplayerManager.connected_players)
		_apply_room_authority(MultiplayerManager.is_multiplayer_active and MultiplayerManager.is_host)
		if MultiplayerManager.is_multiplayer_active and not MultiplayerManager.is_host:
			_on_manager_room_settings_changed(MultiplayerManager.match_config)
		_update_map_preview()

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
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.07, 0.06, 1.0)
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
	title.text = "MULTIJOGADOR — SALA DE ESPERA"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	header.add_child(title)

	# Connection Bar
	var conn_bar := HBoxContainer.new()
	conn_bar.add_theme_constant_override("separation", 8)
	conn_bar.visible = not MultiplayerManager.is_multiplayer_active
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
	var players_panel := _make_panel("JOGADORES  •  DEUS  •  EQUIPE  •  PRONTO")
	players_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(players_panel)
	var players_content: VBoxContainer = players_panel.get_node("InnerVBox") as VBoxContainer
	var player_scroll := ScrollContainer.new()
	player_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	player_scroll.custom_minimum_size.y = 160
	players_content.add_child(player_scroll)
	players_vbox = VBoxContainer.new()
	players_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_scroll.add_child(players_vbox)
	var columns := Label.new()
	columns.text = "JOGADOR / DEUS MAIOR / EQUIPE / ESTADO"
	players_vbox.add_child(columns)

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
	g_lbl.text = "SEU DEUS MAIOR"
	s_vbox.add_child(g_lbl)
	god_opt = OptionButton.new()
	for g in MAJOR_GODS:
		god_opt.add_item(String(g["label"]))
	god_opt.item_selected.connect(_on_god_selected)
	god_opt.hide()
	s_vbox.add_child(god_opt)
	_god_button = Button.new()
	_god_button.text = "Escolher deus maior…"
	_god_button.custom_minimum_size.y = 48
	_god_button.pressed.connect(_open_god_picker)
	s_vbox.add_child(_god_button)
	_god_picker = ChoicePicker.new()
	add_child(_god_picker)
	_god_picker.choice_confirmed.connect(func(index: int) -> void:
		god_opt.select(index)
		_on_god_selected(index)
		_god_button.text = String(MAJOR_GODS[index]["label"])
	)

	var color_label := Label.new()
	color_label.text = "SUA COR"
	s_vbox.add_child(color_label)
	color_opt = OptionButton.new()
	for index: int in range(MultiplayerManager.PLAYER_COLORS.size()):
		var swatch := Image.create(24, 24, false, Image.FORMAT_RGBA8)
		swatch.fill(MultiplayerManager.PLAYER_COLORS[index])
		color_opt.add_icon_item(ImageTexture.create_from_image(swatch), "Cor %d" % (index + 1))
	color_opt.item_selected.connect(func(index: int) -> void: MultiplayerManager.set_local_color(index))
	s_vbox.add_child(color_opt)
	var t_lbl := Label.new()
	t_lbl.text = "SEU TIME"
	s_vbox.add_child(t_lbl)
	team_opt = OptionButton.new()
	for t in range(1, MAX_PLAYERS + 1):
		team_opt.add_item("Time %d" % t)
	team_opt.item_selected.connect(_on_team_selected)
	s_vbox.add_child(team_opt)

	var b_lbl := Label.new()
	b_lbl.text = "MAPA ALEATÓRIO (THE TITANS)"
	s_vbox.add_child(b_lbl)
	biome_opt = OptionButton.new()
	for map_id in MAP_PRESET_IDS:
		var map_data: Dictionary = OlympusRandomMapPresets.get_preset(map_id)
		biome_opt.add_item(String(map_data.get("name", map_id.capitalize())))
	biome_opt.item_selected.connect(_on_biome_selected)
	biome_opt.hide()
	s_vbox.add_child(biome_opt)
	_map_button = Button.new()
	_map_button.text = "Escolher mapa…"
	_map_button.custom_minimum_size.y = 48
	_map_button.pressed.connect(_open_map_picker)
	s_vbox.add_child(_map_button)
	_map_picker = ChoicePicker.new()
	add_child(_map_picker)
	_map_picker.choice_confirmed.connect(func(index: int) -> void:
		if is_host:
			biome_opt.select(index)
			_on_biome_selected(index)
	)
	_map_preview = TextureRect.new()
	_map_preview.custom_minimum_size = Vector2(128.0, 96.0)
	_map_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_map_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	s_vbox.add_child(_map_preview)
	_map_description = Label.new()
	_map_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_map_description.custom_minimum_size = Vector2(0.0, 42.0)
	_map_description.add_theme_font_size_override("font_size", 11)
	s_vbox.add_child(_map_description)

	var m_lbl := Label.new()
	m_lbl.text = "MODO DE VITÓRIA"
	s_vbox.add_child(m_lbl)
	mode_opt = OptionButton.new()
	for label in MODE_LABELS:
		mode_opt.add_item(label)
	mode_opt.item_selected.connect(_on_mode_selected)
	s_vbox.add_child(mode_opt)

	var sz_lbl := Label.new()
	sz_lbl.text = "TAMANHO DO MAPA"
	s_vbox.add_child(sz_lbl)
	size_opt = OptionButton.new()
	for label in MAP_SIZE_LABELS:
		size_opt.add_item(label)
	size_opt.item_selected.connect(_on_size_selected)
	s_vbox.add_child(size_opt)

	var visibility_label := Label.new()
	visibility_label.text = "VISIBILIDADE"
	s_vbox.add_child(visibility_label)
	visibility_opt = OptionButton.new()
	visibility_opt.add_item("Normal")
	visibility_opt.add_item("Revelado")
	visibility_opt.item_selected.connect(func(index: int) -> void:
		if is_host:
			MultiplayerManager.match_config["visibility"] = "revealed" if index == 1 else "normal"
			_broadcast_settings()
	)
	s_vbox.add_child(visibility_opt)
	var res_lbl := Label.new()
	res_lbl.text = "Recursos iniciais conforme configuração AoM"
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
	ready_btn.add_theme_color_override("font_color", Color("#ff5a55"))
	footer.add_child(ready_btn)

	start_btn = Button.new()
	start_btn.text = "Iniciar Partida"
	start_btn.disabled = true
	start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_btn.custom_minimum_size = Vector2(0, 42)
	start_btn.pressed.connect(_on_start_pressed)
	footer.add_child(start_btn)
	_selected_map_id = "mediterranean"
	var default_map_index: int = MAP_PRESET_IDS.find(_selected_map_id)
	biome_opt.select(maxi(default_map_index, 0))
	mode_opt.select(0)
	size_opt.select(0)
	_set_own_ready_visual(false)
	_refresh_players_ui()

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
	var port: int = int(port_input.text) if port_input.text.is_valid_int() else DEFAULT_PORT
	if MultiplayerManager == null:
		status_label.text = "Gerenciador de multiplayer indisponível."
		return
	var player_name: String = _get_local_player_name()
	_selected_map_id = "mediterranean"
	selected_mode_idx = 0
	selected_size_idx = 0
	var error_code: Error = MultiplayerManager.host_game(port, player_name, MAJOR_GODS[my_god_idx]["pantheon"])
	if error_code != OK:
		status_label.text = "Erro ao criar sala na porta %d (código %d)." % [port, error_code]
		return
	multiplayer_peer = multiplayer.multiplayer_peer as ENetMultiplayerPeer
	is_host = true
	my_ready = false
	players.clear()
	players[1] = {"name": player_name, "god_idx": my_god_idx, "team": my_team, "ready": false}
	MultiplayerManager.connected_players = players.duplicate(true)
	MultiplayerManager.local_player_info["major_god"] = MAJOR_GODS[my_god_idx]["id"]
	MultiplayerManager.local_player_info["team_id"] = my_team
	MultiplayerManager.local_player_info["ready"] = false
	MultiplayerManager.connected_players[1] = MultiplayerManager.local_player_info.duplicate(true)
	MultiplayerManager.match_config["game_mode"] = MODE_IDS[0]
	MultiplayerManager.update_match_config("mediterranean", _selected_map_id, MAP_SIZE_IDS[0], GameState.map_seed)
	MultiplayerManager.match_config["game_mode"] = MODE_IDS[0]
	_refresh_players_ui()
	start_btn.disabled = false
	ready_btn.disabled = false
	ready_btn.button_pressed = false
	_set_own_ready_visual(false)
	host_btn.disabled = true
	join_btn.disabled = true
	var rcode: String = MultiplayerManager.room_code
	status_label.text = "Sala %s criada na porta %d. Aguardando jogadores..." % [rcode, port]
	signal_host_started.emit(MAJOR_GODS[my_god_idx]["pantheon"], "norse")

func _on_join_pressed() -> void:
	var ip := ip_input.text.strip_edges()
	var port: int = int(port_input.text) if port_input.text.is_valid_int() else DEFAULT_PORT
	if ip.is_empty() or MultiplayerManager == null:
		status_label.text = "Informe o IP do host e tente novamente."
		return
	var error_code: Error = MultiplayerManager.join_game(ip, port, _get_local_player_name(), MAJOR_GODS[my_god_idx]["pantheon"])
	if error_code != OK:
		status_label.text = "Falha ao conectar em %s:%d (código %d)." % [ip, port, error_code]
		return
	multiplayer_peer = multiplayer.multiplayer_peer as ENetMultiplayerPeer
	is_host = false
	biome_opt.disabled = true
	mode_opt.disabled = true
	size_opt.disabled = true
	status_label.text = "Conectando a %s:%d..." % [ip, port]

func _get_local_player_name() -> String:
	if OlympusProfileManager != null:
		return String(OlympusProfileManager.player_name)
	return "Jogador"

func _on_manager_server_created() -> void:
	status_label.text = "Sala %s criada na porta %d. Aguardando jogadores..." % [MultiplayerManager.room_code, MultiplayerManager.active_port]
	_apply_room_authority(true)

func _on_lan_server_found(server_info: Dictionary) -> void:
	var address: String = String(server_info.get("ip", ""))
	var port: int = int(server_info.get("port", MultiplayerManager.DEFAULT_PORT))
	if address.is_empty():
		return
	var room_name: String = String(server_info.get("host_name", "Host"))
	var room_code: String = String(server_info.get("room_code", "LAN"))
	status_label.text = "Sala LAN encontrada: %s (%s) em %s:%d" % [room_name, room_code, address, port]
	if host_btn.disabled:
		return
	ip_input.text = address
	port_input.text = str(port)

func _on_manager_connection_succeeded() -> void:
	if is_host:
		return
	status_label.text = "Conectado à sala! Marque Pronto e aguarde o Host."
	host_btn.disabled = true
	join_btn.disabled = true
	ready_btn.disabled = false
	_apply_room_authority(false)
	var my_id: int = multiplayer.get_unique_id()
	signal_player_joined.emit(my_id, MAJOR_GODS[my_god_idx]["pantheon"])
	_send_my_state()

func _on_manager_connection_failed() -> void:
	status_label.text = "Falha na conexão com o Host. Confira IP e porta."
	host_btn.disabled = false
	join_btn.disabled = false
	ready_btn.disabled = true
	start_btn.disabled = true

func _on_manager_player_connected(peer_id: int, player_info: Dictionary) -> void:
	players[peer_id] = _make_lobby_player(player_info)
	_refresh_players_ui()

func _on_manager_player_disconnected(peer_id: int) -> void:
	players.erase(peer_id)
	_refresh_players_ui()

func _on_manager_lobby_updated(updated_players: Dictionary) -> void:
	players.clear()
	for peer_id: Variant in updated_players:
		players[int(peer_id)] = _make_lobby_player(updated_players[peer_id])
	var self_id: int = multiplayer.get_unique_id()
	if updated_players.has(self_id):
		MultiplayerManager.local_player_info = updated_players[self_id].duplicate(true)
		color_opt.select(clampi(int(updated_players[self_id].get("color_id", 0)), 0, 11))
		my_ready = bool(updated_players[self_id].get("ready", false))
		ready_btn.set_pressed_no_signal(my_ready)
		_set_own_ready_visual(my_ready)
	_refresh_players_ui()
	if not is_host:
		_on_manager_room_settings_changed(MultiplayerManager.match_config)
	if is_host:
		var local_player: Dictionary = players.get(1, {})
		var ready: bool = bool(local_player.get("ready", false))
		my_ready = ready
		if ready_btn != null:
			ready_btn.set_pressed_no_signal(ready)
			_set_own_ready_visual(ready)
		if start_btn != null:
			start_btn.disabled = not MultiplayerManager.are_all_players_ready()

func _on_manager_chat_message(sender_name: String, message: String) -> void:
	chat_log.append_text("[b]%s:[/b] %s\n" % [sender_name, message])

func _on_manager_match_starting(config: Dictionary, synced_players: Dictionary) -> void:
	if get_tree().current_scene != self:
		return
	# MultiplayerManager configura o GameState uma única vez para todos os peers.
	signal_game_starting.emit()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _god_index_for_pantheon(pantheon: String) -> int:
	for index: int in range(MAJOR_GODS.size()):
		if String(MAJOR_GODS[index]["pantheon"]) == pantheon:
			return index
	return 0

func _god_index_for_player(player_info: Dictionary) -> int:
	var major_god: String = String(player_info.get("major_god", ""))
	for index: int in range(MAJOR_GODS.size()):
		if String(MAJOR_GODS[index]["id"]) == major_god:
			return index
	return _god_index_for_pantheon(String(player_info.get("pantheon", "greek")))

func _make_lobby_player(player_info: Dictionary) -> Dictionary:
	return {
		"slot_id": int(player_info.get("slot_id", 1)),
		"color_id": int(player_info.get("color_id", 0)),
		"name": String(player_info.get("name", "Jogador")),
		"god_idx": _god_index_for_player(player_info),
		"team": int(player_info.get("team_id", 1)),
		"ready": bool(player_info.get("ready", false)),
	}

func _on_manager_room_settings_changed(config: Dictionary) -> void:
	visibility_opt.select(1 if String(config.get("visibility", "normal")) == "revealed" else 0)
	_selected_map_id = String(config.get("map_preset", _selected_map_id))
	var biome_index: int = MAP_PRESET_IDS.find(_selected_map_id)
	if biome_index >= 0:
		biome_opt.select(biome_index)
	var mode_value: Variant = config.get("game_mode", MODE_IDS[0])
	selected_mode_idx = MODE_IDS.find(String(mode_value)) if MODE_IDS.has(String(mode_value)) else clampi(int(mode_value), 0, MODE_IDS.size() - 1)
	mode_opt.select(selected_mode_idx)
	var synced_size: String = String(config.get("map_size", "standard"))
	selected_size_idx = maxi(MAP_SIZE_IDS.find(synced_size), 0)
	size_opt.select(clampi(selected_size_idx, 0, MAP_SIZE_IDS.size() - 1))
	if not is_host:
		var map_name: String = String(OlympusRandomMapPresets.get_preset(_selected_map_id).get("name", _selected_map_id))
		status_label.text = "Configuração da sala: %s · %s · %s" % [map_name, MODE_LABELS[selected_mode_idx], MAP_SIZE_LABELS[selected_size_idx]]

func _on_god_selected(idx: int) -> void:
	my_god_idx = idx
	_send_my_state()

func _on_team_selected(idx: int) -> void:
	my_team = idx + 1
	_send_my_state()

func _on_ready_toggled(pressed: bool) -> void:
	my_ready = pressed
	_set_own_ready_visual(pressed)
	_send_my_state()

func _set_own_ready_visual(is_ready: bool) -> void:
	if ready_btn == null:
		return
	ready_btn.text = "PRONTO — VERDE" if is_ready else "NÃO PRONTO — VERMELHO"
	ready_btn.add_theme_color_override("font_color", Color("#42df72") if is_ready else Color("#ff5b55"))
	var peer_id: int = multiplayer.get_unique_id() if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active else 1
	if players.has(peer_id):
		players[peer_id]["ready"] = is_ready

func _apply_room_authority(host: bool) -> void:
	is_host = host
	biome_opt.disabled = not host
	_map_button.disabled = not host
	mode_opt.disabled = not host
	size_opt.disabled = not host
	visibility_opt.disabled = not host
	ready_btn.disabled = MultiplayerManager == null or not MultiplayerManager.is_multiplayer_active
	start_btn.visible = host
	start_btn.disabled = not host or not MultiplayerManager.are_all_players_ready()

func _send_my_state() -> void:
	if MultiplayerManager == null:
		return
	MultiplayerManager.local_player_info["pantheon"] = MAJOR_GODS[my_god_idx]["pantheon"]
	MultiplayerManager.local_player_info["major_god"] = MAJOR_GODS[my_god_idx]["id"]
	MultiplayerManager.local_player_info["team_id"] = my_team
	if MultiplayerManager.is_host:
		MultiplayerManager.local_player_info["ready"] = my_ready
		players[1] = _make_lobby_player(MultiplayerManager.local_player_info)
		MultiplayerManager.connected_players[1] = MultiplayerManager.local_player_info.duplicate(true)
		_refresh_players_ui()
	elif MultiplayerManager.is_multiplayer_active:
		MultiplayerManager.local_player_info["ready"] = my_ready
		MultiplayerManager.rpc_id(1, "rpc_update_player_options", MAJOR_GODS[my_god_idx]["pantheon"], MAJOR_GODS[my_god_idx]["id"], my_team)
		MultiplayerManager.set_local_ready(my_ready)

func _on_biome_selected(idx: int) -> void:
	if not is_host:
		return
	_selected_map_id = MAP_PRESET_IDS[idx]
	var selected_map: Dictionary = OlympusRandomMapPresets.get_preset(_selected_map_id)
	var selected_map_name: String = String(selected_map.get("name", _selected_map_id))
	var selected_map_detail: String = String(selected_map.get("tagline", ""))
	status_label.text = "%s — %s" % [selected_map_name, selected_map_detail]
	_update_map_preview()
	_broadcast_settings()

func _update_map_preview() -> void:
	if _map_preview == null or _map_description == null:
		return
	var map_data: Dictionary = OlympusRandomMapPresets.get_preset(_selected_map_id)
	var image_id: String = _selected_map_id.replace(" ", "_")
	if _selected_map_id == "alfheim":
		image_id = "altheim"
	elif _selected_map_id == "megaopolis":
		image_id = "megalopolis"
	var image_path: String = "res://assets/textures/ui/aom_original/ui_map_%s_128x128.png" % image_id
	if ResourceLoader.exists(image_path):
		_map_preview.texture = load(image_path) as Texture2D
	else:
		_map_preview.texture = load("res://assets/textures/ui/aom_original/ui_map_random_256x256.png") as Texture2D
	_map_button.text = String(map_data.get("name", _selected_map_id))
	_map_description.text = "%s\n%s" % [String(map_data.get("tagline", "")), String(map_data.get("description", ""))]

func _on_mode_selected(idx: int) -> void:
	if not is_host:
		return
	selected_mode_idx = idx
	_broadcast_settings()

func _on_size_selected(idx: int) -> void:
	if not is_host:
		return
	selected_size_idx = idx
	_broadcast_settings()

func _broadcast_settings() -> void:
	if is_host and multiplayer.multiplayer_peer != null:
		var map_size: String = MAP_SIZE_IDS[clampi(selected_size_idx, 0, MAP_SIZE_IDS.size() - 1)]
		var biome_id: String = String(OlympusRandomMapPresets.get_preset(_selected_map_id).get("default_biome", "mediterranean"))
		MultiplayerManager.update_match_config(biome_id, _selected_map_id, map_size, GameState.map_seed)
		MultiplayerManager.match_config["game_mode"] = MODE_IDS[selected_mode_idx]
		MultiplayerManager.rpc("rpc_sync_lobby", MultiplayerManager.connected_players, MultiplayerManager.match_config)

func _on_chat_submitted(text: String) -> void:
	var msg := text.strip_edges()
	if msg.is_empty():
		return
	chat_input.clear()
	if multiplayer.multiplayer_peer != null and MultiplayerManager != null:
		MultiplayerManager.send_chat_message(msg)

func _refresh_players_ui() -> void:
	for child in players_vbox.get_children():
		if child != players_vbox.get_child(0):
			child.queue_free()
	for slot: int in range(1, MAX_PLAYERS + 1):
		var info: Dictionary = {}
		for candidate: Dictionary in players.values():
			if int(candidate.get("slot_id", 1)) == slot:
				info = candidate
				break
		if info.is_empty():
			var vacant := Label.new()
			vacant.text = "%02d  •  Vaga aberta" % slot
			vacant.custom_minimum_size.y = 36
			players_vbox.add_child(vacant)
			continue
		var g_idx: int = clampi(int(info.get("god_idx", 0)), 0, MAJOR_GODS.size() - 1)
		var god_name: String = MAJOR_GODS[g_idx]["label"]
		var team_num: int = int(info.get("team", 1))
		var is_ready: bool = bool(info.get("ready", false))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var state_color := Color("#44df74") if is_ready else Color("#e64a4a")
		var local_row: bool = MultiplayerManager.is_multiplayer_active and players.get(multiplayer.get_unique_id(), {}).get("slot_id", -1) == slot
		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(16, 16)
		swatch.color = MultiplayerManager.PLAYER_COLORS[clampi(int(info.get("color_id", 0)), 0, 11)]
		row.add_child(swatch)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%02d  %s · Time %d" % [slot, info.get("name", "Jogador"), team_num]
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row.add_child(lbl)
		var god_button := Button.new()
		god_button.text = god_name.get_slice(" (", 0)
		god_button.custom_minimum_size.y = 48
		god_button.disabled = not local_row
		god_button.pressed.connect(_open_god_picker)
		row.add_child(god_button)
		var ready_button := Button.new()
		ready_button.text = "✓ Pronto" if is_ready else "○ Aguardando"
		ready_button.custom_minimum_size.y = 48
		ready_button.add_theme_color_override("font_color", state_color)
		ready_button.add_theme_color_override("font_disabled_color", state_color)
		ready_button.disabled = not local_row
		ready_button.pressed.connect(func() -> void: ready_btn.button_pressed = not ready_btn.button_pressed)
		row.add_child(ready_button)
		players_vbox.add_child(row)

func _on_start_pressed() -> void:
	if not is_host:
		return
	if MultiplayerManager == null:
		status_label.text = "Gerenciador de multiplayer indisponível."
		return
	for pid in players:
		if not bool(players[pid].get("ready", false)):
			status_label.text = "Aguardando todos os jogadores marcarem PRONTO."
			return
	var shared_seed: int = randi() % 900000 + 100000
	var size_id: String = MAP_SIZE_IDS[clampi(selected_size_idx, 0, MAP_SIZE_IDS.size() - 1)]
	MultiplayerManager.match_config["game_mode"] = MODE_IDS[selected_mode_idx]
	# O estado validado pelo anfitrião preserva token, slot e cor.
	var biome_id: String = String(OlympusRandomMapPresets.get_preset(_selected_map_id).get("default_biome", "mediterranean"))
	MultiplayerManager.start_multiplayer_match(biome_id, shared_seed, _selected_map_id, size_id)

func _players_to_network() -> Dictionary:
	var network_players: Dictionary = {}
	for peer_key: Variant in players:
		var peer_id: int = int(peer_key)
		var entry: Dictionary = players[peer_key]
		var god_index: int = clampi(int(entry.get("god_idx", 0)), 0, MAJOR_GODS.size() - 1)
		network_players[peer_id] = {
			"slot_id": int(entry.get("slot_id", 1)),
		"name": String(entry.get("name", "Jogador")),
			"pantheon": String(MAJOR_GODS[god_index]["pantheon"]),
			"major_god": String(MAJOR_GODS[god_index]["id"]),
			"team_id": int(entry.get("team", 1)),
			"ready": bool(entry.get("ready", false)),
			"faction": "player" if peer_id == 1 else "enemy",
		}
	return network_players

func _on_back_pressed() -> void:
	if MultiplayerManager != null:
		MultiplayerManager.cleanup_network()
		if MultiplayerManager.lan_server_found.is_connected(_on_lan_server_found):
			MultiplayerManager.lan_server_found.disconnect(_on_lan_server_found)
	elif multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = null
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


func _open_god_picker() -> void:
	var entries: Array[Dictionary] = []
	for god: Dictionary in MAJOR_GODS:
		var god_id: String = String(god["id"]).trim_suffix("_major")
		entries.append({"label": String(god["label"]).get_slice(" (", 0), "texture": "res://assets/textures/ui/aom_original/ui_god_%s_128x128.png" % god_id})
	_god_picker.open_picker("Escolha seu deus maior", entries, god_opt.selected)

func _open_map_picker() -> void:
	if not is_host:
		return
	var entries: Array[Dictionary] = []
	for map_id: String in MAP_PRESET_IDS:
		var image_id: String = map_id.replace(" ", "_")
		if map_id == "alfheim":
			image_id = "altheim"
		elif map_id == "megaopolis":
			image_id = "megalopolis"
		var data: Dictionary = OlympusRandomMapPresets.get_preset(map_id)
		entries.append({"label": String(data.get("name", map_id)), "texture": "res://assets/textures/ui/aom_original/ui_map_%s_128x128.png" % image_id})
	_map_picker.open_picker("Escolha o mapa", entries, biome_opt.selected)

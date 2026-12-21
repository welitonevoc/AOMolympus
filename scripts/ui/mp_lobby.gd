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
var _ping_label: Label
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
var handicap_mode_opt: OptionButton
var handicap_percent_opt: OptionButton
var population_limit_opt: OptionButton
var starting_resources_opt: OptionButton
var _connect_btn: Button
var _code_input: LineEdit
var _other_settings: MPOtherSettingsScreen
var _leave_room_dialog: ConfirmationDialog
var _kick_player_dialog: ConfirmationDialog
var _room_error_dialog: AcceptDialog
var _pending_kick_slot: int = -1
var _local_handicap_percent: int = 100
var size_opt: OptionButton
var _map_preview: TextureRect
var _map_description: Label
var _player_rows: Dictionary = {}
var _local_slot_id: int = 1
var _room_config_controls: Array[Control] = []
var _selected_map_id: String = "mediterranean"
var _ready_guard: bool = false
var _slots_summary_label: Label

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
		if not MultiplayerManager.ping_updated.is_connected(_on_manager_ping_updated):
			MultiplayerManager.ping_updated.connect(_on_manager_ping_updated)
		if not MultiplayerManager.server_disconnected.is_connected(_on_manager_server_disconnected):
			MultiplayerManager.server_disconnected.connect(_on_manager_server_disconnected)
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
		if not MultiplayerManager.match_start_rejected.is_connected(_on_manager_match_start_rejected):
			MultiplayerManager.match_start_rejected.connect(_on_manager_match_start_rejected)
		if not MultiplayerManager.match_config_updated.is_connected(_on_manager_room_settings_changed):
			MultiplayerManager.match_config_updated.connect(_on_manager_room_settings_changed)
		for chat_item: Dictionary in MultiplayerManager.chat_history:
			chat_log.append_text("[b]%s:[/b] %s\n" % [String(chat_item.get("sender", "")), String(chat_item.get("message", ""))])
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
	conn_bar.visible = MultiplayerManager == null or not MultiplayerManager.is_multiplayer_active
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

	# Nova UI para conexão por código de sala
	_connect_btn = Button.new()
	_connect_btn.text = "CONECTAR"
	_connect_btn.custom_minimum_size = Vector2(120, 38)
	_connect_btn.add_theme_font_size_override("font_size", 12)
	_connect_btn.add_theme_color_override("font_color", Color8(18, 44, 66))
	_connect_btn.add_theme_constant_override("outline_size", 0)
	_connect_btn.focus_mode = Control.FOCUS_NONE
	_connect_btn.pressed.connect(_on_connect_pressed)
	conn_bar.add_child(_connect_btn)

	_code_input = LineEdit.new()
	_code_input.custom_minimum_size = Vector2(150, 36)
	_code_input.add_theme_font_size_override("font_size", 12)
	_code_input.add_theme_color_override("font_color", Color("#f3e5bd"))
	_code_input.placeholder_text = "Digite o código da sala (ex: OLYM-4821)"
	conn_bar.add_child(_code_input)

	status_label = Label.new()
	status_label.text = "Escolha Criar Sala ou Entrar para conectar."
	status_label.add_theme_color_override("font_color", Color(0.85, 0.82, 0.72))
	root.add_child(status_label)
	_ping_label = Label.new()
	_ping_label.text = "Ping: --"
	_ping_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ping_label.add_theme_color_override("font_color", Color("#94a3b8"))
	root.add_child(_ping_label)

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
	_slots_summary_label = Label.new()
	_slots_summary_label.text = "0/12 participantes · 12 slots disponíveis"
	_slots_summary_label.add_theme_color_override("font_color", Color("#94a3b8"))
	players_content.add_child(_slots_summary_label)
	var player_scroll := ScrollContainer.new()
	player_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	player_scroll.custom_minimum_size.y = 160
	players_content.add_child(player_scroll)
	players_vbox = VBoxContainer.new()
	players_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	player_scroll.add_child(players_vbox)
	for slot_id: int in range(1, MAX_PLAYERS + 1):
		_player_rows[slot_id] = _create_player_row(slot_id)
		players_vbox.add_child(_player_rows[slot_id]["root"])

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
	chat_input.max_length = 256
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
	var other_settings_btn := Button.new()
	other_settings_btn.text = "OUTRAS CONFIGURAÇÕES"
	other_settings_btn.pressed.connect(_open_other_settings)
	s_vbox.add_child(other_settings_btn)
	var game_settings_btn := Button.new()
	game_settings_btn.text = "REGRAS DA PARTIDA"
	game_settings_btn.pressed.connect(_open_game_settings_dialog)
	s_vbox.add_child(game_settings_btn)
	var custom_rules_btn := Button.new()
	custom_rules_btn.text = "REGRAS CUSTOM"
	custom_rules_btn.pressed.connect(_open_custom_rules_dialog)
	s_vbox.add_child(custom_rules_btn)
	var status_btn := Button.new()
	status_btn.text = "STATUS DA SALA"
	status_btn.pressed.connect(_open_player_status_dialog)
	s_vbox.add_child(status_btn)
	var handicap_label := Label.new()
	handicap_label.text = "HANDICAP"
	s_vbox.add_child(handicap_label)
	handicap_mode_opt = OptionButton.new()
	handicap_mode_opt.add_item("Normal")
	handicap_mode_opt.add_item("Free")
	handicap_mode_opt.add_item("Fairest · requer rating")
	handicap_mode_opt.set_item_disabled(2, true)
	handicap_mode_opt.add_item("Practice")
	handicap_mode_opt.item_selected.connect(_on_handicap_mode_selected)
	s_vbox.add_child(handicap_mode_opt)
	handicap_percent_opt = OptionButton.new()
	for percent: int in range(0, 501, 25):
		handicap_percent_opt.add_item("%d%%" % percent)
	handicap_percent_opt.select(4)
	handicap_percent_opt.item_selected.connect(_on_handicap_percent_selected)
	s_vbox.add_child(handicap_percent_opt)
	var population_label := Label.new()
	population_label.text = "LIMITE DE POPULAÇÃO"
	s_vbox.add_child(population_label)
	population_limit_opt = OptionButton.new()
	for limit: int in [100, 200, 300, 400, 500]:
		population_limit_opt.add_item("%d" % limit)
	population_limit_opt.item_selected.connect(func(index: int) -> void:
		if is_host:
			MultiplayerManager.match_config["population_limit"] = [100, 200, 300, 400, 500][index]
			_broadcast_settings()
	)
	s_vbox.add_child(population_limit_opt)
	var res_lbl := Label.new()
	res_lbl.text = "RECURSOS INICIAIS"
	s_vbox.add_child(res_lbl)
	starting_resources_opt = OptionButton.new()
	starting_resources_opt.add_item("Padrão")
	starting_resources_opt.add_item("Abundante")
	starting_resources_opt.add_item("Deathmatch")
	starting_resources_opt.item_selected.connect(func(index: int) -> void:
		if is_host:
			MultiplayerManager.match_config["starting_resources"] = ["standard", "abundant", "deathmatch"][index]
			_broadcast_settings()
	)
	s_vbox.add_child(starting_resources_opt)
	s_vbox.add_child(res_lbl)

	# Footer
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	root.add_child(footer)

	ready_btn = Button.new()
	ready_btn.text = "Pronto"
	ready_btn.toggle_mode = true
	ready_btn.focus_mode = Control.FOCUS_ALL
	ready_btn.disabled = true
	ready_btn.custom_minimum_size = Vector2(140, 42)
	ready_btn.toggled.connect(_on_ready_toggled)
	ready_btn.add_theme_color_override("font_color", Color("#ff5a55"))
	footer.add_child(ready_btn)

	start_btn = Button.new()
	start_btn.text = "Iniciar Partida"
	start_btn.focus_mode = Control.FOCUS_ALL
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
		_show_room_error("Informe o IP do host e tente novamente.")
		return
	var error_code: Error = MultiplayerManager.join_game(ip, port, _get_local_player_name(), MAJOR_GODS[my_god_idx]["pantheon"])
	if error_code != OK:
		_show_room_error("Falha ao conectar em %s:%d (código %d)." % [ip, port, error_code])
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

func _on_connect_pressed() -> void:
	var code := _code_input.text.strip_edges()
	if code.is_empty():
		return
	var parts: Array[String] = code.split(" ")
	if len(parts) < 2:
		return
	var host: String = parts[0]
	var port: int = int(parts[1])
	var room_code: String = parts[2].strip_edges().to_upper() if len(parts) > 2 else ""
	MultiplayerManager.local_player_info["room_code"] = room_code
	multiplayer_peer = multiplayer.multiplayer_peer as ENetMultiplayerPeer
	is_host = false
	biome_opt.disabled = true
	mode_opt.disabled = true
	size_opt.disabled = true
	status_label.text = "Conectando a %s:%d... Código da sala: %s" % [host, port, room_code]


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
	_show_room_error("Falha na conexão com o Host. Confira IP e porta.")
	host_btn.disabled = false
	join_btn.disabled = false
	ready_btn.disabled = true
	start_btn.disabled = true


func _on_manager_match_start_rejected(reason: String) -> void:
	_show_room_error(reason)
	_apply_room_authority(is_host)


func _on_manager_ping_updated(ms: int) -> void:
	if _ping_label == null:
		return
	_ping_label.text = "Ping: %d ms" % ms
	_ping_label.add_theme_color_override("font_color", Color("#4ade80") if ms < 100 else (Color("#facc15") if ms < 200 else Color("#f87171")))


func _on_manager_server_disconnected() -> void:
	if is_host:
		return
	_show_room_error("O anfitrião encerrou a sala ou a conexão foi perdida.")
	host_btn.disabled = false
	join_btn.disabled = false
	ready_btn.disabled = true
	start_btn.disabled = true

func _show_room_error(message: String) -> void:
	status_label.text = message
	if _room_error_dialog == null:
		_room_error_dialog = AcceptDialog.new()
		_room_error_dialog.title = "ERRO DA SALA"
		add_child(_room_error_dialog)
	_room_error_dialog.dialog_text = message
	_room_error_dialog.popup_centered(Vector2i(380, 160))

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
	var self_id: int = multiplayer.get_unique_id() if MultiplayerManager.is_multiplayer_active else 1
	if updated_players.has(self_id):
		MultiplayerManager.local_player_info = updated_players[self_id].duplicate(true)
		color_opt.select(clampi(int(updated_players[self_id].get("color_id", 0)), 0, 11))
		my_ready = bool(updated_players[self_id].get("ready", false))
		ready_btn.set_pressed_no_signal(my_ready)
		if not is_host:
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
			if not is_host:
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
		"handicap_percent": int(player_info.get("handicap_percent", 100)),
		"name": String(player_info.get("name", "Jogador")),
		"god_idx": _god_index_for_player(player_info),
		"team": int(player_info.get("team_id", 1)),
		"ready": bool(player_info.get("ready", false)),
	}

func _on_manager_room_settings_changed(config: Dictionary) -> void:
	visibility_opt.select(1 if String(config.get("visibility", "normal")) == "revealed" else 0)
	var handicap_modes: Array[String] = ["normal", "free", "fairest", "practice"]
	var handicap_index: int = handicap_modes.find(String(config.get("handicap_mode", "normal")))
	handicap_mode_opt.select(maxi(handicap_index, 0))
	handicap_percent_opt.select(clampi(int(config.get("handicap_percent", 100)) / 25, 0, 20))
	handicap_percent_opt.disabled = not is_host or handicap_index != 1
	population_limit_opt.select(clampi(int(config.get("population_limit", 300)) / 100 - 1, 0, 4))
	population_limit_opt.disabled = not is_host
	starting_resources_opt.select(["standard", "abundant", "deathmatch"].find(String(config.get("starting_resources", "standard"))))
	starting_resources_opt.disabled = not is_host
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
	_refresh_players_ui()
	if not is_host:
		var map_name: String = String(OlympusRandomMapPresets.get_preset(_selected_map_id).get("name", _selected_map_id))
		status_label.text = "Configuração da sala: %s · %s · %s" % [map_name, MODE_LABELS[selected_mode_idx], MAP_SIZE_LABELS[selected_size_idx]]

func _on_god_selected(idx: int) -> void:
	my_god_idx = idx
	_god_button.text = String(MAJOR_GODS[idx]["label"]).get_slice(" (", 0)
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
	handicap_mode_opt.disabled = not host
	handicap_percent_opt.disabled = not host or handicap_mode_opt.selected != 1
	ready_btn.disabled = host or MultiplayerManager == null or not MultiplayerManager.is_multiplayer_active
	if host:
		ready_btn.button_pressed = false
		ready_btn.text = "ANFITRIÃO — INICIAR"
		ready_btn.add_theme_color_override("font_color", Color("#f6d365"))
	else:
		_set_own_ready_visual(my_ready)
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
		MultiplayerManager.update_local_player_options(MAJOR_GODS[my_god_idx]["pantheon"], MAJOR_GODS[my_god_idx]["id"], my_team)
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

func _on_handicap_mode_selected(idx: int) -> void:
	if not is_host:
		return
	var modes: Array[String] = ["normal", "free", "fairest", "practice"]
	MultiplayerManager.match_config["handicap_mode"] = modes[idx]
	handicap_percent_opt.disabled = idx != 1
	_broadcast_settings()

func _on_handicap_percent_selected(index: int) -> void:
	_local_handicap_percent = index * 25
	if MultiplayerManager == null:
		return
	MultiplayerManager.local_player_info["handicap_percent"] = _local_handicap_percent
	if is_host:
		MultiplayerManager.connected_players[1] = MultiplayerManager.local_player_info.duplicate(true)
		MultiplayerManager.lobby_updated.emit(MultiplayerManager.connected_players)
	elif MultiplayerManager.is_multiplayer_active:
		MultiplayerManager.rpc_id(1, "rpc_update_player_handicap", _local_handicap_percent)

func _broadcast_settings() -> void:
	if is_host and multiplayer.multiplayer_peer != null:
		for peer_id: Variant in MultiplayerManager.connected_players:
			if int(peer_id) != 1:
				MultiplayerManager.connected_players[peer_id]["ready"] = false
				if players.has(int(peer_id)):
					players[int(peer_id)]["ready"] = false
		var map_size: String = MAP_SIZE_IDS[clampi(selected_size_idx, 0, MAP_SIZE_IDS.size() - 1)]
		var biome_id: String = String(OlympusRandomMapPresets.get_preset(_selected_map_id).get("default_biome", "mediterranean"))
		MultiplayerManager.match_config["game_mode"] = MODE_IDS[selected_mode_idx]
		MultiplayerManager.update_match_config(biome_id, _selected_map_id, map_size, GameState.map_seed)
		MultiplayerManager.rpc("rpc_sync_lobby", MultiplayerManager.connected_players, MultiplayerManager.match_config)

func _on_chat_submitted(text: String) -> void:
	var msg := text.strip_edges()
	if msg.is_empty():
		status_label.text = "Digite uma mensagem antes de enviar."
		return
	chat_input.clear()
	if multiplayer.multiplayer_peer != null and MultiplayerManager != null:
		MultiplayerManager.send_chat_message(msg)
	else:
		status_label.text = "Conecte-se a uma sala para enviar mensagens."

func _open_other_settings() -> void:
	if not is_host:
		return
	if _other_settings == null:
		_other_settings = MPOtherSettingsScreen.new()
		_other_settings.confirmado.connect(_on_other_settings_confirmed)
		_other_settings.cancelado.connect(func() -> void: _other_settings.queue_free(); _other_settings = null)
		add_child(_other_settings)
	_other_settings.load_config(MultiplayerManager.match_config)
	_other_settings.visible = true

func _on_other_settings_confirmed(config: Dictionary) -> void:
	MultiplayerManager.match_config.merge({
		"cheats": bool(config.get("cheats", false)),
		"revealed_map": bool(config.get("revelar_mapa", false)),
		"locked_teams": bool(config.get("equipes_travadas", true)),
		"visibility": "revealed" if bool(config.get("revelar_mapa", false)) else "normal",
	}, true)
	_broadcast_settings()
	_other_settings.queue_free()
	_other_settings = null

func _on_slot_god_pressed(slot_id: int) -> void:
	if is_host:
		var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
		if ai_slots.has(slot_id):
			var ai_info: Dictionary = ai_slots[slot_id]
			ai_info["god_idx"] = (int(ai_info.get("god_idx", 0)) + 1) % MAJOR_GODS.size()
			ai_slots[slot_id] = ai_info
			MultiplayerManager.match_config["ai_slots"] = ai_slots
			_broadcast_settings()
			_refresh_players_ui()
			return
	if slot_id == _local_slot_id:
		_open_god_picker()

func _on_slot_team_selected(index: int, slot_id: int) -> void:
	var selected_team: int = slot_id if index == 0 else index
	if slot_id == _local_slot_id and not is_host and bool(MultiplayerManager.match_config.get("locked_teams", false)):
		team_opt.select(clampi(my_team - 1, 0, MAX_PLAYERS - 1))
		status_label.text = "As equipes estão bloqueadas pelo anfitrião."
		return
	if is_host:
		var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
		if ai_slots.has(slot_id):
			var ai_info: Dictionary = ai_slots[slot_id]
			ai_info["team_id"] = selected_team
			ai_slots[slot_id] = ai_info
			MultiplayerManager.match_config["ai_slots"] = ai_slots
			_broadcast_settings()
			return
	if slot_id != _local_slot_id:
		return
	my_team = selected_team
	_send_my_state()

func _create_player_row(slot_id: int) -> Dictionary:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 54
	row.add_theme_constant_override("separation", 8)
	var color_swatch := ColorRect.new()
	color_swatch.custom_minimum_size = Vector2(22, 22)
	row.add_child(color_swatch)
	var color_button := Button.new()
	color_button.text = "●"
	color_button.custom_minimum_size = Vector2(34, 48)
	color_button.pressed.connect(_on_slot_color_pressed.bind(slot_id))
	row.add_child(color_button)
	var name_label := Label.new()
	name_label.custom_minimum_size.x = 120
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	var god_button := Button.new()
	god_button.custom_minimum_size = Vector2(102, 48)
	god_button.pressed.connect(_on_slot_god_pressed.bind(slot_id))
	row.add_child(god_button)
	var team_select := OptionButton.new()
	team_select.custom_minimum_size = Vector2(95, 48)
	team_select.add_item("Sem time")
	for team_id: int in range(1, 5):
		team_select.add_item("Equipe %d" % team_id)
	team_select.item_selected.connect(_on_slot_team_selected.bind(slot_id))
	row.add_child(team_select)
	var ready_indicator := Label.new()
	ready_indicator.custom_minimum_size = Vector2(104, 48)
	ready_indicator.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(ready_indicator)
	var ai_button := Button.new()
	ai_button.text = "IA"
	ai_button.custom_minimum_size = Vector2(64, 48)
	ai_button.pressed.connect(_on_slot_ai_pressed.bind(slot_id))
	row.add_child(ai_button)
	var handicap_button := Button.new()
	handicap_button.text = "100%"
	handicap_button.custom_minimum_size = Vector2(64, 48)
	handicap_button.pressed.connect(_on_slot_handicap_pressed.bind(slot_id))
	row.add_child(handicap_button)
	var kick_button := Button.new()
	kick_button.text = "Remover"
	kick_button.custom_minimum_size = Vector2(80, 48)
	kick_button.pressed.connect(_on_slot_kick_pressed.bind(slot_id))
	row.add_child(kick_button)
	return {"root": row, "color": color_swatch, "color_button": color_button, "name": name_label, "god": god_button, "team": team_select, "ready": ready_indicator, "ai": ai_button, "handicap": handicap_button, "kick": kick_button}


func _on_slot_handicap_pressed(slot_id: int) -> void:
	if not is_host or MultiplayerManager == null:
		return
	var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	if not ai_slots.has(slot_id):
		return
	var ai_info: Dictionary = ai_slots[slot_id]
	var values: Array[int] = [50, 75, 100, 125, 150, 200]
	var current: int = int(ai_info.get("handicap_percent", 100))
	var next_index: int = (values.find(current) + 1) % values.size()
	ai_info["handicap_percent"] = values[next_index]
	ai_slots[slot_id] = ai_info
	MultiplayerManager.match_config["ai_slots"] = ai_slots
	_broadcast_settings()
	_refresh_players_ui()


func _on_slot_color_pressed(slot_id: int) -> void:
	if not is_host or MultiplayerManager == null:
		return
	var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	if not ai_slots.has(slot_id):
		return
	var ai_info: Dictionary = ai_slots[slot_id]
	ai_info["color_id"] = (int(ai_info.get("color_id", slot_id - 1)) + 1) % MultiplayerManager.PLAYER_COLORS.size()
	ai_slots[slot_id] = ai_info
	MultiplayerManager.match_config["ai_slots"] = ai_slots
	_broadcast_settings()
	_refresh_players_ui()

func _on_slot_ai_pressed(slot_id: int) -> void:
	if not is_host or MultiplayerManager == null:
		return
	for player_info: Dictionary in MultiplayerManager.connected_players.values():
		if int(player_info.get("slot_id", -1)) == slot_id:
			status_label.text = "Desconecte o jogador do slot antes de adicionar IA."
			return
	var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	if ai_slots.has(slot_id):
		var ai_info: Dictionary = ai_slots[slot_id]
		var levels: Array[String] = ["normal", "moderate", "hard", "titan"]
		var current_level: int = levels.find(String(ai_info.get("difficulty", "normal")))
		if current_level < 0 or current_level >= levels.size() - 1:
			ai_slots.erase(slot_id)
		else:
			ai_info["difficulty"] = levels[current_level + 1]
			ai_slots[slot_id] = ai_info
	else:
		ai_slots[slot_id] = {"name": "Computador %d" % slot_id, "difficulty": "normal", "team_id": slot_id}
	MultiplayerManager.match_config["ai_slots"] = ai_slots
	_broadcast_settings()
	_refresh_players_ui()

func _on_slot_kick_pressed(slot_id: int) -> void:
	if not is_host or MultiplayerManager == null:
		return
	for peer_key: Variant in MultiplayerManager.connected_players:
		var player_info: Dictionary = MultiplayerManager.connected_players[peer_key]
		if int(player_info.get("slot_id", -1)) == slot_id and int(peer_key) != 1:
			_pending_kick_slot = slot_id
			if _kick_player_dialog == null:
				_kick_player_dialog = ConfirmationDialog.new()
				_kick_player_dialog.confirmed.connect(_confirm_kick_player)
				add_child(_kick_player_dialog)
			_kick_player_dialog.dialog_text = "Remover %s da sala?" % String(player_info.get("name", "este jogador"))
			_kick_player_dialog.popup_centered()
			return
	var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	ai_slots.erase(slot_id)
	MultiplayerManager.match_config["ai_slots"] = ai_slots
	_broadcast_settings()
	_refresh_players_ui()

func _confirm_kick_player() -> void:
	var target_slot: int = _pending_kick_slot
	_pending_kick_slot = -1
	if target_slot < 0 or MultiplayerManager == null or not is_host:
		return
	for peer_key: Variant in MultiplayerManager.connected_players:
		var player_info: Dictionary = MultiplayerManager.connected_players[peer_key]
		if int(player_info.get("slot_id", -1)) == target_slot and int(peer_key) != 1:
			MultiplayerManager.kick_player(int(peer_key))
			return

func _refresh_players_ui() -> void:
	if MultiplayerManager.is_multiplayer_active:
		_local_slot_id = int(MultiplayerManager.local_player_info.get("slot_id", 1))
	else:
		_local_slot_id = 1
	var occupied_count: int = 0
	var ai_slots_summary: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	for candidate: Dictionary in players.values():
		if not candidate.is_empty():
			occupied_count += 1
	for slot_key: Variant in ai_slots_summary:
		if not players.values().any(func(candidate: Dictionary) -> bool: return int(candidate.get("slot_id", -1)) == int(slot_key)):
			occupied_count += 1
	if _slots_summary_label != null:
		_slots_summary_label.text = "%d/%d participantes · %d slots disponíveis" % [occupied_count, MAX_PLAYERS, MAX_PLAYERS - occupied_count]
	for slot_id: int in range(1, MAX_PLAYERS + 1):
		var row: Dictionary = _player_rows[slot_id]
		var entry: Dictionary = {}
		for candidate: Dictionary in players.values():
			if int(candidate.get("slot_id", 1)) == slot_id:
				entry = candidate
				break
		var occupied: bool = not entry.is_empty()
		var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
		var ai_info: Dictionary = ai_slots.get(slot_id, {})
		occupied = occupied or not ai_info.is_empty()
		var local_row: bool = occupied and slot_id == _local_slot_id
		(row["root"] as Control).visible = true
		(row["color"] as ColorRect).color = MultiplayerManager.PLAYER_COLORS[clampi(int(entry.get("color_id", slot_id - 1)), 0, 11)]
		var name_label: Label = row["name"] as Label
		name_label.text = "%02d  %s" % [slot_id, String(ai_info.get("name", "Computador")) if not ai_info.is_empty() else (String(entry.get("name", "Vaga aberta")) if not entry.is_empty() else "Vaga aberta")]
		var god_button: Button = row["god"] as Button
		var god_index: int = clampi(int(ai_info.get("god_idx", entry.get("god_idx", 0))), 0, MAJOR_GODS.size() - 1)
		god_button.text = String(MAJOR_GODS[god_index]["label"]).get_slice(" (", 0) if occupied else "Deus"
		god_button.disabled = not (local_row or (is_host and not ai_info.is_empty()))
		var team_select: OptionButton = row["team"] as OptionButton
		var displayed_team: int = int(entry.get("team", 1))
		team_select.select(0 if displayed_team == slot_id else clampi(displayed_team, 1, 4))
		var teams_locked: bool = bool(MultiplayerManager.match_config.get("locked_teams", false))
		team_select.disabled = not (local_row or (is_host and not ai_info.is_empty())) or (teams_locked and not is_host)
		var ready_label: Label = row["ready"] as Label
		var slot_ready: bool = bool(ai_info.get("ready", true)) if not ai_info.is_empty() else bool(entry.get("ready", false))
		ready_label.text = ("● Pronto" if slot_ready else "● Aguardando") if occupied else "—"
		ready_label.add_theme_color_override("font_color", Color("#38d878") if slot_ready else Color("#e85c58"))
		var ai_button: Button = row["ai"] as Button
		ai_button.text = "IA %s" % String(ai_info.get("difficulty", "normal")).capitalize() if not ai_info.is_empty() else "+ IA"
		ai_button.visible = is_host
		var color_button: Button = row["color_button"] as Button
		color_button.visible = is_host and not ai_info.is_empty()
		color_button.modulate = MultiplayerManager.PLAYER_COLORS[clampi(int(ai_info.get("color_id", slot_id - 1)), 0, 11)]
		var handicap_button: Button = row["handicap"] as Button
		handicap_button.visible = is_host and not ai_info.is_empty()
		handicap_button.text = "%d%%" % int(ai_info.get("handicap_percent", 100))
		var kick_button: Button = row["kick"] as Button
		kick_button.visible = is_host and occupied and (not local_row)

func _on_start_pressed() -> void:
	if not is_host:
		return
	if MultiplayerManager == null:
		status_label.text = "Gerenciador de multiplayer indisponível."
		return
	var occupied_slots: Dictionary = {}
	var occupied_colors: Dictionary = {}
	var occupied_names: Dictionary = {}
	for pid in players:
		var human_info: Dictionary = players[pid]
		var human_name: String = String(human_info.get("name", "")).strip_edges()
		var name_key: String = human_name.to_lower()
		if human_name.is_empty() or occupied_names.has(name_key):
			_show_room_error("Cada participante precisa ter um nome único.")
			return
		occupied_names[name_key] = true
		var human_god_idx: int = int(human_info.get("god_idx", 0))
		if human_god_idx < 0 or human_god_idx >= MAJOR_GODS.size():
			_show_room_error("O deus maior de um jogador é inválido.")
			return
		var human_slot: int = int(human_info.get("slot_id", -1))
		if human_slot < 1 or human_slot > 12 or occupied_slots.has(human_slot):
			_show_room_error("Há um slot de jogador inválido ou duplicado.")
			return
		occupied_slots[human_slot] = true
		var human_color: int = int(human_info.get("color_id", int(pid) - 1))
		if occupied_colors.has(human_color):
			_show_room_error("Escolha uma cor diferente para cada jogador.")
			return
		occupied_colors[human_color] = true
		var human_handicap: int = int(human_info.get("handicap_percent", 100))
		if human_handicap < 0 or human_handicap > 500:
			_show_room_error("O handicap de um jogador é inválido.")
			return
		if int(human_info.get("team_id", 1)) < 1 or int(human_info.get("team_id", 1)) > MAX_PLAYERS:
			_show_room_error("Escolha uma equipe válida para todos os jogadores.")
			return
		if int(pid) != 1 and not bool(human_info.get("ready", false)):
			_show_room_error("Aguardando todos os jogadores marcarem PRONTO.")
			return
	var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	for ai_slot: Variant in ai_slots:
		var ai_info: Dictionary = ai_slots[ai_slot]
		var ai_slot_id: int = int(ai_slot)
		if ai_slot_id < 1 or ai_slot_id > 12 or occupied_slots.has(ai_slot_id):
			_show_room_error("Há um slot de IA inválido ou ocupado.")
			return
		if int(ai_info.get("team_id", ai_slot_id)) < 1 or int(ai_info.get("team_id", ai_slot_id)) > MAX_PLAYERS:
			_show_room_error("Escolha uma equipe válida para todas as IAs.")
			return
		var ai_difficulty: String = String(ai_info.get("difficulty", "normal"))
		if not ["normal", "moderate", "hard", "titan"].has(ai_difficulty):
			_show_room_error("A dificuldade de uma IA é inválida.")
			return
		var ai_god_idx: int = int(ai_info.get("god_idx", 0))
		if ai_god_idx < 0 or ai_god_idx >= MAJOR_GODS.size():
			_show_room_error("O deus maior de uma IA é inválido.")
			return
		occupied_slots[ai_slot_id] = true
		var ai_color: int = int(ai_info.get("color_id", ai_slot_id - 1))
		if occupied_colors.has(ai_color):
			_show_room_error("Escolha uma cor diferente para cada jogador.")
			return
		occupied_colors[ai_color] = true
		var ai_name: String = String(ai_info.get("name", "Computador %d" % ai_slot_id)).strip_edges()
		var ai_name_key: String = ai_name.to_lower()
		if ai_name.is_empty() or occupied_names.has(ai_name_key):
			_show_room_error("Cada participante precisa ter um nome único.")
			return
		occupied_names[ai_name_key] = true
		ai_info["ready"] = true
		ai_slots[ai_slot] = ai_info
	MultiplayerManager.match_config["ai_slots"] = ai_slots
	if players.size() + ai_slots.size() < 2:
		_show_room_error("Adicione pelo menos um adversário humano ou IA.")
		return
	if not MAP_PRESET_IDS.has(_selected_map_id):
		_show_room_error("O mapa selecionado não é válido.")
		return
	var selected_preset: Dictionary = OlympusRandomMapPresets.get_preset(_selected_map_id)
	if selected_preset.is_empty() or String(selected_preset.get("default_biome", "")).is_empty():
		_show_room_error("Os dados do mapa selecionado não estão disponíveis.")
		return
	if selected_mode_idx < 0 or selected_mode_idx >= MODE_IDS.size():
		_show_room_error("O modo de jogo selecionado não é válido.")
		return
	if selected_size_idx < 0 or selected_size_idx >= MAP_SIZE_IDS.size():
		_show_room_error("O tamanho do mapa selecionado não é válido.")
		return
	var visibility: String = String(MultiplayerManager.match_config.get("visibility", "normal"))
	if not ["normal", "revealed"].has(visibility):
		_show_room_error("A visibilidade do mapa é inválida.")
		return
	var starting_resources: String = String(MultiplayerManager.match_config.get("starting_resources", "standard"))
	if not ["standard", "abundant", "deathmatch"].has(starting_resources):
		_show_room_error("Os recursos iniciais são inválidos.")
		return
	var population_limit: int = int(MultiplayerManager.match_config.get("population_limit", 300))
	if population_limit < 100 or population_limit > 500 or population_limit % 100 != 0:
		_show_room_error("O limite populacional é inválido.")
		return
	var shared_seed: int = randi() % 900000 + 100000
	if shared_seed <= 0:
		_show_room_error("A semente do mapa é inválida.")
		return
	var size_id: String = MAP_SIZE_IDS[clampi(selected_size_idx, 0, MAP_SIZE_IDS.size() - 1)]
	MultiplayerManager.match_config["game_mode"] = MODE_IDS[selected_mode_idx]
	# O estado validado pelo anfitrião preserva token, slot e cor.
	MultiplayerManager.connected_players = _players_to_network()
	var biome_id: String = String(selected_preset.get("default_biome", "mediterranean"))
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
			"team_id": clampi(int(entry.get("team", 1)), 1, MAX_PLAYERS),
			"color_id": clampi(int(entry.get("color_id", peer_id - 1)), 0, 11),
			"handicap_percent": clampi(int(entry.get("handicap_percent", 100)), 0, 500),
			"ready": bool(entry.get("ready", false)),
			"faction": "player" if peer_id == 1 else "enemy",
		}
	var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
	for slot_key: Variant in ai_slots:
		var ai_info: Dictionary = ai_slots[slot_key]
		var god_index: int = clampi(int(ai_info.get("god_idx", 0)), 0, MAJOR_GODS.size() - 1)
		network_players[-int(slot_key)] = {
			"slot_id": int(slot_key),
			"name": String(ai_info.get("name", "Computador")),
			"pantheon": String(MAJOR_GODS[god_index]["pantheon"]),
			"major_god": String(MAJOR_GODS[god_index]["id"]),
			"team_id": clampi(int(ai_info.get("team_id", int(slot_key))), 1, MAX_PLAYERS),
			"color_id": clampi(int(ai_info.get("color_id", int(slot_key) - 1)), 0, 11),
			"handicap_percent": clampi(int(ai_info.get("handicap_percent", 100)), 0, 500),
			"ready": true,
			"is_ai": true,
			"difficulty": String(ai_info.get("difficulty", "normal")),
		}
	return network_players

func _on_back_pressed() -> void:
	if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active:
		if _leave_room_dialog == null:
			_leave_room_dialog = ConfirmationDialog.new()
			_leave_room_dialog.title = "SAIR DA SALA"
			_leave_room_dialog.dialog_text = "Tem certeza de que deseja sair desta sala?"
			_leave_room_dialog.confirmed.connect(_leave_room_confirmed)
			add_child(_leave_room_dialog)
		_leave_room_dialog.popup_centered(Vector2i(380, 160))
		return
	_leave_room_confirmed()

func _leave_room_confirmed() -> void:
	if MultiplayerManager != null:
		MultiplayerManager.cleanup_network()
		if MultiplayerManager.lan_server_found.is_connected(_on_lan_server_found):
			MultiplayerManager.lan_server_found.disconnect(_on_lan_server_found)
	elif multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = null
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


func _exit_tree() -> void:
	if MultiplayerManager == null:
		return
	var callbacks: Array[Callable] = [
		_on_manager_server_created,
		_on_manager_connection_succeeded,
		_on_manager_connection_failed,
		_on_manager_server_disconnected,
		_on_manager_player_connected,
		_on_manager_player_disconnected,
		_on_manager_lobby_updated,
		_on_manager_chat_message,
		_on_manager_match_starting,
		_on_manager_match_start_rejected,
		_on_manager_room_settings_changed,
		_on_manager_ping_updated,
	]
	var signals: Array[Signal] = [
		MultiplayerManager.server_created,
		MultiplayerManager.connection_succeeded,
		MultiplayerManager.connection_failed,
		MultiplayerManager.server_disconnected,
		MultiplayerManager.player_connected,
		MultiplayerManager.player_disconnected,
		MultiplayerManager.lobby_updated,
		MultiplayerManager.chat_message_received,
		MultiplayerManager.match_starting,
		MultiplayerManager.match_start_rejected,
		MultiplayerManager.match_config_updated,
		MultiplayerManager.ping_updated,
	]
	for index: int in signals.size():
		if signals[index].is_connected(callbacks[index]):
			signals[index].disconnect(callbacks[index])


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

func _open_game_settings_dialog() -> void:
	var script_res := load("res://scripts/ui/mp_game_settings_dialog.gd") as Script
	if script_res == null:
		return
	var dlg: PanelContainer = script_res.new()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(dlg)
	dlg.settings_applied.connect(func(cfg: Dictionary) -> void:
		if is_host:
			for k: Variant in cfg.keys():
				MultiplayerManager.match_config[k] = cfg[k]
			_broadcast_settings()
		center.queue_free()
	)
	dlg.canceled.connect(center.queue_free)
	add_child(center)

func _open_custom_rules_dialog() -> void:
	var script_res := load("res://scripts/ui/mp_custom_dialog.gd") as Script
	if script_res == null:
		return
	var dlg: PanelContainer = script_res.new()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(dlg)
	dlg.custom_applied.connect(func(rules: Dictionary) -> void:
		if is_host:
			for k: Variant in rules.keys():
				MultiplayerManager.match_config[k] = rules[k]
			_broadcast_settings()
		center.queue_free()
	)
	dlg.canceled.connect(center.queue_free)
	add_child(center)

func _open_player_status_dialog() -> void:
	var script_res := load("res://scripts/ui/mp_player_status_dialog.gd") as Script
	if script_res == null:
		return
	var dlg: PanelContainer = script_res.new()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(dlg)
	dlg.closed.connect(center.queue_free)
	add_child(center)
	var rows: Array = []
	for pid: Variant in MultiplayerManager.players.keys():
		var info: Dictionary = MultiplayerManager.players[pid]
		rows.append({
			"name": String(info.get("name", "Jogador")),
			"team": int(info.get("team", 1)),
			"ping_ms": 0,
			"status": "PRONTO" if bool(info.get("ready", false)) else "AGUARDANDO"
		})
	dlg.set_players(rows)

class_name MPGameBrowser
extends Control

## Navegador separado baseado em Extraido/data2/uigamelist.xmb.
## A fonte disponível hoje é o broadcast LAN; rating e ping ESO não existem aqui.

signal host_solicitado()
signal entrar_solicitado(room_info: Dictionary)
signal ip_direto_solicitado(address: String)
signal voltar_solicitado()

var _rooms: Dictionary = {}
var _selected_room_key: String = ""
var _room_list: ItemList
var _status_label: Label
var _details_label: Label
var _sort_option: OptionButton
var _open_rooms_only: CheckButton
var _join_button: Button
var _direct_ip_input: LineEdit
var _host_room_name: LineEdit
const ROOM_TIMEOUT_MS: int = 5000
var _discovery_started_ms: int = 0
var _discovery_feedback_shown: bool = false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	if MultiplayerManager != null:
		if not MultiplayerManager.lan_server_found.is_connected(add_lan_room):
			MultiplayerManager.lan_server_found.connect(add_lan_room)
	refresh_rooms()

func _exit_tree() -> void:
	if MultiplayerManager != null and MultiplayerManager.lan_server_found.is_connected(add_lan_room):
		MultiplayerManager.lan_server_found.disconnect(add_lan_room)

func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	if not _discovery_feedback_shown and _rooms.is_empty() and _discovery_started_ms > 0 and now - _discovery_started_ms > 3000:
		_discovery_feedback_shown = true
		set_status("Nenhuma sala LAN encontrada. Verifique a rede ou use IP direto.")
	var changed: bool = false
	for room_key: Variant in _rooms.keys():
		var info: Dictionary = _rooms[room_key]
		if now - int(info.get("_last_seen_ms", now)) > ROOM_TIMEOUT_MS:
			_rooms.erase(room_key)
			if String(room_key) == _selected_room_key:
				_selected_room_key = ""
			changed = true
	if changed:
		_refresh_room_list()
		set_status("%d sala(s) LAN encontrada(s)." % _visible_room_count())

func _build_ui() -> void:
	var background := TextureRect.new()
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var background_path: String = "res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png"
	if ResourceLoader.exists(background_path):
		background.texture = load(background_path) as Texture2D
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back_button := _make_button("Voltar")
	back_button.pressed.connect(func() -> void: voltar_solicitado.emit())
	header.add_child(back_button)
	var title := Label.new()
	title.text = "NAVEGADOR DE JOGOS LAN"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	header.add_child(title)
	var refresh_button := _make_button("Atualizar")
	refresh_button.pressed.connect(refresh_rooms)
	header.add_child(refresh_button)

	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 10)
	root.add_child(filter_row)
	var sort_label := Label.new()
	sort_label.text = "Ordenar por"
	sort_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	filter_row.add_child(sort_label)
	_sort_option = OptionButton.new()
	_sort_option.add_item("Anfitrião")
	_sort_option.add_item("Mapa")
	_sort_option.add_item("Jogadores")
	_sort_option.item_selected.connect(func(_index: int) -> void: _refresh_room_list())
	filter_row.add_child(_sort_option)
	_open_rooms_only = CheckButton.new()
	_open_rooms_only.text = "Somente salas com vagas"
	_open_rooms_only.button_pressed = true
	_open_rooms_only.add_theme_color_override("font_color", Color("#f3e5bd"))
	_open_rooms_only.toggled.connect(func(_pressed: bool) -> void: _refresh_room_list())
	filter_row.add_child(_open_rooms_only)
	var local_only := Label.new()
	local_only.text = "Rede local / IP direto"
	local_only.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	local_only.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	local_only.add_theme_color_override("font_color", Color("#cbbf9f"))
	filter_row.add_child(local_only)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root.add_child(body)
	var list_panel := _make_panel("Anfitrião · jogadores · mapa · rede")
	list_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.size_flags_stretch_ratio = 1.7
	body.add_child(list_panel)
	_room_list = ItemList.new()
	_room_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_room_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_room_list.select_mode = ItemList.SELECT_SINGLE
	_room_list.item_selected.connect(_on_room_selected)
	_room_list.item_activated.connect(func(index: int) -> void:
		_on_room_selected(index)
		_join_selected_room()
	)
	list_panel.add_child(_room_list)

	var details_panel := _make_panel("Detalhes da partida")
	details_panel.custom_minimum_size = Vector2(230.0, 0.0)
	details_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(details_panel)
	_details_label = Label.new()
	_details_label.text = "Selecione uma sala para ver os detalhes."
	_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_details_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	details_panel.add_child(_details_label)

	_status_label = Label.new()
	_status_label.text = "Buscando salas na rede local..."
	_status_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_status_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 10)
	root.add_child(footer)
	_direct_ip_input = LineEdit.new()
	_direct_ip_input.placeholder_text = "IP direto"
	_direct_ip_input.custom_minimum_size.x = 150.0
	_direct_ip_input.focus_mode = Control.FOCUS_ALL
	_direct_ip_input.text_submitted.connect(func(_text: String) -> void: _join_direct_ip())
	footer.add_child(_direct_ip_input)
	var direct_button := _make_button("Conectar IP")
	direct_button.pressed.connect(_join_direct_ip)
	footer.add_child(direct_button)
	_host_room_name = LineEdit.new()
	_host_room_name.placeholder_text = "Nome da sala"
	_host_room_name.custom_minimum_size.x = 150.0
	_host_room_name.max_length = 48
	footer.add_child(_host_room_name)
	var host_button := _make_button("Hospedar")
	host_button.pressed.connect(func() -> void: host_solicitado.emit())
	footer.add_child(host_button)
	_join_button = _make_button("Entrar")
	_join_button.disabled = true
	_join_button.pressed.connect(_join_selected_room)
	footer.add_child(_join_button)
	var quit_button := _make_button("Sair")
	quit_button.pressed.connect(func() -> void: voltar_solicitado.emit())
	footer.add_child(quit_button)

func get_host_room_name() -> String:
	if _host_room_name == null:
		return "Sala LAN"
	var room_name: String = _host_room_name.text.strip_edges()
	return room_name if not room_name.is_empty() else "Sala LAN"

func _join_direct_ip() -> void:
	var address: String = _direct_ip_input.text.strip_edges()
	var host: String = address
	var port: int = MultiplayerManager.DEFAULT_PORT
	var separator: int = address.rfind(":")
	if address.begins_with("[") and address.find("]") > 0:
		var close_bracket: int = address.find("]")
		host = address.substr(1, close_bracket - 1)
		if address.length() > close_bracket + 1 and address[close_bracket + 1] == ":":
			port = int(address.substr(close_bracket + 2))
	elif separator > 0 and address.count(":") == 1:
		var parsed_port: int = int(address.substr(separator + 1))
		if parsed_port > 0:
			host = address.substr(0, separator)
			port = parsed_port
	if host.is_empty() or not host.is_valid_ip_address() or port < 1 or port > 65535:
		set_status("Informe um IP direto válido.")
		return
	ip_direto_solicitado.emit("[%s]:%d" % [host, port] if address.begins_with("[") else ("%s:%d" % [host, port]))

func _make_panel(heading: String) -> VBoxContainer:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 8)
	var title := Label.new()
	title.text = heading
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	panel.add_child(title)
	return panel

func _make_button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(0.0, 48.0)
	button.add_theme_color_override("font_color", Color8(18, 44, 66))
	button.focus_mode = Control.FOCUS_ALL
	var path: String = "res://assets/textures/ui/aom_original/ui_pregame_button.png"
	if ResourceLoader.exists(path):
		var texture := load(path) as Texture2D
		if texture != null:
			var style := StyleBoxTexture.new()
			style.texture = texture
			style.texture_margin_left = 10.0
			style.texture_margin_right = 10.0
			style.texture_margin_top = 4.0
			style.texture_margin_bottom = 4.0
			button.add_theme_stylebox_override("normal", style)
			button.add_theme_stylebox_override("focus", style)
	return button

func refresh_rooms() -> void:
	_rooms.clear()
	_selected_room_key = ""
	_discovery_started_ms = Time.get_ticks_msec()
	_discovery_feedback_shown = false
	_refresh_room_list()
	set_status("Buscando salas na rede local...")
	if MultiplayerManager != null:
		MultiplayerManager.start_lan_discovery()

func add_lan_room(room_info: Dictionary) -> void:
	if String(room_info.get("version", "")) != MultiplayerManager.PROTOCOL_VERSION:
		return
	var ip: String = String(room_info.get("ip", ""))
	var port: int = int(room_info.get("port", MultiplayerManager.DEFAULT_PORT))
	if ip.is_empty():
		return
	var room_key: String = "%s:%d" % [ip, port]
	var updated_info: Dictionary = room_info.duplicate(true)
	updated_info["_last_seen_ms"] = Time.get_ticks_msec()
	_rooms[room_key] = updated_info
	_discovery_feedback_shown = false
	_refresh_room_list()
	set_status("%d sala(s) LAN encontrada(s)." % _visible_room_count())

func set_status(message: String) -> void:
	if _status_label != null:
		_status_label.text = message

func _visible_room_count() -> int:
	var count: int = 0
	for room_key: Variant in _rooms:
		var info: Dictionary = _rooms[room_key]
		if not _open_rooms_only.button_pressed or int(info.get("players", 1)) < int(info.get("max", 4)):
			count += 1
	return count

func _refresh_room_list() -> void:
	if _room_list == null:
		return
	_room_list.clear()
	var keys: Array[String] = []
	for raw_key: Variant in _rooms.keys():
		var key: String = String(raw_key)
		var info: Dictionary = _rooms[key]
		if _open_rooms_only != null and _open_rooms_only.button_pressed and int(info.get("players", 1)) >= int(info.get("max", 4)):
			continue
		keys.append(key)
	keys.sort_custom(_sort_room_keys)
	var selected_index: int = -1
	for key: String in keys:
		var info: Dictionary = _rooms[key]
		var host_name: String = String(info.get("host_name", "Host"))
		var room_code: String = String(info.get("room_code", "LAN"))
		var player_count: int = int(info.get("players", 1))
		var max_players: int = int(info.get("max", 4))
		var map_name: String = String(info.get("map_preset", "Mapa desconhecido"))
		var index: int = _room_list.add_item("%s  ·  %d/%d  ·  %s  ·  LAN" % [host_name, player_count, max_players, map_name])
		_room_list.set_item_metadata(index, key)
		if key == _selected_room_key:
			selected_index = index
	if selected_index >= 0:
		_room_list.select(selected_index)
		_join_button.disabled = false
	else:
		_selected_room_key = ""
		_join_button.disabled = true
		_details_label.text = "Nenhuma sala selecionada. Rating e ping ranqueado ficam indisponíveis até a integração PVP."

func _sort_room_keys(left_key: String, right_key: String) -> bool:
	var left: Dictionary = _rooms[left_key]
	var right: Dictionary = _rooms[right_key]
	match _sort_option.selected:
		1:
			return String(left.get("map_preset", "")).to_lower() < String(right.get("map_preset", "")).to_lower()
		2:
			return int(left.get("players", 1)) > int(right.get("players", 1))
		_:
			return String(left.get("host_name", "")).to_lower() < String(right.get("host_name", "")).to_lower()

func _on_room_selected(index: int) -> void:
	if index < 0:
		return
	var key: String = String(_room_list.get_item_metadata(index))
	if not _rooms.has(key):
		return
	_selected_room_key = key
	_join_button.disabled = false
	var info: Dictionary = _rooms[key]
	_details_label.text = "Anfitrião: %s\nSala: %s\nMapa: %s\nTamanho: %s\nModo: %s\nVisibilidade: %s\nJogadores: %d/%d\nRede: LAN\nEndereço: %s:%d" % [
		String(info.get("host_name", "Host")),
		String(info.get("room_code", "LAN")),
		String(info.get("map_preset", "Mapa desconhecido")),
	String(info.get("map_size", "standard")).capitalize(),
		String(info.get("game_mode", "conquest")).capitalize(),
		String(info.get("visibility", "normal")).capitalize(),
		int(info.get("players", 1)),
		int(info.get("max", 4)),
		String(info.get("ip", "")),
		int(info.get("port", MultiplayerManager.DEFAULT_PORT)),
	]

func _join_selected_room() -> void:
	if _selected_room_key.is_empty() or not _rooms.has(_selected_room_key):
		set_status("Selecione uma sala antes de entrar.")
		return
	var room_info: Dictionary = _rooms[_selected_room_key]
	entrar_solicitado.emit(room_info.duplicate(true))

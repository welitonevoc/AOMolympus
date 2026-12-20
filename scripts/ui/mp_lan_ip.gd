class_name MPLanIPScreen
extends Control

## Tela original LAN / IP Direto (baseada em extraido/data2/uimplanip.xmb).

signal host_solicitado()
signal entrar_solicitado(ip: String)
signal atualizar_solicitado()
signal navegador_solicitado()
signal cancelar_solicitado()

var _room_name: LineEdit
var _join_button: Button
var _selected_ip: String = ""
var _ip_input: LineEdit
var _lista_salas: ItemList
var _status_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_montar_ui()

func _montar_ui() -> void:
	var bg := TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_tex := load("res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png") as Texture2D
	if bg_tex != null:
		bg.texture = bg_tex
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	center.add_child(root)

	var titulo := Label.new()
	titulo.text = "LAN / DIRECT IP"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)

	var host_row := HBoxContainer.new()
	host_row.add_theme_constant_override("separation", 8)
	root.add_child(host_row)
	_room_name = LineEdit.new()
	_room_name.placeholder_text = "Nome da sala LAN"
	_room_name.max_length = 48
	_room_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host_row.add_child(_room_name)
	_add_btn(host_row, "Hospedar", _request_host)
	var games_label := Label.new()
	games_label.text = "PARTIDAS NA REDE LOCAL"
	root.add_child(games_label)
	var games_row := HBoxContainer.new()
	games_row.add_theme_constant_override("separation", 12)
	root.add_child(games_row)
	_lista_salas = ItemList.new()
	_lista_salas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista_salas.custom_minimum_size = Vector2(280.0, 228.0)
	_lista_salas.item_selected.connect(_on_room_selected)
	_lista_salas.item_activated.connect(func(index: int) -> void:
		_on_room_selected(index)
		_request_selected_room()
	)
	games_row.add_child(_lista_salas)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	games_row.add_child(actions)
	_join_button = _add_btn(actions, "Entrar", _request_selected_room)
	_join_button.disabled = true
	_add_btn(actions, "Atualizar", func() -> void:
		clear_lan_rooms()
		show_status("Procurando salas na rede local...")
		atualizar_solicitado.emit()
	)
	var ip_label := Label.new()
	ip_label.text = "CONECTAR POR IP DIRETO"
	root.add_child(ip_label)
	var ip_row := HBoxContainer.new()
	ip_row.add_theme_constant_override("separation", 8)
	root.add_child(ip_row)
	_ip_input = LineEdit.new()
	_ip_input.placeholder_text = "Endereço IP do anfitrião"
	_ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ip_input.text_submitted.connect(func(_text: String) -> void: _request_direct_ip())
	ip_row.add_child(_ip_input)
	_add_btn(ip_row, "Conectar", _request_direct_ip)
	_status_label = Label.new()
	_status_label.text = "Selecione uma sala ou informe um IP direto."
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_status_label)
	var footer := HFlowContainer.new()
	footer.alignment = FlowContainer.ALIGNMENT_CENTER
	root.add_child(footer)
	_add_btn(footer, "Navegador", func() -> void: navegador_solicitado.emit())
	_add_btn(footer, "Voltar", func() -> void: cancelar_solicitado.emit())

func _request_host() -> void:
	var room_name: String = _room_name.text.strip_edges()
	if room_name.is_empty():
		show_status("Informe um nome para hospedar a sala.")
		_room_name.grab_focus()
		return
	MultiplayerManager.match_config["room_name"] = room_name
	host_solicitado.emit()

func _request_selected_room() -> void:
	if not _selected_ip.is_empty():
		if _lista_salas.selected.size() > 0:
			var selected_metadata: Variant = _lista_salas.get_item_metadata(_lista_salas.selected[0])
			if selected_metadata is Dictionary and int(selected_metadata.get("players", 1)) >= int(selected_metadata.get("max", MultiplayerManager.MAX_PLAYERS)):
				show_status("Esta sala está cheia.")
				return
		var port: int = MultiplayerManager.DEFAULT_PORT
		if _lista_salas.selected.size() > 0:
			var metadata: Variant = _lista_salas.get_item_metadata(_lista_salas.selected[0])
			if metadata is Dictionary:
				port = int(metadata.get("port", port))
		entrar_solicitado.emit("%s:%d" % [_selected_ip, port])

func _request_direct_ip() -> void:
	var address: String = _ip_input.text.strip_edges()
	if address.is_empty():
		show_status("Informe o endereço IP do anfitrião.")
		_ip_input.grab_focus()
		return
	var host: String = address
	var port: int = MultiplayerManager.DEFAULT_PORT
	var separator: int = address.rfind(":")
	if address.begins_with("[") and address.find("]") > 0:
		var close_bracket: int = address.find("]")
		host = address.substr(1, close_bracket - 1)
		if address.length() > close_bracket + 1 and address[close_bracket + 1] == ":":
			port = int(address.substr(close_bracket + 2))
	elif separator > 0 and address.count(":") == 1:
		host = address.substr(0, separator)
		port = int(address.substr(separator + 1))
	if not IP.is_valid_ip_address(host) or port < 1 or port > 65535:
		show_status("Endereço IP inválido. Use IPv4 ou IPv6 válido.")
		_ip_input.grab_focus()
		return
	entrar_solicitado.emit("[%s]:%d" % [host, port] if address.begins_with("[") else ("%s:%d" % [host, port] if separator > 0 else host))

func _add_btn(parent: Container, texto: String, acao: Callable) -> Button:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(102.0, 48.0)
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
	return btn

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


func add_lan_room(server_info: Dictionary) -> void:
	if String(server_info.get("version", "")) != MultiplayerManager.PROTOCOL_VERSION:
		return
	var ip: String = String(server_info.get("ip", ""))
	if ip.is_empty():
		return
	var existing_index: int = -1
	for index in _lista_salas.item_count:
		var room_metadata: Variant = _lista_salas.get_item_metadata(index)
		if room_metadata is Dictionary and String(room_metadata.get("ip", "")) == ip:
			existing_index = index
			break
	var host_name: String = String(server_info.get("room_name", server_info.get("host_name", "Host")))
	var room_code: String = String(server_info.get("room_code", "LAN"))
	var map_name: String = String(server_info.get("map_preset", "Mapa desconhecido"))
	var players: int = int(server_info.get("players", 1))
	var max_players: int = int(server_info.get("max", 4))
	var label: String = "%s · %s · %s · %d/%d" % [host_name, room_code, map_name, players, max_players]
	if existing_index >= 0:
		_lista_salas.set_item_text(existing_index, label)
		_lista_salas.set_item_metadata(existing_index, server_info.duplicate(true))
	else:
		var index: int = _lista_salas.add_item(label)
		_lista_salas.set_item_metadata(index, server_info.duplicate(true))


func clear_lan_rooms() -> void:
	_lista_salas.clear()
	_selected_ip = ""
	_join_button.disabled = true


func show_status(message: String) -> void:
	if _status_label != null:
		_status_label.text = message


func _on_room_selected(index: int) -> void:
	if index >= 0 and index < _lista_salas.item_count:
		var room_metadata: Variant = _lista_salas.get_item_metadata(index)
		if room_metadata is Dictionary:
			_selected_ip = String(room_metadata.get("ip", ""))
			_join_button.disabled = _selected_ip.is_empty()
			_status_label.text = "%s:%s · %s jogadores · mapa %s" % [
				String(room_metadata.get("ip", "")),
				String(room_metadata.get("port", MultiplayerManager.DEFAULT_PORT)),
				String(room_metadata.get("players", 1)),
				String(room_metadata.get("map_preset", "desconhecido")),
			]
		else:
			_selected_ip = String(room_metadata)
			_join_button.disabled = _selected_ip.is_empty()

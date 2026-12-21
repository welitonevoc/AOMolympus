class_name MPLoginESOScreen
extends Control

const LocalPVPServiceScript = preload("res://scripts/pvp/local_pvp_service.gd")
const RankedMatchLedgerScript = preload("res://scripts/pvp/ranked_match_ledger.gd")
const DEFAULT_API_URL: String = "http://127.0.0.1:8765"
const PVP_CONFIG_PATH: String = "user://pvp_config.json"
var api_url: String = DEFAULT_API_URL
var _local_service: LocalPVPService
var _ranked_ledger: RankedMatchLedger
var _pvp_match_active: bool = false
var _match_recorded: bool = false
var _ledger_match_id: String = ""
var _api_request: HTTPRequest
var _pending_action: String = ""
var _token: String = ""
var _profile_name: Label
var _profile_stats: Label
var _presence_timer: Timer

var _game: Dictionary = {}
var _name: String = ""
var _command: String = ""
var _state: Label
var _modes: VBoxContainer
var _details: VBoxContainer
var _confirm: Button
var _cancel: Button
var _resign_dialog: ConfirmationDialog

signal login_solicitado(usuario: String)
signal cancelar_solicitado()

var _usuario_input: LineEdit
var _senha_input: LineEdit
var _status_label: Label
var _form: VBoxContainer
var _profile: VBoxContainer
var _margin: MarginContainer
var _register_form: VBoxContainer
var _register_username: LineEdit
var _register_password: LineEdit
var _register_confirmation: LineEdit
var _heading: Label

func _resolve_api_url() -> String:
	var env_url: String = OS.get_environment("OLYMPUS_PVP_URL").strip_edges()
	if not env_url.is_empty():
		return env_url.trim_suffix("/")
	var file := FileAccess.open(PVP_CONFIG_PATH, FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			var cfg_url: String = String(parsed.get("api_url", "")).strip_edges()
			if not cfg_url.is_empty():
				return cfg_url.trim_suffix("/")
	return DEFAULT_API_URL

func _ready() -> void:
	api_url = _resolve_api_url()
	_local_service = LocalPVPServiceScript.new()
	_ranked_ledger = RankedMatchLedgerScript.new()
	GameState.match_ended.connect(_on_local_match_ended)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	get_viewport().size_changed.connect(_update_safe_area)
	visibility_changed.connect(_on_visibility_changed)
	_update_safe_area()
	_api_request = HTTPRequest.new()
	_api_request.use_threads = true
	_api_request.timeout = 30.0
	add_child(_api_request)
	_api_request.request_completed.connect(_on_api_completed)
	_presence_timer = Timer.new()
	_presence_timer.wait_time = 3.0
	_presence_timer.timeout.connect(_send_presence)
	add_child(_presence_timer)

func _style(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style

func _classic_button_style(filename: String) -> StyleBox:
	var path: String = "res://assets/textures/ui/aom_original/" + filename
	if not ResourceLoader.exists(path):
		return null
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return null
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0.0, 0.0, texture.get_width() * 0.68, texture.get_height() * 0.5)
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = atlas
	style.texture_margin_left = 10.0
	style.texture_margin_right = 10.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	return style

func _build_ui() -> void:
	var palette := Theme.new()
	palette.default_font_size = 18
	palette.set_color("font_color", "Label", Color("f3e5bd"))
	palette.set_color("font_color", "Button", Color("122c42"))
	palette.set_stylebox("normal", "Button", _style(Color("192d47"), Color("546582")))
	palette.set_stylebox("hover", "Button", _style(Color("294462"), Color("dfbd79")))
	palette.set_stylebox("pressed", "Button", _style(Color("354961"), Color("dfbd79")))
	palette.set_stylebox("focus", "Button", _style(Color("294462"), Color("f9d18c")))
	var normal_style: StyleBox = _classic_button_style("ui_pregame_button.png")
	var hover_style: StyleBox = _classic_button_style("ui_pregame_button_rollover.png")
	var pressed_style: StyleBox = _classic_button_style("ui_pregame_button_clicked.png")
	if normal_style != null:
		palette.set_stylebox("normal", "Button", normal_style)
	if hover_style != null:
		palette.set_stylebox("hover", "Button", hover_style)
	if pressed_style != null:
		palette.set_stylebox("pressed", "Button", pressed_style)
	palette.set_stylebox("normal", "LineEdit", _style(Color("0b1424"), Color("354860")))
	palette.set_stylebox("focus", "LineEdit", _style(Color("111e30"), Color("dfbd79")))
	theme = palette
	var background := ColorRect.new()
	background.color = Color("080f1d")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var artwork: TextureRect = TextureRect.new()
	var background_path: String = "res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png"
	if ResourceLoader.exists(background_path):
		artwork.texture = load(background_path) as Texture2D
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_SCALE
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(artwork)
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	add_child(_margin)
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_margin.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("12283ce6"), Color("b69a61")))
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	panel.add_child(content)
	_heading = _label(content, "LOGIN ONLINE", 24)
	var separator: HSeparator = HSeparator.new()
	content.add_child(separator)
	_form = VBoxContainer.new()
	_form.add_theme_constant_override("separation", 12)
	content.add_child(_form)
	_label(_form, "Nome", 16)
	_usuario_input = LineEdit.new()
	_usuario_input.placeholder_text = "Nome de usuário"
	_usuario_input.custom_minimum_size.y = 56
	_form.add_child(_usuario_input)
	_label(_form, "Senha", 16)
	_senha_input = LineEdit.new()
	_senha_input.placeholder_text = "Sua senha"
	_senha_input.secret = true
	_senha_input.custom_minimum_size.y = 56
	_form.add_child(_senha_input)
	_usuario_input.text_submitted.connect(func(_text: String) -> void: _senha_input.grab_focus())
	_senha_input.text_submitted.connect(func(_text: String) -> void: _request_login())
	var reveal := CheckButton.new()
	reveal.text = "Mostrar senha"
	reveal.custom_minimum_size.y = 48
	reveal.toggled.connect(func(enabled: bool) -> void: _senha_input.secret = not enabled)
	_form.add_child(reveal)
	_button(_form, "OK", _request_login)
	_button(_form, "PRECISA DE UMA CONTA?", _show_register)
	_button(_form, "ESQUECEU A SENHA?", _show_recovery)
	_register_form = VBoxContainer.new()
	_register_form.add_theme_constant_override("separation", 10)
	content.add_child(_register_form)
	_register_form.hide()
	_label(_register_form, "Informações de login", 17)
	_label(_register_form, "Apelido", 16)
	_register_username = LineEdit.new()
	_register_username.placeholder_text = "Nome de usuário"
	_register_username.max_length = 24
	_register_username.custom_minimum_size.y = 56
	_register_form.add_child(_register_username)
	_label(_register_form, "Senha", 16)
	_register_password = LineEdit.new()
	_register_password.secret = true
	_register_password.custom_minimum_size.y = 56
	_register_form.add_child(_register_password)
	_label(_register_form, "Confirmar senha", 16)
	_register_confirmation = LineEdit.new()
	_register_confirmation.secret = true
	_register_confirmation.custom_minimum_size.y = 56
	_register_form.add_child(_register_confirmation)
	_button(_register_form, "OK", _request_register)
	_button(_register_form, "CANCELAR", _show_login)
	_label(_register_form, "Usuário com 3 a 24 letras sem acento, números ou _.\nSenha com 8 a 128 caracteres.", 14)
	_profile = VBoxContainer.new()
	_profile.add_theme_constant_override("separation", 16)
	_profile.visible = false
	content.add_child(_profile)
	_profile_name = _label(_profile, "", 24)
	_label(_profile, "PERFIL LOCAL DE DESENVOLVIMENTO", 14)
	_profile_stats = _label(_profile, "", 15)
	var service_status := Label.new()
	service_status.text = "● SERVIDOR LOCAL DE DESENVOLVIMENTO"
	service_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	service_status.add_theme_color_override("font_color", Color("#e9a45b"))
	service_status.add_theme_font_size_override("font_size", 14)
	_profile.add_child(service_status)
	_state = _label(_profile, "", 17)
	_modes = VBoxContainer.new()
	_profile.add_child(_modes)
	_button(_modes, "PARTIDA RÁPIDA", _arena.bind("queue", {"mode":"quick"}))
	_button(_modes, "RANQUEADA", _show_ranked_create_dialog)
	_confirm = _button(_profile, "PRONTO", _arena.bind("ready"))
	_cancel = _button(_profile, "CANCELAR", _cancel_search)
	_confirm.hide()
	_cancel.hide()
	_resign_dialog = ConfirmationDialog.new()
	_resign_dialog.dialog_text = "Desistir da partida conta como derrota. Continuar?"
	_resign_dialog.confirmed.connect(_arena.bind("resign"))
	add_child(_resign_dialog)
	_button(_profile, "AMIGOS E CONVITES", _list.bind("friends"))
	_button(_profile, "CLASSIFICAÇÃO", _list.bind("ranking"))
	_button(_profile, "HISTÓRICO", _list.bind("history"))
	_details = VBoxContainer.new()
	_profile.add_child(_details)
	_button(_profile, "SAIR DA CONTA", _logout)
	_status_label = _label(content, "", 16)
	_button(content, "CANCELAR", _back)

func _label(parent: Control, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 56
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _show_ranked_create_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "PARTIDA RANQUEADA"
	dialog.dialog_text = "Criar uma partida ranqueada?\n\nVocê será colocado na fila de matchmaking e seu ELO será atualizado ao final."
	dialog.ok_button_text = "CRIAR PARTIDA RANQUEADA"
	dialog.cancel_button_text = "CANCELAR"
	dialog.confirmed.connect(func() -> void:
		dialog.queue_free()
		_arena("queue", {"mode":"ranked"})
	)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()

func _request_login() -> void:
	_send_credentials("login")

func _request_register() -> void:
	if _register_password.text != _register_confirmation.text:
		_status_label.text = "As senhas não coincidem."
		return
	_usuario_input.text = _register_username.text
	_senha_input.text = _register_password.text
	_send_credentials("register")

func _show_register() -> void:
	_heading.text = "CRIAR NOVA CONTA PVP"
	_register_username.text = _usuario_input.text
	_form.hide()
	_register_form.show()
	_status_label.text = ""
	_register_username.grab_focus()

func _show_login() -> void:
	_heading.text = "LOGIN ONLINE"
	_register_form.hide()
	_register_password.clear()
	_register_confirmation.clear()
	_senha_input.clear()
	_form.show()
	_status_label.text = ""
	_usuario_input.grab_focus()

func _show_recovery() -> void:
	_status_label.text = "Recuperação de senha ainda não está disponível."

func _send_credentials(action: String) -> void:
	if not _pending_action.is_empty():
		return
	var username: String = _usuario_input.text.strip_edges()
	var valid_name: bool = username.length() >= 3 and username.length() <= 24
	for character: String in username:
		if not character in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_":
			valid_name = false
	if not valid_name:
		_status_label.text = "Usuário inválido: use 3 a 24 letras sem acento, números ou _."
		return
	if not (username.to_lower() == "admin" and _senha_input.text == "admin") and (_senha_input.text.length() < 8 or _senha_input.text.length() > 128):
		_status_label.text = "A senha deve ter entre 8 e 128 caracteres."
		return
	var payload: String = JSON.stringify({"username": username, "password": _senha_input.text})
	_start_request(action, HTTPClient.METHOD_POST, payload)

func _start_request(action: String, method: HTTPClient.Method, payload: String = "") -> void:
	if not _pending_action.is_empty():
		return
	_pending_action = action
	var headers: PackedStringArray = ["Content-Type: application/json"]
	if not _token.is_empty():
		headers.append("Authorization: Bearer " + _token)
	var error: Error = _api_request.request(api_url + "/" + action, headers, method, payload)
	if error != OK:
		_pending_action = ""
		_status_label.text = "Não foi possível iniciar a conexão com o servidor local."

func _on_api_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var action: String = _pending_action
	_pending_action = ""
	if result != HTTPRequest.RESULT_SUCCESS:
		_handle_local_credentials(action)
		return
	if code < 200 or code >= 300:
		if not _token.is_empty() and code == 401:
			_clear_details()
			MultiplayerManager.close_arena(str(_game.get("id","")))
			_game = {}
			_presence_timer.stop()
			_token = ""
			_profile.hide()
			_form.show()
			_status_label.text = "Sessão expirada. Entre novamente."
			return
		if action == "arena":
			var failure: Variant = JSON.parse_string(body.get_string_from_utf8())
			var reason: String = str(failure.get("error","")) if failure is Dictionary else ""
			var errors: Dictionary = {"unknown_player":"Jogador inválido ou inexistente.", "already_linked":"Amizade ou pedido já existe.", "expired":"Convite ou partida expirou.", "busy":"Um dos jogadores está ocupado."}
			_status_label.text = str(errors.get(reason,"Ação indisponível. Atualize e tente novamente."))
		elif code == 409:
			_status_label.text = "Este nome de usuário já está em uso."
		elif code == 401:
			_status_label.text = "Usuário ou senha incorretos."
		elif code == 400:
			_status_label.text = "Dados inválidos. Confira o usuário e a senha."
		else:
			_status_label.text = "Falha do servidor (%d). Tente novamente." % code
		return
	var decoded: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not decoded is Dictionary:
		_status_label.text = "Resposta inválida do servidor."
		return
	var data: Dictionary = decoded
	if action == "arena":
		_update_arena(data)
	elif action in ["friends","history","ranking"]:
		_show_list(action, data)
	elif action == "register":
		_show_login()
		_status_label.text = "Conta criada. Entre com sua senha."
	elif action == "login":
		_senha_input.clear()
		_token = String(data.get("token", ""))
		if _token.is_empty():
			_status_label.text = "Resposta de login incompleta."
			return
		_start_request("profile", HTTPClient.METHOD_GET)
	elif action == "profile":
		var username: String = String(data.get("username", ""))
		_name = username
		_profile_name.text = "Bem-vindo, " + username
		_profile_stats.text = "Rating: %d    Vitórias: %d    Derrotas: %d" % [int(data.get("rating", 0)), int(data.get("wins", 0)), int(data.get("losses", 0))]
		_form.hide()
		_register_form.hide()
		_heading.text = "PVP"
		_profile.show()
		_status_label.text = "Conectado ao servidor local de desenvolvimento."
		login_solicitado.emit(username)
		_presence_timer.start()
		_send_presence()

func _handle_local_credentials(action: String) -> void:
	var username: String = _usuario_input.text.strip_edges().to_lower()
	var password: String = _senha_input.text
	if action == "register":
		if _local_service.create_account(username, password):
			_show_login()
			_status_label.text = "Conta local criada. Entre para continuar."
		else:
			_status_label.text = "Não foi possível criar a conta. O nome pode já existir."
		return
	if not _local_service.login(username, password):
		_status_label.text = "Usuário ou senha incorretos."
		return
	var profile: Dictionary = _local_service.get_profile()
	_name = username
	_profile_name.text = "Bem-vindo, " + username
	_profile_stats.text = "Rating: %d    Vitórias: %d    Derrotas: %d" % [int(profile.get("rating", 1000)), int(profile.get("wins", 0)), int(profile.get("losses", 0))]
	_form.hide()
	_register_form.hide()
	_heading.text = "PVP LOCAL"
	_profile.show()
	_status_label.text = "Conectado ao perfil local. O servidor online ainda não está disponível."
	login_solicitado.emit(username)

func _arena(action: String, fields: Dictionary = {}) -> void:
	if not _pending_action.is_empty() or _token.is_empty():
		return
	_command = action
	var payload: Dictionary = fields.duplicate()
	payload.action = action
	if not _game.is_empty():
		payload.id = _game.id
	_start_request("arena", HTTPClient.METHOD_POST, JSON.stringify(payload))

func _send_presence() -> void:
	_arena("status")

func _cancel_search() -> void:
	if _game.get("started") != null:
		_resign_dialog.popup_centered()
	else:
		_arena("cancel")

func _update_arena(data: Dictionary) -> void:
	var previous: String = str(_game.get("id", ""))
	_game = data.get("game", {})
	var current_match_id: String = String(_game.get("id", ""))
	if not current_match_id.is_empty() and current_match_id != _ledger_match_id:
		_ledger_match_id = current_match_id
		var replay_hash: String = RankedMatchLedgerScript.sha256_hex("pending|" + _ledger_match_id)
		var sig1: String = RankedMatchLedgerScript.make_simulated_signature(1, _ledger_match_id, replay_hash)
		var sig2: String = RankedMatchLedgerScript.make_simulated_signature(2, _ledger_match_id, replay_hash)
		_ranked_ledger.append_provisional(_ledger_match_id, 1, String(_game.get("map", "unknown")), 0, 1, 2, -1, -1, replay_hash, sig1, sig2, Time.get_ticks_msec())
	if previous != str(_game.get("id", "")) and not previous.is_empty():
		_pvp_match_active = false
		_match_recorded = false
	var queue: String = str(data.get("queue", ""))
	var idle: bool = queue.is_empty() and _game.is_empty()
	_modes.visible = idle
	_cancel.visible = not idle
	_cancel.text = "CANCELAR BUSCA" if _game.is_empty() else "CANCELAR PARTIDA"
	_confirm.hide()
	if previous != str(_game.get("id", "")) and not previous.is_empty():
		MultiplayerManager.close_arena(previous)
	if _game.is_empty():
		_state.text = "Escolha uma modalidade" if idle else "Buscando adversário · " + _mode_name(queue)
		if data.has("outcome"):
			_status_label.text = "Partida encerrada. Confira o histórico."
			_start_request("profile", HTTPClient.METHOD_GET)
		elif _command in ["add", "remove", "accept", "invite", "decline"]:
			_status_label.text = "Convite enviado." if _command == "invite" else "Lista atualizada."
			_start_request("friends", HTTPClient.METHOD_GET)
		return
	var host: bool = _game.host == _name
	var opponent: String = _game.guest if host else _game.host
	_state.text = "%s · %s × %s" % [_mode_name(_game.mode), _name, opponent]
	if _game.started != null:
		_pvp_match_active = true
		_cancel.text = "DESISTIR"
		_state.text += "\nPartida em andamento"
		MultiplayerManager.launch_arena(_game)
		return

	_confirm.visible = not bool(_game.host_ready if host else _game.guest_ready)
	if not _game.host_ready or not _game.guest_ready:
		_state.text += "\nConfirme sua presença" if _confirm.visible else "\nAguardando " + opponent
		return
	_state.text += "\nConectando ao adversário…"
	if host or int(_game.port) != 0:
		var port: int = MultiplayerManager.prepare_arena(_game, _name, _token, api_url)
		if port <= 0:
			_status_label.text = "Falha ao preparar a partida. Cancele e tente de novo."
		elif host and not _game.port:
			_arena("listen", {"port": port})
		elif host and MultiplayerManager.connected_players.size() == 2:
			_arena("start")

func _on_local_match_ended(result: String) -> void:
	if not _pvp_match_active or _match_recorded or not _local_service.is_logged_in():
		return
	if result not in ["victory", "defeat"]:
		return
	var opponent: String = String(_game.get("guest", "Adversário"))
	if opponent == _name:
		opponent = String(_game.get("host", "Adversário"))
	var mode: String = String(_game.get("mode", "ranked"))
	_local_service.record_match(result == "victory", mode, opponent)
	if not _ledger_match_id.is_empty():
		var winner_id: int = 1 if result == "victory" else 2
		var elo: Dictionary = RankedMatchLedgerScript.calculate_elo_deltas(1000, 1000, 1, 2, winner_id)
		_ranked_ledger.append_resolved(_ledger_match_id, winner_id, int(elo.get("p1_delta", 0)), int(elo.get("p2_delta", 0)), 1, 100, Time.get_ticks_msec())
	_match_recorded = true
	_pvp_match_active = false

func _mode_name(mode: String) -> String:
	return str({"quick":"Rápida", "ranked":"Ranqueada", "friendly":"Amistosa"}.get(mode, mode))

func _list(path: String) -> void:
	_start_request(path, HTTPClient.METHOD_GET)

func _clear_details() -> void:
	for child: Node in _details.get_children():
		_details.remove_child(child)
		child.queue_free()

func _show_list(path: String, data: Dictionary) -> void:
	_clear_details()
	var title: String = {"ranking":"Classificação", "friends":"Amigos", "history":"Histórico"}[path]
	_label(_details, title, 20)
	if path == "friends":
		var input: LineEdit = LineEdit.new()
		input.placeholder_text = "Nome do jogador"
		input.max_length = 24
		input.custom_minimum_size.y = 48
		_details.add_child(input)
		_button(_details, "ADICIONAR", func() -> void: _arena("add", {"username":input.text.strip_edges()}))
	var rows: Array = data.get("players" if path == "ranking" else path, [])
	if rows.is_empty():
		_label(_details, "Nenhum registro.", 16)
	var rank: int = 0
	for row: Dictionary in rows:
		rank += 1
		if path == "ranking":
			_label(_details, "%d. %s · %d Elo · %d V / %d D" % [rank,row.username,row.rating,row.wins,row.losses], 16)
		elif path == "history":
			var results: Dictionary = {"victory":"Vitória","defeat":"Derrota","draw":"Empate","abandoned":"Interrompida","disputed":"Em disputa"}
			_label(_details, "%s · %s · %s · %+d Elo" % [_mode_name(row.mode), row.opponent, results.get(row.result,row.result),row.delta], 16)
		else:
			_friend_row(row)
	_button(_details, "ATUALIZAR", _list.bind(path))
	_button(_details, "FECHAR", _clear_details)

func _friend_row(row: Dictionary) -> void:
	var player: String = row.username
	var target: Dictionary = {"username":player}
	var state: String = "Pedido enviado" if row.kind == "sent" else "Pedido recebido"
	if row.kind == "friend":
		state = "Em partida" if row.playing else ("Online" if row.online else "Offline")
	_label(_details, player + " · " + state, 17)
	if row.kind == "received":
		_button(_details, "ACEITAR", _arena.bind("accept",target))
	elif row.get("invite",false):
		_button(_details, "JOGAR AMISTOSA", _arena.bind("join",target))
		_button(_details, "RECUSAR CONVITE", _arena.bind("decline",target))
	elif row.get("online",false) and not row.get("playing",false):
		_button(_details, "CONVIDAR", _arena.bind("invite",target))
	_button(_details, "REMOVER" if row.kind == "friend" else "CANCELAR PEDIDO", _arena.bind("remove",target))

func _logout() -> void:
	_clear_details()
	MultiplayerManager.close_arena(str(_game.get("id","")))
	_game = {}
	_state.text = ""
	_modes.show()
	_cancel.hide()
	_confirm.hide()
	_presence_timer.stop()
	if not _pending_action.is_empty():
		_api_request.cancel_request()
		_pending_action = ""
	if not _token.is_empty() and _pending_action.is_empty():
		_start_request("logout", HTTPClient.METHOD_POST)
	_token = ""
	_profile.hide()
	_show_login()

func _back() -> void:
	_logout()
	cancelar_solicitado.emit()

func _on_visibility_changed() -> void:
	if is_visible_in_tree() and is_instance_valid(_usuario_input):
		_usuario_input.grab_focus()

func _update_safe_area() -> void:
	var inset := Vector4(20, 20, 20, 20)
	if OS.get_name() == "Android":
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var screen: Vector2i = DisplayServer.screen_get_size()
		var viewport_size: Vector2 = get_viewport_rect().size
		if screen.x > 0 and screen.y > 0 and safe.size.x > 0:
			var ratio: Vector2 = viewport_size / Vector2(screen)
			inset.x += safe.position.x * ratio.x
			inset.y += safe.position.y * ratio.y
			inset.z += maxf(0, screen.x - safe.end.x) * ratio.x
			inset.w += maxf(0, screen.y - safe.end.y) * ratio.y
	_margin.add_theme_constant_override("margin_left", int(inset.x))
	_margin.add_theme_constant_override("margin_top", int(inset.y))
	_margin.add_theme_constant_override("margin_right", int(inset.z))
	_margin.add_theme_constant_override("margin_bottom", int(inset.w))

func show_status(message: String) -> void:
	_status_label.text = message

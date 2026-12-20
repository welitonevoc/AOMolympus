extends Control

signal closed

var _connection: WebRTCPeerConnection
var _description: Dictionary = {}
var _candidates: Array = []
var _received: Dictionary = {}
var _seen_candidates: Dictionary = {}
var _host: bool = false
var _input: TextEdit
var _output: TextEdit
var _status: Label
var _player: LineEdit
var _session_id: String = ""
var _last_state: int = -1
var _state_elapsed: float = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background: ColorRect = ColorRect.new()
	background.color = Color("101d30")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin: MarginContainer = MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	var scroll: ScrollContainer = ScrollContainer.new()
	margin.add_child(scroll)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	_status = Label.new()
	_status.text = "WebRTC direto · copie os códigos por um canal de confiança"
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_status)
	var help: Label = Label.new()
	help.text = "1. Anfitrião cria a oferta e envia o código. 2. Convidado recebe a oferta, aplica e envia a resposta. 3. Anfitrião aplica a resposta. Se aparecerem novos candidatos, copie o código atualizado novamente."
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", 14)
	box.add_child(help)
	_player = LineEdit.new()
	_player.placeholder_text = "Nome do jogador"
	_player.custom_minimum_size.y = 48
	box.add_child(_player)
	_add_button(box, "CRIAR OFERTA", _begin_host)
	_add_button(box, "RECEBER OFERTA", _begin_guest)
	_input = TextEdit.new()
	_input.placeholder_text = "Cole aqui a oferta, resposta ou atualização recebida"
	_input.custom_minimum_size = Vector2(300, 110)
	box.add_child(_input)
	_add_button(box, "APLICAR CÓDIGO RECEBIDO", _apply_code)
	_output = TextEdit.new()
	_output.editable = false
	_output.placeholder_text = "O código gerado aparecerá aqui"
	_output.custom_minimum_size = Vector2(300, 110)
	box.add_child(_output)
	_add_button(box, "ATUALIZAR E COPIAR MEU CÓDIGO", _copy_code)
	_add_button(box, "VOLTAR", _back)
	MultiplayerManager.player_connected.connect(_player_connected)
	MultiplayerManager.connection_succeeded.connect(_client_connected)

func _add_button(parent: Control, title: String, callback: Callable) -> void:
	var button: Button = Button.new()
	button.text = title
	button.custom_minimum_size.y = 48
	button.pressed.connect(callback)
	parent.add_child(button)

func _begin_host() -> void:
	if _prepare(true):
		var error: Error = _connection.create_offer()
		if error != OK:
			_status.text = "Não foi possível criar a oferta (%d)." % error

func _begin_guest() -> void:
	if _prepare(false):
		_status.text = "Cole a oferta do anfitrião e toque em aplicar."

func _prepare(host: bool) -> bool:
	# Desconecta os callbacks antes de descartar a tentativa anterior.
	if _connection != null:
		if _connection.session_description_created.is_connected(_description_created):
			_connection.session_description_created.disconnect(_description_created)
		if _connection.ice_candidate_created.is_connected(_candidate_created):
			_connection.ice_candidate_created.disconnect(_candidate_created)
		_connection.close()
		_connection = null
	MultiplayerManager.cleanup_network()
	_output.clear()
	_description.clear()
	_candidates.clear()
	_received.clear()
	_seen_candidates.clear()
	_session_id = "%s-%s" % [Time.get_ticks_msec(), randi()]
	_host = host
	_last_state = -1
	_state_elapsed = 0.0
	var extension_path: String = "res://addons/webrtc_native/webrtc_native.gdextension"
	if not GDExtensionManager.is_extension_loaded(extension_path):
		var load_status: GDExtensionManager.LoadStatus = GDExtensionManager.load_extension(extension_path)
		if load_status != GDExtensionManager.LOAD_STATUS_OK and load_status != GDExtensionManager.LOAD_STATUS_ALREADY_LOADED:
			_status.text = "A extensão WebRTC não está disponível para este aparelho."
			return false
	_connection = WebRTCPeerConnection.new()
	var error: Error = _connection.initialize({"iceServers":[{"urls":["stun:stun.l.google.com:19302"]}]})
	if error != OK:
		_status.text = "WebRTC indisponível (%d). Confira a extensão nativa." % error
		_connection.close()
		_connection = null
		return false
	_connection.session_description_created.connect(_description_created)
	_connection.ice_candidate_created.connect(_candidate_created)
	var username: String = _player.text.strip_edges()
	error = MultiplayerManager.prepare_webrtc(host, _connection, username if not username.is_empty() else "Jogador")
	if error != OK:
		_status.text = "Não foi possível preparar a conexão (%d)." % error
		_connection.close()
		_connection = null
		return false
	_status.text = "Preparando dados de conexão. Aguarde alguns segundos."
	return true

func _process(delta: float) -> void:
	if _connection == null or not visible:
		return
	_state_elapsed += delta
	if _state_elapsed < 1.0:
		return
	_state_elapsed = 0.0
	var state: int = _connection.get_connection_state()
	if state == _last_state:
		return
	_last_state = state
	if state == WebRTCPeerConnection.STATE_FAILED:
		_status.text = "Conexão falhou. Confira os códigos e tente novamente. Algumas redes exigem TURN."
	elif state == WebRTCPeerConnection.STATE_DISCONNECTED:
		_status.text = "Conexão interrompida. Confira a rede e tente novamente."
	elif state == WebRTCPeerConnection.STATE_CLOSED:
		_status.text = "Conexão encerrada. Crie ou receba uma nova oferta."

func _description_created(kind: String, sdp: String) -> void:
	if _connection.set_local_description(kind, sdp) != OK:
		_status.text = "Não foi possível preparar a descrição local."
		return
	_description = {"type":kind, "sdp":sdp}
	_status.text = "Resposta pronta. Copie seu código e envie ao outro jogador." if kind == "answer" else "Oferta pronta. Copie seu código e envie ao convidado."
	_refresh_code()

func _candidate_created(media: String, index: int, candidate: String) -> void:
	_candidates.append({"media":media, "index":index, "candidate":candidate})
	_refresh_code()

func _refresh_code() -> void:
	if not _description.is_empty():
		_output.text = JSON.stringify({
			"version": 1,
			"session": _session_id,
			"role": "host" if _host else "guest",
			"description": _description,
			"candidates": _candidates
		})

func _copy_code() -> void:
	_refresh_code()
	if _description.is_empty() or _candidates.is_empty():
		_status.text = "Aguarde a geração da descrição e dos candidatos."
		return
	DisplayServer.clipboard_set(_output.text)
	_status.text = "Código copiado. Envie ao outro jogador."

func _apply_code() -> void:
	if _connection == null:
		_status.text = "Escolha criar ou receber uma oferta primeiro."
		return
	if _input.text.length() > 262144:
		_status.text = "Código muito grande. Confira o conteúdo copiado."
		return
	var parsed: Variant = JSON.parse_string(_input.text)
	if not parsed is Dictionary or parsed.get("version") != 1 or not parsed.get("session") is String or parsed.get("session").is_empty():
		_status.text = "Código inválido."
		return
	if parsed.get("role") != ("guest" if _host else "host"):
		_status.text = "Use o código da outra etapa da conexão."
		return
	if not _received.is_empty() and parsed.get("session") != _received.get("_session", ""):
		_status.text = "O código pertence a outra tentativa."
		return
	var description: Variant = parsed.get("description")
	var candidates: Variant = parsed.get("candidates")
	if not description is Dictionary or not candidates is Array or description.get("type") != ("answer" if _host else "offer") or not description.get("sdp") is String:
		_status.text = "O código recebido não corresponde a esta etapa."
		return
	if description.sdp.is_empty() or candidates.is_empty() or candidates.size() > 256:
		_status.text = "Código incompleto. Peça ao jogador para copiar novamente."
		return
	for entry: Variant in candidates:
		if not entry is Dictionary or not entry.get("media") is String or not (entry.get("index") is int or entry.get("index") is float) or not entry.get("candidate") is String or entry.candidate.is_empty() or float(entry.index) < 0 or float(entry.index) != float(int(entry.index)):
			_status.text = "Candidato de conexão inválido. Peça um novo código."
			return
	if _received.is_empty():
		var error: Error = _connection.set_remote_description(description.type, description.sdp)
		if error != OK:
			_status.text = "Descrição remota recusada (%d)." % error
			return
		_received = description.duplicate()
		_received["_session"] = parsed.get("session")
	elif _received != description:
		_status.text = "O código pertence a outra conexão."
		return
	for entry: Variant in candidates:
		var key: String = JSON.stringify(entry)
		if not _seen_candidates.has(key):
			if _connection.add_ice_candidate(entry.media, int(entry.index), entry.candidate) != OK:
				_status.text = "Candidato recusado. Tente aplicar o código novamente."
				return
			_seen_candidates[key] = true
	_status.text = "Dados aplicados. " + ("Aguarde a conexão." if _host else "Copie sua resposta e envie ao anfitrião.")

func _player_connected(_id: int, _info: Dictionary) -> void:
	if _host and is_visible_in_tree():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/mp_lobby.tscn")

func _client_connected() -> void:
	if not _host and is_visible_in_tree():
		get_tree().call_deferred("change_scene_to_file", "res://scenes/mp_lobby.tscn")

func _back() -> void:
	MultiplayerManager.cleanup_network()
	_connection = null
	hide()
	closed.emit()

func _exit_tree() -> void:
	if MultiplayerManager.player_connected.is_connected(_player_connected):
		MultiplayerManager.player_connected.disconnect(_player_connected)
	if MultiplayerManager.connection_succeeded.is_connected(_client_connected):
		MultiplayerManager.connection_succeeded.disconnect(_client_connected)

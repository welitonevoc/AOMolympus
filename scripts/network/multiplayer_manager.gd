extends Node
## Gerenciador de Multiplayer em Tempo Real para Age of Mythology: Olympus no Godot 4.
## Arquitetura Hibrida Host-Autoritativa para Mobile/Desktop:
## - Etapa 1: ENet LAN/IP Direto, net_id deterministico, comandos RTS autoritativos + snapshots delta (5-10Hz).
## - Etapa 2: Validacao de versao (anti-desync estilo Voobly), Ready check, chat, ping (ms), pausa sincronizada e reconexao por token.
## - Etapa 3: Codigo de sala (OLYM-XXXX) e conexao via servidor Relay para atravessar CGNAT em 4G/5G.

signal server_created
signal connection_succeeded
signal connection_failed
signal server_disconnected
signal player_connected(peer_id: int, player_info: Dictionary)
signal player_disconnected(peer_id: int)
signal lobby_updated(players: Dictionary)
signal match_config_updated(config: Dictionary)
signal match_starting(config: Dictionary, players: Dictionary)
signal match_start_rejected(reason: String)
signal lan_server_found(server_info: Dictionary)
signal rts_command_received(command_name: String, data: Dictionary)
signal state_snapshot_received(snapshot: Dictionary)
signal chat_message_received(sender_name: String, message: String)
signal ping_updated(ms: int)
signal match_pause_changed(is_paused: bool, by_player: String)
signal full_state_reconnect_received(state_data: Dictionary)
signal version_mismatch(expected_version: String, received_version: String)

const PROTOCOL_VERSION: String = "olympus-mp-1.1"
const DEFAULT_PORT: int = 7777
const MAX_PLAYERS: int = 12
const BROADCAST_PORT: int = 7778
const BROADCAST_INTERVAL: float = 1.5
const PING_INTERVAL: float = 2.0
const RECONNECT_GRACE_SECONDS: float = 35.0
const CONNECTION_TIMEOUT_SECONDS: float = 10.0

var is_multiplayer_active: bool = false
var is_host: bool = false
var is_match_paused: bool = false
var ping_ms: int = 0
var room_code: String = ""
var active_port: int = DEFAULT_PORT
var relay_address: String = ""
var relay_port: int = 0
var is_relay_server: bool = false
var relay_room_code: String = ""
var session_token: String = ""
var _connection_elapsed: float = 0.0
var _connection_established: bool = false

# color1, jogadores 1–12, extraido/data2/playercolors.xmb.
const PLAYER_COLORS: Array[Color] = [
	Color8(50, 50, 255), Color8(255, 50, 50), Color8(0, 150, 0),
	Color8(50, 235, 255), Color8(223, 52, 238), Color8(255, 255, 0),
	Color8(255, 102, 0), Color8(128, 0, 64), Color8(50, 255, 50),
	Color8(179, 251, 186), Color8(80, 80, 80), Color8(255, 0, 102),
]

var local_player_info: Dictionary = {
	"name": "Jogador",
	"pantheon": "greek",
	"faction": "player",
	"team_id": 1,
	"locale": "",
	"color": "#3b82f6",
	"handicap_percent": 100,
	"ready": false,
	"version": PROTOCOL_VERSION,
	"token": "",
}
var match_config: Dictionary = {
	"biome_id": "mediterranean",
	"map_preset": "acropolis",
	"map_size": "standard",
	"map_seed": 1337,
	"population_limit": 300,
}


func set_local_team(team_id: int) -> bool:
	var teams_locked: bool = bool(match_config.get("locked_teams", false))
	if is_multiplayer_active and teams_locked and not is_host:
		if GameState != null:
			GameState.notify("As equipes estão bloqueadas para esta partida.", true)
		return false
	var normalized_team: int = clampi(team_id, 1, MAX_PLAYERS)
	local_player_info["team_id"] = normalized_team
	if GameState != null:
		GameState.local_team_id = normalized_team
	if is_host:
		connected_players[1] = local_player_info.duplicate(true)
		lobby_updated.emit(connected_players)
	return true
var connected_players: Dictionary = {}
var chat_history: Array[Dictionary] = []
var disconnected_slots: Dictionary = {} # token -> {info, expire_msec}

var _peer: ENetMultiplayerPeer = null
var _rtc_peer: WebRTCMultiplayerPeer = null
var _udp_broadcast_peer: PacketPeerUDP = null
var _udp_listen_peer: PacketPeerUDP = null
var _broadcast_timer: float = 0.0
var _ping_timer: float = 0.0
var _next_net_id: int = 1


## Retorna a configuração completa dos slots da sala em ordem de jogo.
## O runtime ainda mantém as facções legadas player/enemy, mas todo objeto
## criado a partir daqui já pode identificar o slot real que o possui.
func get_match_roster() -> Array[Dictionary]:
	var roster: Array[Dictionary] = []
	var source: Dictionary = connected_players if not connected_players.is_empty() else {1: local_player_info}
	for raw_id in source.keys():
		var info: Dictionary = source[raw_id] if source[raw_id] is Dictionary else {}
		var slot_id: int = clampi(int(info.get("slot_id", int(raw_id))), 1, MAX_PLAYERS)
		var entry: Dictionary = info.duplicate(true)
		entry["peer_id"] = int(raw_id)
		entry["slot_id"] = slot_id
		entry["team_id"] = clampi(int(entry.get("team_id", slot_id)), 1, 8)
		entry["pantheon"] = String(entry.get("pantheon", "greek"))
		entry["color_id"] = clampi(int(entry.get("color_id", slot_id - 1)), 0, PLAYER_COLORS.size() - 1)
		entry["handicap_percent"] = clampi(int(entry.get("handicap_percent", 100)), 0, 500)
		entry["is_ai"] = bool(entry.get("is_ai", false))
		roster.append(entry)
	roster.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("slot_id", 0)) < int(b.get("slot_id", 0))
	)
	return roster


func get_slot_info(slot_id: int) -> Dictionary:
	for info in get_match_roster():
		if int(info.get("slot_id", -1)) == slot_id:
			return info
	return {}


func has_ai_slots() -> bool:
	var ai_slots: Dictionary = match_config.get("ai_slots", {})
	return not ai_slots.is_empty()


var _arena_id: String = ""
var _arena_guest: String = ""
var _arena_token: String = ""
var _arena_url: String = ""
var _arena_running: bool = false
var _arena_timer: Timer

func prepare_arena(game: Dictionary, username: String, token: String, url: String) -> int:
	if is_multiplayer_active:
		return active_port if _arena_id == game.id else 0
	var host: bool = username == game.host
	var port: int = int(game.port)
	if host and port == 0:
		port = randi_range(49152, 65535)
	var err: Error
	if host:
		err = host_game(port, username, "greek", game)
	else:
		err = join_game("127.0.0.1", port, username, "egyptian", game)
	if err != OK:
		cleanup_network()
		return 0
	_arena_token = token
	_arena_url = url
	return port

func close_arena(id: String) -> void:
	if not id.is_empty() and id == _arena_id and not _arena_running:
		cleanup_network()

func launch_arena(game: Dictionary) -> void:
	if _arena_id == game.id and is_host and not _arena_running and connected_players.size() == 2:
		start_multiplayer_match("mediterranean", int(game.seed), "acropolis", "standard")

func _arena_finished(result: String) -> void:
	if not _arena_running:
		return
	_arena_running = false
	_arena_timer.stop()
	if result in ["victory", "defeat", "draw"]:
		_arena_request(result)

func _arena_request(result: String = "") -> void:
	if _arena_id.is_empty():
		return
	var request: HTTPRequest = HTTPRequest.new()
	request.process_mode = Node.PROCESS_MODE_ALWAYS
	request.timeout = 8
	add_child(request)
	var payload: Dictionary = {"action":"status", "id":_arena_id}
	if not result.is_empty():
		payload.action = "report"
		payload.result = result
	var headers: PackedStringArray = ["Authorization: Bearer " + _arena_token, "Content-Type: application/json"]
	request.request_completed.connect(_arena_reply.bind(request, _arena_id, result))
	if request.request(_arena_url + "/arena", headers, HTTPClient.METHOD_POST, JSON.stringify(payload)) != OK:
		request.queue_free()
		push_warning("PVP indisponível. Não foi possível atualizar a partida.")

func _arena_reply(status: int, code: int, _headers: PackedStringArray, body: PackedByteArray, request: HTTPRequest, id: String, result: String) -> void:
	request.queue_free()
	if status != HTTPRequest.RESULT_SUCCESS or code != 200:
		push_warning("Falha ao sincronizar partida PVP (%d)." % code)
		return
	if id != _arena_id or not _arena_running or not result.is_empty():
		return
	var response: Variant = JSON.parse_string(body.get_string_from_utf8())
	if response is Dictionary and response.get("outcome") in ["host", "guest"]:
		_arena_running = false
		_arena_timer.stop()
		GameState.finish_match("victory" if (response.outcome == "host") == is_host else "defeat")

func _ready() -> void:
	_arena_timer = Timer.new()
	_arena_timer.wait_time = 15
	_arena_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_arena_timer)
	_arena_timer.timeout.connect(_arena_request)
	GameState.match_ended.connect(_arena_finished)
	session_token = _generate_session_token()
	local_player_info["token"] = session_token
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func _process(delta: float) -> void:
	# Clientes podem escutar broadcasts LAN mesmo antes de conectar
	if not is_host and _udp_listen_peer != null:
		_check_lan_broadcasts()

	if not is_multiplayer_active:
		return
	if not is_host and not _connection_established and _rtc_peer == null:
		_connection_elapsed += delta
		if _connection_elapsed >= CONNECTION_TIMEOUT_SECONDS:
			push_error("MultiplayerManager: Tempo limite ao conectar ao host.")
			cleanup_network()
			connection_failed.emit()
			return

	if is_host and _udp_broadcast_peer != null:
		_broadcast_timer += delta
		if _broadcast_timer >= BROADCAST_INTERVAL:
			_broadcast_timer = 0.0
			_send_lan_broadcast()

	# Limpeza de slots de reconexao expirados no Host
	if is_host and not disconnected_slots.is_empty():
		var now_ms: int = Time.get_ticks_msec()
		var expired: Array[String] = []
		for tok in disconnected_slots.keys():
			if now_ms > int(disconnected_slots[tok].get("expire_msec", 0)):
				expired.append(String(tok))
		for tok in expired:
			disconnected_slots.erase(tok)

	# Medicao periodica de ping (Cliente -> Host)
	if not is_host:
		_ping_timer += delta
		if _ping_timer >= PING_INTERVAL:
			_ping_timer = 0.0
			rpc_id(1, "rpc_ping", Time.get_ticks_msec())


func get_local_faction() -> String:
	if not is_multiplayer_active:
		return "player"
	return String(local_player_info.get("faction", "player" if is_host else "enemy"))


func has_human_opponent() -> bool:
	return is_multiplayer_active and connected_players.size() >= 2


func reset_net_ids() -> void:
	_next_net_id = 1


func allocate_net_id() -> int:
	var id: int = _next_net_id
	_next_net_id += 1
	return id


## Cria um servidor Host na porta especificada (LAN / IP Direto)
func host_game(port: int = DEFAULT_PORT, player_name: String = "Host", pantheon: String = "greek", arena: Dictionary = {}) -> Error:
	cleanup_network()
	if not arena.is_empty():
		_arena_id = arena.id
		_arena_guest = arena.guest
		local_player_info["arena_id"] = _arena_id
		local_player_info.erase("major_god")
	local_player_info["locale"] = String(OlympusProfileManager.locale_code) if OlympusProfileManager != null else OS.get_locale_language()

	local_player_info["name"] = player_name
	local_player_info["pantheon"] = pantheon
	local_player_info["faction"] = "player"
	local_player_info["slot_id"] = 1
	local_player_info["color_id"] = 0
	local_player_info["team_id"] = 1
	GameState.local_team_id = 1
	local_player_info["ready"] = true
	local_player_info["version"] = PROTOCOL_VERSION
	local_player_info["token"] = session_token

	_peer = ENetMultiplayerPeer.new()
	if not arena.is_empty():
		_peer.set_bind_ip("127.0.0.1")
	var err: Error = _peer.create_server(port, MAX_PLAYERS - 1 if arena.is_empty() else 1)
	if err != OK:
		push_error("MultiplayerManager: Falha ao criar servidor na porta %d. Erro: %d" % [port, err])
		return err

	multiplayer.multiplayer_peer = _peer
	active_port = port
	is_multiplayer_active = true
	is_host = true
	room_code = _generate_room_code()

	connected_players.clear()
	connected_players[1] = local_player_info.duplicate(true)

	if arena.is_empty():
		_setup_lan_broadcast()

	print_rich("[color=green]⚡ MultiplayerManager: Servidor criado na porta %d (Sala %s)![/color]" % [port, room_code])
	if arena.is_empty():
		server_created.emit()
	lobby_updated.emit(connected_players)
	return OK


## Conecta como cliente a um servidor via IP (LAN / IP Direto)
func join_game(address: String = "127.0.0.1", port: int = DEFAULT_PORT, player_name: String = "Cliente", pantheon: String = "egyptian", arena: Dictionary = {}) -> Error:
	cleanup_network()
	if not arena.is_empty():
		_arena_id = arena.id
		_arena_guest = arena.guest
		local_player_info["arena_id"] = _arena_id
		local_player_info.erase("major_god")
	local_player_info["locale"] = String(OlympusProfileManager.locale_code) if OlympusProfileManager != null else OS.get_locale_language()

	local_player_info["name"] = player_name
	local_player_info["pantheon"] = pantheon
	local_player_info["faction"] = "enemy"
	local_player_info["team_id"] = 2
	GameState.local_team_id = 2
	local_player_info["ready"] = false
	local_player_info["version"] = PROTOCOL_VERSION
	local_player_info["token"] = session_token

	_peer = ENetMultiplayerPeer.new()
	var err: Error = _peer.create_client(address, port)
	if err != OK:
		push_error("MultiplayerManager: Falha ao conectar em %s:%d. Erro: %d" % [address, port, err])
		return err

	multiplayer.multiplayer_peer = _peer
	active_port = port
	is_multiplayer_active = true
	is_host = false
	_connection_elapsed = 0.0
	_connection_established = false

	print_rich("[color=cyan]⚡ MultiplayerManager: Conectando em %s:%d...[/color]" % [address, port])
	return OK


## Etapa 3: Conecta via Servidor Relay (4G/5G CGNAT) usando codigo de sala (ex.: OLYM-4821)
func join_via_relay(p_relay_host: String, p_relay_port: int, p_room_code: String, player_name: String = "Cliente", pantheon: String = "egyptian") -> Error:
	relay_address = p_relay_host.strip_edges()
	relay_port = p_relay_port
	room_code = p_room_code.strip_edges().to_upper()
	local_player_info["room_code"] = room_code
	return join_game(relay_address, relay_port, player_name, pantheon)


## Inicia um servidor ENet que atua como relay para atravessar CGNAT (4G/5G).
func start_relay_server(port: int = DEFAULT_PORT, player_name: String = "Host") -> Error:
	var err: Error = host_game(port, player_name)
	if err != OK:
		return err
	is_relay_server = true
	print_rich("[color=yellow]🔄 Servidor relay ativo. Código: %s[/color]" % [room_code])
	return OK

## Retorna o código de sala atual do relay (ex.: OLYM-4821).
func get_relay_room_code() -> String:
	return relay_room_code if not relay_room_code.is_empty() else room_code

## Indica se esta instância está atuando como servidor relay.
func is_relay_active() -> bool:
	return is_relay_server


## Inicia escuta passiva por salas na mesma rede Wi-Fi/LAN
func start_lan_discovery() -> void:
	if _udp_listen_peer != null:
		_udp_listen_peer.close()
	_udp_listen_peer = PacketPeerUDP.new()
	var err: Error = _udp_listen_peer.bind(BROADCAST_PORT)
	if err == OK:
		print("MultiplayerManager: Escutando servidores LAN na porta UDP %d" % BROADCAST_PORT)


func stop_lan_discovery() -> void:
	if _udp_listen_peer != null:
		_udp_listen_peer.close()
		_udp_listen_peer = null


func cleanup_network() -> void:
	_arena_timer.stop()
	_arena_running = false
	_arena_id = ""
	_arena_guest = ""
	_arena_token = ""
	local_player_info.erase("arena_id")
	if _rtc_peer != null:
		_rtc_peer.close()
		_rtc_peer = null
	if _peer != null:
		_peer.close()
		_peer = null
	if _udp_broadcast_peer != null:
		_udp_broadcast_peer.close()
		_udp_broadcast_peer = null
	stop_lan_discovery()

	multiplayer.multiplayer_peer = null
	is_multiplayer_active = false
	is_host = false
	_connection_elapsed = 0.0
	_connection_established = false
	is_match_paused = false
	ping_ms = 0
	active_port = DEFAULT_PORT
	connected_players.clear()
	disconnected_slots.clear()
	chat_history.clear()
	match_config = {
		"biome_id": "mediterranean",
		"map_preset": "acropolis",
		"map_size": "standard",
		"map_seed": 1337,
		"population_limit": 300,
	}
	reset_net_ids()

func prepare_webrtc(host: bool, connection: WebRTCPeerConnection, player_name: String) -> Error:
	cleanup_network()
	_rtc_peer = WebRTCMultiplayerPeer.new()
	var error: Error = _rtc_peer.create_server() if host else _rtc_peer.create_client(2)
	if error != OK:
		_rtc_peer = null
		return error
	error = _rtc_peer.add_peer(connection, 2 if host else 1)
	if error != OK:
		_rtc_peer.close()
		_rtc_peer = null
		return error
	local_player_info["name"] = player_name
	local_player_info["pantheon"] = "greek"
	local_player_info["faction"] = "player" if host else "enemy"
	local_player_info["slot_id"] = 1 if host else 2
	local_player_info["team_id"] = 1 if host else 2
	local_player_info["color_id"] = 0 if host else 1
	local_player_info["ready"] = host
	local_player_info["version"] = PROTOCOL_VERSION
	local_player_info["locale"] = OS.get_locale_language()
	local_player_info["token"] = session_token
	GameState.local_team_id = int(local_player_info["team_id"])
	is_host = host
	is_multiplayer_active = true
	_connection_established = host
	if host:
		connected_players[1] = local_player_info.duplicate(true)
	multiplayer.multiplayer_peer = _rtc_peer
	return OK


# ==============================================================================
# Etapa 1: Sincronizacao de Comandos RTS (Host Autoritativo) + Snapshots Delta
# ==============================================================================

func _dispatch_command(command_name: String, payload: Dictionary) -> void:
	if not is_multiplayer_active:
		return
	payload["sender_faction"] = get_local_faction()
	payload["sender_slot_id"] = int(local_player_info.get("slot_id", 1))
	payload["sender_team_id"] = int(local_player_info.get("team_id", 1))
	if is_host:
		rpc("rpc_receive_command", command_name, payload)
	else:
		rpc_id(1, "rpc_submit_command", command_name, payload)


func send_move_command(unit_ids: Array, target_position: Vector3, formation: String = "box") -> void:
	_dispatch_command("move_units", {
		"unit_ids": unit_ids,
		"position": [target_position.x, target_position.y, target_position.z],
		"formation": formation,
	})


func send_attack_command(unit_ids: Array, target_entity_id: int) -> void:
	_dispatch_command("attack_target", {
		"unit_ids": unit_ids,
		"target_id": target_entity_id,
	})


func send_gather_command(unit_ids: Array, resource_pos: Vector3) -> void:
	_dispatch_command("gather_resource", {
		"unit_ids": unit_ids,
		"pos": [resource_pos.x, resource_pos.y, resource_pos.z],
	})


func send_build_command(unit_ids: Array, building_kind: String, pos: Vector3, faction_name: String, pantheon_name: String) -> void:
	_dispatch_command("build_structure", {
		"unit_ids": unit_ids,
		"kind": building_kind,
		"pos": [pos.x, pos.y, pos.z],
		"faction": faction_name,
		"pantheon": pantheon_name,
	})


func send_spawn_unit_command(unit_kind: String, spawn_pos: Vector3, faction_name: String, pantheon_name: String) -> void:
	_dispatch_command("spawn_unit", {
		"kind": unit_kind,
		"pos": [spawn_pos.x, spawn_pos.y, spawn_pos.z],
		"faction": faction_name,
		"pantheon": pantheon_name,
	})


func send_divine_power_command(power_id: String, target_position: Vector3, caster_faction: String) -> void:
	_dispatch_command("cast_divine_power", {
		"power_id": power_id,
		"pos": [target_position.x, target_position.y, target_position.z],
		"faction": caster_faction,
		"caster_slot_id": int(local_player_info.get("slot_id", 1)),
		"caster_team_id": int(local_player_info.get("team_id", 1)),
	})


func send_age_advance_command(faction_name: String, next_age: int) -> void:
	_dispatch_command("advance_age", {
		"faction": faction_name,
		"age": next_age,
	})


## Host envia snapshot compacto de posicoes/HP (5-10 Hz) para corrigir qualquer drift no Cliente
func send_state_snapshot(snapshot: Dictionary) -> void:
	if not is_multiplayer_active or not is_host:
		return
	rpc("rpc_receive_state_snapshot", snapshot)


@rpc("any_peer", "call_remote", "reliable")
func rpc_submit_command(command_name: String, data: Dictionary) -> void:
	if not is_host:
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if connected_players.has(sender_id):
		var sender_info: Dictionary = connected_players[sender_id]
		data["sender_faction"] = String(sender_info.get("faction", "enemy"))
		data["sender_slot_id"] = int(sender_info.get("slot_id", 2))
		data["sender_team_id"] = int(sender_info.get("team_id", 2))
	# Host autoritativo retransmite o comando validado para todos (incluindo ele mesmo)
	rpc("rpc_receive_command", command_name, data)


@rpc("authority", "call_local", "reliable")
func rpc_receive_command(command_name: String, data: Dictionary) -> void:
	rts_command_received.emit(command_name, data)


@rpc("authority", "call_remote", "unreliable_ordered")
func rpc_receive_state_snapshot(snapshot: Dictionary) -> void:
	state_snapshot_received.emit(snapshot)


# ==============================================================================
# Etapa 2: Lobby Completo (Config, Ready Check, Chat, Ping, Pausa, Reconexao)
# ==============================================================================

func set_local_ready(is_ready: bool) -> void:
	local_player_info["ready"] = is_ready
	if not is_multiplayer_active:
		return
	if is_host:
		if connected_players.has(1):
			connected_players[1]["ready"] = is_ready
		rpc("rpc_sync_lobby", connected_players, match_config)
		lobby_updated.emit(connected_players)
	else:
		rpc_id(1, "rpc_set_player_ready", is_ready)


func are_all_players_ready() -> bool:
	if connected_players.is_empty():
		return false
	for pid in connected_players:
		if is_host and int(pid) == 1:
			continue
		if not bool(connected_players[pid].get("ready", false)):
			return false
	return true


func update_match_config(biome_id: String, map_preset: String, map_size: String, map_seed: int) -> void:
	var room_name: String = String(match_config.get("room_name", local_player_info.get("name", "Host")))
	var game_mode: String = String(match_config.get("game_mode", "conquest"))
	match_config.merge({
		"room_name": room_name,
		"biome_id": biome_id,
		"map_preset": map_preset,
		"map_size": map_size,
		"map_seed": map_seed,
		"game_mode": game_mode,
	}, true)
	match_config_updated.emit(match_config)
	if is_multiplayer_active and is_host:
		rpc("rpc_sync_lobby", connected_players, match_config)


func start_multiplayer_match(biome_id: String, map_seed: int, map_preset: String = "", map_size: String = "") -> void:
	if not is_host:
		return
	var visibility: String = String(match_config.get("visibility", "normal"))
	var resources: String = String(match_config.get("starting_resources", "standard"))
	var population: int = int(match_config.get("population_limit", 300))
	if not ["normal", "revealed"].has(visibility) or not ["standard", "abundant", "deathmatch"].has(resources) or population < 100 or population > 500 or population % 100 != 0:
		match_start_rejected.emit("As regras globais da partida são inválidas.")
		return
	if map_seed <= 0:
		match_start_rejected.emit("A semente do mapa é inválida.")
		return
	if not are_all_players_ready():
		match_start_rejected.emit("Aguardando todos os jogadores marcarem PRONTO.")
		return
	var total_players: int = connected_players.size() + int(match_config.get("ai_slots", {}).size())
	if total_players < 2:
		match_start_rejected.emit("Adicione pelo menos um adversário humano ou IA.")
		return
	var preset: String = map_preset if not map_preset.is_empty() else GameState.active_random_map_preset
	var msize: String = map_size if not map_size.is_empty() else GameState.active_map_size
	var selected_biome: String = biome_id
	if not preset.is_empty():
		selected_biome = String(OlympusRandomMapPresets.get_preset(preset).get("default_biome", biome_id))
	update_match_config(selected_biome, preset, msize, map_seed)
	reset_net_ids()
	rpc("rpc_start_match", match_config, connected_players)


func send_chat_message(text: String) -> void:
	var clean: String = text.strip_edges()
	if clean.is_empty() or not is_multiplayer_active:
		return
	var sender_name: String = String(local_player_info.get("name", "Jogador"))
	rpc("rpc_receive_chat", sender_name, clean)


func set_match_paused(paused: bool) -> void:
	if not is_multiplayer_active:
		return
	if paused and GameState != null and not GameState.register_pause():
		return
	var who: String = String(local_player_info.get("name", "Jogador"))
	if is_host:
		rpc("rpc_set_match_paused", paused, who)
	else:
		rpc_id(1, "rpc_request_pause", paused, who)


## Host envia snapshot completo (via SaveLoadSystem) para um cliente que reconectou
func send_reconnect_snapshot(peer_id: int, full_state: Dictionary) -> void:
	if is_multiplayer_active and is_host:
		rpc_id(peer_id, "rpc_receive_reconnect_snapshot", full_state)


@rpc("authority", "call_local", "reliable")
func rpc_start_match(config: Dictionary, players_data: Dictionary) -> void:
	match_config = config
	connected_players = players_data
	reset_net_ids()
	match_starting.emit(match_config, connected_players)

	var map_seed: int = int(config.get("map_seed", 1337))
	var map_preset: String = String(config.get("map_preset", "acropolis"))
	var map_size: String = String(config.get("map_size", "standard"))
	var biome_id: String = String(OlympusRandomMapPresets.get_preset(map_preset).get("default_biome", config.get("biome_id", "mediterranean")))

	GameState.active_biome = biome_id
	GameState.active_random_map_preset = map_preset
	GameState.active_map_size = map_size
	GameState.map_seed = map_seed
	var player_info: Dictionary = connected_players.get(multiplayer.get_unique_id(), local_player_info)
	var pantheon: String = String(player_info.get("pantheon", "greek"))
	var major_god: String = String(player_info.get("major_god", "%s_major" % pantheon))
	var victory_mode: String = String(config.get("game_mode", "conquest"))
	var starting_resources: String = String(config.get("starting_resources", "deathmatch" if victory_mode == "deathmatch" else "standard"))
	var ai_slots: Dictionary = config.get("ai_slots", {})
	var difficulty_rank: Dictionary = {"easy": 0, "normal": 1, "moderate": 2, "hard": 3, "titan": 4}
	var selected_ai_difficulty: String = "normal"
	var selected_ai_rank: int = 1
	for slot_key: Variant in ai_slots:
		var ai_slot: Dictionary = ai_slots[slot_key]
		var slot_difficulty: String = String(ai_slot.get("difficulty", "normal"))
		var slot_rank: int = int(difficulty_rank.get(slot_difficulty, 1))
		if slot_rank > selected_ai_rank:
			selected_ai_rank = slot_rank
			selected_ai_difficulty = slot_difficulty
	GameState.ai_difficulty = selected_ai_difficulty
	GameState.local_team_id = int(player_info.get("team_id", 1))

	var opponent_pantheon: String = "egyptian"
	for pid in connected_players:
		if int(pid) != multiplayer.get_unique_id():
			opponent_pantheon = String(connected_players[pid].get("pantheon", "egyptian"))
			break

	GameState.match_settings = config.duplicate(true)
	GameState.match_settings["revealed_map"] = String(config.get("visibility", "normal")) == "revealed" or bool(config.get("revealed_map", false))
	if String(GameState.match_settings.get("handicap_mode", "normal")) == "free":
		GameState.match_settings["handicap_percent"] = clampi(int(player_info.get("handicap_percent", 100)), 0, 500)
	GameState.start_new_match(pantheon, biome_id, "normal", map_seed, "", opponent_pantheon, major_god, victory_mode, starting_resources, 1, map_size, map_preset)
	if not _arena_id.is_empty():
		_arena_running = true
		_arena_timer.start()
		get_tree().call_deferred("change_scene_to_file", "res://scenes/main.tscn")
	print_rich("[color=yellow]⚔️ MultiplayerManager: Partida iniciada (%s / %s / seed %d) contra %s![/color]" % [map_preset, biome_id, map_seed, opponent_pantheon])


@rpc("any_peer", "call_remote", "reliable")
func rpc_register_player(info: Dictionary) -> void:
	if not is_host:
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	var client_ver: String = String(info.get("version", ""))
	if client_ver != PROTOCOL_VERSION:
		rpc_id(sender_id, "rpc_reject_version", PROTOCOL_VERSION, client_ver)
		version_mismatch.emit(PROTOCOL_VERSION, client_ver)
		return
	if GameState.default_common_language:
		var host_locale: String = String(local_player_info.get("locale", ""))
		var client_locale: String = String(info.get("locale", ""))
		if not host_locale.is_empty() and not client_locale.is_empty() and host_locale != client_locale:
			rpc_id(sender_id, "rpc_reject_version", "common language: " + host_locale, client_locale)
			return

	if not _arena_id.is_empty():
		if info.get("arena_id") != _arena_id or info.get("name") != _arena_guest or connected_players.size() != 1:
			if _peer != null:
				_peer.disconnect_peer(sender_id)
			return
		info = {"name":_arena_guest, "pantheon":"egyptian", "team_id":2, "version":PROTOCOL_VERSION}

	# Reconexao por session_token se a vaga ainda estiver aberta
	var tok: String = String(info.get("token", ""))
	if not tok.is_empty() and disconnected_slots.has(tok):
		var saved_info: Dictionary = disconnected_slots[tok].get("info", info)
		disconnected_slots.erase(tok)
		connected_players[sender_id] = saved_info
		print("MultiplayerManager: Jogador reconectado com token %s (peer %d)." % [tok, sender_id])
	else:
		if connected_players.size() >= MAX_PLAYERS:
			if _peer != null:
				_peer.disconnect_peer(sender_id)
			return
		var assigned: Dictionary = info.duplicate(true)
		var used_slots: Array[int] = []
		for existing: Dictionary in connected_players.values():
			used_slots.append(int(existing.get("slot_id", 1)))
		for slot: int in range(1, MAX_PLAYERS + 1):
			if not used_slots.has(slot):
				assigned["slot_id"] = slot
				assigned["color_id"] = _available_color(slot - 1)
				assigned["faction"] = "enemy"
				assigned["ready"] = not _arena_id.is_empty()
				break
		connected_players[sender_id] = assigned

	player_connected.emit(sender_id, connected_players[sender_id])
	lobby_updated.emit(connected_players)
	rpc("rpc_sync_lobby", connected_players, match_config)


@rpc("any_peer", "call_remote", "reliable")
func rpc_update_player_options(pantheon: String, major_god: String, team_id: int) -> void:
	if not is_host:
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not connected_players.has(sender_id):
		return
	var player_info: Dictionary = connected_players[sender_id]
	_update_player_options(sender_id, pantheon, major_god, team_id)

func _update_player_options(peer_id: int, pantheon: String, major_god: String, team_id: int) -> void:
	var player_info: Dictionary = connected_players[peer_id]
	var requested_team: int = clampi(team_id, 1, 8)
	var current_team: int = clampi(int(player_info.get("team_id", peer_id)), 1, 8)
	var teams_locked: bool = bool(match_config.get("locked_teams", false))
	if teams_locked and requested_team != current_team:
		player_info["team_id"] = current_team
		connected_players[peer_id] = player_info
		if peer_id != 1:
			rpc_id(peer_id, "rpc_team_change_rejected", "As equipes estão bloqueadas pelo anfitrião.")
		return
	player_info["pantheon"] = pantheon
	player_info["major_god"] = major_god
	player_info["team_id"] = requested_team
	player_info["ready"] = false
	connected_players[peer_id] = player_info
	lobby_updated.emit(connected_players)
	rpc("rpc_sync_lobby", connected_players, match_config)

func update_local_player_options(pantheon: String, major_god: String, team_id: int) -> void:
	if is_host:
		_update_player_options(1, pantheon, major_god, team_id)
	elif is_multiplayer_active:
		rpc_id(1, "rpc_update_player_options", pantheon, major_god, team_id)

@rpc("any_peer", "call_remote", "reliable")
func rpc_update_player_handicap(percent: int) -> void:
	if not is_host:
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if not connected_players.has(sender_id):
		return
	connected_players[sender_id]["handicap_percent"] = clampi(percent, 0, 500)
	connected_players[sender_id]["ready"] = false
	lobby_updated.emit(connected_players)
	rpc("rpc_sync_lobby", connected_players, match_config)

@rpc("authority", "call_remote", "reliable")
func rpc_team_change_rejected(message: String) -> void:
	if GameState != null:
		GameState.notify(message, true)


@rpc("authority", "call_remote", "reliable")
func rpc_reject_version(expected_ver: String, received_ver: String) -> void:
	version_mismatch.emit(expected_ver, received_ver)
	push_warning("MultiplayerManager: Versao incompativel (Host=%s, Local=%s)." % [expected_ver, received_ver])
	cleanup_network()
	connection_failed.emit()


@rpc("any_peer", "call_remote", "reliable")
func rpc_set_player_ready(is_ready: bool) -> void:
	if not is_host:
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if connected_players.has(sender_id):
		connected_players[sender_id]["ready"] = is_ready
		lobby_updated.emit(connected_players)
		rpc("rpc_sync_lobby", connected_players, match_config)


@rpc("authority", "call_remote", "reliable")
func rpc_sync_lobby(all_players: Dictionary, config: Dictionary) -> void:
	connected_players = all_players
	if not config.is_empty():
		match_config = config
	lobby_updated.emit(connected_players)


@rpc("any_peer", "call_local", "reliable")
func rpc_receive_chat(sender_name: String, message: String) -> void:
	chat_history.append({"sender": sender_name, "message": message})
	if chat_history.size() > 40:
		chat_history.pop_front()
	chat_message_received.emit(sender_name, message)


@rpc("any_peer", "call_remote", "unreliable")
func rpc_ping(sent_msec: int) -> void:
	if is_host:
		var sender_id: int = multiplayer.get_remote_sender_id()
		rpc_id(sender_id, "rpc_pong", sent_msec)


@rpc("authority", "call_remote", "unreliable")
func rpc_pong(sent_msec: int) -> void:
	ping_ms = maxi(1, Time.get_ticks_msec() - sent_msec)
	ping_updated.emit(ping_ms)


@rpc("any_peer", "call_remote", "reliable")
func rpc_request_pause(paused: bool, who: String) -> void:
	if is_host:
		rpc("rpc_set_match_paused", paused, who)


@rpc("authority", "call_local", "reliable")
func rpc_set_match_paused(paused: bool, who: String) -> void:
	is_match_paused = paused
	get_tree().paused = paused
	match_pause_changed.emit(paused, who)


@rpc("authority", "call_remote", "reliable")
func rpc_receive_reconnect_snapshot(full_state: Dictionary) -> void:
	full_state_reconnect_received.emit(full_state)


# ==============================================================================
# Callbacks Internos de Rede
# ==============================================================================

func _on_peer_connected(id: int) -> void:
	print("MultiplayerManager: Peer conectado com ID: ", id)
	if not is_host and _arena_id.is_empty() and _rtc_peer == null:
		rpc_id(1, "rpc_register_player", local_player_info)


func _on_peer_disconnected(id: int) -> void:
	print("MultiplayerManager: Peer desconectado com ID: ", id)
	if is_host and connected_players.has(id):
		var info: Dictionary = connected_players[id]
		var tok: String = String(info.get("token", ""))
		if not tok.is_empty():
			disconnected_slots[tok] = {
				"info": info,
				"expire_msec": Time.get_ticks_msec() + int(RECONNECT_GRACE_SECONDS * 1000.0),
			}
	connected_players.erase(id)
	player_disconnected.emit(id)
	lobby_updated.emit(connected_players)


func _on_connected_to_server() -> void:
	print("MultiplayerManager: Conectado com sucesso ao Host!")
	_connection_established = true
	_connection_elapsed = 0.0
	if _arena_id.is_empty():
		connection_succeeded.emit()
	rpc_id(1, "rpc_register_player", local_player_info)


func _on_connection_failed() -> void:
	push_error("MultiplayerManager: Falha ao conectar ao servidor.")
	cleanup_network()
	connection_failed.emit()


func _on_server_disconnected() -> void:
	print("MultiplayerManager: Servidor foi fechado ou desconectado.")
	cleanup_network()
	server_disconnected.emit()


# ==============================================================================
# Descoberta LAN UDP & Utilitarios de Sala
# ==============================================================================

func _generate_room_code() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return "OLYM-%04d" % rng.randi_range(1000, 9999)


func _generate_session_token() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return "%08x%08x" % [rng.randi(), Time.get_ticks_msec()]


func _setup_lan_broadcast() -> void:
	if _udp_broadcast_peer != null:
		_udp_broadcast_peer.close()
	_udp_broadcast_peer = PacketPeerUDP.new()
	_udp_broadcast_peer.set_broadcast_enabled(true)


func _send_lan_broadcast() -> void:
	if _udp_broadcast_peer == null:
		return
	var packet_data: Dictionary = {
		"game": "aom_olympus",
		"version": PROTOCOL_VERSION,
		"room_code": room_code,
		"host_name": local_player_info.get("name", "Host"),
		"room_name": match_config.get("room_name", local_player_info.get("name", "Host")),
		"pantheon": local_player_info.get("pantheon", "greek"),
		"map_preset": match_config.get("map_preset", "acropolis"),
		"game_mode": match_config.get("game_mode", "conquest"),
		"map_size": match_config.get("map_size", "standard"),
		"visibility": match_config.get("visibility", "normal"),
		"port": active_port,
		"players": connected_players.size(),
		"max": MAX_PLAYERS,
	}
	var msg: String = JSON.stringify(packet_data)
	_udp_broadcast_peer.set_dest_address("255.255.255.255", BROADCAST_PORT)
	_udp_broadcast_peer.put_packet(msg.to_utf8_buffer())


func _check_lan_broadcasts() -> void:
	if _udp_listen_peer == null or _udp_listen_peer.get_available_packet_count() == 0:
		return
	while _udp_listen_peer.get_available_packet_count() > 0:
		var pkt := _udp_listen_peer.get_packet()
		var sender_ip := _udp_listen_peer.get_packet_ip()
		var text := pkt.get_string_from_utf8()
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary and parsed.get("game", "") == "aom_olympus":
			parsed["ip"] = sender_ip
			lan_server_found.emit(parsed)


func _available_color(preferred: int) -> int:
	var used: Array[int] = []
	for player: Dictionary in connected_players.values():
		used.append(int(player.get("color_id", 0)))
	if not used.has(preferred):
		return preferred
	for index: int in range(PLAYER_COLORS.size()):
		if not used.has(index):
			return index
	return 0

func set_local_color(color_id: int) -> void:
	if not is_multiplayer_active:
		return
	if is_host:
		_apply_player_color(1, color_id)
	else:
		rpc_id(1, "rpc_set_player_color", color_id)

## Remove um participante da sala. A autoridade fica sempre no host.
func kick_player(peer_id: int, reason: String = "Removido pelo anfitrião.") -> bool:
	if not is_host or (_peer == null and _rtc_peer == null) or peer_id == 1 or not connected_players.has(peer_id):
		return false
	rpc_id(peer_id, "rpc_player_kicked", reason)
	if _peer != null:
		_peer.disconnect_peer(peer_id)
	else:
		_rtc_peer.remove_peer(peer_id)
	connected_players.erase(peer_id)
	player_disconnected.emit(peer_id)
	lobby_updated.emit(connected_players)
	rpc("rpc_sync_lobby", connected_players, match_config)
	return true

@rpc("any_peer", "call_remote", "reliable")
func rpc_set_player_color(color_id: int) -> void:
	if is_host:
		_apply_player_color(multiplayer.get_remote_sender_id(), color_id)

@rpc("authority", "call_remote", "reliable")
func rpc_player_kicked(reason: String) -> void:
	if GameState != null:
		GameState.notify(reason, true)
	cleanup_network()

func _apply_player_color(peer_id: int, color_id: int) -> void:
	if not connected_players.has(peer_id) or color_id < 0 or color_id >= PLAYER_COLORS.size():
		return
	for other: Variant in connected_players:
		if int(other) != peer_id and int(connected_players[other].get("color_id", 0)) == color_id:
			rpc("rpc_sync_lobby", connected_players, match_config)
			lobby_updated.emit(connected_players)
			return
	connected_players[peer_id]["color_id"] = color_id
	connected_players[peer_id]["ready"] = false
	if peer_id == 1:
		local_player_info = connected_players[peer_id].duplicate(true)
	rpc("rpc_sync_lobby", connected_players, match_config)
	lobby_updated.emit(connected_players)

func get_faction_color(faction: String) -> Color:
	for player: Dictionary in connected_players.values():
		if String(player.get("faction", "")) == faction:
			return PLAYER_COLORS[clampi(int(player.get("color_id", 0)), 0, PLAYER_COLORS.size() - 1)]
	return Color("38bdf8") if faction == "player" else Color("ef4444")

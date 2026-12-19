class_name SelectionController
extends Node
## Controlador tatil de selecao, combate, formacoes e mira de Poderes Divinos (Fase 4).
## Suporta toque simples, caixa de selecao (somente unidades aliadas), ordens de ataque,
## movimentacao em 5 formacoes, posicionamento de obras e conjuracao de Poderes Divinos no solo.

const TAP_MAX_MOVE_PX: float = 26.0
const DRAG_CMD_START_RADIUS_PX: float = 78.0
const DRAG_CMD_ACTIVATE_PX: float = 16.0
const EDGE_SCROLL_MARGIN_PX: float = 68.0
const MapEcology = preload("res://scripts/world/olympus_map_ecology.gd")
const BUILDING_LIMITS: Dictionary = {
	"house": 30,
	"tower": 40,
	"fortress": 10,
	"wonder": 1,
	"titan_gate": 1,
}

var camera_rig: TouchRTSCamera
var world: Node3D
var power_system: DivinePowerSystem

var _press_pos: Vector2 = Vector2.ZERO
var _is_tracking_tap: bool = false
var _is_box_dragging: bool = false
var _box_start: Vector2 = Vector2.ZERO
var _box_current: Vector2 = Vector2.ZERO

var _drag_cmd_armed: bool = false
var _is_drag_commanding: bool = false
var _drag_cmd_units: Array = []
var _drag_cmd_screen_pos: Vector2 = Vector2.ZERO
var _drag_cmd_intent: Dictionary = {}
var _drag_trail_time: float = 0.0
var _active_order_trails: Dictionary = {} # unit instance_id -> {"unit", "target_node", "target_pos", "color"}

var _overlay_layer: CanvasLayer
var _box_rect: ColorRect
var _drag_badge_panel: PanelContainer
var _drag_badge_label: Label
var _drag_badge_style: StyleBoxFlat
var _drag_trail_im: ImmediateMesh
var _drag_trail_inst: MeshInstance3D
var _persist_trail_im: ImmediateMesh
var _persist_trail_inst: MeshInstance3D
var _drag_target_ring: MeshInstance3D
var _drag_ring_mat: StandardMaterial3D
var _trail_mat_cache: StandardMaterial3D = null
var _build_ghost: MeshInstance3D
var _wall_drag_start: Vector3 = Vector3.INF
var _wall_preview_ghosts: Array[MeshInstance3D] = []
var _power_ring: MeshInstance3D
var _ghost_valid_mat: StandardMaterial3D
var _ghost_invalid_mat: StandardMaterial3D


func bind(p_world: Node3D, p_camera_rig: TouchRTSCamera, p_power_system: DivinePowerSystem = null) -> void:
	world = p_world
	camera_rig = p_camera_rig
	power_system = p_power_system


func _ready() -> void:
	_setup_box_overlay()
	_setup_drag_command_visuals()
	_setup_build_ghost()
	_setup_power_ring()
	GameState.build_mode_changed.connect(_on_build_mode_changed)
	GameState.power_target_mode_changed.connect(_on_power_target_mode_changed)


func _process(delta: float) -> void:
	_drag_trail_time += delta
	if _build_ghost != null and _build_ghost.visible:
		_build_ghost.rotation_degrees.y = GameState.pending_build_rotation_deg
	if _is_drag_commanding and camera_rig != null and camera_rig.camera != null:
		_process_drag_edge_scroll(delta)
		_update_drag_command_preview(_drag_cmd_screen_pos)
	_update_persistent_order_trails()


func _unhandled_input(event: InputEvent) -> void:
	if not GameState.match_started or not GameState.match_result.is_empty():
		return
	if camera_rig == null or camera_rig.camera == null:
		return

	if event is InputEventScreenTouch:
		if event.index != 0:
			_cancel_tracking()
			return
		if event.pressed:
			_on_pointer_down(event.position)
		else:
			_on_pointer_up(event.position)
		return

	if event is InputEventScreenDrag and event.index == 0:
		_on_pointer_drag(event.position)
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_on_pointer_down(event.position)
			else:
				_on_pointer_up(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			if not GameState.pending_power_id.is_empty():
				GameState.cancel_power_target_mode()
			elif not GameState.pending_build_kind.is_empty():
				GameState.cancel_build_mode()
			else:
				_issue_context_order(event.position)
	elif event is InputEventMouseMotion:
		if not GameState.pending_power_id.is_empty():
			_update_power_ring(event.position)
		elif not GameState.pending_build_kind.is_empty():
			_update_build_ghost(event.position)
		elif _is_box_dragging or _drag_cmd_armed or _is_drag_commanding:
			_on_pointer_drag(event.position)
		else:
			_update_mouse_hover_cursor(event.position)


func _on_pointer_down(screen_pos: Vector2) -> void:
	_press_pos = screen_pos
	_is_tracking_tap = true
	if not GameState.pending_power_id.is_empty():
		_update_power_ring(screen_pos)
		return
	if not GameState.pending_build_kind.is_empty():
		if GameState.pending_build_kind == "wall":
			var g_start: Variant = _project_to_ground(screen_pos)
			if g_start is Vector3:
				_wall_drag_start = Vector3(snappedf(g_start.x, 1.0), g_start.y, snappedf(g_start.z, 1.0))
			if camera_rig != null:
				camera_rig.drag_command_lock = true
		_update_build_ghost(screen_pos)
		return
	if GameState.box_select_mode:
		_is_box_dragging = true
		_box_start = screen_pos
		_box_current = screen_pos
		if camera_rig != null:
			camera_rig.drag_command_lock = true
		_update_box_rect()
		return
	var sel_u: Array = _get_selected_units()
	if not sel_u.is_empty() and _is_touch_near_selected_unit(screen_pos, sel_u):
		_drag_cmd_armed = true
		_drag_cmd_units = sel_u
		_drag_cmd_screen_pos = screen_pos
		if camera_rig != null:
			camera_rig.drag_command_lock = true


func _on_pointer_drag(screen_pos: Vector2) -> void:
	if not GameState.pending_power_id.is_empty():
		_update_power_ring(screen_pos)
		return
	if not GameState.pending_build_kind.is_empty():
		_update_build_ghost(screen_pos)
		return
	if _is_box_dragging:
		_box_current = screen_pos
		_update_box_rect()
		return
	if _drag_cmd_armed or _is_drag_commanding:
		_drag_cmd_screen_pos = screen_pos
		if not _is_drag_commanding and screen_pos.distance_to(_press_pos) >= DRAG_CMD_ACTIVATE_PX:
			_is_drag_commanding = true
			_is_tracking_tap = false
		if _is_drag_commanding:
			_update_drag_command_preview(screen_pos)
		return
	if _is_tracking_tap and screen_pos.distance_to(_press_pos) > TAP_MAX_MOVE_PX:
		_is_tracking_tap = false


func _on_pointer_up(screen_pos: Vector2) -> void:
	if not GameState.pending_power_id.is_empty():
		_confirm_power_cast(screen_pos)
		_cancel_tracking()
		return

	if not GameState.pending_build_kind.is_empty():
		if GameState.pending_build_kind == "wall" and _wall_drag_start != Vector3.INF:
			_confirm_build_placement(screen_pos)
			_cancel_tracking()
			return
		var gpos: Variant = _project_to_ground(screen_pos)
		if _build_ghost != null and _build_ghost.visible and _build_ghost.global_position != Vector3.ZERO and gpos is Vector3 and (gpos as Vector3).distance_to(_build_ghost.global_position) < 4.5:
			_confirm_build_placement(screen_pos)
		else:
			_update_build_ghost(screen_pos)
		_cancel_tracking()
		return

	if _is_box_dragging:
		_finish_box_select()
		_cancel_tracking()
		return

	if _is_drag_commanding:
		_execute_drag_command(screen_pos)
		_cancel_tracking()
		return

	if _is_tracking_tap and screen_pos.distance_to(_press_pos) <= TAP_MAX_MOVE_PX:
		_handle_single_tap(screen_pos)
	_cancel_tracking()


func _cancel_tracking() -> void:
	_is_tracking_tap = false
	_is_box_dragging = false
	_drag_cmd_armed = false
	_is_drag_commanding = false
	_drag_cmd_units.clear()
	_drag_cmd_intent.clear()
	if camera_rig != null:
		camera_rig.drag_command_lock = false
	if _box_rect != null:
		_box_rect.visible = false
	if _drag_badge_panel != null:
		_drag_badge_panel.visible = false
	if _drag_target_ring != null:
		_drag_target_ring.visible = false
	if _drag_trail_im != null:
		_drag_trail_im.clear_surfaces()


func _handle_single_tap(screen_pos: Vector2) -> void:
	var hit: Dictionary = _raycast_world(screen_pos, 1 | 2 | 4 | 8)
	var selected_units := _get_selected_units()
	var selected_villagers: Array = []

	var collider: Object = hit.get("collider") if not hit.is_empty() else null
	if collider == null:
		collider = _pick_nearest_entity_on_screen(screen_pos)

	if collider != null:
		if collider is Node3D:
			var touched: Node3D = collider as Node3D
			var settlement: Node3D = touched if touched.is_in_group("neutral_settlements") else touched.get_parent() as Node3D
			if settlement != null and settlement.is_in_group("neutral_settlements") and settlement.visible:
				selected_villagers = _get_selected_villagers()
				if not selected_villagers.is_empty():
					_try_build_tc_on_settlement(settlement, selected_villagers)
				else:
					GameState.set_selection([settlement])
					_spawn_ring_marker(settlement.global_position, Color("#d4af37"), Color("#f6e08b"), CursorManager.CursorType.BUILD)
				return
		if collider is UnitActor and not collider.is_dead() and collider.visible:
			if collider.faction == "enemy":
				if selected_units.size() > 0:
					_command_units_attack(selected_units, collider)
					return
				GameState.set_selection([collider])
				return
			GameState.set_selection([collider])
			return

		if collider is BuildingActor and collider.visible:
			if collider.faction == "enemy":
				if selected_units.size() > 0:
					_command_units_attack(selected_units, collider)
					return
				GameState.set_selection([collider])
				return
			selected_villagers = _get_selected_villagers()
			if not collider.is_constructed and selected_villagers.size() > 0:
				for v in selected_villagers:
					v.command_build(collider)
				_spawn_ring_marker(collider.global_position, Color("#3b82f6"), Color("#93c5fd"), CursorManager.CursorType.BUILD)
				AudioDirector.play_sfx_3d("voice_order", collider.global_position, GameState.active_pantheon)
				GameState.notify("Aldeoes enviados para concluir %s." % collider.get_display_name(), false)
				return
			if collider.building_kind == "farm" and collider.is_constructed and selected_villagers.size() > 0:
				var assigned: Array = []
				for v in selected_villagers:
					if v.command_farm(collider):
						assigned.append(v)
						break
				if not assigned.is_empty():
					_register_order_trails(assigned, collider, collider.global_position, Color("#eab308"))
					_spawn_ring_marker(collider.global_position, Color("#eab308"), Color("#fef08a"), CursorManager.CursorType.GATHER_FOOD)
					AudioDirector.play_sfx_3d("voice_order", collider.global_position, GameState.active_pantheon)
					GameState.notify("Aldeão enviado para cultivar Fazenda.", false)
					return
			if collider.building_kind == "temple" and collider.is_constructed and selected_villagers.size() > 0:
				for v in selected_villagers:
					v.command_pray(collider)
				_spawn_ring_marker(collider.global_position, Color("#eab308"), Color("#fef08a"), CursorManager.CursorType.BUILD)
				AudioDirector.play_sfx_3d("voice_order", collider.global_position, GameState.active_pantheon)
				GameState.notify("Aldeões adorando no Templo (+Favor).", false)
				return
			GameState.set_selection([collider])
			return

		if collider is ResourceNode:
			var r_tap := collider as ResourceNode
			var is_aquatic_tap: bool = r_tap.variant in ["fish", "whale"]
			var tap_gatherers: Array = _get_selected_fishing_ships() if is_aquatic_tap else _get_selected_villagers()
			if tap_gatherers.size() > 0:
				r_tap.flash_target()
				for v in tap_gatherers:
					v.command_gather(r_tap)
				var c_type: int = _cursor_for_resource(r_tap.resource_kind)
				var ring_c: Color = Color("#06b6d4") if is_aquatic_tap else Color("#eab308")
				_register_order_trails(tap_gatherers, r_tap, r_tap.global_position, ring_c)
				_spawn_ring_marker(r_tap.global_position, ring_c, Color("#fef08a"), c_type)
				AudioDirector.play_sfx_3d("voice_order", r_tap.global_position, GameState.active_pantheon)
				GameState.notify("Pescando %s." % r_tap.get_display_name() if is_aquatic_tap else "Coletando %s." % r_tap.get_display_name(), false)
				return
			GameState.set_selection([r_tap])
			return
	var ground_tap: Variant = _project_to_ground(screen_pos)
	if ground_tap is Vector3:
		var nearby_empty: Node3D = _find_neutral_settlement_near(ground_tap, 7.5)
		if nearby_empty != null:
			selected_villagers = _get_selected_villagers()
			if not selected_villagers.is_empty():
				_try_build_tc_on_settlement(nearby_empty, selected_villagers)
			else:
				GameState.set_selection([nearby_empty])
				_spawn_ring_marker(nearby_empty.global_position, Color("#d4af37"), Color("#f6e08b"), CursorManager.CursorType.BUILD)
			return

	if selected_units.size() > 0:
		var ground_pos: Variant = _project_to_ground(screen_pos)
		if ground_pos is Vector3:
			selected_villagers = _get_selected_villagers()
			var selected_fishers: Array = _get_selected_fishing_ships()
			# Ergonomia Mobile: se barcos de pesca estiverem selecionados e o toque estiver perto de peixes/baleias, pesca!
			if selected_fishers.size() > 0:
				var nearby_fish: ResourceNode = _find_resource_near(ground_pos, 7.0, true)
				if nearby_fish != null:
					nearby_fish.flash_target()
					for fs in selected_fishers:
						fs.command_gather(nearby_fish)
					_register_order_trails(selected_fishers, nearby_fish, nearby_fish.global_position, Color("#06b6d4"))
					_spawn_ring_marker(nearby_fish.global_position, Color("#06b6d4"), Color("#a5f3fc"), CursorManager.CursorType.GATHER_FOOD)
					AudioDirector.play_sfx_3d("voice_order", nearby_fish.global_position, GameState.active_pantheon)
					GameState.notify("Barco de Pesca enviado para %s!" % nearby_fish.get_display_name(), false)
					return
			# Ergonomia Mobile: se aldeões estiverem selecionados e o toque estiver próximo de um recurso, colhe o recurso!
			if selected_villagers.size() > 0:
				var nearby_settlement: Node3D = _find_neutral_settlement_near(ground_pos, 7.5)
				if nearby_settlement != null:
					_try_build_tc_on_settlement(nearby_settlement, selected_villagers)
					return
				var nearby_res: ResourceNode = _find_resource_near(ground_pos, 5.0, false)
				if nearby_res != null:
					nearby_res.flash_target()
					for v in selected_villagers:
						v.command_gather(nearby_res)
					var c_type: int = _cursor_for_resource(nearby_res.resource_kind)
					_register_order_trails(selected_villagers, nearby_res, nearby_res.global_position, Color("#eab308"))
					_spawn_ring_marker(nearby_res.global_position, Color("#eab308"), Color("#fef08a"), c_type)
					AudioDirector.play_sfx_3d("voice_order", nearby_res.global_position, GameState.active_pantheon)
					GameState.notify("Coletando %s." % nearby_res.get_display_name(), false)
					return

			_move_units_in_formation(selected_units, ground_pos)
			_register_order_trails(selected_units, null, ground_pos, Color("#e2c060"))
			_spawn_ring_marker(ground_pos, Color("#d4af37"), Color("#f6e08b"), CursorManager.CursorType.MOVE)
			AudioDirector.play_sfx_3d("voice_order", ground_pos, GameState.active_pantheon)
	else:
		var selected_herdables: Array = []
		for e in GameState.selected_entities:
			if is_instance_valid(e) and e is ResourceNode and (e as ResourceNode).is_herdable() and (e as ResourceNode).owner_faction == "player":
				selected_herdables.append(e)
		if selected_herdables.size() > 0:
			var ground_pos_h: Variant = _project_to_ground(screen_pos)
			if ground_pos_h is Vector3:
				for h in selected_herdables:
					(h as ResourceNode).command_move(ground_pos_h)
				_spawn_ring_marker(ground_pos_h, Color("#22c55e"), Color("#86efac"), CursorManager.CursorType.MOVE)
				AudioDirector.play_sfx_3d("voice_order", ground_pos_h, GameState.active_pantheon)
				return
		var selected_buildings: Array = []
		for e in GameState.selected_entities:
			if is_instance_valid(e) and e is BuildingActor and _is_selectable_ally(e):
				selected_buildings.append(e)
		if selected_buildings.size() > 0:
			var ground_pos: Variant = _project_to_ground(screen_pos)
			if ground_pos is Vector3:
				for sb in selected_buildings:
					(sb as BuildingActor).set_rally_point(ground_pos)
				_spawn_ring_marker(ground_pos, Color("#38bdf8"), Color("#bae6fd"), CursorManager.CursorType.MOVE)
				GameState.notify("Ponto de encontro definido.", false)
				return
		GameState.set_selection([])


func _issue_context_order(screen_pos: Vector2) -> void:
	var selected_units := _get_selected_units()
	if selected_units.is_empty():
		return
	var hit: Dictionary = _raycast_world(screen_pos, 1 | 2 | 4 | 8)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider is UnitActor and collider.faction == "enemy" and not collider.is_dead() and collider.visible:
			_command_units_attack(selected_units, collider)
			return
		if collider is BuildingActor and collider.faction == "enemy" and collider.visible:
			_command_units_attack(selected_units, collider)
			return
		if collider is UnitActor and _is_selectable_ally(collider) and collider.unit_kind == "transport_ship" and not collider.is_dead():
			var boarded: int = 0
			for u in selected_units:
				if u != collider and not u.is_naval_unit():
					if (collider as UnitActor).board_unit(u):
						boarded += 1
					else:
						u.command_move(collider.global_position)
			if boarded > 0:
				GameState.notify("%d unidade(s) embarcada(s) no Navio de Transporte." % boarded, false)
				_spawn_ring_marker(collider.global_position, Color("#38bdf8"), Color("#bae6fd"), CursorManager.CursorType.MOVE)
				return
		var villagers := _get_selected_villagers()
		if collider is ResourceNode:
			var r_node := collider as ResourceNode
			var gatherers: Array = []
			if r_node.variant in ["fish", "whale"]:
				for u in selected_units:
					if u.unit_kind == "fishing_ship":
						gatherers.append(u)
			else:
				gatherers = villagers
			if gatherers.size() > 0:
				collider.flash_target()
				for v in gatherers:
					v.command_gather(collider)
				var c_type: int = _cursor_for_resource(r_node.resource_kind)
				_spawn_ring_marker(collider.global_position, Color("#eab308"), Color("#fef08a"), c_type)
				return
		if collider is BuildingActor and _is_selectable_ally(collider):
			if not collider.is_constructed and villagers.size() > 0:
				for v in villagers:
					v.command_build(collider)
				_spawn_ring_marker(collider.global_position, Color("#3b82f6"), Color("#93c5fd"), CursorManager.CursorType.BUILD)
				return
			if collider.building_kind == "farm" and collider.is_constructed and villagers.size() > 0:
				for v in villagers:
					if v.command_farm(collider):
						_register_order_trails([v], collider, collider.global_position, Color("#eab308"))
						_spawn_ring_marker(collider.global_position, Color("#eab308"), Color("#fef08a"), CursorManager.CursorType.GATHER_FOOD)
						return
	var ground_pos: Variant = _project_to_ground(screen_pos)
	if ground_pos is Vector3:
		# Herói clicando perto de um Altar de Relíquia -> coleta a relíquia
		for altar in get_tree().get_nodes_in_group("relic_altars"):
			if is_instance_valid(altar) and altar is Node3D and (altar as Node3D).global_position.distance_to(ground_pos) <= 4.5:
				for u in selected_units:
					if u.is_hero_unit() and u.command_pickup_relic(altar as Node3D):
						_spawn_ring_marker((altar as Node3D).global_position, Color("#fbbf24"), Color("#fef08a"), CursorManager.CursorType.MOVE)
						GameState.notify("Herói enviado para recolher a Relíquia!", false)
						return
		# Navio de Transporte com unidades embarcadas clicando em costa caminhável -> desembarca
		if RmsBridge.is_walkable_land(ground_pos.x, ground_pos.z):
			for u in selected_units:
				if u.unit_kind == "transport_ship" and not u.garrisoned_units.is_empty():
					if u.global_position.distance_to(ground_pos) <= 14.0:
						var cnt: int = u.unload_all(ground_pos)
						if cnt > 0:
							GameState.notify("%d unidade(s) desembarcada(s) na costa!" % cnt, false)
							_spawn_ring_marker(ground_pos, Color("#22c55e"), Color("#86efac"), CursorManager.CursorType.MOVE)
							return
		var villagers := _get_selected_villagers()
		var nearby_res: ResourceNode = _find_resource_near(ground_pos, 5.0)
		if nearby_res != null:
			var gatherers_g: Array = []
			if nearby_res.variant in ["fish", "whale"]:
				for u in selected_units:
					if u.unit_kind == "fishing_ship":
						gatherers_g.append(u)
			else:
				gatherers_g = villagers
			if gatherers_g.size() > 0:
				nearby_res.flash_target()
				for v in gatherers_g:
					v.command_gather(nearby_res)
				var c_type: int = _cursor_for_resource(nearby_res.resource_kind)
				_spawn_ring_marker(nearby_res.global_position, Color("#eab308"), Color("#fef08a"), c_type)
				AudioDirector.play_sfx_3d("voice_order", nearby_res.global_position, GameState.active_pantheon)
				GameState.notify("Coletando %s." % nearby_res.get_display_name(), false)
				return

		_move_units_in_formation(selected_units, ground_pos)
		_spawn_ring_marker(ground_pos, Color("#d4af37"), Color("#f6e08b"), CursorManager.CursorType.MOVE)
		AudioDirector.play_sfx_3d("voice_order", ground_pos, GameState.active_pantheon)


func _unit_net_ids(units: Array) -> Array:
	var ids: Array = []
	for u in units:
		if u is UnitActor and (u as UnitActor).net_id > 0:
			ids.append((u as UnitActor).net_id)
	return ids


func _command_units_attack(units: Array, target: Node3D) -> void:
	if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active and ("net_id" in target) and int(target.net_id) > 0:
		MultiplayerManager.send_attack_command(_unit_net_ids(units), int(target.net_id))
	else:
		for u in units:
			u.command_attack(target)
	_register_order_trails(units, target, target.global_position, Color("#ef4444"))
	_spawn_ring_marker(target.global_position, Color("#ef4444"), Color("#fca5a5"), CursorManager.CursorType.ATTACK)
	AudioDirector.play_sfx_3d("voice_order", target.global_position, GameState.active_pantheon)
	var target_name: String = target.get_display_name() if target.has_method("get_display_name") else String(target.name)
	GameState.notify("Atacando %s!" % target_name, false)


func _clamp_to_walkable_terrain(pos: Vector3, reference_from: Vector3) -> Vector3:
	var p := pos
	# Se a posicao de destino estiver submersa em agua inacessivel, recua em direcao a referencia ou margem mais proxima
	if MapEcology.is_water(p.x, p.z):
		var dir := reference_from - pos
		dir.y = 0.0
		var dist := dir.length()
		if dist > 0.01:
			var step_dir := dir.normalized()
			for step_i in range(1, 24):
				var test_pos := pos + step_dir * (float(step_i) * 1.5)
				if not MapEcology.is_water(test_pos.x, test_pos.z):
					return test_pos
		# Busca radial pela margem de terra navegavel mais proxima (raios de 2m a 35m em 12 angulos)
		for r_step in range(2, 36, 2):
			for a_step in range(12):
				var ang: float = float(a_step) * (TAU / 12.0)
				var radial_pos := pos + Vector3(cos(ang), 0.0, sin(ang)) * float(r_step)
				if not MapEcology.is_water(radial_pos.x, radial_pos.z):
					return radial_pos
	return p


func _is_choke_point_near(pos: Vector3, reference_from: Vector3) -> bool:
	# Detecta se a rota ou o destino atravessa uma passagem estreita ladeada por agua ou desfiladeiro
	# Testa amostras perpendiculares a direcao de movimento
	var dir := pos - reference_from
	dir.y = 0.0
	if dir.length_squared() < 0.01:
		return false
	dir = dir.normalized()
	var perp := Vector3(-dir.z, 0.0, dir.x)
	var left_sample := pos + perp * 5.0
	var right_sample := pos - perp * 5.0
	if MapEcology.is_water(left_sample.x, left_sample.z) or MapEcology.is_water(right_sample.x, right_sample.z):
		return true
	# Testa tambem se o ponto central do caminho (meio da travessia) esta entre corpos de agua
	var mid := reference_from.lerp(pos, 0.5)
	var mid_l := mid + perp * 5.0
	var mid_r := mid - perp * 5.0
	if MapEcology.is_water(mid_l.x, mid_l.z) or MapEcology.is_water(mid_r.x, mid_r.z):
		return true
	return false


func _move_units_in_formation(units: Array, center: Vector3) -> void:
	if units.is_empty():
		return
	var centroid := Vector3.ZERO
	for u in units:
		centroid += u.global_position
	centroid /= float(units.size())

	var all_naval: bool = true
	for u in units:
		if not (u is UnitActor and (u as UnitActor).is_naval_unit()):
			all_naval = false
			break
	var valid_center: Vector3 = center if all_naval else _clamp_to_walkable_terrain(center, centroid)
	if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active:
		MultiplayerManager.send_move_command(_unit_net_ids(units), valid_center, GameState.active_formation)
		return

	var facing_dir := Vector3(valid_center.x - centroid.x, 0.0, valid_center.z - centroid.z)
	if facing_dir.length_squared() < 0.01:
		facing_dir = Vector3(0.0, 0.0, -1.0)

	var ordered: Array = units.duplicate()
	ordered.sort_custom(func(a: UnitActor, b: UnitActor) -> bool:
		return _formation_rank_weight(a.role) < _formation_rank_weight(b.role)
	)

	# Afunilamento inteligente de marcha: se o destino ou a rota passar por vau, ponte ou gargalo estreito,
	# e houver mais de 3 unidades, adota automaticamente a formacao de Coluna para evitar engarrafamento e travamento
	var chosen_formation := GameState.active_formation
	if ordered.size() >= 3 and _is_choke_point_near(valid_center, centroid):
		chosen_formation = "column"

	var offsets: Array[Vector3] = CombatResolver.compute_formation_offsets(
		chosen_formation,
		ordered.size(),
		facing_dir
	)
	var arena_limit: float = GameState.get_active_arena_size() * 0.48
	for i in range(ordered.size()):
		var off: Vector3 = offsets[i] if i < offsets.size() else Vector3.ZERO
		var raw_dest := Vector3(
			clampf(valid_center.x + off.x, -arena_limit, arena_limit),
			0.0,
			clampf(valid_center.z + off.z, -arena_limit, arena_limit)
		)
		var dest: Vector3 = raw_dest if ordered[i].is_naval_unit() else _clamp_to_walkable_terrain(raw_dest, valid_center)
		ordered[i].set_formation(chosen_formation)
		ordered[i].command_move(dest)


func _formation_rank_weight(unit_role: String) -> int:
	match unit_role:
		"infantry":
			return 0
		"hero":
			return 1
		"myth":
			return 2
		"cavalry":
			return 3
		"archer":
			return 4
		"siege":
			return 5
		_:
			return 6


var _last_tap_unit: UnitActor = null
var _last_tap_ms: int = 0


func _finish_box_select() -> void:
	if camera_rig != null:
		camera_rig.drag_command_lock = false
	var rect := Rect2(_box_start, _box_current - _box_start).abs()
	if rect.size.length() < 14.0:
		_handle_single_tap(_box_current)
		var now_ms: int = Time.get_ticks_msec()
		if GameState.selected_entities.size() == 1 and GameState.selected_entities[0] is UnitActor:
			var tapped: UnitActor = GameState.selected_entities[0] as UnitActor
			if tapped.faction == "player" and not tapped.is_dead():
				if _last_tap_unit == tapped and (now_ms - _last_tap_ms) <= 420:
					var is_vil: bool = tapped.unit_kind == "villager"
					var nearby: Array = []
					for node in get_tree().get_nodes_in_group("units"):
						if node is UnitActor and node.faction == "player" and not node.is_dead():
							if node.global_position.distance_to(tapped.global_position) <= 22.0:
								if (is_vil and node.unit_kind == "villager") or (not is_vil and node.unit_kind != "villager" and not node.is_naval_unit()):
									nearby.append(node)
					if not nearby.is_empty():
						GameState.set_selection(nearby)
					_last_tap_unit = null
					return
				_last_tap_unit = tapped
				_last_tap_ms = now_ms
				return
		_last_tap_unit = null
		return
	var found: Array = []
	for node in get_tree().get_nodes_in_group("units"):
		if node is UnitActor and node.faction == "player" and not node.is_dead():
			if camera_rig.camera.is_position_behind(node.global_position):
				continue
			var sp: Vector2 = camera_rig.camera.unproject_position(node.global_position + Vector3(0.0, 0.8, 0.0))
			if rect.has_point(sp):
				found.append(node)
	GameState.set_selection(found)
	GameState.box_select_mode = false


func _on_power_target_mode_changed(power_id: String) -> void:
	if _power_ring == null:
		return
	if power_id.is_empty():
		_power_ring.visible = false
		CursorManager.reset_cursor()
		return
	CursorManager.set_cursor(CursorManager.CursorType.DIVINE_POWER)
	var spec: Dictionary = DivinePowerCatalog.get_power(power_id)
	var radius: float = maxf(2.5, float(spec["radius"]))
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.35
	torus.outer_radius = radius
	_power_ring.mesh = torus
	var mat := StandardMaterial3D.new()
	var col: Color = spec["color"]
	mat.albedo_color = Color(col.r, col.g, col.b, 0.72)
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_power_ring.material_override = mat
	_power_ring.visible = true


func _update_power_ring(screen_pos: Vector2) -> void:
	if _power_ring == null or not _power_ring.visible:
		return
	var ground_pos: Variant = _project_to_ground(screen_pos)
	if ground_pos is Vector3:
		_power_ring.global_position = Vector3(
			clampf(ground_pos.x, -44.0, 44.0),
			0.18,
			clampf(ground_pos.z, -44.0, 44.0)
		)


func _confirm_power_cast(screen_pos: Vector2) -> void:
	var pid: String = GameState.pending_power_id
	var ground_pos: Variant = _project_to_ground(screen_pos)
	if not (ground_pos is Vector3) or power_system == null:
		GameState.cancel_power_target_mode()
		CursorManager.reset_cursor()
		return
	var pos := Vector3(clampf(ground_pos.x, -44.0, 44.0), 0.0, clampf(ground_pos.z, -44.0, 44.0))
	power_system.cast_power(pid, pos)
	CursorManager.spawn_tactical_ping(world, pos, CursorManager.CursorType.DIVINE_POWER, Color("#8b5cf6"), Color("#c4b5fd"))
	CursorManager.reset_cursor()


func _on_build_mode_changed(kind: String) -> void:
	if _build_ghost == null:
		return
	if kind.is_empty():
		_build_ghost.visible = false
		CursorManager.reset_cursor()
		return
	CursorManager.set_cursor(CursorManager.CursorType.BUILD)
	var spec: Dictionary = PantheonCatalog.get_building_spec(kind)
	var fp: float = float(spec["footprint"])
	var mesh := BoxMesh.new()
	mesh.size = Vector3(fp * 1.45, 2.0, fp * 1.45)
	_build_ghost.mesh = mesh
	_build_ghost.rotation_degrees.y = GameState.pending_build_rotation_deg
	_build_ghost.visible = true


func _update_build_ghost(screen_pos: Vector2) -> void:
	if _build_ghost == null:
		return
	_build_ghost.visible = true
	var ground_pos: Variant = _project_to_ground(screen_pos)
	if not (ground_pos is Vector3):
		return
	# Usa a altura real do relevo (plateaus elevados na Acropolis, etc.)
	var snapped := Vector3(snappedf(ground_pos.x, 1.0), ground_pos.y, snappedf(ground_pos.z, 1.0))
	if GameState.pending_build_kind == "town_center":
		var snap_s: Node3D = _find_neutral_settlement_near(snapped, 14.0)
		if snap_s != null:
			snapped = snap_s.global_position
	_build_ghost.global_position = snapped
	_build_ghost.rotation_degrees.y = GameState.pending_build_rotation_deg
	var valid: bool = _can_place_at(Vector3(snapped.x, snapped.y, snapped.z), GameState.pending_build_kind)
	_build_ghost.material_override = _ghost_valid_mat if valid else _ghost_invalid_mat
	if GameState.pending_build_kind == "wall" and _wall_drag_start != Vector3.INF:
		_update_wall_preview(snapped)
	else:
		_clear_wall_preview()


func _clear_wall_preview() -> void:
	for g in _wall_preview_ghosts:
		if is_instance_valid(g):
			g.queue_free()
	_wall_preview_ghosts.clear()


func _update_wall_preview(end_pos: Vector3) -> void:
	_clear_wall_preview()
	var line_vec: Vector3 = end_pos - _wall_drag_start
	line_vec.y = 0.0
	var line_len: float = line_vec.length()
	if line_len < 3.0 or _build_ghost == null or _build_ghost.mesh == null:
		return
	var line_dir: Vector3 = line_vec / line_len
	var seg_step: float = 3.2
	var seg_count: int = clampi(int(floor(line_len / seg_step)) + 1, 1, 24)
	var seg_rot_deg: float = rad_to_deg(atan2(line_dir.x, line_dir.z)) + 90.0
	var parent_node: Node = _build_ghost.get_parent()
	if parent_node == null:
		return
	for s_i in range(seg_count):
		var seg_pos: Vector3 = _wall_drag_start + line_dir * (float(s_i) * seg_step)
		seg_pos.y = BiomeMapGenerator.get_height(seg_pos.x, seg_pos.z)
		var mi := MeshInstance3D.new()
		mi.mesh = _build_ghost.mesh
		mi.position = seg_pos
		mi.rotation_degrees.y = seg_rot_deg
		mi.material_override = _ghost_valid_mat if _can_place_at(seg_pos, "wall") else _ghost_invalid_mat
		parent_node.add_child(mi)
		_wall_preview_ghosts.append(mi)


func _confirm_build_placement(screen_pos: Vector2) -> void:
	var kind: String = GameState.pending_build_kind
	var ground_pos: Variant = _project_to_ground(screen_pos)
	if not (ground_pos is Vector3):
		return
	var pos := Vector3(snappedf(ground_pos.x, 1.0), ground_pos.y, snappedf(ground_pos.z, 1.0))
	var claimed_settlement: Node3D = null
	if kind == "town_center":
		claimed_settlement = _find_neutral_settlement_near(pos, 14.0)
		if claimed_settlement != null:
			pos = claimed_settlement.global_position
	if not _can_place_at(pos, kind):
		if GameState.is_nomad_attack_building_blocked(kind):
			GameState.notify("Nômade: construções de ataque ficam bloqueadas durante o cessar-fogo.", true)
		elif kind == "town_center":
			GameState.notify("Centro Urbano deve ser fundado sobre um Assentamento Neutro livre.", true)
		else:
			GameState.notify("Local obstruido ou fora do terreno jogavel.", true)
		return
	if BUILDING_LIMITS.has(kind):
		var max_lim: int = int(BUILDING_LIMITS[kind])
		var cur_count: int = 0
		for b in get_tree().get_nodes_in_group("buildings"):
			if b is BuildingActor and (b as BuildingActor).faction == "player" and (b as BuildingActor).building_kind == kind:
				cur_count += 1
		if cur_count >= max_lim:
			GameState.notify("Limite atingido para esta construcao (%d/%d)." % [cur_count, max_lim], true)
			return
	var cost_dict: Dictionary = PantheonCatalog.get_building_cost(GameState.active_pantheon, kind)
	if kind == "wall" and _wall_drag_start != Vector3.INF and _wall_drag_start.distance_to(pos) >= 3.0:
		var line_vec: Vector3 = pos - _wall_drag_start
		line_vec.y = 0.0
		var line_len: float = line_vec.length()
		var line_dir: Vector3 = line_vec / line_len
		var seg_step: float = 3.2
		var seg_count: int = clampi(int(floor(line_len / seg_step)) + 1, 1, 24)
		var seg_rot_deg: float = rad_to_deg(atan2(line_dir.x, line_dir.z)) + 90.0
		var builders_w := _get_selected_villagers()
		if builders_w.is_empty():
			var idle_w := _find_any_villager()
			if idle_w != null:
				builders_w.append(idle_w)
		var placed_any: bool = false
		for s_i in range(seg_count):
			var seg_pos: Vector3 = _wall_drag_start + line_dir * (float(s_i) * seg_step)
			seg_pos.y = BiomeMapGenerator.get_height(seg_pos.x, seg_pos.z)
			if not _can_place_at(seg_pos, "wall"):
				continue
			if not GameState.spend_resources(cost_dict):
				break
			var prev_rot: float = GameState.pending_build_rotation_deg
			GameState.pending_build_rotation_deg = seg_rot_deg
			var wb: BuildingActor = world.spawn_building("wall", seg_pos, false, "player", GameState.active_pantheon)
			GameState.pending_build_rotation_deg = prev_rot
			if wb != null:
				wb.rotation_degrees.y = seg_rot_deg
				if not placed_any:
					for u in builders_w:
						u.command_build(wb)
				placed_any = true
		_wall_drag_start = Vector3.INF
		_clear_wall_preview()
		if camera_rig != null:
			camera_rig.drag_command_lock = false
		GameState.cancel_build_mode()
		CursorManager.reset_cursor()
		return
	_wall_drag_start = Vector3.INF
	_clear_wall_preview()
	if camera_rig != null:
		camera_rig.drag_command_lock = false
	if not GameState.spend_resources(cost_dict):
		GameState.cancel_build_mode()
		CursorManager.reset_cursor()
		return
	if world != null and world.has_method("spawn_building"):
		var builders := _get_selected_villagers()
		if builders.is_empty():
			var idle := _find_any_villager()
			if idle != null:
				builders.append(idle)
		if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active:
			MultiplayerManager.send_build_command(_unit_net_ids(builders), kind, pos, MultiplayerManager.get_local_faction(), GameState.active_pantheon)
		else:
			var building: BuildingActor = world.spawn_building(kind, pos, false, "player", GameState.active_pantheon)
			if building != null and (kind != "dock" or absf(GameState.pending_build_rotation_deg) > 0.1):
				building.rotation_degrees.y = GameState.pending_build_rotation_deg
			for v in builders:
				v.command_build(building)
			GameState.set_selection([building])
		if kind == "town_center" and claimed_settlement != null and OlympusProfileManager != null:
			OlympusProfileManager.record_settlement_founded()
		CursorManager.spawn_tactical_ping(world, pos, CursorManager.CursorType.BUILD, Color("#3b82f6"), Color("#93c5fd"))
	GameState.cancel_build_mode()
	CursorManager.reset_cursor()


func _find_neutral_settlement_near(pos: Vector3, max_radius: float) -> Node3D:
	var best: Node3D = null
	var best_d: float = max_radius
	for node in get_tree().get_nodes_in_group("neutral_settlements"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		var s_node: Node3D = node as Node3D
		var d: float = Vector2(s_node.global_position.x - pos.x, s_node.global_position.z - pos.z).length()
		if d < best_d:
			var occupied: bool = false
			for b in get_tree().get_nodes_in_group("buildings"):
				if b is BuildingActor and (b as BuildingActor).building_kind == "town_center":
					if (b as BuildingActor).global_position.distance_to(s_node.global_position) < 10.0:
						occupied = true
						break
			if not occupied:
				best_d = d
				best = s_node
	return best


func _try_build_tc_on_settlement(settlement: Node3D, villagers: Array) -> void:
	if GameState.is_nomad_attack_building_blocked("town_center"):
		GameState.notify("Nômade: construções de ataque ficam bloqueadas durante o cessar-fogo.", true)
		return
	if bool(RmsBridge.get_active_map_rules().get("is_sudden_death", false)):
		GameState.notify("Morte Súbita: não é permitido construir novos Centros da Cidade!", true)
		return
	var cost_dict: Dictionary = PantheonCatalog.get_building_cost(GameState.active_pantheon, "town_center")
	if not GameState.spend_resources(cost_dict):
		return
	if world != null and world.has_method("spawn_building"):
		var pos: Vector3 = settlement.global_position
		if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active:
			MultiplayerManager.send_build_command(_unit_net_ids(villagers), "town_center", pos, MultiplayerManager.get_local_faction(), GameState.active_pantheon)
		else:
			var building: BuildingActor = world.spawn_building("town_center", pos, false, "player", GameState.active_pantheon)
			for v in villagers:
				v.command_build(building)
		if OlympusProfileManager != null:
			OlympusProfileManager.record_settlement_founded()
		_spawn_ring_marker(pos, Color("#3b82f6"), Color("#93c5fd"), CursorManager.CursorType.BUILD)
		AudioDirector.play_sfx_3d("voice_order", pos, GameState.active_pantheon)
		GameState.notify("Aldeoes fundando novo Centro Urbano no Assentamento!", false)


func _can_place_at(pos: Vector3, kind: String) -> bool:
	var half_limit: float = GameState.get_active_arena_size() * 0.47
	if absf(pos.x) > half_limit or absf(pos.z) > half_limit:
		return false
	if kind == "town_center":
		if bool(RmsBridge.get_active_map_rules().get("is_sudden_death", false)):
			return false
		if _find_neutral_settlement_near(pos, 8.5) == null:
			return false
	if kind == "dock":
		if RmsBridge._pass_grid_w > 0 and not RmsBridge.is_coastal_buildable(pos.x, pos.z):
			return false
	else:
		if RmsBridge._pass_grid_w > 0 and not RmsBridge.is_buildable_at(pos.x, pos.z):
			return false
	var spec: Dictionary = PantheonCatalog.get_building_spec(kind)
	if GameState.is_nomad_attack_building_blocked(kind):
		return false
	var fp_new: float = float(spec.get("footprint", 2.2))
	var preset: Dictionary = OlympusRandomMapPresets.get_preset(GameState.active_random_map_preset)
	var no_build_ratio: float = float(preset.get("no_build_center_ratio", 0.0))
	if no_build_ratio > 0.0:
		var no_build_r: float = GameState.get_active_arena_size() * no_build_ratio + fp_new
		if Vector2(pos.x, pos.z).length() < no_build_r:
			return false
	for b in get_tree().get_nodes_in_group("buildings"):
		if b is BuildingActor:
			var fp_other: float = float(PantheonCatalog.get_building_spec(b.building_kind).get("footprint", 2.2))
			var min_dist: float = fp_new + fp_other + 0.4
			if kind == "wall" and b.building_kind == "wall":
				min_dist = 2.6
			if kind == "town_center" and b.building_kind == "town_center":
				min_dist = maxf(min_dist, 24.0)
			if b.global_position.distance_to(pos) < min_dist:
				return false
	for r in get_tree().get_nodes_in_group("resources"):
		if r is ResourceNode and not r.is_depleted():
			var d_xz := Vector2(r.global_position.x - pos.x, r.global_position.z - pos.z).length()
			if d_xz < fp_new * 1.15 + 1.8:
				return false
	return true


func _raycast_world(screen_pos: Vector2, mask: int) -> Dictionary:
	var origin: Vector3 = camera_rig.camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera_rig.camera.project_ray_normal(screen_pos)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 240.0, mask)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return camera_rig.get_world_3d().direct_space_state.intersect_ray(query)


func _project_to_ground(screen_pos: Vector2) -> Variant:
	var origin: Vector3 = camera_rig.camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera_rig.camera.project_ray_normal(screen_pos)
	# Intersecta o plano y=0 e refina iterando com a altura real do relevo.
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(origin, dir)
	if hit == null:
		return null
	var p: Vector3 = hit
	var sea_lvl: float = AomOfficialTables.get_active_sea_level()
	for _i in range(4):
		var h: float = BiomeMapGenerator.get_height(p.x, p.z)
		if RmsBridge._pass_grid_w > 0 and RmsBridge.is_water_at(p.x, p.z):
			h = maxf(h, sea_lvl)
		var refined: Variant = Plane(Vector3.UP, h).intersects_ray(origin, dir)
		if refined == null:
			break
		p = refined
	return p


func _pick_nearest_entity_on_screen(screen_pos: Vector2) -> Object:
	if camera_rig == null or camera_rig.camera == null:
		return null
	var cam: Camera3D = camera_rig.camera
	var best_unit: Object = null
	var best_unit_dist: float = 48.0
	for u in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(u) or not (u is UnitActor):
			continue
		var ua := u as UnitActor
		if ua.is_dead() or not ua.visible:
			continue
		var wpos: Vector3 = ua.global_position + Vector3(0.0, 0.9, 0.0)
		if cam.is_position_behind(wpos):
			continue
		var spos: Vector2 = cam.unproject_position(wpos)
		var d: float = spos.distance_to(screen_pos)
		if d < best_unit_dist:
			best_unit_dist = d
			best_unit = ua
	if best_unit != null:
		return best_unit

	var best_bldg: Object = null
	var best_bldg_dist: float = 64.0
	for b in get_tree().get_nodes_in_group("buildings"):
		if not is_instance_valid(b) or not (b is BuildingActor):
			continue
		var ba := b as BuildingActor
		if not ba.visible:
			continue
		var wpos: Vector3 = ba.global_position + Vector3(0.0, 1.4, 0.0)
		if cam.is_position_behind(wpos):
			continue
		var spos: Vector2 = cam.unproject_position(wpos)
		var d: float = spos.distance_to(screen_pos)
		if d < best_bldg_dist:
			best_bldg_dist = d
			best_bldg = ba
	return best_bldg


func _get_selected_units() -> Array:
	var out: Array = []
	for e in GameState.selected_entities:
		if is_instance_valid(e) and e is UnitActor and _is_selectable_ally(e) and not e.is_dead():
			out.append(e)
	return out


func _is_selectable_ally(entity: Node) -> bool:
	if entity == null:
		return false
	if entity.faction == "player":
		return true
	return GameState.can_control_ally(int(entity.get_meta("team_id", -1)))


func _get_selected_villagers() -> Array:
	var out: Array = []
	for u in _get_selected_units():
		if u.unit_kind == "villager":
			out.append(u)
	return out


func _get_selected_fishing_ships() -> Array:
	var out: Array = []
	for u in _get_selected_units():
		if u.unit_kind == "fishing_ship":
			out.append(u)
	return out


func _find_any_villager() -> UnitActor:
	for node in get_tree().get_nodes_in_group("villagers"):
		if node is UnitActor and node.faction == "player" and not node.is_dead():
			return node
	return null


func _spawn_ring_marker(
	pos: Vector3,
	base_col: Color,
	emit_col: Color,
	cursor_type: int = CursorManager.CursorType.MOVE
) -> void:
	if world == null:
		return
	CursorManager.spawn_tactical_ping(world, pos, cursor_type, base_col, emit_col)


func _setup_box_overlay() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 5
	add_child(_overlay_layer)

	_box_rect = ColorRect.new()
	_box_rect.color = Color(0.22, 0.74, 0.97, 0.22)
	_box_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box_rect.visible = false
	_overlay_layer.add_child(_box_rect)


func _update_box_rect() -> void:
	if _box_rect == null:
		return
	var rect := Rect2(_box_start, _box_current - _box_start).abs()
	_box_rect.position = rect.position
	_box_rect.size = rect.size
	_box_rect.visible = true


func _setup_build_ghost() -> void:
	_ghost_valid_mat = StandardMaterial3D.new()
	_ghost_valid_mat.albedo_color = Color(0.13, 0.77, 0.37, 0.45)
	_ghost_valid_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_valid_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ghost_valid_mat.emission_enabled = true
	_ghost_valid_mat.emission = Color(0.13, 0.77, 0.37, 1.0)
	_ghost_valid_mat.emission_energy_multiplier = 0.6

	_ghost_invalid_mat = StandardMaterial3D.new()
	_ghost_invalid_mat.albedo_color = Color(0.94, 0.27, 0.27, 0.5)
	_ghost_invalid_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_invalid_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ghost_invalid_mat.emission_enabled = true
	_ghost_invalid_mat.emission = Color(0.94, 0.27, 0.27, 1.0)
	_ghost_invalid_mat.emission_energy_multiplier = 0.6

	_build_ghost = MeshInstance3D.new()
	_build_ghost.visible = false
	add_child(_build_ghost)


func _setup_power_ring() -> void:
	_power_ring = MeshInstance3D.new()
	_power_ring.visible = false
	add_child(_power_ring)


func _find_resource_near(pos: Vector3, max_dist: float, aquatic_only: Variant = null) -> ResourceNode:
	var best: ResourceNode = null
	var best_dist: float = max_dist
	for r in get_tree().get_nodes_in_group("resources"):
		if r is ResourceNode and not (r as ResourceNode).is_depleted():
			var res_node := r as ResourceNode
			var is_aq: bool = res_node.variant in ["fish", "whale"]
			if aquatic_only is bool:
				if bool(aquatic_only) and not is_aq:
					continue
				if not bool(aquatic_only) and is_aq:
					continue
			var d: float = Vector2(res_node.global_position.x - pos.x, res_node.global_position.z - pos.z).length()
			if d < best_dist:
				best_dist = d
				best = res_node
	return best


func _cursor_for_resource(kind: String) -> int:
	match kind:
		"food":
			return CursorManager.CursorType.GATHER_FOOD
		"wood":
			return CursorManager.CursorType.GATHER_WOOD
		"gold":
			return CursorManager.CursorType.GATHER_GOLD
		"favor":
			return CursorManager.CursorType.GATHER_FAVOR
		_:
			return CursorManager.CursorType.GATHER_GENERIC


func _update_mouse_hover_cursor(screen_pos: Vector2) -> void:
	if not GameState.pending_power_id.is_empty():
		CursorManager.set_cursor(CursorManager.CursorType.DIVINE_POWER)
		return
	if not GameState.pending_build_kind.is_empty():
		CursorManager.set_cursor(CursorManager.CursorType.BUILD)
		return

	var selected_units := _get_selected_units()
	if selected_units.is_empty():
		CursorManager.reset_cursor()
		return

	var hit: Dictionary = _raycast_world(screen_pos, 1 | 2 | 4)
	if hit.is_empty():
		CursorManager.set_cursor(CursorManager.CursorType.MOVE)
		return

	var collider: Object = hit.get("collider")
	if collider is UnitActor and not collider.is_dead() and collider.visible:
		if collider.faction == "enemy":
			CursorManager.set_cursor(CursorManager.CursorType.ATTACK)
			return
		else:
			CursorManager.set_cursor(CursorManager.CursorType.POINTER)
			return

	if collider is BuildingActor and collider.visible:
		if collider.faction == "enemy":
			CursorManager.set_cursor(CursorManager.CursorType.ATTACK)
			return
		elif collider.faction == "player":
			var villagers := _get_selected_villagers()
			if not collider.is_constructed and villagers.size() > 0:
				CursorManager.set_cursor(CursorManager.CursorType.BUILD)
				return
			CursorManager.set_cursor(CursorManager.CursorType.POINTER)
			return

	if collider is ResourceNode and not (collider as ResourceNode).is_depleted():
		var villagers := _get_selected_villagers()
		if villagers.size() > 0:
			CursorManager.set_cursor(_cursor_for_resource((collider as ResourceNode).resource_kind))
			return

	CursorManager.set_cursor(CursorManager.CursorType.MOVE)


# ==============================================================================
# Gesto Tátil: Arrastar-a-partir-da-Unidade + Rastro 3D Luminoso + Badge Dinâmico
# ==============================================================================

func _setup_drag_command_visuals() -> void:
	# 1. Malha 3D reutilizável para o rastro ativo durante o arrasto
	_drag_trail_im = ImmediateMesh.new()
	_drag_trail_inst = MeshInstance3D.new()
	_drag_trail_inst.name = "DragCommandTrail3D"
	_drag_trail_inst.mesh = _drag_trail_im
	_drag_trail_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_drag_trail_inst)

	# 2. Malha 3D reutilizável para trilhas suaves persistentes das unidades selecionadas
	_persist_trail_im = ImmediateMesh.new()
	_persist_trail_inst = MeshInstance3D.new()
	_persist_trail_inst.name = "PersistentOrderTrails3D"
	_persist_trail_inst.mesh = _persist_trail_im
	_persist_trail_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_persist_trail_inst)

	# 3. Anel 3D magnético no alvo travado pelo dedo
	_drag_ring_mat = StandardMaterial3D.new()
	_drag_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_drag_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_drag_ring_mat.albedo_color = Color(0.95, 0.80, 0.30, 0.90)
	_drag_ring_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var torus := TorusMesh.new()
	torus.inner_radius = 1.15
	torus.outer_radius = 1.50
	_drag_target_ring = MeshInstance3D.new()
	_drag_target_ring.name = "DragTargetRing3D"
	_drag_target_ring.mesh = torus
	_drag_target_ring.material_override = _drag_ring_mat
	_drag_target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drag_target_ring.visible = false
	add_child(_drag_target_ring)

	# 4. Badge flutuante acima do dedo indicando a ação detectada (mouse_filter = IGNORE)
	if _overlay_layer != null:
		_drag_badge_panel = PanelContainer.new()
		_drag_badge_panel.name = "DragActionBadge"
		_drag_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drag_badge_panel.visible = false
		_drag_badge_style = StyleBoxFlat.new()
		_drag_badge_style.bg_color = Color(0.06, 0.09, 0.15, 0.90)
		_drag_badge_style.border_color = Color(0.92, 0.76, 0.32, 0.95)
		_drag_badge_style.set_border_width_all(2)
		_drag_badge_style.set_corner_radius_all(12)
		_drag_badge_style.content_margin_left = 12
		_drag_badge_style.content_margin_right = 12
		_drag_badge_style.content_margin_top = 5
		_drag_badge_style.content_margin_bottom = 5
		_drag_badge_panel.add_theme_stylebox_override("panel", _drag_badge_style)

		_drag_badge_label = Label.new()
		_drag_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_drag_badge_label.add_theme_font_size_override("font_size", 15)
		_drag_badge_label.add_theme_color_override("font_color", Color("#fef3c7"))
		_drag_badge_panel.add_child(_drag_badge_label)
		_overlay_layer.add_child(_drag_badge_panel)


func _make_trail_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat


func _get_trail_material() -> StandardMaterial3D:
	if _trail_mat_cache == null:
		_trail_mat_cache = _make_trail_material()
	return _trail_mat_cache


func _is_touch_near_selected_unit(screen_pos: Vector2, units: Array) -> bool:
	if camera_rig == null or camera_rig.camera == null:
		return false
	var cam: Camera3D = camera_rig.camera
	for u in units:
		if not is_instance_valid(u) or not (u is UnitActor):
			continue
		var ua := u as UnitActor
		var wpos: Vector3 = ua.global_position + Vector3(0.0, 0.9, 0.0)
		if cam.is_position_behind(wpos):
			continue
		if cam.unproject_position(wpos).distance_to(screen_pos) <= DRAG_CMD_START_RADIUS_PX:
			return true
	return false


func _process_drag_edge_scroll(delta: float) -> void:
	if camera_rig == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var dir := Vector2.ZERO
	if _drag_cmd_screen_pos.x < EDGE_SCROLL_MARGIN_PX:
		dir.x = -((EDGE_SCROLL_MARGIN_PX - _drag_cmd_screen_pos.x) / EDGE_SCROLL_MARGIN_PX)
	elif _drag_cmd_screen_pos.x > vp_size.x - EDGE_SCROLL_MARGIN_PX:
		dir.x = (_drag_cmd_screen_pos.x - (vp_size.x - EDGE_SCROLL_MARGIN_PX)) / EDGE_SCROLL_MARGIN_PX
	if _drag_cmd_screen_pos.y < EDGE_SCROLL_MARGIN_PX:
		dir.y = -((EDGE_SCROLL_MARGIN_PX - _drag_cmd_screen_pos.y) / EDGE_SCROLL_MARGIN_PX)
	elif _drag_cmd_screen_pos.y > vp_size.y - EDGE_SCROLL_MARGIN_PX:
		dir.y = (_drag_cmd_screen_pos.y - (vp_size.y - EDGE_SCROLL_MARGIN_PX)) / EDGE_SCROLL_MARGIN_PX
	if dir.length_squared() > 0.001:
		camera_rig.edge_pan(dir, delta)


func _resolve_drag_command_intent(screen_pos: Vector2, units: Array) -> Dictionary:
	var has_villager: bool = false
	var has_fisher: bool = false
	var has_hero: bool = false
	var has_land: bool = false
	var has_loaded_transport: bool = false
	var all_naval: bool = true
	for u in units:
		if not is_instance_valid(u) or not (u is UnitActor):
			continue
		var ua := u as UnitActor
		if ua.unit_kind == "villager":
			has_villager = true
		if ua.unit_kind == "fishing_ship":
			has_fisher = true
		if ua.is_hero_unit():
			has_hero = true
		if ua.is_naval_unit():
			if ua.unit_kind == "transport_ship" and not ua.garrisoned_units.is_empty():
				has_loaded_transport = true
		else:
			has_land = true
			all_naval = false

	var hit: Dictionary = _raycast_world(screen_pos, 1 | 2 | 4 | 8)
	var collider: Object = hit.get("collider") if not hit.is_empty() else null
	if collider == null or not (collider is UnitActor or collider is BuildingActor or collider is ResourceNode):
		var near_ent: Object = _pick_nearest_entity_on_screen(screen_pos)
		if near_ent != null:
			collider = near_ent

	# 1. Inimigo (Unidade ou Edifício) -> Atacar
	if collider is UnitActor and not (collider as UnitActor).is_dead() and (collider as UnitActor).visible:
		var tu := collider as UnitActor
		if tu.faction == "enemy":
			return {
				"action": "attack", "target_node": tu, "target_pos": tu.global_position,
				"color": Color("#ef4444"), "label": "⚔️ Atacar", "cursor": CursorManager.CursorType.ATTACK,
			}
		if tu.faction == "player" and tu.unit_kind == "transport_ship" and has_land:
			return {
				"action": "board", "target_node": tu, "target_pos": tu.global_position,
				"color": Color("#38bdf8"), "label": "🚢 Embarcar", "cursor": CursorManager.CursorType.MOVE,
			}

	if collider is BuildingActor and (collider as BuildingActor).visible:
		var tb := collider as BuildingActor
		if tb.faction == "enemy":
			return {
				"action": "attack", "target_node": tb, "target_pos": tb.global_position,
				"color": Color("#ef4444"), "label": "⚔️ Atacar %s" % tb.get_display_name(), "cursor": CursorManager.CursorType.ATTACK,
			}
		if tb.faction == "player" and has_villager:
			if not tb.is_constructed:
				return {
					"action": "build", "target_node": tb, "target_pos": tb.global_position,
					"color": Color("#3b82f6"), "label": "🔨 Construir", "cursor": CursorManager.CursorType.BUILD,
				}
			if tb.building_kind == "farm":
				return {
					"action": "farm", "target_node": tb, "target_pos": tb.global_position,
					"color": Color("#eab308"), "label": "🌾 Cultivar Fazenda", "cursor": CursorManager.CursorType.GATHER_FOOD,
				}
			if tb.building_kind == "temple":
				return {
					"action": "pray", "target_node": tb, "target_pos": tb.global_position,
					"color": Color("#f59e0b"), "label": "🙏 Adorar (+Favor)", "cursor": CursorManager.CursorType.GATHER_FAVOR,
				}

	# 2. Recurso direto sob o dedo (Peixe/Baleia ou Madeira/Ouro/Comida)
	if collider is ResourceNode and not (collider as ResourceNode).is_depleted():
		var rn := collider as ResourceNode
		var is_aq: bool = rn.variant in ["fish", "whale"]
		if is_aq and has_fisher:
			return {
				"action": "fish", "target_node": rn, "target_pos": rn.global_position,
				"color": Color("#06b6d4"), "label": "🐟 Pescar", "cursor": CursorManager.CursorType.GATHER_FOOD,
			}
		if not is_aq and has_villager:
			return _build_gather_intent(rn)

	# 3. Trava magnética por proximidade no mundo 3D
	var ground_pos_v: Variant = _project_to_ground(screen_pos)
	if not (ground_pos_v is Vector3):
		return {}
	var gpos: Vector3 = ground_pos_v

	if has_hero:
		for altar in get_tree().get_nodes_in_group("relic_altars"):
			if is_instance_valid(altar) and altar is Node3D and (altar as Node3D).global_position.distance_to(gpos) <= 5.5:
				return {
					"action": "relic", "target_node": altar as Node3D, "target_pos": (altar as Node3D).global_position,
					"color": Color("#fbbf24"), "label": "✨ Pegar Relíquia", "cursor": CursorManager.CursorType.MOVE,
				}

	if has_fisher:
		var near_fish: ResourceNode = _find_resource_near(gpos, 7.5, true)
		if near_fish != null:
			return {
				"action": "fish", "target_node": near_fish, "target_pos": near_fish.global_position,
				"color": Color("#06b6d4"), "label": "🐟 Pescar", "cursor": CursorManager.CursorType.GATHER_FOOD,
			}

	if has_villager:
		var near_settle: Node3D = _find_neutral_settlement_near(gpos, 7.5)
		if near_settle != null:
			return {
				"action": "found_tc", "target_node": near_settle, "target_pos": near_settle.global_position,
				"color": Color("#38bdf8"), "label": "🏛️ Fundar Centro", "cursor": CursorManager.CursorType.BUILD,
			}
		var near_res: ResourceNode = _find_resource_near(gpos, 5.5, false)
		if near_res != null:
			return _build_gather_intent(near_res)

	if has_loaded_transport and RmsBridge.is_walkable_land(gpos.x, gpos.z):
		return {
			"action": "unload", "target_node": null, "target_pos": gpos,
			"color": Color("#22c55e"), "label": "🏖️ Desembarcar", "cursor": CursorManager.CursorType.MOVE,
		}

	return {
		"action": "move", "target_node": null, "target_pos": gpos,
		"color": Color("#38bdf8") if all_naval else Color("#e2c060"),
		"label": "⛵ Navegar" if all_naval else "👣 Mover",
		"cursor": CursorManager.CursorType.MOVE,
	}


func _build_gather_intent(rn: ResourceNode) -> Dictionary:
	var lbl: String = "🌾 Colher Comida"
	var col: Color = Color("#eab308")
	if rn.resource_kind == "wood":
		lbl = "🪓 Cortar Madeira"
		col = Color("#22c55e")
	elif rn.resource_kind == "gold":
		lbl = "⛏️ Minerar Ouro"
		col = Color("#facc15")
	elif rn.is_fauna_animal():
		lbl = "🏹 Caçar"
		col = Color("#f97316")
	return {
		"action": "gather", "target_node": rn, "target_pos": rn.global_position,
		"color": col, "label": lbl, "cursor": _cursor_for_resource(rn.resource_kind),
	}


func _update_drag_command_preview(screen_pos: Vector2) -> void:
	var valid_units: Array = []
	for u in _drag_cmd_units:
		if is_instance_valid(u) and u is UnitActor and not (u as UnitActor).is_dead():
			valid_units.append(u)
	if valid_units.is_empty():
		_cancel_tracking()
		return

	_drag_cmd_intent = _resolve_drag_command_intent(screen_pos, valid_units)
	if _drag_cmd_intent.is_empty():
		return

	var target_pos: Vector3 = _drag_cmd_intent["target_pos"]
	var col: Color = _drag_cmd_intent["color"]
	var label_txt: String = String(_drag_cmd_intent["label"])

	# Desenha rastro 3D animado das unidades selecionadas até o alvo
	_drag_trail_im.clear_surfaces()
	var mat: StandardMaterial3D = _get_trail_material()
	var started: bool = false
	var max_lines: int = mini(valid_units.size(), 8)
	for i in range(max_lines):
		var ua := valid_units[i] as UnitActor
		var from_p: Vector3 = ua.global_position
		if from_p.distance_to(target_pos) < 0.8:
			continue
		if not started:
			_drag_trail_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mat)
			started = true
		_append_3d_ribbon(_drag_trail_im, from_p, target_pos, col, ua.is_naval_unit(), _drag_trail_time, 0.32, 0.92, true)
	if started:
		_drag_trail_im.surface_end()

	# Anel magnético pulsante no alvo
	if _drag_target_ring != null:
		var pulse: float = 1.0 + 0.12 * sin(_drag_trail_time * 8.0)
		var ring_y: float = AomOfficialTables.get_active_sea_level() + 0.16 if (String(_drag_cmd_intent["action"]) == "fish" or (valid_units[0] as UnitActor).is_naval_unit()) else BiomeMapGenerator.get_height(target_pos.x, target_pos.z) + 0.18
		_drag_target_ring.global_position = Vector3(target_pos.x, ring_y, target_pos.z)
		_drag_target_ring.scale = Vector3(pulse, 1.0, pulse)
		_drag_ring_mat.albedo_color = Color(col.r, col.g, col.b, 0.92)
		_drag_target_ring.visible = true

	# Badge flutuante acima do dedo
	if _drag_badge_panel != null and _drag_badge_label != null:
		_drag_badge_label.text = label_txt
		_drag_badge_style.border_color = col
		_drag_badge_panel.visible = true
		var vp_size: Vector2 = get_viewport().get_visible_rect().size
		var b_size: Vector2 = _drag_badge_panel.get_combined_minimum_size()
		var bx: float = clampf(screen_pos.x - b_size.x * 0.5, 12.0, maxf(12.0, vp_size.x - b_size.x - 12.0))
		var by: float = clampf(screen_pos.y - 78.0 - b_size.y, 12.0, maxf(12.0, vp_size.y - b_size.y - 12.0))
		_drag_badge_panel.position = Vector2(bx, by)


func _execute_drag_command(screen_pos: Vector2) -> void:
	var valid_units: Array = []
	for u in _drag_cmd_units:
		if is_instance_valid(u) and u is UnitActor and not (u as UnitActor).is_dead():
			valid_units.append(u)
	if valid_units.is_empty():
		return

	var intent: Dictionary = _resolve_drag_command_intent(screen_pos, valid_units)
	if intent.is_empty():
		return

	var act: String = String(intent["action"])
	var raw_t: Variant = intent.get("target_node", null)
	var t_node: Node3D = (raw_t as Node3D) if (raw_t != null and is_instance_valid(raw_t) and raw_t is Node3D) else null
	var t_pos: Vector3 = intent["target_pos"]
	var col: Color = intent["color"]
	var c_type: int = int(intent["cursor"])

	match act:
		"attack":
			if t_node != null and is_instance_valid(t_node):
				_command_units_attack(valid_units, t_node)
		"fish":
			if t_node is ResourceNode:
				var rn := t_node as ResourceNode
				rn.flash_target()
				var fishers: Array = []
				for u in valid_units:
					if (u as UnitActor).unit_kind == "fishing_ship":
						(u as UnitActor).command_gather(rn)
						fishers.append(u)
				_register_order_trails(fishers, rn, rn.global_position, col)
				_spawn_ring_marker(rn.global_position, col, Color("#a5f3fc"), c_type)
				AudioDirector.play_sfx_3d("voice_order", rn.global_position, GameState.active_pantheon)
				GameState.notify("Barco de Pesca enviado para %s!" % rn.get_display_name(), false)
		"gather":
			if t_node is ResourceNode:
				var rn := t_node as ResourceNode
				rn.flash_target()
				var vils: Array = []
				for u in valid_units:
					if (u as UnitActor).unit_kind == "villager":
						(u as UnitActor).command_gather(rn)
						vils.append(u)
				_register_order_trails(vils, rn, rn.global_position, col)
				_spawn_ring_marker(rn.global_position, col, Color("#fef08a"), c_type)
				AudioDirector.play_sfx_3d("voice_order", rn.global_position, GameState.active_pantheon)
				GameState.notify("Coletando %s." % rn.get_display_name(), false)
		"build":
			if t_node is BuildingActor:
				var ba := t_node as BuildingActor
				var vils: Array = []
				for u in valid_units:
					if (u as UnitActor).unit_kind == "villager":
						(u as UnitActor).command_build(ba)
						vils.append(u)
				_register_order_trails(vils, ba, ba.global_position, col)
				_spawn_ring_marker(ba.global_position, col, Color("#93c5fd"), c_type)
				AudioDirector.play_sfx_3d("voice_order", ba.global_position, GameState.active_pantheon)
				GameState.notify("Aldeões enviados para construir %s." % ba.get_display_name(), false)
		"found_tc":
			if t_node != null and is_instance_valid(t_node):
				var vils: Array = []
				for u in valid_units:
					if (u as UnitActor).unit_kind == "villager":
						vils.append(u)
				if not vils.is_empty():
					_try_build_tc_on_settlement(t_node, vils)
		"pray":
			if t_node is BuildingActor:
				var ba := t_node as BuildingActor
				var vils: Array = []
				for u in valid_units:
					if (u as UnitActor).unit_kind == "villager":
						(u as UnitActor).command_pray(ba)
						vils.append(u)
				_register_order_trails(vils, ba, ba.global_position, col)
				_spawn_ring_marker(ba.global_position, col, Color("#fef08a"), c_type)
				AudioDirector.play_sfx_3d("voice_order", ba.global_position, GameState.active_pantheon)
				GameState.notify("Aldeões adorando no Templo (+Favor).", false)
		"farm":
			if t_node is BuildingActor:
				var ba := t_node as BuildingActor
				var vils: Array = []
				for u in valid_units:
					if (u as UnitActor).unit_kind == "villager" and (u as UnitActor).command_farm(ba):
						vils.append(u)
						break
				if not vils.is_empty():
					_register_order_trails(vils, ba, ba.global_position, col)
					_spawn_ring_marker(ba.global_position, col, Color("#fef08a"), c_type)
					AudioDirector.play_sfx_3d("voice_order", ba.global_position, GameState.active_pantheon)
					GameState.notify("Aldeão enviado para cultivar Fazenda!", false)
		"relic":
			if t_node != null and is_instance_valid(t_node):
				var heroes: Array = []
				for u in valid_units:
					var ua := u as UnitActor
					if ua.is_hero_unit() and ua.command_pickup_relic(t_node):
						heroes.append(ua)
						break
				if not heroes.is_empty():
					_register_order_trails(heroes, t_node, t_node.global_position, col)
					_spawn_ring_marker(t_node.global_position, col, Color("#fef08a"), c_type)
					GameState.notify("Herói enviado para recolher a Relíquia!", false)
		"board":
			if t_node is UnitActor:
				var ship := t_node as UnitActor
				var boarded: int = 0
				var walkers: Array = []
				for u in valid_units:
					var ua := u as UnitActor
					if ua != ship and not ua.is_naval_unit():
						if ship.board_unit(ua):
							boarded += 1
						else:
							ua.command_move(ship.global_position)
							walkers.append(ua)
				if not walkers.is_empty():
					_register_order_trails(walkers, ship, ship.global_position, col)
				if boarded > 0:
					GameState.notify("%d unidade(s) embarcada(s) no Navio de Transporte." % boarded, false)
				_spawn_ring_marker(ship.global_position, col, Color("#bae6fd"), c_type)
		"unload":
			for u in valid_units:
				var ua := u as UnitActor
				if ua.unit_kind == "transport_ship" and not ua.garrisoned_units.is_empty():
					if ua.global_position.distance_to(t_pos) <= 16.0:
						var cnt: int = ua.unload_all(t_pos)
						if cnt > 0:
							GameState.notify("%d unidade(s) desembarcada(s) na costa!" % cnt, false)
					else:
						ua.command_move(t_pos)
						_register_order_trails([ua], null, t_pos, col)
			_spawn_ring_marker(t_pos, col, Color("#86efac"), c_type)
		_:
			_move_units_in_formation(valid_units, t_pos)
			_register_order_trails(valid_units, null, t_pos, col)
			_spawn_ring_marker(t_pos, col, Color("#f6e08b"), c_type)
			AudioDirector.play_sfx_3d("voice_order", t_pos, GameState.active_pantheon)


func _register_order_trails(units: Array, target_node: Node3D, target_pos: Vector3, col: Color) -> void:
	for u in units:
		if is_instance_valid(u) and u is UnitActor:
			_active_order_trails[u.get_instance_id()] = {
				"unit": u,
				"target_node": target_node,
				"target_pos": target_pos,
				"color": col,
			}


func _update_persistent_order_trails() -> void:
	if _persist_trail_im == null:
		return
	_persist_trail_im.clear_surfaces()
	if _active_order_trails.is_empty():
		return

	var sel_ids: Dictionary = {}
	for e in GameState.selected_entities:
		if is_instance_valid(e) and e is UnitActor:
			sel_ids[e.get_instance_id()] = true

	var to_erase: Array[int] = []
	var started: bool = false
	var mat: StandardMaterial3D = _get_trail_material()
	var drawn: int = 0

	for uid in _active_order_trails.keys():
		var info: Dictionary = _active_order_trails[uid]
		var raw_u: Variant = info.get("unit", null)
		if raw_u == null or not is_instance_valid(raw_u) or not (raw_u is UnitActor):
			to_erase.append(int(uid))
			continue
		var ua: UnitActor = raw_u as UnitActor
		if ua.is_dead() or ua.state == UnitActor.State.IDLE:
			to_erase.append(int(uid))
			continue
		var dest: Vector3 = info["target_pos"]
		var raw_tn: Variant = info.get("target_node", null)
		if raw_tn != null and is_instance_valid(raw_tn) and raw_tn is Node3D:
			dest = (raw_tn as Node3D).global_position
		elif ua.state == UnitActor.State.RETURNING and is_instance_valid(ua.dropoff_building):
			dest = ua.dropoff_building.global_position
		var dist_xz: float = Vector2(ua.global_position.x - dest.x, ua.global_position.z - dest.z).length()
		if dist_xz <= 2.2 and ua.state == UnitActor.State.MOVING:
			to_erase.append(int(uid))
			continue
		# Exibe a trilha suave somente enquanto a unidade estiver selecionada (mantém a tela limpa!)
		if not sel_ids.has(uid) or dist_xz <= 2.0 or drawn >= 10:
			continue
		if not started:
			_persist_trail_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, mat)
			started = true
		_append_3d_ribbon(_persist_trail_im, ua.global_position, dest, info["color"] as Color, ua.is_naval_unit(), _drag_trail_time, 0.22, 0.52, false)
		drawn += 1

	if started:
		_persist_trail_im.surface_end()
	for eid in to_erase:
		_active_order_trails.erase(eid)


func _append_3d_ribbon(
	im: ImmediateMesh,
	from_pos: Vector3,
	to_pos: Vector3,
	col: Color,
	is_naval: bool,
	time_sec: float,
	half_w: float,
	alpha_base: float,
	draw_arrow: bool
) -> void:
	var delta_xz := Vector2(to_pos.x - from_pos.x, to_pos.z - from_pos.z)
	var total_len: float = delta_xz.length()
	if total_len < 0.6:
		return
	var dir_xz: Vector2 = delta_xz / total_len
	var perp := Vector3(-dir_xz.y, 0.0, dir_xz.x)
	var segs: int = clampi(int(total_len / 2.2), 6, 28)
	var sea_lvl: float = AomOfficialTables.get_active_sea_level()

	for i in range(segs):
		var t0: float = float(i) / float(segs)
		var t1: float = float(i + 1) / float(segs)
		# Padrão tracejado/pulsante correndo da unidade em direção ao alvo
		var phase: float = fposmod(t0 * 6.0 - time_sec * 3.2, 1.0)
		var dash_alpha: float = alpha_base * (0.25 + 0.75 * smoothstep(0.0, 0.35, phase) * (1.0 - smoothstep(0.65, 1.0, phase)))
		var p0 := Vector3(lerpf(from_pos.x, to_pos.x, t0), 0.0, lerpf(from_pos.z, to_pos.z, t0))
		var p1 := Vector3(lerpf(from_pos.x, to_pos.x, t1), 0.0, lerpf(from_pos.z, to_pos.z, t1))
		p0.y = (sea_lvl + 0.24) if is_naval else (maxf(BiomeMapGenerator.get_height(p0.x, p0.z), sea_lvl) + 0.22)
		p1.y = (sea_lvl + 0.24) if is_naval else (maxf(BiomeMapGenerator.get_height(p1.x, p1.z), sea_lvl) + 0.22)
		var c := Color(col.r, col.g, col.b, dash_alpha)
		var a: Vector3 = p0 - perp * half_w
		var b: Vector3 = p0 + perp * half_w
		var c_pt: Vector3 = p1 + perp * half_w
		var d: Vector3 = p1 - perp * half_w
		im.surface_set_color(c); im.surface_add_vertex(a)
		im.surface_set_color(c); im.surface_add_vertex(b)
		im.surface_set_color(c); im.surface_add_vertex(c_pt)
		im.surface_set_color(c); im.surface_add_vertex(a)
		im.surface_set_color(c); im.surface_add_vertex(c_pt)
		im.surface_set_color(c); im.surface_add_vertex(d)

	if draw_arrow:
		var tip := Vector3(to_pos.x, (sea_lvl + 0.26) if is_naval else (maxf(BiomeMapGenerator.get_height(to_pos.x, to_pos.z), sea_lvl) + 0.26), to_pos.z)
		var back := tip - Vector3(dir_xz.x, 0.0, dir_xz.y) * 1.45
		back.y = tip.y
		var ac := Color(col.r, col.g, col.b, minf(1.0, alpha_base + 0.1))
		im.surface_set_color(ac); im.surface_add_vertex(tip)
		im.surface_set_color(ac); im.surface_add_vertex(back + perp * (half_w * 2.6))
		im.surface_set_color(ac); im.surface_add_vertex(back - perp * (half_w * 2.6))

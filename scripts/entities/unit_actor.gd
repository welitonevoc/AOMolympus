class_name UnitActor
extends CharacterBody3D
## Unidade RTS completa (Fase 2): Aldeoes + Infantaria + Arqueiros + Cavalaria + Herois + Miticas + Cerco.
## Suporta triangulo de contra-ataque, 5 formacoes, 3 posturas, projeteis 3D, Favor Nordico em combate
## e Promocao individual de unidades Atlantes para Herois em campo.

enum State { IDLE, MOVING, GATHERING, RETURNING, BUILDING, ATTACKING, PRAYING, FARMING }

signal projectile_requested(start_pos: Vector3, target: Node3D, damage: float, faction: String, pantheon: String, kind: String)

# Textura original do AoM: shadow select circle (decal projetado no chao sob unidades selecionadas)
var _sel_circle_tex: Texture2D = load("res://assets/textures/misc/shadow select circle 128x128.png")

var faction: String = "player"
var slot_id: int = 1
var team_id: int = 1
var pantheon_id: String = "greek"
var unit_kind: String = "villager"
var major_god: String = ""
var net_id: int = 0
var role: String = "worker"
var display_name: String = "Aldeao"

var max_hp: int = 85
var current_hp: int = 85
var hp_regen: float = 0.0
var _regen_accumulator: float = 0.0
var base_attack: float = 6.0
var attack_hack: float = 6.0
var attack_pierce: float = 0.0
var attack_crush: float = 0.0
var attack_divine: float = 0.0
var armor: float = 0.05
var hack_armor: float = 0.05
var pierce_armor: float = 0.05
var crush_armor: float = 0.99
var bonus_vs_infantry: float = 1.0
var bonus_vs_archer: float = 1.0
var bonus_vs_cavalry: float = 1.0
var attack_range: float = 1.8
var attack_cooldown: float = 1.2
var base_speed: float = 5.6
var is_ranged: bool = false
var projectile_kind: String = "arrow"
var pop_cost: int = 1
var vision_radius: float = 13.0

var formation_id: String = "box"
var stance_id: String = "aggressive"
var is_promoted_hero: bool = false

var state: State = State.IDLE
var target_resource: ResourceNode = null
var target_building: BuildingActor = null
var target_farm: BuildingActor = null
var dropoff_building: BuildingActor = null
var combat_target: Node3D = null
var _anchor_pos: Vector3 = Vector3.ZERO

var carried_kind: String = ""
var carried_amount: float = 0.0
var carrying_relic_id: String = ""
var target_relic_node: Node3D = null
var garrisoned_units: Array[UnitActor] = []
var carry_capacity: float = 15.0
var gather_rate: float = 4.5

var _selected: bool = false
var _dead: bool = false
var _anim_time: float = 0.0
var auto_scout: bool = false
var _auto_scout_rng := RandomNumberGenerator.new()
var _attack_timer: float = 0.0
var _aggro_scan_timer: float = 0.25
var _freeze_timer: float = 0.0
var _gather_sfx_timer: float = 0.0
var _build_sfx_timer: float = 0.0
var _prayer_timer: float = 0.0
var _bored_timer: float = 8.0
var _avoid_side: float = 0.0
var _avoid_timer: float = 0.0
var _stuck_timer: float = 0.0
var _last_stuck_pos: Vector3 = Vector3.ZERO
var _current_lod: int = LODController.LODLevel.HIGH

var _nav_agent: NavigationAgent3D
var _visual_holder: Node3D
var _selection_ring: MeshInstance3D
var _ability_ring: MeshInstance3D = null
var _carry_crate: MeshInstance3D
var _hp_bar_bg: MeshInstance3D
var _hp_bar_fill: MeshInstance3D
var _anim_player: AnimationPlayer = null

var special_ability_id: String = ""
var special_ability_name: String = ""
var special_ability_cooldown: float = 12.0
var special_ability_timer: float = 0.0
var special_auto_cast: bool = true
var special_ability_range: float = 5.0
var special_ability_damage: float = 65.0


func setup(p_pantheon: String, p_kind: String = "villager", p_faction: String = "player", p_major_god: String = "") -> void:
	faction = p_faction
	pantheon_id = p_pantheon
	unit_kind = p_kind
	if p_major_god != "":
		major_god = p_major_god
	elif faction == "player" and GameState != null:
		major_god = GameState.active_major_god

	# Deuses da Era T5 usam DIVINE_PROFILES em vez de UNITS
	var is_divine: bool = unit_kind.ends_with("_major") or unit_kind.ends_with("_minor")
	var spec: Dictionary

	if is_divine:
		var dprof: Dictionary = ModelLibrary.get_divine_profile(unit_kind)
		spec = {
			"role": "divine",
			"display_name": _divine_display_name(unit_kind),
			"hp": dprof.get("base_hp", 5000),
			"attack": dprof.get("base_attack", 100.0),
			"armor": dprof.get("armor_h", 0.6),
			"range": dprof.get("range", 5.0),
			"cooldown": dprof.get("power_cooldown", 300.0),
			"speed": dprof.get("speed", 4.0),
			"ranged": dprof.get("range", 5.0) > 2.0,
			"projectile": "divine_bolt",
			"pop": dprof.get("pop_cost", 6),
			"vision_radius": 15.0,
		}
		display_name = spec["display_name"]
	else:
		spec = PantheonCatalog.get_unit_spec(pantheon_id, unit_kind)
		display_name = String(spec["display_name"])
		if unit_kind in ["villager", "aldeao"] and major_god != "":
			var v_prof: Dictionary = ModelLibrary.get_villager_profile(major_god)
			if v_prof.has("name"):
				display_name = String(v_prof["name"])

	role = String(spec["role"])
	max_hp = int(spec["hp"])
	current_hp = max_hp
	hp_regen = float(spec.get("hp_regen", 0.0))
	base_attack = float(spec["attack"])
	armor = float(spec["armor"])
	attack_range = float(spec["range"])
	attack_cooldown = float(spec["cooldown"])
	base_speed = float(spec["speed"])
	is_ranged = bool(spec["ranged"])

	# Canais multi-dano e armaduras independentes (Hack / Pierce / Crush / Divine — AoM original)
	var has_explicit_atk: bool = spec.has("attack_hack") or spec.has("attack_pierce") or spec.has("attack_crush") or spec.has("attack_divine")
	if has_explicit_atk:
		attack_hack = float(spec.get("attack_hack", 0.0))
		attack_pierce = float(spec.get("attack_pierce", 0.0))
		attack_crush = float(spec.get("attack_crush", 0.0))
		attack_divine = float(spec.get("attack_divine", 0.0))
	elif is_divine:
		attack_hack = 0.0
		attack_pierce = 0.0
		attack_crush = 0.0
		attack_divine = base_attack
	elif role == "siege":
		attack_hack = 0.0
		attack_pierce = 0.0
		attack_crush = base_attack
		attack_divine = 0.0
	elif is_ranged or role == "archer":
		attack_hack = 0.0
		attack_pierce = base_attack
		attack_crush = 0.0
		attack_divine = 0.0
	elif role in ["myth", "titan"]:
		attack_hack = base_attack * 0.70
		attack_pierce = 0.0
		attack_crush = base_attack * 0.30
		attack_divine = 0.0
	else:
		attack_hack = base_attack
		attack_pierce = 0.0
		attack_crush = 0.0
		attack_divine = 0.0

	hack_armor = float(spec.get("hack_armor", spec.get("armor_h", armor)))
	pierce_armor = float(spec.get("pierce_armor", spec.get("armor_p", armor)))
	crush_armor = float(spec.get("crush_armor", spec.get("armor_c", 0.99)))
	bonus_vs_infantry = float(spec.get("bonus_vs_infantry", 1.0))
	bonus_vs_archer = float(spec.get("bonus_vs_archer", 1.0))
	bonus_vs_cavalry = float(spec.get("bonus_vs_cavalry", 1.0))

	# Aplica automaticamente evoluções já pesquisadas (Linha Médio/Pesado/Campeão + Arsenal Cobre/Bronze/Ferro)
	if faction == "player" and role in ["infantry", "archer", "cavalry"]:
		var line_t: int = int(GameState.get_meta("%s_line_tier" % role, 0))
		var line_mult: float = 1.0
		if line_t >= 1: line_mult *= 1.10
		if line_t >= 2: line_mult *= 1.15
		if line_t >= 3: line_mult *= 1.20
		var weap_t: int = int(GameState.get_meta("armory_weapons_tier", 0))
		var arm_t: int = int(GameState.get_meta("armory_armor_tier", 0))
		var atk_total_mult: float = line_mult * (1.0 + 0.10 * float(weap_t))
		max_hp = int(round(float(max_hp) * line_mult))
		current_hp = max_hp
		base_attack *= atk_total_mult
		attack_hack *= atk_total_mult
		attack_pierce *= atk_total_mult
		if arm_t > 0:
			hack_armor = minf(0.85, hack_armor + 0.08 * float(arm_t))
			pierce_armor = minf(0.85, pierce_armor + 0.08 * float(arm_t))
	projectile_kind = String(spec.get("projectile", "arrow"))
	pop_cost = int(spec.get("pop", 1))
	vision_radius = float(spec.get("vision_radius", 13.0))
	formation_id = GameState.active_formation if faction == "player" else "box"
	stance_id = GameState.active_stance if faction == "player" else "defensive"

	if role in ["myth", "titan"] or is_divine:
		_setup_mythic_ability(is_divine)


func _ready() -> void:
	add_to_group("units")
	add_to_group("faction_%s" % faction)
	slot_id = int(get_meta("slot_id", slot_id))
	team_id = int(get_meta("team_id", team_id))
	add_to_group("slot_%d" % slot_id)
	if unit_kind == "villager":
		add_to_group("villagers")
	else:
		add_to_group("military")
	if role in ["myth", "titan"] or not special_ability_id.is_empty():
		add_to_group("myth_units")
		if role == "titan":
			add_to_group("titans")
	collision_layer = 1
	# Física fiel ao AoM original (BObstructionManager): resolução 2D XZ determinística sem quique/trepidação contra caixas 3D
	collision_mask = 0
	floor_max_angle = deg_to_rad(65.0)
	floor_snap_length = 0.6
	floor_stop_on_slope = false
	safe_margin = 0.08
	floor_stop_on_slope = false
	_anchor_pos = global_position

	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 1.15 if role == "titan" else (0.55 if unit_kind in ["myth", "siege", "cavalry"] else 0.42)
	cap.height = 3.6 if role == "titan" else (2.0 if unit_kind == "myth" else 1.65)
	shape.shape = cap
	shape.position = Vector3(0.0, cap.height * 0.5, 0.0)
	add_child(shape)

	_nav_agent = NavigationAgent3D.new()
	_nav_agent.path_desired_distance = 0.65
	_nav_agent.target_desired_distance = 0.75
	_nav_agent.avoidance_enabled = false
	add_child(_nav_agent)

	_visual_holder = Node3D.new()
	_visual_holder.name = "VisualHolder"
	_visual_holder.visible = true
	add_child(_visual_holder)
	_rebuild_visual()

	var ring_col: Color = MultiplayerManager.get_faction_color(faction) if MultiplayerManager.is_multiplayer_active else (Color("#38bdf8") if faction == "player" else Color("#ef4444"))
	var ring_rad: float = 2.1 if role == "titan" else (0.92 if unit_kind in ["cavalry", "myth", "siege"] else 0.72)
	_selection_ring = _create_ring(ring_rad, ring_col)
	_selection_ring.visible = false
	add_child(_selection_ring)

	if not special_ability_id.is_empty():
		var ability_rad: float = 2.4 if role == "titan" else (1.15 if unit_kind in ["cavalry", "myth", "siege"] else 0.95)
		_ability_ring = _create_ring(ability_rad, Color(1.0, 0.85, 0.25, 0.9))
		_ability_ring.name = "AbilityRing"
		add_child(_ability_ring)
		_update_ability_ring()

	_carry_crate = MeshInstance3D.new()
	var crate_mesh := BoxMesh.new()
	crate_mesh.size = Vector3(0.32, 0.28, 0.32)
	_carry_crate.mesh = crate_mesh
	_carry_crate.position = Vector3(0.0, 1.05, 0.38)
	_carry_crate.visible = false
	add_child(_carry_crate)

	_setup_hp_bar(4.2 if role == "titan" else (2.65 if unit_kind == "myth" else 2.1))

	if faction == "player":
		GameState.add_population_used(pop_cost)

	# Variação sutil de porte físico para eliminar soldados clones (OlympusAnimationDirector)
	if role != "titan" and _visual_holder != null:
		var var_idx := OlympusAnimationDirector.pick_model_variation(get_instance_id(), 3)
		if var_idx == 1:
			_visual_holder.scale *= 1.03
		elif var_idx == 2:
			_visual_holder.scale *= 0.97


func _physics_process(delta: float) -> void:
	_process_relic_carry(delta)
	if _dead:
		return
	if _freeze_timer > 0.0:
		_freeze_timer = maxf(0.0, _freeze_timer - delta)
		velocity = Vector3.ZERO
		return
	_anim_time += delta
	_attack_timer = maxf(0.0, _attack_timer - delta)

	if unit_kind == "colossus_zeus" and is_instance_valid(_visual_holder):
		_visual_holder.scale = Vector3(6.0, 6.0, 6.0)
		if not _visual_holder.has_meta("colossus_zeus_sword"):
			_visual_holder.set_meta("colossus_zeus_sword", true)
			_attach_colossus_zeus_sword_and_grip(_visual_holder)
		if _anim_player != null:
			if _attack_timer > 0.0 and _anim_player.has_animation("Sword_Regular_C"):
				if _anim_player.current_animation != "Sword_Regular_C":
					_anim_player.play("Sword_Regular_C")
			elif velocity.length() > 0.2 and _anim_player.has_animation("Walk"):
				if _anim_player.current_animation != "Walk":
					_anim_player.play("Walk")
			elif _anim_player.is_playing():
				_anim_player.stop()

	if unit_kind == "avatar_zeus":
		if is_instance_valid(_visual_holder):
			_visual_holder.scale = Vector3(5.5, 5.5, 5.5)
			_visual_holder.position.y = 1.8 + sin(_anim_time * 3.2) * 0.25
			_visual_holder.rotation.z = sin(_anim_time * 2.1) * 0.04
		if _anim_player != null:
			if _attack_timer > 0.0 and _anim_player.has_animation("Cast_Lightning"):
				if _anim_player.current_animation != "Cast_Lightning":
					_anim_player.play("Cast_Lightning")
			elif _anim_player.has_animation("Levitate Idle"):
				if _anim_player.current_animation != "Levitate Idle":
					_anim_player.play("Levitate Idle")
		var bolt_cd: float = float(get_meta("zeus_bolt_cd", 0.0)) - delta
		var storm_cd: float = float(get_meta("zeus_storm_cd", 30.0)) - delta
		if is_instance_valid(get_parent()):
			if storm_cd <= 0.0:
				var storm_hits: bool = false
				for sib in get_parent().get_children():
					if sib is UnitActor and sib != self and String((sib as UnitActor).faction) != faction and (sib as UnitActor).current_hp > 0:
						if global_position.distance_to((sib as Node3D).global_position) <= 11.0:
							(sib as UnitActor).take_damage(220.0, faction, pantheon_id, "divine", int(get_meta("team_id", -1)))
							_spawn_zeus_bolt_fx((sib as Node3D).global_position)
							storm_hits = true
				if storm_hits:
					_play_named_anim("attack")
					storm_cd = 30.0
					bolt_cd = 4.0
			elif bolt_cd <= 0.0:
				var nearest: UnitActor = null
				var best_d: float = 11.0
				for sib in get_parent().get_children():
					if sib is UnitActor and sib != self and String((sib as UnitActor).faction) != faction and (sib as UnitActor).current_hp > 0:
						var d: float = global_position.distance_to((sib as Node3D).global_position)
						if d <= best_d:
							best_d = d
							nearest = sib as UnitActor
				if nearest != null:
					nearest.take_damage(160.0, faction, pantheon_id, "divine", int(get_meta("team_id", -1)))
					_spawn_zeus_bolt_fx(nearest.global_position)
					_play_named_anim("attack")
					bolt_cd = 4.0
		set_meta("zeus_bolt_cd", maxf(0.0, bolt_cd))
		set_meta("zeus_storm_cd", maxf(0.0, storm_cd))

	# Regeneração passiva (Meaningful Myth / sinergias míticas)
	if hp_regen > 0.0 and current_hp < max_hp:
		_regen_accumulator += hp_regen * delta
		if _regen_accumulator >= 1.0:
			var heal_pts: int = int(_regen_accumulator)
			_regen_accumulator -= float(heal_pts)
			heal(heal_pts)

	if not special_ability_id.is_empty():
		if special_ability_timer > 0.0:
			var cd_mult: float = 2.0 if (GameState.is_wonder_age and (role in ["myth", "titan"])) else 1.0
			special_ability_timer = maxf(0.0, special_ability_timer - delta * cd_mult)
			if _ability_ring != null and Engine.get_physics_frames() % 6 == 0:
				_update_ability_ring()
		elif _ability_ring != null and Engine.get_physics_frames() % 30 == 0:
			_update_ability_ring()

	# Atualização de LOD Mobile (calculado a cada ~0.3s)
	if Engine.get_physics_frames() % 18 == 0:
		var cam: Camera3D = get_viewport().get_camera_3d() if get_viewport() != null else null
		if cam != null:
			_current_lod = LODController.calculate_lod_level(cam.global_position, global_position, false)
			LODController.apply_lod_to_node(_visual_holder, _current_lod)
		elif _visual_holder != null:
			_visual_holder.visible = true
			_current_lod = LODController.LODLevel.HIGH

	# Se a unidade estiver completamente fora do campo da camera (CULLED), pula animacao e apenas move
	if _current_lod == LODController.LODLevel.CULLED and _visual_holder != null and not _selected:
		_visual_holder.visible = false


	_snap_to_terrain(delta)
	match state:
		State.IDLE:
			velocity = Vector3.ZERO
			_animate_idle(delta)
			if auto_scout and faction == "player":
				_pick_next_auto_scout_point()
			elif role != "worker":
				_scan_for_enemies(delta)
		State.MOVING:
			_step_navigation(delta)
			var dest_flat := Vector2(_anchor_pos.x, _anchor_pos.z)
			var pos_flat := Vector2(global_position.x, global_position.z)
			if pos_flat.distance_to(dest_flat) <= maxf(_nav_agent.target_desired_distance, 0.85):
				velocity = Vector3.ZERO
				_anchor_pos = global_position
				_stuck_timer = 0.0
				state = State.IDLE
			else:
				# Watchdog anti-travamento: dispara tanto por colisão física quanto por margem de água/penhasco
				var dist_moved: float = global_position.distance_to(_last_stuck_pos)
				if dist_moved < 0.04:
					_stuck_timer += delta
					if _stuck_timer >= 0.85:
						velocity = Vector3.ZERO
						_anchor_pos = global_position
						_stuck_timer = 0.0
						state = State.IDLE
						if auto_scout and faction == "player":
							_pick_next_auto_scout_point()
				else:
					_last_stuck_pos = global_position
					_stuck_timer = 0.0
		State.GATHERING:
			_process_gathering(delta)
		State.RETURNING:
			_process_returning(delta)
		State.BUILDING:
			_process_building(delta)
		State.PRAYING:
			_process_praying(delta)
		State.FARMING:
			_process_farming(delta)
		State.ATTACKING:
			_process_attacking(delta)


func command_move(world_pos: Vector3) -> void:
	target_resource = null
	target_building = null
	_release_farm()
	combat_target = null
	_anchor_pos = Vector3(world_pos.x, 0.0, world_pos.z)
	_stuck_timer = 0.0
	_last_stuck_pos = global_position
	state = State.MOVING
	_nav_agent.target_position = _anchor_pos
	if faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "move", global_position)


func set_auto_scout(enabled: bool) -> void:
	auto_scout = enabled
	if auto_scout:
		_auto_scout_rng.randomize()


func _pick_next_auto_scout_point() -> void:
	var half: float = GameState.get_active_arena_size() * 0.42
	for _i in range(16):
		var ang: float = _auto_scout_rng.randf_range(0.0, TAU)
		var dist: float = _auto_scout_rng.randf_range(28.0, 72.0)
		var rx: float = clampf(global_position.x + cos(ang) * dist, -half, half)
		var rz: float = clampf(global_position.z + sin(ang) * dist, -half, half)
		var mid_x: float = (global_position.x + rx) * 0.5
		var mid_z: float = (global_position.z + rz) * 0.5
		if RmsBridge.is_walkable_land(rx, rz) and RmsBridge.is_walkable_land(mid_x, mid_z):
			_anchor_pos = Vector3(rx, 0.0, rz)
			_stuck_timer = 0.0
			_last_stuck_pos = global_position
			state = State.MOVING
			_nav_agent.target_position = _anchor_pos
			return


func command_stop() -> void:
	target_resource = null
	target_building = null
	_release_farm()
	combat_target = null
	_anchor_pos = global_position
	_stuck_timer = 0.0
	velocity = Vector3.ZERO
	if _nav_agent != null:
		_nav_agent.target_position = global_position
	state = State.IDLE


func command_attack(target: Node3D) -> void:
	if GameState.nomad_ceasefire_timer > 0.0:
		combat_target = null
		state = State.IDLE
		return
	if not is_instance_valid(target):
		return
	if int(target.get_meta("team_id", -1)) == team_id:
		return
	target_resource = null
	target_building = null
	_release_farm()
	combat_target = target
	state = State.ATTACKING
	if faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "attack", global_position)


func command_gather(res_node: ResourceNode) -> void:
	if not is_instance_valid(res_node):
		return
	var is_aquatic_res: bool = res_node.variant in ["fish", "whale"]
	if unit_kind == "fishing_ship":
		if not is_aquatic_res:
			return
	elif unit_kind == "villager":
		if is_aquatic_res:
			return
	else:
		return
	target_building = null
	_release_farm()
	combat_target = null
	target_resource = res_node
	state = State.GATHERING
	_nav_agent.target_position = Vector3(res_node.global_position.x, 0.0, res_node.global_position.z)
	if faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "move", global_position)


func command_build(building: BuildingActor) -> void:
	if unit_kind != "villager" or not is_instance_valid(building) or building.is_constructed:
		return
	target_resource = null
	_release_farm()
	combat_target = null
	target_building = building
	state = State.BUILDING
	_nav_agent.target_position = Vector3(building.global_position.x, 0.0, building.global_position.z)
	if faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "move", global_position)


func _release_farm() -> void:
	if is_instance_valid(target_farm) and target_farm.assigned_farmer == self:
		target_farm.assigned_farmer = null
	target_farm = null


func command_farm(farm: BuildingActor) -> bool:
	if unit_kind != "villager" or not is_instance_valid(farm) or farm.is_dead():
		return false
	if farm.building_kind != "farm" or not farm.is_constructed:
		return false
	# Regra oficial AoM: máximo 1 aldeão por Fazenda
	if is_instance_valid(farm.assigned_farmer) and farm.assigned_farmer != self:
		if not (farm.assigned_farmer is UnitActor and (farm.assigned_farmer as UnitActor).is_dead()):
			return false
	_release_farm()
	target_resource = null
	target_building = null
	combat_target = null
	auto_scout = false
	target_farm = farm
	farm.assigned_farmer = self
	carried_kind = "food"
	state = State.FARMING
	_nav_agent.target_position = Vector3(farm.global_position.x, 0.0, farm.global_position.z)
	if faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "move", global_position)
	return true


func _process_farming(delta: float) -> void:
	if not is_instance_valid(target_farm) or target_farm.is_dead() or not target_farm.is_constructed:
		_release_farm()
		state = State.IDLE
		return
	var farm_work_pos: Vector3 = target_farm.global_position + Vector3(0.4, 0.0, 0.4)
	var dist_xz: float = Vector2(global_position.x - farm_work_pos.x, global_position.z - farm_work_pos.z).length()
	if dist_xz > 1.75:
		_step_navigation(delta)
		return
	velocity = Vector3.ZERO
	_face_towards(target_farm.global_position, delta)
	if not _set_visual_action("gather_farm"):
		_animate_work()
	if faction == "player":
		_gather_sfx_timer -= delta
		if _gather_sfx_timer <= 0.0:
			_gather_sfx_timer = 1.6
			AudioDirector.play_sfx_3d("gather_forage", global_position, pantheon_id)
	var p: Dictionary = PantheonCatalog.get_pantheon(pantheon_id)
	var mult: float = float(p.get("gather_multiplier", 1.0))
	var taken: float = gather_rate * 0.85 * mult * delta * _get_handicap_multiplier()
	carried_kind = "food"
	if bool(p.get("autonomous_gather", false)):
		if faction == "player":
			GameState.add_resource("food", taken)
		_update_carry_visual(false)
		return
	carried_amount += taken
	if carried_amount >= carry_capacity:
		_begin_return()


func set_formation(new_formation: String) -> void:
	formation_id = new_formation


func set_stance(new_stance: String) -> void:
	stance_id = new_stance


func is_hero_unit() -> bool:
	return role == "hero" or unit_kind == "priest" or is_promoted_hero


func is_naval_unit() -> bool:
	return unit_kind in ["fishing_ship", "trireme", "transport_ship"]


func board_unit(u: UnitActor) -> bool:
	if unit_kind != "transport_ship" or u == null or not is_instance_valid(u):
		return false
	if u.faction != faction or u.is_naval_unit() or garrisoned_units.size() >= 10:
		return false
	if global_position.distance_to(u.global_position) > 9.5:
		return false
	garrisoned_units.append(u)
	u.visible = false
	u.set_physics_process(false)
	return true


func unload_all(shore_pos: Vector3) -> int:
	if unit_kind != "transport_ship" or garrisoned_units.is_empty():
		return 0
	var unloaded: int = 0
	for i in range(garrisoned_units.size()):
		var u: UnitActor = garrisoned_units[i]
		if u == null or not is_instance_valid(u):
			continue
		var ang: float = float(i) * (TAU / maxf(1.0, float(garrisoned_units.size())))
		var drop := shore_pos + Vector3(cos(ang) * 2.2, 0.0, sin(ang) * 2.2)
		drop.y = AomTerrainRuntime.get_height(drop.x, drop.z)
		u.global_position = drop
		u.visible = true
		u.set_physics_process(true)
		unloaded += 1
	garrisoned_units.clear()
	return unloaded


func command_pickup_relic(altar: Node3D) -> bool:
	if not is_hero_unit() or carrying_relic_id != "" or altar == null or not is_instance_valid(altar):
		return false
	if not bool(altar.get_meta("is_relic", false)):
		return false
	target_relic_node = altar
	command_move(altar.global_position)
	return true


func _process_relic_carry(delta: float = 0.0) -> void:
	if not is_hero_unit():
		return
	var f_id: int = 1 if faction == "player" else 2
	var regen_rate: float = OlympusRelicCatalog.get_effect_bonus(f_id, "hero_regen")
	if regen_rate > 0.0 and current_hp < max_hp and current_hp > 0:
		current_hp = mini(max_hp, current_hp + maxi(1, int(regen_rate * delta)))
	if target_relic_node != null and is_instance_valid(target_relic_node):
		if global_position.distance_to(target_relic_node.global_position) <= 3.2:
			carrying_relic_id = String(target_relic_node.get_meta("relic_id", ""))
			target_relic_node.queue_free()
			target_relic_node = null
			# Procura o Templo aliado mais próximo para consagrar
			for b in get_tree().get_nodes_in_group("buildings"):
				if b is BuildingActor and b.faction == faction and b.building_kind == "temple" and b.is_constructed and not b.is_dead():
					command_move(b.global_position)
					break
	elif carrying_relic_id != "":
		for b in get_tree().get_nodes_in_group("buildings"):
			if b is BuildingActor and b.faction == faction and b.building_kind == "temple" and b.is_constructed and not b.is_dead():
				if global_position.distance_to(b.global_position) <= 4.5:
					OlympusRelicCatalog.sanctify_relic(carrying_relic_id, f_id)
					carrying_relic_id = ""
					break


func can_promote_to_hero() -> bool:
	if faction != "player" or is_promoted_hero:
		return false
	var p: Dictionary = PantheonCatalog.get_pantheon(pantheon_id)
	return bool(p.get("can_promote_hero", false)) and role in ["worker", "infantry", "archer", "cavalry"]


func promote_to_hero() -> bool:
	if not can_promote_to_hero():
		return false
	if not GameState.spend_resources(PantheonCatalog.HERO_PROMOTION_COST):
		return false
	is_promoted_hero = true
	role = "hero"
	display_name = "%s (Heroi)" % display_name
	max_hp = int(round(float(max_hp) * 1.45))
	current_hp = max_hp
	base_attack *= 1.35
	armor = minf(0.45, armor + 0.12)
	_rebuild_visual()
	_update_hp_bar()
	AudioDirector.play_sfx_3d("hero_promote", global_position, pantheon_id)
	GameState.notify("%s promovido a Heroi Atlante!" % display_name, false)
	return true


func heal(amount: float) -> void:
	if _dead or amount <= 0.0:
		return
	current_hp = mini(max_hp, current_hp + int(round(amount)))
	_update_hp_bar()


func apply_freeze(seconds: float) -> void:
	if _dead or seconds <= 0.0:
		return
	_freeze_timer = maxf(_freeze_timer, seconds)


func take_damage(amount: float, attacker_faction: String, attacker_pantheon: String = "", damage_type: String = "hack", attacker_team_id: int = -1) -> void:
	if _dead or attacker_faction == faction or (attacker_team_id > 0 and int(get_meta("team_id", -1)) == attacker_team_id):
		return
	if GameState.nomad_ceasefire_timer > 0.0 and attacker_faction in ["player", "enemy"]:
		return
	var dmg: int = maxi(1, int(round(amount)))
	current_hp = maxi(0, current_hp - dmg)
	if has_meta("is_immortal_dummy") and current_hp <= 0:
		current_hp = max_hp
	_update_hp_bar()
	if faction == "player":
		GameState.notify_player_under_attack(global_position, unit_kind)

	if damage_type == "divine" and _visual_holder != null:
		var tw := create_tween()
		tw.tween_property(_visual_holder, "scale", Vector3(1.15, 1.15, 1.15), 0.08)
		tw.tween_property(_visual_holder, "scale", Vector3.ONE, 0.12)

	# Efeito de arremesso místico (Flail / Knockback) por impactos pesados ou divinos
	if (damage_type == "divine" or amount >= 140.0) and role != "titan":
		OlympusAnimationDirector.apply_mythic_flail(self, global_position - Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)), 7.5, 5.5)

	# Bônus Nordico: gera Favor Divino ao combater!
	if attacker_faction == "player" and attacker_pantheon == "norse":
		GameState.add_resource("favor", 0.35)

	# Auto-defesa de unidades militares atacadas
	if current_hp > 0 and role != "worker" and state == State.IDLE and stance_id != "stand_ground":
		var nearest := _find_nearest_enemy(12.0)
		if nearest != null:
			command_attack(nearest)

	if current_hp <= 0:
		_die()


func is_dead() -> bool:
	return _dead


func get_vision_radius() -> float:
	return vision_radius + (2.0 if is_promoted_hero else 0.0)


func set_selected(selected: bool) -> void:
	_selected = selected
	if _selection_ring != null:
		_selection_ring.visible = selected
	if selected and faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "select", global_position)


func set_slot_color(color: Color) -> void:
	if _selection_ring == null:
		return
	var ring_material: StandardMaterial3D = _selection_ring.get_surface_override_material(0) as StandardMaterial3D
	if ring_material == null:
		ring_material = _selection_ring.mesh.surface_get_material(0) as StandardMaterial3D
	if ring_material != null:
		ring_material.albedo_color = color


func get_display_name() -> String:
	var prefix: String = "[Inimigo] " if faction == "enemy" else ""
	return "%s%s" % [prefix, display_name]


func get_status_text() -> String:
	var form_short: String = String(PantheonCatalog.get_formation(formation_id)["short"])
	var stance_name: String = String(PantheonCatalog.get_stance(stance_id)["name"])
	var base_txt: String = ""
	match state:
		State.ATTACKING:
			base_txt = "Em combate · HP %d/%d · %s" % [current_hp, max_hp, form_short]
		State.MOVING:
			base_txt = "Em marcha · HP %d/%d · %s" % [current_hp, max_hp, form_short]
		State.GATHERING:
			if unit_kind == "fishing_ship":
				base_txt = "Pescando (%.0f/%.0f)" % [carried_amount, carry_capacity]
			else:
				base_txt = "Coletando %s (%.0f/%.0f)" % [_resource_label(carried_kind), carried_amount, carry_capacity]
		State.RETURNING:
			base_txt = "Entregando %s (%.0f)" % [_resource_label(carried_kind), carried_amount]
		State.BUILDING:
			base_txt = "Construindo estrutura..."
		State.FARMING:
			base_txt = "Cultivando Fazenda (%.0f/%.0f)" % [carried_amount, carry_capacity]
		State.PRAYING:
			base_txt = "Adorando no Templo (+Favor)"
		_:
			if role == "worker":
				base_txt = "Ocioso · HP %d/%d" % [current_hp, max_hp]
			else:
				base_txt = "HP %d/%d · %s · %s" % [current_hp, max_hp, form_short, stance_name]

	if not special_ability_id.is_empty():
		var cd_str: String = "PRONTA" if special_ability_timer <= 0.0 else "%.1fs" % special_ability_timer
		var auto_str: String = "Auto" if special_auto_cast else "Manual"
		return "%s · [%s: %s | %s]" % [base_txt, special_ability_name, cd_str, auto_str]
	return base_txt


func _process_attacking(delta: float) -> void:
	if GameState.nomad_ceasefire_timer > 0.0:
		combat_target = null
		state = State.IDLE
		return
	if not is_instance_valid(combat_target) or (combat_target.has_method("is_dead") and combat_target.is_dead()):
		combat_target = _find_nearest_enemy(float(PantheonCatalog.get_stance(stance_id)["aggro_radius"]))
		if combat_target == null:
			state = State.IDLE
			return

	var target_is_building: bool = combat_target is BuildingActor
	var extra_reach: float = 2.4 if target_is_building else 0.5
	var effective_range: float = attack_range + extra_reach
	var dist: float = global_position.distance_to(combat_target.global_position)

	if dist > effective_range:
		if stance_id == "stand_ground":
			combat_target = null
			state = State.IDLE
			return
		var leash: float = float(PantheonCatalog.get_stance(stance_id)["leash"])
		if leash > 0.0 and global_position.distance_to(_anchor_pos) > leash and faction == "enemy":
			command_move(_anchor_pos)
			return
		_nav_agent.target_position = Vector3(combat_target.global_position.x, 0.0, combat_target.global_position.z)
		_step_navigation(delta)
		return

	velocity = Vector3.ZERO
	_face_towards(combat_target.global_position, delta)
	_animate_attack()

	# Auto-cast de habilidade especial mítica
	if special_auto_cast and not special_ability_id.is_empty() and special_ability_timer <= 0.0 and not _dead:
		cast_special_ability()

	if _attack_timer <= 0.0:
		_attack_timer = attack_cooldown
		var def_role: String = "building" if target_is_building else String(combat_target.role)
		var def_armor: float = float(combat_target.armor)
		var def_h_armor: float = float(combat_target.hack_armor) if "hack_armor" in combat_target else def_armor
		var def_p_armor: float = float(combat_target.pierce_armor) if "pierce_armor" in combat_target else (0.80 if target_is_building else def_armor)
		var def_c_armor: float = float(combat_target.crush_armor) if "crush_armor" in combat_target else (0.05 if target_is_building else 0.99)
		var def_form: String = "box" if target_is_building else String(combat_target.formation_id)
		var atk_buff: float = 1.0
		if faction == "player":
			if GameState.flaming_weapons_timer > 0.0 and role != "worker":
				atk_buff *= 1.60
			if GameState.eclipse_timer > 0.0 and role == "myth":
				atk_buff *= 1.35
		if not target_is_building:
			if def_role == "infantry" and bonus_vs_infantry > 1.0:
				atk_buff *= bonus_vs_infantry
			elif def_role == "archer" and bonus_vs_archer > 1.0:
				atk_buff *= bonus_vs_archer
			elif def_role == "cavalry" and bonus_vs_cavalry > 1.0:
				atk_buff *= bonus_vs_cavalry
		var dmg: float = CombatResolver.compute_aom_damage(
			attack_hack * atk_buff,
			attack_pierce * atk_buff,
			attack_crush * atk_buff,
			attack_divine * atk_buff,
			role,
			formation_id,
			def_role,
			def_h_armor,
			def_p_armor,
			def_c_armor,
			def_form,
			target_is_building
		)
		if is_ranged:
			AudioDirector.play_sfx_3d("arrow", global_position, pantheon_id)
			projectile_requested.emit(global_position + Vector3(0.0, 1.35, 0.0), combat_target, dmg, faction, pantheon_id, projectile_kind)
		else:
			if combat_target.has_method("take_damage"):
				AudioDirector.play_sfx_3d("combat_hit", global_position, pantheon_id)
				combat_target.take_damage(dmg, faction, pantheon_id, "hack", int(get_meta("team_id", -1)))


func _scan_for_enemies(delta: float) -> void:
	_aggro_scan_timer -= delta
	if _aggro_scan_timer > 0.0:
		return
	_aggro_scan_timer = 0.35
	var scan_radius: float = float(PantheonCatalog.get_stance(stance_id)["aggro_radius"])
	if stance_id == "stand_ground":
		scan_radius = attack_range + 0.5
	if scan_radius <= 0.0:
		return
	var target := _find_nearest_enemy(scan_radius)
	if target != null:
		command_attack(target)


func _find_nearest_enemy(radius: float) -> Node3D:
	var enemy_group: String = "faction_enemy" if faction == "player" else "faction_player"
	var best: Node3D = null
	var best_d2: float = radius * radius
	var d2: float = 0.0
	for node in get_tree().get_nodes_in_group(enemy_group):
		if int(node.get_meta("team_id", -1)) == team_id:
			continue
		if node is UnitActor and not node.is_dead():
			d2 = global_position.distance_squared_to(node.global_position)
			if d2 < best_d2:
				best_d2 = d2
				best = node
	if best != null:
		return best
	for node in get_tree().get_nodes_in_group(enemy_group):
		if node is BuildingActor:
			d2 = global_position.distance_squared_to(node.global_position)
			if d2 < best_d2:
				best_d2 = d2
				best = node
	return best


func _process_gathering(delta: float) -> void:
	if not is_instance_valid(target_resource):
		target_resource = _find_nearest_resource(carried_kind)
		if target_resource == null:
			if carried_amount > 0.0:
				_begin_return()
			else:
				state = State.IDLE
			return
		_nav_agent.target_position = target_resource.global_position

	var res_pos_xz := Vector2(target_resource.global_position.x, target_resource.global_position.z)
	var my_pos_xz := Vector2(global_position.x, global_position.z)
	var gather_reach: float = 4.4 if unit_kind == "fishing_ship" else 2.4
	if my_pos_xz.distance_to(res_pos_xz) > gather_reach:
		if target_resource.is_fauna_animal():
			_nav_agent.target_position = Vector3(target_resource.global_position.x, 0.0, target_resource.global_position.z)
		_step_navigation(delta)
		return

	velocity = Vector3.ZERO
	_face_towards(target_resource.global_position, delta)
	_animate_work()

	if faction == "player":
		_gather_sfx_timer -= delta
		if _gather_sfx_timer <= 0.0:
			_gather_sfx_timer = 1.3
			var sfx_kind: String = "gather_wood"
			match target_resource.resource_kind:
				"gold":
					sfx_kind = "gather_gold"
				"food":
					var is_animal: bool = target_resource.variant != "berry" and not (target_resource.variant in ["fish", "whale"])
					sfx_kind = "combat_hit" if is_animal else "gather_forage"
				_:
					sfx_kind = "gather_wood"
			AudioDirector.play_sfx_3d(sfx_kind, global_position, pantheon_id)

	var p: Dictionary = PantheonCatalog.get_pantheon(pantheon_id)
	var mult: float = float(p.get("gather_multiplier", 1.0))
	var taken: float = target_resource.harvest(gather_rate * mult * delta * _get_handicap_multiplier())
	if taken <= 0.0:
		return

	# Reação de manada: animais próximos entram em pânico e se dispersam
	if target_resource.resource_kind == "food" and target_resource.variant in ["deer", "gazelle", "zebra", "caribou"]:
		for r in get_tree().get_nodes_in_group("resources"):
			if r is ResourceNode and r != target_resource and r.resource_kind == "food" and r.variant == target_resource.variant:
				if r.global_position.distance_to(global_position) < 7.5:
					r.trigger_panic_flee(global_position)

	carried_kind = target_resource.resource_kind
	if bool(p.get("autonomous_gather", false)):
		GameState.add_resource(carried_kind, taken)
		_update_carry_visual(false)
		return

	carried_amount += taken
	if carried_amount >= carry_capacity:
		_begin_return()


func _begin_return() -> void:
	# Carro de Boi nórdico atua como ponto de entrega móvel
	if pantheon_id == "norse" and not is_naval_unit():
		var ox_group: String = "faction_player" if faction == "player" else "faction_enemy"
		for n in get_tree().get_nodes_in_group(ox_group):
			if n is UnitActor and (n as UnitActor).unit_kind == "ox_cart" and (n as UnitActor).current_hp > 0:
				if global_position.distance_to((n as Node3D).global_position) <= 6.5:
					if faction == "player":
						GameState.add_resource(carried_kind, carried_amount)
					carried_amount = 0.0
					_update_carry_visual(false)
					if is_instance_valid(target_resource):
						state = State.GATHERING
					else:
						state = State.IDLE
					return
	dropoff_building = _find_nearest_town_center()
	if dropoff_building == null:
		GameState.add_resource(carried_kind, carried_amount)
		carried_amount = 0.0
		_update_carry_visual(false)
		state = State.IDLE
		return
	state = State.RETURNING
	_update_carry_visual(true)
	_nav_agent.target_position = dropoff_building.global_position


func _process_returning(delta: float) -> void:
	if not is_instance_valid(dropoff_building):
		dropoff_building = _find_nearest_town_center()
		if dropoff_building == null:
			state = State.IDLE
			return
	var drop_obs: float = dropoff_building.get_obstruction_radius()
	var dist_xz: float = Vector2(global_position.x - dropoff_building.global_position.x, global_position.z - dropoff_building.global_position.z).length()
	var drop_reach: float = drop_obs + (6.2 if unit_kind == "fishing_ship" else 2.2)
	if dist_xz > drop_reach:
		_step_navigation(delta)
		return

	if faction == "player":
		GameState.add_resource(carried_kind, carried_amount)
	carried_amount = 0.0
	_update_carry_visual(false)

	if is_instance_valid(target_farm) and not target_farm.is_dead() and target_farm.is_constructed:
		state = State.FARMING
		_nav_agent.target_position = target_farm.global_position
	elif is_instance_valid(target_resource):
		state = State.GATHERING
		_nav_agent.target_position = target_resource.global_position
	else:
		var next_res: ResourceNode = _find_nearest_resource(carried_kind)
		if next_res != null:
			command_gather(next_res)
		else:
			state = State.IDLE


func _process_building(delta: float) -> void:
	if not is_instance_valid(target_building) or target_building.is_constructed:
		var next_b: BuildingActor = null
		var best_d: float = 18.0
		for b in get_tree().get_nodes_in_group("buildings"):
			if b is BuildingActor and not (b as BuildingActor).is_dead() and not (b as BuildingActor).is_constructed and (b as BuildingActor).faction == faction:
				var d: float = global_position.distance_to((b as BuildingActor).global_position)
				if d < best_d:
					best_d = d
					next_b = b as BuildingActor
		if next_b != null:
			target_building = next_b
			return
		target_building = null
		state = State.IDLE
		return
	var obs_r: float = target_building.get_obstruction_radius()
	var reach: float = (2.8 if target_building.is_non_solid() else obs_r + 2.2)
	var dist_xz: float = Vector2(global_position.x - target_building.global_position.x, global_position.z - target_building.global_position.z).length()
	if dist_xz > reach:
		_step_navigation(delta)
		return
	velocity = Vector3.ZERO
	_face_towards(target_building.global_position, delta)
	# Animação de construção com martelo (Villager_BuildA)
	if not _set_visual_action("build"):
		_animate_work()

	if faction == "player":
		_build_sfx_timer -= delta
		if _build_sfx_timer <= 0.0:
			_build_sfx_timer = 1.4
			AudioDirector.play_sfx_3d("build_step", global_position, pantheon_id)

	var work_rate: float = 1.0
	if target_building.building_kind == "town_center":
		work_rate = maxf(work_rate, GameState.nomad_tc_build_work_rate)
	if target_building.advance_construction(delta * work_rate):
		var finished_bldg: BuildingActor = target_building
		target_building = null
		if finished_bldg.building_kind == "farm" and command_farm(finished_bldg):
			return
		var next_b: BuildingActor = null
		var best_d: float = 18.0
		for b in get_tree().get_nodes_in_group("buildings"):
			if b is BuildingActor and not (b as BuildingActor).is_dead() and not (b as BuildingActor).is_constructed and (b as BuildingActor).faction == faction:
				var d: float = global_position.distance_to((b as BuildingActor).global_position)
				if d < best_d:
					best_d = d
					next_b = b as BuildingActor
		if next_b != null:
			target_building = next_b
			return
		state = State.IDLE
		# Limpa animação de construção (martelo) e volta para idle
		_set_visual_action("idle")


func command_pray(temple: BuildingActor) -> void:
	if not is_instance_valid(temple):
		return
	target_resource = null
	_release_farm()
	combat_target = null
	target_building = temple
	auto_scout = false
	state = State.PRAYING
	var b_obs: float = temple.get_obstruction_radius()
	var to_temple: Vector3 = temple.global_position - global_position
	to_temple.y = 0.0
	if to_temple.length_squared() > 0.001:
		var dir_from_temple: Vector3 = -to_temple.normalized()
		var edge_pos: Vector3 = temple.global_position + dir_from_temple * (b_obs + 1.2)
		_nav_agent.target_position = edge_pos
	else:
		_nav_agent.target_position = temple.global_position
	if faction == "player":
		AudioDirector.play_voice(pantheon_id, role, "build", global_position)


func _process_praying(delta: float) -> void:
	if not is_instance_valid(target_building) or target_building.is_dead():
		if target_building != null and target_building.has_method("on_villager_praying"):
			target_building.on_villager_praying(false)
		target_building = null
		state = State.IDLE
		_prayer_timer = 0.0
		# Volta para animação idle ao parar de orar
		_set_visual_action("idle")
		return
	var b_obs: float = target_building.get_obstruction_radius()
	var dist_xz: float = Vector2(global_position.x - target_building.global_position.x, global_position.z - target_building.global_position.z).length()
	if dist_xz > b_obs + 1.9:
		_step_navigation(delta)
		_prayer_timer = 0.0
		return
	velocity = Vector3.ZERO
	_face_towards(target_building.global_position, delta)
	# Animação de oração do aldeão (mãos vazias / oração)
	_set_visual_action("pray")
	_prayer_timer += delta
	if faction == "player" and _prayer_timer > 0.5:
		GameState.add_resource("favor", 0.35 * delta)


## Mantem a unidade sobre o relevo: usa raycast fisico no terreno (camada 1) com fallback para AomTerrainRuntime.
func _snap_to_terrain(delta: float) -> void:
	if is_naval_unit():
		global_position.y = AomOfficialTables.get_active_sea_level()
		return
	var ground_y: float = AomTerrainRuntime.get_height(global_position.x, global_position.z)
	var space_state := get_world_3d().direct_space_state
	if space_state != null:
		var ray_from := Vector3(global_position.x, global_position.y + 40.0, global_position.z)
		var ray_to := Vector3(global_position.x, global_position.y - 40.0, global_position.z)
		var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1)
		query.exclude = [get_rid()]
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty():
			var collider: Object = hit.get("collider")
			if not (collider is UnitActor) and not (collider is BuildingActor):
				ground_y = float(hit["position"].y)
	if global_position.y < ground_y:
		global_position.y = ground_y
	elif global_position.y > ground_y + 0.02:
		global_position.y = maxf(ground_y, global_position.y - 14.0 * delta)


func _step_navigation(delta: float) -> void:
	var target_dest := Vector3.ZERO
	if state == State.GATHERING and is_instance_valid(target_resource):
		target_dest = target_resource.global_position
	elif state == State.FARMING and is_instance_valid(target_farm):
		target_dest = target_farm.global_position + Vector3(0.4, 0.0, 0.4)
	elif state == State.RETURNING and is_instance_valid(dropoff_building):
		target_dest = dropoff_building.global_position
	elif state == State.BUILDING and is_instance_valid(target_building):
		target_dest = target_building.global_position
	elif state == State.ATTACKING and is_instance_valid(combat_target):
		target_dest = combat_target.global_position
	elif state == State.MOVING:
		target_dest = _anchor_pos
	else:
		target_dest = _nav_agent.target_position

	# Contorno determinístico por quina de obstrução (física 2D XZ do AoM Bang! Engine — zero trepidação!)
	var next_point: Vector3 = _route_around_solid_buildings(target_dest)

	var dir: Vector3 = next_point - global_position
	dir.y = 0.0
	if dir.length_squared() < 0.002:
		velocity = Vector3.ZERO
		return
	dir = dir.normalized()
	var speed_mult: float = float(PantheonCatalog.get_formation(formation_id).get("speed_mult", 1.0))
	speed_mult *= AomTerrainRuntime.get_terrain_speed_modifier(global_position.x, global_position.z)

	var avoid_steer: Vector3 = _compute_obstacle_avoidance(dir, next_point)
	var sep: Vector3 = _compute_unit_separation()
	var move_dir: Vector3 = (dir + avoid_steer * 0.85 + sep * 0.38).normalized()
	var prev_pos := global_position
	var step_speed: float = base_speed * speed_mult * delta

	if not is_naval_unit():
		velocity = move_dir * step_speed / delta
		move_and_slide()
	else:
		velocity = move_dir * step_speed / delta
		move_and_slide()

	var actual_disp: Vector3 = global_position - prev_pos
	actual_disp.y = 0.0

	# Resolve sobreposições restantes (edge cases onde move_and_slide não separa totalmente)
	if not is_naval_unit():
		_resolve_aom_obstructions()

	# Grade real de passabilidade do RMS (terra / água / vau raso / penhasco bloqueado / gelo)
	if RmsBridge._pass_grid_w > 0:
		var prev_pcode: int = RmsBridge.get_passability(prev_pos.x, prev_pos.z)
		var pcode: int = RmsBridge.get_passability(global_position.x, global_position.z)
		if is_naval_unit():
			var new_ok: bool = (pcode == RmsRuntime.PASS_WATER or pcode == RmsRuntime.PASS_SHALLOWS)
			var prev_ok: bool = (prev_pcode == RmsRuntime.PASS_WATER or prev_pcode == RmsRuntime.PASS_SHALLOWS)
			if not new_ok and prev_ok:
				var try_x: int = RmsBridge.get_passability(global_position.x, prev_pos.z)
				var try_z: int = RmsBridge.get_passability(prev_pos.x, global_position.z)
				if try_x == RmsRuntime.PASS_WATER or try_x == RmsRuntime.PASS_SHALLOWS:
					global_position.z = prev_pos.z
				elif try_z == RmsRuntime.PASS_WATER or try_z == RmsRuntime.PASS_SHALLOWS:
					global_position.x = prev_pos.x
				else:
					var steered: bool = false
					for ang in [0.65, -0.65, 1.25, -1.25]:
						var alt_dir: Vector3 = move_dir.rotated(Vector3.UP, ang)
						var ax: float = prev_pos.x + alt_dir.x * base_speed * speed_mult * delta
						var az: float = prev_pos.z + alt_dir.z * base_speed * speed_mult * delta
						var ap: int = RmsBridge.get_passability(ax, az)
						if ap == RmsRuntime.PASS_WATER or ap == RmsRuntime.PASS_SHALLOWS:
							global_position.x = ax
							global_position.z = az
							steered = true
							break
					if not steered:
						global_position.x = prev_pos.x
						global_position.z = prev_pos.z
						velocity = Vector3.ZERO
			global_position.y = AomOfficialTables.get_active_sea_level()
		else:
			var new_blocked: bool = (pcode == RmsRuntime.PASS_WATER or pcode == RmsRuntime.PASS_CLIFF_BLOCKED)
			var prev_blocked: bool = (prev_pcode == RmsRuntime.PASS_WATER or prev_pcode == RmsRuntime.PASS_CLIFF_BLOCKED)
			if new_blocked and not prev_blocked:
				var p_x: int = RmsBridge.get_passability(global_position.x, prev_pos.z)
				var p_z: int = RmsBridge.get_passability(prev_pos.x, global_position.z)
				if p_x != RmsRuntime.PASS_WATER and p_x != RmsRuntime.PASS_CLIFF_BLOCKED:
					global_position.z = prev_pos.z
				elif p_z != RmsRuntime.PASS_WATER and p_z != RmsRuntime.PASS_CLIFF_BLOCKED:
					global_position.x = prev_pos.x
				else:
					global_position.x = prev_pos.x
					global_position.z = prev_pos.z

	_face_towards(global_position + (actual_disp.normalized() if actual_disp.length_squared() > 0.0001 else move_dir), delta)

	# Animação real AoM: "carry" ao carregar recurso de volta, "walk" ao caminhar
	var move_anim: String = "carry" if (state == State.RETURNING and carried_amount > 0.0) else "walk"
	var played_move: bool = _set_visual_action(move_anim)
	if not played_move and move_anim != "walk":
		played_move = _set_visual_action("walk")
	if played_move:
		if _visual_holder != null:
			_visual_holder.position.y = 0.0
			_visual_holder.rotation.x = 0.0
	elif _anim_player != null and is_instance_valid(_anim_player):
		_play_named_anim("andar")
	elif _visual_holder != null:
		_visual_holder.position.y = absf(sin(_anim_time * 10.5)) * 0.09
		_visual_holder.rotation.x = 0.0


func _route_around_solid_buildings(target_dest: Vector3) -> Vector3:
	if is_naval_unit():
		return target_dest
	var p0 := Vector2(global_position.x, global_position.z)
	var p1 := Vector2(target_dest.x, target_dest.z)
	var seg: Vector2 = p1 - p0
	var seg_len: float = seg.length()
	if seg_len < 0.5:
		return target_dest
	var unit_r: float = 0.65
	var best_t: float = 1.0
	var blocking_b: BuildingActor = null
	var blocking_r: float = 0.0

	for b in get_tree().get_nodes_in_group("buildings"):
		if not is_instance_valid(b) or not (b is BuildingActor):
			continue
		var ba := b as BuildingActor
		if ba.is_dead() or ba.is_non_solid():
			continue
		if ba == target_building or ba == dropoff_building or ba == combat_target:
			continue
		var r: float = ba.get_obstruction_radius() + unit_r
		var bc := Vector2(ba.global_position.x, ba.global_position.z)
		var t_hit: float = _segment_hits_aabb(p0, p1, bc - Vector2(r, r), bc + Vector2(r, r))
		if t_hit >= 0.0 and t_hit < best_t:
			best_t = t_hit
			blocking_b = ba
			blocking_r = r + 0.55

	if blocking_b == null:
		return target_dest

	# Escolhe deterministicamente a quina mais curta do AABB da construção (sem oscilar lados!)
	var c := Vector2(blocking_b.global_position.x, blocking_b.global_position.z)
	var corners: Array[Vector2] = [
		c + Vector2(-blocking_r, -blocking_r),
		c + Vector2(blocking_r, -blocking_r),
		c + Vector2(blocking_r, blocking_r),
		c + Vector2(-blocking_r, blocking_r),
	]
	var best_corner: Vector2 = corners[0]
	var best_cost: float = INF
	for cn in corners:
		var cost: float = p0.distance_to(cn) + cn.distance_to(p1)
		if p0.distance_to(cn) < 0.7:
			continue
		if cost < best_cost:
			best_cost = cost
			best_corner = cn
	return Vector3(best_corner.x, target_dest.y, best_corner.y)


func _segment_hits_aabb(p0: Vector2, p1: Vector2, bmin: Vector2, bmax: Vector2) -> float:
	var d: Vector2 = p1 - p0
	var tmin: float = 0.0
	var tmax: float = 1.0
	if absf(d.x) < 0.0001:
		if p0.x < bmin.x or p0.x > bmax.x:
			return -1.0
	else:
		var inv_x: float = 1.0 / d.x
		var tx1: float = (bmin.x - p0.x) * inv_x
		var tx2: float = (bmax.x - p0.x) * inv_x
		tmin = maxf(tmin, minf(tx1, tx2))
		tmax = minf(tmax, maxf(tx1, tx2))
	if absf(d.y) < 0.0001:
		if p0.y < bmin.y or p0.y > bmax.y:
			return -1.0
	else:
		var inv_y: float = 1.0 / d.y
		var ty1: float = (bmin.y - p0.y) * inv_y
		var ty2: float = (bmax.y - p0.y) * inv_y
		tmin = maxf(tmin, minf(ty1, ty2))
		tmax = minf(tmax, maxf(ty1, ty2))
	if tmax >= tmin and tmax > 0.0 and tmin < 1.0:
		return tmin
	return -1.0


func _resolve_aom_obstructions() -> void:
	var unit_r: float = 0.52
	# 1. Caixas de obstrução sólidas das construções (proto101x.xmb — Farm é NonSolid e ignorada)
	for b in get_tree().get_nodes_in_group("buildings"):
		if not is_instance_valid(b) or not (b is BuildingActor):
			continue
		var ba := b as BuildingActor
		if ba.is_dead() or ba.is_non_solid():
			continue
		var r: float = ba.get_obstruction_radius() + unit_r
		var dx: float = global_position.x - ba.global_position.x
		var dz: float = global_position.z - ba.global_position.z
		if absf(dx) < r and absf(dz) < r:
			var pen_x: float = r - absf(dx)
			var pen_z: float = r - absf(dz)
			if pen_x < pen_z:
				global_position.x = ba.global_position.x + (r if dx >= 0.0 else -r)
				if absf(pen_x - pen_z) < 0.35:
					global_position.z += (0.08 if dz >= 0.0 else -0.08)
			else:
				global_position.z = ba.global_position.z + (r if dz >= 0.0 else -r)
				if absf(pen_x - pen_z) < 0.35:
					global_position.x += (0.08 if dx >= 0.0 else -0.08)

	# 2. Recursos sólidos (minas de ouro e troncos de árvores) — deslize circular suave sem travar
	for res in get_tree().get_nodes_in_group("resources"):
		if not is_instance_valid(res) or not (res is ResourceNode):
			continue
		var rn := res as ResourceNode
		if rn == target_resource or rn.is_depleted() or rn.is_fauna_animal() or rn.variant in ["fish", "whale"]:
			continue
		var rr: float = (1.85 if rn.resource_kind == "gold" else 0.95) + unit_r
		var diff_x: float = global_position.x - rn.global_position.x
		var diff_z: float = global_position.z - rn.global_position.z
		var d2: float = diff_x * diff_x + diff_z * diff_z
		if d2 > 0.0001 and d2 < rr * rr:
			var dist: float = sqrt(d2)
			var push_s: float = rr / dist
			global_position.x = rn.global_position.x + diff_x * push_s
			global_position.z = rn.global_position.z + diff_z * push_s


func _compute_obstacle_avoidance(desired_dir: Vector3, _target_dest: Vector3) -> Vector3:
	var steer := Vector3.ZERO
	var right_vec := Vector3(-desired_dir.z, 0.0, desired_dir.x)

	for b in get_tree().get_nodes_in_group("buildings"):
		if not is_instance_valid(b) or not (b is BuildingActor):
			continue
		if b == target_building or b == dropoff_building or b == combat_target:
			continue
		var ba := b as BuildingActor
		var fp: float = float(PantheonCatalog.get_building_spec(ba.building_kind).get("footprint", 2.4))
		var avoid_r: float = fp * 1.15 + 1.1
		var to_obs: Vector3 = ba.global_position - global_position
		to_obs.y = 0.0
		var dist: float = to_obs.length()
		if dist > 0.05 and dist < avoid_r:
			var obs_dir: Vector3 = to_obs / dist
			if obs_dir.dot(desired_dir) > 0.1:
				if _avoid_side == 0.0:
					_avoid_side = 1.0 if right_vec.dot(obs_dir) < 0.0 else -1.0
				_avoid_timer = 0.75
				var weight: float = (avoid_r - dist) / avoid_r
				steer += (right_vec * _avoid_side - obs_dir * 0.35).normalized() * (1.2 + weight)

	for r in get_tree().get_nodes_in_group("resources"):
		if not is_instance_valid(r) or not (r is ResourceNode):
			continue
		if r == target_resource:
			continue
		var rn := r as ResourceNode
		var is_animal: bool = rn.resource_kind == "food" and rn.variant != "berry" and not (rn.variant in ["fish", "whale"])
		var avoid_r: float = 3.2 if rn.resource_kind == "gold" else (1.45 if is_animal else 2.2)
		var to_obs: Vector3 = rn.global_position - global_position
		to_obs.y = 0.0
		var dist: float = to_obs.length()
		if dist > 0.05 and dist < avoid_r:
			var obs_dir: Vector3 = to_obs / dist
			if obs_dir.dot(desired_dir) > 0.05:
				if _avoid_side == 0.0:
					_avoid_side = 1.0 if right_vec.dot(obs_dir) < 0.0 else -1.0
				_avoid_timer = 0.65
				var weight: float = (avoid_r - dist) / avoid_r
				steer += (right_vec * _avoid_side - obs_dir * 0.45).normalized() * (1.1 + weight)

	return steer


func _compute_unit_separation() -> Vector3:
	var push := Vector3.ZERO
	var count: int = 0
	for u in get_tree().get_nodes_in_group("units"):
		if u == self or not is_instance_valid(u) or not (u is Node3D):
			continue
		var diff: Vector3 = global_position - (u as Node3D).global_position
		diff.y = 0.0
		var dist: float = diff.length()
		if dist > 0.001 and dist < 1.15:
			push += diff.normalized() * ((1.15 - dist) / 1.15)
			count += 1
			if count >= 6:
				break
	return push


func _face_towards(target_pos: Vector3, delta: float) -> void:
	var dir := target_pos - global_position
	dir.y = 0.0
	if dir.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), clampf(10.0 * delta, 0.0, 1.0))


func _set_visual_action(action: String) -> bool:
	if _visual_holder != null and _visual_holder.get_child_count() > 0:
		var current: Node = _visual_holder.get_child(0)
		if current != null and current.has_meta("aom_bundle_dir"):
			var prev_action: String = String(current.get_meta("aom_action", ""))
			if ModelLibrary.switch_aom_action(_visual_holder, action):
				if prev_action != action or _anim_player == null or not is_instance_valid(_anim_player):
					_anim_player = _find_anim_player(_visual_holder)
				if _anim_player != null and is_instance_valid(_anim_player):
					var alist: PackedStringArray = _anim_player.get_animation_list()
					if alist.size() > 0:
						var cur_anim_name: String = _anim_player.current_animation if _anim_player.current_animation != "" else alist[0]
						var anim_res: Animation = _anim_player.get_animation(cur_anim_name)
						if anim_res != null and action != "death" and anim_res.loop_mode == Animation.LOOP_NONE:
							anim_res.loop_mode = Animation.LOOP_LINEAR
						if not _anim_player.is_playing() and action != "death":
							_anim_player.play(cur_anim_name)
				return true
	if _anim_player != null and is_instance_valid(_anim_player) and _anim_player.has_animation(action):
		if _anim_player.current_animation != action:
			var anim_res2: Animation = _anim_player.get_animation(action)
			if anim_res2 != null and action != "death" and anim_res2.loop_mode == Animation.LOOP_NONE:
				anim_res2.loop_mode = Animation.LOOP_LINEAR
			_anim_player.play(action)
		return true
	return false


func _animate_idle(delta: float = 0.0) -> void:
	_set_visual_action("idle")
	if _visual_holder != null:
		_visual_holder.position.y = lerpf(_visual_holder.position.y, 0.0, 0.15)
		_visual_holder.rotation.x = lerpf(_visual_holder.rotation.x, 0.0, 0.15)

	# Lógica de ociosidade aleatória (Bored) inspirada no anim.bar
	if delta > 0.0:
		_bored_timer -= delta
		if _bored_timer <= 0.0:
			_bored_timer = OlympusAnimationDirector.get_random_bored_interval()
			if _visual_holder != null:
				var tw := create_tween()
				tw.tween_property(_visual_holder, "rotation:y", _visual_holder.rotation.y + randf_range(-0.35, 0.35), 0.3)
				tw.tween_property(_visual_holder, "rotation:y", 0.0, 0.3)


func _animate_work() -> void:
	var gather_act: String = "gather"
	if is_instance_valid(target_resource):
		var r_kind: String = target_resource.resource_kind
		var is_berry: bool = r_kind == "food" and target_resource.variant == "berry"
		var is_animal: bool = r_kind == "food" and target_resource.variant != "berry" and not (target_resource.variant in ["fish", "whale"])
		if is_animal:
			gather_act = "gather_hunt"
		elif is_berry:
			gather_act = "gather_bush"
		else:
			gather_act = "gather_%s" % r_kind
	if _set_visual_action(gather_act):
		return
	if _anim_player != null and is_instance_valid(_anim_player):
		if carried_kind == "gold" or (target_resource != null and target_resource.resource_kind == "gold"):
			_play_named_anim("ouro")
		elif carried_kind == "food" or (target_resource != null and target_resource.variant in ["fish", "whale"]):
			# Barco de pesca nao tem animacao "pesca" propria no modelo GLB; usa idle (balanco no mar) como no AoM
			_play_named_anim("idle")
		else:
			_play_named_anim("madeira")
	elif _visual_holder != null:
		_visual_holder.rotation.x = sin(_anim_time * 9.5) * 0.18


func _animate_attack() -> void:
	if _set_visual_action("attack"):
		return
	if _anim_player != null and is_instance_valid(_anim_player):
		_play_named_anim("atacar")
	else:
		_animate_work()


func _rebuild_visual() -> void:
	if _visual_holder == null:
		return
	for c in _visual_holder.get_children():
		c.queue_free()
	_anim_player = null
	var mesh_root: Node3D
	# Deuses da Era T5 usam visual divino com escala e aura especiais
	if unit_kind.begins_with("zeus_") or unit_kind.begins_with("poseidon_") or unit_kind.begins_with("hades_") or \
			unit_kind.begins_with("ra_") or unit_kind.begins_with("isis_") or unit_kind.begins_with("set_") or \
			unit_kind.begins_with("thor_") or unit_kind.begins_with("odin_") or unit_kind.begins_with("loki_") or \
			unit_kind.begins_with("freyr_") or unit_kind.begins_with("kronos_") or unit_kind.begins_with("oranos_") or \
			unit_kind.begins_with("gaia_") or unit_kind.begins_with("fuxi_") or unit_kind.begins_with("nuwa_") or \
			unit_kind.begins_with("shennong_") or unit_kind.ends_with("_major") or unit_kind.ends_with("_minor"):
		mesh_root = ModelLibrary.create_divine_unit_visual(unit_kind, faction)
	else:
		var god_ctx: String = major_god
		if god_ctx == "":
			if faction == "player" and GameState != null:
				god_ctx = GameState.active_major_god
			else:
				var default_major_gods: Dictionary = {
					"greek": "zeus_major",
					"egyptian": "ra_major",
					"norse": "thor_major",
					"atlantean": "kronos_major",
					"chinese": "fuxi_major"
				}
				god_ctx = String(default_major_gods.get(pantheon_id, "zeus_major"))
		mesh_root = ModelLibrary.create_unit_visual(pantheon_id, unit_kind, faction, is_promoted_hero, god_ctx)
	_visual_holder.add_child(mesh_root)
	if role == "titan":
		_visual_holder.scale = Vector3(2.5, 2.5, 2.5)
	_anim_player = _find_anim_player(mesh_root)
	if _anim_player != null:
		var alist_init: PackedStringArray = _anim_player.get_animation_list()
		if alist_init.size() > 0:
			var a0: Animation = _anim_player.get_animation(alist_init[0])
			if a0 != null:
				a0.loop_mode = Animation.LOOP_LINEAR
			_anim_player.play(alist_init[0])
		else:
			_play_named_anim("base")


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found != null:
			return found
	return null


func _play_named_anim(keyword: String) -> void:
	if _anim_player == null:
		return
	var kw := keyword.to_lower()
	for anim_name in _anim_player.get_animation_list():
		if kw in anim_name.to_lower():
			if _anim_player.current_animation != anim_name:
				var anim: Animation = _anim_player.get_animation(anim_name)
				if anim != null and anim.loop_mode == Animation.LOOP_NONE:
					anim.loop_mode = Animation.LOOP_LINEAR
				_anim_player.play(anim_name)
			return


func _divine_display_name(god_kind: String) -> String:
	var base: String = god_kind.replace("_major", "").replace("_minor", "")
	var parts: PackedStringArray = base.split("_")
	var result: String = ""
	for p in parts:
		if p != "":
			result += p.substr(0, 1).to_upper() + p.substr(1) + " "
	return result.strip_edges()


func _die() -> void:
	if _dead:
		return
	_dead = true
	_release_farm()
	AudioDirector.play_sfx_3d("unit_death", global_position, pantheon_id)
	if faction == "player":
		GameState.add_population_used(-pop_cost)
	if role == "titan":
		GameState.record_titan_defeated(faction)
	if GameState.selected_entities.has(self):
		var remaining: Array = GameState.selected_entities.duplicate()
		remaining.erase(self)
		GameState.set_selection(remaining)
	queue_free()


func _update_carry_visual(visible_flag: bool) -> void:
	if _carry_crate == null:
		return
	for ch in _carry_crate.get_children():
		ch.queue_free()
	_carry_crate.mesh = null
	var show_carry: bool = visible_flag and state == State.RETURNING
	_carry_crate.visible = show_carry
	if not show_carry:
		return
	if carried_kind == "wood":
		var log_mat := StandardMaterial3D.new()
		log_mat.albedo_color = Color("#6b4423")
		log_mat.roughness = 0.88
		for offset in [Vector3(-0.09, 0.0, 0.0), Vector3(0.09, 0.0, 0.0), Vector3(0.0, 0.11, 0.0)]:
			var log_mi := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.075
			cyl.bottom_radius = 0.075
			cyl.height = 0.56
			log_mi.mesh = cyl
			log_mi.material_override = log_mat
			log_mi.rotation_degrees = Vector3(0.0, 0.0, 90.0)
			log_mi.position = offset
			_carry_crate.add_child(log_mi)
		return
	if carried_kind == "gold":
		var gold_mat := StandardMaterial3D.new()
		gold_mat.albedo_color = Color("#facc15")
		gold_mat.metallic = 0.82
		gold_mat.roughness = 0.28
		var nugget := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.20
		sph.height = 0.34
		nugget.mesh = sph
		nugget.material_override = gold_mat
		_carry_crate.add_child(nugget)
		return
	var res_path: String = "res://models/civilizations/greek/villager_greek/accessories/attachments_a_resource_grain.glb"
	if ResourceLoader.exists(res_path):
		var ps := ResourceLoader.load(res_path) as PackedScene
		if ps != null:
			var inst := ps.instantiate() as Node3D
			if inst != null:
				inst.scale = Vector3.ONE * 0.85
				_carry_crate.add_child(inst)


func _find_nearest_town_center() -> BuildingActor:
	var best: BuildingActor = null
	var best_d: float = INF
	var group_name: String = "faction_player" if faction == "player" else "faction_enemy"
	for node in get_tree().get_nodes_in_group(group_name):
		if not (node is BuildingActor):
			continue
		var bld := node as BuildingActor
		if not bld.is_constructed:
			continue
		var accepts: bool = (bld.building_kind == "town_center")
		if unit_kind == "fishing_ship":
			accepts = (bld.building_kind == "dock")
		elif not accepts:
			var spec: Dictionary = PantheonCatalog.get_building_spec(bld.building_kind)
			var dropoffs: Array = spec.get("dropoff_resources", [])
			if not carried_kind.is_empty() and dropoffs.has(carried_kind):
				accepts = true
			elif carried_kind == "food" and bld.building_kind == "granary":
				accepts = true
			elif (carried_kind == "wood" or carried_kind == "gold") and bld.building_kind == "storehouse":
				accepts = true
		if accepts:
			var d: float = global_position.distance_squared_to(bld.global_position)
			if d < best_d:
				best_d = d
				best = bld
	if best != null or unit_kind == "fishing_ship":
		return best
	# Fallback para player_town_centers
	for node in get_tree().get_nodes_in_group("player_town_centers"):
		if node is BuildingActor and (node as BuildingActor).is_constructed:
			var bld := node as BuildingActor
			var d: float = global_position.distance_squared_to(bld.global_position)
			if d < best_d:
				best_d = d
				best = bld
	return best


func _find_nearest_resource(kind: String) -> ResourceNode:
	if kind.is_empty():
		return null
	var best: ResourceNode = null
	var best_d: float = INF
	for node in get_tree().get_nodes_in_group("resources"):
		if node is ResourceNode and (node as ResourceNode).resource_kind == kind and (node as ResourceNode).remaining > 0.0:
			var res_node := node as ResourceNode
			var is_aquatic_res: bool = res_node.variant in ["fish", "whale"]
			if unit_kind == "fishing_ship" and not is_aquatic_res:
				continue
			if unit_kind != "fishing_ship" and is_aquatic_res:
				continue
			var d: float = global_position.distance_squared_to(res_node.global_position)
			if d < best_d:
				best_d = d
				best = res_node
	return best


func _resource_label(kind: String) -> String:
	match kind:
		"food":
			return "Alimento"
		"gold":
			return "Ouro"
		"wood":
			return "Madeira"
		_:
			return "Recurso"


func _setup_hp_bar(height_y: float) -> void:
	var bg_mesh := BoxMesh.new()
	bg_mesh.size = Vector3(1.25, 0.12, 0.08)
	var bg_mat := StandardMaterial3D.new()
	bg_mat.albedo_color = Color("#0f172a")
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hp_bar_bg = MeshInstance3D.new()
	_hp_bar_bg.mesh = bg_mesh
	_hp_bar_bg.material_override = bg_mat
	_hp_bar_bg.position = Vector3(0.0, height_y, 0.0)
	_hp_bar_bg.visible = false
	add_child(_hp_bar_bg)

	var fill_mesh := BoxMesh.new()
	fill_mesh.size = Vector3(1.20, 0.09, 0.10)
	var fill_mat := StandardMaterial3D.new()
	fill_mat.albedo_color = Color("#22c55e") if faction == "player" else Color("#ef4444")
	fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_hp_bar_fill = MeshInstance3D.new()
	_hp_bar_fill.mesh = fill_mesh
	_hp_bar_fill.material_override = fill_mat
	_hp_bar_bg.add_child(_hp_bar_fill)


func _update_hp_bar() -> void:
	if _hp_bar_bg == null or _hp_bar_fill == null:
		return
	var ratio: float = clampf(float(current_hp) / maxf(1.0, float(max_hp)), 0.0, 1.0)
	_hp_bar_bg.visible = ratio < 0.99
	_hp_bar_fill.scale.x = maxf(0.02, ratio)
	_hp_bar_fill.position.x = -(1.0 - ratio) * 0.60


func _create_ring(radius: float, col: Color) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _sel_circle_tex
	mat.albedo_color = col
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var inst := MeshInstance3D.new()
	inst.mesh = plane
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.05, 0.0)
	return inst


func _setup_mythic_ability(is_divine: bool) -> void:
	special_auto_cast = true
	if role == "titan":
		special_ability_id = "titan_slam"
		special_ability_name = "Esmagamento Titânico"
		special_ability_cooldown = 12.0
		special_ability_damage = 180.0
		special_ability_range = 7.0
	elif is_divine:
		special_ability_id = "divine_wrath"
		special_ability_name = "Fúria Divina"
		special_ability_cooldown = 15.0
		special_ability_damage = 220.0
		special_ability_range = 6.5
	else:
		match pantheon_id:
			"greek":
				special_ability_id = "bull_charge"
				special_ability_name = "Investida Taurina"
				special_ability_cooldown = 10.0
				special_ability_damage = 75.0
				special_ability_range = 4.5
			"egyptian":
				special_ability_id = "jackal_leap"
				special_ability_name = "Salto de Anúbis"
				special_ability_cooldown = 8.5
				special_ability_damage = 60.0
				special_ability_range = 5.5
			"norse":
				special_ability_id = "valkyrie_heal"
				special_ability_name = "Bênção Divina"
				special_ability_cooldown = 12.0
				special_ability_damage = 50.0
				special_ability_range = 5.0
			"atlantean":
				special_ability_id = "clay_slam"
				special_ability_name = "Impacto Argiloso"
				special_ability_cooldown = 11.0
				special_ability_damage = 70.0
				special_ability_range = 4.0
			"chinese":
				special_ability_id = "celestial_roar"
				special_ability_name = "Rugido Celestial"
				special_ability_cooldown = 10.0
				special_ability_damage = 65.0
				special_ability_range = 5.0
			_:
				special_ability_id = "mythic_strike"
				special_ability_name = "Golpe Mítico"
				special_ability_cooldown = 10.0
				special_ability_damage = 60.0
				special_ability_range = 4.5

	special_ability_timer = 2.0  # pequeno delay inicial antes do primeiro uso


func _update_ability_ring() -> void:
	if _ability_ring == null or _dead:
		return
	if special_ability_id.is_empty():
		_ability_ring.visible = false
		return
	_ability_ring.visible = true
	var mat := _ability_ring.material_override as StandardMaterial3D
	if mat != null:
		if special_ability_timer <= 0.0:
			mat.albedo_color = Color(1.0, 0.88, 0.2, 0.95)
			mat.emission = Color(1.0, 0.88, 0.2)
			mat.emission_energy_multiplier = 2.2
			_ability_ring.scale = Vector3.ONE
		else:
			var progress: float = clampf(1.0 - (special_ability_timer / maxf(0.1, special_ability_cooldown)), 0.25, 1.0)
			mat.albedo_color = Color(0.3, 0.6, 1.0, 0.35)
			mat.emission = Color(0.2, 0.5, 0.9)
			mat.emission_energy_multiplier = 0.6 * progress
			_ability_ring.scale = Vector3(progress, 1.0, progress)


func toggle_special_auto_cast() -> bool:
	special_auto_cast = not special_auto_cast
	if faction == "player":
		GameState.notify("%s Auto-Cast: %s" % [special_ability_name, "ATIVADO" if special_auto_cast else "DESATIVADO"], false)
	return special_auto_cast


func cast_special_ability() -> bool:
	if special_ability_id.is_empty() or special_ability_timer > 0.0 or _dead:
		return false
	special_ability_timer = special_ability_cooldown
	_update_ability_ring()

	AudioDirector.play_sfx_3d("divine_power", global_position, pantheon_id)
	var target_pos: Vector3 = combat_target.global_position if is_instance_valid(combat_target) else global_position

	match special_ability_id:
		"bull_charge":
			_area_divine_damage(target_pos, 3.5, special_ability_damage)
			if faction == "player":
				GameState.notify("Minotauro desferiu Investida Taurina com Dano Divino!", false)
		"jackal_leap":
			if is_instance_valid(combat_target) and combat_target.has_method("take_damage"):
				combat_target.take_damage(special_ability_damage, faction, pantheon_id, "divine", int(get_meta("team_id", -1)))
			if faction == "player":
				GameState.notify("Anubita desferiu Salto Letal Divino!", false)
		"valkyrie_heal":
			_area_heal_allies(global_position, 5.0, 60)
			_area_divine_damage(global_position, 4.0, special_ability_damage * 0.7)
			if faction == "player":
				GameState.notify("Valquíria conjurou Bênção Restauradora e Onda Divina!", false)
		"clay_slam":
			_area_divine_damage(target_pos, 4.0, special_ability_damage)
			if faction == "player":
				GameState.notify("Prometeano desferiu Impacto Argiloso!", false)
		"celestial_roar":
			_area_divine_damage(global_position, 5.5, special_ability_damage)
			if faction == "player":
				GameState.notify("Qilin liberou Rugido Divino Celestial!", false)
		"divine_wrath":
			_area_divine_damage(target_pos, 7.0, special_ability_damage)
			if faction == "player":
				GameState.notify("Presença Divina manifestou Fúria Celestial!", false)
		"titan_slam":
			_area_divine_damage(target_pos, 8.0, special_ability_damage)
			if faction == "player":
				GameState.notify("Titã desferiu ESMAGAMENTO TITÂNICO!", true)
		_:
			_area_divine_damage(target_pos, 3.5, special_ability_damage)

	return true


func _area_divine_damage(epicenter: Vector3, radius: float, amount: float) -> void:
	var enemy_group: String = "faction_enemy" if faction == "player" else "faction_player"
	var r2: float = radius * radius
	for node in get_tree().get_nodes_in_group(enemy_group):
		if not is_instance_valid(node):
			continue
		var d2: float = epicenter.distance_squared_to(node.global_position)
		if d2 <= r2 and node.has_method("take_damage"):
			node.take_damage(amount, faction, pantheon_id, "divine", int(get_meta("team_id", -1)))


func _area_heal_allies(epicenter: Vector3, radius: float, heal_amount: int) -> void:
	var ally_group: String = "faction_player" if faction == "player" else "faction_enemy"
	var r2: float = radius * radius
	for node in get_tree().get_nodes_in_group(ally_group):
		if not is_instance_valid(node) or node == self:
			continue
		if node is UnitActor and not node.is_dead():
			if epicenter.distance_squared_to(node.global_position) <= r2:
				node.current_hp = mini(node.max_hp, node.current_hp + heal_amount)
				node._update_hp_bar()


func _attach_colossus_zeus_sword_and_grip(visual_root: Node3D) -> void:
	var skel: Skeleton3D = _find_skeleton_recursive(visual_root)
	if skel == null:
		return
	var hand_idx: int = skel.find_bone("hand_r")
	if hand_idx >= 0:
		var att := BoneAttachment3D.new()
		att.name = "ZeusColossusSwordAttach"
		att.bone_name = "hand_r"
		skel.add_child(att)

		var sword := Node3D.new()
		sword.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		att.add_child(sword)

		var gold := StandardMaterial3D.new()
		gold.albedo_color = Color(0.95, 0.78, 0.22)
		gold.metallic = 0.85
		gold.roughness = 0.25
		var blade_mat := StandardMaterial3D.new()
		blade_mat.albedo_color = Color(0.75, 0.92, 1.0)
		blade_mat.metallic = 0.9
		blade_mat.emission_enabled = true
		blade_mat.emission = Color(0.3, 0.75, 1.0)
		blade_mat.emission_energy_multiplier = 1.2

		var grip := MeshInstance3D.new()
		var gm := CylinderMesh.new()
		gm.top_radius = 0.015
		gm.bottom_radius = 0.015
		gm.height = 0.14
		grip.mesh = gm
		grip.material_override = gold
		sword.add_child(grip)

		var guard := MeshInstance3D.new()
		var gdm := BoxMesh.new()
		gdm.size = Vector3(0.12, 0.02, 0.03)
		guard.mesh = gdm
		guard.position = Vector3(0.0, 0.07, 0.0)
		guard.material_override = gold
		sword.add_child(guard)

		var blade := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.045, 0.48, 0.012)
		blade.mesh = bm
		blade.position = Vector3(0.0, 0.32, 0.0)
		blade.material_override = blade_mat
		sword.add_child(blade)

	# Fechar os dedos das mãos (hand_r e hand_l)
	for b_idx in range(skel.get_bone_count()):
		var bname: String = skel.get_bone_name(b_idx).to_lower()
		if "index" in bname or "middle" in bname or "ring" in bname or "pinky" in bname or "thumb" in bname:
			var q: Quaternion = Quaternion.from_euler(Vector3(0.95, 0.0, 0.0))
			skel.set_bone_pose_rotation(b_idx, q)


func _find_skeleton_recursive(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for c in node.get_children():
		var found: Skeleton3D = _find_skeleton_recursive(c)
		if found != null:
			return found
	return null


func _spawn_zeus_bolt_fx(target_pos: Vector3) -> void:
	if not is_instance_valid(get_parent()):
		return
	var bolt := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14
	cm.bottom_radius = 0.05
	cm.height = 14.0
	bolt.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.75, 0.95, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.88, 1.0)
	mat.emission_energy_multiplier = 4.0
	var bolt_tex_path: String = "res://models/civilizations/greek/avatar_zeus/textures/sfx_g_lightning_bolt.png"
	var bolt_tex: Texture2D = load(bolt_tex_path) as Texture2D if ResourceLoader.exists(bolt_tex_path) else null
	if bolt_tex != null:
		mat.albedo_texture = bolt_tex
		mat.emission_texture = bolt_tex
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bolt.material_override = mat
	get_parent().add_child(bolt)
	bolt.global_position = target_pos + Vector3(0.0, 7.0, 0.0)
	var tw: Tween = create_tween()
	tw.tween_property(bolt, "scale:x", 0.05, 0.35)
	tw.parallel().tween_property(bolt, "scale:z", 0.05, 0.35)
	tw.tween_callback(bolt.queue_free)


func _attach_zeus_god_head_and_armor(visual_root: Node3D) -> void:
	var gear := Node3D.new()
	gear.name = "ZeusGodGear"
	visual_root.add_child(gear)

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.86, 0.70, 0.56)
	var beard_mat := StandardMaterial3D.new()
	beard_mat.albedo_color = Color(0.95, 0.96, 1.0)
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.96, 0.78, 0.22)
	gold_mat.metallic = 0.85
	gold_mat.roughness = 0.25
	var cape_mat := StandardMaterial3D.new()
	cape_mat.albedo_color = Color(0.10, 0.28, 0.78)
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.4, 0.92, 1.0)
	eye_mat.emission_enabled = true
	eye_mat.emission = Color(0.35, 0.88, 1.0)
	eye_mat.emission_energy_multiplier = 2.2

	# Cabeça humana (substitui o capuz escuro)
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.16
	hm.height = 0.34
	head.mesh = hm
	head.position = Vector3(0.0, 1.56, 0.02)
	head.material_override = skin_mat
	gear.add_child(head)

	# Olhos brilhantes em azul elétrico
	for sx in [-0.055, 0.055]:
		var eye := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.022
		eye.mesh = em
		eye.position = Vector3(sx, 1.58, 0.145)
		eye.material_override = eye_mat
		gear.add_child(eye)

	# Cabelos brancos e barba longa de Zeus
	var hair := MeshInstance3D.new()
	var hrm := SphereMesh.new()
	hrm.radius = 0.175
	hair.mesh = hrm
	hair.position = Vector3(0.0, 1.62, -0.02)
	hair.material_override = beard_mat
	gear.add_child(hair)

	var beard := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.11
	bm.bottom_radius = 0.03
	bm.height = 0.26
	beard.mesh = bm
	beard.position = Vector3(0.0, 1.38, 0.10)
	beard.material_override = beard_mat
	gear.add_child(beard)

	# Coroa de louros dourada
	var crown := MeshInstance3D.new()
	var cm := TorusMesh.new()
	cm.inner_radius = 0.14
	cm.outer_radius = 0.18
	crown.mesh = cm
	crown.position = Vector3(0.0, 1.69, 0.01)
	crown.rotation_degrees = Vector3(-12.0, 0.0, 0.0)
	crown.material_override = gold_mat
	gear.add_child(crown)

	# Ombreiras olímpicas douradas
	for sx in [-0.28, 0.28]:
		var pauldron := MeshInstance3D.new()
		var pm := SphereMesh.new()
		pm.radius = 0.13
		pauldron.mesh = pm
		pauldron.scale = Vector3(1.2, 0.75, 1.1)
		pauldron.position = Vector3(sx, 1.32, 0.0)
		pauldron.material_override = gold_mat
		gear.add_child(pauldron)

	# Peitoral dourado + emblema de raio
	var chest := MeshInstance3D.new()
	var chm := BoxMesh.new()
	chm.size = Vector3(0.36, 0.34, 0.22)
	chest.mesh = chm
	chest.position = Vector3(0.0, 1.18, 0.02)
	chest.material_override = gold_mat
	gear.add_child(chest)

	# Manto azul royal nas costas
	var cape := MeshInstance3D.new()
	var cpm := BoxMesh.new()
	cpm.size = Vector3(0.46, 0.95, 0.05)
	cape.mesh = cpm
	cape.position = Vector3(0.0, 0.92, -0.16)
	cape.rotation_degrees = Vector3(10.0, 0.0, 0.0)
	cape.material_override = cape_mat
	gear.add_child(cape)

	# Arma: Raio Mestre de Zeus (Cetro dourado + ponta de raio elétrico)
	var weapon := Node3D.new()
	weapon.name = "ZeusMasterBolt"
	weapon.position = Vector3(0.36, 1.05, 0.22)
	weapon.rotation_degrees = Vector3(15.0, 0.0, -8.0)
	gear.add_child(weapon)

	var shaft := MeshInstance3D.new()
	var shm := CylinderMesh.new()
	shm.top_radius = 0.025
	shm.bottom_radius = 0.025
	shm.height = 1.25
	shaft.mesh = shm
	shaft.material_override = gold_mat
	weapon.add_child(shaft)

	for i in range(3):
		var seg := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.06, 0.22, 0.06)
		seg.mesh = sm
		seg.position = Vector3(0.04 if i % 2 == 0 else -0.04, 0.70 + i * 0.16, 0.0)
		seg.rotation_degrees = Vector3(0.0, 0.0, 28.0 if i % 2 == 0 else -28.0)
		seg.material_override = eye_mat
		weapon.add_child(seg)


func _get_handicap_multiplier() -> float:
	if not MultiplayerManager.is_multiplayer_active:
		return 1.0
	if String(GameState.match_settings.get("handicap_mode", "normal")) != "free":
		return 1.0
	var team_id: int = int(get_meta("team_id", GameState.local_team_id if faction == "player" else -1))
	var player_data: Dictionary = {}
	for candidate: Dictionary in MultiplayerManager.connected_players.values():
		if int(candidate.get("team_id", -1)) == team_id:
			player_data = candidate
			break
	if player_data.is_empty() and faction == "player":
		player_data = MultiplayerManager.local_player_info
	if player_data.is_empty():
		var ai_slots: Dictionary = MultiplayerManager.match_config.get("ai_slots", {})
		for ai_info: Dictionary in ai_slots.values():
			if int(ai_info.get("team_id", -1)) == team_id:
				player_data = ai_info
				break
	return clampf(float(player_data.get("handicap_percent", 100.0)) / 100.0, 0.0, 5.0)

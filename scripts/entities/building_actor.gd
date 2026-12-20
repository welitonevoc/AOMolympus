class_name BuildingActor
extends StaticBody3D
## Construcao jogavel (Fase 3): evolucao T1->T5 (jogador e IA), fila multi-unidades,
## defesa autonoma de flechas (Centro Urbano, Torre e Fortaleza), raio de visao (Fog of War),
## dano/vida e tochas noturnas.

signal training_completed(building: Node, unit_kind: String, spawn_pos: Vector3)
signal construction_finished(building: Node)
signal projectile_requested(start_pos: Vector3, target: Node3D, damage: float, faction: String, pantheon: String, kind: String)
signal building_destroyed(building: Node)

# Textura original do AoM: shadow select circle (decal projetado no chao sob edificios selecionados)
var _sel_circle_tex: Texture2D = load("res://assets/textures/misc/shadow select circle 128x128.png")

## Raios de obstrução oficiais de /sdcard/aom/data/data2.bar (proto101x.xmb: ObstructionRadiusX/Z).
## Farm tem flag NonSolid (0.0 -> unidades caminham sobre a plantação!).
const AOM_OBSTRUCTION_RADIUS: Dictionary = {
	"farm": 0.0,
	"tower": 1.0,
	"wall": 1.0,
	"mirror_tower": 1.2,
	"house": 2.0,
	"storehouse": 2.0,
	"granary": 2.0,
	"monument": 2.0,
	"sky_passage": 2.2,
	"armory": 3.2,
	"barracks": 3.4,
	"archery": 3.4,
	"stable": 3.4,
	"market": 3.4,
	"dock": 3.6,
	"shrine": 3.8,
	"divine_altar": 4.0,
	"town_center": 4.4,
	"temple": 4.4,
	"fortress": 4.6,
	"titan_gate": 4.6,
	"wonder": 5.0,
}

var faction: String = "player"
var pantheon_id: String = "greek"
var building_kind: String = "town_center"
var net_id: int = 0
var age_tier: int = 1
var is_constructed: bool = true
var build_progress: float = 1.0
var build_duration: float = 10.0
var assigned_farmer: Node = null
var _farm_stage: int = 0

var max_hp: int = 1000
var current_hp: int = 1000
var armor: float = 0.25
var vision_radius: float = 14.0

var training_queue: Array[String] = []
var training_elapsed: float = 0.0
var has_rally_point: bool = false
var rally_point: Vector3 = Vector3.ZERO
var _rally_banner: Node3D = null


func set_rally_point(world_pos: Vector3) -> void:
	has_rally_point = true
	rally_point = world_pos
	if _rally_banner == null or not is_instance_valid(_rally_banner):
		_rally_banner = Node3D.new()
		_rally_banner.name = "RallyBanner"
		var pole := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.05
		cyl.bottom_radius = 0.06
		cyl.height = 2.6
		pole.mesh = cyl
		pole.position.y = 1.3
		var pole_mat := StandardMaterial3D.new()
		pole_mat.albedo_color = Color("#d4af37")
		pole.material_override = pole_mat
		_rally_banner.add_child(pole)
		var flag := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.9, 0.55, 0.06)
		flag.mesh = box
		flag.position = Vector3(0.45, 2.25, 0.0)
		var flag_mat := StandardMaterial3D.new()
		flag_mat.albedo_color = Color("#2563eb")
		flag_mat.emission_enabled = true
		flag_mat.emission = Color("#1d4ed8")
		flag_mat.emission_energy_multiplier = 0.5
		flag.material_override = flag_mat
		_rally_banner.add_child(flag)
		if get_parent() != null:
			get_parent().add_child(_rally_banner)
	_rally_banner.global_position = world_pos
	_rally_banner.visible = true
var _attack_timer: float = 0.0
var _anim_time: float = 0.0
var _pop_granted: bool = false
var _selected: bool = false
var _dead: bool = false

var _visual_holder: Node3D = null
var _selection_ring: MeshInstance3D
var _night_torch: OmniLight3D
var _hp_bar_bg: MeshInstance3D
var _hp_bar_fill: MeshInstance3D


func setup(p_pantheon: String, p_kind: String, p_age: int, starts_complete: bool = true, p_faction: String = "player") -> void:
	faction = p_faction
	pantheon_id = p_pantheon
	building_kind = p_kind
	age_tier = clampi(p_age, 1, 5)
	is_constructed = starts_complete
	build_progress = 1.0 if starts_complete else 0.08
	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
	build_duration = float(spec["build_time"])
	vision_radius = float(spec.get("vision_radius", 14.0))
	max_hp = PantheonCatalog.get_building_max_hp(building_kind, age_tier)
	current_hp = max_hp if starts_complete else maxi(80, int(float(max_hp) * 0.2))


func _ready() -> void:
	add_to_group("buildings")
	add_to_group("faction_%s" % faction)
	if building_kind == "town_center":
		add_to_group("town_centers")
		if faction == "player":
			add_to_group("player_town_centers")
		else:
			add_to_group("enemy_town_centers")
	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
	var fp: float = float(spec["footprint"])
	var obs_r: float = get_obstruction_radius()

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	if is_non_solid():
		# Fazenda oficial AoM (flag NonSolid): camada 8 clicável sem bloquear unidades caminhando sobre o cultivo!
		collision_layer = 8
		collision_mask = 0
		box.size = Vector3(5.6, 0.35, 5.6)
		shape.shape = box
		shape.position = Vector3(0.0, 0.18, 0.0)
	else:
		collision_layer = 4
		collision_mask = 0
		box.size = Vector3(obs_r * 2.0, 3.2, obs_r * 2.0)
		shape.shape = box
		shape.position = Vector3(0.0, 1.6, 0.0)
	add_child(shape)

	_visual_holder = Node3D.new()
	_visual_holder.name = "VisualHolder"
	add_child(_visual_holder)

	var ring_col: Color = MultiplayerManager.get_faction_color(faction) if MultiplayerManager.is_multiplayer_active else (Color("#38bdf8") if faction == "player" else Color("#ef4444"))
	_selection_ring = _create_ring(fp * 0.92, ring_col)
	_selection_ring.visible = false
	add_child(_selection_ring)

	_night_torch = OmniLight3D.new()
	_night_torch.position = Vector3(0.0, 2.8, fp * 0.55)
	_night_torch.light_color = Color("#ffae52")
	_night_torch.light_energy = 2.6 if building_kind in ["town_center", "fortress"] else 1.8
	_night_torch.omni_range = 14.0 if building_kind in ["town_center", "fortress"] else 10.0
	_night_torch.visible = GameState.is_night
	add_child(_night_torch)

	_setup_hp_bar(4.6 if building_kind in ["town_center", "fortress", "tower"] else 3.4)
	_rebuild_visual(false)
	_apply_construction_visual()

	if is_constructed and faction == "player":
		_grant_population_once()

	if faction == "player":
		GameState.age_changed.connect(_on_age_changed)
	else:
		GameState.enemy_age_changed.connect(_on_age_changed)
	GameState.lighting_changed.connect(_on_lighting_changed)


func _process(delta: float) -> void:
	if _dead or not is_constructed:
		return
	_update_gate_animation(delta)

	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)

	if faction == "player":
		var favor_rate: float = float(spec.get("favor_rate", 0.0))
		if favor_rate > 0.0:
			GameState.add_resource("favor", favor_rate * (1.0 + float(age_tier - 1) * 0.15) * delta)

	if training_queue.size() > 0:
		var next_unit: String = training_queue[0]
		var u_spec: Dictionary = PantheonCatalog.get_unit_spec(pantheon_id, next_unit)
		var duration: float = float(u_spec.get("train_time", 6.0))
		training_elapsed += delta
		if training_elapsed >= duration:
			training_elapsed = 0.0
			training_queue.remove_at(0)
			var spawn_offset := Vector3(randf_range(-1.6, 1.6), 0.0, float(spec["footprint"]) + 1.55)
			training_completed.emit(self, next_unit, global_position + spawn_offset)

	var atk_dmg: float = float(spec.get("attack_damage", 0.0))
	if atk_dmg > 0.0 and GameState.nomad_ceasefire_timer <= 0.0:
		_attack_timer = maxf(0.0, _attack_timer - delta)
		if _attack_timer <= 0.0:
			var atk_range: float = float(spec.get("attack_range", 13.0)) + float(age_tier - 1) * 0.8
			var target := _find_nearest_enemy_unit(atk_range)
			if target != null:
				var scaled_dmg: float = atk_dmg * (1.0 + float(age_tier - 1) * 0.18)
				var fire_origin := global_position + Vector3(0.0, 3.8, 0.0)
				projectile_requested.emit(fire_origin, target, scaled_dmg, faction, pantheon_id, "arrow")
				_attack_timer = float(spec.get("attack_cooldown", 1.2))

	# Animação contínua estilo AoM original para o Centro da Cidade
	if building_kind == "town_center":
		_anim_time += delta
		var is_training: bool = training_queue.size() > 0
		if _night_torch != null and is_instance_valid(_night_torch):
			var base_energy: float = 2.6 if is_training else 2.2
			var pulse_speed: float = 6.0 if is_training else 2.5
			var pulse_amp: float = 0.55 if is_training else 0.18
			_night_torch.light_energy = base_energy + sin(_anim_time * pulse_speed) * pulse_amp
		if _visual_holder != null and is_instance_valid(_visual_holder):
			if is_training:
				var s: float = 1.0 + sin(_anim_time * 4.5) * 0.008
				_visual_holder.scale = Vector3(1.0, s, 1.0)
			elif _visual_holder.scale != Vector3.ONE:
				_visual_holder.scale = Vector3.ONE


func get_vision_radius() -> float:
	return vision_radius


func advance_construction(amount_seconds: float) -> bool:
	if is_constructed:
		return true
	build_progress = minf(1.0, build_progress + amount_seconds / maxf(1.0, build_duration))
	current_hp = mini(max_hp, maxi(current_hp, int(float(max_hp) * build_progress)))
	_apply_construction_visual()
	_update_hp_bar()
	if build_progress >= 1.0:
		is_constructed = true
		current_hp = max_hp
		if faction == "player":
			_grant_population_once()
		construction_finished.emit(self)
		AudioDirector.play_sfx_3d("build_done", global_position, pantheon_id)
		GameState.notify("%s concluido!" % get_display_name(), false)
		return true
	return false


func heal(amount: float) -> void:
	if _dead or amount <= 0.0:
		return
	current_hp = mini(max_hp, current_hp + int(round(amount)))
	_update_hp_bar()


func queue_unit(unit_kind: String) -> bool:
	if faction != "player" or not is_constructed:
		return false
	var allowed: Array[String] = PantheonCatalog.get_trainable_units(building_kind)
	if not allowed.has(unit_kind):
		return false
	var u_spec: Dictionary = PantheonCatalog.get_unit_spec(pantheon_id, unit_kind)
	var req_age: int = int(u_spec.get("min_age", 1))
	if GameState.current_age < req_age:
		GameState.notify("%s requer Era %d." % [u_spec["display_name"], req_age], true)
		return false

	var queued_pop: int = 0
	for qk in training_queue:
		queued_pop += int(PantheonCatalog.get_unit_spec(pantheon_id, qk).get("pop", 1))
	var pop_cost: int = int(u_spec.get("pop", 1))
	if not GameState.has_population_room(queued_pop + pop_cost):
		GameState.notify("Populacao insuficiente! Construa uma Casa.", true)
		return false
	if not GameState.spend_resources(u_spec["cost"]):
		return false

	training_queue.append(unit_kind)
	GameState.notify("%s na fila (%d)." % [u_spec["display_name"], training_queue.size()], false)
	return true


func queue_villager() -> bool:
	return queue_unit("villager")


func take_damage(amount: float, attacker_faction: String, attacker_pantheon: String = "", damage_type: String = "hack", attacker_team_id: int = -1) -> void:
	if _dead or attacker_faction == faction or (attacker_team_id > 0 and int(get_meta("team_id", -1)) == attacker_team_id):
		return
	if GameState.nomad_ceasefire_timer > 0.0 and attacker_faction in ["player", "enemy"]:
		return
	var final_dmg: int = maxi(1, int(round(amount)))
	current_hp = maxi(0, current_hp - final_dmg)
	_update_hp_bar()
	_update_damage_fire_vfx()
	if faction == "player":
		GameState.notify_player_under_attack(global_position, building_kind)
	if attacker_faction == "player" and attacker_pantheon == "norse":
		GameState.add_resource("favor", 0.25)
	if current_hp <= 0:
		_die()


var _fire_vfx: GPUParticles3D = null


func _update_damage_fire_vfx() -> void:
	var hp_ratio: float = float(current_hp) / maxf(1.0, float(max_hp))
	if hp_ratio >= 0.65 or _dead:
		if _fire_vfx != null and is_instance_valid(_fire_vfx):
			_fire_vfx.emitting = false
		return
	if _fire_vfx == null or not is_instance_valid(_fire_vfx):
		_fire_vfx = GPUParticles3D.new()
		_fire_vfx.name = "BuildingFireVFX"
		_fire_vfx.amount = 18
		_fire_vfx.lifetime = 0.85
		_fire_vfx.position = Vector3(0.0, 1.4, 0.0)
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pmat.emission_box_extents = Vector3(1.6, 0.6, 1.6)
		pmat.direction = Vector3(0.0, 1.0, 0.0)
		pmat.spread = 18.0
		pmat.initial_velocity_min = 1.6
		pmat.initial_velocity_max = 3.2
		pmat.gravity = Vector3(0.0, 1.2, 0.0)
		pmat.scale_min = 0.45
		pmat.scale_max = 1.15
		pmat.color = Color(1.0, 0.42, 0.08, 0.9)
		_fire_vfx.process_material = pmat
		var mesh := SphereMesh.new()
		mesh.radius = 0.32
		mesh.height = 0.64
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.48, 0.1, 0.85)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mesh.material = mat
		_fire_vfx.draw_pass_1 = mesh
		add_child(_fire_vfx)
	_fire_vfx.emitting = true
	_fire_vfx.amount = 28 if hp_ratio < 0.35 else 16


func is_dead() -> bool:
	return _dead


func is_non_solid() -> bool:
	return building_kind == "farm" or building_kind == "gate"


var _gate_door_l: Node3D = null
var _gate_door_r: Node3D = null
var _gate_open_amount: float = 0.0


func convert_to_gate() -> void:
	building_kind = "gate"
	set_meta("is_gate", true)
	_gate_door_l = null
	_gate_door_r = null
	if _visual_holder != null:
		for ch in _visual_holder.get_children():
			ch.queue_free()
		var gate_glb: String = "res://models/civilizations/%s/cidade/gate/gate_base.glb" % pantheon_id
		if ResourceLoader.exists(gate_glb):
			var ps: PackedScene = ResourceLoader.load(gate_glb) as PackedScene
			if ps != null:
				var inst := ps.instantiate() as Node3D
				if inst != null:
					_visual_holder.add_child(inst)
					return
		var stone_mat := StandardMaterial3D.new()
		stone_mat.albedo_color = Color("#b8a88a")
		stone_mat.roughness = 0.85
		var wood_mat := StandardMaterial3D.new()
		wood_mat.albedo_color = Color("#5c3a21")
		wood_mat.roughness = 0.8
		for sx in [-1.35, 1.35]:
			var pillar := MeshInstance3D.new()
			var pmesh := BoxMesh.new()
			pmesh.size = Vector3(0.65, 2.8, 0.9)
			pillar.mesh = pmesh
			pillar.material_override = stone_mat
			pillar.position = Vector3(sx, 1.4, 0.0)
			_visual_holder.add_child(pillar)
		var lintel := MeshInstance3D.new()
		var lmesh := BoxMesh.new()
		lmesh.size = Vector3(3.4, 0.55, 0.95)
		lintel.mesh = lmesh
		lintel.material_override = stone_mat
		lintel.position = Vector3(0.0, 2.85, 0.0)
		_visual_holder.add_child(lintel)
		_gate_door_l = Node3D.new()
		_gate_door_l.position = Vector3(-1.02, 0.0, 0.0)
		var dmesh_l := BoxMesh.new()
		dmesh_l.size = Vector3(1.0, 2.2, 0.2)
		var mi_l := MeshInstance3D.new()
		mi_l.mesh = dmesh_l
		mi_l.material_override = wood_mat
		mi_l.position = Vector3(0.5, 1.1, 0.0)
		_gate_door_l.add_child(mi_l)
		_visual_holder.add_child(_gate_door_l)
		_gate_door_r = Node3D.new()
		_gate_door_r.position = Vector3(1.02, 0.0, 0.0)
		var dmesh_r := BoxMesh.new()
		dmesh_r.size = Vector3(1.0, 2.2, 0.2)
		var mi_r := MeshInstance3D.new()
		mi_r.mesh = dmesh_r
		mi_r.material_override = wood_mat
		mi_r.position = Vector3(-0.5, 1.1, 0.0)
		_gate_door_r.add_child(mi_r)
		_visual_holder.add_child(_gate_door_r)


func _update_gate_animation(delta: float) -> void:
	if building_kind != "gate" or _gate_door_l == null or _gate_door_r == null:
		return
	var ally_near: bool = false
	var ally_group: String = "faction_player" if faction == "player" else "faction_enemy"
	for u in get_tree().get_nodes_in_group(ally_group):
		if u is UnitActor and not (u as UnitActor).is_dead():
			if global_position.distance_squared_to((u as UnitActor).global_position) <= 30.25:
				ally_near = true
				break
	var target_open: float = 1.0 if ally_near else 0.0
	_gate_open_amount = move_toward(_gate_open_amount, target_open, delta * 3.5)
	_gate_door_l.rotation_degrees.y = -75.0 * _gate_open_amount
	_gate_door_r.rotation_degrees.y = 75.0 * _gate_open_amount


func get_obstruction_radius() -> float:
	if AOM_OBSTRUCTION_RADIUS.has(building_kind):
		return float(AOM_OBSTRUCTION_RADIUS[building_kind])
	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
	return clampf(float(spec.get("footprint", 2.2)), 1.0, 4.8)


func get_training_progress() -> float:
	if training_queue.is_empty():
		return 0.0
	var u_spec: Dictionary = PantheonCatalog.get_unit_spec(pantheon_id, training_queue[0])
	return clampf(training_elapsed / maxf(0.1, float(u_spec.get("train_time", 6.0))), 0.0, 1.0)


func set_selected(selected: bool) -> void:
	_selected = selected
	if _selection_ring != null:
		_selection_ring.visible = selected


func set_slot_color(color: Color) -> void:
	if _selection_ring == null:
		return
	var ring_material: StandardMaterial3D = _selection_ring.get_surface_override_material(0) as StandardMaterial3D
	if ring_material == null:
		ring_material = _selection_ring.mesh.surface_get_material(0) as StandardMaterial3D
	if ring_material != null:
		ring_material.albedo_color = color


func get_display_name() -> String:
	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
	var prefix: String = "[Inimigo] " if faction == "enemy" else ""
	return "%s%s (T%d)" % [prefix, spec["name"], age_tier]


func get_status_text() -> String:
	if not is_constructed:
		return "Em construcao · %d%%" % int(build_progress * 100.0)
	if training_queue.size() > 0:
		var u_name: String = PantheonCatalog.get_unit_spec(pantheon_id, training_queue[0])["display_name"]
		return "Treinando %s (%d%%) · Fila: %d" % [u_name, int(get_training_progress() * 100.0), training_queue.size()]
	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
	if float(spec.get("attack_damage", 0.0)) > 0.0:
		return "HP %d/%d · Defesa ativa (T%d)" % [current_hp, max_hp, age_tier]
	if float(spec.get("favor_rate", 0.0)) > 0.0:
		return "HP %d/%d · Gerando Favor Divino" % [current_hp, max_hp]
	return "HP %d/%d · Era T%d" % [current_hp, max_hp, age_tier]


func _die() -> void:
	if _dead:
		return
	_dead = true
	if faction == "player" and _pop_granted:
		var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
		GameState.add_population_cap(-int(spec.get("pop_bonus", 0)))
	building_destroyed.emit(self)
	# Spawna efeito visual de colapso realista de edifício (Magnified Destruction)
	var parent_world := get_parent()
	if parent_world != null:
		ModelLibrary.create_building_collapse_visual(pantheon_id, building_kind, global_position, parent_world)
	queue_free()


func _find_nearest_enemy_unit(max_range: float) -> Node3D:
	var enemy_group: String = "faction_enemy" if faction == "player" else "faction_player"
	var best: Node3D = null
	var best_d2: float = max_range * max_range
	for node in get_tree().get_nodes_in_group(enemy_group):
		if node is UnitActor and not node.is_dead():
			var d2: float = global_position.distance_squared_to(node.global_position)
			if d2 <= best_d2:
				best_d2 = d2
				best = node
	return best


func _on_age_changed(new_age: int) -> void:
	if new_age == age_tier:
		return
	var prev_max: int = max_hp
	age_tier = clampi(new_age, 1, 5)
	max_hp = PantheonCatalog.get_building_max_hp(building_kind, age_tier)
	current_hp = mini(max_hp, current_hp + maxi(0, max_hp - prev_max))
	_rebuild_visual(true)
	_update_hp_bar()


func _on_lighting_changed(is_night: bool) -> void:
	if _night_torch != null:
		_night_torch.visible = is_night


func _compute_farm_stage() -> int:
	# AoM original (farm_anim.txt): ConstructionLogic 0 33 66 -> Cabbage01..04
	if is_constructed or build_progress >= 0.99:
		return 4
	if build_progress >= 0.66:
		return 3
	if build_progress >= 0.33:
		return 2
	return 1


func _rebuild_visual(animate_pop: bool) -> void:
	for child in _visual_holder.get_children():
		child.queue_free()
	var mesh_root: Node3D
	if building_kind == "farm":
		_farm_stage = _compute_farm_stage()
		mesh_root = ModelLibrary.create_farm_stage_visual(_farm_stage)
	else:
		mesh_root = ModelLibrary.create_building_visual(pantheon_id, building_kind, age_tier, faction)
	_visual_holder.add_child(mesh_root)
	if building_kind != "farm":
		_ground_building_mesh(mesh_root)
	if animate_pop and is_constructed and building_kind != "farm":
		_visual_holder.scale = Vector3(1.0, 0.72, 1.0)
		var tw := create_tween()
		tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_visual_holder, "scale", Vector3.ONE, 0.45)


func _ground_building_mesh(root_node: Node3D) -> void:
	if root_node == null:
		return
	# Modelos oficiais do AoM já têm o nível do chão em Y = 0.0 e saia de fundação/estacas em Y < 0.
	# Apenas encosta no chão se o modelo começar flutuando acima de Y = +0.05; nunca ergue por min_y negativo.
	root_node.position.y = 0.0
	var min_y: float = 9999.0
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			var aabb: AABB = mi.get_aabb()
			if aabb.size.length_squared() > 0.0001:
				var local_bottom: float = aabb.position.y * mi.scale.y + mi.position.y
				if local_bottom < min_y:
					min_y = local_bottom
		for ch in cur.get_children():
			stack.append(ch)
	if min_y < 9000.0 and min_y > 0.05:
		root_node.position.y = -min_y


func _apply_construction_visual() -> void:
	if _visual_holder == null:
		return
	if building_kind == "farm":
		_visual_holder.scale = Vector3.ONE
		var desired_stage: int = _compute_farm_stage()
		if desired_stage != _farm_stage:
			_rebuild_visual(false)
		return
	var y_scale: float = 1.0 if is_constructed else clampf(build_progress, 0.15, 1.0)
	_visual_holder.scale = Vector3(1.0, y_scale, 1.0)


func _grant_population_once() -> void:
	if _pop_granted:
		return
	_pop_granted = true
	var spec: Dictionary = PantheonCatalog.get_building_spec(building_kind)
	var bonus: int = int(spec.get("pop_bonus", 0))
	if bonus > 0:
		GameState.add_population_cap(bonus)


func _setup_hp_bar(height_y: float) -> void:
	var bg_mesh := BoxMesh.new()
	bg_mesh.size = Vector3(2.8, 0.16, 0.12)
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
	fill_mesh.size = Vector3(2.74, 0.12, 0.14)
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
	_hp_bar_bg.visible = ratio < 0.99 or not is_constructed
	_hp_bar_fill.scale.x = maxf(0.02, ratio)
	_hp_bar_fill.position.x = -(1.0 - ratio) * 1.37


func _create_ring(radius: float, col: Color) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _sel_circle_tex
	mat.albedo_color = col
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_alpha = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var inst := MeshInstance3D.new()
	inst.mesh = plane
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.05, 0.0)
	return inst

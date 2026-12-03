class_name AnimationTestGym
extends Node3D
## ============================================================================
## Animation Test Gym — Playground 3D de Testes de Animação, Combate e Poderes
## Godot 4 nativo: Node3D, CSGBox3D, NavigationRegion3D, DirectionalLight3D,
## WorldEnvironment, ShaderMaterial de grid métrico 1x1m e HUD de debug.
## ============================================================================

const GRID_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 coord = v_world_pos.xz;
	vec2 grid = abs(fract(coord - 0.5) - 0.5) / fwidth(coord);
	float line = min(grid.x, grid.y);
	float minor = 1.0 - min(line, 1.0);

	vec2 coord_5 = coord * 0.2;
	vec2 grid_5 = abs(fract(coord_5 - 0.5) - 0.5) / fwidth(coord_5);
	float major = 1.0 - min(min(grid_5.x, grid_5.y), 1.0);

	vec3 base_col = vec3(0.42, 0.44, 0.47);
	vec3 minor_col = vec3(0.28, 0.30, 0.33);
	vec3 major_col = vec3(0.82, 0.68, 0.34);

	vec3 col = mix(base_col, minor_col, minor * 0.65);
	col = mix(col, major_col, major * 0.85);
	ALBEDO = col;
	ROUGHNESS = 0.85;
}
"""

var _camera_pivot: Node3D
var _camera: Camera3D
var _cam_distance: float = 16.0
var _cam_yaw: float = 0.0
var _cam_pitch: float = -38.0

var _nav_region: NavigationRegion3D
var _unit_holder: Node3D
var _enemies_holder: Node3D
var _fx_holder: Node3D
var _divine_system: DivinePowerSystem
var _pending_power_id: String = ""

var _active_pantheon: String = "greek"
var _active_unit_kind: String = "villager"
var _active_action: String = "idle"
var _anim_paused: bool = false
var _anim_speed: float = 1.0

var _status_lbl: Label
var _speed_lbl: Label
var _enemy_count_lbl: Label


func _ready() -> void:
	_build_environment()
	_build_gym_geometry()
	_build_camera()
	_build_holders()
	_build_debug_hud()
	if Engine.has_meta("test_gym_model_path") and String(Engine.get_meta("test_gym_model_path", "")) != "":
		var mpath: String = String(Engine.get_meta("test_gym_model_path"))
		var udata: Dictionary = Engine.get_meta("test_gym_unit_data", {})
		_spawn_from_model_path(mpath, String(udata.get("display_name", udata.get("id", "Selecionado"))))
	else:
		_spawn_test_unit(_active_pantheon, _active_unit_kind)
	_spawn_training_dummies()


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.45, 0.66, 0.88)
	sky_mat.sky_horizon_color = Color(0.78, 0.86, 0.94)
	sky_mat.ground_bottom_color = Color(0.32, 0.34, 0.38)
	sky_mat.ground_horizon_color = Color(0.55, 0.58, 0.62)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "DirectionalLight3D"
	sun.rotation_degrees = Vector3(-52.0, 35.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)


func _make_grid_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = GRID_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _build_gym_geometry() -> void:
	_nav_region = NavigationRegion3D.new()
	_nav_region.name = "NavigationRegion3D"
	add_child(_nav_region)

	var grid_mat := _make_grid_material()

	# 1. Chão de calibração métrico 1x1m (80m x 80m)
	var floor_box := CSGBox3D.new()
	floor_box.name = "CalibrationFloor"
	floor_box.size = Vector3(80.0, 1.0, 80.0)
	floor_box.position = Vector3(0.0, -0.5, 0.0)
	floor_box.use_collision = true
	floor_box.material = grid_mat
	_nav_region.add_child(floor_box)

	# 2. Rampa de 15° (esquerda)
	var ramp15 := CSGBox3D.new()
	ramp15.name = "Ramp15Deg"
	ramp15.size = Vector3(6.0, 0.5, 10.0)
	ramp15.position = Vector3(-12.0, 1.1, -6.0)
	ramp15.rotation_degrees = Vector3(-15.0, 0.0, 0.0)
	ramp15.use_collision = true
	ramp15.material = grid_mat
	_nav_region.add_child(ramp15)

	# 3. Rampa de 30° (direita)
	var ramp30 := CSGBox3D.new()
	ramp30.name = "Ramp30Deg"
	ramp30.size = Vector3(6.0, 0.5, 10.0)
	ramp30.position = Vector3(-20.0, 2.2, -6.0)
	ramp30.rotation_degrees = Vector3(-30.0, 0.0, 0.0)
	ramp30.use_collision = true
	ramp30.material = grid_mat
	_nav_region.add_child(ramp30)

	# 4. Obstáculos e referência de escala (muretas e colunas de 2m de altura)
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.68, 0.64, 0.56)
	wall_mat.roughness = 0.85

	var wall := CSGBox3D.new()
	wall.name = "CoverWall_2m"
	wall.size = Vector3(6.0, 2.0, 0.8)
	wall.position = Vector3(10.0, 1.0, -8.0)
	wall.use_collision = true
	wall.material = wall_mat
	_nav_region.add_child(wall)

	for i in range(3):
		var pillar := CSGBox3D.new()
		pillar.name = "ScalePillar_2m_%d" % i
		pillar.size = Vector3(1.0, 2.0, 1.0)
		pillar.position = Vector3(8.0 + float(i) * 3.5, 1.0, -3.0)
		pillar.use_collision = true
		pillar.material = wall_mat
		_nav_region.add_child(pillar)

	# Assa NavigationMesh simples para testes de pathfinding
	var nav_mesh := NavigationMesh.new()
	nav_mesh.agent_radius = 0.5
	nav_mesh.agent_height = 2.0
	nav_mesh.agent_max_slope = 35.0
	_nav_region.navigation_mesh = nav_mesh


func _build_camera() -> void:
	_camera_pivot = Node3D.new()
	_camera_pivot.name = "RTSCameraPivot"
	add_child(_camera_pivot)

	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.fov = 45.0
	_camera.current = true
	_camera_pivot.add_child(_camera)
	_update_camera_transform()


func _update_camera_transform() -> void:
	if _camera == null or _camera_pivot == null:
		return
	var pitch_rad := deg_to_rad(_cam_pitch)
	var yaw_rad := deg_to_rad(_cam_yaw)
	var offset := Vector3(
		sin(yaw_rad) * cos(pitch_rad) * _cam_distance,
		-sin(pitch_rad) * _cam_distance,
		cos(yaw_rad) * cos(pitch_rad) * _cam_distance
	)
	_camera.position = offset
	_camera.look_at(_camera_pivot.global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)


func _build_holders() -> void:
	_unit_holder = Node3D.new()
	_unit_holder.name = "TestUnitHolder"
	add_child(_unit_holder)

	_enemies_holder = Node3D.new()
	_enemies_holder.name = "EnemiesHolder"
	add_child(_enemies_holder)

	_fx_holder = Node3D.new()
	_fx_holder.name = "PowerFXHolder"
	add_child(_fx_holder)


func _spawn_test_unit(pantheon: String, unit_kind: String) -> void:
	_active_pantheon = pantheon
	_active_unit_kind = unit_kind
	for c in _unit_holder.get_children():
		c.queue_free()

	var u := UnitActor.new()
	u.setup(pantheon, unit_kind, "player")
	u.position = Vector3.ZERO
	_unit_holder.add_child(u)
	_apply_anim_state()
	if _status_lbl != null:
		_status_lbl.text = "Unidade: %s (%s) | HP: %d | Ação: %s" % [unit_kind, pantheon, int(u.max_hp), _active_action]


func _spawn_from_model_path(model_path: String, display_name: String) -> void:
	for c in _unit_holder.get_children():
		c.queue_free()
	var slug := model_path.get_base_dir().get_file().to_lower()
	var kind := "infantry"
	if "villager" in slug or "citizen" in slug or "dwarf" in slug:
		kind = "villager"
	elif "archer" in slug or "toxotes" in slug or "slinger" in slug:
		kind = "archer"
	elif "cav" in slug or "hippeus" in slug or "raider" in slug or "camel" in slug:
		kind = "cavalry"
	elif "minotaur" in slug or "cyclops" in slug or "centaur" in slug or "colossus" in slug or "anubite" in slug or "sphinx" in slug or "troll" in slug or "valkyrie" in slug:
		kind = "myth"
	var u := UnitActor.new()
	u.setup(_active_pantheon, kind, "player")
	u.position = Vector3.ZERO
	_unit_holder.add_child(u)
	_apply_anim_state()
	if _status_lbl != null:
		_status_lbl.text = "Unidade: %s | HP: %d | Ação: %s" % [display_name, int(u.max_hp), _active_action]


func _spawn_training_dummies() -> void:
	var dummy_mat := StandardMaterial3D.new()
	dummy_mat.albedo_color = Color(0.78, 0.25, 0.22)
	dummy_mat.roughness = 0.7

	for i in range(3):
		var body := StaticBody3D.new()
		body.name = "TrainingDummy_%d" % i
		body.add_to_group("targets")
		body.position = Vector3(-4.0 + float(i) * 4.0, 0.0, -10.0)

		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.45
		cap.height = 1.8
		col.shape = cap
		col.position = Vector3(0.0, 0.9, 0.0)
		body.add_child(col)

		var mesh_inst := MeshInstance3D.new()
		var cap_mesh := CapsuleMesh.new()
		cap_mesh.radius = 0.42
		cap_mesh.height = 1.75
		mesh_inst.mesh = cap_mesh
		mesh_inst.position = Vector3(0.0, 0.9, 0.0)
		mesh_inst.material_override = dummy_mat
		body.add_child(mesh_inst)

		add_child(body)


func _spawn_enemy_unit() -> void:
	var idx := _enemies_holder.get_child_count()
	var angle := float(idx) * 0.85
	var rad := 6.5 + float(idx % 3) * 2.0
	var enemy_pos := Vector3(cos(angle) * rad, 0.0, sin(angle) * rad)

	var enemy := UnitActor.new()
	enemy.name = "TestEnemy_%d" % idx
	enemy.setup("norse", "infantry", "enemy")
	enemy.position = enemy_pos
	_enemies_holder.add_child(enemy)
	if _unit_holder.get_child_count() > 0:
		var player_u := _unit_holder.get_child(0) as UnitActor
		if player_u != null and is_instance_valid(player_u):
			enemy.command_attack(player_u)
			player_u.command_attack(enemy)
	_update_enemy_counter()


func _clear_enemies() -> void:
	for c in _enemies_holder.get_children():
		c.queue_free()
	call_deferred("_update_enemy_counter")


func _update_enemy_counter() -> void:
	if _enemy_count_lbl != null:
		_enemy_count_lbl.text = "Inimigos na arena: %d" % _enemies_holder.get_child_count()


func _trigger_test_power_lightning() -> void:
	var target_pos := Vector3(0.0, 0.0, -5.0)
	var victim: UnitActor = null
	for c in _enemies_holder.get_children():
		if c is UnitActor and is_instance_valid(c) and (c as UnitActor).current_hp > 0:
			victim = c as UnitActor
			target_pos = victim.global_position
			break

	var bolt := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.18
	cyl.bottom_radius = 0.45
	cyl.height = 18.0
	bolt.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.65, 0.88, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.45, 0.82, 1.0)
	mat.emission_energy_multiplier = 6.0
	bolt.material_override = mat
	bolt.position = target_pos + Vector3(0.0, 9.0, 0.0)
	_fx_holder.add_child(bolt)

	var tw := create_tween()
	tw.tween_property(bolt, "scale", Vector3(0.1, 1.0, 0.1), 0.35)
	tw.tween_callback(bolt.queue_free)

	if victim != null:
		victim.take_damage(9999.0, "player", _active_pantheon, "crush")
		call_deferred("_update_enemy_counter")
	if _status_lbl != null:
		_status_lbl.text = "⚡ Poder Relâmpago disparado em %s!" % str(target_pos)


func _set_action(action_name: String) -> void:
	_active_action = action_name
	ModelLibrary.switch_aom_action(_unit_holder, action_name)
	_apply_anim_state()
	if _status_lbl != null:
		_status_lbl.text = "Unidade: %s (%s) | Ação: %s" % [_active_unit_kind, _active_pantheon, _active_action]


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var found := _find_anim_player(c)
		if found != null:
			return found
	return null


func _apply_anim_state() -> void:
	var ap := _find_anim_player(_unit_holder)
	if ap == null:
		return
	ap.speed_scale = 0.0 if _anim_paused else _anim_speed


func _build_debug_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "DebugHUD"
	add_child(hud)

	var panel := PanelContainer.new()
	panel.position = Vector2(14, 14)
	panel.custom_minimum_size = Vector2(310, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.12, 0.10, 0.90)
	sb.border_color = Color(0.75, 0.58, 0.32, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	hud.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🧪 ANIMATION TEST GYM (GODOT 4)"
	title.add_theme_color_override("font_color", Color("#f5c542"))
	vbox.add_child(title)

	_status_lbl = Label.new()
	_status_lbl.text = "Unidade: villager (greek) | Ação: idle"
	vbox.add_child(_status_lbl)

	# Seletor unificado de Panteão + TODAS as unidades de TODAS as civilizações
	var civ_list: Array[String] = ["greek", "egyptian", "norse", "atlantean", "aztec"]
	var civ_opt := OptionButton.new()
	for c in civ_list:
		civ_opt.add_item(String(PantheonCatalog.get_pantheon(c).get("name", c.capitalize())))
	vbox.add_child(civ_opt)

	var unit_opt := OptionButton.new()
	vbox.add_child(unit_opt)

	var unit_slugs: Array[String] = []
	var populate_units := func(civ_name: String) -> void:
		unit_opt.clear()
		unit_slugs.clear()
		var dir := DirAccess.open("res://models/civilizations/%s" % civ_name)
		if dir != null:
			var dirs: Array[String] = []
			dir.list_dir_begin()
			var fn := dir.get_next()
			while fn != "":
				if dir.current_is_dir() and not fn.begins_with(".") and fn != "cidade":
					var mpath := "res://models/civilizations/%s/%s/manifest.json" % [civ_name, fn]
					if FileAccess.file_exists(mpath):
						dirs.append(fn)
				fn = dir.get_next()
			dir.list_dir_end()
			dirs.sort()
			for slug in dirs:
				unit_opt.add_item(slug.replace("_", " ").capitalize())
				unit_slugs.append(slug)

	civ_opt.item_selected.connect(func(idx: int) -> void:
		_active_pantheon = civ_list[idx]
		populate_units.call(_active_pantheon)
		if unit_slugs.size() > 0:
			_spawn_exact_slug(_active_pantheon, unit_slugs[0], "player", true)
	)
	unit_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < unit_slugs.size():
			_spawn_exact_slug(_active_pantheon, unit_slugs[idx], "player", true)
	)
	populate_units.call(_active_pantheon)

	# Botões de animação
	var anim_grid := GridContainer.new()
	anim_grid.columns = 3
	vbox.add_child(anim_grid)
	for act in ["idle", "walk", "gather_wood", "gather_gold", "gather_bush", "build", "pray", "attack", "death"]:
		var b := Button.new()
		b.text = act
		b.pressed.connect(func() -> void: _set_action(act))
		anim_grid.add_child(b)

	# Controle de Pause e Speed Scale
	var ctrl_row := HBoxContainer.new()
	vbox.add_child(ctrl_row)
	var pause_btn := Button.new()
	pause_btn.text = "⏯ Pausar"
	pause_btn.pressed.connect(func() -> void:
		_anim_paused = not _anim_paused
		pause_btn.text = "▶ Retomar" if _anim_paused else "⏯ Pausar"
		_apply_anim_state()
	)
	ctrl_row.add_child(pause_btn)

	for spd in [0.25, 0.5, 1.0, 2.0]:
		var sb_btn := Button.new()
		sb_btn.text = "%sx" % str(spd)
		sb_btn.pressed.connect(func() -> void:
			_anim_speed = spd
			_anim_paused = false
			_apply_anim_state()
			if _speed_lbl != null:
				_speed_lbl.text = "Velocidade: %sx" % str(_anim_speed)
		)
		ctrl_row.add_child(sb_btn)

	_speed_lbl = Label.new()
	_speed_lbl.text = "Velocidade: 1.0x | Pinça / 🔍: zoom | Arraste: girar"
	vbox.add_child(_speed_lbl)

	# Quantidade + Zoom
	var qty_row := HBoxContainer.new()
	vbox.add_child(qty_row)
	var qty_lbl := Label.new()
	qty_lbl.text = "Qtd:"
	qty_row.add_child(qty_lbl)
	var qty_spin := SpinBox.new()
	qty_spin.min_value = 1
	qty_spin.max_value = 20
	qty_spin.value = 1
	qty_row.add_child(qty_spin)

	var zoom_in_btn := Button.new()
	zoom_in_btn.text = "🔍 +"
	zoom_in_btn.pressed.connect(func() -> void:
		_cam_distance = clampf(_cam_distance - 3.0, 4.0, 55.0)
		_update_camera_transform()
	)
	qty_row.add_child(zoom_in_btn)

	var zoom_out_btn := Button.new()
	zoom_out_btn.text = "🔍 -"
	zoom_out_btn.pressed.connect(func() -> void:
		_cam_distance = clampf(_cam_distance + 3.0, 4.0, 55.0)
		_update_camera_transform()
	)
	qty_row.add_child(zoom_out_btn)

	# Combate & Poderes
	var combat_row := HBoxContainer.new()
	vbox.add_child(combat_row)
	var spawn_ally_btn := Button.new()
	spawn_ally_btn.text = "🛡️ + Aliado"
	spawn_ally_btn.pressed.connect(func() -> void:
		var q := int(qty_spin.value)
		var slug := unit_slugs[unit_opt.selected] if unit_opt.selected >= 0 and unit_opt.selected < unit_slugs.size() else "villager_greek"
		for i in range(q):
			_spawn_exact_slug(_active_pantheon, slug, "player", false)
	)
	combat_row.add_child(spawn_ally_btn)

	var spawn_enemy_btn := Button.new()
	spawn_enemy_btn.text = "⚔️ + Inimigo"
	spawn_enemy_btn.pressed.connect(func() -> void:
		var q := int(qty_spin.value)
		var slug := unit_slugs[unit_opt.selected] if unit_opt.selected >= 0 and unit_opt.selected < unit_slugs.size() else "hoplite"
		for i in range(q):
			_spawn_exact_slug(_active_pantheon, slug, "enemy", false)
	)
	combat_row.add_child(spawn_enemy_btn)

	var combat_row2 := HBoxContainer.new()
	vbox.add_child(combat_row2)
	var clear_btn := Button.new()
	clear_btn.text = "🧹 Limpar Inimigos"
	clear_btn.pressed.connect(_clear_enemies)
	combat_row2.add_child(clear_btn)

	_divine_system = DivinePowerSystem.new()
	add_child(_divine_system)
	_divine_system.bind(self)

	var power_opt := OptionButton.new()
	var power_ids: Array[String] = ["lightning_bolt", "meteor", "earthquake", "tornado", "frost", "restoration", "implode", "flaming_weapons"]
	for pid in power_ids:
		power_opt.add_item(pid.replace("_", " ").capitalize())
	combat_row2.add_child(power_opt)

	var power_btn := Button.new()
	power_btn.text = "⚡ Usar Poder"
	power_btn.pressed.connect(func() -> void:
		var pid := power_ids[power_opt.selected] if power_opt.selected >= 0 else "lightning_bolt"
		_pending_power_id = pid
		if _status_lbl != null:
			_status_lbl.text = "🎯 Toque/clique no chão para lançar '%s'!" % pid
	)
	combat_row2.add_child(power_btn)

	_enemy_count_lbl = Label.new()
	_enemy_count_lbl.text = "Aliados: 1 | Inimigos: 0"
	vbox.add_child(_enemy_count_lbl)

	var back_btn := Button.new()
	back_btn.text = "⬅ Voltar ao Menu"
	back_btn.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)
	vbox.add_child(back_btn)

	# Botões inferiores: Anterior (esquerda) e Próximo (direita)
	var prev_unit_btn := Button.new()
	prev_unit_btn.text = "⬅ Anterior"
	prev_unit_btn.custom_minimum_size = Vector2(140, 46)
	prev_unit_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	prev_unit_btn.offset_left = 18
	prev_unit_btn.offset_right = 158
	prev_unit_btn.offset_bottom = -18
	prev_unit_btn.offset_top = -64
	prev_unit_btn.pressed.connect(func() -> void:
		if unit_slugs.is_empty():
			return
		var idx := (unit_opt.selected - 1 + unit_slugs.size()) % unit_slugs.size()
		unit_opt.select(idx)
		_spawn_exact_slug(_active_pantheon, unit_slugs[idx], "player", true)
	)
	hud.add_child(prev_unit_btn)

	var next_unit_btn := Button.new()
	next_unit_btn.text = "Próximo ➡"
	next_unit_btn.custom_minimum_size = Vector2(140, 46)
	next_unit_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	next_unit_btn.offset_right = -18
	next_unit_btn.offset_left = -158
	next_unit_btn.offset_bottom = -18
	next_unit_btn.offset_top = -64
	next_unit_btn.pressed.connect(func() -> void:
		if unit_slugs.is_empty():
			return
		var idx := (unit_opt.selected + 1) % unit_slugs.size()
		unit_opt.select(idx)
		_spawn_exact_slug(_active_pantheon, unit_slugs[idx], "player", true)
	)
	hud.add_child(next_unit_btn)


func _kind_from_path(model_path: String) -> String:
	var slug := model_path.get_base_dir().get_file().to_lower()
	if "villager" in slug or "citizen" in slug or "dwarf" in slug:
		return "villager"
	elif "archer" in slug or "toxotes" in slug or "slinger" in slug:
		return "archer"
	elif "cav" in slug or "hippeus" in slug or "raider" in slug or "camel" in slug:
		return "cavalry"
	elif "minotaur" in slug or "cyclops" in slug or "centaur" in slug or "colossus" in slug or "anubite" in slug or "sphinx" in slug or "troll" in slug or "valkyrie" in slug:
		return "myth"
	return "infantry"


func _spawn_exact_slug(pantheon: String, slug: String, faction_str: String, replace_existing: bool) -> void:
	var holder := _unit_holder if faction_str == "player" else _enemies_holder
	if replace_existing:
		for c in holder.get_children():
			c.queue_free()

	var idx := 0 if replace_existing else holder.get_child_count()
	var angle := float(idx) * 0.72
	var base_rad := 0.0 if replace_existing else (2.2 if faction_str == "player" else 7.5)
	var rad := base_rad + (0.0 if replace_existing else float(idx % 4) * 1.5)
	var pos := Vector3(cos(angle) * rad, 0.0, sin(angle) * rad)

	var kind := _kind_from_path("res://models/civilizations/%s/%s/%s_base.glb" % [pantheon, slug, slug])
	var u := UnitActor.new()
	u.setup(pantheon, kind, faction_str)
	u.position = pos
	holder.add_child(u)

	# Substitui o visual genérico pelo bundle 3D EXATO do slug escolhido (ex: cyclops, hydra, myrmidon, ajax...)
	var bundle_dir := "res://models/civilizations/%s/%s" % [pantheon, slug]
	var exact_vis: Node3D = ModelLibrary._instantiate_aom_bundle(bundle_dir, slug, "idle")
	if exact_vis != null and u._visual_holder != null:
		for old_c in u._visual_holder.get_children():
			old_c.queue_free()
		u._visual_holder.add_child(exact_vis)

	if faction_str == "enemy" and _unit_holder.get_child_count() > 0:
		var target_p := _unit_holder.get_child(0) as UnitActor
		if target_p != null and is_instance_valid(target_p):
			u.command_attack(target_p)
			target_p.command_attack(u)
	elif faction_str == "player" and not replace_existing and _enemies_holder.get_child_count() > 0:
		var target_e := _enemies_holder.get_child(0) as UnitActor
		if target_e != null and is_instance_valid(target_e):
			u.command_attack(target_e)

	if _status_lbl != null:
		_status_lbl.text = "Unidade: %s (%s) | HP: %d" % [slug.replace("_", " ").capitalize(), pantheon, int(u.max_hp)]
	if _enemy_count_lbl != null:
		_enemy_count_lbl.text = "Aliados: %d | Inimigos: %d" % [_unit_holder.get_child_count(), _enemies_holder.get_child_count()]


func _spawn_extra_unit(pantheon: String, unit_kind: String, faction_str: String) -> void:
	var holder := _unit_holder if faction_str == "player" else _enemies_holder
	var idx := holder.get_child_count()
	var angle := float(idx) * 0.72
	var base_rad := 2.0 if faction_str == "player" else 7.5
	var rad := base_rad + float(idx % 4) * 1.5
	var pos := Vector3(cos(angle) * rad, 0.0, sin(angle) * rad)

	var u := UnitActor.new()
	u.setup(pantheon, unit_kind, faction_str)
	u.position = pos
	holder.add_child(u)

	if faction_str == "enemy" and _unit_holder.get_child_count() > 0:
		var target_p := _unit_holder.get_child(0) as UnitActor
		if target_p != null and is_instance_valid(target_p):
			u.command_attack(target_p)
			target_p.command_attack(u)
	elif faction_str == "player" and _enemies_holder.get_child_count() > 0:
		var target_e := _enemies_holder.get_child(0) as UnitActor
		if target_e != null and is_instance_valid(target_e):
			u.command_attack(target_e)

	if _enemy_count_lbl != null:
		_enemy_count_lbl.text = "Aliados: %d | Inimigos: %d" % [_unit_holder.get_child_count(), _enemies_holder.get_child_count()]


var _touches: Dictionary = {}
var _last_pinch_dist: float = 0.0


func _process(delta: float) -> void:
	var move := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): move.z -= 1.0
	if Input.is_key_pressed(KEY_S): move.z += 1.0
	if Input.is_key_pressed(KEY_A): move.x -= 1.0
	if Input.is_key_pressed(KEY_D): move.x += 1.0
	if move.length_squared() > 0.0:
		var yaw_basis := Basis(Vector3.UP, deg_to_rad(_cam_yaw))
		_camera_pivot.global_position += (yaw_basis * move.normalized()) * (14.0 * delta)
	if Input.is_key_pressed(KEY_Q):
		_cam_yaw -= 75.0 * delta
	if Input.is_key_pressed(KEY_E):
		_cam_yaw += 75.0 * delta
	_update_camera_transform()


func _cast_pending_power_at_screen_pos(screen_pos: Vector2) -> void:
	if _camera == null or _divine_system == null or _pending_power_id == "":
		return
	var origin := _camera.project_ray_origin(screen_pos)
	var dir := _camera.project_ray_normal(screen_pos)
	if absf(dir.y) > 0.0001:
		var t := -origin.y / dir.y
		if t > 0.0:
			var hit_pos := origin + dir * t
			_divine_system.cast_power(_pending_power_id, hit_pos, "player", _active_pantheon)
			if _status_lbl != null:
				_status_lbl.text = "⚡ Poder '%s' lançado em (%.1f, %.1f)!" % [_pending_power_id, hit_pos.x, hit_pos.z]
			_pending_power_id = ""


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and _pending_power_id != "":
			_cast_pending_power_at_screen_pos(mb.position)
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_cam_distance = clampf(_cam_distance - 1.5, 4.0, 55.0)
			_update_camera_transform()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_cam_distance = clampf(_cam_distance + 1.5, 4.0, 55.0)
			_update_camera_transform()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _pending_power_id != "":
			_cast_pending_power_at_screen_pos(st.position)
			return
		if st.pressed:
			_touches[st.index] = st.position
		else:
			_touches.erase(st.index)
		if _touches.size() == 2:
			var pts := _touches.values()
			_last_pinch_dist = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
		else:
			_last_pinch_dist = 0.0
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _touches.size() == 2:
			var pts := _touches.values()
			var cur_dist := (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if _last_pinch_dist > 0.0:
				var diff := cur_dist - _last_pinch_dist
				_cam_distance = clampf(_cam_distance - diff * 0.04, 4.0, 55.0)
				_update_camera_transform()
			_last_pinch_dist = cur_dist
		elif _touches.size() <= 1:
			_cam_yaw -= sd.relative.x * 0.35
			_cam_pitch = clampf(_cam_pitch - sd.relative.y * 0.25, -80.0, -12.0)
			_update_camera_transform()

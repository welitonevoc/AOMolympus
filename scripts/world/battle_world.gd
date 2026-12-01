extends Node3D

## Mundo RTS / Campanha principal - Age of Mythology: Olympus

var rts_camera: Camera3D
var camera_target: Vector3 = Vector3.ZERO
var camera_distance: float = 24.0
var is_panning: bool = false
var buildings: Array = []
var units: Array = []

func _ready() -> void:
	_setup_environment()
	_setup_terrain()
	_setup_camera()
	_spawn_starting_base()
	_setup_hud()
	_setup_campaign_objectives()
	GameState.match_started = true
	GameState.match_started_signal.emit(GameState.active_pantheon, GameState.enemy_pantheon)

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.35, 0.62)
	sky_mat.sky_horizon_color = Color(0.68, 0.72, 0.78)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45.0, 35.0, 0.0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)

func _setup_terrain() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "Terrain"
	var plane := PlaneMesh.new()
	plane.size = Vector2(90.0, 90.0)
	ground.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.42, 0.22)
	mat.roughness = 0.9
	ground.material_override = mat
	add_child(ground)

func _setup_camera() -> void:
	rts_camera = Camera3D.new()
	rts_camera.name = "RTSCamera"
	add_child(rts_camera)
	_update_camera_transform()

func _update_camera_transform() -> void:
	if rts_camera == null:
		return
	var offset := Vector3(0.0, camera_distance * 0.75, camera_distance * 0.65)
	rts_camera.position = camera_target + offset
	rts_camera.look_at(camera_target, Vector3.UP)

func _spawn_starting_base() -> void:
	var p := GameState.active_pantheon
	if p == "egyptian":
		_spawn_glb("res://models/civilizations/egipcios/cidade/centro_urbano/centro_urbano_base.glb", Vector3.ZERO, true)
		_spawn_glb("res://models/civilizations/egipcios/trabalhador/trabalhador_base.glb", Vector3(-3.5, 0.0, 4.0), false)
		_spawn_glb("res://models/civilizations/egipcios/farao/farao_base.glb", Vector3(3.0, 0.0, 4.0), false)
	elif p == "norse":
		_spawn_glb("res://models/civilizations/nordicos/cidade/centro_urbano/centro_urbano_base.glb", Vector3.ZERO, true)
		_spawn_glb("res://models/civilizations/nordicos/ulfsark/ulfsark_base.glb", Vector3(-3.0, 0.0, 4.0), false)
		_spawn_glb("res://models/civilizations/nordicos/carroca_boi/carroca_boi_base.glb", Vector3(3.0, 0.0, 4.0), false)
	elif p == "atlantean":
		_spawn_glb("res://models/civilizations/atlantes/cidade/centro_urbano/centro_urbano_base.glb", Vector3.ZERO, true)
		_spawn_glb("res://models/civilizations/atlantes/cidadao/cidadao_base.glb", Vector3(-3.0, 0.0, 4.0), false)
	else:
		_spawn_glb("res://models/civilizations/gregos/cidade/centro_urbano/centro_urbano_base.glb", Vector3.ZERO, true)
		_spawn_glb("res://models/civilizations/gregos/aldeao/aldeao_base.glb", Vector3(-3.5, 0.0, 4.0), false)
		_spawn_glb("res://models/civilizations/gregos/aldeao/aldeao_base.glb", Vector3(-1.5, 0.0, 4.5), false)
		_spawn_glb("res://models/civilizations/gregos/hoplita/hoplita_base.glb", Vector3(3.0, 0.0, 4.0), false)

func _spawn_glb(path: String, pos: Vector3, is_building: bool = false) -> void:
	if not FileAccess.file_exists(path):
		return
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return
	var gltf := GLTFDocument.new()
	var state := GLTFState.new()
	if gltf.append_from_buffer(bytes, "", state) == OK:
		var node := gltf.generate_scene(state)
		if node != null:
			node.position = pos
			add_child(node)
			if is_building:
				buildings.append(node)
			else:
				units.append(node)

var res_label: Label
var obj_label: Label

func _setup_hud() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(16, 12)
	top_bar.add_theme_constant_override("separation", 20)
	canvas.add_child(top_bar)

	res_label = Label.new()
	res_label.add_theme_font_size_override("font_size", 16)
	res_label.add_theme_color_override("font_color", Color(0.98, 0.92, 0.65))
	top_bar.add_child(res_label)
	_on_resources_changed(GameState.resources)
	GameState.resources_changed.connect(_on_resources_changed)

	var mode_text := "Campanha: " + GameState.active_campaign_id if GameState.active_campaign_id != "" else "Modo: " + GameState.victory_condition.capitalize()
	var info := Label.new()
	info.text = mode_text + " | Era Arcaica"
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", Color(0.85, 0.85, 0.85))
	top_bar.add_child(info)

	var back_btn := Button.new()
	back_btn.text = "Menu"
	back_btn.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)
	top_bar.add_child(back_btn)

	obj_label = Label.new()
	obj_label.position = Vector2(16, 48)
	obj_label.add_theme_font_size_override("font_size", 14)
	obj_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.45))
	canvas.add_child(obj_label)

func _on_resources_changed(r: Dictionary) -> void:
	if res_label == null:
		return
	res_label.text = "Comida: %d  |  Madeira: %d  |  Ouro: %d  |  Favor: %d" % [
		int(r.get("food", 0)),
		int(r.get("wood", 0)),
		int(r.get("gold", 0)),
		int(r.get("favor", 0))
	]

func _setup_campaign_objectives() -> void:
	if GameState.active_campaign_id == "atlantis_01" or GameState.active_campaign_id == "fall_of_the_trident_01":
		var objectives := [
			"Defenda a costa de Atlântida dos piratas e Krakens",
			"Mantenha Arkantos vivo"
		]
		GameState.campaign_objectives_changed.emit(GameState.active_campaign_id, "1. Omens (Atlantis)", objectives)
		if obj_label != null:
			obj_label.text = "Objetivos (1. Omens):\n- " + "\n- ".join(objectives)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		camera_target.x -= drag.relative.x * 0.04
		camera_target.z -= drag.relative.y * 0.04
		_update_camera_transform()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			camera_distance = maxf(10.0, camera_distance - 2.0)
			_update_camera_transform()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			camera_distance = minf(45.0, camera_distance + 2.0)
			_update_camera_transform()
		elif mb.button_index == MOUSE_BUTTON_MIDDLE or mb.button_index == MOUSE_BUTTON_RIGHT:
			is_panning = mb.pressed
	elif event is InputEventMouseMotion and is_panning:
		var mm := event as InputEventMouseMotion
		camera_target.x -= mm.relative.x * 0.04
		camera_target.z -= mm.relative.y * 0.04
		_update_camera_transform()

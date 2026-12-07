class_name Galeria3DStage
extends SubViewportContainer

## ============================================================================
## Galeria3DStage — Palco 3D responsivo para visualização de modelos na Galeria
## ============================================================================

signal camera_changed(position: Vector3, target: Vector3)
signal ui_controls_visibility_changed(visible: bool)

# ─── Configuração ────────────────────────────────────────────────────────────
@export var auto_orbit_enabled: bool = true
@export var auto_orbit_speed: float = 15.0
@export var camera_min_distance: float = 2.0
@export var camera_max_distance: float = 30.0
@export var camera_default_distance: float = 8.0
@export var focus_offset: Vector3 = Vector3(0, 1.2, -2.5)
@export var compass_size: float = 80.0

# ─── Referências de nós ──────────────────────────────────────────────────────
@onready var sub_viewport: SubViewport = get_node_or_null("SubViewport")
@onready var camera_3d: Camera3D = get_node_or_null("SubViewport/Camera3D")
@onready var directional_light: DirectionalLight3D = get_node_or_null("SubViewport/DirectionalLight3D")
@onready var world_env: WorldEnvironment = get_node_or_null("SubViewport/WorldEnvironment")
@onready var model_root: Node3D = get_node_or_null("SubViewport/ModelRoot")
@onready var ground_mesh: MeshInstance3D = get_node_or_null("SubViewport/GroundMesh")

# UI Controls (criados dinamicamente)
var _controls_container: Control = null
var _distance_slider: HSlider = null
var _btn_reset_camera: Button = null
var _btn_toggle_orbit: Button = null
var _btn_toggle_focus: Button = null
var _btn_scale_ref: Button = null
var _elevation_slider: VSlider = null
var _info_label: Label = null
var _touch_indicator: Label = null

# ─── Estado interno ──────────────────────────────────────────────────────────
var _current_model: Node3D = null
var _comparison_model: Node3D = null
var _comparison_mode: bool = false
var _camera_distance: float = 8.0
var _camera_angle_y: float = 0.0  # radianos
var _camera_angle_x: float = 0.314  # ~18 graus
var _is_focus_mode: bool = false
var _target_position: Vector3 = Vector3.ZERO
var _orbit_angle_y: float = 0.0
var _last_input_time: float = 0.0
var _auto_orbit_resume_delay: float = 3.0
var _auto_orbit_enabled_before_focus: bool = true
var _is_dragging: bool = false
var _drag_start: Vector2 = Vector2.ZERO
var _last_mouse_pos: Vector2 = Vector2.ZERO
var _gamepad_orbit_deadzone: float = 0.15
var _gamepad_zoom_deadzone: float = 0.15
var _ui_visible: bool = true
var _is_touch_device: bool = false
var _touch_points: Array[Vector2] = []

# Escala de referência (T4.3)
var _show_scale_reference: bool = false
var _scale_silhouette: MeshInstance3D = null
var _scale_grid: MeshInstance3D = null

# Loading Progress Bar 3D (T5.2)
var _loading_progress_ring: MeshInstance3D = null
var _loading_progress_shader: ShaderMaterial = null
var _loading_visible: bool = false
var _loading_progress: float = 0.0

# ─── Inicialização ───────────────────────────────────────────────────────────

func _ready() -> void:
	_setup_responsive_viewport()
	_setup_ground()
	_setup_ui_controls()
	_apply_theme()
	_setup_lighting()
	_setup_loading_progress_bar()
	_update_camera_transform()
	set_process(true)
	set_process_input(true)

func _setup_responsive_viewport() -> void:
	if sub_viewport:
		sub_viewport.size = get_viewport_rect().size

func _setup_ground() -> void:
	if not ground_mesh:
		return
	var ground_mat: StandardMaterial3D = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.08, 0.07, 0.08, 1.0)
	ground_mat.metallic = 0.05
	ground_mat.roughness = 0.85
	ground_mat.clearcoat = 0.15
	ground_mat.clearcoat_roughness = 0.2
	ground_mat.specular = 0.3
	ground_mesh.material_override = ground_mat
	_setup_reflection_probe()
	_setup_ambient_particles()

func _setup_reflection_probe() -> void:
	if not sub_viewport:
		return
	var probe: ReflectionProbe = ReflectionProbe.new()
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.position = Vector3(0, 2, 0)
	probe.size = Vector3(50, 20, 50)
	probe.intensity = 0.8
	probe.interior = false
	probe.enable_shadows = true
	probe.cull_mask = 1
	sub_viewport.add_child(probe)

func _setup_ambient_particles() -> void:
	if not sub_viewport:
		return
	var particles: GPUParticles3D = GPUParticles3D.new()
	particles.amount = 8
	particles.lifetime = 12.0
	particles.one_shot = false
	particles.preprocess = 2.0
	particles.speed_scale = 0.3
	particles.local_coords = false

	var particle_mat: StandardMaterial3D = StandardMaterial3D.new()
	particle_mat.shading_mode = StandardMaterial3D.SHADING_MODE_UNSHADED
	particle_mat.albedo_color = Color(1.0, 0.85, 0.4, 0.6)
	particle_mat.emission = Color(1.0, 0.85, 0.4, 0.8)
	particle_mat.emission_energy_multiplier = 2.0
	particle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	particle_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	particles.material_override = particle_mat

	var proc_mat: ParticleProcessMaterial = ParticleProcessMaterial.new()
	proc_mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	proc_mat.emission_box_extents = Vector3(20, 8, 20)
	proc_mat.gravity = Vector3(0, -0.3, 0)
	proc_mat.initial_velocity_min = 0.2
	proc_mat.initial_velocity_max = 0.5
	proc_mat.spread = 45.0
	proc_mat.scale_min = 0.1
	proc_mat.scale_max = 0.2
	particles.process_material = proc_mat

	sub_viewport.add_child(particles)

# ─── Loading Progress Bar 3D (T5.2) ────────────────────────────────────────

func _setup_loading_progress_bar() -> void:
	if not sub_viewport:
		return
	_loading_progress_ring = MeshInstance3D.new()
	var ring_mesh: ArrayMesh = _create_ring_mesh(2.5, 0.15, 64)
	_loading_progress_ring.mesh = ring_mesh
	_loading_progress_ring.position = Vector3(0, 3.0, -5.0)
	_loading_progress_ring.visible = false
	sub_viewport.add_child(_loading_progress_ring)

func _create_ring_mesh(p_radius: float, p_thickness: float, p_segments: int) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(p_segments + 1):
		var angle = (i / p_segments) * TAU
		var cos_a = cos(angle)
		var sin_a = sin(angle)
		st.set_uv(Vector2(float(i) / p_segments, 0.0))
		st.add_vertex(Vector3(cos_a * (p_radius - p_thickness), 0.0, sin_a * (p_radius - p_thickness)))
		st.set_uv(Vector2(float(i) / p_segments, 1.0))
		st.add_vertex(Vector3(cos_a * (p_radius + p_thickness), 0.0, sin_a * (p_radius + p_thickness)))
	var mesh: ArrayMesh = ArrayMesh.new()
	st.commit(mesh)
	return mesh

func show_loading(p_status: String = "Carregando...") -> void:
	_loading_visible = true
	_loading_progress = 0.0
	if _loading_progress_ring:
		_loading_progress_ring.visible = true
		_loading_progress_ring.global_position = _target_position + Vector3(0, 3.0, -5.0)

func update_loading(p_progress: float, p_status: String = "") -> void:
	_loading_progress = clamp(p_progress, 0.0, 1.0)
	if p_status != "":
		pass # _loading_status = p_status

func hide_loading() -> void:
	_loading_visible = false
	if _loading_progress_ring:
		_loading_progress_ring.visible = false
	_loading_progress = 0.0

func _setup_ui_controls() -> void:
	_controls_container = Control.new()
	_controls_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_controls_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_controls_container)

	var margin_container = MarginContainer.new()
	margin_container.set_anchors_preset(Control.PRESET_CENTER_TOP)
	margin_container.theme_type_variation = "panel"
	margin_container.add_theme_constant_override("margin_top", 16)
	margin_container.add_theme_constant_override("margin_bottom", 16)
	margin_container.add_theme_constant_override("margin_left", 16)
	margin_container.add_theme_constant_override("margin_right", 16)
	_controls_container.add_child(margin_container)

	var vbox = VBoxContainer.new()
	margin_container.add_child(vbox)

	var top_hbox = HBoxContainer.new()
	vbox.add_child(top_hbox)

	_btn_reset_camera = Button.new()
	_btn_reset_camera.text = "⌂ Reset"
	_btn_reset_camera.tooltip_text = "Resetar câmera (R)"
	_btn_reset_camera.pressed.connect(_on_reset_camera_pressed)
	top_hbox.add_child(_btn_reset_camera)

	_btn_toggle_orbit = Button.new()
	_btn_toggle_orbit.text = "⏸️ Pausar Órbita"
	_btn_toggle_orbit.toggle_mode = true
	_btn_toggle_orbit.button_pressed = auto_orbit_enabled
	_btn_toggle_orbit.tooltip_text = "Pausar/Retomar auto-órbita (O)"
	_btn_toggle_orbit.pressed.connect(_on_toggle_orbit_toggled)
	top_hbox.add_child(_btn_toggle_orbit)

	_btn_toggle_focus = Button.new()
	_btn_toggle_focus.text = "🎯 Foco"
	_btn_toggle_focus.toggle_mode = true
	_btn_toggle_focus.button_pressed = _is_focus_mode
	_btn_toggle_focus.tooltip_text = "Modo foco centralizado (F)"
	_btn_toggle_focus.pressed.connect(_on_toggle_focus_toggled)
	top_hbox.add_child(_btn_toggle_focus)

	_btn_scale_ref = Button.new()
	_btn_scale_ref.text = "📏 Escala"
	_btn_scale_ref.tooltip_text = "Mostrar escala de referência"
	_btn_scale_ref.pressed.connect(_on_toggle_scale_ref_toggled)
	top_hbox.add_child(_btn_scale_ref)

	var btn_details := Button.new()
	btn_details.text = "📋 Detalhes"
	btn_details.tooltip_text = "Abrir/fechar detalhes da unidade"
	btn_details.pressed.connect(func() -> void: details_toggled.emit())
	top_hbox.add_child(btn_details)

	_touch_indicator = Label.new()
	_touch_indicator.text = "💡 Pinça: zoom | Dois dedos: rotacionar | Double-tap: reset"
	_touch_indicator.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7, 1))
	_touch_indicator.add_theme_font_size_override("font_size", 10)
	_touch_indicator.visible = false
	vbox.add_child(_touch_indicator)

	_distance_slider = HSlider.new()
	_distance_slider.visible = false
	_distance_slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_distance_slider.min_value = camera_min_distance
	_distance_slider.max_value = camera_max_distance
	_distance_slider.value = _camera_distance
	_distance_slider.step = 0.1
	_distance_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_distance_slider.custom_minimum_size = Vector2(200, 24)
	_distance_slider.value_changed.connect(_on_distance_slider_changed)
	vbox.add_child(_distance_slider)

	var bottom_hbox = HBoxContainer.new()
	bottom_hbox.visible = false
	bottom_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_hbox.alignment = HBoxContainer.ALIGNMENT_END
	vbox.add_child(bottom_hbox)

	_elevation_slider = VSlider.new()
	_elevation_slider.visible = false
	_elevation_slider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elevation_slider.min_value = -1.047  # -60 graus
	_elevation_slider.max_value = 1.396   # 80 graus
	_elevation_slider.value = _camera_angle_x
	_elevation_slider.step = 0.01
	_elevation_slider.custom_minimum_size = Vector2(24, 120)
	_elevation_slider.value_changed.connect(_on_elevation_slider_changed)
	bottom_hbox.add_child(_elevation_slider)

	_info_label = Label.new()
	_info_label.visible = false
	_info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info_label.text = "Dist: %.1f | Az: %.0f° | El: %.0f°" % [_camera_distance, rad_to_deg(_camera_angle_y), rad_to_deg(_camera_angle_x)]
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_info_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	bottom_hbox.add_child(_info_label)

func _setup_compass() -> void:
	pass

func _apply_theme() -> void:
	pass

func _setup_lighting() -> void:
	pass

# ─── UI Callbacks ────────────────────────────────────────────────────────────

func _on_reset_camera_pressed() -> void:
	reset_camera()
	_last_input_time = Time.get_ticks_msec() / 1000.0

func _on_toggle_orbit_toggled() -> void:
	auto_orbit_enabled = not auto_orbit_enabled
	if _btn_toggle_orbit:
		_btn_toggle_orbit.text = "▶️ Retomar Órbita" if not auto_orbit_enabled else "⏸️ Pausar Órbita"
	_last_input_time = Time.get_ticks_msec() / 1000.0

func _on_toggle_focus_toggled() -> void:
	_is_focus_mode = not _is_focus_mode
	if _btn_toggle_focus:
		_btn_toggle_focus.text = "🎯 Foco" if _is_focus_mode else "🎯 Foco"
	set_camera_focus_mode(_is_focus_mode)
	_last_input_time = Time.get_ticks_msec() / 1000.0

func _on_toggle_scale_ref_toggled() -> void:
	_show_scale_reference = not _show_scale_reference
	if _show_scale_reference:
		_create_scale_reference()
	else:
		_remove_scale_reference()
	_last_input_time = Time.get_ticks_msec() / 1000.0

func _on_distance_slider_changed(value: float) -> void:
	_camera_distance = value
	_last_input_time = Time.get_ticks_msec() / 1000.0
	_update_camera_transform()

func _on_elevation_slider_changed(value: float) -> void:
	_camera_angle_x = value
	_last_input_time = Time.get_ticks_msec() / 1000.0
	_update_camera_transform()

# ─── Process & Input ─────────────────────────────────────────────────────────

func _process(delta: float) -> void:
	if _battle_active:
		_update_battle_simulation(delta)
	if _arena_unit != null and is_instance_valid(_arena_unit):
		_update_arena_unit(delta)
	if auto_orbit_enabled and not _is_focus_mode and not _is_dragging and not _battle_active and _arena_unit == null:
		var now = Time.get_ticks_msec() / 1000.0
		var time_since_input = now - _last_input_time
		if time_since_input >= _auto_orbit_resume_delay:
			_orbit_angle_y += auto_orbit_speed * delta / 1000.0
			_camera_angle_y = _orbit_angle_y
			_update_camera_transform()

var _pinch_touches: Dictionary = {}
var _last_pinch_dist: float = 0.0

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_pinch_touches[event.index] = event.position
			if _pinch_touches.size() == 2:
				var pts: Array = _pinch_touches.values()
				_last_pinch_dist = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
				_is_dragging = false
		else:
			_pinch_touches.erase(event.index)
			if _pinch_touches.size() < 2:
				_last_pinch_dist = 0.0
	elif event is InputEventScreenDrag:
		_pinch_touches[event.index] = event.position
		if _pinch_touches.size() == 2:
			var pts: Array = _pinch_touches.values()
			var new_dist: float = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if _last_pinch_dist > 0.0:
				var delta_pinch: float = _last_pinch_dist - new_dist
				adjust_camera_distance(delta_pinch * 0.025)
			_last_pinch_dist = new_dist
			return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_is_dragging = true
			_drag_start = event.position
			_last_mouse_pos = event.position
		elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			var was_tap: bool = _is_dragging and _drag_start.distance_to(event.position) < 12.0
			_is_dragging = false
			if was_tap and _arena_unit != null and is_instance_valid(_arena_unit) and camera_3d != null:
				_command_arena_move_to_screen_pos(event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			adjust_camera_distance(-0.6)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			adjust_camera_distance(0.6)
	elif event is InputEventMagnifyGesture:
		var zoom_delta: float = (1.0 - event.factor) * 4.0
		adjust_camera_distance(zoom_delta)
	elif event is InputEventMouseMotion and _is_dragging and _pinch_touches.size() < 2:
		var delta = event.position - _last_mouse_pos
		_last_mouse_pos = event.position
		var sensitivity = 0.008
		_camera_angle_y += delta.x * sensitivity
		_camera_angle_x = 0.32  # Terreno fixo (~18° acima do chão), apenas 360° + Zoom
		_orbit_angle_y = _camera_angle_y
		_update_camera_transform()

# ─── Câmera ──────────────────────────────────────────────────────────────────

func _update_camera_transform() -> void:
	if not camera_3d:
		return
	var x = _camera_distance * sin(_camera_angle_y) * cos(_camera_angle_x)
	var y = _camera_distance * sin(_camera_angle_x)
	var z = _camera_distance * cos(_camera_angle_y) * cos(_camera_angle_x)
	camera_3d.global_position = _target_position + Vector3(x, y, z)
	camera_3d.look_at(_target_position, Vector3.UP)
	if _distance_slider and abs(_distance_slider.value - _camera_distance) > 0.01:
		_distance_slider.value = _camera_distance
	if _elevation_slider and abs(_elevation_slider.value - _camera_angle_x) > 0.01:
		_elevation_slider.value = _camera_angle_x
	camera_changed.emit(camera_3d.global_position, _target_position)

func set_camera_focus_mode(enabled: bool) -> void:
	_is_focus_mode = enabled
	if enabled:
		_animate_camera_to_focus()
	else:
		_animate_camera_exit_focus()

func _animate_camera_to_focus() -> void:
	pass

func _animate_camera_exit_focus() -> void:
	pass

func adjust_camera_distance(delta: float) -> void:
	var new_dist = clamp(_camera_distance + delta, camera_min_distance, camera_max_distance)
	if abs(new_dist - _camera_distance) > 0.01:
		_camera_distance = new_dist
		if _distance_slider:
			_distance_slider.value = _camera_distance
		_update_camera_transform()

func rotate_camera(delta_y: float, delta_x: float) -> void:
	_camera_angle_y += delta_y
	_camera_angle_x = clamp(_camera_angle_x + delta_x, -1.047, 1.396)
	_update_camera_transform()

func reset_camera() -> void:
	_camera_distance = camera_default_distance
	_camera_angle_y = 0.0
	_camera_angle_x = 0.314
	_target_position = Vector3.ZERO
	_orbit_angle_y = 0.0
	if _distance_slider:
		_distance_slider.value = _camera_distance
	if _elevation_slider:
		_elevation_slider.value = _camera_angle_x
	_update_camera_transform()

func set_ui_visible(visible: bool) -> void:
	_ui_visible = visible
	if _controls_container:
		_controls_container.visible = visible
	ui_controls_visibility_changed.emit(visible)

func set_compact_controls(p_compact: bool) -> void:
	pass

# ─── Modelo ──────────────────────────────────────────────────────────────────

func load_model(model: Node3D) -> void:
	if model == null or not is_instance_valid(model):
		return
	if model.get_parent() != null:
		model.get_parent().remove_child(model)
	clear_model()
	_current_model = model
	if model_root and is_instance_valid(model):
		model_root.add_child(model)
		_center_and_frame_model(model)
		reset_camera()
		camera_changed.emit(camera_3d.global_position, _target_position)
	if _show_scale_reference:
		_update_scale_reference_position()

func set_comparison_mode(p_enabled: bool) -> void:
	_comparison_mode = p_enabled
	if not p_enabled:
		clear_comparison_model()

func set_comparison_model(model: Node3D) -> void:
	clear_comparison_model()
	_comparison_model = model
	if model_root and model:
		model_root.add_child(model)
		_position_comparison_model()
		_frame_both_models()

func clear_comparison_model() -> void:
	if _comparison_model and is_instance_valid(_comparison_model):
		_comparison_model.queue_free()
	_comparison_model = null

func _position_comparison_model() -> void:
	if not _current_model or not _comparison_model:
		return
	var bbox_a = _calculate_aabb(_current_model)
	var bbox_b = _calculate_aabb(_comparison_model)
	if bbox_a.size == Vector3.ZERO or bbox_b.size == Vector3.ZERO:
		return
	var separation = max(bbox_a.size.x, bbox_b.size.x) + 3.0
	_comparison_model.position = _current_model.position + Vector3(separation, 0, 0)

func _frame_both_models() -> void:
	if not _current_model or not _comparison_model:
		return
	var bbox_a = _calculate_aabb(_current_model)
	var bbox_b = _calculate_aabb(_comparison_model)
	if bbox_a.size == Vector3.ZERO or bbox_b.size == Vector3.ZERO:
		return
	var min_x = min(bbox_a.position.x, bbox_b.position.x)
	var max_x = max(bbox_a.position.x + bbox_a.size.x, bbox_b.position.x + bbox_b.size.x)
	var min_z = min(bbox_a.position.z, bbox_b.position.z)
	var max_z = max(bbox_a.position.z + bbox_a.size.z, bbox_b.position.z + bbox_b.size.z)
	var min_y = min(bbox_a.position.y, bbox_b.position.y)
	var max_y = max(bbox_a.position.y + bbox_a.size.y, bbox_b.position.y + bbox_b.size.y)
	var combined_bbox = AABB(Vector3(min_x, min_y, min_z), Vector3(max_x - min_x, max_y - min_y, max_z - min_z))
	_target_position = combined_bbox.position + combined_bbox.size * 0.5
	_update_ground_size(combined_bbox)
	_camera_distance = _get_ideal_distance_combined(combined_bbox)
	_orbit_angle_y = _camera_angle_y
	if _distance_slider:
		_distance_slider.min_value = camera_min_distance
		_distance_slider.max_value = camera_max_distance
		_distance_slider.value = _camera_distance
	if _elevation_slider:
		_elevation_slider.value = _camera_angle_x
	reset_camera()

func clear_model() -> void:
	if _current_model and is_instance_valid(_current_model):
		_current_model.queue_free()
	_current_model = null
	clear_comparison_model()

func _center_and_frame_model(model: Node3D) -> void:
	var bbox = _calculate_aabb(model)
	if bbox.size == Vector3.ZERO:
		return
	var center = bbox.position + bbox.size * 0.5
	model.position = -center
	_target_position = Vector3.ZERO
	_update_ground_size(bbox)
	_camera_distance = _get_ideal_distance(model)
	_orbit_angle_y = _camera_angle_y
	if _distance_slider:
		_distance_slider.min_value = camera_min_distance
		_distance_slider.max_value = camera_max_distance
		_distance_slider.value = _camera_distance
	if _elevation_slider:
		_elevation_slider.value = _camera_angle_x

func _update_ground_size(bbox: AABB) -> void:
	if not ground_mesh:
		return
	var max_dim = max(bbox.size.x, bbox.size.z)
	var ground_size = max(max_dim * 2.5, 10.0)
	var cell_size = 1.0
	var grid_cells = max(int(ground_size / cell_size), 10)
	grid_cells = min(grid_cells, 80)
	var grid_mesh = _create_grid_mesh(ground_size, grid_cells, cell_size)
	ground_mesh.mesh = grid_mesh
	ground_mesh.position = Vector3(0, -0.01, 0)

func _create_grid_mesh(p_size: float, p_cells: int, p_cell_size: float) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	var half = p_size * 0.5
	var gold_color = Color(0.83, 0.69, 0.22, 0.25)
	var gold_major = Color(0.83, 0.69, 0.22, 0.5)
	var center_color = Color(0.83, 0.69, 0.22, 0.7)
	for i in range(p_cells + 1):
		var z = -half + i * p_cell_size
		var is_major = (i % 5 == 0)
		var is_center = (i == p_cells / 2)
		var c = center_color if is_center else (gold_major if is_major else gold_color)
		st.set_color(c)
		st.add_vertex(Vector3(-half, 0.0, z))
		st.add_vertex(Vector3(half, 0.0, z))
	for i in range(p_cells + 1):
		var x = -half + i * p_cell_size
		var is_major = (i % 5 == 0)
		var is_center = (i == p_cells / 2)
		var c = center_color if is_center else (gold_major if is_major else gold_color)
		st.set_color(c)
		st.add_vertex(Vector3(x, 0.0, -half))
		st.add_vertex(Vector3(x, 0.0, half))
	var mesh = ArrayMesh.new()
	st.commit(mesh)
	return mesh

func _get_ideal_distance(model: Node3D) -> float:
	var bbox = _calculate_aabb(model)
	if bbox.size == Vector3.ZERO:
		return camera_default_distance
	var max_dim = max(bbox.size.x, max(bbox.size.y, bbox.size.z))
	return clamp(max_dim * 2.2, camera_min_distance, camera_max_distance)

func _get_ideal_distance_combined(bbox: AABB) -> float:
	if bbox.size == Vector3.ZERO:
		return camera_default_distance
	var max_dim = max(bbox.size.x, max(bbox.size.y, bbox.size.z))
	return clamp(max_dim * 2.5, camera_min_distance, camera_max_distance)

func _calculate_aabb(node: Node3D) -> AABB:
	var min_v = Vector3(1e9, 1e9, 1e9)
	var max_v = Vector3(-1e9, -1e9, -1e9)
	var found = false
	var stack = [node]
	while stack.size() > 0:
		var n = stack.pop_front()
		if n is MeshInstance3D:
			var b = n.get_aabb()
			var mesh_global = (n as MeshInstance3D).global_transform * b
			min_v = min_v.min(mesh_global.position)
			max_v = max_v.max(mesh_global.position + mesh_global.size)
			found = true
		for child in n.get_children():
			stack.push_back(child)
	if not found:
		return AABB(Vector3.ZERO, Vector3(1, 1, 1))
	return AABB(min_v, max_v - min_v)

# ─── Escala de Referência (T4.3) ────────────────────────────────────────────

func _create_scale_reference() -> void:
	if not sub_viewport:
		return
	_scale_silhouette = MeshInstance3D.new()
	var capsule = CapsuleMesh.new()
	capsule.height = 1.7
	capsule.radius = 0.35
	_scale_silhouette.mesh = capsule
	var sil_mat = StandardMaterial3D.new()
	sil_mat.albedo_color = Color(0.83, 0.69, 0.22, 0.3)
	sil_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sil_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_scale_silhouette.material_override = sil_mat
	sub_viewport.add_child(_scale_silhouette)
	_update_scale_reference_position()

	_scale_grid = MeshInstance3D.new()
	var grid_mesh = _create_metric_grid_mesh(40.0, 1.0)
	_scale_grid.mesh = grid_mesh
	var grid_mat = StandardMaterial3D.new()
	grid_mat.albedo_color = Color(0.83, 0.69, 0.22, 0.15)
	grid_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grid_mat.unshaded = true
	_scale_grid.material_override = grid_mat
	_scale_grid.position = Vector3(0, -0.02, 0)
	sub_viewport.add_child(_scale_grid)

func _create_metric_grid_mesh(p_size: float, p_cell_size: float) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_LINES)
	var half = p_size * 0.5
	var cells = int(p_size / p_cell_size)
	var gold_normal = Color(0.83, 0.69, 0.22, 0.1)
	var gold_major = Color(0.83, 0.69, 0.22, 0.3)
	var gold_axis = Color(0.83, 0.69, 0.22, 0.5)
	for i in range(cells + 1):
		var z = -half + i * p_cell_size
		var is_major = (i % 5 == 0)
		var is_center = (i == cells / 2)
		var c = gold_axis if is_center else (gold_major if is_major else gold_normal)
		st.set_color(c)
		st.add_vertex(Vector3(-half, 0.0, z))
		st.add_vertex(Vector3(half, 0.0, z))
	for i in range(cells + 1):
		var x = -half + i * p_cell_size
		var is_major = (i % 5 == 0)
		var is_center = (i == cells / 2)
		var c = gold_axis if is_center else (gold_major if is_major else gold_normal)
		st.set_color(c)
		st.add_vertex(Vector3(x, 0.0, -half))
		st.add_vertex(Vector3(x, 0.0, half))
	var mesh = ArrayMesh.new()
	st.commit(mesh)
	return mesh

func _remove_scale_reference() -> void:
	if _scale_silhouette and is_instance_valid(_scale_silhouette):
		_scale_silhouette.queue_free()
	_scale_silhouette = null
	if _scale_grid and is_instance_valid(_scale_grid):
		_scale_grid.queue_free()
	_scale_grid = null

func _update_scale_reference_position() -> void:
	if _show_scale_reference and _scale_silhouette and _current_model:
		var bbox = _calculate_aabb(_current_model)
		_scale_silhouette.position = Vector3(0, -bbox.size.y * 0.5 + 0.85, 2.5)

# ─── Coleta de Meshes ────────────────────────────────────────────────────────

func _collect_meshes(node: Node, p_meshes: Array) -> void:
	if node is MeshInstance3D:
		p_meshes.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child, p_meshes)

# ─── Animação ────────────────────────────────────────────────────────────────

func play_animation(anim_name: String, _p_loop: bool = false, p_speed: float = 1.0) -> bool:
	if _current_model == null or not is_instance_valid(_current_model):
		return false
	var ml: Node = get_node_or_null("/root/ModelLibrary")
	if ml != null and ml.has_method("switch_aom_action") and _current_model.has_meta("aom_bundle_dir"):
		ml.switch_aom_action(_current_model, anim_name)
		var ap_aom: AnimationPlayer = _find_anim_player_recursive(_current_model)
		if ap_aom != null:
			ap_aom.speed_scale = p_speed
		return true
	var ap: AnimationPlayer = _find_anim_player_recursive(_current_model)
	if ap != null and ap.has_animation(anim_name):
		ap.play(anim_name, -1.0, p_speed)
		return true
	return false

func stop_animation() -> void:
	if _current_model == null or not is_instance_valid(_current_model):
		return
	var ap: AnimationPlayer = _find_anim_player_recursive(_current_model)
	if ap != null:
		ap.stop()

func _find_anim_player_recursive(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found: AnimationPlayer = _find_anim_player_recursive(child)
		if found != null:
			return found
	return null

func set_animation_speed(p_speed: float) -> void:
	if _current_model == null or not is_instance_valid(_current_model):
		return
	var ap: AnimationPlayer = _find_anim_player_recursive(_current_model)
	if ap != null:
		ap.speed_scale = p_speed

func set_animation_loop(_p_loop: bool) -> void:
	pass

# ─── Theme Helper ────────────────────────────────────────────────────────────

func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
	if has_theme_color(p_name):
		return get_theme_color(p_name)
	return p_fallback

# ─── Simulador de Batalha 3D (Time A vs Time B) ──────────────────────────────

signal battle_status_changed(alive_a: int, alive_b: int, active: bool)
signal details_toggled()

var _battle_active: bool = false
var _battle_units: Array[Dictionary] = []

func start_battle_simulation(team_a: Array, team_b: Array) -> void:
	stop_battle_simulation()
	clear_model()
	if model_root == null:
		return
	_spawn_battle_team(team_a, "A", -4.5)
	_spawn_battle_team(team_b, "B", 4.5)
	_battle_active = not _battle_units.is_empty()
	_camera_distance = 14.0
	_camera_angle_x = 0.38
	_target_position = Vector3.ZERO
	_update_camera_transform()
	_emit_battle_counts()

func stop_battle_simulation() -> void:
	_battle_active = false
	for u in _battle_units:
		var n = u.get("node", null)
		if n != null and is_instance_valid(n):
			n.queue_free()
	_battle_units.clear()
	battle_status_changed.emit(0, 0, false)

func _spawn_battle_team(entries: Array, team_id: String, x_start: float) -> void:
	var ml: Node = get_node_or_null("/root/ModelLibrary")
	if ml == null or not ml.has_method("create_unit_visual"):
		return
	var idx: int = 0
	var faction: String = "player" if team_id == "A" else "enemy"
	for entry in entries:
		var udata: Dictionary = entry.get("unit_data", {})
		var qty: int = clampi(int(entry.get("qty", 1)), 1, 10)
		var pantheon: String = String(udata.get("pantheon", "greek"))
		var uid: String = String(udata.get("id", "villager"))
		var major_god: String = String(udata.get("major_god", ""))
		var is_hero: bool = String(udata.get("category", "")) == "heroes"
		var hp_val: float = float(udata.get("hp", 100))
		if hp_val <= 0.0:
			hp_val = 100.0
		var dmg_val: float = float(udata.get("attack", 12))
		if dmg_val <= 0.0:
			dmg_val = 12.0
		var is_ranged: bool = String(udata.get("category", "")) == "archers"
		for _i in range(qty):
			var node: Node3D = ml.create_unit_visual(pantheon, uid, faction, is_hero, major_god)
			if node == null:
				continue
			var col: int = idx / 4
			var row: int = idx % 4
			var x_pos: float = x_start + (col * -1.4 if team_id == "A" else col * 1.4)
			var z_pos: float = (row - 1.5) * 1.6
			node.position = Vector3(x_pos, 0.0, z_pos)
			model_root.add_child(node)
			_battle_units.append({
				"node": node,
				"team": team_id,
				"hp": hp_val,
				"max_hp": hp_val,
				"dmg": dmg_val,
				"range": 4.2 if is_ranged else 1.5,
				"speed": 2.2,
				"cooldown": 0.0,
				"state": "idle",
				"ranged": is_ranged,
				"alive": true,
			})
			idx += 1

func _update_battle_simulation(delta: float) -> void:
	var ml: Node = get_node_or_null("/root/ModelLibrary")
	var alive_a: int = 0
	var alive_b: int = 0
	for u in _battle_units:
		if not bool(u["alive"]):
			continue
		if String(u["team"]) == "A":
			alive_a += 1
		else:
			alive_b += 1
	if alive_a == 0 or alive_b == 0:
		_battle_active = false
		_emit_battle_counts()
		return
	for u in _battle_units:
		if not bool(u["alive"]):
			continue
		var node: Node3D = u["node"]
		if not is_instance_valid(node):
			u["alive"] = false
			continue
		var target: Dictionary = _find_nearest_enemy(u)
		if target.is_empty():
			continue
		var tnode: Node3D = target["node"]
		var diff: Vector3 = tnode.position - node.position
		diff.y = 0.0
		var dist: float = diff.length()
		if dist > 0.05:
			node.look_at(node.global_position + diff.normalized(), Vector3.UP)
		u["cooldown"] = maxf(0.0, float(u["cooldown"]) - delta)
		if dist > float(u["range"]):
			node.position += diff.normalized() * float(u["speed"]) * delta
			if String(u["state"]) != "walk":
				u["state"] = "walk"
				if ml != null and ml.has_method("switch_aom_action"):
					ml.switch_aom_action(node, "walk")
		else:
			var atk_act: String = "ranged_attack" if bool(u["ranged"]) else "attack"
			if String(u["state"]) != atk_act:
				u["state"] = atk_act
				if ml != null and ml.has_method("switch_aom_action"):
					ml.switch_aom_action(node, atk_act)
			if float(u["cooldown"]) <= 0.0:
				u["cooldown"] = 1.1
				target["hp"] = float(target["hp"]) - float(u["dmg"])
				if float(target["hp"]) <= 0.0:
					target["alive"] = false
					target["state"] = "death"
					if ml != null and ml.has_method("switch_aom_action"):
						ml.switch_aom_action(tnode, "death")
					_emit_battle_counts()

func _find_nearest_enemy(u: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_dist: float = 99999.0
	var my_pos: Vector3 = (u["node"] as Node3D).position
	var my_team: String = String(u["team"])
	for other in _battle_units:
		if not bool(other["alive"]) or String(other["team"]) == my_team:
			continue
		var onode = other["node"]
		if not is_instance_valid(onode):
			continue
		var d: float = my_pos.distance_to((onode as Node3D).position)
		if d < best_dist:
			best_dist = d
			best = other
	return best

func _emit_battle_counts() -> void:
	var a: int = 0
	var b: int = 0
	for u in _battle_units:
		if bool(u["alive"]):
			if String(u["team"]) == "A":
				a += 1
			else:
				b += 1
	battle_status_changed.emit(a, b, _battle_active)

# ─── Arena de Teste Guerreiro (Espantalho em Pose T) ─────────────────────────

var _arena_root: Node3D = null
var _arena_unit: Node3D = null
var _arena_dummy: Node3D = null

func start_training_arena(unit_data: Dictionary) -> void:
	stop_battle_simulation()
	stop_training_arena()
	var existing_model: Node3D = _current_model
	if existing_model != null and is_instance_valid(existing_model):
		if existing_model.get_parent() != null:
			existing_model.get_parent().remove_child(existing_model)
		_current_model = null
	clear_model()
	if model_root == null:
		return
	_arena_root = Node3D.new()
	_arena_root.name = "TrainingArenaRoot"
	model_root.add_child(_arena_root)

	# Terreno da arena com física (StaticBody3D + CollisionShape3D)
	var ground_body := StaticBody3D.new()
	ground_body.name = "ArenaGroundBody"
	var ground := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 6.5
	cyl.bottom_radius = 6.8
	cyl.height = 0.2
	ground.mesh = cyl
	ground.position = Vector3(0.0, -0.1, 0.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.28, 0.48, 0.20)
	gmat.roughness = 0.92
	ground.material_override = gmat
	ground_body.add_child(ground)
	var col := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 6.5
	cshape.height = 0.2
	col.shape = cshape
	col.position = Vector3(0.0, -0.1, 0.0)
	ground_body.add_child(col)
	_arena_root.add_child(ground_body)

	# Espantalho em Pose T em (1.8, 0, 0)
	_arena_dummy = _build_tpose_dummy()
	_arena_dummy.position = Vector3(1.8, 0.0, 0.0)
	_arena_root.add_child(_arena_dummy)

	# Usar o modelo 3D real já carregado na Galeria (evita boneco azul procedural)
	if existing_model != null and is_instance_valid(existing_model):
		_arena_unit = existing_model
	else:
		var ml: Node = get_node_or_null("/root/ModelLibrary")
		if ml != null and ml.has_method("create_unit_visual"):
			var pantheon: String = String(unit_data.get("pantheon", "greek"))
			var uid: String = String(unit_data.get("id", "villager")).replace("olympus_", "")
			var major_god: String = String(unit_data.get("major_god", ""))
			var is_hero: bool = String(unit_data.get("category", "")) == "heroes"
			_arena_unit = ml.create_unit_visual(pantheon, uid, "player", is_hero, major_god)
	if _arena_unit != null:
		_arena_unit.position = Vector3(-1.4, 0.0, 0.0)
		_arena_root.add_child(_arena_unit)
		# Alinhar os pés exatamente sobre o chão (y = 0) pela AABB
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(_arena_unit, meshes)
		var min_y: float = INF
		for mi in meshes:
			if mi.mesh != null:
				var aabb: AABB = mi.global_transform * mi.mesh.get_aabb()
				if aabb.position.y < min_y:
					min_y = aabb.position.y
		if min_y < INF:
			_arena_unit.position.y -= min_y
		_arena_unit.look_at(Vector3(1.8, _arena_unit.position.y, 0.0), Vector3.UP)
		_arena_state = "idle"
		var ml_idle: Node = get_node_or_null("/root/ModelLibrary")
		if ml_idle != null and ml_idle.has_method("switch_aom_action"):
			ml_idle.switch_aom_action(_arena_unit, "idle")

	_camera_distance = 7.5
	_camera_angle_x = 0.34
	_target_position = Vector3(0.2, 0.8, 0.0)
	_update_camera_transform()

var _arena_state: String = "idle"
var _arena_move_target: Vector3 = Vector3.ZERO
var _arena_base_y: float = 0.0

func stop_training_arena() -> void:
	if _arena_root != null and is_instance_valid(_arena_root):
		_arena_root.queue_free()
	_arena_root = null
	_arena_unit = null
	_arena_dummy = null
	_arena_state = "idle"

func trigger_arena_action(action_name: String) -> void:
	if _arena_unit == null or not is_instance_valid(_arena_unit):
		return
	var ml: Node = get_node_or_null("/root/ModelLibrary")
	if action_name == "attack":
		_arena_state = "attack_move"
		if ml != null and ml.has_method("switch_aom_action"):
			ml.switch_aom_action(_arena_unit, "walk")
		return
	_arena_state = action_name
	if ml != null and ml.has_method("switch_aom_action"):
		ml.switch_aom_action(_arena_unit, action_name)
	if action_name == "pray" and _arena_dummy != null and is_instance_valid(_arena_dummy):
		_hit_arena_dummy()

func _command_arena_move_to_screen_pos(screen_pos: Vector2) -> void:
	if camera_3d == null or _arena_unit == null:
		return
	var origin: Vector3 = camera_3d.project_ray_origin(screen_pos)
	var dir: Vector3 = camera_3d.project_ray_normal(screen_pos)
	var hit = Plane(Vector3.UP, 0.0).intersects_ray(origin, dir)
	if hit == null:
		return
	var target: Vector3 = hit as Vector3
	if target.length() > 5.8:
		target = target.normalized() * 5.8
	_arena_move_target = Vector3(target.x, _arena_unit.position.y, target.z)
	_arena_state = "move"
	var ml: Node = get_node_or_null("/root/ModelLibrary")
	if ml != null and ml.has_method("switch_aom_action"):
		ml.switch_aom_action(_arena_unit, "walk")

func _update_arena_unit(delta: float) -> void:
	if _arena_unit == null or not is_instance_valid(_arena_unit):
		return
	var ml: Node = get_node_or_null("/root/ModelLibrary")
	if _arena_state == "move":
		var diff: Vector3 = _arena_move_target - _arena_unit.position
		diff.y = 0.0
		if diff.length() > 0.15:
			_arena_unit.look_at(_arena_unit.global_position + diff.normalized(), Vector3.UP)
			_arena_unit.position += diff.normalized() * 3.0 * delta
		else:
			_arena_state = "idle"
			if ml != null and ml.has_method("switch_aom_action"):
				ml.switch_aom_action(_arena_unit, "idle")
	elif _arena_state == "attack_move" and _arena_dummy != null and is_instance_valid(_arena_dummy):
		var diff: Vector3 = _arena_dummy.position - _arena_unit.position
		diff.y = 0.0
		if diff.length() > 1.35:
			_arena_unit.look_at(_arena_unit.global_position + diff.normalized(), Vector3.UP)
			_arena_unit.position += diff.normalized() * 3.2 * delta
		else:
			_arena_unit.look_at(Vector3(_arena_dummy.position.x, _arena_unit.position.y, _arena_dummy.position.z), Vector3.UP)
			_arena_state = "attacking"
			if ml != null and ml.has_method("switch_aom_action"):
				ml.switch_aom_action(_arena_unit, "attack")
			_hit_arena_dummy()

func _hit_arena_dummy() -> void:
	if _arena_dummy == null or not is_instance_valid(_arena_dummy):
		return
	var tw: Tween = create_tween()
	tw.tween_property(_arena_dummy, "rotation_degrees:z", -14.0, 0.09)
	tw.tween_property(_arena_dummy, "rotation_degrees:z", 8.0, 0.11)
	tw.tween_property(_arena_dummy, "rotation_degrees:z", 0.0, 0.12)

func _build_tpose_dummy() -> Node3D:
	var root := Node3D.new()
	root.name = "TPoseDummy"
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.42, 0.27, 0.15)
	var straw := StandardMaterial3D.new()
	straw.albedo_color = Color(0.76, 0.64, 0.36)
	var target_mat := StandardMaterial3D.new()
	target_mat.albedo_color = Color(0.85, 0.18, 0.18)

	# Poste vertical
	var post := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.07
	pm.bottom_radius = 0.09
	pm.height = 2.0
	post.mesh = pm
	post.position = Vector3(0.0, 1.0, 0.0)
	post.material_override = wood
	root.add_child(post)

	# Braços em Pose T (trava horizontal)
	var arms := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(1.5, 0.12, 0.12)
	arms.mesh = am
	arms.position = Vector3(0.0, 1.45, 0.0)
	arms.material_override = wood
	root.add_child(arms)

	# Torso de palha
	var torso := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.28
	tm.bottom_radius = 0.22
	tm.height = 0.78
	torso.mesh = tm
	torso.position = Vector3(0.0, 1.25, 0.0)
	torso.material_override = straw
	root.add_child(torso)

	# Alvo vermelho no peito
	var bullseye := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.18
	bm.bottom_radius = 0.18
	bm.height = 0.05
	bullseye.mesh = bm
	bullseye.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	bullseye.position = Vector3(-0.27, 1.28, 0.0)
	bullseye.material_override = target_mat
	root.add_child(bullseye)

	# Cabeça de saco
	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.20
	head.mesh = hm
	head.position = Vector3(0.0, 1.82, 0.0)
	head.material_override = straw
	root.add_child(head)

	return root
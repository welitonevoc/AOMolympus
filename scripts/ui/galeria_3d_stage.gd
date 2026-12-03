class CompassControl extends Control:
	## Bússola visual desenhada via _draw: cardeais N/E/S/O + agulha rotativa.
	var angle_rad: float = 0.0

	func set_angle(radians: float) -> void:
		angle_rad = radians
		queue_redraw()

	func _draw() -> void:
		var size: float = min(size.x, size.y)
		var center: Vector2 = size / 2.0
		var radius: float = center * 0.9
		var inner_radius: float = radius * 0.65
		var text_radius: float = radius * 1.15

		# Cores do theme
		var text_color: Color = get_theme_color("font_color") if has_theme_color("font_color") else Color(1, 1, 1)
		var accent_color: Color = get_theme_color("accent_color") if has_theme_color("accent_color") else Color(0.83, 0.69, 0.22)
		var line_color: Color = get_theme_color("separator_color") if has_theme_color("separator_color") else Color(0.83, 0.69, 0.22, 0.3)

		# Círculo externo
		draw_circle(center, radius, line_color, 1.5)

		# Cardeais N / E / S / O
		var cardeais: Array[Dictionary] = [
			{"label": "N", "angle": 0.0},
			{"label": "E", "angle": PI / 2.0},
			{"label": "S", "angle": PI},
			{"label": "O", "angle": -PI / 2.0},
		]
		for c in cardeais:
			var a: float = c["angle"] - angle_rad
			var pos: Vector2 = center + Vector2(sin(a), -cos(a)) * text_radius
			draw_string(camera_3d_get_font(), pos - Vector2(4, 6), c["label"], text_color, 24)

		# Linhas cardeais curtas
		for c in cardeais:
			var a: float = c["angle"] - angle_rad
			var p1: Vector2 = center + Vector2(sin(a), -cos(a)) * inner_radius
			var p2: Vector2 = center + Vector2(sin(a), -cos(a)) * radius
			draw_line(p1, p2, line_color, 2.0)

		# Agulha (aponta para o norte relativo à câmera)
		var needle_a: float = -angle_rad
		var p_needle_inner: Vector2 = center + Vector2(sin(needle_a), -cos(needle_a)) * (inner_radius * 0.3)
		var p_needle_tip: Vector2 = center + Vector2(sin(needle_a), -cos(needle_a)) * radius
		draw_line(p_needle_inner, p_needle_tip, accent_color, 3.0)

		# Centro
		draw_circle(center, 3, accent_color)

	func camera_3d_get_font() -> Font:
		# Fallback: tentar obter fonte do theme, senão retorna null (draw_string usa default)
		if has_theme_font("font"):
			return get_theme_font("font")
		return null


class_name Galeria3DStage
extends SubViewportContainer

## ============================================================================
## Galeria3DStage — Palco 3D responsivo para visualização de modelos na Galeria
## SubViewport adaptativo, câmera orbital, iluminação, chão responsivo,
## controles de câmera visuais, bússola, gamepad, auto-orbit inteligente.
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
@export var controls_margin: float = 16.0

# ─── Referências de nós ──────────────────────────────────────────────────────
@onready var sub_viewport: SubViewport = get_node_or_null("SubViewport")
@onready var camera_3d: Camera3D = get_node_or_null("SubViewport/Camera3D")
@onready var directional_light: DirectionalLight3D = get_node_or_null("SubViewport/DirectionalLight3D")
@onready var world_env: WorldEnvironment = get_node_or_null("SubViewport/WorldEnvironment")
@onready var model_root: Node3D = get_node_or_null("SubViewport/ModelRoot")
@onready var ground_mesh: MeshInstance3D = get_node_or_null("SubViewport/GroundMesh")

# UI Controls (criados dinamicamente)
var _compass: CanvasLayer = null
	var _compass_control: CompassControl = null
var _controls_container: CanvasLayer = null
var _distance_slider: HSlider = null
var _btn_reset_camera: Button = null
var _btn_toggle_orbit: Button = null
var _btn_toggle_focus: Button = nil
var _elevation_slider: VSlider = nil
var _info_label: Label = nil

# ─── Estado interno ──────────────────────────────────────────────────────────
var _current_model: Node3D = null
var _camera_distance: float = 8.0
var _camera_angle_y: float = 0.0  # radianos
var _camera_angle_x: float = 0.314  # ~18 graus
var _is_focus_mode: bool = false
var _target_position: Vector3 = Vector3.ZERO
var _orbit_angle_y: float = 0.0
var _last_input_time: float = 0.0
var _auto_orbit_resume_delay: float = 3.0
var _is_dragging: bool = false
var _drag_start: Vector2 = Vector2.ZERO
var _last_mouse_pos: Vector2 = Vector2.ZERO
var _gamepad_orbit_deadzone: float = 0.15
var _gamepad_zoom_deadzone: float = 0.15
var _ui_visible: bool = true

func _ready() -> void:
	_setup_responsive_viewport()
	_setup_ground()
	_setup_ui_controls()
	_setup_compass()
	_apply_theme()
	_update_camera_transform()
	_set_process(true)
	_set_process_input(true)

func _setup_responsive_viewport() -> void:
	if sub_viewport:
		sub_viewport.size = get_viewport_rect().size
		sub_viewport.stretch = false
		# O SubViewportContainer já faz stretch=true, o viewport interno
		# recebe o tamanho do container automaticamente

func _setup_ground() -> void:
	if not ground_mesh:
		return
	var ground_mat: StandardMaterial3D = StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.15, 0.15, 0.18, 0.6)
	ground_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ground_mat.metallic = 0.0
	ground_mat.roughness = 0.9
	ground_mesh.material_override = ground_mat

func _setup_ui_controls() -> void:
	# CanvasLayer para controles de câmera (overlay sobre o 3D)
	_controls_container = CanvasLayer.new()
	_controls_container.layer = 10
	add_child(_controls_container)
	
	var margin_container = MarginContainer.new()
	margin_container.theme_type_variation = "panel"
	margin_container.add_theme_constant_override("margin_top", 16)
	margin_container.add_theme_constant_override("margin_bottom", 16)
	margin_container.add_theme_constant_override("margin_left", 16)
	margin_container.add_theme_constant_override("margin_right", 16)
	_controls_container.add_child(margin_container)
	
	var vbox = VBoxContainer.new()
	margin_container.add_child(vbox)
	
	# Container superior (reset, orbit toggle, focus toggle)
	var top_hbox = HBoxContainer.new()
	vbox.add_child(top_hbox)
	
	_btn_reset_camera = Button.new()
	_btn_reset_camera.text = "⌂ Reset"
	_btn_reset_camera.tooltip_text = "Resetar câmera (R)"
	_btn_reset_camera.pressed.connect(_on_reset_camera_pressed)
	_btn_reset_camera.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_hbox.add_child(_btn_reset_camera)
	
	_btn_toggle_orbit = Button.new()
	_btn_toggle_orbit.text = "⏸️ Pausar Órbita"
	_btn_toggle_orbit.toggle_mode = true
	_btn_toggle_orbit.button_pressed = auto_orbit_enabled
	_btn_toggle_orbit.tooltip_text = "Pausar/Retomar auto-órbita (O)"
	_btn_toggle_orbit.toggled.connect(_on_toggle_orbit_toggled)
	_btn_toggle_orbit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_hbox.add_child(_btn_toggle_orbit)
	
	_btn_toggle_focus = Button.new()
	_btn_toggle_focus.text = "🎯 Foco"
	_btn_toggle_focus.toggle_mode = true
	_btn_toggle_focus.button_pressed = _is_focus_mode
	_btn_toggle_focus.tooltip_text = "Modo foco centralizado (F)"
	_btn_toggle_focus.toggled.connect(_on_toggle_focus_toggled)
	_btn_toggle_focus.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_hbox.add_child(_btn_toggle_focus)
	
	# Slider de distância (horizontal, embaixo à esquerda)
	_distance_slider = HSlider.new()
	_distance_slider.min_value = camera_min_distance
	_distance_slider.max_value = camera_max_distance
	_distance_slider.value = _camera_distance
	_distance_slider.step = 0.1
	_distance_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_distance_slider.custom_minimum_size = Vector2(200, 24)
	_distance_slider.value_changed.connect(_on_distance_slider_changed)
	vbox.add_child(_distance_slider)
	
	# Container inferior direito (elevação + info)
	var bottom_hbox = HBoxContainer.new()
	bottom_hbox.alignment = HBoxContainer.ALIGNMENT_END
	vbox.add_child(bottom_hbox)
	
	_elevation_slider = VSlider.new()
	_elevation_slider.min_value = -1.047  # -60 graus
	_elevation_slider.max_value = 1.396   # 80 graus
	_elevation_slider.value = _camera_angle_x
	_elevation_slider.step = 0.01
	_elevation_slider.custom_minimum_size = Vector2(24, 120)
	_elevation_slider.value_changed.connect(_on_elevation_slider_changed)
	bottom_hbox.add_child(_elevation_slider)
	
	_info_label = Label.new()
	_info_label.text = "Dist: %.1f | Az: %.0f° | El: %.0f°" % [_camera_distance, rad_to_deg(_camera_angle_y), rad_to_deg(_camera_angle_x)]
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_info_label.add_theme_color_override("font_color", _theme_color("font_color"))
	bottom_hbox.add_child(_info_label)

func _setup_compass() -> void:
	_compass = CanvasLayer.new()
	_compass.layer = 11
	add_child(_compass)
	
	var compass_container = MarginContainer.new()
	compass_container.theme_type_variation = "panel"
	compass_container.add_theme_constant_override("margin_top", 16)
	compass_container.add_theme_constant_override("margin_left", 16)
	compass_container.add_theme_constant_override("margin_right", 16)
	compass_container.add_theme_constant_override("margin_bottom", 16)
	_compass.add_child(compass_container)
	
	var vbox = VBoxContainer.new()
	compass_container.add_child(vbox)
	vbox.alignment = VBoxContainer.ALIGNMENT_CENTER
	
	var compass_ctrl = CompassControl.new()
	compass_ctrl.custom_minimum_size = Vector2(compass_size, compass_size)
	vbox.add_child(compass_ctrl)
	_compass_control = compass_ctrl

func _apply_theme() -> void:
	var theme = load("res://themes/gallery_theme.tres")
	if theme:
		if _controls_container:
			_controls_container.theme = theme
		if _compass:
			_compass.theme = theme

# ─── Métodos Públicos de Controle de Câmera ──────────────────────────────────

func set_auto_orbit(enabled: bool) -> void:
	auto_orbit_enabled = enabled
	if _btn_toggle_orbit:
		_btn_toggle_orbit.button_pressed = enabled
		_btn_toggle_orbit.text = "▶️ Retomar Órbita" if not enabled else "⏸️ Pausar Órbita"

func set_camera_focus_mode(enabled: bool) -> void:
	_is_focus_mode = enabled
	if _btn_toggle_focus:
		_btn_toggle_focus.button_pressed = enabled

func adjust_camera_distance(delta: float) -> void:
	var new_dist = clamp(_camera_distance + delta, camera_min_distance, camera_max_distance)
	if abs(new_dist - _camera_distance) > 0.01:
		_camera_distance = new_dist
		if _distance_slider:
			_distance_slider.value = _camera_distance
		_update_camera_transform()

func rotate_camera(delta_y: float, delta_x: float) -> void:
	_camera_angle_y += delta_y
	_camera_angle_x = clamp(_camera_angle_x + delta_x, -1.047, 1.396)  # -60° a +80°
	_update_camera_transform()

func reset_camera() -> void:
	_camera_distance = camera_default_distance
	_camera_angle_y = 0.0
	_camera_angle_x = 0.314  # ~18 graus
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
	if _compass:
		_compass.visible = visible
	ui_controls_visibility_changed.emit(visible)

# ─── Handlers UI ─────────────────────────────────────────────────────────────

func _on_reset_camera_pressed() -> void:
	reset_camera()
	_last_input_time = Time.get_ticks_msec() / 1000.0

func _on_toggle_orbit_toggled(pressed: bool) -> void:
	auto_orbit_enabled = pressed
	_last_input_time = Time.get_ticks_msec() / 1000.0

func _on_toggle_focus_toggled(pressed: bool) -> void:
	_is_focus_mode = pressed
	if pressed:
		_auto_orbit_enabled_before_focus = auto_orbit_enabled
		auto_orbit_enabled = false
	else:
		auto_orbit_enabled = _auto_orbit_enabled_before_focus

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
	# Auto-orbit inteligente
	if auto_orbit_enabled and not _is_focus_mode and not _is_dragging:
		var now = Time.get_ticks_msec() / 1000.0
		var time_since_input = now - _last_input_time
		
		if time_since_input >= _auto_orbit_resume_delay:
			_orbit_angle_y += auto_orbit_speed * delta / 1000.0
			_camera_angle_y = _orbit_angle_y
			_update_camera_transform()
	
	# Atualizar UI
	_update_compass()
	_update_info_label()
	
	# Processar gamepad
	_process_gamepad(delta)

func _process_gamepad(delta: float) -> void:
	var joy_count = Input.get_connected_joypads().size()
	if joy_count == 0:
		return
	
	var joy_id = Input.get_connected_joypads()[0]
	
	# Stick direito = rotação orbital
	var rx = Input.get_joy_axis(joy_id, JOY_AXIS_2)  # Right stick X
	var ry = Input.get_joy_axis(joy_id, JOY_AXIS_3)  # Right stick Y
	
	if abs(rx) > _gamepad_orbit_deadzone:
		_camera_angle_y += rx * delta * 2.0
		_orbit_angle_y = _camera_angle_y
		_last_input_time = Time.get_ticks_msec() / 1000.0
	
	if abs(ry) > _gamepad_orbit_deadzone:
		_camera_angle_x = clamp(_camera_angle_x + ry * delta * 2.0, -1.047, 1.396)
		_last_input_time = Time.get_ticks_msec() / 1000.0
	
	# Triggers = zoom
	var lt = Input.get_joy_axis(joy_id, JOY_AXIS_4)  # Left trigger
	var rt = Input.get_joy_axis(joy_id, JOY_AXIS_5)  # Right trigger
	var zoom_delta = (rt - lt) * delta * 10.0
	if abs(zoom_delta) > _gamepad_zoom_deadzone:
		adjust_camera_distance(zoom_delta)
		_last_input_time = Time.get_ticks_msec() / 1000.0
	
	# Botões
	if Input.is_joy_button_pressed(joy_id, JOY_BUTTON_13):  # D-pad Up / R3
		reset_camera()
	if Input.is_joy_button_pressed(joy_id, JOY_BUTTON_9):  # L1/LB
		auto_orbit_enabled = not auto_orbit_enabled
		if _btn_toggle_orbit:
			_btn_toggle_orbit.button_pressed = auto_orbit_enabled

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_is_dragging = true
			_drag_start = event.position
			_last_mouse_pos = event.position
			_last_input_time = Time.get_ticks_msec() / 1000.0
			get_viewport().gui_get_focus_owner()
		elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_is_dragging = false
	
	elif event is InputEventMouseMotion and _is_dragging:
		var delta = event.position - _last_mouse_pos
		_last_mouse_pos = event.position
		
		# Sensibilidade baseada na distância da câmera
		var sensitivity = 0.005 * (_camera_distance / 8.0)
		_camera_angle_y += delta.x * sensitivity
		_camera_angle_x = clamp(_camera_angle_x - delta.y * sensitivity, -1.047, 1.396)
		_orbit_angle_y = _camera_angle_y
		_update_camera_transform()
		_last_input_time = Time.get_ticks_msec() / 1000.0
	
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			adjust_camera_distance(-_camera_distance * 0.08)
			_last_input_time = Time.get_ticks_msec() / 1000.0
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			adjust_camera_distance(_camera_distance * 0.08)
			_last_input_time = Time.get_ticks_msec() / 1000.0
	
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R: reset_camera()
			KEY_O: 
				auto_orbit_enabled = not auto_orbit_enabled
				if _btn_toggle_orbit:
					_btn_toggle_orbit.button_pressed = auto_orbit_enabled
			KEY_F:
				_is_focus_mode = not _is_focus_mode
				if _btn_toggle_focus:
					_btn_toggle_focus.button_pressed = _is_focus_mode
			KEY_ESCAPE:
				set_ui_visible(not _ui_visible)

func _update_camera_transform() -> void:
	if not camera_3d:
		return
	
	# Posição orbital
	var x = _camera_distance * sin(_camera_angle_y) * cos(_camera_angle_x)
	var y = _camera_distance * sin(_camera_angle_x)
	var z = _camera_distance * cos(_camera_angle_y) * cos(_camera_angle_x)
	
	camera_3d.global_position = _target_position + Vector3(x, y, z)
	camera_3d.look_at(_target_position, Vector3.UP)
	
	# Atualizar sliders sem emitir sinais
	if _distance_slider and abs(_distance_slider.value - _camera_distance) > 0.01:
		_distance_slider.value = _camera_distance
	if _elevation_slider and abs(_elevation_slider.value - _camera_angle_x) > 0.01:
		_elevation_slider.value = _camera_angle_x
	
	# Emitir sinal de mudança
	camera_changed.emit(camera_3d.global_position, _target_position)

func _update_compass() -> void:
	if _compass_control:
		_compass_control.set_angle(_camera_angle_y)

func _update_info_label() -> void:
	if _info_label:
		_info_label.text = "Dist: %.1f | Az: %.0f° | El: %.0f°" % [
			_camera_distance, rad_to_deg(_camera_angle_y), rad_to_deg(_camera_angle_x)
		]

# ─── API de Modelo ───────────────────────────────────────────────────────────

func load_model(model: Node3D) -> void:
	clear_model()
	
	_current_model = model
	if model_root and model:
		model_root.add_child(model)
		_center_and_frame_model(model)
		reset_camera()
		emit_signal("camera_changed", camera_3d.global_position, _target_position)

func clear_model() -> void:
	if _current_model and is_instance_valid(_current_model):
		_current_model.queue_free()
	_current_model = null

func _center_and_frame_model(model: Node3D) -> void:
	var bbox: AABB = _calculate_aabb(model)
	if bbox.size == Vector3.ZERO:
		return
	
	var center: Vector3 = bbox.position + bbox.size * 0.5
	model.position = -center
	_target_position = Vector3.ZERO
	
	# Ajustar chão ao modelo
	_update_ground_size(bbox)
	
	# Ajustar distância ideal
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
	var subdivisions = max(int(ground_size / 2.0), 10)
	subdivisions = min(subdivisions, 40)
	
	var plane_mesh: PlaneMesh = PlaneMesh.new()
	plane_mesh.size = Vector2(ground_size, ground_size)
	plane_mesh.subdivide_width = subdivisions
	plane_mesh.subdivide_depth = subdivisions
	ground_mesh.mesh = plane_mesh
	ground_mesh.position = Vector3(0, -0.01, 0)

func _get_ideal_distance(model: Node3D) -> float:
	var bbox: AABB = _calculate_aabb(model)
	if bbox.size == Vector3.ZERO:
		return camera_default_distance
	var max_dim: float = max(bbox.size.x, max(bbox.size.y, bbox.size.z))
	return clamp(max_dim * 2.2, camera_min_distance, camera_max_distance)

func _calculate_aabb(node: Node3D) -> AABB:
	var min_v: Vector3 = Vector3(1e9, 1e9, 1e9)
	var max_v: Vector3 = Vector3(-1e9, -1e9, -1e9)
	var found: bool = false
	var stack: Array = [node]
	while stack.size() > 0:
		var n: Node = stack.pop_front()
		if n is MeshInstance3D:
			var b: AABB = n.get_aabb()
			var mesh_global: AABB = (n as MeshInstance3D).global_transform * b
			min_v = min_v.min(mesh_global.position)
			max_v = max_v.max(mesh_global.position + mesh_global.size)
			found = true
		for child in n.get_children():
			stack.push_back(child)
	if not found:
		return AABB(Vector3.ZERO, Vector3(1, 1, 1))
	return AABB(min_v, max_v - min_v)

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found: Skeleton3D = _find_skeleton(child)
		if found != null:
			return found
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found: AnimationPlayer = _find_animation_player(child)
		if found != null:
			return found
	return null

	# ─── Helpers de theme ──────────────────────────────────────────────────────

	func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
		if has_theme_color(p_name):
			return get_theme_color(p_name)
		return p_fallback

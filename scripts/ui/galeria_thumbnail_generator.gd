class_name GaleriaThumbnailGenerator
extends Node

## ============================================================================
## GaleriaThumbnailGenerator — Gera miniaturas 64x64 de modelos 3D via
## SubViewport offscreen para uso na lista da Galeria.
## ============================================================================

signal thumbnail_ready(item_id: String, texture: Texture2D)
signal all_thumbnails_ready()

# ─── Configuração ────────────────────────────────────────────────────────────
@export var thumbnail_size: Vector2i = Vector2i(64, 64)
@export var camera_distance: float = 8.0
@export var max_concurrent: int = 3

# ─── Nós internos ────────────────────────────────────────────────────────────
var _sub_viewport: SubViewport = null
var _camera: Camera3D = null
var _model_root: Node3D = null
var _light: DirectionalLight3D = null
var _env: WorldEnvironment = null

# ─── Fila de geração ─────────────────────────────────────────────────────────
var _queue: Array[Dictionary] = []
var _processing: Array[String] = []
var _cache: Dictionary = {}  # item_id -> Texture2D
var _is_generating: bool = false

func _ready() -> void:
	_setup_offscreen_viewport()

func _setup_offscreen_viewport() -> void:
	_sub_viewport = SubViewport.new()
	_sub_viewport.size = thumbnail_size
	_sub_viewport.own_world_3d = true
	_sub_viewport.disable_3d = false
	add_child(_sub_viewport)

	_camera = Camera3D.new()
	_camera.position = Vector3(0, 2, -camera_distance)
	_camera.look_at(Vector3.ZERO, Vector3.UP)
	_camera.fov = 45.0
	_camera.near = 0.1
	_camera.far = 500.0
	_sub_viewport.add_child(_camera)

	_light = DirectionalLight3D.new()
	_light.rotation_degrees = Vector3(-45, 35, 0)
	_light.light_energy = 2.5
	_sub_viewport.add_child(_light)

	_env = WorldEnvironment.new()
	var env_res = load("res://themes/gallery_env.tres")
	if env_res:
		_env.environment = env_res
	_sub_viewport.add_child(_env)

	_model_root = Node3D.new()
	_sub_viewport.add_child(_model_root)

func queue_thumbnail(item_id: String, model_path: String) -> void:
	if _cache.has(item_id):
		return  # Ja tem
	if _processing.has(item_id):
		return  # Ja esta processando

	var entry: Dictionary = {
		"item_id": item_id,
		"model_path": model_path,
		"tries": 0
	}
	_queue.append_back(entry)
	_process_queue()

func _process_queue() -> void:
	if _is_generating:
		return
	if _queue.is_empty():
		if _processing.is_empty():
			all_thumbnails_ready.emit()
		return

	# Pegar proximo da fila
	var entry: Dictionary = _queue.pop_front()
	var item_id: String = entry.item_id
	var model_path: String = entry.model_path

	_processing.append_back(item_id)
	_is_generating = true

	# Carregar modelo de forma assincrona
	call_deferred("_load_and_render", item_id, model_path)

func _load_and_render(item_id: String, model_path: String) -> void:
	var model: Node3D = null

	if model_path != "" and FileAccess.file_exists(model_path):
		var res: PackedScene = load(model_path)
		if res:
			model = res.instantiate() as Node3D
		else:
			# Tentar carregar como recurso direto
			var loaded: Object = load(model_path)
			if loaded is PackedScene:
				model = loaded.instantiate() as Node3D
			elif loaded is Node3D:
				model = loaded as Node3D

	if not model:
		# Modelo nao disponivel — criar placeholder procedural
		model = _create_placeholder_model(item_id)

	if model:
		_model_root.add_child(model)
		_center_model(model)
		_render_thumbnail(item_id)

func _create_placeholder_model(item_id: String) -> Node3D:
	var node: Node3D = Node3D.new()
	var mesh: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 1.0
	sphere.radial_segments = 12
	sphere.rings = 8
	mesh.mesh = sphere
	mesh.material_override = _get_placeholder_material()
	node.add_child(mesh)
	return node

func _get_placeholder_material() -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.3, 0.35, 1)
	mat.metallic = 0.1
	mat.roughness = 0.8
	return mat

func _center_model(model: Node3D) -> void:
	var bbox: AABB = _calculate_aabb(model)
	if bbox.size == Vector3.ZERO:
		return
	var center: Vector3 = bbox.position + bbox.size * 0.5
	model.position = -center
	_camera.look_at(Vector3.ZERO, Vector3.UP)
	# Ajustar distancia baseado no tamanho
	var max_dim: float = max(bbox.size.x, max(bbox.size.y, bbox.size.z))
	_camera.global_position = Vector3(0, max_dim * 0.8, -max_dim * 2.5)
	_camera.look_at(Vector3.ZERO, Vector3.UP)

func _render_thumbnail(item_id: String) -> void:
	# Renderizar um frame no SubViewport offscreen
	_sub_viewport.set_update_mode(SubViewport.UPDATE_ALWAYS)
	_sub_viewport.update_world()

	# Pequeno delay para renderizar
	call_deferred("_capture_thumbnail", item_id)

func _capture_thumbnail(item_id: String) -> void:
	var texture: ImageTexture = ImageTexture.create_from_image(_sub_viewport.get_texture().get_data())
	_cache[item_id] = texture

	# Limpar modelo atual
	if _model_root.get_child_count() > 0:
		var child: Node = _model_root.get_child(0)
		child.queue_free()

	_processing.erase(item_id)
	_is_generating = false

	thumbnail_ready.emit(item_id, texture)

	# Processar proximo na fila
	call_deferred("_process_queue")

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

func get_cached_thumbnail(item_id: String) -> Texture2D:
	return _cache.get(item_id, null)

func has_thumbnail(item_id: String) -> bool:
	return _cache.has(item_id)

func clear_cache() -> void:
	_cache.clear()
	_queue.clear()
	_processing.clear()
	_is_generating = false
	if _model_root:
		for child in _model_root.get_children():
			child.queue_free()

func _process(delta: float) -> void:
	# Manter SubViewport atualizado para capturar frames
	if _is_generating and _sub_viewport:
		_sub_viewport.update_world()

func get_queue_length() -> int:
	return _queue.size() + _processing.size()

# Limpar ao sair do tree
func _exit_tree() -> void:
	clear_cache()
	if _sub_viewport:
		_sub_viewport.queue_free()
	_sub_viewport = null

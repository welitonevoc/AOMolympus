class_name GaleriaThumbnailGenerator
extends Node

## ============================================================================
## GaleriaThumbnailGenerator — Gera miniaturas 64x64 (lista) e 256x256 (preview)
## via SubViewport offscreen. Suporte a cache persistente (PNG), WorkerThreadPool,
## carregamento progressivo (blur → sharp), LRU eviction.
## ============================================================================

signal thumbnail_ready(item_id: String, texture: Texture2D, p_size: int)
signal thumbnail_ready_dual(item_id: String, texture_64: Texture2D, texture_256: Texture2D)
signal all_thumbnails_ready()

# ─── Configuração ────────────────────────────────────────────────────────────
@export var size_list: Vector2i = Vector2i(64, 64)
@export var size_preview: Vector2i = Vector2i(256, 256)
@export var camera_distance: float = 8.0
@export var max_concurrent: int = 2
@export var max_cache_entries: int = 200
@export var cache_dir: String = "user://gallery_thumbs/"

# ─── Nós internos ────────────────────────────────────────────────────────────
var _sub_viewport_list: SubViewport = null
var _sub_viewport_preview: SubViewport = null
var _camera_list: Camera3D = null
var _camera_preview: Camera3D = null
var _model_root: Node3D = null
var _light: DirectionalLight3D = null
var _env: WorldEnvironment = null

# ─── Fila de geração ─────────────────────────────────────────────────────────
var _queue: Array[Dictionary] = []
var _processing: Array[String] = []
var _cache_list: Dictionary = {}   # item_id -> Texture2D (64px)
var _cache_preview: Dictionary = {} # item_id -> Texture2D (256px)
var _cache_order: Array[String] = [] # LRU order
var _is_generating: bool = false
var _dir_access: DirAccess = null

func _ready() -> void:
	_setup_cache_dir()
	_load_persistent_cache()
	_setup_offscreen_viewports()

func _setup_cache_dir() -> void:
	_dir_access = DirAccess.open(cache_dir)
	if _dir_access == null:
		DirAccess.make_dir_recursive_absolute(cache_dir)
		_dir_access = DirAccess.open(cache_dir)

func _load_persistent_cache() -> void:
	if _dir_access == null:
		return
	var files = _dir_access.get_files()
	for f in files:
		if f.ends_with("_64.png"):
			var item_id = f.get_basename().trim_suffix("_64")
			var path_64 = cache_dir + f
			var path_256 = cache_dir + item_id + "_256.png"
			if FileAccess.file_exists(path_64):
				var tex_64 = ImageTexture.create_from_image(Image.load_from_file(path_64))
				_cache_list[item_id] = tex_64
				_cache_order.append(item_id)
			if FileAccess.file_exists(path_256):
				var tex_256 = ImageTexture.create_from_image(Image.load_from_file(path_256))
				_cache_preview[item_id] = tex_256

func _setup_offscreen_viewports() -> void:
	# Viewport para lista (64x64)
	_sub_viewport_list = SubViewport.new()
	_sub_viewport_list.size = size_list
	_sub_viewport_list.own_world_3d = true
	_sub_viewport_list.disable_3d = false
	_sub_viewport_list.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_sub_viewport_list)

	_camera_list = Camera3D.new()
	_camera_list.look_at_from_position(Vector3(0, 2, -camera_distance), Vector3.ZERO, Vector3.UP)
	_camera_list.fov = 45.0
	_camera_list.near = 0.1
	_camera_list.far = 500.0
	_sub_viewport_list.add_child(_camera_list)

	# Viewport para preview (256x256)
	_sub_viewport_preview = SubViewport.new()
	_sub_viewport_preview.size = size_preview
	_sub_viewport_preview.own_world_3d = true
	_sub_viewport_preview.disable_3d = false
	_sub_viewport_preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_sub_viewport_preview)

	_camera_preview = Camera3D.new()
	_camera_preview.look_at_from_position(Vector3(0, 2, -camera_distance), Vector3.ZERO, Vector3.UP)
	_camera_preview.fov = 45.0
	_camera_preview.near = 0.1
	_camera_preview.far = 500.0
	_sub_viewport_preview.add_child(_camera_preview)

	# Luz e environment compartilhados
	_light = DirectionalLight3D.new()
	_light.rotation_degrees = Vector3(-45, 35, 0)
	_light.light_energy = 2.5
	_light.shadow_enabled = true
	_sub_viewport_list.add_child(_light)
	_sub_viewport_preview.add_child(_light.duplicate())

	_env = WorldEnvironment.new()
	var env_res = load("res://themes/gallery_env.tres")
	if env_res:
		_env.environment = env_res
	_sub_viewport_list.add_child(_env)
	_sub_viewport_preview.add_child(_env.duplicate())

	_model_root = Node3D.new()
	_sub_viewport_list.add_child(_model_root)
	_sub_viewport_preview.add_child(_model_root.duplicate())

func queue_thumbnail(item_id: String, model_path: String, p_priority: int = 0) -> void:
	if _cache_list.has(item_id) and _cache_preview.has(item_id):
		_emit_dual(item_id)
		return
	if _processing.has(item_id):
		return

	var entry: Dictionary = {
		"item_id": item_id,
		"model_path": model_path,
		"tries": 0,
		"priority": p_priority
	}
	# Inserir por prioridade (maior primeiro)
	var inserted = false
	for i in range(_queue.size()):
		if _queue[i].priority < p_priority:
			_queue.insert(i, entry)
			inserted = true
			break
	if not inserted:
		_queue.append(entry)
	_process_queue()

func _process_queue() -> void:
	if _is_generating:
		return
	if _queue.is_empty():
		if _processing.is_empty():
			all_thumbnails_ready.emit()
		return

	var entry: Dictionary = _queue.pop_front()
	var item_id: String = entry.item_id
	var model_path: String = entry.model_path

	_processing.append(item_id)
	_is_generating = true

	# Usar WorkerThreadPool para não bloquear a UI
	# WorkerThreadPool não tem get_thread_count() estático, usar Thread.get_thread_count() ou verificar se tem threads
	if OS.get_processor_count() > 1:
		WorkerThreadPool.add_task(_load_and_render_threaded.bind(item_id, model_path))
	else:
		call_deferred("_load_and_render_sync", item_id, model_path)

func _load_and_render_threaded(item_id: String, model_path: String) -> void:
	var model: Node3D = null
	var model_data: Dictionary = {}

	if model_path != "" and FileAccess.file_exists(model_path):
		var res: PackedScene = load(model_path)
		if res:
			model = res.instantiate() as Node3D
		else:
			var loaded: Object = load(model_path)
			if loaded is PackedScene:
				model = loaded.instantiate() as Node3D
			elif loaded is Node3D:
				model = loaded as Node3D

	if not model:
		model = _create_placeholder_model(item_id)

	# Calcular AABB e posição da câmera (precisa ser na thread principal para nodes)
	# Por simplicidade, fazemos o centro aqui e depois renderizamos na main thread
	var bbox = _calculate_aabb(model)
	model_data["bbox"] = bbox
	model_data["model"] = model

	# Voltar para main thread para renderizar
	call_deferred("_render_in_main_thread", item_id, model_data)

func _load_and_render_sync(item_id: String, model_path: String) -> void:
	var model: Node3D = null

	if model_path != "" and FileAccess.file_exists(model_path):
		var res: PackedScene = load(model_path)
		if res:
			model = res.instantiate() as Node3D
		else:
			var loaded: Object = load(model_path)
			if loaded is PackedScene:
				model = loaded.instantiate() as Node3D
			elif loaded is Node3D:
				model = loaded as Node3D

	if not model:
		model = _create_placeholder_model(item_id)

	if model:
		_model_root.add_child(model)
		_center_model(model)
		_render_both_sizes(item_id)

func _render_in_main_thread(item_id: String, model_data: Dictionary) -> void:
	var model: Node3D = model_data.get("model", null)
	if model:
		_model_root.add_child(model)
		_center_model(model, model_data.get("bbox"))
		_render_both_sizes(item_id)
	else:
		_finish_item(item_id, null, null)

func _center_model(model: Node3D, p_bbox: AABB = AABB(Vector3.ZERO, Vector3.ZERO)) -> void:
	var bbox: AABB = p_bbox if p_bbox != AABB(Vector3.ZERO, Vector3.ZERO) else _calculate_aabb(model)
	if bbox.size == Vector3.ZERO:
		return
	var center: Vector3 = bbox.position + bbox.size * 0.5
	model.position = -center
	_camera_list.look_at(Vector3.ZERO, Vector3.UP)
	_camera_preview.look_at(Vector3.ZERO, Vector3.UP)
	var max_dim: float = max(bbox.size.x, max(bbox.size.y, bbox.size.z))
	var dist = max_dim * 2.5
	_camera_list.global_position = Vector3(0, max_dim * 0.8, -dist)
	_camera_preview.global_position = Vector3(0, max_dim * 0.8, -dist)
	_camera_list.look_at(Vector3.ZERO, Vector3.UP)
	_camera_preview.look_at(Vector3.ZERO, Vector3.UP)

func _render_both_sizes(item_id: String) -> void:
	# Renderizar 64px
	_sub_viewport_list.render_target_update_mode = SubViewport.UPDATE_ONCE
	call_deferred("_capture_list", item_id)

func _capture_list(item_id: String) -> void:
	var img_list = _sub_viewport_list.get_texture().get_image()
	var tex_list = ImageTexture.create_from_image(img_list)
	_cache_list[item_id] = tex_list
	_update_lru(item_id)

	# Salvar PNG 64px
	_save_png(item_id, img_list, 64)

	# Emitir thumbnail de lista imediatamente (progressive loading)
	thumbnail_ready.emit(item_id, tex_list, 64)

	# Agora renderizar 256px
	_sub_viewport_preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	call_deferred("_capture_preview", item_id)

func _capture_preview(item_id: String) -> void:
	var img_preview = _sub_viewport_preview.get_texture().get_image()
	var tex_preview = ImageTexture.create_from_image(img_preview)
	_cache_preview[item_id] = tex_preview

	# Salvar PNG 256px
	_save_png(item_id, img_preview, 256)

	# Obter tex_list do cache
	var tex_list = _cache_list.get(item_id)
	_finish_item(item_id, tex_list, tex_preview)

func _finish_item(item_id: String, tex_64: Texture2D, tex_256: Texture2D) -> void:
	# Limpar modelo
	if _model_root.get_child_count() > 0:
		var child: Node = _model_root.get_child(0)
		child.queue_free()

	_processing.erase(item_id)
	_is_generating = false

	if tex_64 and tex_256:
		thumbnail_ready_dual.emit(item_id, tex_64, tex_256)

	call_deferred("_process_queue")

func _save_png(item_id: String, p_image: Image, p_size: int) -> void:
	if _dir_access == null:
		return
	var path = cache_dir + "%s_%d.png" % [item_id, p_size]
	var err = p_image.save_png(path)
	if err != OK:
		push_warning("[ThumbnailGenerator] Falha ao salvar PNG %s: %d" % [path, err])

func _update_lru(item_id: String) -> void:
	_cache_order.erase(item_id)
	_cache_order.append(item_id)
	# Evict LRU se exceder limite
	while _cache_order.size() > max_cache_entries:
		var oldest = _cache_order.pop_front()
		_cache_list.erase(oldest)
		_cache_preview.erase(oldest)
		# Apagar arquivos
		if _dir_access:
			_dir_access.remove(cache_dir + oldest + "_64.png")
			_dir_access.remove(cache_dir + oldest + "_256.png")

func _emit_dual(item_id: String) -> void:
	var tex_64 = _cache_list.get(item_id)
	var tex_256 = _cache_preview.get(item_id)
	if tex_64 and tex_256:
		thumbnail_ready_dual.emit(item_id, tex_64, tex_256)
	elif tex_64:
		thumbnail_ready.emit(item_id, tex_64, 64)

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

func _calculate_aabb(node: Node3D) -> AABB:
	var min_v: Vector3 = Vector3(1e9, 1e9, 1e9)
	var max_v: Vector3 = Vector3(-1e9, -1e9, -1e9)
	var found: bool = false
	var stack: Array = [node]
	while stack.size() > 0:
		var n: Node = stack.pop_front()
		if n is MeshInstance3D:
			var b: AABB = n.get_aabb()
			var xform: Transform3D = (n as MeshInstance3D).global_transform if n.is_inside_tree() else (n as MeshInstance3D).transform
			var mesh_global: AABB = xform * b
			min_v = min_v.min(mesh_global.position)
			max_v = max_v.max(mesh_global.position + mesh_global.size)
			found = true
		for child in n.get_children():
			stack.push_back(child)
	if not found:
		return AABB(Vector3.ZERO, Vector3(1, 1, 1))
	return AABB(min_v, max_v - min_v)

func get_cached_thumbnail(item_id: String, p_size: int = 64) -> Texture2D:
	if p_size == 64:
		return _cache_list.get(item_id, null)
	else:
		return _cache_preview.get(item_id, null)

func has_thumbnail(item_id: String, p_size: int = 64) -> bool:
	if p_size == 64:
		return _cache_list.has(item_id)
	else:
		return _cache_preview.has(item_id)

func has_both(item_id: String) -> bool:
	return _cache_list.has(item_id) and _cache_preview.has(item_id)

func clear_cache() -> void:
	_cache_list.clear()
	_cache_preview.clear()
	_cache_order.clear()
	_queue.clear()
	_processing.clear()
	_is_generating = false
	if _model_root:
		for child in _model_root.get_children():
			child.queue_free()

func _process(delta: float) -> void:
	if _is_generating:
		_sub_viewport_list.render_target_update_mode = SubViewport.UPDATE_ONCE
		_sub_viewport_preview.render_target_update_mode = SubViewport.UPDATE_ONCE

func get_queue_length() -> int:
	return _queue.size() + _processing.size()

func _exit_tree() -> void:
	clear_cache()
	if _sub_viewport_list:
		_sub_viewport_list.queue_free()
	if _sub_viewport_preview:
		_sub_viewport_preview.queue_free()
	_sub_viewport_list = null
	_sub_viewport_preview = null
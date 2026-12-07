class_name GaleriaBiomePreview
extends Control

## ============================================================================
## GaleriaBiomePreview — Preview de biomas com terreno, fauna, recursos e sky
## Dados baseados em /sdcard/Extraido/json_convertido/data/forest.json, resources.json, skies.json
## ============================================================================

signal biome_changed(biome_id: String)

# ─── Configuração de Biomas (dados do AoM original) ──────────────────────────
var _biomes: Dictionary = {
	"oak_forest": {
		"name": "🌳 Oak Forest (Carvalhal)",
		"pantheon": "greek",
		"floor_texture": "ForestFloorOak",
		"tree_protounit": "Oak Tree",
		"sky": "SkyBlue",
		"fog_color": Color(0.4, 0.5, 0.3, 0.3),
		"ambient_color": Color(0.5, 0.6, 0.4),
		"sun_color": Color(1.0, 0.95, 0.8),
		"resources": ["Berry Bushes", "Gold Mine", "Stone Mine"],
		"fauna": ["Deer", "Boar"],
		"description": "Florestas temperadas de carvalho, típicas da Grécia clássica."
	},
	"palm_forest": {
		"name": "🌴 Palm Forest (Palmeiral)",
		"pantheon": "egyptian",
		"floor_texture": "ForestFloorPalm",
		"tree_protounit": "Palm",
		"sky": "SkySunset",
		"fog_color": Color(0.6, 0.5, 0.3, 0.3),
		"ambient_color": Color(0.7, 0.6, 0.4),
		"sun_color": Color(1.0, 0.9, 0.7),
		"resources": ["Berry Bushes", "Gold Mine"],
		"fauna": ["Gazelle", "Crocodile"],
		"description": "Palmeirais às margens do Nilo, clima quente e árido."
	},
	"pine_forest": {
		"name": "🌲 Pine Forest (Pinhal)",
		"pantheon": "norse",
		"floor_texture": "ForestFloorPine",
		"tree_protounit": "Pine",
		"sky": "SkyBlue",
		"fog_color": Color(0.3, 0.4, 0.5, 0.4),
		"ambient_color": Color(0.4, 0.5, 0.6),
		"sun_color": Color(0.9, 0.9, 1.0),
		"resources": ["Berry Bushes", "Stone Mine", "Gold Mine"],
		"fauna": ["Elk", "Wolf"],
		"description": "Florestas densas de pinheiro do norte europeu."
	},
	"snow_pine_forest": {
		"name": "🏔️ Snow Pine Forest (Pinhal Nevado)",
		"pantheon": "norse",
		"floor_texture": "ForestFloorPineSnow",
		"tree_protounit": "Pine Snow",
		"sky": "SkyWinter",
		"fog_color": Color(0.7, 0.8, 1.0, 0.5),
		"ambient_color": Color(0.6, 0.7, 0.9),
		"sun_color": Color(0.8, 0.85, 1.0),
		"resources": ["Stone Mine", "Gold Mine"],
		"fauna": ["Elk", "Arctic Wolf"],
		"description": "Pinheiros cobertos de neve nas terras geladas do norte."
	},
	"autumn_oak": {
		"name": "🍂 Autumn Oak Forest (Carvalhal Outonal)",
		"pantheon": "greek",
		"floor_texture": "ForestFloorOak",
		"tree_protounit": "Oak Autumn",
		"sky": "SkySunset",
		"fog_color": Color(0.5, 0.4, 0.3, 0.3),
		"ambient_color": Color(0.6, 0.5, 0.4),
		"sun_color": Color(1.0, 0.8, 0.6),
		"resources": ["Berry Bushes", "Gold Mine"],
		"fauna": ["Deer", "Boar"],
		"description": "Carvalhos em tons outonais, transição das estações."
	},
	"mixed_oak": {
		"name": "🌳 Mixed Oak Forest (Carvalhal Misto)",
		"pantheon": "greek",
		"floor_texture": "ForestFloorPine",
		"tree_protounit": "Pine",
		"sky": "SkyBlue",
		"fog_color": Color(0.4, 0.5, 0.3, 0.3),
		"ambient_color": Color(0.5, 0.6, 0.4),
		"sun_color": Color(1.0, 0.95, 0.8),
		"resources": ["Berry Bushes", "Stone Mine"],
		"fauna": ["Deer", "Boar"],
		"description": "Mistura de carvalhos e pinheiros, biodiversidade elevada."
	},
	"mixed_pine": {
		"name": "🌲 Mixed Pine Forest (Pinhal Misto)",
		"pantheon": "norse",
		"floor_texture": "ForestFloorPineSnow",
		"tree_protounit": "Pine Snow",
		"sky": "SkyWinter",
		"fog_color": Color(0.4, 0.45, 0.5, 0.4),
		"ambient_color": Color(0.5, 0.55, 0.6),
		"sun_color": Color(0.9, 0.9, 1.0),
		"resources": ["Stone Mine", "Gold Mine"],
		"fauna": ["Elk", "Wolf"],
		"description": "Pinheiros mistos com áreas nevadas."
	},
	"hades_forest": {
		"name": "💀 Hades Forest (Floresta do Submundo)",
		"pantheon": "greek",
		"floor_texture": "ForestFloorDeadPine",
		"tree_protounit": "Pine Dead",
		"sky": "SkyStormy",
		"fog_color": Color(0.2, 0.1, 0.2, 0.5),
		"ambient_color": Color(0.3, 0.2, 0.3),
		"sun_color": Color(0.6, 0.3, 0.6),
		"resources": ["Gold Mine", "Relic"],
		"fauna": ["Shade", "Cerberus Pup"],
		"description": "Floresta morta no reino de Hades, árvores secas e neblina tóxica."
	},
	"mixed_palm": {
		"name": "🌴 Mixed Palm Forest (Palmeiral Misto)",
		"pantheon": "egyptian",
		"floor_texture": "ForestFloorPalm",
		"tree_protounit": "Oak Tree",
		"sky": "SkySunset",
		"fog_color": Color(0.5, 0.4, 0.3, 0.3),
		"ambient_color": Color(0.6, 0.5, 0.4),
		"sun_color": Color(1.0, 0.9, 0.7),
		"resources": ["Berry Bushes", "Gold Mine"],
		"fauna": ["Gazelle", "Hippo"],
		"description": "Palmeiras e carvalhos em zona de transição do delta do Nilo."
	},
	"savannah": {
		"name": "🌾 Savannah Forest (Savana)",
		"pantheon": "egyptian",
		"floor_texture": "ForestFloorSavannah",
		"tree_protounit": "Savannah Tree",
		"sky": "SkySunset",
		"fog_color": Color(0.6, 0.55, 0.4, 0.2),
		"ambient_color": Color(0.8, 0.7, 0.5),
		"sun_color": Color(1.0, 0.95, 0.8),
		"resources": ["Berry Bushes", "Gold Mine", "Stone Mine"],
		"fauna": ["Gazelle", "Elephant", "Lion"],
		"description": "Planícies abertas com árvores esparsas, rica em fauna africana."
	}
}

# ─── UI Nodes ────────────────────────────────────────────────────────────────
var _vbox_root: VBoxContainer
var _biome_list: ItemList
var _preview_viewport: SubViewportContainer
var _preview_sub: SubViewport
var _info_panel: VBoxContainer
var _lbl_biome_name: Label
var _lbl_description: Label
var _resources_container: HBoxContainer
var _fauna_container: HBoxContainer
var _btn_load_biome: Button
var _current_biome_id: String = "oak_forest"

# ─── Nós 3D do Preview ───────────────────────────────────────────────────────
var _preview_camera: Camera3D
var _preview_light: DirectionalLight3D
var _preview_env: WorldEnvironment
var _terrain_mesh: MeshInstance3D
var _fauna_root: Node3D
var _resource_root: Node3D

# ─── Inicialização ────────────────────────────────────────────────────────────

func _ready() -> void:
	_build_ui()
	_setup_preview_3d()
	_select_biome(_current_biome_id)

func _build_ui() -> void:
	_vbox_root = VBoxContainer.new()
	add_child(_vbox_root)
	_vbox_root.anchors_preset = Control.PRESET_FULL_RECT
	_vbox_root.add_theme_constant_override("separation", 8)

	# Título
	var title_hbox: HBoxContainer = HBoxContainer.new()
	_vbox_root.add_child(title_hbox)

	var lbl_title: Label = Label.new()
	lbl_title.text = "🌍 BIOMA PREVIEW"
	lbl_title.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_title.add_theme_font_size_override("font_size", 18)
	title_hbox.add_child(lbl_title)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_hbox.add_child(spacer)

	# Split: Lista à esquerda, Preview à direita
	var split: HSplitContainer = HSplitContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.dragger_visibility = HSplitContainer.DRAGGER_VISIBLE
	_vbox_root.add_child(split)

	# Painel esquerdo - Lista de biomas
	var left_panel: VBoxContainer = VBoxContainer.new()
	left_panel.custom_minimum_size = Vector2(250, 0)
	left_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	split.add_child(left_panel)

	var lbl_list: Label = Label.new()
	lbl_list.text = "BIOMA DISPONÍVEIS"
	lbl_list.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_list.add_theme_font_size_override("font_size", 13)
	left_panel.add_child(lbl_list)

	_biome_list = ItemList.new()
	_biome_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_biome_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_biome_list.add_theme_font_size_override("font_size", 13)
	_biome_list.item_selected.connect(_on_biome_selected)
	left_panel.add_child(_biome_list)

	# Popular lista
	for biome_id in _biomes:
		var biome = _biomes[biome_id]
		_biome_list.add_item(biome.name)

	_biome_list.select(0)

	# Painel direito - Preview 3D + Info
	var right_panel: VBoxContainer = VBoxContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right_panel)

	# Preview 3D
	_preview_viewport = SubViewportContainer.new()
	_preview_viewport.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_viewport.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_viewport.stretch = true
	right_panel.add_child(_preview_viewport)

	_preview_sub = SubViewport.new()
	_preview_sub.size = Vector2i(512, 512)
	_preview_sub.own_world_3d = true
	_preview_sub.disable_3d = false
	_preview_viewport.add_child(_preview_sub)

	# Info panel abaixo do preview
	_info_panel = VBoxContainer.new()
	_info_panel.custom_minimum_size = Vector2(0, 180)
	_info_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info_panel.add_theme_constant_override("separation", 8)
	_info_panel.add_theme_constant_override("margin_top", 12)
	_info_panel.add_theme_constant_override("margin_bottom", 12)
	_info_panel.add_theme_constant_override("margin_left", 12)
	_info_panel.add_theme_constant_override("margin_right", 12)
	right_panel.add_child(_info_panel)

	_lbl_biome_name = Label.new()
	_lbl_biome_name.add_theme_color_override("font_color", _theme_color("accent_color"))
	_lbl_biome_name.add_theme_font_size_override("font_size", 16)
	_info_panel.add_child(_lbl_biome_name)

	_lbl_description = Label.new()
	_lbl_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_description.add_theme_color_override("font_color", _theme_color("font_color"))
	_lbl_description.add_theme_font_size_override("font_size", 12)
	_info_panel.add_child(_lbl_description)

	# Recursos
	var lbl_res: Label = Label.new()
	lbl_res.text = "📦 RECURSOS"
	lbl_res.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl_res.add_theme_font_size_override("font_size", 11)
	_info_panel.add_child(lbl_res)

	_resources_container = HBoxContainer.new()
	_resources_container.add_theme_constant_override("separation", 8)
	_info_panel.add_child(_resources_container)

	# Fauna
	var lbl_fauna: Label = Label.new()
	lbl_fauna.text = "🦌 FAUNA"
	lbl_fauna.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl_fauna.add_theme_font_size_override("font_size", 11)
	_info_panel.add_child(lbl_fauna)

	_fauna_container = HBoxContainer.new()
	_fauna_container.add_theme_constant_override("separation", 8)
	_info_panel.add_child(_fauna_container)

	# Botão carregar
	_btn_load_biome = Button.new()
	_btn_load_biome.text = "🌍 Carregar Bioma Completo"
	_btn_load_biome.custom_minimum_size = Vector2(0, 44)
	_btn_load_biome.pressed.connect(_on_load_biome_pressed)
	_info_panel.add_child(_btn_load_biome)

func _setup_preview_3d() -> void:
	# Camera
	_preview_camera = Camera3D.new()
	_preview_camera.position = Vector3(0, 15, -20)
	_preview_camera.look_at(Vector3.ZERO, Vector3.UP)
	_preview_camera.fov = 50.0
	_preview_camera.near = 0.1
	_preview_camera.far = 500.0
	_preview_sub.add_child(_preview_camera)

	# Luz direcional
	_preview_light = DirectionalLight3D.new()
	_preview_light.rotation_degrees = Vector3(-45, 35, 0)
	_preview_light.light_energy = 3.0
	_preview_light.shadow_enabled = true
	_preview_light.directional_shadow_max_distance = 100.0
	_preview_sub.add_child(_preview_light)

	# Environment
	_preview_env = WorldEnvironment.new()
	var env_res = load("res://themes/gallery_env.tres")
	if env_res:
		_preview_env.environment = env_res
	_preview_sub.add_child(_preview_env)

	# Terreno (HeightMap procedimental)
	_terrain_mesh = MeshInstance3D.new()
	_preview_sub.add_child(_terrain_mesh)

	# Roots para fauna e recursos
	_fauna_root = Node3D.new()
	_preview_sub.add_child(_fauna_root)

	_resource_root = Node3D.new()
	_preview_sub.add_child(_resource_root)

func _select_biome(biome_id: String) -> void:
	if not _biomes.has(biome_id):
		return
	
	_current_biome_id = biome_id
	var biome = _biomes[biome_id]
	
	# Atualizar UI
	_lbl_biome_name.text = biome.name
	_lbl_description.text = biome.description
	
	# Recursos
	for child in _resources_container.get_children():
		child.queue_free()
	for res in biome.resources:
		var lbl: Label = Label.new()
		lbl.text = "📦 %s" % res
		lbl.add_theme_color_override("font_color", _theme_color("warning_color"))
		lbl.add_theme_font_size_override("font_size", 11)
		_resources_container.add_child(lbl)
	
	# Fauna
	for child in _fauna_container.get_children():
		child.queue_free()
	for fauna in biome.fauna:
		var lbl: Label = Label.new()
		lbl.text = "🦌 %s" % fauna
		lbl.add_theme_color_override("font_color", _theme_color("success_color"))
		lbl.add_theme_font_size_override("font_size", 11)
		_fauna_container.add_child(lbl)
	
	# Atualizar preview 3D
	_update_preview_3d(biome)
	
	# Selecionar na lista
	for i in range(_biome_list.get_item_count()):
		if _biome_list.get_item_text(i) == biome.name:
			_biome_list.select(i)
			break

func _update_preview_3d(biome: Dictionary) -> void:
	# Sky/Environment
	if _preview_env and _preview_env.environment:
		var env = _preview_env.environment
		# Ajustar cor do céu baseada no bioma
		env.background_color = biome.fog_color
		env.ambient_light = biome.ambient_color
		env.ambient_light_energy = 1.2
	
	# Luz
	if _preview_light:
		_preview_light.light_color = biome.sun_color
		_preview_light.light_energy = 3.0
	
	# Terreno procedimental
	_generate_terrain(biome)
	
	# Fauna (placeholders)
	_populate_fauna(biome)
	
	# Recursos (placeholders)
	_populate_resources(biome)

func _generate_terrain(biome: Dictionary) -> void:
	# Criar HeightMap simples com ruído
	var size = 80.0
	var resolution = 80
	var height_scale = 3.0
	
	var hm: HeightMapShape3D = HeightMapShape3D.new()
	var img: Image = Image.create(resolution, resolution, false, Image.FORMAT_RF)
	
	var noise = FastNoiseLite.new()
	noise.seed = _current_biome_id.hash()
	noise.frequency = 0.05
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	
	for x in range(resolution):
		for z in range(resolution):
			var wx = (x - resolution * 0.5) * (size / resolution)
			var wz = (z - resolution * 0.5) * (size / resolution)
			var h = noise.get_noise_2d(wx, wz) * height_scale
			img.set_pixel(x, z, Color(h / height_scale, 0, 0, 1))
	
	# Converter Image para PackedFloat32Array para HeightMapShape3D
	var height_data = PackedFloat32Array()
	height_data.resize(resolution * resolution)
	for x in range(resolution):
		for z in range(resolution):
			var pixel = img.get_pixel(x, z)
			height_data[x + z * resolution] = pixel.r * height_scale
	hm.map_data = height_data
	hm.map_width = size
	hm.map_depth = size
	
	# Mesh do terreno
	var terrain_mesh: ArrayMesh = ArrayMesh.new()
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var cell_size = size / resolution
	var uv_scale = 1.0 / resolution
	
	for gx in range(resolution - 1):
		for gz in range(resolution - 1):
			var x1 = gx * cell_size - size * 0.5
			var z1 = gz * cell_size - size * 0.5
			var x2 = x1 + cell_size
			var z2 = z1 + cell_size
			
			# Precisamos dos heights dos 4 cantos
			var h1 = img.get_pixel(gx, gz).r * height_scale
			var h2 = img.get_pixel(gx + 1, gz).r * height_scale
			var h3 = img.get_pixel(gx, gz + 1).r * height_scale
			var h4 = img.get_pixel(gx + 1, gz + 1).r * height_scale
			
			# Triângulo 1
			st.add_vertex(Vector3(x1, h1, z1))
			st.add_vertex(Vector3(x2, h2, z1))
			st.add_vertex(Vector3(x1, h3, z2))
			
			# Triângulo 2
			st.add_vertex(Vector3(x2, h2, z1))
			st.add_vertex(Vector3(x2, h4, z2))
			st.add_vertex(Vector3(x1, h3, z2))
	
	st.commit(terrain_mesh)
	
	# Material do terreno baseado no bioma
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = biome.fog_color.lerp(Color(0.2, 0.3, 0.2), 0.5)
	mat.roughness = 0.9
	mat.metallic = 0.0
	terrain_mesh.surface_set_material(0, mat)
	
	_terrain_mesh.mesh = terrain_mesh
	_terrain_mesh.position = Vector3(0, -0.5, 0)

func _populate_fauna(biome: Dictionary) -> void:
	# Limpar fauna anterior
	for child in _fauna_root.get_children():
		child.queue_free()
	
	# Criar placeholders de fauna (esferas coloridas por enquanto)
	var fauna_colors: Dictionary = {
		"Deer": Color(0.6, 0.4, 0.2),
		"Boar": Color(0.3, 0.2, 0.1),
		"Gazelle": Color(0.8, 0.7, 0.5),
		"Crocodile": Color(0.2, 0.4, 0.2),
		"Elk": Color(0.5, 0.4, 0.3),
		"Wolf": Color(0.4, 0.4, 0.4),
		"Arctic Wolf": Color(0.8, 0.9, 1.0),
		"Shade": Color(0.3, 0.1, 0.3),
		"Cerberus Pup": Color(0.5, 0.1, 0.1),
		"Hippo": Color(0.4, 0.3, 0.3),
		"Elephant": Color(0.5, 0.5, 0.5),
		"Lion": Color(0.9, 0.7, 0.3),
	}
	
	var rng = RandomNumberGenerator.new()
	rng.seed = _current_biome_id.hash()
	rng.randomize()
	
	for i in range(rng.randi_range(3, 6)):
		var fauna_idx = rng.randi_range(0, biome.fauna.size() - 1)
		var fauna_name = biome.fauna[fauna_idx]
		var color = fauna_colors.get(fauna_name, Color(0.5, 0.5, 0.5))
		
		var node = Node3D.new()
		var mesh = MeshInstance3D.new()
		var sphere = SphereMesh.new()
		sphere.radius = rng.randi_range(15, 30) / 20.0
		mesh.mesh = sphere
		
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.8
		mesh.material_override = mat
		
		node.add_child(mesh)
		node.position = Vector3(
			rng.randi_range(-30, 30),
			sphere.radius,
			rng.randi_range(-30, 30)
		)
		node.rotation_degrees = Vector3(0, rng.randi_range(0, 360), 0)
		
		_fauna_root.add_child(node)
		
		# Animação simples de movimento
		var tween = node.create_tween()
		tween.set_loops()
		tween.tween_property(node, "position:x", rng.randi_range(-25, 25), 8.0)
		tween.tween_property(node, "position:z", rng.randi_range(-25, 25), 8.0)
		tween.tween_property(node, "rotation_degrees:y", rng.randi_range(0, 360), 4.0)

func _populate_resources(biome: Dictionary) -> void:
	# Limpar recursos anteriores
	for child in _resource_root.get_children():
		child.queue_free()
	
	var resource_colors: Dictionary = {
		"Berry Bushes": Color(0.2, 0.6, 0.2),
		"Gold Mine": Color(1.0, 0.8, 0.0),
		"Stone Mine": Color(0.5, 0.5, 0.5),
		"Relic": Color(1.0, 0.5, 1.0),
	}
	
	var rng = RandomNumberGenerator.new()
	rng.seed = _current_biome_id.hash() + 1
	rng.randomize()
	
	for i in range(rng.randi_range(4, 8)):
		var res_idx = rng.randi_range(0, biome.resources.size() - 1)
		var res_name = biome.resources[res_idx]
		var color = resource_colors.get(res_name, Color(0.5, 0.5, 0.5))
		
		var node = Node3D.new()
		var mesh = MeshInstance3D.new()
		var box = BoxMesh.new()
		box.size = Vector3(2.0, 2.0, 2.0)
		mesh.mesh = box
		
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = color
		mat.emission = color * 0.3
		mat.emission_energy_multiplier = 1.0
		mesh.material_override = mat
		
		node.add_child(mesh)
		node.position = Vector3(
			rng.randi_range(-35, 35),
			1.0,
			rng.randi_range(-35, 35)
		)
		
		_resource_root.add_child(node)

func _on_biome_selected(index: int) -> void:
	if index >= 0:
		var biome_id = _biomes.keys()[index]
		_select_biome(biome_id)

func _on_load_biome_pressed() -> void:
	biome_changed.emit(_current_biome_id)

# ─── Theme Helper ────────────────────────────────────────────────────────────

func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
	if has_theme_color(p_name):
		return get_theme_color(p_name)
	return p_fallback
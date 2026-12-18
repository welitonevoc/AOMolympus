class_name BiomeMapGenerator
extends RefCounted
## Gerador Cartografico Procedural para Biomas e Mapas Aleatorios do Olympus:
## - Mediterraneo (planicies + mar Egeu + oliveiras)
## - Deserto do Nilo (dunas douradas + oasis central + arenito)
## - Tundra Nordica (neve glacial + fiorde + pinheiros nevados)
## - Erebo Vulcanico (basalto + rios de magma + cristais)
## Suporta os 14 Presets Topograficos do OlympusRandomMapPresets (Platos, Mar Central, Canyons, Altar, etc.).
## Deterministico por semente (map_seed), gera terreno, decoracao cenario e plano balanceado de recursos.

const MapEcology = preload("res://scripts/world/olympus_map_ecology.gd")
const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")
const TerrainDirector = preload("res://scripts/world/olympus_terrain_director.gd")

static var _height_grid: int = 0
static var _height_half: float = 0.0
static var _height_step: float = 1.0
static var _height_data: PackedFloat32Array = PackedFloat32Array()


## Altura Y do relevo em (x, z) no mundo; 0.0 se o terreno ainda nao foi gerado.
static func get_height(x: float, z: float) -> float:
	if _height_grid <= 0 or _height_data.is_empty():
		return 0.0
	var fx: float = clampf((x + _height_half) / _height_step, 0.0, float(_height_grid) - 0.001)
	var fz: float = clampf((z + _height_half) / _height_step, 0.0, float(_height_grid) - 0.001)
	var gx: int = int(fx)
	var gz: int = int(fz)
	var tx: float = fx - float(gx)
	var tz: float = fz - float(gz)
	var w: int = _height_grid + 1
	var max_idx: int = _height_data.size() - 1
	var h00: float = _height_data[clampi(gz * w + gx, 0, max_idx)]
	var h10: float = _height_data[clampi(gz * w + gx + 1, 0, max_idx)]
	var h01: float = _height_data[clampi((gz + 1) * w + gx, 0, max_idx)]
	var h11: float = _height_data[clampi((gz + 1) * w + gx + 1, 0, max_idx)]
	# Mesma diagonal da malha: triangulos (00,10,11) e (00,11,01)
	if tx >= tz:
		return h00 + (h10 - h00) * tx + (h11 - h10) * tz
	return h00 + (h11 - h01) * tx + (h01 - h00) * tz


## Retorna o modificador de velocidade de terreno do AoM (1.0 = plano/shallows, 0.65 = agua rasa/pantano, 0.85 = subida acentuada)
static func get_terrain_speed_modifier(x: float, z: float) -> float:
	var h: float = get_height(x, z)
	if h < -0.1:
		# Em bacias ou depressoes alagadas rasas / pantano
		return 0.68
	elif h > 2.8:
		# Subidas ingremes de colina
		return 0.85
	return 1.0


static func build_biome_environment(
	terrain_root: Node3D,
	biome_id: String,
	arena_size: float,
	player_base: Vector3,
	enemy_base: Vector3,
	map_seed: int
) -> Dictionary:
	for child in terrain_root.get_children():
		child.queue_free()

	var biome: Dictionary = PantheonCatalog.get_biome(biome_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed

	# Carrega o preset topografico ativo
	var preset_id: String = GameState.active_random_map_preset
	var preset: Dictionary = OlympusRandomMapPresets.get_preset(preset_id)
	var topo_type: String = String(preset.get("topography_type", "open_plains"))

	# 1. Malha 3D esculpida de terreno com relevo real (colinas, vales e bacias)
	var use_aom_tex: bool = AomTerrain.has_biome_textures(biome_id)
	var ground_mat: Material = AomTerrain.make_splat_material(biome_id, map_seed) if use_aom_tex else _make_terrain_material(biome, biome_id, map_seed)

	var ground_inst := MeshInstance3D.new()
	ground_inst.name = "TerrainMesh"
	var sculpt_mesh: ArrayMesh = _build_sculpted_terrain_mesh(arena_size, player_base, enemy_base, preset, biome_id, map_seed, use_aom_tex)
	ground_inst.mesh = sculpt_mesh
	ground_inst.material_override = ground_mat
	terrain_root.add_child(ground_inst)

	# 1.1 Colisor Fisico do Terreno Relevo (StaticBody3D na camada 1/terreno)
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainStaticBody"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0
	var terrain_col := CollisionShape3D.new()
	terrain_col.name = "TerrainCollisionShape"
	# Trimesh gerado diretamente da malha visual garante alinhamento 1:1 sem escala não-uniforme
	terrain_col.shape = sculpt_mesh.create_trimesh_shape()
	terrain_body.add_child(terrain_col)
	terrain_root.add_child(terrain_body)

	# 1.2 Area3D de Superficie Aquatica / Fluido (Camada 2 = Agua, mascara = Terreno/Unidades)
	var water_area := Area3D.new()
	water_area.name = "WaterArea"
	water_area.collision_layer = 1 << 1 # Camada 2 (agua)
	water_area.collision_mask = 1 << 0  # Camada 1 (terreno)
	var water_area_col := CollisionShape3D.new()
	water_area_col.name = "WaterAreaShape"
	var water_box := BoxShape3D.new()
	water_box.size = Vector3(arena_size * 3.5, 1.2, arena_size * 3.5)
	water_area_col.shape = water_box
	water_area_col.position = Vector3(0.0, -0.6, 0.0)
	water_area.add_child(water_area_col)
	terrain_root.add_child(water_area)

	# 2. Mar / Fiorde / Rio de Lava circundante
	var sea_mesh := PlaneMesh.new()
	sea_mesh.size = Vector2(arena_size * 3.5, arena_size * 3.5)
	var sea_type: String = _map_topography_to_sea_type(String(preset.get("topography_type", "")), String(preset.get("pantheon_division", "")))
	var sea_mat: Material = _make_water_material(biome, map_seed, sea_type)
	var sea := MeshInstance3D.new()
	sea.name = "PerimeterWater"
	sea.mesh = sea_mesh
	sea.material_override = sea_mat
	sea.position = Vector3(0.0, AomOfficialTables.get_active_sea_level(), 0.0)
	terrain_root.add_child(sea)

	# 2.1 Colisao perimetral das bordas de agua (impede unidades de andarem para fora da arena no mar)
	var sea_body := StaticBody3D.new()
	sea_body.name = "PerimeterWaterCollision"
	sea_body.collision_layer = 4 # Camada 4 = Obstaculos/Agua bloqueante
	sea_body.collision_mask = 0
	for side_idx in range(4):
		var p_col := CollisionShape3D.new()
		var p_box := BoxShape3D.new()
		var border_w: float = arena_size * 1.2
		var border_th: float = arena_size * 0.6
		var b_offset: float = arena_size * 0.5 + border_th * 0.5
		p_box.size = Vector3(border_w if side_idx % 2 == 0 else border_th, 6.0, border_th if side_idx % 2 == 0 else border_w)
		p_col.shape = p_box
		match side_idx:
			0: p_col.position = Vector3(0.0, 1.5, b_offset)
			1: p_col.position = Vector3(0.0, 1.5, -b_offset)
			2: p_col.position = Vector3(b_offset, 1.5, 0.0)
			3: p_col.position = Vector3(-b_offset, 1.5, 0.0)
		sea_body.add_child(p_col)
	terrain_root.add_child(sea_body)

	# 3. Esculpe a Topografia Procedural do Preset Oficial AoM
	match topo_type:
		"plateau":
			_build_plateau_base(terrain_root, player_base, float(preset.get("plateau_height", 5.5)), biome["rock_color"])
			_build_plateau_base(terrain_root, enemy_base, float(preset.get("plateau_height", 5.5)), biome["rock_color"])
		"central_sea", "worm_sea", "midgard_ring":
			_build_central_sea(terrain_root, arena_size, float(preset.get("water_radius_ratio", 0.22)), biome["water_color"])
		"altar_hill":
			_build_divine_altar_hill(terrain_root, float(preset.get("hill_height", 4.5)), biome)
		"frozen_lake", "vinland_ice":
			_build_frozen_mirror_lake(terrain_root, arena_size, float(preset.get("water_radius_ratio", 0.20)))
		"oasis", "watering_hole":
			_build_expanded_oasis(terrain_root, arena_size, float(preset.get("water_radius_ratio", 0.14)), biome)
		"canyon_divide", "valley_gold":
			_build_canyon_divide(terrain_root, arena_size, biome["rock_color"], rng)
		"river_divide", "highlands":
			_build_river_divide(terrain_root, arena_size, biome["water_color"], biome["rock_color"])
		"dual_coast", "archipelago", "islands", "team_migration_sea":
			_build_dual_coast_seas(terrain_root, arena_size, biome["water_color"])
		"magma_rift":
			_build_magma_rift(terrain_root, arena_size, biome["rock_color"])
		"marshland":
			_build_marsh_pools(terrain_root, arena_size, biome["water_color"], rng)
		_:
			# Planicies, florestas densas, savana, tundra, megalopole, nomade, morte subita e desconhecido
			_build_biome_centerpiece(terrain_root, biome_id, biome, rng, arena_size)

	# 3.5. Relevos adicionais aplicados a todos os mapas (penhascos, dunas, abismos, lava)
	_build_cliff_walls(terrain_root, arena_size, biome_id, rng)
	_build_desert_dunes(terrain_root, arena_size, biome_id, rng)
	_build_abyss_chasm(terrain_root, arena_size, biome_id, rng)
	_build_lava_flows(terrain_root, arena_size, biome_id, rng)

	# 4. Pracas das duas cidadelas + Assentamentos Neutros Dinâmicos + Ruinas Antigas + Estrada
	_build_epic_ground_details(terrain_root, arena_size, biome, player_base, enemy_base, rng)
	var settlements: Array[Vector3] = _build_neutral_settlements(terrain_root, arena_size, biome["rock_color"], player_base, enemy_base)
	_build_ancient_ruins(terrain_root, arena_size, biome_id, rng)
	for plaza_cfg in [
		{"pos": player_base, "col": biome["plaza_player"]},
		{"pos": enemy_base, "col": biome["plaza_enemy"]},
	]:
		var plaza_mesh := CylinderMesh.new()
		plaza_mesh.top_radius = 7.5
		plaza_mesh.bottom_radius = 8.2
		plaza_mesh.height = 0.08
		var plaza_mat := StandardMaterial3D.new()
		plaza_mat.albedo_color = plaza_cfg["col"]
		plaza_mat.roughness = 0.86
		var plaza := MeshInstance3D.new()
		plaza.mesh = plaza_mesh
		plaza.material_override = plaza_mat
		var p_pos: Vector3 = plaza_cfg["pos"]
		plaza.position = Vector3(p_pos.x, 0.02, p_pos.z)
		terrain_root.add_child(plaza)

	# 5. Objetos de rocha/pedra espalhados pelo mapa (estilo AoM: rock limestone sprite, etc.)
	_build_rocks(terrain_root, arena_size, biome_id, rng)

	# 6. Orla/praia (shoreline) onde agua encontra o solo — decal misto areia + agua raso (AoM)
	var shore_level: float = AomOfficialTables.get_active_sea_level()
	var shore_mat := StandardMaterial3D.new()
	shore_mat.albedo_color = Color(0.92, 0.84, 0.68, 0.95)
	shore_mat.roughness = 0.95
	shore_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var shore_count: int = 0
	var shore_mesh := CapsuleMesh.new()
	shore_mesh.radius = 1.6
	shore_mesh.height = 0.12
	var shore_instances = []
	var check_step: float = 3.0
	var half: float = arena_size * 0.48
	var x: float = -half
	while x <= half:
		var z: float = -half
		while z <= half:
			var h: float = get_height(x, z)
			if h > shore_level - 0.5 and h < shore_level + 0.6:
				# Apenas na borda agua-terra (nao dentro da agua profunda nem longe na terra)
				var t: Transform3D = Transform3D(Basis.IDENTITY, Vector3(x, shore_level + 0.02, z))
				shore_instances.append(t)
				shore_count += 1
			z += check_step
		x += check_step
	if shore_count > 0:
		var shore_multi := MultiMesh.new()
		shore_multi.transform_format = MultiMesh.TRANSFORM_3D
		shore_multi.mesh = shore_mesh
		shore_multi.instance_count = shore_count
		for i in range(shore_count):
			shore_multi.set_instance_transform(i, shore_instances[i])
		var shore_mi := MultiMeshInstance3D.new()
		shore_mi.name = "ShorelineBeach"
		shore_mi.multimesh = shore_multi
		shore_mi.material_override = shore_mat
		terrain_root.add_child(shore_mi)

	# 6. Decoracoes aquaticas (algas, kelp) proximo a borda da agua — oficial AoM
	var weed_mat := StandardMaterial3D.new()
	weed_mat.albedo_color = Color(0.2, 0.5, 0.2, 0.85)
	weed_mat.roughness = 0.8
	weed_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	weed_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var weed_mesh := CylinderMesh.new()
	weed_mesh.radius = 0.15
	weed_mesh.height = 1.2
	weed_mesh.top_radius = 0.05
	var weed_instances = []
	var weed_limit: float = arena_size * 0.46
	var weed_attempts: int = 150
	var weed_placed: int = 0
	var _weed_rng := RandomNumberGenerator.new()
	_weed_rng.seed = map_seed + 777
	while weed_placed < 40 and weed_attempts > 0:
		weed_attempts -= 1
		var wx: float = _weed_rng.randf_range(-weed_limit, weed_limit)
		var wz: float = _weed_rng.randf_range(-weed_limit, weed_limit)
		var wh: float = get_height(wx, wz)
		if wh > shore_level - 1.5 and wh < shore_level + 0.3:
			var t: Transform3D = Transform3D(Basis.IDENTITY, Vector3(wx, shore_level + 0.05, wz))
			t = t.rotated(Vector3.UP, _weed_rng.randf_range(0.0, TAU))
			weed_instances.append(t)
			weed_placed += 1
	if weed_placed > 0:
		var weed_multi := MultiMesh.new()
		weed_multi.transform_format = MultiMesh.TRANSFORM_3D
		weed_multi.mesh = weed_mesh
		weed_multi.instance_count = weed_placed
		for i in range(weed_placed):
			weed_multi.set_instance_transform(i, weed_instances[i])
		var weed_mi := MultiMeshInstance3D.new()
		weed_mi.name = "WaterWeed"
		weed_mi.multimesh = weed_multi
		weed_mi.material_override = weed_mat
		terrain_root.add_child(weed_mi)

	# 5. Borda rochosa natural instanciada em lote via MultiMeshInstance3D (1 unico draw call)
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = biome["rock_color"]
	rock_mat.roughness = 0.9

	var base_box := BoxMesh.new()
	base_box.size = Vector3(4.8, 3.4, 4.2)

	var rock_count: int = maxi(32, int(arena_size * 0.36))
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = base_box
	multimesh.instance_count = rock_count

	var ring_radius: float = arena_size * 0.5 + 1.5
	for i in range(rock_count):
		var ang: float = TAU * float(i) / float(rock_count) + rng.randf_range(-0.04, 0.04)
		var rx: float = cos(ang) * ring_radius
		var rz: float = sin(ang) * ring_radius
		var s: float = rng.randf_range(0.75, 1.35)
		var basis_t := Basis(Vector3.UP, ang + rng.randf_range(-0.3, 0.3)).scaled(Vector3(s, s * rng.randf_range(0.6, 1.1), s))
		var trans := Transform3D(basis_t, Vector3(rx, 0.8, rz))
		multimesh.set_instance_transform(i, trans)

	var multi_inst := MultiMeshInstance3D.new()
	multi_inst.name = "PerimeterRocksMultiMesh"
	multi_inst.multimesh = multimesh
	multi_inst.material_override = rock_mat
	terrain_root.add_child(multi_inst)

	# 6. Plano procedural balanceado de recursos escalado ao tamanho da arena e preset
	var resource_plan: Array[Dictionary] = _generate_resource_plan(player_base, enemy_base, arena_size, rng, preset, settlements)
	return {
		"biome": biome,
		"preset": preset,
		"resources": resource_plan,
		"settlements": settlements,
	}


static func _build_sculpted_terrain_mesh(
	arena_size: float,
	player_base: Vector3,
	enemy_base: Vector3,
	preset: Dictionary,
	biome_id: String,
	map_seed: int,
	use_aom_tex: bool = false
) -> ArrayMesh:
	var geo: Dictionary = TerrainDirector.build_geographic_terrain(
		arena_size, player_base, enemy_base, preset, biome_id, map_seed, use_aom_tex
	)
	_height_grid = int(geo["grid"])
	_height_half = float(geo["half"])
	_height_step = float(geo["step"])
	_height_data = geo["heights"]
	return geo["mesh"] as ArrayMesh


static func _build_ancient_ruins(root: Node3D, arena_size: float, biome_id: String, rng: RandomNumberGenerator) -> void:
	var path: String = "res://models/civilizations/greek/cidade/ruins/ruins_base.glb"
	if biome_id == "nile_desert" and ResourceLoader.exists("res://models/civilizations/egyptian/cidade/statue_pharaoh/statue_pharaoh_base.glb"):
		path = "res://models/civilizations/egyptian/cidade/statue_pharaoh/statue_pharaoh_base.glb"
	if not ResourceLoader.exists(path):
		return
	var ps := ResourceLoader.load(path) as PackedScene
	if ps == null:
		return
	var d: float = arena_size * 0.34
	for idx in range(4):
		var ang: float = PI * 0.25 + float(idx) * PI * 0.5
		var inst := ps.instantiate() as Node3D
		if inst != null:
			inst.name = "AncientRuin_%d" % idx
			inst.position = Vector3(cos(ang) * d, 0.0, sin(ang) * d)
			inst.rotation.y = rng.randf_range(0.0, TAU)
			root.add_child(inst)


static func _make_terrain_material(biome: Dictionary, biome_id: String, map_seed: int) -> StandardMaterial3D:
	var g_col: Color = biome.get("ground_color", Color("#5d7d47"))
	var earth_col: Color = biome.get("plaza_player", Color("#8a795d")).darkened(0.25)
	if biome_id == "nordic_tundra":
		earth_col = Color("#7d8b96")
	elif biome_id == "erebus_volcanic":
		earth_col = Color("#2a2224")

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.72, 1.0])
	grad.colors = PackedColorArray([
		g_col.darkened(0.22),
		g_col,
		g_col.lightened(0.12),
		earth_col,
	])

	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.frequency = 0.025
	noise.seed = map_seed

	var albedo_tex := NoiseTexture2D.new()
	albedo_tex.width = 512
	albedo_tex.height = 512
	albedo_tex.seamless = true
	albedo_tex.noise = noise
	albedo_tex.color_ramp = grad

	var norm_tex := NoiseTexture2D.new()
	norm_tex.width = 512
	norm_tex.height = 512
	norm_tex.seamless = true
	norm_tex.as_normal_map = true
	norm_tex.bump_strength = 5.0
	norm_tex.noise = noise

	var mat := StandardMaterial3D.new()
	mat.albedo_texture = albedo_tex
	mat.albedo_color = Color(1.0, 1.0, 1.0).lerp(g_col, 0.15)
	mat.normal_enabled = true
	mat.normal_texture = norm_tex
	mat.normal_scale = 0.85
	mat.uv1_scale = Vector3(24.0, 24.0, 24.0)
	mat.roughness = 0.92
	mat.metallic = 0.0
	return mat


static func _map_topography_to_sea_type(topo: String, pantheon_division: String = "") -> String:
	var k := topo.strip_edges().to_lower()
	var div := pantheon_division.strip_edges().to_lower()
	if k in ["central_sea", "worm_sea", "dual_coast", "archipelago", "islands", "team_migration_sea"]:
		if div == "norse":
			return "norwegian sea"
		elif div == "egyptian":
			return "red sea"
		else:
			return "mediterranean sea"
	if k in ["frozen_lake", "vinland_ice", "midgard_ring"]:
		return "norwegian sea"
	if k in ["oasis", "watering_hole", "marshland"]:
		return "egyptian nile shallow"
	if k == "magma_rift":
		return "styx river"
	if k == "river_divide":
		return "greek river"
	if k == "canyon_divide" or k == "valley_gold":
		return "mediterranean sea"
	if div == "norse":
		return "norwegian sea"
	elif div == "egyptian":
		return "red sea"
	return "mediterranean sea"


static func _waterbody_color(sea_type: String, fallback: Color) -> Color:
	var k := sea_type.strip_edges().to_lower()
	if k in ["mediterranean sea", "greek river", "norse river", "aegean sea", "tundra pool", "norwegian sea", "north atlantic ocean"]:
		return Color(0.0 / 255.0, 50.0 / 255.0, 170.0 / 255.0, 0.88)
	if k in ["egyptian nile", "savannah water hole", "red sea"]:
		return Color(0.0 / 255.0, 175.0 / 255.0, 235.0 / 255.0, 0.88)
	if k in ["egyptian nile shallow", "marsh pool"]:
		return Color(117.0 / 255.0, 168.0 / 255.0, 130.0 / 255.0, 0.86)
	if k == "styx river":
		return Color(2.0 / 255.0, 2.0 / 255.0, 2.0 / 255.0, 0.94)
	return fallback


static func _make_water_material(biome: Dictionary, map_seed: int, sea_type: String = "") -> Material:
	var w_noise := FastNoiseLite.new()
	w_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	w_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	w_noise.fractal_octaves = 3
	w_noise.frequency = 0.045
	w_noise.seed = map_seed + 99

	var w_norm := NoiseTexture2D.new()
	w_norm.width = 256
	w_norm.height = 256
	w_norm.seamless = true
	w_norm.as_normal_map = true
	w_norm.bump_strength = 4.0
	w_norm.noise = w_noise

	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform vec4 water_color : source_color = vec4(0.08, 0.34, 0.56, 0.92);
uniform vec4 deep_color : source_color = vec4(0.03, 0.16, 0.32, 0.96);
uniform sampler2D normal_tex : hint_normal, repeat_enable;
uniform float uv_scale = 22.0;
uniform float wave_speed = 0.035;
uniform float emissive_strength = 0.0;

uniform sampler2D crest_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2DArray water_frames : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_water_frames = false;
uniform float water_frame_count = 30.0;
uniform float water_fps = 12.0;
uniform vec4 shallow_color : source_color = vec4(0.25, 0.65, 0.75, 1.0);
uniform vec4 foam_color : source_color = vec4(0.94, 0.97, 1.0, 1.0);
uniform float lake_radius = 0.0;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	vec2 uv1 = UV * uv_scale + vec2(TIME * wave_speed, TIME * wave_speed * 0.6);
	vec2 uv2 = UV * (uv_scale * 1.45) - vec2(TIME * wave_speed * 0.75, -TIME * wave_speed * 0.45);
	vec3 n1 = texture(normal_tex, uv1).rgb * 2.0 - 1.0;
	vec3 n2 = texture(normal_tex, uv2).rgb * 2.0 - 1.0;
	vec3 n = normalize(vec3(n1.xy + n2.xy, 1.0));
	NORMAL_MAP = n * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.35;

	// Profundidade da água (distância entre a superfície e o fundo/terreno)
	float d = texture(depth_tex, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, d);
	vec4 vp = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vp.xyz /= vp.w;
	float depth = clamp(-vp.z - (-VERTEX.z), 0.0, 20.0);

	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	// Gradiente oficial: raso (margem) -> cor da água -> fundo escuro
	vec3 col = mix(shallow_color.rgb, water_color.rgb, smoothstep(0.0, 1.6, depth));
	col = mix(col, deep_color.rgb, smoothstep(1.6, 6.0, depth) * 0.6);
	if (has_water_frames && water_frame_count > 1.0) {
		float f_raw = mod(TIME * water_fps, water_frame_count);
		float f0 = floor(f_raw);
		float f1 = mod(f0 + 1.0, water_frame_count);
		float frac = fract(f_raw);
		vec2 wuv = UV * uv_scale * 0.85 + vec2(TIME * 0.012, TIME * 0.008);
		vec3 wf0 = texture(water_frames, vec3(wuv, f0)).rgb;
		vec3 wf1 = texture(water_frames, vec3(wuv, f1)).rgb;
		vec3 aom_tex = mix(wf0, wf1, frac);
		col = mix(col, col * mix(vec3(0.65), aom_tex * 1.45, 0.72), 0.75);
	}
	col += vec3(0.06, 0.12, 0.16) * fresnel;

	// Espuma de arrebentação: usa distância exata da borda se lake_radius > 0
	float edge_dist = depth;
	if (lake_radius > 0.0) {
		edge_dist = max(0.0, lake_radius - length(local_pos.xz));
	}
	float crest = texture(crest_tex, UV * uv_scale * 0.9 + vec2(TIME * 0.015, TIME * 0.01)).a;
	float crest2 = texture(crest_tex, UV * uv_scale * 1.3 - vec2(TIME * 0.012, 0.0)).a;
	float breakup = max(crest, crest2 * 0.8);
	float wave_phase = 0.5 + 0.5 * sin(TIME * 1.1 + edge_dist * 3.0);
	float edge = 0.35 + 0.35 * wave_phase;
	float foam = (1.0 - smoothstep(edge * 0.45, edge + 0.25, edge_dist)) * smoothstep(0.10, 0.55, breakup + 0.25);
	float foam_line = (1.0 - smoothstep(0.0, 0.16, edge_dist));
	foam = clamp(foam * 0.9 + foam_line, 0.0, 1.0);
	col = mix(col, foam_color.rgb, foam);

	ALBEDO = col;
	ALPHA = mix(0.88, 1.0, foam) * smoothstep(0.02, 0.22, depth);
	ROUGHNESS = mix(0.22, 0.9, foam);
	METALLIC = 0.0;
	SPECULAR = 0.18;
	if (emissive_strength > 0.0) {
		EMISSION = water_color.rgb * emissive_strength;
	}
}
"""
	var sea_mat := ShaderMaterial.new()
	sea_mat.shader = shader
	var w_col: Color = _waterbody_color(sea_type, biome["water_color"])
	sea_mat.set_shader_parameter("water_color", Color(w_col.r, w_col.g, w_col.b, 0.92))
	sea_mat.set_shader_parameter("deep_color", w_col.darkened(0.45))
	sea_mat.set_shader_parameter("shallow_color", w_col.lerp(Color(0.55, 0.85, 0.80), 0.55))
	sea_mat.set_shader_parameter("normal_tex", w_norm)
	var water_arr: Texture2DArray = AomTerrain.load_water_sequence_array(sea_type, String(biome.get("id", "")))
	if water_arr != null:
		sea_mat.set_shader_parameter("water_frames", water_arr)
		sea_mat.set_shader_parameter("has_water_frames", true)
		sea_mat.set_shader_parameter("water_frame_count", float(water_arr.get_layers()))
	var crest_res := "res://assets/textures/water/wave_crest.png"
	if ResourceLoader.exists(crest_res):
		sea_mat.set_shader_parameter("crest_tex", load(crest_res))
	if bool(biome.get("water_emissive", false)):
		sea_mat.set_shader_parameter("emissive_strength", 1.35)
	return sea_mat


# === FUNÇÕES DE ESCULTURA TOPOGRÁFICA PROCEDURAL ===

static func _build_plateau_base(root: Node3D, base_pos: Vector3, _height: float, rock_color: Color) -> void:
	# Como as unidades e a navegação no Godot operam no plano Y=0,
	# modelamos o platô como uma base aterrada elegante (altura 0.18m, topo em Y=0.01)
	# para que o Centro da Cidade, aldeões e recursos fiquem perfeitamente assentados na superfície.
	var plateau_mesh := CylinderMesh.new()
	plateau_mesh.top_radius = 20.0
	plateau_mesh.bottom_radius = 24.0
	plateau_mesh.height = 0.18

	var mat := StandardMaterial3D.new()
	mat.albedo_color = rock_color
	mat.roughness = 0.88

	var p_inst := MeshInstance3D.new()
	p_inst.mesh = plateau_mesh
	p_inst.material_override = mat
	p_inst.position = Vector3(base_pos.x, -0.07, base_pos.z)
	root.add_child(p_inst)


static func _build_central_sea(root: Node3D, arena_size: float, ratio: float, water_color: Color) -> void:
	var sea_radius: float = arena_size * ratio
	var sea_mesh := CylinderMesh.new()
	sea_mesh.top_radius = sea_radius
	sea_mesh.bottom_radius = sea_radius * 1.08
	sea_mesh.height = 0.4

	var mat := StandardMaterial3D.new()
	mat.albedo_color = water_color
	mat.roughness = 0.15
	mat.metallic = 0.3
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var inst := MeshInstance3D.new()
	inst.name = "AegeanCentralSea"
	inst.mesh = sea_mesh
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.05, 0.0)
	root.add_child(inst)

	var body := StaticBody3D.new()
	body.name = "CentralSeaCollision"
	body.collision_layer = 4
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var cyl_shape := CylinderShape3D.new()
	cyl_shape.radius = sea_radius * 0.96
	cyl_shape.height = 4.0
	col.shape = cyl_shape
	body.add_child(col)
	root.add_child(body)


static func _build_divine_altar_hill(root: Node3D, height: float, biome: Dictionary) -> void:
	# Grande colina circular central com altura balanceada
	var hill_h: float = minf(height, 1.4)
	var hill := CylinderMesh.new()
	hill.top_radius = 12.0
	hill.bottom_radius = 20.0
	hill.height = hill_h

	var hill_mat := StandardMaterial3D.new()
	hill_mat.albedo_color = biome.get("hill_color", Color("#8b5a2b"))
	hill_mat.roughness = 0.9

	var h_inst := MeshInstance3D.new()
	h_inst.mesh = hill
	h_inst.material_override = hill_mat
	h_inst.position = Vector3(0.0, hill_h * 0.5 - 0.05, 0.0)
	root.add_child(h_inst)

	# Altar de Ouro dos Deuses no cume da colina
	var altar_box := BoxMesh.new()
	altar_box.size = Vector3(5.0, 1.2, 5.0)

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color("#f59e0b")
	gold_mat.metallic = 0.8
	gold_mat.roughness = 0.25
	gold_mat.emission_enabled = true
	gold_mat.emission = Color("#d97706")
	gold_mat.emission_energy_multiplier = 1.2

	var altar_inst := MeshInstance3D.new()
	altar_inst.name = "OlympusDivineAltar"
	altar_inst.mesh = altar_box
	altar_inst.material_override = gold_mat
	altar_inst.position = Vector3(0.0, hill_h + 0.5, 0.0)
	root.add_child(altar_inst)


static func _build_frozen_mirror_lake(root: Node3D, arena_size: float, ratio: float) -> void:
	var lake_radius: float = arena_size * ratio
	var ice_mesh := CylinderMesh.new()
	ice_mesh.top_radius = lake_radius
	ice_mesh.bottom_radius = lake_radius * 1.05
	ice_mesh.height = 0.1

	var ice_mat := StandardMaterial3D.new()
	ice_mat.albedo_color = Color(0.72, 0.88, 0.98, 0.88)
	ice_mat.roughness = 0.08
	ice_mat.metallic = 0.4
	ice_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var inst := MeshInstance3D.new()
	inst.name = "FrozenMirrorLake"
	inst.mesh = ice_mesh
	inst.material_override = ice_mat
	inst.position = Vector3(0.0, 0.04, 0.0)
	root.add_child(inst)


static func _build_expanded_oasis(root: Node3D, arena_size: float, ratio: float, biome: Dictionary) -> void:
	var oasis_radius: float = arena_size * ratio
	var pond_mesh := CylinderMesh.new()
	pond_mesh.top_radius = oasis_radius
	pond_mesh.bottom_radius = oasis_radius * 1.1
	pond_mesh.height = 0.2

	var mat := StandardMaterial3D.new()
	mat.albedo_color = biome.get("water_color", Color(0.12, 0.45, 0.65, 0.75))
	mat.roughness = 0.15
	mat.metallic = 0.2

	var inst := MeshInstance3D.new()
	inst.name = "NileOasisLake"
	inst.mesh = pond_mesh
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.02, 0.0)
	root.add_child(inst)

	var body := StaticBody3D.new()
	body.name = "OasisLakeCollision"
	body.collision_layer = 4
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var cyl_shape := CylinderShape3D.new()
	cyl_shape.radius = oasis_radius * 0.94
	cyl_shape.height = 4.0
	col.shape = cyl_shape
	body.add_child(col)
	root.add_child(body)


static func _build_canyon_divide(root: Node3D, arena_size: float, rock_color: Color, rng: RandomNumberGenerator) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = rock_color
	mat.roughness = 0.92

	# Duas grandes massas rochosas com fenda central de passagem e colisores fisicos
	var ridge_len: float = arena_size * 0.38
	for side in [-1.0, 1.0]:
		var ridge := BoxMesh.new()
		ridge.size = Vector3(14.0, 6.0, ridge_len)

		var r_inst := MeshInstance3D.new()
		r_inst.mesh = ridge
		r_inst.material_override = mat
		var center_z: float = side * (arena_size * 0.24)
		var r_pos := Vector3(rng.randf_range(-2.0, 2.0), 2.8, center_z)
		r_inst.position = r_pos
		root.add_child(r_inst)

		var body := StaticBody3D.new()
		body.name = "CanyonCliffCollision_%d" % int(side)
		body.position = r_pos
		var col := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = ridge.size
		col.shape = box_shape
		body.add_child(col)
		root.add_child(body)


static func _build_river_divide(root: Node3D, arena_size: float, water_color: Color, rock_color: Color) -> void:
	var river_mesh := BoxMesh.new()
	river_mesh.size = Vector3(10.0, 0.08, arena_size * 0.96)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = water_color
	mat.roughness = 0.16
	mat.metallic = 0.25
	var inst := MeshInstance3D.new()
	inst.name = "RiverDivide"
	inst.mesh = river_mesh
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.02, 0.0)
	root.add_child(inst)

	# Vau central navegavel (ponte rasa de pedra - padrao Shallows do AoM)
	var ford_mesh := BoxMesh.new()
	ford_mesh.size = Vector3(18.0, 0.16, 24.0)
	var ford_mat := StandardMaterial3D.new()
	ford_mat.albedo_color = rock_color
	ford_mat.roughness = 0.9
	var ford := MeshInstance3D.new()
	ford.name = "CentralRiverFord"
	ford.mesh = ford_mesh
	ford.material_override = ford_mat
	ford.position = Vector3(0.0, 0.04, 0.0)
	root.add_child(ford)

	# Colisores nos trechos norte e sul do rio, mantendo o vau central livre com folga
	var ford_half_gap: float = 13.0
	var seg_len: float = maxf(8.0, (arena_size * 0.96 - ford_half_gap * 2.0) * 0.5)
	for side in [-1.0, 1.0]:
		var body := StaticBody3D.new()
		body.name = "RiverCollision_%d" % int(side)
		body.collision_layer = 4
		body.collision_mask = 0
		body.position = Vector3(0.0, 1.5, side * (ford_half_gap + seg_len * 0.5))
		var col := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = Vector3(9.5, 4.0, seg_len)
		col.shape = box_shape
		body.add_child(col)
		root.add_child(body)


static func _build_neutral_settlements(
	root: Node3D,
	arena_size: float,
	rock_color: Color,
	player_base: Vector3,
	enemy_base: Vector3
) -> Array[Vector3]:
	var result_positions: Array[Vector3] = []
	var ext: float = arena_size * 0.28
	var glb_path: String = "res://models/civilizations/egyptian/cidade/settlement_level_1/settlement_level_1_base.glb"
	var ps: PackedScene = ResourceLoader.load(glb_path) as PackedScene if ResourceLoader.exists(glb_path) else null

	# Dinâmica oficial de expansão do AoM (rm2/*.xs):
	# Em 1v1: 2 TCs iniciais + 4 Assentamentos Neutros (2 naturais de expansão + 2 disputados nos flancos) = 6 no mapa
	var planned_positions: Array[Vector3] = [
		player_base + Vector3(ext * 0.45, 0.0, -ext * 0.15),
		enemy_base + Vector3(-ext * 0.45, 0.0, ext * 0.15),
		Vector3(-ext * 0.70, 0.0, -ext * 0.35),
		Vector3(ext * 0.70, 0.0, ext * 0.35),
	]
	var max_coord: float = arena_size * 0.42

	for idx in range(planned_positions.size()):
		var spos: Vector3 = planned_positions[idx]
		spos.x = clampf(spos.x, -max_coord, max_coord)
		spos.z = clampf(spos.z, -max_coord, max_coord)
		spos.y = get_height(spos.x, spos.z)
		# Se caiu na agua (rio/lago/oasis), desloca em espiral ate achar terra firme
		if spos.y < -0.10 or MapEcology.is_water(spos.x, spos.z):
			var placed_ok: bool = false
			for step_i in range(1, 13):
				var ang: float = float(step_i) * 0.95
				var rad: float = 5.0 * float(step_i)
				var cx: float = clampf(spos.x + cos(ang) * rad, -max_coord, max_coord)
				var cz: float = clampf(spos.z + sin(ang) * rad, -max_coord, max_coord)
				var ch: float = get_height(cx, cz)
				if ch >= -0.10 and not MapEcology.is_water(cx, cz):
					spos = Vector3(cx, ch, cz)
					placed_ok = true
					break
			if not placed_ok:
				continue  # pula se nao achou firme fora da agua
		result_positions.append(spos)

		var holder := Node3D.new()
		holder.name = "NeutralSettlement_%d" % idx
		holder.position = spos
		holder.add_to_group("neutral_settlements")
		root.add_child(holder)

		# Modelo GLB real do assentamento (texturas oficiais: building_settlement.png etc.)
		if ps != null:
			var inst := ps.instantiate() as Node3D
			if inst != null:
				inst.position = Vector3(0.0, 0.0, 0.0)
				holder.add_child(inst)

		# Anel visual de indicacao (padrao AoM: base de assento ao redor do TC)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = rock_color.lightened(0.18)
		mat.roughness = 0.85
		var ring := TorusMesh.new()
		ring.inner_radius = 4.2
		ring.outer_radius = 4.9
		var mi := MeshInstance3D.new()
		mi.mesh = ring
		mi.material_override = mat
		mi.position = Vector3(0.0, 0.12, 0.0)
		holder.add_child(mi)

	return result_positions


static func _build_epic_ground_details(
	root: Node3D,
	_arena_size: float,
	biome: Dictionary,
	player_base: Vector3,
	enemy_base: Vector3,
	_rng: RandomNumberGenerator
) -> void:
	# Estrada antiga sutil ligando as duas bases pelo centro (sem z-fighting nem caixas)
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = biome.get("plaza_player", Color("#c4b698")).darkened(0.18)
	road_mat.roughness = 0.92
	for step_i in range(14):
		var t: float = float(step_i) / 13.0
		var r_pos: Vector3 = player_base.lerp(enemy_base, t)
		var seg := CylinderMesh.new()
		seg.top_radius = 2.6
		seg.bottom_radius = 3.0
		seg.height = 0.025
		var r_mi := MeshInstance3D.new()
		r_mi.mesh = seg
		r_mi.material_override = road_mat
		r_mi.position = Vector3(r_pos.x, 0.012, r_pos.z)
		root.add_child(r_mi)


static func _build_dual_coast_seas(root: Node3D, arena_size: float, water_color: Color) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = water_color
	mat.roughness = 0.16
	mat.metallic = 0.25
	for side in [-1.0, 1.0]:
		var sea_mesh := BoxMesh.new()
		sea_mesh.size = Vector3(arena_size * 0.85, 0.12, arena_size * 0.18)
		var inst := MeshInstance3D.new()
		inst.name = "CoastSea_%d" % int(side)
		inst.mesh = sea_mesh
		inst.material_override = mat
		inst.position = Vector3(0.0, 0.02, side * (arena_size * 0.42))
		root.add_child(inst)

		var body := StaticBody3D.new()
		body.name = "CoastSeaCollision_%d" % int(side)
		body.collision_layer = 4
		body.collision_mask = 0
		body.position = inst.position
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(arena_size * 0.85, 3.5, arena_size * 0.18)
		col.shape = box
		body.add_child(col)
		root.add_child(body)


static func _build_magma_rift(root: Node3D, arena_size: float, rock_color: Color) -> void:
	var lava_mat := StandardMaterial3D.new()
	lava_mat.albedo_color = Color("#f97316")
	lava_mat.emission_enabled = true
	lava_mat.emission = Color("#ea580c")
	lava_mat.emission_energy_multiplier = 2.0

	var rift := BoxMesh.new()
	rift.size = Vector3(arena_size * 0.45, 0.09, 5.5)
	var inst := MeshInstance3D.new()
	inst.name = "ErebusMagmaRift"
	inst.mesh = rift
	inst.material_override = lava_mat
	inst.position = Vector3(0.0, 0.03, 0.0)
	inst.rotation_degrees = Vector3(0.0, 35.0, 0.0)
	root.add_child(inst)

	var bridge := BoxMesh.new()
	bridge.size = Vector3(10.0, 0.14, 12.0)
	var b_mat := StandardMaterial3D.new()
	b_mat.albedo_color = rock_color
	b_mat.roughness = 0.92
	var b_inst := MeshInstance3D.new()
	b_inst.name = "ErebusStoneBridge"
	b_inst.mesh = bridge
	b_inst.material_override = b_mat
	b_inst.position = Vector3(0.0, 0.04, 0.0)
	root.add_child(b_inst)

	# Colisor de magma que deixa apenas a ponte de pedra transitavel
	var rift_half_len: float = arena_size * 0.45 * 0.5
	var seg_len: float = maxf(6.0, rift_half_len - 6.0)
	var rot_rad: float = deg_to_rad(35.0)
	var dir_rift := Vector3(cos(rot_rad), 0.0, -sin(rot_rad))
	for side in [-1.0, 1.0]:
		var m_body := StaticBody3D.new()
		m_body.name = "MagmaCollision_%d" % int(side)
		m_body.collision_layer = 4
		m_body.collision_mask = 0
		m_body.position = dir_rift * side * (6.0 + seg_len * 0.5) + Vector3(0.0, 1.5, 0.0)
		m_body.rotation_degrees = Vector3(0.0, 35.0, 0.0)
		var m_col := CollisionShape3D.new()
		var m_box := BoxShape3D.new()
		m_box.size = Vector3(seg_len, 3.5, 5.5)
		m_col.shape = m_box
		m_body.add_child(m_col)
		root.add_child(m_body)


static func _build_marsh_pools(root: Node3D, arena_size: float, water_color: Color, rng: RandomNumberGenerator) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = water_color
	mat.roughness = 0.22
	for i in range(6):
		var pool := CylinderMesh.new()
		var r: float = rng.randf_range(4.5, 8.5)
		pool.top_radius = r
		pool.bottom_radius = r * 1.1
		pool.height = 0.08
		var inst := MeshInstance3D.new()
		inst.name = "MarshPool_%d" % i
		inst.mesh = pool
		inst.material_override = mat
		inst.position = Vector3(
			rng.randf_range(-arena_size * 0.25, arena_size * 0.25),
			0.02,
			rng.randf_range(-arena_size * 0.25, arena_size * 0.25)
		)
		root.add_child(inst)


static func _build_cliff_walls(root: Node3D, arena_size: float, biome_id: String, rng: RandomNumberGenerator) -> void:
	# Penhascos com geometria real (estilo Jotunheim / Valley of Kings / Erebus)
	# Gerados onde o heightmap tem transicao acentuada
	var cliff_stem: String = ""
	if biome_id == "nordic_tundra":
		cliff_stem = "cliffnorsea"
	elif biome_id == "erebus_volcanic":
		cliff_stem = "hadescliff"
	elif biome_id in ["nile_desert", "savannah", "anatolia"]:
		cliff_stem = "cliffegyptiana"
	else:
		cliff_stem = "cliffgreeka"

	var cliff_tex := AomTerrain.load_texture(cliff_stem)
	if cliff_tex == null:
		return

	var cliff_mat := StandardMaterial3D.new()
	cliff_mat.albedo_texture = cliff_tex
	cliff_mat.roughness = 0.9
	cliff_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var cliff_count: int = 10
	for i in range(cliff_count):
		var wall := BoxMesh.new()
		var w: float = rng.randf_range(4.0, 9.0)
		var h: float = rng.randf_range(2.0, 5.0)
		var d: float = rng.randf_range(1.5, 3.0)
		wall.size = Vector3(w, h, d)

		var inst := MeshInstance3D.new()
		inst.mesh = wall
		inst.material_override = cliff_mat
		inst.name = "CliffWall_%d" % i
		# Posiciona nas bordas do mapa e em locais aleatorios nos flancos
		var side: float = rng.randf_range(-1.0, 1.0)
		var ax: float = rng.randf_range(-arena_size * 0.35, arena_size * 0.35)
		var az: float = rng.randf_range(-arena_size * 0.35, arena_size * 0.35)
		if absf(ax) < arena_size * 0.15:
			ax = sign(side) * arena_size * 0.35
		inst.position = Vector3(ax, h * 0.5 - 0.2, az)
		root.add_child(inst)

		# Colisor do penhasco
		var body := StaticBody3D.new()
		body.name = "CliffCollision_%d" % i
		body.collision_layer = 4
		body.collision_mask = 0
		body.position = inst.position
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(w, h, d)
		col.shape = box
		body.add_child(col)
		root.add_child(body)


static func _build_desert_dunes(root: Node3D, arena_size: float, biome_id: String, rng: RandomNumberGenerator) -> void:
	if biome_id not in ["nile_desert", "anatolia", "savannah"]:
		return

	var sand_mat := StandardMaterial3D.new()
	sand_mat.albedo_color = Color("#e8d0a8")
	sand_mat.roughness = 0.95

	var dune_count: int = 12
	for i in range(dune_count):
		var dune := CapsuleMesh.new()
		var r: float = rng.randf_range(2.5, 5.0)
		var h: float = rng.randf_range(0.6, 1.5)
		dune.radius = r
		dune.height = h

		var inst := MeshInstance3D.new()
		inst.mesh = dune
		inst.material_override = sand_mat
		inst.name = "SandDune_%d" % i
		var dx: float = rng.randf_range(-arena_size * 0.40, arena_size * 0.40)
		var dz: float = rng.randf_range(-arena_size * 0.40, arena_size * 0.40)
		inst.position = Vector3(dx, h * 0.5 - 0.15, dz)
		root.add_child(inst)


static func _build_abyss_chasm(root: Node3D, arena_size: float, biome_id: String, rng: RandomNumberGenerator) -> void:
	if biome_id not in ["canyon_divide", "valley_gold", "erebus_volcanic"]:
		return

	var abyss_mat := StandardMaterial3D.new()
	abyss_mat.albedo_color = Color("#1a1a1a")
	abyss_mat.roughness = 0.95
	abyss_mat.emission_enabled = biome_id == "erebus_volcanic"
	if biome_id == "erebus_volcanic":
		abyss_mat.emission = Color("#3a1a00")
		abyss_mat.emission_energy_multiplier = 0.5

	var abyss_count: int = 2
	for i in range(abyss_count):
		var chasm := BoxMesh.new()
		var cw: float = rng.randf_range(8.0, 14.0)
		var cd: float = rng.randf_range(8.0, 14.0)
		chasm.size = Vector3(cw, 6.0, cd)

		var inst := MeshInstance3D.new()
		inst.mesh = chasm
		inst.material_override = abyss_mat
		inst.name = "AbyssChasm_%d" % i
		var cx: float = rng.randf_range(-arena_size * 0.30, arena_size * 0.30)
		var cz: float = rng.randf_range(-arena_size * 0.30, arena_size * 0.30)
		inst.position = Vector3(cx, -3.1, cz)
		root.add_child(inst)

		# Colisor do abismo (intransitavel)
		var body := StaticBody3D.new()
		body.name = "AbyssCollision_%d" % i
		body.collision_layer = 4
		body.collision_mask = 0
		body.position = Vector3(cx, -3.1, cz)
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(cw, 6.0, cd)
		col.shape = box
		body.add_child(col)
		root.add_child(body)


static func _build_lava_flows(root: Node3D, arena_size: float, biome_id: String, rng: RandomNumberGenerator) -> void:
	if biome_id != "erebus_volcanic":
		return

	var lava_mat := StandardMaterial3D.new()
	lava_mat.albedo_color = Color("#f97316")
	lava_mat.emission_enabled = true
	lava_mat.emission = Color("#ea580c")
	lava_mat.emission_energy_multiplier = 1.5
	lava_mat.roughness = 0.3

	var flow_count: int = 4
	for i in range(flow_count):
		var flow := BoxMesh.new()
		var fw: float = rng.randf_range(6.0, 12.0)
		var fd: float = rng.randf_range(2.0, 5.0)
		flow.size = Vector3(fw, 0.08, fd)

		var inst := MeshInstance3D.new()
		inst.mesh = flow
		inst.material_override = lava_mat
		inst.name = "LavaFlow_%d" % i
		var lx: float = rng.randf_range(-arena_size * 0.35, arena_size * 0.35)
		var lz: float = rng.randf_range(-arena_size * 0.35, arena_size * 0.35)
		inst.position = Vector3(lx, 0.04, lz)
		inst.rotation_degrees = Vector3(0.0, rng.randf_range(0.0, 360.0), 0.0)
		root.add_child(inst)


static func _build_rocks(root: Node3D, arena_size: float, biome_id: String, rng: RandomNumberGenerator) -> void:
	# Objetos de rocha/pedra espalhados pelo mapa (estilo AoM: rock limestone sprite, etc.)
	# Usa malhas de capsule simplificadas com material de pedra por bioma
	var rock_type: String = AomTerrain.ROCK_TYPE_BY_BIOME.get(biome_id, "rock_limestone_sprite")
	var rock_count: int = AomTerrain.ROCK_COUNT_PER_PLAYER.get(biome_id, 10) * 2  # 2 jogadores

	var rock_mat := StandardMaterial3D.new()
	rock_mat.roughness = 0.95

	# Cor da pedra por bioma
	var rock_color: Color = Color(0.50, 0.49, 0.47)
	if biome_id == "nordic_tundra":
		rock_color = Color(0.70, 0.72, 0.74)
	elif biome_id == "erebus_volcanic":
		rock_color = Color(0.30, 0.28, 0.26)
	elif biome_id in ["nile_desert", "savannah", "anatolia"]:
		rock_color = Color(0.78, 0.72, 0.62)
	elif biome_id == "mediterranean":
		rock_color = Color(0.82, 0.78, 0.70)
	rock_mat.albedo_color = rock_color

	var rock_count_large: int = int(rock_count / 4.0)  # Pedras grandes
	var rock_count_small: int = rock_count - rock_count_large  # Pedras pequenas

	# Pedras grandes (pilhas de pedra)
	for _i in range(rock_count_large):
		var rp: Vector2 = _find_spot_in_arena(rng, arena_size * 0.42, arena_size * 0.45)
		if rp == Vector2(99999, 99999):
			continue
		var h: float = get_height(rp.x, rp.y)
		var size: float = rng.randf_range(1.5, 3.0)

		var rock := CapsuleMesh.new()
		rock.radius = size
		rock.height = size * 1.4

		var inst := MeshInstance3D.new()
		inst.mesh = rock
		inst.material_override = rock_mat
		inst.name = "RockBig_%d" % _i
		inst.position = Vector3(rp.x, h + size * 0.25, rp.y)
		inst.rotation = Vector3(rng.randf() * 0.5, rng.randf() * TAU, rng.randf() * 0.5)
		inst.scale = Vector3(rng.randf_range(0.8, 1.3), rng.randf_range(0.7, 1.1), rng.randf_range(0.8, 1.3))
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(inst)

		# Colisor da pedra grande
		var body := StaticBody3D.new()
		body.name = "RockCollision_%d" % _i
		body.collision_layer = 4
		body.collision_mask = 0
		body.position = inst.position
		var col := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(size * 2.0, size * 1.4, size * 2.0)
		col.shape = box
		body.add_child(col)
		root.add_child(body)

	# Pedras pequenas (rochas soltas)
	var small_mat := StandardMaterial3D.new()
	small_mat.albedo_color = rock_color
	small_mat.roughness = 0.9
	for _i in range(rock_count_small):
		var rp: Vector2 = _find_spot_in_arena(rng, arena_size * 0.40, arena_size * 0.44)
		if rp == Vector2(99999, 99999):
			continue
		var h: float = get_height(rp.x, rp.y)
		var size: float = rng.randf_range(0.3, 0.8)

		var rock := SphereMesh.new()
		rock.radius = size
		rock.radial_segments = 6
		rock.rings = 3

		var inst := MeshInstance3D.new()
		inst.mesh = rock
		inst.material_override = small_mat
		inst.name = "RockSmall_%d" % _i
		inst.position = Vector3(rp.x, h + size * 0.3, rp.y)
		inst.rotation = Vector3(rng.randf() * 0.4, rng.randf() * TAU, rng.randf() * 0.4)
		inst.scale = Vector3(rng.randf_range(0.7, 1.3), rng.randf_range(0.6, 1.0), rng.randf_range(0.7, 1.3))
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(inst)


static func _find_spot_in_arena(rng: RandomNumberGenerator, min_dist: float, max_dist: float):
	# Encontra um ponto aleatorio na arena respeitando distancia minima do centro
	var half: float = max_dist
	for i in range(40):
		var p := Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(min_dist * 0.3, max_dist)
		if absf(p.x) > half or absf(p.y) > half:
			continue
		# Evita area muito perto das bases (verificado pelo chamador se necessario)
		return p
	return Vector2(99999, 99999)


static func _build_biome_centerpiece(
	root: Node3D,
	biome_id: String,
	biome: Dictionary,
	rng: RandomNumberGenerator,
	arena_size: float = 220.0
) -> void:
	var hill_mat := StandardMaterial3D.new()
	hill_mat.albedo_color = biome.get("hill_color", Color("#8b5a2b"))
	hill_mat.roughness = 0.92

	# 4 colinas suaves nos flancos para dar leitura topografica sem travar rotas
	var hill_dist_x: float = arena_size * 0.28
	var hill_dist_z: float = arena_size * 0.24
	for corner in [
		Vector3(-hill_dist_x, 0.0, -hill_dist_z),
		Vector3(hill_dist_x, 0.0, hill_dist_z),
		Vector3(-hill_dist_x * 1.05, 0.0, hill_dist_z * 0.2),
		Vector3(hill_dist_x * 1.05, 0.0, -hill_dist_z * 0.2),
	]:
		var cyl := CylinderMesh.new()
		cyl.top_radius = rng.randf_range(3.5, 5.5)
		cyl.bottom_radius = cyl.top_radius + 3.2
		cyl.height = rng.randf_range(0.45, 0.85)
		var mound := MeshInstance3D.new()
		mound.mesh = cyl
		mound.material_override = hill_mat
		mound.position = Vector3(corner.x, cyl.height * 0.5 - 0.08, corner.z)
		root.add_child(mound)

	if biome_id == "nile_desert":
		var oasis := CylinderMesh.new()
		oasis.top_radius = 5.2
		oasis.bottom_radius = 6.0
		oasis.height = 0.1
		var oasis_mat := StandardMaterial3D.new()
		oasis_mat.albedo_color = biome["water_color"]
		oasis_mat.roughness = 0.18
		var inst := MeshInstance3D.new()
		inst.mesh = oasis
		inst.material_override = oasis_mat
		inst.position = Vector3(-4.0, 0.03, -4.0)
		root.add_child(inst)
	elif biome_id == "erebus_volcanic":
		var rift := BoxMesh.new()
		rift.size = Vector3(12.0, 0.1, 2.6)
		var lava_mat := StandardMaterial3D.new()
		lava_mat.albedo_color = Color("#f97316")
		lava_mat.emission_enabled = true
		lava_mat.emission = Color("#ea580c")
		lava_mat.emission_energy_multiplier = 2.0
		var inst := MeshInstance3D.new()
		inst.mesh = rift
		inst.material_override = lava_mat
		inst.position = Vector3(-5.0, 0.03, -5.0)
		inst.rotation_degrees = Vector3(0.0, 38.0, 0.0)
		root.add_child(inst)
	elif biome_id == "nordic_tundra":
		var ice := CylinderMesh.new()
		ice.top_radius = 5.8
		ice.bottom_radius = 6.4
		ice.height = 0.08
		var ice_mat := StandardMaterial3D.new()
		ice_mat.albedo_color = Color("#93c5fd")
		ice_mat.roughness = 0.12
		ice_mat.metallic = 0.25
		var inst := MeshInstance3D.new()
		inst.mesh = ice
		inst.material_override = ice_mat
		inst.position = Vector3(-5.5, 0.02, -5.0)
		root.add_child(inst)

	# Obelisco mitico central
	var ob_mat := StandardMaterial3D.new()
	ob_mat.albedo_color = Color("#d4af37")
	ob_mat.metallic = 0.72
	ob_mat.roughness = 0.28
	var ob_mesh := CylinderMesh.new()
	ob_mesh.top_radius = 0.18
	ob_mesh.bottom_radius = 0.65
	ob_mesh.height = 4.2
	var ob := MeshInstance3D.new()
	ob.mesh = ob_mesh
	ob.material_override = ob_mat
	ob.position = Vector3(0.0, 2.1, 0.0)
	root.add_child(ob)


static func _too_near_settlement(p: Vector3, player_base: Vector3, enemy_base: Vector3, settlements: Array) -> bool:
	if p.distance_to(player_base) < 22.0:
		return true
	if p.distance_to(enemy_base) < 22.0:
		return true
	for s in settlements:
		if p.distance_to(s) < 14.0:
			return true
	return false

static func _in_water(p: Vector3, variant: String = "") -> bool:
	if variant in ["fish", "whale"]:
		return false
	return MapEcology.is_water(p.x, p.z)

static func _generate_resource_plan(
	player_base: Vector3,
	enemy_base: Vector3,
	arena_size: float,
	rng: RandomNumberGenerator,
	preset: Dictionary = {},
	settlements = []
) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	var mult: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("resource_mult", 1.0))
	var gold_mult: float = float(preset.get("gold_multiplier", 1.0))
	var food_mult: float = float(preset.get("food_multiplier", 1.0))
	var wood_mult: float = float(preset.get("wood_multiplier", 1.0))

	# Helper: evita colocar recursos dentro de assentamentos (TCs neutros e bases dos jogadores)
	var too_near_settlement := func(p: Vector3) -> bool:
		if p.distance_to(player_base) < 22.0:
			return true
		if p.distance_to(enemy_base) < 22.0:
			return true
		for s in settlements:
			if p.distance_to(s) < 14.0:
				return true
		return false

	# Helper: evita colocar recursos na agua (exceto peixes/baleias)
	var in_water := func(p: Vector3, variant: String = "") -> bool:
		if variant in ["fish", "whale"]:
			return false
		return MapEcology.is_water(p.x, p.z)


	# ── ANEL 1: Recursos Imediatos de Abertura (14m - 24m da base) ──────────
	# No AoM clássico: mina de ouro inicial segura (na retaguarda/flanco da base),
	# 3 bosques de madeira ao redor e alimento imediato (bagas/rebanho).
	# Ângulo base virado para fora do centro do mapa para proteger o ouro inicial:
	var dir_to_center_p: Vector3 = -player_base.normalized()
	var base_angle_p: float = atan2(dir_to_center_p.z, dir_to_center_p.x)

	# Mina de ouro inicial (closeGoldID): 1 mina por base, posição aleatória em 15-26m
	var gold_ang_p: float = base_angle_p + PI + rng.randf_range(-0.35, 0.35)
	var gold_dist_p: float = rng.randf_range(15.0, 26.0)
	var gold_p := player_base + Vector3(cos(gold_ang_p), 0.0, sin(gold_ang_p)) * gold_dist_p
	if not _too_near_settlement(gold_p, player_base, enemy_base, settlements) and not _in_water(gold_p, "gold"):
		plan.append({"kind": "gold", "pos": gold_p, "amount": 3000.0 * mult * gold_mult, "tier": "starting"})

	# Mina de ouro inicial 2 (oponente)
	var gold2_ang_p: float = base_angle_p + (PI * 0.5) * (1.0 if rng.randf() > 0.5 else -1.0) + rng.randf_range(-0.25, 0.25)
	var gold2_dist_p: float = rng.randf_range(16.0, 22.0)
	var gold2_p := player_base + Vector3(cos(gold2_ang_p), 0.0, sin(gold2_ang_p)) * gold2_dist_p
	if not _too_near_settlement(gold2_p, player_base, enemy_base, settlements) and not _in_water(gold2_p, "gold"):
		plan.append({"kind": "gold", "pos": gold2_p, "amount": 3000.0 * mult * gold_mult, "tier": "starting"})

	# Espelho exato para o oponente (garantia de fair-play competitivo do AoM)
	var gold1_e := enemy_base - (gold_p - player_base)
	var gold2_e := enemy_base - (gold2_p - player_base)
	if not _too_near_settlement(gold1_e, player_base, enemy_base, settlements) and not _in_water(gold1_e, "gold"):
		plan.append({"kind": "gold", "pos": gold1_e, "amount": 3000.0 * mult * gold_mult, "tier": "starting"})
	if not _too_near_settlement(gold2_e, player_base, enemy_base, settlements) and not _in_water(gold2_e, "gold"):
		plan.append({"kind": "gold", "pos": gold2_e, "amount": 3000.0 * mult * gold_mult, "tier": "starting"})

	# Bosques iniciais com 4 clusters de 14 arvores ao redor das bases (flanco e retaguarda)
	for cluster_idx in range(4):
		var w_ang_p: float = base_angle_p + PI * 0.55 * float(cluster_idx - 1) + rng.randf_range(-0.2, 0.2)
		var w_dist_p: float = rng.randf_range(13.0, 20.0)
		var w_center_p := player_base + Vector3(cos(w_ang_p), 0.0, sin(w_ang_p)) * w_dist_p
		var w_center_e := enemy_base - (w_center_p - player_base)

		for t_i in range(14):
			var j := Vector3(rng.randf_range(-4.5, 4.5), 0.0, rng.randf_range(-4.5, 4.5))
			var wp := w_center_p + j
			var we := w_center_e - j
			if not _too_near_settlement(wp, player_base, enemy_base, settlements) and not _in_water(wp, "wood"):
				plan.append({"kind": "wood", "pos": wp, "amount": 600.0 * mult * wood_mult})
			if not _too_near_settlement(we, player_base, enemy_base, settlements) and not _in_water(we, "wood"):
				plan.append({"kind": "wood", "pos": we, "amount": 600.0 * mult * wood_mult})

	# Rebanho inicial (4 cabras/vacas) + Caca inicial (5 cervos) por base, padrao AoM
	var herd_ang_p: float = base_angle_p + 0.45
	var herd_center_p := player_base + Vector3(cos(herd_ang_p), 0.0, sin(herd_ang_p)) * 13.5
	var herd_center_e := enemy_base - (herd_center_p - player_base)
	for h_i in range(4):
		var hj := Vector3(rng.randf_range(-2.2, 2.2), 0.0, rng.randf_range(-2.2, 2.2))
		var hp := herd_center_p + hj
		var he := herd_center_e - hj
		if not _too_near_settlement(hp, player_base, enemy_base, settlements) and not _in_water(hp, "food"):
			plan.append({"kind": "food", "variant": "goat", "pos": hp, "amount": 150.0 * mult * food_mult})
		if not _too_near_settlement(he, player_base, enemy_base, settlements) and not _in_water(he, "food"):
			plan.append({"kind": "food", "variant": "goat", "pos": he, "amount": 150.0 * mult * food_mult})

	var hunt_ang_p: float = base_angle_p - 0.65
	var hunt_center_p := player_base + Vector3(cos(hunt_ang_p), 0.0, sin(hunt_ang_p)) * 18.0
	var hunt_center_e := enemy_base - (hunt_center_p - player_base)
	for d_i in range(6):
		var dj := Vector3(rng.randf_range(-3.0, 3.0), 0.0, rng.randf_range(-3.0, 3.0))
		var dp := hunt_center_p + dj
		var de := hunt_center_e - dj
		if not _too_near_settlement(dp, player_base, enemy_base, settlements) and not _in_water(dp, "food"):
			plan.append({"kind": "food", "variant": "deer", "pos": dp, "amount": 300.0 * mult * food_mult})
		if not _too_near_settlement(de, player_base, enemy_base, settlements) and not _in_water(de, "food"):
			plan.append({"kind": "food", "variant": "deer", "pos": de, "amount": 300.0 * mult * food_mult})

	# Arbustos de bagas iniciais (6 arbustos por base, padrão AoM)
	for b_i in range(6):
		var berry_ang_p: float = base_angle_p + PI * 0.80 + float(b_i) * 0.16
		var b_pos_p := player_base + Vector3(cos(berry_ang_p), 0.0, sin(berry_ang_p)) * rng.randf_range(11.0, 14.0)
		var b_pos_e := enemy_base - (b_pos_p - player_base)
		if not _too_near_settlement(b_pos_p, player_base, enemy_base, settlements) and not _in_water(b_pos_p, "food"):
			plan.append({"kind": "food", "variant": "berry", "pos": b_pos_p, "amount": 550.0 * mult * food_mult})
		if not _too_near_settlement(b_pos_e, player_base, enemy_base, settlements) and not _in_water(b_pos_e, "food"):
			plan.append({"kind": "food", "variant": "berry", "pos": b_pos_e, "amount": 550.0 * mult * food_mult})

	# ── ANEL 2: Recursos Médios de Expansão (36m - 55m nos flancos e assentamentos) ─────────
	# Minas de ouro médias simétricas de expansão próximas aos caminhos dos assentamentos
	var flank1_p: Vector3 = player_base + Vector3(arena_size * 0.16, 0.0, -arena_size * 0.08)
	var flank2_p: Vector3 = player_base + Vector3(arena_size * 0.08, 0.0, -arena_size * 0.16)
	var flank1_e: Vector3 = enemy_base - (flank1_p - player_base)
	var flank2_e: Vector3 = enemy_base - (flank2_p - player_base)

	if not _too_near_settlement(flank1_p, player_base, enemy_base, settlements) and not _in_water(flank1_p, "gold"):
		plan.append({"kind": "gold", "pos": flank1_p, "amount": 3500.0 * mult * gold_mult, "tier": "expansion"})
	if not _too_near_settlement(flank2_p, player_base, enemy_base, settlements) and not _in_water(flank2_p, "gold"):
		plan.append({"kind": "gold", "pos": flank2_p, "amount": 3500.0 * mult * gold_mult, "tier": "expansion"})
	if not _too_near_settlement(flank1_e, player_base, enemy_base, settlements) and not _in_water(flank1_e, "gold"):
		plan.append({"kind": "gold", "pos": flank1_e, "amount": 3500.0 * mult * gold_mult, "tier": "expansion"})
	if not _too_near_settlement(flank2_e, player_base, enemy_base, settlements) and not _in_water(flank2_e, "gold"):
		plan.append({"kind": "gold", "pos": flank2_e, "amount": 3500.0 * mult * gold_mult, "tier": "expansion"})

	# ── ANEL 3: Recursos Neutros Disputados no Centro e Zonas Abertas ────────
	var topography: String = String(preset.get("topography_type", "plains"))
	var central_exclusion_radius: float = 8.0
	if topography in ["central_sea", "frozen_lake", "oasis"]:
		var water_ratio: float = float(preset.get("water_radius_ratio", 0.22))
		central_exclusion_radius = arena_size * water_ratio + 5.0
	elif topography == "altar_hill":
		central_exclusion_radius = 22.0

	var center_golds: Array[Vector3] = []
	if central_exclusion_radius > 10.0:
		# Posiciona os ouros na orla/praia ou no sope da colina
		var ring_r: float = central_exclusion_radius + 4.0
		center_golds.append(Vector3(ring_r * 0.70, 0.0, ring_r * 0.70))
		center_golds.append(Vector3(-ring_r * 0.70, 0.0, -ring_r * 0.70))
		center_golds.append(Vector3(-ring_r * 0.70, 0.0, ring_r * 0.70))
		center_golds.append(Vector3(ring_r * 0.70, 0.0, -ring_r * 0.70))
	else:
		center_golds = [
			Vector3(3.5, 0.0, 3.0),
			Vector3(-3.5, 0.0, -3.0),
			Vector3(14.0, 0.0, 15.0),
			Vector3(-14.0, 0.0, -15.0)
		]

	if arena_size >= 200.0:
		center_golds.append(Vector3(-arena_size * 0.16, 0.0, arena_size * 0.18))
		center_golds.append(Vector3(arena_size * 0.16, 0.0, -arena_size * 0.18))
	if arena_size >= 300.0:
		center_golds.append(Vector3(arena_size * 0.22, 0.0, arena_size * 0.08))
		center_golds.append(Vector3(-arena_size * 0.22, 0.0, -arena_size * 0.08))
		center_golds.append(Vector3(0.0, 0.0, arena_size * 0.25))
		center_golds.append(Vector3(0.0, 0.0, -arena_size * 0.25))

	for base_gold in center_golds:
		var jitter := Vector3(rng.randf_range(-3.0, 3.0), 0.0, rng.randf_range(-3.0, 3.0))
		var bg := base_gold + jitter
		if not _too_near_settlement(bg, player_base, enemy_base, settlements) and not _in_water(bg, "gold"):
			plan.append({"kind": "gold", "pos": bg, "amount": 4000.0 * mult * gold_mult})

	# Bosques em clusters densos (6-7 arvores por bosque) + agrupamentos de alimento
	var spawn_extent: float = arena_size * 0.42
	var eco: Dictionary = MapEcology.get_profile(topography)
	var tree_style: String = String(eco.get("tree_style", "oak"))
	var forest_clusters: int = maxi(int(eco.get("tree_clusters", 18)), 26)
	for _fc in range(forest_clusters):
		var cx: float = rng.randf_range(-spawn_extent, spawn_extent)
		var cz: float = rng.randf_range(-spawn_extent, spawn_extent)
		var c_pos := Vector3(cx, 0.0, cz)
		if c_pos.distance_to(player_base) < 24.0 or c_pos.distance_to(enemy_base) < 24.0 or c_pos.length() < central_exclusion_radius:
			continue
		for _t in range(rng.randi_range(10, 14)):
			var off := Vector3(rng.randf_range(-5.5, 5.5), 0.0, rng.randf_range(-5.5, 5.5))
			var wp := c_pos + off
			if not _too_near_settlement(wp, player_base, enemy_base, settlements) and not _in_water(wp, "wood"):
				plan.append({"kind": "wood", "variant": tree_style, "pos": wp, "amount": 540.0 * mult * wood_mult})

	for _fa in range(10):
		var fx: float = rng.randf_range(-spawn_extent, spawn_extent)
		var fz: float = rng.randf_range(-spawn_extent, spawn_extent)
		var f_pos := Vector3(fx, 0.0, fz)
		if f_pos.distance_to(player_base) < 22.0 or f_pos.distance_to(enemy_base) < 22.0 or f_pos.length() < central_exclusion_radius:
			continue
		for _b in range(4):
			var off := Vector3(rng.randf_range(-2.6, 2.6), 0.0, rng.randf_range(-2.6, 2.6))
			var fp := f_pos + off
			if not _too_near_settlement(fp, player_base, enemy_base, settlements) and not _in_water(fp, "food"):
				plan.append({"kind": "food", "variant": "berry", "pos": fp, "amount": 520.0 * mult * food_mult})

	# Fauna, rebanhos e peixes por mapa (OlympusMapEcology) + filtro: nada de arvore/ouro/comida em agua.
	plan.append_array(MapEcology.build_fauna_plan(topography, player_base, enemy_base, arena_size, rng, food_mult * mult))
	var dry_plan: Array[Dictionary] = []
	for entry in plan:
		var ep: Vector3 = entry["pos"]
		if String(entry.get("variant", "")) in ["fish", "whale"] or not MapEcology.is_water(ep.x, ep.z):
			dry_plan.append(entry)
	return dry_plan

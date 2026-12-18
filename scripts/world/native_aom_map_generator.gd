class_name NativeAomMapGenerator
extends RefCounted
## Motor Nativo de Mapas do Age of Mythology (sem interpretador .xs).
## Começando pelo Acropolis fiel ao original: platôs com paredes de pedra + rampas,
## lago central circular, florestas densas e recursos nos anéis oficiais.

const GRID_RES: int = 140
const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")

static func build_map(
	_map_id: String,
	_terrain_root: Node3D,
	_biome_id: String,
	_arena_size: float,
	_map_seed: int
) -> Dictionary:
	# Motor unificado (Fase 0): delega todos os 27 mapas oficiais para RmsBridge + RmsRuntime (.xs reais).
	return {}


static func _build_acropolis(
	terrain_root: Node3D,
	biome_id: String,
	arena_size: float,
	map_seed: int
) -> Dictionary:
	for child in terrain_root.get_children():
		child.queue_free()

	# Tamanho oficial do acropolis.xs para 1v1: 2.0 * sqrt(2 * 8500 / 0.9) ≈ 274m
	arena_size = maxf(arena_size, 274.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var half: float = arena_size * 0.5
	var step: float = arena_size / float(GRID_RES)
	var total: int = (GRID_RES + 1) * (GRID_RES + 1)

	var heights := PackedFloat32Array()
	heights.resize(total)
	heights.fill(0.0)
	var tile_types := PackedStringArray()
	tile_types.resize(total)
	tile_types.fill("grass")

	var p1_base := Vector3(-arena_size * 0.28, 4.5, arena_size * 0.25)
	var p2_base := Vector3(arena_size * 0.28, 4.5, -arena_size * 0.25)
	var lake_r: float = arena_size * 0.095
	var plateau_r: float = arena_size * 0.145
	var plateau_h: float = 4.5

	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.025
	noise.seed = map_seed + 13
	var lake_noise := FastNoiseLite.new()
	lake_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	lake_noise.frequency = 0.045
	lake_noise.seed = map_seed + 71

	# 1. Esculpe relevo: planície suave + lago central + 2 platôs elevados com rampas
	for gz in range(GRID_RES + 1):
		for gx in range(GRID_RES + 1):
			var wx: float = -half + float(gx) * step
			var wz: float = -half + float(gz) * step
			var idx: int = gz * (GRID_RES + 1) + gx

			var h: float = noise.get_noise_2d(wx, wz) * 0.45
			var ttype: String = "grass"

			# Lago central com contorno orgânico (ruído distorce a distância ao centro)
			var d_center: float = Vector2(wx, wz).length()
			d_center += lake_noise.get_noise_2d(wx, wz) * lake_r * 0.55
			if d_center < lake_r + 11.0:
				var lt: float = clampf(1.0 - (d_center - (lake_r - 4.0)) / 15.0, 0.0, 1.0)
				lt = lt * lt * (3.0 - 2.0 * lt)
				h = lerpf(h, -1.7, lt)
				if d_center < lake_r + 9.0:
					ttype = "sand"
				if d_center < lake_r - 0.5:
					ttype = "water"

			# Platôs dos jogadores (com paredes de penhasco + 2 rampas caminháveis cada)
			for base in [p1_base, p2_base]:
				var rel := Vector2(wx - base.x, wz - base.z)
				var ang := atan2(rel.y, rel.x)
				var org_r := plateau_r * (1.0 + 0.10 * sin(ang * 3.0 + 0.7) + 0.05 * cos(ang * 5.0))
				var d := rel.length()
				if d < org_r + 6.0:
					# Direção da rampa principal voltada para o centro do mapa
					var to_center_ang := atan2(-base.z, -base.x)
					var ramp1_diff := absf(wrapf(ang - to_center_ang, -PI, PI))
					var ramp2_diff := absf(wrapf(ang - (to_center_ang + PI * 0.42), -PI, PI))
					var is_ramp := (ramp1_diff < 0.28) or (ramp2_diff < 0.24)
					var transition := 8.5 if is_ramp else 2.2
					var pt := clampf(1.0 - maxf(0.0, d - (org_r - transition * 0.5)) / transition, 0.0, 1.0)
					pt = pt * pt * (3.0 - 2.0 * pt)
					h = maxf(h, lerpf(0.0, plateau_h, pt))
					if d < org_r * 0.65:
						ttype = "dirt" if d < 9.0 else "grass"

			heights[idx] = h
			tile_types[idx] = ttype

	# 2. Florestas densas nas baixadas (acropolis.xs: até 10*players = 20 florestas)
	var resources: Array[Dictionary] = []
	var forest_centers: Array[Vector2] = []
	var attempts: int = 0
	while forest_centers.size() < 20 and attempts < 360:
		attempts += 1
		var fx := rng.randf_range(-half * 0.85, half * 0.85)
		var fz := rng.randf_range(-half * 0.85, half * 0.85)
		var fp := Vector2(fx, fz)
		if fp.length() < lake_r + 14.0:
			continue
		if fp.distance_to(Vector2(p1_base.x, p1_base.z)) < plateau_r + 12.0:
			continue
		if fp.distance_to(Vector2(p2_base.x, p2_base.z)) < plateau_r + 12.0:
			continue
		var too_close := false
		for other in forest_centers:
			if fp.distance_to(other) < 26.0:
				too_close = true
				break
		if too_close:
			continue
		forest_centers.append(fp)
		var f_rad := rng.randf_range(10.0, 15.0)
		# Pinta chão de floresta
		var gx_c := int((fx + half) / step)
		var gz_c := int((fz + half) / step)
		var r_t := int(f_rad / step)
		for dz in range(-r_t, r_t + 1):
			for dx in range(-r_t, r_t + 1):
				var gx := gx_c + dx
				var gz := gz_c + dz
				if gx >= 0 and gx <= GRID_RES and gz >= 0 and gz <= GRID_RES and dx * dx + dz * dz <= r_t * r_t:
					tile_types[gz * (GRID_RES + 1) + gx] = "forest"
		# Árvores densas (16–24 árvores por floresta)
		var t_count := rng.randi_range(16, 24)
		for _i in range(t_count):
			var a := rng.randf_range(0.0, TAU)
			var r := sqrt(rng.randf()) * (f_rad * 0.9)
			resources.append({"kind": "wood", "pos": Vector3(fx + cos(a) * r, 0.0, fz + sin(a) * r), "amount": 350.0, "variant": "oak"})

	# 2.1 Árvores aleatórias espalhadas (acropolis.xs: randomTreeID = 20*players = 40)
	for _rt in range(40):
		var rx := rng.randf_range(-half * 0.86, half * 0.86)
		var rz := rng.randf_range(-half * 0.86, half * 0.86)
		var rp := Vector2(rx, rz)
		if rp.length() < lake_r + 10.0:
			continue
		if rp.distance_to(Vector2(p1_base.x, p1_base.z)) < 16.0 or rp.distance_to(Vector2(p2_base.x, p2_base.z)) < 16.0:
			continue
		resources.append({"kind": "wood", "pos": Vector3(rx, 0.0, rz), "amount": 350.0, "variant": "oak"})

	# Atualiza cache global de altura
	BiomeMapGenerator._height_grid = GRID_RES
	BiomeMapGenerator._height_half = half
	BiomeMapGenerator._height_step = step
	BiomeMapGenerator._height_data = heights

	# 3. Constrói malha 3D com paredes de pedra automáticas nos penhascos
	var use_aom_tex: bool = AomTerrain.has_biome_textures(biome_id)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for gz in range(GRID_RES):
		for gx in range(GRID_RES):
			var i00 := gz * (GRID_RES + 1) + gx
			var i10 := i00 + 1
			var i01 := (gz + 1) * (GRID_RES + 1) + gx
			var i11 := i01 + 1
			var h00 := heights[i00]
			var h10 := heights[i10]
			var h01 := heights[i01]
			var h11 := heights[i11]
			var v00 := Vector3(-half + float(gx) * step, h00, -half + float(gz) * step)
			var v10 := Vector3(-half + float(gx + 1) * step, h10, -half + float(gz) * step)
			var v01 := Vector3(-half + float(gx) * step, h01, -half + float(gz + 1) * step)
			var v11 := Vector3(-half + float(gx + 1) * step, h11, -half + float(gz + 1) * step)
			var uv00 := Vector2(float(gx) / float(GRID_RES), float(gz) / float(GRID_RES))
			var uv10 := Vector2(float(gx + 1) / float(GRID_RES), float(gz) / float(GRID_RES))
			var uv01 := Vector2(float(gx) / float(GRID_RES), float(gz + 1) / float(GRID_RES))
			var uv11 := Vector2(float(gx + 1) / float(GRID_RES), float(gz + 1) / float(GRID_RES))
			var c00 := _acro_vcolor(h00, tile_types[i00], use_aom_tex)
			var c10 := _acro_vcolor(h10, tile_types[i10], use_aom_tex)
			var c01 := _acro_vcolor(h01, tile_types[i01], use_aom_tex)
			var c11 := _acro_vcolor(h11, tile_types[i11], use_aom_tex)
			st.set_color(c00); st.set_uv(uv00); st.add_vertex(v00)
			st.set_color(c10); st.set_uv(uv10); st.add_vertex(v10)
			st.set_color(c11); st.set_uv(uv11); st.add_vertex(v11)
			st.set_color(c00); st.set_uv(uv00); st.add_vertex(v00)
			st.set_color(c11); st.set_uv(uv11); st.add_vertex(v11)
			st.set_color(c01); st.set_uv(uv01); st.add_vertex(v01)
	st.generate_normals()
	st.generate_tangents()

	var biome: Dictionary = PantheonCatalog.get_biome(biome_id)
	var ground_mat: StandardMaterial3D = BiomeMapGenerator._make_terrain_material(biome, biome_id, map_seed)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D ground_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 uv_scale = vec2(26.0, 26.0);
varying vec3 v_world_pos;
varying vec3 v_world_normal;
varying vec4 v_color;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_color = COLOR;
}

void fragment() {
	vec3 grass_col = texture(ground_tex, UV * uv_scale).rgb * v_color.rgb;
	// Rocha calcária mediterrânea estratificada (sem serrilhado e sem esticar)
	vec2 rock_uv = vec2((v_world_pos.x + v_world_pos.z) * 0.22, v_world_pos.y * 0.75);
	float strata = noise2(vec2(rock_uv.x * 0.6, rock_uv.y * 2.4)) * 0.55
		+ noise2(rock_uv * 2.8) * 0.30
		+ noise2(rock_uv * 7.5) * 0.15;
	vec3 rock_dark = vec3(0.36, 0.33, 0.28);
	vec3 rock_mid = vec3(0.56, 0.52, 0.44);
	vec3 rock_light = vec3(0.70, 0.66, 0.57);
	vec3 rock_col = mix(rock_dark, rock_mid, smoothstep(0.25, 0.62, strata));
	rock_col = mix(rock_col, rock_light, smoothstep(0.62, 0.88, strata));

	float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
	float cliff_mask = smoothstep(0.14, 0.34, slope + (strata - 0.5) * 0.08);
	ALBEDO = mix(grass_col, rock_col, cliff_mask);
	ROUGHNESS = mix(0.88, 0.94, cliff_mask);
}
"""
	var terrain_shader_mat := ShaderMaterial.new()
	terrain_shader_mat.shader = sh
	if ground_mat.albedo_texture != null:
		terrain_shader_mat.set_shader_parameter("ground_tex", ground_mat.albedo_texture)
	terrain_shader_mat.set_shader_parameter("uv_scale", Vector2(ground_mat.uv1_scale.x, ground_mat.uv1_scale.y))

	var ground_inst := MeshInstance3D.new()
	ground_inst.name = "TerrainMesh"
	ground_inst.mesh = st.commit()
	ground_inst.material_override = AomTerrain.make_splat_material(biome_id, map_seed) if use_aom_tex else terrain_shader_mat
	terrain_root.add_child(ground_inst)

	# Colisor físico escalado corretamente
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainStaticBody"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0
	var terrain_col := CollisionShape3D.new()
	terrain_col.shape = ground_inst.mesh.create_trimesh_shape()
	terrain_body.add_child(terrain_col)
	terrain_root.add_child(terrain_body)

	# Água clássica AoM: plano único no nível do mar; o terreno escavado define a margem
	var lake_mesh := MeshInstance3D.new()
	lake_mesh.name = "AcropolisLake"
	var lplane := PlaneMesh.new()
	lplane.size = Vector2(arena_size * 1.2, arena_size * 1.2)
	lake_mesh.mesh = lplane
	lake_mesh.position = Vector3(0.0, WATER_LEVEL, 0.0)
	lake_mesh.material_override = BiomeMapGenerator._make_water_material(biome, map_seed, "greek river")
	terrain_root.add_child(lake_mesh)

	# 4. Recursos e fauna iniciais nos platôs (fiel 1:1 ao acropolis.xs oficial)
	for base in [p1_base, p2_base]:
		var b2 := Vector2(base.x, base.z)
		var sign_dir: float = -1.0 if b2.x < 0.0 else 1.0
		# Mina de ouro inicial (closeGoldID: 15-26m, 3000 ouro no AoM)
		resources.append({"kind": "gold", "pos": Vector3(b2.x - sign_dir * 18.0, 0.0, b2.y - sign_dir * 9.0), "amount": 3000.0, "variant": ""})
		# Bosque inicial EM CIMA do platô (playerForestID: 60 tiles -> ~16 árvores)
		var pf_center := Vector2(b2.x + sign_dir * 19.0, b2.y + sign_dir * 14.0)
		for i in range(16):
			var a := rng.randf_range(0.0, TAU)
			var r := sqrt(rng.randf()) * 7.5
			resources.append({"kind": "wood", "pos": Vector3(pf_center.x + cos(a) * r, 0.0, pf_center.y + sin(a) * r), "amount": 350.0, "variant": "oak"})
		# Galinhas (closeChickensID: 5-10 perto do TC)
		var chicken_count := rng.randi_range(5, 10)
		for i in range(chicken_count):
			var a := float(i) * TAU / chicken_count
			resources.append({"kind": "food", "pos": Vector3(b2.x - sign_dir * 14.0 + cos(a) * 3.0, 0.0, b2.y + sign_dir * 9.0 + sin(a) * 3.0), "amount": 50.0, "variant": "chicken"})
		# Cabras iniciais (closeGoatsID: 2 cabras no platô, 15-26m)
		var ga := rng.randf_range(0.0, TAU)
		var gc := b2 + Vector2(cos(ga) * 19.0, sin(ga) * 19.0)
		for i in range(2):
			resources.append({"kind": "food", "pos": Vector3(gc.x + float(i) * 2.2, 0.0, gc.y), "amount": 100.0, "variant": "goat"})
		# Árvores isoladas no platô (stragglerTreeID: 2-5 carvalhos)
		for i in range(rng.randi_range(2, 5)):
			var a := float(i) * TAU / 5.0
			resources.append({"kind": "wood", "pos": Vector3(b2.x + cos(a) * 14.0, 0.0, b2.y + sin(a) * 14.0), "amount": 350.0, "variant": "oak"})

	# Baixadas proporcionais ao arena_size (acropolis.xs):
	# - farGoldID: 2-4 minas por jogador (4-8 minas de 3000 ouro nas baixadas)
	var ext: float = arena_size * 0.24
	for gpos in [
		Vector3(-ext * 0.85, 0.0, -ext * 0.90), Vector3(ext * 0.85, 0.0, ext * 0.90),
		Vector3(-ext * 1.35, 0.0, -ext * 0.25), Vector3(ext * 1.35, 0.0, ext * 0.25),
	]:
		resources.append({"kind": "gold", "pos": gpos, "amount": 3000.0, "variant": ""})

	# - farBerriesID: 2 grupos de 10 arbustos por jogador (40 arbustos no total)
	for bpos in [
		Vector3(-ext * 0.65, 0.0, ext * 0.45), Vector3(ext * 0.65, 0.0, -ext * 0.45),
		Vector3(-ext * 1.15, 0.0, -ext * 0.70), Vector3(ext * 1.15, 0.0, ext * 0.70),
	]:
		for i in range(10):
			var a := float(i) * TAU / 10.0
			var rad := 2.4 if (i % 2 == 0) else 4.2
			resources.append({"kind": "food", "pos": bpos + Vector3(cos(a) * rad, 0.0, sin(a) * rad), "amount": 200.0, "variant": "berry"})

	# - bonusHuntableID: bandos de 6-8 cervos nas baixadas
	var deer_count := rng.randi_range(6, 8)
	var deer_positions: Array[Vector3] = []
	var attempted := 0
	while deer_count > 0 and attempted < 20:
		var idx := int(rng.randf() * 4)  # pick one of the 4 cardinal positions
		var dpos_arr := [
			Vector3(-ext * 0.60, 0.0, -ext * 0.75),
			Vector3(ext * 0.60, 0.0, ext * 0.75),
			Vector3(-ext * 1.10, 0.0, ext * 0.15),
			Vector3(ext * 1.10, 0.0, -ext * 0.15),
		]
		var dpos: Vector3 = dpos_arr[idx]
		if not deer_positions.has(dpos):
			deer_positions.append(dpos)
			var a_start := float(attempted) * TAU / deer_count
			for i in range(1):  # place 1 deer at this position (original places band of 6-8 scattered)
				var a := rng.randf() * TAU
				resources.append({"kind": "food", "pos": dpos + Vector3(cos(a) * 3.6, 0.0, sin(a) * 3.6), "amount": 300.0, "variant": "deer"})
				deer_count -= 1
		attempted += 1

	# - mediumGoatsID + farGoatsID: cabras médias e distantes
	for mgpos in [
		Vector3(-ext * 0.45, 0.0, ext * 0.95), Vector3(ext * 0.45, 0.0, -ext * 0.95),
		Vector3(-ext * 0.95, 0.0, -ext * 0.40), Vector3(ext * 0.95, 0.0, ext * 0.40),
	]:
		for i in range(2):
			resources.append({"kind": "food", "pos": mgpos + Vector3(float(i) * 2.4, 0.0, 0.0), "amount": 100.0, "variant": "goat"})

	# - fishID: 4 cardumes no lago central
	for i in range(4):
		var fa := float(i) * TAU / 4.0 + 0.3
		var fr := lake_r * 0.45
		resources.append({"kind": "food", "pos": Vector3(cos(fa) * fr, WATER_LEVEL, sin(fa) * fr), "amount": 400.0, "variant": "fish"})

	var settlements: Array[Vector3] = BiomeMapGenerator._build_neutral_settlements(
		terrain_root, arena_size, biome.get("rock_color", Color(0.55, 0.52, 0.44)), p1_base, p2_base
	)

	return {
		"arena_size": arena_size,
		"player_base": p1_base,
		"enemy_base": p2_base,
		"resources": resources,
		"settlements": settlements,
		"preset": OlympusRandomMapPresets.get_preset("acropolis"),
	}


static var WATER_LEVEL: float = AomOfficialTables.get_active_sea_level()


## Cor de vértice: pesos de splat AoM (texturas reais) ou cor procedural (fallback).
static func _acro_vcolor(h: float, ttype: String, use_aom_tex: bool) -> Color:
	if use_aom_tex:
		return AomTerrain.vertex_weights(ttype, h, WATER_LEVEL)
	return _shore_color(h, ttype)


## Faixas de costa por altura (equivalente às texturas ShorelineMediterranean A/B/coral do AoM)
static func _shore_color(h: float, ttype: String) -> Color:
	var base: Color = _tile_color("grass" if ttype in ["sand", "water"] else ttype)
	var dry_sand := Color(0.70, 0.63, 0.45)
	var wet_sand := Color(0.52, 0.45, 0.32)
	var shallow := Color(0.42, 0.50, 0.40)
	var bed := Color(0.16, 0.20, 0.22)
	if h > WATER_LEVEL + 1.5:
		return base
	if h > WATER_LEVEL + 0.35:
		return dry_sand.lerp(base, smoothstep(WATER_LEVEL + 0.35, WATER_LEVEL + 1.5, h))
	if h > WATER_LEVEL:
		return wet_sand.lerp(dry_sand, smoothstep(WATER_LEVEL, WATER_LEVEL + 0.35, h))
	if h > WATER_LEVEL - 0.7:
		return shallow.lerp(wet_sand, smoothstep(WATER_LEVEL - 0.7, WATER_LEVEL, h))
	return bed.lerp(shallow, smoothstep(WATER_LEVEL - 1.4, WATER_LEVEL - 0.7, h))


static func _tile_color(ttype: String) -> Color:
	match ttype:
		"water": return Color(0.45, 0.42, 0.34)
		"sand": return Color(0.84, 0.76, 0.56)
		"dirt": return Color(0.74, 0.66, 0.48)
		"forest": return Color(0.32, 0.46, 0.24)
		_: return Color(0.54, 0.72, 0.36)


# =====================================================================================
# TUNDRA — porte 1:1 de /sdcard/aom/rm2/tundra.xs (AoM: The Titans)
# Ordem idêntica ao script: TundraRockA -> áreas de jogador -> "wrinkles" (colinas
# TundraGrassA 8-10m) -> poças congeladas "Tundra Pool" -> manchas TundraGrassA/B ->
# objetos (perto/médio/longe) -> florestas "tundra forest" -> pilhas de pedra -> neve.
# Todas as distâncias do .xs estão em metros AoM e são escaladas por k = arena/size_aom.
# =====================================================================================

const TUNDRA_HILL_SCALE: float = 0.32  # converte BaseHeight AoM (8-10m) para o relevo do projeto


static func _build_tundra(terrain_root: Node3D, arena_size: float, map_seed: int) -> Dictionary:
	for child in terrain_root.get_children():
		child.queue_free()

	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var n_players: int = 2
	# size = 2*sqrt(players*playerTiles/0.9), playerTiles=7500 (9750 no Large)
	var player_tiles: float = 9750.0 if GameState.active_map_size == "large" else 7500.0
	var aom_size: float = 2.0 * sqrt(float(n_players) * player_tiles / 0.9)
	var k: float = arena_size / aom_size  # metros AoM -> unidades do mundo
	var half: float = arena_size * 0.5
	var step: float = arena_size / float(GRID_RES)
	var row: int = GRID_RES + 1
	var total: int = row * row
	var tiles_r := func(tiles: float) -> float: return sqrt(tiles / PI) * 2.0 * k  # área em tiles -> raio

	var heights := PackedFloat32Array()
	heights.resize(total)
	heights.fill(0.0)
	var tile_types := PackedStringArray()
	tile_types.resize(total)
	tile_types.fill("rock")  # rmTerrainInitialize("TundraRockA")

	# rmPlacePlayersCircular(0.3, 0.4) — 2 jogadores em lados opostos
	var p_ang: float = PI * 0.75 + rng.randf_range(-0.15, 0.15)
	var p_rad: float = arena_size * rng.randf_range(0.30, 0.36)
	var p1_base := Vector3(cos(p_ang) * p_rad, 0.0, sin(p_ang) * p_rad)
	var p2_base := Vector3(-p1_base.x, 0.0, -p1_base.z)
	var bases: Array[Vector3] = [p1_base, p2_base]
	var player_area_r: float = tiles_r.call(4000.0)
	var tc_flat_r: float = 15.0 * k  # avoidBuildings 15m: TC sempre em chão plano

	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.03
	noise.seed = map_seed + 7
	var blob := FastNoiseLite.new()
	blob.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	blob.frequency = 0.09
	blob.seed = map_seed + 29

	for i in range(total):
		var gx: int = i % row
		var gz: int = i / row
		heights[i] = noise.get_noise_2d(-half + gx * step, -half + gz * step) * 0.35

	# --- Wrinkles: 40*players tentativas, 60-120 tiles, BaseHeight 8-10, HeightBlend 4
	var hills: Array[Dictionary] = []
	var fail: int = 0
	for _t in range(40 * n_players):
		var hr: float = tiles_r.call(rng.randf_range(60.0, 120.0))
		var hp := Vector2(rng.randf_range(-half, half), rng.randf_range(-half, half))
		var ok := true
		for b in bases:
			if hp.distance_to(Vector2(b.x, b.z)) < hr + tc_flat_r:
				ok = false
		if not ok:
			fail += 1
			if fail == 3:
				break
			continue
		fail = 0
		hills.append({"c": hp, "r": hr, "h": rng.randf_range(8.0, 10.0) * TUNDRA_HILL_SCALE})
	for hill in hills:
		_stamp_area(heights, tile_types, row, half, step, hill["c"], hill["r"], blob, "grass_a", float(hill["h"]), 4.0 * 2.0 * k)

	# --- Poças: 30*players tentativas, 400 tiles, evita jogadores 15m, poça-poça 20m
	var ponds: Array[Dictionary] = []
	var pond_r: float = tiles_r.call(400.0)
	for _t in range(30 * n_players):
		var pp := Vector2(rng.randf_range(-0.4, 0.4) * arena_size, rng.randf_range(-0.4, 0.4) * arena_size)
		var ok := true
		for b in bases:
			if pp.distance_to(Vector2(b.x, b.z)) < player_area_r + 15.0 * k + pond_r:
				ok = false
		for other in ponds:
			if pp.distance_to(other["c"]) < pond_r * 2.0 + 20.0 * k:
				ok = false
		if ok:
			ponds.append({"c": pp, "r": pond_r})
	for pond in ponds:
		_dig_pond(heights, tile_types, row, half, step, pond["c"], pond["r"], blob)

	# --- Manchas de beleza: 100*players TundraGrassB (20-40 tiles), 30*players TundraGrassA (30-70)
	for _t in range(100 * n_players):
		_paint_patch(tile_types, heights, row, half, step, Vector2(rng.randf_range(-half, half), rng.randf_range(-half, half)), tiles_r.call(rng.randf_range(20.0, 40.0)), "grass_b")
	for _t in range(30 * n_players):
		_paint_patch(tile_types, heights, row, half, step, Vector2(rng.randf_range(-half, half), rng.randf_range(-half, half)), tiles_r.call(rng.randf_range(30.0, 70.0)), "grass_a")

	# Área do TC sempre plana (TC é colocado antes dos objetos no .xs)
	for b in bases:
		_flatten(heights, row, half, step, Vector2(b.x, b.z), tc_flat_r, 0.0)

	BiomeMapGenerator._height_grid = GRID_RES
	BiomeMapGenerator._height_half = half
	BiomeMapGenerator._height_step = step
	BiomeMapGenerator._height_data = heights

	# ================= OBJETOS =================
	var placed: Array[Dictionary] = []  # {"p": Vector2, "t": String}
	var resources: Array[Dictionary] = []
	var edge_m: float = 8.0 * 2.0 * k  # edgeConstraint: 8 tiles
	var ctx := {"placed": placed, "bases": bases, "half": half, "k": k, "edge": edge_m}

	for b in bases:
		placed.append({"p": Vector2(b.x, b.z), "t": "settlement"})

	# Florestas antes da colocação final de árvores avulsas não importam no .xs (vêm depois),
	# mas reservamos o lugar dos objetos para que florestas os evitem (allObjConstraint 6m).
	for b in bases:
		var c := Vector2(b.x, b.z)
		# Ouro inicial "Gold mine small" 20-25m
		_place_group(rng, ctx, resources, c, 20, 25, "gold", "gold", "", 1, 0.0, 1000.0, {"water": 5.0})
		# Caribou x6 a 25-30m (closeGoats)
		_place_group(rng, ctx, resources, c, 25, 30, "food", "food", "caribou", 6, 2.0, 300.0, {"water": 5.0, "avoid": [["food", 6.0], ["gold", 10.0]]})
		# 80%: cabras 6-8 / 20%: frutas 6-8 a 20-25m (closeChickens)
		if rng.randf() < 0.8:
			_place_group(rng, ctx, resources, c, 20, 25, "food", "food", "goat", rng.randi_range(6, 8), 5.0, 100.0, {"water": 5.0, "avoid": [["food", 6.0]]})
		else:
			_place_group(rng, ctx, resources, c, 20, 25, "food", "food", "berry", rng.randi_range(6, 8), 4.0, 200.0, {"water": 5.0, "avoid": [["food", 6.0]]})
		# Caça próxima 30-50m (tabela de probabilidade do .xs)
		var hn: float = rng.randf()
		var close_rules := {"water": 5.0, "edge": true, "avoid": [["aurochs", 20.0], ["settlement", 10.0], ["hunt", 20.0]]}
		if hn < 0.1:
			var cpos := _place_group(rng, ctx, resources, c, 30, 50, "hunt", "food", "deer", rng.randi_range(5, 6), 3.0, 300.0, close_rules)
			if cpos != Vector2.INF:
				_scatter(rng, ctx, resources, cpos, "hunt", "food", "caribou", rng.randi_range(5, 6), 8.0, 300.0)
		elif hn < 0.3:
			_place_group(rng, ctx, resources, c, 30, 50, "hunt", "food", "deer", rng.randi_range(5, 6), 2.0, 300.0, close_rules)
		else:
			var na: int = 2 if hn < 0.6 else (3 if hn < 0.9 else 4)
			_place_group(rng, ctx, resources, c, 30, 50, "aurochs", "food", "aurochs", na, 2.0, 700.0, close_rules)
		# Árvores avulsas "Tundra Tree" 1-7 a 12-15m
		for _i in range(rng.randi_range(1, 7)):
			_place_group(rng, ctx, resources, c, 12, 15, "tree", "wood", "pine_snow", 1, 0.0, 350.0, {"water": 5.0})

	var far_tc := 70.0  # farStartingSettleConstraint
	for b in bases:
		var c := Vector2(b.x, b.z)
		# Médio: ouro 1-2 (40-60m), Elk 4-9 (60-80m), Caribou 4-5 x2 (50-70m)
		for _i in range(rng.randi_range(1, 2)):
			_place_group(rng, ctx, resources, c, 40, 60, "gold", "gold", "", 1, 0.0, 1000.0, {"water": 5.0, "edge": true, "far_tc": far_tc, "avoid": [["gold", 30.0], ["settlement", 10.0]]})
		_place_group(rng, ctx, resources, c, 60, 80, "hunt", "food", "elk", rng.randi_range(4, 9), 4.0, 300.0, {"water": 5.0, "far_tc": far_tc, "avoid": [["settlement", 10.0], ["hunt", 20.0]]})
		for _i in range(2):
			_place_group(rng, ctx, resources, c, 50, 70, "food", "food", "caribou", rng.randi_range(4, 5), 4.0, 300.0, {"water": 5.0, "far_tc": far_tc, "avoid": [["settlement", 10.0]]})
		# Longe: ouro 2-4 (80-150m), relíquia (60-150m) cuidada pelo battle_world, predadores x2 (50-100m)
		for _i in range(rng.randi_range(2, 4)):
			_place_group(rng, ctx, resources, c, 80, 150, "gold", "gold", "", 1, 0.0, 1000.0, {"water": 5.0, "edge": true, "far_tc": far_tc, "avoid": [["gold", 50.0], ["settlement", 10.0]]})
		for _i in range(2):
			if rng.randf() < 0.5:
				_place_group(rng, ctx, resources, c, 50, 100, "predator", "predator", "polar_bear", 1, 4.0, 0.0, {"water": 5.0, "far_tc": far_tc, "avoid": [["predator", 20.0], ["settlement", 10.0]]})
			else:
				_place_group(rng, ctx, resources, c, 50, 100, "predator", "predator", "wolf_arctic", 2, 4.0, 0.0, {"water": 5.0, "far_tc": far_tc, "avoid": [["predator", 20.0], ["settlement", 10.0]]})
		# "far monkeys" = Wolf Arctic 2 (1-2) x3, 50% de chance
		if rng.randf() < 0.5:
			for _i in range(3):
				_place_group(rng, ctx, resources, c, 0, aom_size * 0.5, "predator", "predator", "wolf_arctic", rng.randi_range(1, 2), 4.0, 0.0, {"water": 5.0, "far_tc": far_tc, "avoid": [["settlement", 10.0]]})

	var center := Vector2.ZERO
	var map_half_m: float = aom_size * 0.5
	var mid_rules := {"water": 5.0, "edge": true, "far_tc": far_tc, "avoid": [["aurochs", 20.0], ["settlement", 10.0]]}
	# Aurochs 2-3 (uma vez por jogador, a partir do centro)
	for _i in range(n_players):
		_place_group(rng, ctx, resources, center, 80, 150, "aurochs", "food", "aurochs", rng.randi_range(2, 3), 4.0, 700.0, mid_rules)
	# 60%: frutas x10 (uma por jogador)
	if rng.randf() < 0.6:
		for _i in range(n_players):
			_place_group(rng, ctx, resources, center, 0, map_half_m, "food", "food", "berry", 10, 4.0, 200.0, {"water": 5.0, "far_tc": far_tc, "avoid": [["settlement", 10.0]]})
	# Caça bônus 1 e 2
	var bonus_rules := {"water": 5.0, "edge": true, "far_tc": far_tc, "avoid": [["bonus", 40.0], ["hunt", 20.0], ["aurochs", 20.0], ["settlement", 10.0]]}
	var bc: float = rng.randf()
	for _i in range(n_players):
		if bc < 0.2:
			var bp := _place_group(rng, ctx, resources, center, 0, map_half_m, "bonus", "food", "caribou", rng.randi_range(4, 5), 3.0, 300.0, bonus_rules)
			if bp != Vector2.INF:
				_scatter(rng, ctx, resources, bp, "aurochs", "food", "aurochs", rng.randi_range(0, 2), 3.0, 700.0)
		elif bc < 0.5:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "bonus", "food", "deer", rng.randi_range(4, 6), 2.0, 300.0, bonus_rules)
		elif bc < 0.9:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "bonus", "food", "aurochs", rng.randi_range(2, 3), 2.0, 700.0, bonus_rules)
		else:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "bonus", "food", "caribou", rng.randi_range(4, 7), 3.0, 300.0, bonus_rules)
	var bc2: float = rng.randf()
	for _i in range(n_players):
		var n2: int = 3 if (bc2 < 0.1 or bc2 >= 0.9) else 2
		_place_group(rng, ctx, resources, center, 0, map_half_m, "bonus", "food", "aurochs", n2, 4.0 if bc2 >= 0.9 else 2.0, 700.0, bonus_rules)
	# Árvores aleatórias: 20*players
	for _i in range(20 * n_players):
		_place_group(rng, ctx, resources, center, 0, map_half_m, "tree", "wood", "pine_snow", 1, 0.0, 350.0, {"water": 5.0, "avoid": [["any", 4.0], ["settlement", 10.0]]})

	# --- Florestas "tundra forest": 15*players tentativas, 50-100 tiles, 3-7 blobs
	var forests: Array[Vector2] = []
	fail = 0
	for _t in range(15 * n_players):
		var fr: float = tiles_r.call(rng.randf_range(50.0, 100.0))
		var fp := Vector2(rng.randf_range(-half, half) * 0.92, rng.randf_range(-half, half) * 0.92)
		var ok := _height_at(heights, row, half, step, fp) > WATER_LEVEL + 0.6
		for b in bases:
			if fp.distance_to(Vector2(b.x, b.z)) < fr + 20.0 * k:
				ok = false
		for f in forests:
			if fp.distance_to(f) < fr * 2.0 + 25.0 * k * 0.4:
				ok = false
		for o in placed:
			if o["t"] != "tree" and fp.distance_to(o["p"]) < fr + 6.0 * k:
				ok = false
		if not ok:
			fail += 1
			if fail == 3:
				break
			continue
		fail = 0
		forests.append(fp)
		var blobs: int = rng.randi_range(3, 7)
		for _b in range(blobs):
			var bc_pos := fp + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, fr * 0.6)
			var br: float = fr * rng.randf_range(0.45, 0.7)
			_paint_patch(tile_types, heights, row, half, step, bc_pos, br, "forest")
			var trees: int = maxi(3, int(br * br / (2.4 * 2.4)))
			for _i in range(trees):
				var tp := bc_pos + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * br
				if _height_at(heights, row, half, step, tp) > WATER_LEVEL + 0.4:
					resources.append({"kind": "wood", "pos": Vector3(tp.x, 0.0, tp.y), "amount": 350.0, "variant": "pine_snow"})
					placed.append({"p": tp, "t": "tree"})

	# ================= MALHA / COLISÃO / ÁGUA =================
	_commit_tundra_terrain(terrain_root, heights, tile_types, half, step, arena_size, map_seed)

	# Pilhas de pedra decorativas (Rock Sandstone/Granite Big, 10*players) + pedras pequenas
	var deco := Node3D.new()
	deco.name = "TundraRocks"
	terrain_root.add_child(deco)
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.50, 0.49, 0.47)
	rock_mat.roughness = 0.95
	for _i in range(10 * n_players):
		var rp := _find_spot(rng, ctx, center, 0, map_half_m, {"water": 5.0, "avoid": [["rockpile", 30.0], ["settlement", 15.0], ["any", 6.0]]})
		if rp == Vector2.INF:
			continue
		placed.append({"p": rp, "t": "rockpile"})
		for _j in range(6):
			_add_rock(deco, rock_mat, heights, row, half, step, rp + Vector2.from_angle(rng.randf() * TAU) * rng.randf() * 4.0 * k, rng.randf_range(0.5, 1.2), rng)
	for _i in range(40 * n_players):
		var sp := _find_spot(rng, ctx, center, 0, map_half_m, {"water": 2.0, "avoid": [["any", 6.0]]})
		if sp != Vector2.INF:
			_add_rock(deco, rock_mat, heights, row, half, step, sp, rng.randf_range(0.15, 0.35), rng)

	# Caça solitária (lonely deer / deer2)
	for _i in range(n_players):
		if rng.randf() < 0.5:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "hunt", "food", "deer", rng.randi_range(3, 4), 1.0, 300.0, {"water": 10.0, "edge": true, "avoid": [["any", 6.0], ["settlement", 15.0], ["hunt", 20.0]]})
		else:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "hunt", "food", "caribou", 3, 1.0, 300.0, {"water": 10.0, "edge": true, "avoid": [["any", 6.0], ["settlement", 15.0], ["hunt", 20.0]]})
		if rng.randf() < 0.5:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "aurochs", "food", "aurochs", 1, 1.0, 700.0, {"water": 10.0, "edge": true, "avoid": [["any", 6.0], ["aurochs", 20.0], ["hunt", 20.0]]})
		else:
			_place_group(rng, ctx, resources, center, 0, map_half_m, "hunt", "food", "deer", 1, 0.0, 300.0, {"water": 10.0, "edge": true, "avoid": [["any", 6.0], ["hunt", 20.0]]})

	# Trigger "Snow_A": Render Snow 10% (repete a cada 60s no original -> neve contínua leve)
	_add_light_snow(terrain_root, arena_size)

	var settlements: Array[Vector3] = BiomeMapGenerator._build_neutral_settlements(
		terrain_root, arena_size, Color(0.65, 0.68, 0.72), p1_base, p2_base
	)

	var preset: Dictionary = OlympusRandomMapPresets.get_preset("tundra").duplicate()
	preset["relic_count"] = n_players  # rmPlaceObjectDefPerPlayer(relicID)
	return {
		"arena_size": arena_size,
		"player_base": p1_base,
		"enemy_base": p2_base,
		"resources": resources,
		"settlements": settlements,
		"preset": preset,
	}


# ---------- Utilitários de colocação (equivalentes às constraints do RMS) ----------

static func _find_spot(rng: RandomNumberGenerator, ctx: Dictionary, center: Vector2, dmin: float, dmax: float, rules: Dictionary) -> Vector2:
	var k: float = ctx["k"]
	var half: float = ctx["half"]
	var placed: Array = ctx["placed"]
	for _try in range(60):
		var p := center + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(dmin * k, dmax * k)
		var lim: float = half - (float(ctx["edge"]) if rules.get("edge", false) else 2.0)
		if absf(p.x) > lim or absf(p.y) > lim:
			continue
		if rules.has("water") and _near_water(p, float(rules["water"]) * k):
			continue
		var ok := true
		if rules.has("far_tc"):
			for b in ctx["bases"]:
				if p.distance_to(Vector2(b.x, b.z)) < float(rules["far_tc"]) * k:
					ok = false
		if ok:
			for rule in rules.get("avoid", []):
				var t: String = rule[0]
				var d: float = float(rule[1]) * k
				for o in placed:
					if (t == "any" or o["t"] == t or (t == "food" and o["t"] in ["food", "hunt", "aurochs", "bonus"]) or (t == "hunt" and o["t"] in ["hunt", "aurochs", "bonus"])) and p.distance_to(o["p"]) < d:
						ok = false
						break
				if not ok:
					break
		if ok:
			return p
	return Vector2.INF


static func _place_group(rng: RandomNumberGenerator, ctx: Dictionary, resources: Array[Dictionary], center: Vector2, dmin: float, dmax: float, tag: String, kind: String, variant: String, count: int, spread: float, amount: float, rules: Dictionary) -> Vector2:
	if count <= 0:
		return Vector2.INF
	var p := _find_spot(rng, ctx, center, dmin, dmax, rules)
	if p == Vector2.INF:
		return p
	_scatter(rng, ctx, resources, p, tag, kind, variant, count, spread, amount)
	return p


static func _scatter(rng: RandomNumberGenerator, ctx: Dictionary, resources: Array[Dictionary], p: Vector2, tag: String, kind: String, variant: String, count: int, spread: float, amount: float) -> void:
	var k: float = ctx["k"]
	for i in range(count):
		var q := p
		if i > 0 or spread > 0.0:
			q = p + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * maxf(spread, 1.0) * k
		if _near_water(q, 1.0):
			q = p
		resources.append({"kind": kind, "pos": Vector3(q.x, 0.0, q.y), "amount": amount, "variant": variant})
		ctx["placed"].append({"p": q, "t": tag})


static func _near_water(p: Vector2, margin: float) -> bool:
	if BiomeMapGenerator.get_height(p.x, p.y) < WATER_LEVEL + 0.25:
		return true
	if margin <= 0.0:
		return false
	for a in range(8):
		var q := p + Vector2.from_angle(float(a) * TAU / 8.0) * margin
		if BiomeMapGenerator.get_height(q.x, q.y) < WATER_LEVEL + 0.25:
			return true
	return false


static func _height_at(heights: PackedFloat32Array, row: int, half: float, step: float, p: Vector2) -> float:
	var gx: int = clampi(int(round((p.x + half) / step)), 0, row - 1)
	var gz: int = clampi(int(round((p.y + half) / step)), 0, row - 1)
	return heights[gz * row + gx]


static func _stamp_area(heights: PackedFloat32Array, types: PackedStringArray, row: int, half: float, step: float, c: Vector2, r: float, blob: FastNoiseLite, ttype: String, h: float, blend: float) -> void:
	var reach: int = int((r + blend) / step) + 2
	var gcx: int = int((c.x + half) / step)
	var gcz: int = int((c.y + half) / step)
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var gx := gcx + dx
			var gz := gcz + dz
			if gx < 0 or gz < 0 or gx >= row or gz >= row:
				continue
			var w := Vector2(-half + gx * step, -half + gz * step)
			var d: float = w.distance_to(c) + blob.get_noise_2d(w.x, w.y) * r * 0.35
			if d > r + blend:
				continue
			var t: float = clampf(1.0 - (d - r) / maxf(blend, 0.01), 0.0, 1.0) if d > r else 1.0
			t = t * t * (3.0 - 2.0 * t)
			var idx := gz * row + gx
			heights[idx] = maxf(heights[idx], h * t)
			if d < r:
				types[idx] = ttype


static func _dig_pond(heights: PackedFloat32Array, types: PackedStringArray, row: int, half: float, step: float, c: Vector2, r: float, blob: FastNoiseLite) -> void:
	var reach: int = int((r + 6.0) / step) + 2
	var gcx: int = int((c.x + half) / step)
	var gcz: int = int((c.y + half) / step)
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var gx := gcx + dx
			var gz := gcz + dz
			if gx < 0 or gz < 0 or gx >= row or gz >= row:
				continue
			var w := Vector2(-half + gx * step, -half + gz * step)
			var d: float = w.distance_to(c) + blob.get_noise_2d(w.x * 1.3, w.y * 1.3) * r * 0.45
			if d > r + 6.0:
				continue
			var t: float = clampf(1.0 - (d - (r - 3.0)) / 9.0, 0.0, 1.0)
			t = t * t * (3.0 - 2.0 * t)
			var idx := gz * row + gx
			heights[idx] = lerpf(heights[idx], -1.6, t)
			if d < r:
				types[idx] = "water"
			elif types[idx] == "rock":
				types[idx] = "shore"


static func _paint_patch(types: PackedStringArray, heights: PackedFloat32Array, row: int, half: float, step: float, c: Vector2, r: float, ttype: String) -> void:
	var reach: int = int(r / step) + 1
	var gcx: int = int((c.x + half) / step)
	var gcz: int = int((c.y + half) / step)
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var gx := gcx + dx
			var gz := gcz + dz
			if gx < 0 or gz < 0 or gx >= row or gz >= row:
				continue
			var idx := gz * row + gx
			if types[idx] == "water" or heights[idx] < WATER_LEVEL + 0.2:
				continue
			if Vector2(-half + gx * step, -half + gz * step).distance_to(c) <= r:
				types[idx] = ttype


static func _flatten(heights: PackedFloat32Array, row: int, half: float, step: float, c: Vector2, r: float, h: float) -> void:
	var reach: int = int((r * 1.6) / step) + 1
	var gcx: int = int((c.x + half) / step)
	var gcz: int = int((c.y + half) / step)
	for dz in range(-reach, reach + 1):
		for dx in range(-reach, reach + 1):
			var gx := gcx + dx
			var gz := gcz + dz
			if gx < 0 or gz < 0 or gx >= row or gz >= row:
				continue
			var d: float = Vector2(-half + gx * step, -half + gz * step).distance_to(c)
			var t: float = clampf(1.0 - (d - r) / (r * 0.6), 0.0, 1.0)
			var idx := gz * row + gx
			heights[idx] = lerpf(heights[idx], h, t * t * (3.0 - 2.0 * t))


static func _add_rock(parent: Node3D, mat: StandardMaterial3D, heights: PackedFloat32Array, row: int, half: float, step: float, p: Vector2, size: float, rng: RandomNumberGenerator) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = size
	sm.height = size * 1.3
	sm.radial_segments = 6
	sm.rings = 3
	mi.mesh = sm
	mi.material_override = mat
	mi.position = Vector3(p.x, _height_at(heights, row, half, step, p) + size * 0.25, p.y)
	mi.rotation = Vector3(rng.randf() * 0.4, rng.randf() * TAU, rng.randf() * 0.4)
	mi.scale = Vector3(rng.randf_range(0.8, 1.4), rng.randf_range(0.6, 1.0), rng.randf_range(0.8, 1.3))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _add_light_snow(root: Node3D, arena_size: float) -> void:
	var snow := CPUParticles3D.new()
	snow.name = "TundraSnow"
	snow.amount = 600  # Render Snow 10%: neve leve, barata para mobile
	snow.lifetime = 9.0
	snow.preprocess = 9.0
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(arena_size * 0.5, 1.0, arena_size * 0.5)
	snow.position = Vector3(0.0, 28.0, 0.0)
	snow.direction = Vector3(0.25, -1.0, 0.1)
	snow.spread = 12.0
	snow.gravity = Vector3(0.0, -0.6, 0.0)
	snow.initial_velocity_min = 2.0
	snow.initial_velocity_max = 3.2
	var qm := QuadMesh.new()
	qm.size = Vector2(0.14, 0.14)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sm.albedo_color = Color(1, 1, 1, 0.85)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.material = sm
	snow.mesh = qm
	root.add_child(snow)


static func _tundra_color(h: float, ttype: String) -> Color:
	var base: Color
	match ttype:
		"grass_a": base = Color(0.66, 0.66, 0.56)   # TundraGrassA: capim seco com neve
		"grass_b": base = Color(0.58, 0.55, 0.45)   # TundraGrassB: terra/capim marrom
		"forest": base = Color(0.48, 0.50, 0.44)    # chão de floresta de tundra
		_: base = Color(0.80, 0.81, 0.82)           # TundraRockA: rocha coberta de neve
	var shore := Color(0.62, 0.62, 0.60)
	var ice_bed := Color(0.32, 0.40, 0.46)
	if h > WATER_LEVEL + 1.2:
		return base
	if h > WATER_LEVEL:
		return shore.lerp(base, smoothstep(WATER_LEVEL, WATER_LEVEL + 1.2, h))
	return ice_bed.lerp(shore, smoothstep(WATER_LEVEL - 1.0, WATER_LEVEL, h))


static func _commit_tundra_terrain(terrain_root: Node3D, heights: PackedFloat32Array, types: PackedStringArray, half: float, step: float, arena_size: float, map_seed: int) -> void:
	var row: int = GRID_RES + 1
	var use_aom_tex: bool = AomTerrain.has_biome_textures("nordic_tundra")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz in range(GRID_RES):
		for gx in range(GRID_RES):
			var ids: Array[int] = [gz * row + gx, gz * row + gx + 1, (gz + 1) * row + gx + 1, gz * row + gx, (gz + 1) * row + gx + 1, (gz + 1) * row + gx]
			var cells: Array[Vector2i] = [Vector2i(gx, gz), Vector2i(gx + 1, gz), Vector2i(gx + 1, gz + 1), Vector2i(gx, gz), Vector2i(gx + 1, gz + 1), Vector2i(gx, gz + 1)]
			for n in range(6):
				var id: int = ids[n]
				var cl: Vector2i = cells[n]
				if use_aom_tex:
					st.set_color(AomTerrain.vertex_weights(types[id], heights[id], WATER_LEVEL))
				else:
					st.set_color(_tundra_color(heights[id], types[id]))
				st.set_uv(Vector2(float(cl.x) / float(GRID_RES), float(cl.y) / float(GRID_RES)))
				st.add_vertex(Vector3(-half + cl.x * step, heights[id], -half + cl.y * step))
	st.generate_normals()
	st.generate_tangents()

	var biome: Dictionary = PantheonCatalog.get_biome("nordic_tundra")
	var ground_mat: StandardMaterial3D = BiomeMapGenerator._make_terrain_material(biome, "nordic_tundra", map_seed)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D ground_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_tex = false;
uniform vec2 uv_scale = vec2(26.0, 26.0);
varying vec3 v_world_normal;
varying vec3 v_world_pos;
void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 tex = has_tex ? texture(ground_tex, UV * uv_scale).rgb : vec3(1.0);
	float lum = dot(tex, vec3(0.333));
	vec3 ground = COLOR.rgb * mix(0.82, 1.12, lum);
	float slope = 1.0 - clamp(v_world_normal.y, 0.0, 1.0);
	vec3 rock = vec3(0.42, 0.41, 0.40) * mix(0.85, 1.1, lum);
	float cliff = smoothstep(0.22, 0.45, slope);
	ALBEDO = mix(ground, rock, cliff);
	ROUGHNESS = 0.9;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	if ground_mat.albedo_texture != null:
		mat.set_shader_parameter("ground_tex", ground_mat.albedo_texture)
		mat.set_shader_parameter("has_tex", true)
	mat.set_shader_parameter("uv_scale", Vector2(ground_mat.uv1_scale.x, ground_mat.uv1_scale.y))

	var ground := MeshInstance3D.new()
	ground.name = "TerrainMesh"
	ground.mesh = st.commit()
	ground.material_override = AomTerrain.make_splat_material("nordic_tundra", map_seed) if use_aom_tex else mat
	terrain_root.add_child(ground)

	var body := StaticBody3D.new()
	body.name = "TerrainStaticBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var hs := HeightMapShape3D.new()
	hs.map_width = row
	hs.map_depth = row
	hs.map_data = heights
	col.shape = hs
	col.scale = Vector3(step, 1.0, step)
	body.add_child(col)
	terrain_root.add_child(body)

	# "Tundra Pool": plano único de água gelada no nível do mar
	var water := MeshInstance3D.new()
	water.name = "TundraPools"
	var plane := PlaneMesh.new()
	plane.size = Vector2(arena_size * 1.2, arena_size * 1.2)
	water.mesh = plane
	water.position = Vector3(0.0, WATER_LEVEL, 0.0)
	water.material_override = BiomeMapGenerator._make_water_material(biome, map_seed, "tundra pool")
	terrain_root.add_child(water)


## Gerador unificado para os 5 mapas especiais do AoM (Ghost Lake, Erebus, Oasis, Jotunheim, King of the Hill).
static func _build_special_map(
	map_id: String,
	terrain_root: Node3D,
	biome_id: String,
	arena_size: float,
	map_seed: int
) -> Dictionary:
	for child in terrain_root.get_children():
		child.queue_free()

	arena_size = maxf(arena_size, 274.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed
	var half: float = arena_size * 0.5
	var step: float = arena_size / float(GRID_RES)
	var row: int = GRID_RES + 1
	var total: int = row * row

	var heights := PackedFloat32Array()
	heights.resize(total)
	var tile_types := PackedStringArray()
	tile_types.resize(total)

	var base_h: float = 10.5 if map_id == "jotunheim" else 0.0
	heights.fill(base_h)
	tile_types.fill("grass")

	var blob := FastNoiseLite.new()
	blob.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	blob.frequency = 0.032
	blob.seed = map_seed + 41

	var p1 := Vector2(-arena_size * 0.27, arena_size * 0.24)
	var p2 := Vector2(arena_size * 0.27, -arena_size * 0.24)
	var has_water: bool = false
	var water_level: float = -0.45
	var sea_type: String = ""
	var eff_biome: String = biome_id

	match map_id:
		"ghost_lake":
			eff_biome = "nordic_tundra"
			# Lago central de gelo sólido navegável a pé (IceA/IceB em -1.0m, sem água aberta)
			_stamp_area(heights, tile_types, row, half, step, Vector2.ZERO, arena_size * 0.21, blob, "sand", -1.0, 0.55)
			_stamp_area(heights, tile_types, row, half, step, Vector2.ZERO, arena_size * 0.14, blob, "water", -1.0, 0.35)
		"erebus":
			eff_biome = "erebus_volcanic"
			has_water = true
			sea_type = "styx river"
			# Rio Estige central + platôs HadesCliff com rampas + manchas de lava
			for z_i in range(-5, 6):
				_dig_pond(heights, tile_types, row, half, step, Vector2(float(z_i) * 6.0, float(z_i) * 18.0), 14.0, blob)
			_stamp_area(heights, tile_types, row, half, step, p1, 30.0, blob, "grass", 4.5, 0.6)
			_stamp_area(heights, tile_types, row, half, step, p2, 30.0, blob, "grass", 4.5, 0.6)
			_paint_patch(tile_types, heights, row, half, step, Vector2(0.0, 0.0), 22.0, "dirt")
		"oasis":
			eff_biome = "nile_desert"
			has_water = true
			sea_type = "egyptian nile"
			# 4 núcleos de água no centro cercados por anéis de palmeiras
			for offset in [Vector2(-18, -18), Vector2(18, -18), Vector2(-18, 18), Vector2(18, 18)]:
				_dig_pond(heights, tile_types, row, half, step, offset, 15.0, blob)
				_paint_patch(tile_types, heights, row, half, step, offset, 26.0, "forest")
		"jotunheim":
			eff_biome = "nordic_tundra"
			# Mapa elevado com 2 vales escavados e passagem central conectando os jogadores
			_stamp_area(heights, tile_types, row, half, step, p1, 44.0, blob, "grass", 0.5, 0.65)
			_stamp_area(heights, tile_types, row, half, step, p2, 44.0, blob, "grass", 0.5, 0.65)
			for t in range(1, 10):
				var mid: Vector2 = p1.lerp(p2, float(t) / 10.0)
				_stamp_area(heights, tile_types, row, half, step, mid, 20.0, blob, "dirt", 0.5, 0.5)
		"king_of_the_hill":
			# Morro central elevado para o Plenty Vault
			_stamp_area(heights, tile_types, row, half, step, Vector2.ZERO, 28.0, blob, "dirt", 5.5, 0.65)
		"mediterranean", "midgard", "archipelago", "team_migration", "vinlandsaga":
			eff_biome = "mediterranean" if map_id == "mediterranean" else "nordic_tundra"
			has_water = true
			sea_type = "mediterranean sea" if map_id == "mediterranean" else "norwegian sea"
			_dig_pond(heights, tile_types, row, half, step, Vector2.ZERO, arena_size * (0.28 if map_id == "mediterranean" else 0.34), blob)
			_stamp_area(heights, tile_types, row, half, step, p1, 36.0, blob, "grass", 1.5, 0.6)
			_stamp_area(heights, tile_types, row, half, step, p2, 36.0, blob, "grass", 1.5, 0.6)
		"river_nile", "highland":
			eff_biome = "nile_desert" if map_id == "river_nile" else "mediterranean"
			has_water = true
			sea_type = "egyptian nile" if map_id == "river_nile" else "greek river"
			for z_i in range(-6, 7):
				_dig_pond(heights, tile_types, row, half, step, Vector2(sin(float(z_i)) * 8.0, float(z_i) * 18.0), 14.0, blob)
		"valley_of_kings":
			eff_biome = "nile_desert"
			heights.fill(9.0)
			_stamp_area(heights, tile_types, row, half, step, p1, 44.0, blob, "sand", 0.5, 0.65)
			_stamp_area(heights, tile_types, row, half, step, p2, 44.0, blob, "sand", 0.5, 0.65)
			for t in range(1, 10):
				_stamp_area(heights, tile_types, row, half, step, p1.lerp(p2, float(t) / 10.0), 22.0, blob, "dirt", 0.5, 0.5)
		"savannah", "watering_hole", "marsh":
			eff_biome = "rainforest" if map_id == "marsh" else "nile_desert"
			has_water = true
			sea_type = "marsh pool" if map_id == "marsh" else "savannah water hole"
			_dig_pond(heights, tile_types, row, half, step, Vector2.ZERO, 20.0, blob)
		_:
			# Alfheim, Anatolia, Sea of Worms, Sudden Death, The Unknown, Nomad
			if map_id in ["alfheim", "sudden_death"]:
				eff_biome = "nordic_tundra"
			elif map_id in ["sea_of_worms"]:
				eff_biome = "nile_desert"

	_flatten(heights, row, half, step, p1, 18.0, _height_at(heights, row, half, step, p1))
	_flatten(heights, row, half, step, p2, 18.0, _height_at(heights, row, half, step, p2))

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var use_aom_tex: bool = AomTerrain.has_biome_textures(eff_biome)
	for gz in range(row):
		for gx in range(row):
			var wx: float = -half + float(gx) * step
			var wz: float = -half + float(gz) * step
			var idx: int = gz * row + gx
			var h: float = heights[idx]
			var ttype: String = tile_types[idx]
			st.set_color(AomTerrain.vertex_weights(ttype, h, water_level if has_water else -99.0) if use_aom_tex else _tile_color(ttype))
			st.set_uv(Vector2(float(gx) / float(GRID_RES), float(gz) / float(GRID_RES)) * 18.0)
			st.add_vertex(Vector3(wx, h, wz))
	for gz in range(GRID_RES):
		for gx in range(GRID_RES):
			var i0: int = gz * row + gx
			var i1: int = i0 + 1
			var i2: int = (gz + 1) * row + gx
			var i3: int = i2 + 1
			st.add_index(i0); st.add_index(i1); st.add_index(i2)
			st.add_index(i1); st.add_index(i3); st.add_index(i2)
	st.generate_normals()

	var ground := MeshInstance3D.new()
	ground.name = "TerrainMesh"
	ground.mesh = st.commit()
	ground.material_override = AomTerrain.make_splat_material(eff_biome, map_seed) if use_aom_tex else null
	terrain_root.add_child(ground)

	var body := StaticBody3D.new()
	body.name = "TerrainStaticBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var hs := HeightMapShape3D.new()
	hs.map_width = row
	hs.map_depth = row
	hs.map_data = heights
	col.shape = hs
	col.scale = Vector3(step, 1.0, step)
	body.add_child(col)
	terrain_root.add_child(body)

	if has_water:
		var water := MeshInstance3D.new()
		water.name = "WaterPlane"
		var plane := PlaneMesh.new()
		plane.size = Vector2(arena_size * 1.2, arena_size * 1.2)
		water.mesh = plane
		water.position = Vector3(0.0, water_level, 0.0)
		water.material_override = BiomeMapGenerator._make_water_material({"water_color": Color(0.12, 0.35, 0.55)}, map_seed, sea_type)
		terrain_root.add_child(water)

	var p1_y: float = _height_at(heights, row, half, step, p1)
	var p2_y: float = _height_at(heights, row, half, step, p2)
	var resources: Array[Dictionary] = []
	var ctx := {"heights": heights, "types": tile_types, "row": row, "half": half, "step": step, "arena_size": arena_size, "p1": p1, "p2": p2, "k": 1.0, "placed": [], "edge": 10.0}

	# Recursos específicos por mapa (baseados nos .xs originais)
	match map_id:
		"erebus":
			# erebus.xs: startingGoldID (Gold mine small, 25-30m), closeBoarID (boar 3-5, 16-24m)
			# mediumGoldID (Gold mine, 40-60m), mediumBoarID (boar 2-4, 70-90m)
			# farGoldID (Gold mine, 80-150m), bonusHuntableID (boar 3-6 anywhere)
			# farPredatorID (serpent 2-4, 50-100m), farPredator2ID (shade of erebus 2-4, 50-100m)
			# stragglerTreeID (pine dead, 12-15m), randomTreeID (pine dead anywhere)
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 16.0, 24.0, "food", "food", "boar", rng.randi_range(3, 5), 4.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine_dead", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium/far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 70.0, 90.0, "food", "food", "boar", rng.randi_range(2, 4), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far gold
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
			# bonus huntable (boar) + predators
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "boar", rng.randi_range(3, 6), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# serpents and shades
			for i in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "serpent", rng.randi_range(2, 4), 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "shade_of_erebus", rng.randi_range(2, 4), 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random pine dead trees
			for i in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "pine_dead", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})

		"tundra":
			# tundra.xs já tem implementação dedicada em _build_tundra (mais fiel)
			# Aqui apenas recursos genéricos de fallback
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "caribou", 6, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "goat", rng.randi_range(6, 8), 5.0, 100.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water})

		"ghost_lake":
			# ghost lake.xs: startingGold (20-25m), closegoats (2-5, 25-30m), closeBerries (4-8, 20-25m)
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "goat", rng.randi_range(2, 5), 2.0, 100.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", rng.randi_range(4, 8), 2.5, 200.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water})

		"oasis":
			# oasis.xs: closeGold (15-25m?), closeGoats, closeBerries, etc.
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 15.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 30.0, "food", "food", "goat", rng.randi_range(4, 6), 2.0, 100.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", rng.randi_range(6, 10), 2.5, 200.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water})

		"valley_of_kings":
			# valley of kings.xs: similar to acropolis but desert
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 15.0, 26.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 15.0, 26.0, "food", "food", "goat", 2, 2.0, 100.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "acacia", 1, 0.0, 350.0, {"avoid_water": has_water})

		"highland":
			# highland.xs: startingGold 20-25m, closePigs (cow 3, 25-30m), closeGazelle (deer 6-8, 25-30m)
			# closeHippo (water buffalo 2-3, 30-50m), mediumGold 40-60m, mediumPigs (cow 2-3, 50-70m)
			# mediumGazelle (deer 6-10, 40-80m), farGold 80-100m, farPigs (cow 1-2, 80-150m)
			# bonusHuntable (water buffalo/deer/hippo), bonusHuntable2 (hippo/water buffalo/deer), bonusHuntable3 (boar/deer/water buffalo)
			# farPredator (bear), farCrocs (bear), farCrane (crowned crane 6-8), fish in river
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "cow", 3, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "deer", rng.randi_range(6, 8), 4.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "water_buffalo", rng.randi_range(2, 3), 2.0, 500.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "cow", rng.randi_range(2, 3), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 40.0, 80.0, "food", "food", "deer", rng.randi_range(6, 10), 6.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 100.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "cow", rng.randi_range(1, 2), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable (3 tiers)
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "water_buffalo", 2, 2.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.75:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "deer", rng.randi_range(5, 6), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "hippo", rng.randi_range(3, 5), 3.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable 2
			for base_p in [p1, p2]:
				var bonus_chance2 := rng.randf()
				if bonus_chance2 < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "hippo", 2, 2.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance2 < 0.75:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "water_buffalo", rng.randi_range(3, 4), 3.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "deer", rng.randi_range(6, 9), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable 3
			for base_p in [p1, p2]:
				var bonus_chance3 := rng.randf()
				if bonus_chance3 < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "boar", 3, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance3 < 0.75:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "deer", rng.randi_range(4, 6), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "water_buffalo", 4, 3.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", rng.randi_range(1, 2), 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# crocodiles
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", rng.randi_range(1, 2), 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# cranes near water
			for _iteration: int in range(rng.randi_range(6, 8)):
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 150.0, "food", "food", "crowned_crane", 1, 3.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# fish in river (greek river)
			for _iteration: int in range(4):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "fish", 1, 0.0, 400.0, {"avoid_water": false})

		"jotunheim":
			# jotunheim.xs: startingGold 20-25m, closeCows 2 (25-30m), closeChickens 4-12 (20-25m)
			# closeBerries 3-9 (20-25m), closeHuntable (deer 6 / caribou 4 / elk 5 at 30-50m)
			# stragglerTree (pine_snow 12-15m), mediumGold 50-70m, mediumDeer (deer 6-8, 60-80m)
			# farGold (80-150m), farCows (cow 2, 80-150m), farPredator (wolf 3, 50-100m)
			# farPredator2 (bear 2, 50-100m), bonusHuntable (deer/elk/caribou), bonusHuntable2 (deer/elk/caribou)
			# randomTree (pine_snow anywhere), hawks
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "cow", 2, 2.0, 300.0, {"avoid_water": has_water})
				var berry_chance := rng.randf()
				var num_chicken: int = 8
				var num_berry: int = 6
				if berry_chance < 0.25:
					num_chicken = 4
					num_berry = 3
				elif berry_chance >= 0.75:
					num_chicken = 12
					num_berry = 9
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", num_chicken, 2.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", num_berry, 2.0, 200.0, {"avoid_water": has_water})
				var hunt_chance := rng.randf()
				if hunt_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "deer", 6, 2.0, 300.0, {"avoid_water": has_water})
				elif hunt_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "caribou", 4, 2.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "elk", 5, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "deer", rng.randi_range(6, 8), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "cow", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "wolf", 3, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable (2)
			for _iteration: int in range(2):
				var bonus_chance := rng.randf()
				if bonus_chance < 0.3:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "deer", 6, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.6:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "elk", 4, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "caribou", 4, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# hawks
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "hawk", 1, 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"marsh":
			# marsh.xs: startingGold 20-25m, closePigs (pig 4, 25-30m), closeGazelle (deer 6-8, 25-30m)
			# closeHippo (hippo 2-3 / water buffalo 2, 30-50m), mediumGold 40-60m
			# mediumPigs (pig 2-3, 50-70m), mediumGazelle (deer 6-10, 40-80m)
			# mediumZebra (deer 6-10, 40-80m), farGold 80-100m, bonusGold 90-180m
			# farPigs (pig 1-2, 80-150m), farPredator (crocodile 1-2, 50-100m)
			# farCrocs (crocodile 1-2, 50-100m), farCrane (crowned crane 6-8, 50-150m)
			# bonusHuntable (water buffalo/deer/hippo), bonusHuntable2 (hippo/water buffalo/deer)
			# bonusHuntable3 (boar/water buffalo/crane), bonusHuntable4 (boar/water buffalo/crane)
			# farHawk (1), randomTree (pine), relics
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "pig", 4, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "deer", rng.randi_range(6, 8), 4.0, 300.0, {"avoid_water": has_water})
				var hippo_chance := rng.randf()
				if hippo_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 2, 1.0, 500.0, {"avoid_water": has_water})
				elif hippo_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 3, 4.0, 500.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "water_buffalo", 2, 1.0, 500.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "pig", rng.randi_range(2, 3), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 40.0, 80.0, "food", "food", "deer", rng.randi_range(6, 10), 6.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 40.0, 80.0, "food", "food", "deer", rng.randi_range(6, 10), 8.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 100.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 90.0, 180.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "pig", rng.randi_range(1, 2), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "crocodile", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "crocodile", 2, 2.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far crocs
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "crocodile", rng.randi_range(1, 2), 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# cranes
			for _iteration: int in range(rng.randi_range(6, 8)):
				_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 150.0, "food", "food", "crowned_crane", 1, 3.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable (4 tiers)
			for _iteration: int in range(4):
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "water_buffalo", 2, 2.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.75:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "deer", rng.randi_range(5, 6), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "hippo", rng.randi_range(3, 5), 3.0, 500.0, {"avoid_water": has_water, "far_tc": 70.0})
			# hawks
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "hawk", 1, 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees (pine)
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "pine", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})

		"mediterranean":
			# mediterranean.xs: startingGold 20-25m, closePigs (pig 2-4, 25-30m)
			# closeChickens (chicken 6-10 OR berries 4-6, 20-25m), closeBoar (boar 1-3 OR aurochs 1-2, 30-50m)
			# stragglerTree (oak 12-15m), mediumGold 40-60m, mediumPigs (pig 2, 50-70m)
			# player fish (mahi 3 near shore), farGold 70-160m, farPigs (pig 2, 80-150m)
			# farPredator (lion 2 OR bear 1, 50-100m), farBerries (10 anywhere)
			# bonusHuntable (boar 2-3 OR deer 6-8 OR aurochs 1-3), randomTree (oak anywhere), hawks
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "pig", rng.randi_range(2, 4), 2.0, 300.0, {"avoid_water": has_water})
				var chickens_chance := rng.randf()
				if chickens_chance < 0.8:
					_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", rng.randi_range(6, 10), 5.0, 50.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", rng.randi_range(4, 6), 4.0, 200.0, {"avoid_water": has_water})
				var boar_chance := rng.randf()
				if boar_chance < 0.7:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", rng.randi_range(1, 3), 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "aurochs", rng.randi_range(1, 2), 2.0, 700.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "fish", 3, 10.0, 400.0, {"avoid_water": false})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 70.0, 160.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "lion", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# berries far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", 10, 4.0, 550.0, {"avoid_water": has_water})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "boar", rng.randi_range(2, 3), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.8:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "deer", rng.randi_range(6, 8), 8.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "aurochs", rng.randi_range(1, 3), 4.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# hawks
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "hawk", 1, 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"midgard":
			# midgard.xs: startingGold 20-25m, closeCows (cow 0-1, 25-30m)
			# closeBerries 4-7 OR 2-3 (20-25m), closeBoar 2 OR 1 (30-50m)
			# stragglerTree (pine_snow 12-15m), fish salmon 3 near shore
			# mediumGold 40-60m, mediumDeer 4-8 (60-80m), mediumWalrus 3-6 (50-120m near shore)
			# farGold 80-150m, farCow 1-2 (80-150m), predator wolf 2 OR bear 1 (50-100m)
			# bonusHuntable elk 4-9 OR caribou 4-9, bonusWalrus walrus 2-5
			# randomTree (pine_snow anywhere), hawks
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "cow", rng.randi_range(0, 1), 0.0, 300.0, {"avoid_water": has_water})
				var berries_chance := rng.randf()
				if berries_chance < 0.8:
					_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", rng.randi_range(4, 7), 4.0, 200.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", rng.randi_range(2, 3), 2.0, 200.0, {"avoid_water": has_water})
				var boar_chance := rng.randf()
				if boar_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 2, 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 1, 4.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "fish", 3, 10.0, 400.0, {"avoid_water": false})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "deer", rng.randi_range(4, 8), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 120.0, "food", "food", "walrus", rng.randi_range(3, 6), 8.0, 300.0, {"avoid_water": false, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "cow", rng.randi_range(1, 2), 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "wolf", 2, 2.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 1, 1.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elk", rng.randi_range(4, 9), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "caribou", rng.randi_range(4, 9), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus walrus
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 60.0, 150.0, "food", "food", "walrus", rng.randi_range(2, 5), 8.0, 300.0, {"avoid_water": false, "far_tc": 70.0})
			# random trees
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# hawks
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "hawk", 1, 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"savannah":
			# savannah.xs: startingGold 20-25m, closeGoats 1-3 (25-30m)
			# closeChickens 6-12 OR berries 4-8 (20-25m), closeHuntable (zebra/gazelle OR rhinoceros, 30-50m)
			# stragglerTree (savannah tree 12-15m), mediumGold 40-60m
			# mediumGoats 0-3 (50-70m), mediumDeer (gazelle 3-9 OR giraffe 3-9, 60-80m)
			# farGold 80-150m, farGoats 1-2 (80-150m), predator lion 2 OR hyena 3 (50-100m)
			# farBerries 10 anywhere, bonusHuntable (zebra+giraffe OR zebra OR giraffe)
			# bonusHuntable2 (elephant OR rhinoceros), randomTree (savannah tree anywhere)
			# monkeys baboon 4-12, hawks vulture
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "goat", rng.randi_range(1, 3), 2.0, 100.0, {"avoid_water": has_water})
				var chickens_chance := rng.randf()
				if chickens_chance < 0.8:
					_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", rng.randi_range(6, 12), 5.0, 50.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", rng.randi_range(4, 8), 4.0, 200.0, {"avoid_water": has_water})
				var hunt_chance := rng.randf()
				if hunt_chance < 0.1:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "zebra", rng.randi_range(3, 5), 3.0, 300.0, {"avoid_water": has_water})
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "gazelle", rng.randi_range(2, 6), 4.0, 300.0, {"avoid_water": has_water})
				elif hunt_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "zebra", rng.randi_range(2, 3), 2.0, 300.0, {"avoid_water": has_water})
				elif hunt_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "rhinoceros", 1, 2.0, 700.0, {"avoid_water": has_water})
				elif hunt_chance < 0.9:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "rhinoceros", 2, 2.0, 700.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "rhinoceros", 4, 2.0, 700.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "savannah_tree", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "goat", rng.randi_range(0, 3), 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
				var medium_deer_chance := rng.randf()
				if medium_deer_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "gazelle", rng.randi_range(3, 9), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "giraffe", rng.randi_range(3, 9), 4.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "goat", rng.randi_range(1, 2), 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "lion", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "hyena", 3, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# berries far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", 10, 4.0, 550.0, {"avoid_water": has_water})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.2:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "zebra", rng.randi_range(2, 4), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "giraffe", rng.randi_range(0, 2), 3.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "zebra", rng.randi_range(4, 6), 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.9:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "giraffe", rng.randi_range(3, 4), 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "gazelle", rng.randi_range(4, 7), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable 2
			for base_p in [p1, p2]:
				var bonus_chance2 := rng.randf()
				if bonus_chance2 < 0.1:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elephant", 3, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance2 < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elephant", 2, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance2 < 0.9:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "rhinoceros", 2, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "rhinoceros", 4, 4.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "savannah_tree", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# monkeys baboon
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "baboon", rng.randi_range(4, 12), 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# hawks vulture
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "vulture", 1, 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"vinlandsaga":
			# vinlandsaga.xs: stragglerTree (pine_snow 0-25m), startingGold 0-20m
			# closeBerries 4-6 (0-20m), farSettlement anywhere, farGold anywhere
			# farPigs 2 anywhere, farPredator (wolf 2 OR bear 1), skraelings 3-5
			# bonusHuntable (boar 2 OR deer 6), bonusHuntable2 (elk 5 OR 7)
			# fish salmon 3, randomTree (oak anywhere), relics
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, 20.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 0.0, 25.0, "wood", "wood", "pine_snow", 1, 0.0, 350.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 0.0, 20.0, "food", "food", "berry_bush", rng.randi_range(4, 6), 4.0, 200.0, {"avoid_water": has_water})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "predator", "predator", "wolf", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "predator", "predator", "bear", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# skraelings
			_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "skraeling", rng.randi_range(3, 5), 3.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "boar", 2, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "deer", 6, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable 2
			for base_p in [p1, p2]:
				var bonus_chance2 := rng.randf()
				if bonus_chance2 < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elk", 5, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elk", 7, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# fish salmon
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "fish", 3, 10.0, 400.0, {"avoid_water": false})
			# random trees oak
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})

		"alfheim":
			# alfheim.xs: startingGold 20-25m, closeCows 2-4 (20-25m)
			# closeChickens BerryNum 6-10 (25-30m), closeBerries BerryNum 6-10 (30-35m)
			# closeElk 3-5 OR 2 (30-50m), stragglerTree (pine 12-15m)
			# mediumGold 40-60m, mediumCow 1-2 (50-100m), mediumDeer 2-8 (60-80m)
			# farGold 80-150m, farCow 1-2 (80-150m), predator wolf 2-4 OR bear 2 (50-100m)
			# bonusHuntable elk 2-8 OR caribou 2-6 OR aurochs 2-3
			# randomTree (pine anywhere), hawks
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "cow", rng.randi_range(2, 4), 2.0, 300.0, {"avoid_water": has_water})
				var berry_num := rng.randi_range(6, 10)
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "chicken", berry_num, 5.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 30.0, 35.0, "food", "food", "berry_bush", berry_num, 4.0, 200.0, {"avoid_water": has_water})
				var elk_chance := rng.randf()
				if elk_chance < 0.75:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "elk", rng.randi_range(3, 5), 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "elk", 2, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 100.0, "food", "food", "cow", rng.randi_range(1, 2), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "deer", rng.randi_range(2, 8), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "cow", rng.randi_range(1, 2), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "wolf", rng.randi_range(2, 4), 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.33:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elk", rng.randi_range(2, 8), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				elif bonus_chance < 0.66:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "caribou", rng.randi_range(2, 6), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "aurochs", rng.randi_range(2, 3), 4.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees pine
			for _iteration: int in range(20 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "pine", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# hawks
			for _iteration: int in range(2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "hawk", 1, 0.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"anatolia":
			# anatolia.xs: startingGold 20-25m, closeGoats 2-5 (25-30m)
			# closeChickens 4-12 OR berries 3-9 (20-25m), closeBoar 3/4/1 (30-50m)
			# stragglerTree (pine 12-15m), mediumGoats 2 (50-80m)
			# farGold anywhere, farGoats 2 (80-150m)
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "goat", rng.randi_range(2, 5), 2.0, 100.0, {"avoid_water": has_water})
				var num_chicken := 0; var num_berry := 0
				var berry_chance := rng.randf()
				if berry_chance < 0.25:
					num_chicken = 4; num_berry = 3
				elif berry_chance < 0.75:
					num_chicken = 8; num_berry = 6
				else:
					num_chicken = 12; num_berry = 9
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", num_chicken, 2.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", num_berry, 2.0, 200.0, {"avoid_water": has_water})
				var boar_chance := rng.randf()
				if boar_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 3, 4.0, 300.0, {"avoid_water": has_water})
				elif boar_chance < 0.9:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 4, 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 1, 4.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 50.0, 80.0, "food", "food", "goat", 2, 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "goat", 2, 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})

		"king_of_the_hill":
			# king of the hill.xs: terreno variável (greek/egyptian/norse), Plenty Vault no centro
			# Recursos básicos perto das bases (próximo ao acropolis mediterranean)
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "goat", rng.randi_range(2, 5), 2.0, 100.0, {"avoid_water": has_water})
				var num_chicken := 0; var num_berry := 0
				var berry_chance := rng.randf()
				if berry_chance < 0.25:
					num_chicken = 4; num_berry = 3
				elif berry_chance < 0.75:
					num_chicken = 8; num_berry = 6
				else:
					num_chicken = 12; num_berry = 9
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", num_chicken, 2.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", num_berry, 2.0, 200.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium/far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 160.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "berry_bush", rng.randi_range(6, 10), 4.0, 550.0, {"avoid_water": has_water})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "lion", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"nomad":
			# nomad.xs: sem TC inicial, aldeões começam soltos
			# farGold 80-150m x2, farGoats 2 (80-150m), farBerries 10 (anywhere)
			# bonusHuntable zebra 5-8 OR giraffe 3-5
			# bonusHuntable2 elephant 2 OR rhinoceros 2
			# randomTree palm + oak anywhere
			# monkeys baboon 8 anywhere
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "goat", 2, 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# berries far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", 10, 4.0, 550.0, {"avoid_water": has_water})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "zebra", rng.randi_range(5, 8), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "giraffe", rng.randi_range(3, 5), 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable 2
			for base_p in [p1, p2]:
				var bonus_chance2 := rng.randf()
				if bonus_chance2 < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elephant", 2, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "rhinoceros", 2, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees palm + oak
			for _iteration: int in range(10 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# monkeys baboon
			for _iteration: int in range(8 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "baboon", 1, 2.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})

		"river_nile":
			# river nile.xs: startingGold 34-40m, closeGoats 2 (20-25m)
			# closeChickens 5-9 (20-25m), closeHippo 1-2 OR rhinoceros 1 (30-50m)
			# stragglerTree (palm 12-15m), mediumGold 40-60m
			# mediumGoats 2 (50-70m), mediumGazelle 6-10 (40-80m), mediumZebra 6-10 (40-80m)
			# farGold 70-160m, farBerries random 6-10 (anywhere)
			# bonusHuntable boar 1-3 OR elk 2-8
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 34.0, 40.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "goat", 2, 2.0, 100.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", rng.randi_range(5, 9), 5.0, 50.0, {"avoid_water": has_water})
				var hippo_chance := rng.randf()
				if hippo_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 1, 1.0, 500.0, {"avoid_water": has_water})
				elif hippo_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 2, 4.0, 500.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "rhinoceros", 1, 1.0, 700.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "goat", 2, 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 40.0, 80.0, "food", "food", "gazelle", rng.randi_range(6, 10), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 40.0, 80.0, "food", "food", "zebra", rng.randi_range(6, 10), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 70.0, 160.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
			# berries far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", rng.randi_range(6, 10), 4.0, 550.0, {"avoid_water": has_water})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "boar", rng.randi_range(1, 3), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elk", rng.randi_range(2, 8), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})

		"sea_of_worms":
			# sea of worms.xs: startingGold 20-25m, closeChickens 5-8 (15-20m)
			# closeBerries 6 (15-20m), closeBoar 1-3 (30-50m)
			# stragglerTree (pine 12-15m), mediumGold 40-60m
			# farGold 70-160m, bonusGold anywhere
			# farPredator bear 1 OR polar bear 1 (50-100m)
			# farBerries random 6-10 (anywhere)
			# bonusHuntable boar 1-3 OR elk 2-8
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 15.0, 20.0, "food", "food", "chicken", rng.randi_range(5, 8), 5.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 15.0, 20.0, "food", "food", "berry_bush", 6, 4.0, 200.0, {"avoid_water": has_water})
				var boar_chance := rng.randf()
				if boar_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 1, 4.0, 300.0, {"avoid_water": has_water})
				elif boar_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 2, 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 3, 6.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "pine", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 70.0, 160.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "polar_bear", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
			# berries far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", rng.randi_range(6, 10), 4.0, 550.0, {"avoid_water": has_water})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "boar", rng.randi_range(1, 3), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elk", rng.randi_range(2, 8), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})

		"team_migration":
			# team migration.xs: startingGold 34-40m, closePigs 2 (20-25m)
			# closeChickens 4-12 OR berries 3-9 (20-25m), closeBoar/hippo 2-4 (30-50m)
			# stragglerTree (palm 12-15m), mediumGold 28-65m
			# mediumPigs 2 (50-70m), farGold 80-150m x2
			# farGoats 2 (80-150m), farBerries 10 (anywhere)
			# bonusHuntable zebra 5-8 OR giraffe 3-5
			# bonusHuntable2 elephant 2 OR rhinoceros 2
			# randomTree palm + oak anywhere
			# monkeys baboon 8 anywhere
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 34.0, 40.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "pig", 2, 2.0, 300.0, {"avoid_water": has_water})
				var num_chicken := 0; var num_berry := 0
				var berry_chance := rng.randf()
				if berry_chance < 0.25:
					num_chicken = 4; num_berry = 3
				elif berry_chance < 0.75:
					num_chicken = 8; num_berry = 6
				else:
					num_chicken = 12; num_berry = 9
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", num_chicken, 2.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", num_berry, 2.0, 200.0, {"avoid_water": has_water})
				var hippo_chance := rng.randf()
				if hippo_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 2, 4.0, 500.0, {"avoid_water": has_water})
				elif hippo_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 3, 4.0, 500.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 4, 6.0, 500.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 28.0, 65.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "goat", 2, 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# berries far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", 10, 4.0, 550.0, {"avoid_water": has_water})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "zebra", rng.randi_range(5, 8), 3.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "giraffe", rng.randi_range(3, 5), 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable 2
			for base_p in [p1, p2]:
				var bonus_chance2 := rng.randf()
				if bonus_chance2 < 0.5:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "elephant", 2, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "rhinoceros", 2, 2.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# random trees palm + oak
			for _iteration: int in range(10 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "tree", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water, "far_tc": 70.0})
			# monkeys baboon
			for _iteration: int in range(8 * 2):
				_place_group(rng, ctx, resources, Vector2.ZERO, 0.0, arena_size * 0.5, "food", "food", "baboon", 1, 2.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})

		"archipelago":
			# archipelago.xs: startingGold 20-25m, closePigs 2 (25-30m)
			# closeChickens 7-10 (20-25m), closeBoar 1-3 (30-50m)
			# stragglerTree (palm 12-15m), mediumGold 50-65m, mediumPigs 2 (50-70m)
			# farGold anywhere, farBerries random anywhere
			# predators lion/bear
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "pig", 2, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", rng.randi_range(7, 10), 5.0, 50.0, {"avoid_water": has_water})
				var boar_chance := rng.randf()
				if boar_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 1, 4.0, 300.0, {"avoid_water": has_water})
				elif boar_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 2, 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "boar", 3, 6.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 50.0, 65.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", rng.randi_range(6, 10), 4.0, 550.0, {"avoid_water": has_water})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "lion", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "bear", 1, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		"watering hole":
			# watering hole.xs: startingGold 20-25m, closePigs 0-2 (25-30m)
			# closeGazelle 3-8 (25-30m), closeHippo 2-3 OR rhinoceros 2 (30-50m)
			# stragglerTree (savannah tree 12-15m), mediumGold 40-60m
			# mediumPigs 2-3 (50-70m)
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "pig", rng.randi_range(0, 2), 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "gazelle", rng.randi_range(3, 8), 4.0, 300.0, {"avoid_water": has_water})
				var hippo_chance := rng.randf()
				if hippo_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 2, 1.0, 500.0, {"avoid_water": has_water})
				elif hippo_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "hippo", 3, 4.0, 500.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "rhinoceros", 2, 1.0, 700.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "savannah_tree", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "pig", rng.randi_range(2, 3), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})

		_:
			# Fallback genérico para outros mapas
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 14.0, 22.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 20.0, "food", "food", "berry_bush", 4, 2.5, 150.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 18.0, 28.0, "wood", "wood", "pine" if eff_biome == "nordic_tundra" else "oak", 10, 4.5, 150.0, {"avoid_water": has_water})

		"sudden_death":
			# sudden death.xs: Citadel Center no lugar do TC
			# startingGold 15-28m, closeGoats 2 (15-30m)
			# closeChickens 9-12 (20-25m), closeElk 4/6/7 (25-35m)
			# stragglerTree (oak 12-15m), farGold 70-160m, farGoats 2 (80-150m)
			# bonusHuntable boar 3 OR deer 7 (80-160m)
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 15.0, 28.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 15.0, 30.0, "food", "food", "goat", 2, 2.0, 100.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", rng.randi_range(9, 12), 4.0, 50.0, {"avoid_water": has_water})
				var elk_chance := rng.randf()
				if elk_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 25.0, 35.0, "food", "food", "elk", 4, 2.0, 700.0, {"avoid_water": has_water})
				elif elk_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 25.0, 35.0, "food", "food", "elk", 6, 2.0, 700.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 25.0, 35.0, "food", "food", "elk", 7, 2.0, 700.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "oak", 1, 0.0, 350.0, {"avoid_water": has_water})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 70.0, 160.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "goat", 2, 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
			# bonus huntable
			for base_p in [p1, p2]:
				var bonus_chance := rng.randf()
				if bonus_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 80.0, 160.0, "food", "food", "boar", 3, 2.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 80.0, 160.0, "food", "food", "deer", 7, 6.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})

		"the_unknown":
			# the unknown.xs: terreno variável (greek/egyptian/norse)
			# startingGold 20-25m, closePigs 1-3/4-5 (25-30m)
			# closeChickens berryNum*4 (20-25m), closeBerries berryNum*3 (20-25m)
			# closeBoar/deer/hippo/zebra/giraffe (25-50m) - varia por terreno
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				var animal_num := rng.randi_range(1, 5)
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "pig", animal_num, 2.0, 300.0, {"avoid_water": has_water})
				var berry_num := rng.randi_range(1, 3)
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", berry_num * 4, 5.0, 50.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "berry_bush", berry_num * 3, 4.0, 200.0, {"avoid_water": has_water})
				var hunt_chance := rng.randf()
				if hunt_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 25.0, 50.0, "food", "food", "boar", rng.randi_range(1, 3), 4.0, 300.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 25.0, 50.0, "food", "food", "deer", rng.randi_range(4, 6), 4.0, 300.0, {"avoid_water": has_water})

		"islands":
			# islands.xs: startingGold 2 mines (20-25m), closePigs 2 (25-30m)
			# closeChickens 7-10 (20-25m), closeWaterBuffalo 1-3 (30-50m)
			# stragglerTree palm (12-15m), mediumGold 2 mines (30-65m)
			# mediumPigs 2 (50-70m), farGold anywhere (0-100m), bonusGold anywhere (0-150m)
			# farPigs 2 (80-150m), player fish near shore
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "gold", "gold", "gold_mine", 2, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 25.0, 30.0, "food", "food", "pig", 2, 2.0, 300.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 20.0, 25.0, "food", "food", "chicken", rng.randi_range(7, 10), 5.0, 50.0, {"avoid_water": has_water})
				var wb_chance := rng.randf()
				if wb_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "water_buffalo", 1, 4.0, 500.0, {"avoid_water": has_water})
				elif wb_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "water_buffalo", 2, 4.0, 500.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 30.0, 50.0, "food", "food", "water_buffalo", 3, 6.0, 500.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 30.0, 65.0, "gold", "gold", "gold_mine", 2, 12.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far / bonus gold anywhere
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 0.0, 100.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 0.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "pig", 2, 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})

		"megaopolis":
			# megaopolis.xs: startingGold 1 mine (12-25m)
			# closeChickens 12 (8-20m), closeHippo 2-3 hippo OR 2 rhino (12-25m)
			# stragglerTree palm (12-15m), mediumGold 1 mine (40-60m)
			# mediumGoats 0-3 (50-70m), mediumDeer gazelle 3-9 OR giraffe 3-9 (60-80m)
			# farGold 1 mine (80-150m), farGoats 1-2 (80-150m)
			# farPredator lion 2 OR hyena 3 (50-100m), farBerries 10 anywhere
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 12.0, 25.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 8.0, 20.0, "food", "food", "chicken", 12, 4.0, 50.0, {"avoid_water": has_water})
				var hippo_chance := rng.randf()
				if hippo_chance < 0.3:
					_place_group(rng, ctx, resources, base_p, 12.0, 25.0, "food", "food", "hippo", 2, 1.0, 500.0, {"avoid_water": has_water})
				elif hippo_chance < 0.6:
					_place_group(rng, ctx, resources, base_p, 12.0, 25.0, "food", "food", "hippo", 3, 2.0, 500.0, {"avoid_water": has_water})
				else:
					_place_group(rng, ctx, resources, base_p, 12.0, 25.0, "food", "food", "rhinoceros", 2, 1.0, 700.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 15.0, "wood", "wood", "palm", 1, 0.0, 350.0, {"avoid_water": has_water})
			# medium
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 40.0, 60.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water, "edge": true, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 50.0, 70.0, "food", "food", "goat", rng.randi_range(0, 3), 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
				var deer_chance := rng.randf()
				if deer_chance < 0.5:
					_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "gazelle", rng.randi_range(3, 9), 4.0, 300.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, base_p, 60.0, 80.0, "food", "food", "giraffe", rng.randi_range(3, 9), 4.0, 700.0, {"avoid_water": has_water, "far_tc": 70.0})
			# far
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "gold", "gold", "gold_mine", 1, 0.0, 3000.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 80.0, 150.0, "food", "food", "goat", rng.randi_range(1, 2), 4.0, 100.0, {"avoid_water": has_water, "far_tc": 70.0})
				_place_group(rng, ctx, resources, base_p, 0.0, arena_size * 0.5, "food", "food", "berry_bush", 10, 4.0, 550.0, {"avoid_water": has_water})
			# predators
			for _iteration: int in range(2):
				if rng.randf() < 0.5:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "lion", 2, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})
				else:
					_place_group(rng, ctx, resources, Vector2.ZERO, 50.0, 100.0, "predator", "predator", "hyena", 3, 4.0, 0.0, {"avoid_water": has_water, "far_tc": 70.0})

		_:
			# Fallback genérico para outros mapas
			for base_p in [p1, p2]:
				_place_group(rng, ctx, resources, base_p, 14.0, 22.0, "gold", "gold", "gold_mine", 1, 2.0, 3000.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 12.0, 20.0, "food", "food", "berry_bush", 4, 2.5, 150.0, {"avoid_water": has_water})
				_place_group(rng, ctx, resources, base_p, 18.0, 28.0, "wood", "wood", "pine" if eff_biome == "nordic_tundra" else "oak", 10, 4.5, 150.0, {"avoid_water": has_water})

	var lighting_set: String = "erebus" if eff_biome == "erebus_volcanic" else ("norse" if eff_biome == "nordic_tundra" else ("egypt" if eff_biome == "nile_desert" else "default"))
	var result := {
		"player_base": Vector3(p1.x, p1_y, p1.y),
		"enemy_base": Vector3(p2.x, p2_y, p2.y),
		"resources": resources,
		"biome_id": eff_biome,
		"map_id": map_id,
		"arena_size": arena_size,
		"lighting_set": lighting_set,
		"nomad_start": map_id == "nomad",
	}
	if map_id == "king_of_the_hill":
		result["plenty_vault_pos"] = Vector3(0.0, _height_at(heights, row, half, step, Vector2.ZERO), 0.0)
	return result

class_name NativeAomMapGenerator
extends RefCounted
## Motor Nativo de Mapas do Age of Mythology (sem interpretador .xs).
## Começando pelo Acropolis fiel ao original: platôs com paredes de pedra + rampas,
## lago central circular, florestas densas e recursos nos anéis oficiais.

const GRID_RES: int = 140

static func build_map(
	map_id: String,
	terrain_root: Node3D,
	biome_id: String,
	arena_size: float,
	map_seed: int
) -> Dictionary:
	if map_id == "acropolis":
		return _build_acropolis(terrain_root, biome_id, arena_size, map_seed)
	return {}


static func _build_acropolis(
	terrain_root: Node3D,
	biome_id: String,
	arena_size: float,
	map_seed: int
) -> Dictionary:
	for child in terrain_root.get_children():
		child.queue_free()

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

	# 2. Florestas densas nas baixadas (evitando lago e platôs)
	var resources: Array[Dictionary] = []
	var forest_centers: Array[Vector2] = []
	var attempts: int = 0
	while forest_centers.size() < 12 and attempts < 200:
		attempts += 1
		var fx := rng.randf_range(-half * 0.82, half * 0.82)
		var fz := rng.randf_range(-half * 0.82, half * 0.82)
		var fp := Vector2(fx, fz)
		if fp.length() < lake_r + 14.0:
			continue
		if fp.distance_to(Vector2(p1_base.x, p1_base.z)) < plateau_r + 12.0:
			continue
		if fp.distance_to(Vector2(p2_base.x, p2_base.z)) < plateau_r + 12.0:
			continue
		var too_close := false
		for other in forest_centers:
			if fp.distance_to(other) < 22.0:
				too_close = true
				break
		if too_close:
			continue
		forest_centers.append(fp)
		var f_rad := rng.randf_range(9.0, 13.0)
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
		# Árvores densas
		var t_count := rng.randi_range(14, 22)
		for _i in range(t_count):
			var a := rng.randf_range(0.0, TAU)
			var r := sqrt(rng.randf()) * (f_rad * 0.9)
			resources.append({"kind": "wood", "pos": Vector3(fx + cos(a) * r, 0.0, fz + sin(a) * r), "amount": 350.0, "variant": "oak"})

	# Atualiza cache global de altura
	BiomeMapGenerator._height_grid = GRID_RES
	BiomeMapGenerator._height_half = half
	BiomeMapGenerator._height_step = step
	BiomeMapGenerator._height_data = heights

	# 3. Constrói malha 3D com paredes de pedra automáticas nos penhascos
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz in range(GRID_RES):
		for gx in range(GRID_RES):
			var i00 := gz * (GRID_RES + 1) + gx
			var i10 := i00 + 1
			var i01 := (gz + 1) * (GRID_RES + 1) + gx
			var i11 := i01 + 1
			var v00 := Vector3(-half + float(gx) * step, heights[i00], -half + float(gz) * step)
			var v10 := Vector3(-half + float(gx + 1) * step, heights[i10], -half + float(gz) * step)
			var v01 := Vector3(-half + float(gx) * step, heights[i01], -half + float(gz + 1) * step)
			var v11 := Vector3(-half + float(gx + 1) * step, heights[i11], -half + float(gz + 1) * step)
			var uv00 := Vector2(float(gx) / float(GRID_RES), float(gz) / float(GRID_RES))
			var uv10 := Vector2(float(gx + 1) / float(GRID_RES), float(gz) / float(GRID_RES))
			var uv01 := Vector2(float(gx) / float(GRID_RES), float(gz + 1) / float(GRID_RES))
			var uv11 := Vector2(float(gx + 1) / float(GRID_RES), float(gz + 1) / float(GRID_RES))
			var slope := maxf(absf(heights[i10] - heights[i00]), absf(heights[i01] - heights[i00]))
			var is_cliff := slope > 1.35
			var c00 := Color(0.52, 0.50, 0.46) if is_cliff else _shore_color(heights[i00], tile_types[i00])
			var c10 := Color(0.52, 0.50, 0.46) if is_cliff else _shore_color(heights[i10], tile_types[i10])
			var c01 := Color(0.52, 0.50, 0.46) if is_cliff else _shore_color(heights[i01], tile_types[i01])
			var c11 := Color(0.52, 0.50, 0.46) if is_cliff else _shore_color(heights[i11], tile_types[i11])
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
	ground_mat.vertex_color_use_as_albedo = true
	ground_mat.albedo_color = Color.WHITE

	var ground_inst := MeshInstance3D.new()
	ground_inst.name = "TerrainMesh"
	ground_inst.mesh = st.commit()
	ground_inst.material_override = ground_mat
	terrain_root.add_child(ground_inst)

	# Colisor físico escalado corretamente
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainStaticBody"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0
	var terrain_col := CollisionShape3D.new()
	var hshape := HeightMapShape3D.new()
	hshape.map_width = GRID_RES + 1
	hshape.map_depth = GRID_RES + 1
	hshape.map_data = heights
	terrain_col.shape = hshape
	terrain_col.scale = Vector3(step, 1.0, step)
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

	# 4. Recursos e fauna iniciais nos platôs (padrão acropolis.xs)
	for base in [p1_base, p2_base]:
		var b2 := Vector2(base.x, base.z)
		# Mina de ouro inicial
		resources.append({"kind": "gold", "pos": Vector3(b2.x + 15.0, 0.0, b2.y - 8.0), "amount": 1000.0, "variant": ""})
		# Galinhas (6 perto do TC)
		for i in range(6):
			var a := float(i) * TAU / 6.0
			resources.append({"kind": "food", "pos": Vector3(b2.x - 13.0 + cos(a) * 2.5, 0.0, b2.y + 8.0 + sin(a) * 2.5), "amount": 50.0, "variant": "chicken"})
		# Cabras (2 perto do TC)
		for i in range(2):
			resources.append({"kind": "food", "pos": Vector3(b2.x + 12.0 + float(i) * 2.5, 0.0, b2.y + 11.0), "amount": 100.0, "variant": "goat"})
		# Frutas (5 arbustos)
		for i in range(5):
			var a := float(i) * TAU / 5.0
			resources.append({"kind": "food", "pos": Vector3(b2.x - 14.0 + cos(a) * 2.8, 0.0, b2.y - 10.0 + sin(a) * 2.8), "amount": 200.0, "variant": "berry"})
		# Pequeno bosque no platô
		for i in range(7):
			var a := float(i) * TAU / 7.0
			resources.append({"kind": "wood", "pos": Vector3(b2.x + cos(a) * 19.0, 0.0, b2.y + sin(a) * 19.0), "amount": 350.0, "variant": "oak"})

	# Minas extras e caça nas baixadas
	for gpos in [Vector3(-28.0, 0.0, -32.0), Vector3(28.0, 0.0, 32.0), Vector3(-42.0, 0.0, -10.0), Vector3(42.0, 0.0, 10.0)]:
		resources.append({"kind": "gold", "pos": gpos, "amount": 1000.0, "variant": ""})
	for dpos in [Vector3(-18.0, 0.0, -24.0), Vector3(18.0, 0.0, 24.0)]:
		for i in range(4):
			resources.append({"kind": "food", "pos": dpos + Vector3(cos(float(i)) * 3.0, 0.0, sin(float(i)) * 3.0), "amount": 300.0, "variant": "deer"})

	return {
		"arena_size": arena_size,
		"player_base": p1_base,
		"enemy_base": p2_base,
		"resources": resources,
		"preset": OlympusRandomMapPresets.get_preset("acropolis"),
	}


const WATER_LEVEL: float = -0.5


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

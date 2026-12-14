class_name RmsBridge
extends RefCounted
## Ponte entre RmsRuntime (.xs original do AoM) e o mundo 3D do Godot (BattleWorld).

const XsInterpreter = preload("res://scripts/rms/xs_interpreter.gd")
const RmsRuntime = preload("res://scripts/rms/rms_runtime.gd")

static func build_from_xs(
	xs_path: String,
	terrain_root: Node3D,
	biome_id: String,
	map_size_mode: String,
	map_seed: int,
	num_players: int = 2
) -> Dictionary:
	var rt := RmsRuntime.new()
	rt.setup(map_seed, num_players)

	var c_map_size := 1 if map_size_mode == "large" else 0
	var constants := {
		"cMapSize": c_map_size,
		"cNumberNonGaiaPlayers": num_players,
		"cNumberPlayers": num_players + 1,
		"cNumberTeams": 2,
		"cConnectAreas": 0,
		"cConnectPlayers": 1,
		"cConnectAllies": 2,
		"cCultureGreek": 0,
		"cCultureEgyptian": 1,
		"cCultureNorse": 2,
		"cCultureAtlantean": 3,
		"cCivZeus": 0,
		"cCivHades": 1,
		"cCivThor": 2,
	}

	var interp := XsInterpreter.new()
	var ok := interp.execute_file(xs_path, rt, constants)
	if not ok:
		return {}

	for child in terrain_root.get_children():
		child.queue_free()

	var arena_size := rt.map_size_x
	var half := arena_size * 0.5
	var step := arena_size / float(rt.grid_w)

	# Atualiza cache global de altura no BiomeMapGenerator para unidades/prédios
	BiomeMapGenerator._height_grid = rt.grid_w
	BiomeMapGenerator._height_half = half
	BiomeMapGenerator._height_step = step
	BiomeMapGenerator._height_data = rt.heights

	# Gera malha 3D do terreno com cores por tile de rt.terrain_grid
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz in range(rt.grid_h):
		for gx in range(rt.grid_w):
			var i00 := gz * (rt.grid_w + 1) + gx
			var i10 := i00 + 1
			var i01 := (gz + 1) * (rt.grid_w + 1) + gx
			var i11 := i01 + 1
			var v00 := Vector3(-half + float(gx) * step, rt.heights[i00], -half + float(gz) * step)
			var v10 := Vector3(-half + float(gx + 1) * step, rt.heights[i10], -half + float(gz) * step)
			var v01 := Vector3(-half + float(gx) * step, rt.heights[i01], -half + float(gz + 1) * step)
			var v11 := Vector3(-half + float(gx + 1) * step, rt.heights[i11], -half + float(gz + 1) * step)
			var uv00 := Vector2(float(gx) / float(rt.grid_w), float(gz) / float(rt.grid_h))
			var uv10 := Vector2(float(gx + 1) / float(rt.grid_w), float(gz) / float(rt.grid_h))
			var uv01 := Vector2(float(gx) / float(rt.grid_w), float(gz + 1) / float(rt.grid_h))
			var uv11 := Vector2(float(gx + 1) / float(rt.grid_w), float(gz + 1) / float(rt.grid_h))
			var slope := maxf(absf(rt.heights[i10] - rt.heights[i00]), absf(rt.heights[i01] - rt.heights[i00]))
			var c00 := Color(0.50, 0.48, 0.44) if slope > 0.75 else _terrain_tile_color(rt.terrain_grid[i00], rt.heights[i00], rt.sea_level)
			var c10 := Color(0.50, 0.48, 0.44) if slope > 0.75 else _terrain_tile_color(rt.terrain_grid[i10], rt.heights[i10], rt.sea_level)
			var c01 := Color(0.50, 0.48, 0.44) if slope > 0.75 else _terrain_tile_color(rt.terrain_grid[i01], rt.heights[i01], rt.sea_level)
			var c11 := Color(0.50, 0.48, 0.44) if slope > 0.75 else _terrain_tile_color(rt.terrain_grid[i11], rt.heights[i11], rt.sea_level)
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

	# Colisor físico do terreno
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainStaticBody"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0
	var terrain_col := CollisionShape3D.new()
	var hshape := HeightMapShape3D.new()
	hshape.map_width = rt.grid_w + 1
	hshape.map_depth = rt.grid_h + 1
	hshape.map_data = rt.heights
	terrain_col.shape = hshape
	terrain_col.scale = Vector3(step, 1.0, step)
	terrain_body.add_child(terrain_col)
	terrain_root.add_child(terrain_body)

	# Sincroniza o nível do mar global (fonte única de verdade para ecologia e spawns)
	AomOfficialTables.set_active_sea_level(rt.sea_level)

	# Plano de água apenas se o mapa realmente tiver água no water_grid
	if rt.water_grid.find(1) != -1:
		var water_mesh := MeshInstance3D.new()
		water_mesh.name = "RmsWater"
		var plane := PlaneMesh.new()
		plane.size = Vector2(arena_size * 1.4, arena_size * 1.4)
		water_mesh.mesh = plane
		water_mesh.position = Vector3(0.0, rt.sea_level, 0.0)
		water_mesh.material_override = BiomeMapGenerator._make_water_material(biome, map_seed, rt.sea_type)
		terrain_root.add_child(water_mesh)

	# Converte objetos posicionados pelo .xs para o formato do BattleWorld (100% classico AoM 2002)
	var resources: Array = []
	var settlements: Array = []
	var relics: Array = []
	for obj in rt._placed_objects:
		var otype := String(obj["type"]).to_lower()
		var raw_pos: Vector3 = obj["pos"]
		var ground_y: float = BiomeMapGenerator.get_height(raw_pos.x, raw_pos.z)
		if ground_y < rt.sea_level + 0.12:
			continue
		var pos := Vector3(raw_pos.x, ground_y, raw_pos.z)
		if otype.contains("settlement"):
			settlements.append(pos)
		elif otype.contains("relic"):
			relics.append(pos)
		elif otype.contains("gold"):
			var gold_amt: float = float(AomOfficialTables.MAP_STANDARD_1V1.get("starting_gold_amount", 3000.0)) if otype.contains("large") else 1500.0
			resources.append({"kind": "gold", "pos": pos, "amount": gold_amt, "variant": ""})
		elif otype.contains("tree") or otype.contains("pine") or otype.contains("palm") or otype.contains("oak") or otype.contains("gaia forest"):
			var tstyle := "oak"
			if otype.contains("snow") or otype.contains("tundra"): tstyle = "pine_snow"
			elif otype.contains("pine"): tstyle = "pine"
			elif otype.contains("palm"): tstyle = "palm"
			elif otype.contains("savannah"): tstyle = "savannah"
			elif otype.contains("jungle") or otype.contains("marsh"): tstyle = "jungle"
			elif otype.contains("dead") or otype.contains("hades"): tstyle = "dead"
			resources.append({"kind": "wood", "pos": pos, "amount": 350.0, "variant": tstyle})
		elif otype.contains("berry") or otype.contains("bush"):
			resources.append({"kind": "food", "pos": pos, "amount": 250.0, "variant": "berry"})
		elif otype.contains("pig") or otype.contains("cow") or otype.contains("goat") or otype.contains("water buffalo") or otype.contains("yak"):
			var herd_v := "pig"
			if otype.contains("cow") or otype.contains("buffalo") or otype.contains("yak"): herd_v = "cow"
			elif otype.contains("goat"): herd_v = "goat"
			resources.append({"kind": "food", "pos": pos, "amount": 300.0, "variant": herd_v})
		elif otype.contains("chicken") or otype.contains("crane"):
			resources.append({"kind": "food", "pos": pos, "amount": 100.0, "variant": "chicken"})
		elif otype.contains("deer") or otype.contains("elk") or otype.contains("gazelle") or otype.contains("boar") or otype.contains("aurochs") or otype.contains("zebra") or otype.contains("giraffe") or otype.contains("caribou") or otype.contains("elephant") or otype.contains("hippo") or otype.contains("rhino") or otype.contains("monkey") or otype.contains("baboon") or otype.contains("walrus"):
			var v := "deer"
			if otype.contains("boar") or otype.contains("walrus"): v = "boar"
			elif otype.contains("gazelle"): v = "gazelle"
			elif otype.contains("aurochs"): v = "aurochs"
			elif otype.contains("zebra"): v = "zebra"
			elif otype.contains("giraffe"): v = "giraffe"
			elif otype.contains("caribou"): v = "caribou"
			elif otype.contains("elephant"): v = "elephant"
			elif otype.contains("hippo"): v = "hippo"
			elif otype.contains("rhino"): v = "rhino"
			elif otype.contains("monkey") or otype.contains("baboon"): v = "monkey"
			resources.append({"kind": "food", "pos": pos, "amount": 250.0, "variant": v})
		elif otype.contains("wolf") or otype.contains("lion") or otype.contains("bear") or otype.contains("hyena") or otype.contains("crocodile"):
			var sp := "wolf"
			if otype.contains("lion"): sp = "lion"
			elif otype.contains("bear"): sp = "bear"
			elif otype.contains("hyena"): sp = "hyena"
			elif otype.contains("crocodile"): sp = "crocodile"
			resources.append({"kind": "predator", "pos": pos, "amount": 0.0, "variant": sp})

	var p1_w := rt._frac_to_world(rt.rmPlayerLocXFraction(1), rt.rmPlayerLocZFraction(1))
	var p2_w := rt._frac_to_world(rt.rmPlayerLocXFraction(2), rt.rmPlayerLocZFraction(2))
	if p1_w.distance_to(p2_w) < 12.0:
		p1_w = Vector2(-arena_size * 0.28, -arena_size * 0.28)
		p2_w = Vector2(arena_size * 0.28, arena_size * 0.28)
	var p1_y: float = maxf(rt.sea_level + 0.15, BiomeMapGenerator.get_height(p1_w.x, p1_w.y))
	var p2_y: float = maxf(rt.sea_level + 0.15, BiomeMapGenerator.get_height(p2_w.x, p2_w.y))

	return {
		"arena_size": arena_size,
		"player_base": Vector3(p1_w.x, p1_y, p1_w.y),
		"enemy_base": Vector3(p2_w.x, p2_y, p2_w.y),
		"resources": resources,
		"settlements": settlements,
		"relics": relics,
		"preset": {"relic_count": maxi(4, relics.size())},
	}


static func _terrain_tile_color(ttype: String, height: float, sea_level: float) -> Color:
	var t := ttype.to_lower()
	if height < sea_level - 0.1 or t.contains("water"):
		return Color(0.55, 0.50, 0.38) # Fundo de areia submerso
	if t.contains("snow") or t.contains("ice"):
		return Color(0.92, 0.95, 0.98)
	if t.contains("sand") or t.contains("beach") or t.contains("desert"):
		return Color(0.88, 0.78, 0.54)
	if t.contains("cliff") or t.contains("rock") or t.contains("stone"):
		return Color(0.52, 0.50, 0.46)
	if t.contains("forest"):
		return Color(0.32, 0.44, 0.24)
	if t.contains("road") or t.contains("dirt") or t.contains("earth"):
		return Color(0.68, 0.58, 0.42)
	if t.contains("hades") or t.contains("lava") or t.contains("volcan"):
		return Color(0.32, 0.22, 0.20)
	if t.contains("marsh") or t.contains("mud"):
		return Color(0.42, 0.48, 0.32)
	if t.contains("savannah"):
		return Color(0.76, 0.68, 0.40)
	return Color(0.56, 0.72, 0.38) # Grama mediterrânea padrão

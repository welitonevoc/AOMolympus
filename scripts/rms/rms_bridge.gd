class_name RmsBridge
extends RefCounted
## Ponte completa entre RmsRuntime (.xs original do AoM) e o mundo 3D do Godot (BattleWorld).
## - Renderiza terreno com texturas oficiais do AoM (AomTerrainLibrary + clifftypes + waterbodies)
## - Agrupa decorações cosméticas (grama, flores, pedrinhas, enfeites aquáticos) em MultiMeshInstance3D (1 draw call)
## - Expõe grade real de passabilidade (terra / água / vau raso / penhasco bloqueado / gelo não-construível)
## - Mapeia todos os 125 tipos de objetos dos 27 `.xs` (incluindo peixes, baleias, 4 torres, settlements, relíquias, Plenty Vault e Nomad)

const XsInterpreter = preload("res://scripts/rms/xs_interpreter.gd")
const RmsRuntime = preload("res://scripts/rms/rms_runtime.gd")
const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")

## Estado ativo da grade de passabilidade do mapa atual (consultado por UnitActor, BuildingActor, SelectionController e IA)
static var _pass_grid_w: int = 0
static var _pass_grid_h: int = 0
static var _pass_half: float = 110.0
static var _pass_step: float = 2.0
static var _pass_sea_level: float = -0.3
static var _pass_data: PackedByteArray = PackedByteArray()
static var _no_build_data: PackedByteArray = PackedByteArray()
static var _active_map_rules: Dictionary = {}


static func get_passability(x: float, z: float) -> int:
	if _pass_data.is_empty() or _pass_grid_w <= 0:
		return RmsRuntime.PASS_LAND
	var gx: int = clampi(int(round((x + _pass_half) / _pass_step)), 0, _pass_grid_w)
	var gz: int = clampi(int(round((z + _pass_half) / _pass_step)), 0, _pass_grid_h)
	var idx: int = gz * (_pass_grid_w + 1) + gx
	if idx < 0 or idx >= _pass_data.size():
		return RmsRuntime.PASS_LAND
	return _pass_data[idx]


static func is_water_at(x: float, z: float) -> bool:
	return get_passability(x, z) == RmsRuntime.PASS_WATER


static func is_walkable_land(x: float, z: float) -> bool:
	var p: int = get_passability(x, z)
	return p == RmsRuntime.PASS_LAND or p == RmsRuntime.PASS_SHALLOWS or p == RmsRuntime.PASS_ICE_NO_BUILD


static func is_buildable_at(x: float, z: float) -> bool:
	if _no_build_data.is_empty() or _pass_grid_w <= 0:
		return not is_water_at(x, z)
	var gx: int = clampi(int(round((x + _pass_half) / _pass_step)), 0, _pass_grid_w)
	var gz: int = clampi(int(round((z + _pass_half) / _pass_step)), 0, _pass_grid_h)
	var idx: int = gz * (_pass_grid_w + 1) + gx
	if idx < 0 or idx >= _no_build_data.size():
		return true
	return _no_build_data[idx] == 0


static func is_coastal_buildable(x: float, z: float) -> bool:
	var near_water: bool = false
	var near_land: bool = false
	for off in [Vector2(0, 0), Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4), Vector2(7, 0), Vector2(-7, 0), Vector2(0, 7), Vector2(0, -7)]:
		var p: int = get_passability(x + off.x, z + off.y)
		if p == RmsRuntime.PASS_WATER:
			near_water = true
		elif p == RmsRuntime.PASS_LAND or p == RmsRuntime.PASS_SHALLOWS:
			near_land = true
	return near_water and near_land


static func get_active_map_rules() -> Dictionary:
	return _active_map_rules


static func _pantheon_to_culture(pantheon_id: String) -> int:
	match pantheon_id.to_lower().strip_edges():
		"greek": return 0
		"egyptian": return 1
		"norse": return 2
		"atlantean": return 3
		_: return 0


static func build_from_xs(
	xs_path: String,
	terrain_root: Node3D,
	biome_id: String,
	map_size_mode: String,
	map_seed: int,
	num_players: int = 2,
	player_pantheon: String = "greek",
	enemy_pantheon: String = "norse"
) -> Dictionary:
	var rt := RmsRuntime.new()
	var cultures: Array[int] = [0]
	var civs: Array[int] = [0]
	for player_id: int in range(1, num_players + 1):
		var selected_culture: int = _pantheon_to_culture(player_pantheon if player_id == 1 else enemy_pantheon)
		cultures.append(selected_culture)
		civs.append(selected_culture)
	rt.setup(map_seed, num_players, cultures, civs)

	var c_map_size: int = 1 if map_size_mode == "large" else 0
	var constants: Dictionary = {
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
	var ok: bool = interp.execute_file(xs_path, rt, constants)
	if not ok:
		return {}

	rt.finalize_grids()

	for child in terrain_root.get_children():
		child.queue_free()

	var arena_size: float = rt.map_size_x
	var half: float = arena_size * 0.5
	var step: float = arena_size / float(rt.grid_w)

	# Sincroniza heightmap global e grade de passabilidade
	AomTerrainRuntime.set_heightmap(rt.grid_w, half, step, rt.heights)
	AomOfficialTables.set_active_sea_level(rt.sea_level)

	_pass_grid_w = rt.grid_w
	_pass_grid_h = rt.grid_h
	_pass_half = half
	_pass_step = step
	_pass_sea_level = rt.sea_level
	_pass_data = rt.passability_grid
	_no_build_data = rt.no_build_grid
	_active_map_rules = rt.map_rules

	# Seleciona bioma de texturas AoM fiel ao terreno base / iluminação / mar do `.xs`
	var eff_biome: String = _resolve_aom_biome(rt, biome_id)
	var cliff_stem: String = _resolve_cliff_texture_stem(rt)
	var use_aom_tex: bool = AomTerrain.has_biome_textures(eff_biome)

	# Gera pesos de splat por vértice + 1 passada de suavização orgânica (sem bordas quadradas!)
	var row: int = rt.grid_w + 1
	var total_v: int = row * (rt.grid_h + 1)
	var has_water_map: bool = bool(rt.map_rules.get("has_water", false))
	var v_colors: Array[Color] = []
	v_colors.resize(total_v)
	for gz in range(rt.grid_h + 1):
		for gx in range(rt.grid_w + 1):
			var idx: int = gz * row + gx
			var h: float = rt.heights[idx]
			var tname: String = rt.terrain_grid[idx]
			var pcode: int = rt.passability_grid[idx]
			if use_aom_tex:
				var near_w: bool = has_water_map and idx < rt.near_water_grid.size() and rt.near_water_grid[idx] == 1
				var shore_lvl: float = rt.sea_level if near_w else -99.0
				v_colors[idx] = AomTerrain.vertex_weights_for_aom_terrain(tname, h, shore_lvl, pcode)
			else:
				v_colors[idx] = Color(0.50, 0.48, 0.44) if pcode == RmsRuntime.PASS_CLIFF_BLOCKED else _terrain_tile_color(tname, h, rt.sea_level)

	# Suaviza os pesos RGBA entre vizinhos para eliminar degraus serrilhados nas transições de bioma
	var smooth_cols: Array[Color] = v_colors.duplicate()
	for gz in range(1, rt.grid_h):
		for gx in range(1, rt.grid_w):
			var idx: int = gz * row + gx
			var c_sum: Color = v_colors[idx] * 4.0 + v_colors[idx - 1] + v_colors[idx + 1] + v_colors[idx - row] + v_colors[idx + row]
			smooth_cols[idx] = c_sum / 8.0

	# Gera malha 3D do terreno (vértices compartilhados para normais suaves e menos memória)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz in range(rt.grid_h + 1):
		for gx in range(rt.grid_w + 1):
			var idx: int = gz * row + gx
			var wx: float = -half + float(gx) * step
			var wz: float = -half + float(gz) * step
			var h: float = rt.heights[idx]
			st.set_color(smooth_cols[idx])
			st.set_uv(Vector2(float(gx) / float(rt.grid_w), float(gz) / float(rt.grid_h)) * 18.0)
			st.add_vertex(Vector3(wx, h, wz))
	for gz in range(rt.grid_h):
		for gx in range(rt.grid_w):
			var i00: int = gz * row + gx
			var i10: int = i00 + 1
			var i01: int = (gz + 1) * row + gx
			var i11: int = i01 + 1
			st.add_index(i00); st.add_index(i10); st.add_index(i11)
			st.add_index(i00); st.add_index(i11); st.add_index(i01)
	st.generate_normals()

	var biome: Dictionary = PantheonCatalog.get_biome(eff_biome)
	var ground_inst := MeshInstance3D.new()
	ground_inst.name = "TerrainMesh"
	ground_inst.mesh = st.commit()
	if use_aom_tex:
		ground_inst.material_override = AomTerrain.make_splat_material(eff_biome, map_seed, 6.0, cliff_stem)
	else:
		var ground_mat: StandardMaterial3D = AomTerrainRuntime.make_terrain_material(biome, eff_biome, map_seed)
		ground_mat.vertex_color_use_as_albedo = true
		ground_mat.albedo_color = Color.WHITE
		ground_inst.material_override = ground_mat
	terrain_root.add_child(ground_inst)
	_add_exact_road_overlay(terrain_root, rt)

	# Colisor físico do terreno
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainStaticBody"
	terrain_body.collision_layer = 1
	terrain_body.collision_mask = 0
	var terrain_col := CollisionShape3D.new()
	var hshape := HeightMapShape3D.new()
	hshape.map_width = row
	hshape.map_depth = rt.grid_h + 1
	hshape.map_data = rt.heights
	terrain_col.shape = hshape
	terrain_col.scale = Vector3(step, 1.0, step)
	terrain_body.add_child(terrain_col)
	terrain_root.add_child(terrain_body)

	# Malha de água animada construída APENAS nos quads com água + margem costeira (ZERO Z-fighting ou listras em terra!)
	if has_water_map:
		var water_mesh := _build_localized_water_mesh(rt, half, step, biome, map_seed)
		if water_mesh != null:
			terrain_root.add_child(water_mesh)

	# O trigger RMS controla quando a neve começa; a malha fica pronta, sem emissão inicial.
	if bool(rt.map_rules.get("has_snow_weather", false)):
		_spawn_snow_particles(terrain_root, arena_size)
		var snow := terrain_root.get_node_or_null("TundraSnowParticles") as CPUParticles3D
		if snow != null:
			snow.emitting = false

	# Converte TODOS os 125 tipos de objetos do `.xs` para BattleWorld + MultiMesh de decorações
	var resources: Array = []
	var settlements: Array[Vector3] = []
	var relics: Array[Vector3] = []
	var starting_towers: Array[Dictionary] = []
	var starting_buildings: Array[Dictionary] = []
	var starting_tcs: Dictionary = {} # owner -> Vector3
	var xs_starting_units: Array[Dictionary] = []
	var plenty_vault_pos: Vector3 = Vector3.ZERO
	var has_plenty_vault: bool = false

	# Listas para MultiMeshInstance3D (1 draw call por categoria — orçamento mobile!)
	var deco_grass: Array[Vector3] = []
	var deco_rocks: Array[Vector3] = []
	var deco_water: Array[Vector3] = []
	var deco_statues: Array[Vector3] = []

	for obj in rt._placed_objects:
		var otype: String = String(obj["type"]).to_lower().strip_edges()
		var owner: int = int(obj.get("owner", 0))
		var raw_pos: Vector3 = obj["pos"]
		var ground_y: float = AomTerrainRuntime.get_height(raw_pos.x, raw_pos.z)
		var is_in_water: bool = is_water_at(raw_pos.x, raw_pos.z) or (ground_y < rt.sea_level + 0.08 and bool(rt.map_rules.get("has_water", false)))

		# 1. Objetos aquáticos (Navios de Transporte iniciais ex. Vinlandsaga, Peixes, Baleias, Decoração Aquática)
		if otype.contains("transport ship"):
			var ts_pos := Vector3(raw_pos.x, rt.sea_level, raw_pos.z)
			xs_starting_units.append({"type": "transport_ship", "pos": ts_pos, "owner": owner})
			continue
		if otype.contains("fish") or otype.contains("whale") or otype.contains("orca"):
			if bool(rt.map_rules.get("has_water", false)):
				var f_pos := Vector3(raw_pos.x, rt.sea_level, raw_pos.z)
				var is_big: bool = otype.contains("whale") or otype.contains("orca")
				resources.append({
					"kind": "food",
					"pos": f_pos,
					"amount": 1400.0 if is_big else 250.0,
					"variant": "whale" if is_big else "fish",
				})
			continue
		if otype.contains("water decoration") or otype.contains("lily") or otype.contains("lilly") or otype.contains("reeds") or otype.contains("papyrus") or otype.contains("seaweed") or otype.contains("shark") or otype.contains("serpent"):
			if deco_water.size() < 220:
				deco_water.append(Vector3(raw_pos.x, maxf(ground_y, rt.sea_level), raw_pos.z))
			continue
		if otype.contains("hawk") or otype.contains("seagull") or otype.contains("harpy") or otype.contains("vulture") or otype.contains("mist") or otype.contains("sand drift") or otype.contains("shade of erebus"):
			continue

		# 2. Objetos terrestres — filtra apenas se submerso em água funda
		if is_in_water:
			continue
		var pos := Vector3(raw_pos.x, ground_y, raw_pos.z)

		if otype == "settlement level 1" or otype == "citadel center":
			if owner > 0:
				starting_tcs[owner] = pos
		elif otype == "settlement":
			settlements.append(pos)
		elif otype.contains("plenty vault"):
			has_plenty_vault = true
			plenty_vault_pos = pos
		elif otype == "tower":
			starting_towers.append({"pos": pos, "owner": owner})
		elif otype in ["fortress", "hill fort", "migdol stronghold", "palace", "bandit migdol"]:
			starting_buildings.append({"kind": "fortress", "pos": pos, "owner": owner, "raw_type": otype})
		elif otype.contains("statue of major god") or otype.contains("statue pharaoh") or otype.contains("statue lion"):
			deco_statues.append(pos)
		elif otype.contains("villager") or otype == "priest" or otype == "ulfsark" or otype == "ox cart" or otype == "scout" or otype == "oracle scout":
			xs_starting_units.append({"type": otype, "pos": pos, "owner": owner})
		elif otype.contains("relic"):
			relics.append(pos)
		elif otype.contains("gold"):
			# Quantidades dos protótipos oficiais: Gold Mine = 6000,
			# Gold Mine Small = 3000 e Gold Mine Tiny = 1500.
			var gold_amt: float = 6000.0
			if otype.contains("tiny"): gold_amt = 1500.0
			elif otype.contains("small"): gold_amt = 3000.0
			resources.append({"kind": "gold", "pos": pos, "amount": gold_amt, "variant": ""})
		elif otype.contains("tree") or otype.contains("pine") or otype.contains("palm") or otype.contains("oak") or otype.contains("gaia forest"):
			var tstyle: String = "oak"
			if otype.contains("snow") or otype.contains("tundra"): tstyle = "pine_snow"
			elif otype.contains("dead") or otype.contains("hades"): tstyle = "dead"
			elif otype.contains("pine"): tstyle = "pine"
			elif otype.contains("palm"): tstyle = "palm"
			elif otype.contains("savannah"): tstyle = "savannah"
			elif otype.contains("jungle") or otype.contains("marsh"): tstyle = "jungle"
			resources.append({"kind": "wood", "pos": pos, "amount": 300.0, "variant": tstyle})
		elif otype.contains("berry"):
			resources.append({"kind": "food", "pos": pos, "amount": 100.0, "variant": "berry"})
		elif otype.contains("pig") or otype.contains("cow") or otype.contains("goat") or otype.contains("water buffalo") or otype.contains("yak"):
			var herd_v: String = "pig"
			if otype.contains("buffalo"): herd_v = "water_buffalo"
			elif otype.contains("yak"): herd_v = "yak"
			elif otype.contains("cow"): herd_v = "cow"
			elif otype.contains("goat"): herd_v = "goat"
			var herd_amount: float = 300.0 if herd_v in ["cow", "yak", "water_buffalo"] else 200.0
			if herd_v == "goat": herd_amount = 50.0
			resources.append({"kind": "food", "pos": pos, "amount": herd_amount, "variant": herd_v})
		elif otype.contains("chicken") or otype.contains("crane"):
			var bird_v: String = "crowned_crane" if otype.contains("crane") else "chicken"
			resources.append({"kind": "food", "pos": pos, "amount": 50.0, "variant": bird_v})
		elif otype.contains("deer") or otype.contains("elk") or otype.contains("gazelle") or otype.contains("boar") or otype.contains("aurochs") or otype.contains("zebra") or otype.contains("giraffe") or otype.contains("caribou") or otype.contains("elephant") or otype.contains("hippo") or otype.contains("rhino") or otype.contains("monkey") or otype.contains("baboon") or otype.contains("walrus"):
			var v: String = "deer"
			var amt: float = 150.0
			if otype.contains("elk"): v = "elk"; amt = 150.0
			elif otype.contains("walrus"): v = "walrus"; amt = 400.0
			elif otype.contains("boar"): v = "boar"; amt = 300.0
			elif otype.contains("gazelle"): v = "gazelle"; amt = 150.0
			elif otype.contains("aurochs"): v = "aurochs"; amt = 300.0
			elif otype.contains("zebra"): v = "zebra"; amt = 200.0
			elif otype.contains("giraffe"): v = "giraffe"; amt = 300.0
			elif otype.contains("caribou"): v = "caribou"; amt = 150.0
			elif otype.contains("elephant"): v = "elephant"; amt = 800.0
			elif otype.contains("hippo"): v = "hippo"; amt = 400.0
			elif otype.contains("rhino"): v = "rhino"; amt = 400.0
			elif otype.contains("monkey") or otype.contains("baboon"): v = "monkey"; amt = 100.0
			resources.append({"kind": "food", "pos": pos, "amount": amt, "variant": v})
		elif otype.contains("wolf") or otype.contains("lion") or otype.contains("bear") or otype.contains("hyena") or otype.contains("crocodile") or otype.contains("skraeling"):
			var sp: String = "wolf"
			if otype.contains("lion"): sp = "lion"
			elif otype.contains("bear"): sp = "bear"
			elif otype.contains("hyena"): sp = "hyena"
			elif otype.contains("crocodile"): sp = "crocodile"
			elif otype.contains("skraeling"): sp = "skraeling"
			resources.append({"kind": "predator", "pos": pos, "amount": 0.0, "variant": sp})
		elif otype.contains("ruins") or otype.contains("ruin") or otype.contains("columns") or otype.contains("column") or otype.contains("runestone"):
			if deco_statues.size() < 120:
				deco_statues.append(pos)
		elif otype.contains("rock") or otype.contains("skeleton") or otype.contains("tent") or otype.contains("stalagmite") or otype.contains("rotting log") or otype.contains("lava bubbling") or otype.contains("fire hades"):
			if deco_rocks.size() < 260:
				deco_rocks.append(pos)
		elif otype.contains("grass") or otype.contains("flowers") or otype.contains("flower") or otype.contains("bush") or otype.contains("cactus") or otype.contains("fern") or otype.contains("shrub"):
			if deco_grass.size() < 320:
				deco_grass.append(pos)

	# Instancia decorações orgânicas em MultiMeshInstance3D (máx. 4 draw calls, ZERO cubos!)
	var rock_tex: Texture2D = AomTerrain.load_texture(cliff_stem if cliff_stem != "" else "cliffgreeka")
	_commit_multimesh_custom(terrain_root, "DecoGrassMM", deco_grass, _make_grass_tuft_mesh(), 0.0)
	_commit_multimesh_custom(terrain_root, "DecoRocksMM", deco_rocks, _make_boulder_mesh(rock_tex), -0.06)
	_commit_multimesh_custom(terrain_root, "DecoWaterMM", deco_water, _make_lilypad_mesh(), 0.04)
	_commit_multimesh_custom(terrain_root, "DecoStatuesMM", deco_statues, _make_pillar_mesh(rock_tex), 1.5)

	# Determina posições finais de P1 e P2 (prioriza Settlement Level 1 / Citadel Center exato do `.xs`)
	var p1_pos: Vector3
	var p2_pos: Vector3
	if starting_tcs.has(1):
		p1_pos = starting_tcs[1]
	else:
		var p1_w: Vector2 = rt._frac_to_world(rt.rmPlayerLocXFraction(1), rt.rmPlayerLocZFraction(1))
		p1_pos = Vector3(p1_w.x, maxf(rt.sea_level + 0.2, AomTerrainRuntime.get_height(p1_w.x, p1_w.y)), p1_w.y)
	if starting_tcs.has(2):
		p2_pos = starting_tcs[2]
	else:
		var p2_w: Vector2 = rt._frac_to_world(rt.rmPlayerLocXFraction(2), rt.rmPlayerLocZFraction(2))
		p2_pos = Vector3(p2_w.x, maxf(rt.sea_level + 0.2, AomTerrainRuntime.get_height(p2_w.x, p2_w.y)), p2_w.y)

	if p1_pos.distance_to(p2_pos) < 16.0:
		var fb1 := Vector2(-arena_size * 0.28, arena_size * 0.26)
		var fb2 := Vector2(arena_size * 0.28, -arena_size * 0.26)
		p1_pos = Vector3(fb1.x, maxf(rt.sea_level + 0.2, AomTerrainRuntime.get_height(fb1.x, fb1.y)), fb1.y)
		p2_pos = Vector3(fb2.x, maxf(rt.sea_level + 0.2, AomTerrainRuntime.get_height(fb2.x, fb2.y)), fb2.y)

	if has_plenty_vault:
		rt.map_rules["plenty_vault_pos"] = plenty_vault_pos
		_active_map_rules = rt.map_rules

	return {
		"arena_size": arena_size,
		"biome_id": eff_biome,
		"player_base": p1_pos,
		"enemy_base": p2_pos,
		"player_bases": _collect_player_bases(rt, starting_tcs),
		"player_teams": _collect_player_teams(rt),
		"resources": resources,
		"settlements": settlements,
		"relics": relics,
		"starting_towers": starting_towers,
		"starting_buildings": starting_buildings,
		"xs_starting_units": xs_starting_units,
		"player_bonus_resources": rt.player_bonus_resources,
		"lighting_set": rt.lighting_set,
		"map_rules": rt.map_rules,
		"rms_triggers": rt._triggers.duplicate(true),
		"plenty_vault_pos": plenty_vault_pos if has_plenty_vault else Vector3.ZERO,
		"preset": {"relic_count": maxi(2, relics.size())},
	}


static func _collect_player_bases(rt: RmsRuntime, starting_tcs: Dictionary) -> Array[Vector3]:
	var bases: Array[Vector3] = []
	for owner: int in range(1, rt.num_players + 1):
		if starting_tcs.has(owner):
			bases.append(starting_tcs[owner])
			continue
		var pos: Vector2 = rt._frac_to_world(rt.rmPlayerLocXFraction(owner), rt.rmPlayerLocZFraction(owner))
		var y: float = maxf(rt.sea_level + 0.2, AomTerrainRuntime.get_height(pos.x, pos.y))
		bases.append(Vector3(pos.x, y, pos.y))
	return bases


static func _collect_player_teams(rt: RmsRuntime) -> Array[int]:
	var teams: Array[int] = []
	for player_id: int in range(1, rt.num_players + 1):
		teams.append(rt.rmGetPlayerTeam(player_id) + 1)
	return teams


static func _build_localized_water_mesh(rt: RmsRuntime, half: float, step: float, biome: Dictionary, map_seed: int) -> MeshInstance3D:
	var row: int = rt.grid_w + 1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad_count: int = 0
	var wy: float = rt.sea_level
	var inv_w: float = 1.0 / float(maxi(1, rt.grid_w))
	var inv_h: float = 1.0 / float(maxi(1, rt.grid_h))
	for gz in range(rt.grid_h):
		for gx in range(rt.grid_w):
			var i00: int = gz * row + gx
			var i10: int = i00 + 1
			var i01: int = (gz + 1) * row + gx
			var i11: int = i01 + 1
			# Inclui o quad na malha de água apenas se tiver água ou encostar na margem submersa
			var has_w: bool = (
				rt.water_grid[i00] == 1 or rt.water_grid[i10] == 1 or rt.water_grid[i01] == 1 or rt.water_grid[i11] == 1
				or rt.heights[i00] < wy - 0.04 or rt.heights[i10] < wy - 0.04 or rt.heights[i01] < wy - 0.04 or rt.heights[i11] < wy - 0.04
			)
			if not has_w:
				continue
			var x0: float = -half + float(gx) * step
			var x1: float = x0 + step
			var z0: float = -half + float(gz) * step
			var z1: float = z0 + step
			var u0: float = float(gx) * inv_w
			var u1: float = float(gx + 1) * inv_w
			var v0: float = float(gz) * inv_h
			var v1: float = float(gz + 1) * inv_h
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(Vector3(x0, wy, z0))
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u1, v0)); st.add_vertex(Vector3(x1, wy, z0))
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(Vector3(x1, wy, z1))
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(Vector3(x0, wy, z0))
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u1, v1)); st.add_vertex(Vector3(x1, wy, z1))
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(u0, v1)); st.add_vertex(Vector3(x0, wy, z1))
			quad_count += 1
	if quad_count == 0:
		return null
	var water_mesh := MeshInstance3D.new()
	water_mesh.name = "RmsWater"
	water_mesh.mesh = st.commit()
	water_mesh.material_override = AomTerrainRuntime.make_water_material(biome, map_seed, rt.sea_type)
	return water_mesh


static func _add_exact_road_overlay(terrain_root: Node3D, rt: RmsRuntime) -> void:
	var road_tex: Texture2D = AomTerrain.load_texture("greekroada")
	if road_tex == null:
		return
	var row: int = rt.grid_w + 1
	var step: float = rt.map_size_x / float(maxi(1, rt.grid_w))
	var half: float = rt.map_size_x * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad_count: int = 0
	for gz in range(rt.grid_h):
		for gx in range(rt.grid_w):
			var center_idx: int = (gz + 0) * row + gx
			var terrain_name: String = String(rt.terrain_grid[center_idx]).to_lower()
			if not terrain_name.contains("greekroada"):
				continue
			var x0: float = -half + float(gx) * step
			var z0: float = -half + float(gz) * step
			var x1: float = x0 + step
			var z1: float = z0 + step
			var h00: float = rt.heights[center_idx] + 0.035
			var h10: float = rt.heights[center_idx + 1] + 0.035
			var h01: float = rt.heights[center_idx + row] + 0.035
			var h11: float = rt.heights[center_idx + row + 1] + 0.035
			st.set_normal(Vector3.UP); st.set_uv(Vector2(x0 / 4.0, z0 / 4.0)); st.add_vertex(Vector3(x0, h00, z0))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(x1 / 4.0, z0 / 4.0)); st.add_vertex(Vector3(x1, h10, z0))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(x1 / 4.0, z1 / 4.0)); st.add_vertex(Vector3(x1, h11, z1))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(x0 / 4.0, z0 / 4.0)); st.add_vertex(Vector3(x0, h00, z0))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(x1 / 4.0, z1 / 4.0)); st.add_vertex(Vector3(x1, h11, z1))
			st.set_normal(Vector3.UP); st.set_uv(Vector2(x0 / 4.0, z1 / 4.0)); st.add_vertex(Vector3(x0, h01, z1))
			quad_count += 1
	if quad_count == 0:
		return
	var mesh: ArrayMesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = road_tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.texture_repeat = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mesh.surface_set_material(0, mat)
	var road := MeshInstance3D.new()
	road.name = "AcropolisGreekRoadOverlay"
	road.mesh = mesh
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	terrain_root.add_child(road)


static func _commit_multimesh_custom(parent: Node3D, node_name: String, positions: Array[Vector3], mesh: Mesh, y_offset: float) -> void:
	if positions.is_empty() or mesh == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = positions.size()
	mm.mesh = mesh
	for i in range(positions.size()):
		var p: Vector3 = positions[i]
		var yaw: float = float((i * 73) % 360) * (PI / 180.0)
		var sc: float = 0.72 + float((i * 37) % 48) * 0.01
		var xform := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc, sc)), p + Vector3(0.0, y_offset, 0.0))
		mm.set_instance_transform(i, xform)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


static func _make_boulder_mesh(rock_tex: Texture2D) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: int = 4
	var segs: int = 7
	var pts: Array[Array] = []
	for r in range(rings + 1):
		var v: float = float(r) / float(rings)
		var phi: float = v * PI
		var ring_pts: Array[Vector3] = []
		for s in range(segs):
			var u: float = float(s) / float(segs)
			var theta: float = u * TAU
			var rad: float = sin(phi) * (0.68 + 0.18 * sin(theta * 3.0 + float(r) * 1.4) + 0.11 * cos(theta * 2.0 - float(r)))
			var py: float = (cos(phi) * 0.42 + 0.32) * (0.9 + 0.14 * cos(theta * 2.0))
			if py < 0.0:
				py = 0.0
			ring_pts.append(Vector3(cos(theta) * rad, py, sin(theta) * rad * 0.88))
		pts.append(ring_pts)
	for r in range(rings):
		for s in range(segs):
			var sn: int = (s + 1) % segs
			var a: Vector3 = pts[r][s]
			var b: Vector3 = pts[r][sn]
			var c: Vector3 = pts[r + 1][sn]
			var d: Vector3 = pts[r + 1][s]
			st.set_uv(Vector2(float(s) / float(segs), float(r) / float(rings))); st.add_vertex(a)
			st.set_uv(Vector2(float(s + 1) / float(segs), float(r) / float(rings))); st.add_vertex(b)
			st.set_uv(Vector2(float(s + 1) / float(segs), float(r + 1) / float(rings))); st.add_vertex(c)
			st.set_uv(Vector2(float(s) / float(segs), float(r) / float(rings))); st.add_vertex(a)
			st.set_uv(Vector2(float(s + 1) / float(segs), float(r + 1) / float(rings))); st.add_vertex(c)
			st.set_uv(Vector2(float(s) / float(segs), float(r + 1) / float(rings))); st.add_vertex(d)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	if rock_tex != null:
		mat.albedo_texture = rock_tex
		mat.albedo_color = Color(0.92, 0.90, 0.86)
	else:
		mat.albedo_color = Color(0.52, 0.49, 0.44)
	mat.roughness = 0.94
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func _make_grass_tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base_col := Color(0.28, 0.44, 0.17)
	var tip_col := Color(0.50, 0.66, 0.26)
	for i in range(4):
		var ang: float = float(i) * (PI * 0.25)
		var dx: float = cos(ang) * 0.26
		var dz: float = sin(ang) * 0.26
		var lean_x: float = -sin(ang) * 0.12
		var lean_z: float = cos(ang) * 0.12
		var h: float = 0.42 + float(i % 2) * 0.14
		st.set_color(base_col); st.set_normal(Vector3.UP); st.add_vertex(Vector3(-dx, 0.0, -dz))
		st.set_color(base_col); st.set_normal(Vector3.UP); st.add_vertex(Vector3(dx, 0.0, dz))
		st.set_color(tip_col); st.set_normal(Vector3.UP); st.add_vertex(Vector3(lean_x, h, lean_z))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.backlight_enabled = true
	mat.backlight = Color(0.32, 0.48, 0.18)
	mat.roughness = 0.88
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func _make_lilypad_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center_col := Color(0.16, 0.38, 0.18)
	var edge_col := Color(0.24, 0.48, 0.22)
	var segs: int = 7
	for s in range(segs):
		var a0: float = 0.18 + float(s) * ((TAU - 0.36) / float(segs))
		var a1: float = 0.18 + float(s + 1) * ((TAU - 0.36) / float(segs))
		st.set_color(center_col); st.set_normal(Vector3.UP); st.add_vertex(Vector3(0.0, 0.0, 0.0))
		st.set_color(edge_col); st.set_normal(Vector3.UP); st.add_vertex(Vector3(cos(a0) * 0.46, 0.01, sin(a0) * 0.46))
		st.set_color(edge_col); st.set_normal(Vector3.UP); st.add_vertex(Vector3(cos(a1) * 0.46, 0.01, sin(a1) * 0.46))
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.72
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func _make_pillar_mesh(rock_tex: Texture2D) -> ArrayMesh:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.56
	cyl.height = 3.0
	cyl.radial_segments = 10
	var st := SurfaceTool.new()
	st.create_from(cyl, 0)
	var mat := StandardMaterial3D.new()
	if rock_tex != null:
		mat.albedo_texture = rock_tex
		mat.albedo_color = Color(0.88, 0.84, 0.74)
	else:
		mat.albedo_color = Color(0.78, 0.73, 0.62)
	mat.roughness = 0.82
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func _spawn_snow_particles(parent: Node3D, arena_size: float) -> void:
	var p := CPUParticles3D.new()
	p.name = "TundraSnowParticles"
	p.position = Vector3(0.0, 26.0, 0.0)
	p.amount = 160
	p.lifetime = 4.5
	p.preprocess = 2.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(arena_size * 0.45, 2.0, arena_size * 0.45)
	p.direction = Vector3(0.15, -1.0, 0.1)
	p.initial_velocity_min = 4.5
	p.initial_velocity_max = 7.5
	var m := BoxMesh.new()
	m.size = Vector3(0.18, 0.18, 0.18)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.97, 1.0, 0.85)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material = mat
	p.mesh = m
	parent.add_child(p)


static func _resolve_aom_biome(rt: RmsRuntime, fallback_biome: String) -> String:
	var bt: String = rt.base_terrain.to_lower()
	var lgt: String = rt.lighting_set.to_lower()
	var st: String = rt.sea_type.to_lower()
	if lgt == "erebus" or st.contains("styx") or bt.contains("hades"):
		return "erebus_volcanic"
	if lgt == "alfheim":
		return "alfheim"
	if bt.contains("snow") or bt.contains("tundra") or bt.contains("cliffnorse") or st.contains("norwegian") or st.contains("north atlantic"):
		return "nordic_tundra"
	if bt.contains("marsh") or st.contains("marsh"):
		return "rainforest"
	if bt.contains("savannah") or st.contains("savannah"):
		return "savannah"
	if bt.contains("sand") or bt.contains("cliffegypt") or st.contains("nile") or st.contains("red sea"):
		return "nile_desert"
	if bt.contains("grass") or st.contains("mediterranean") or st.contains("greek"):
		return "mediterranean"
	return fallback_biome


static func _resolve_cliff_texture_stem(rt: RmsRuntime) -> String:
	match rt.dominant_cliff_type:
		"norse": return "cliffnorsea"
		"egyptian": return "cliffegyptiana"
		"hades": return "hadescliff"
		"greek", "greek rock": return "cliffgreeka"
		_: return ""


static func _terrain_tile_color(ttype: String, height: float, sea_level: float) -> Color:
	var t: String = ttype.to_lower()
	if height < sea_level - 0.1 or t.contains("water"):
		return Color(0.55, 0.50, 0.38)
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
	return Color(0.56, 0.72, 0.38)

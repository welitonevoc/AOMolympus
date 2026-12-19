class_name RmsRuntime
extends RefCounted
## Runtime completo da API `rm*` do Age of Mythology (BRandomMapGenerator) para executar os 27 scripts `.xs` oficiais.
## Implementa: áreas orgânicas multi-blob, penhascos com paredes e rampas (clifftypes),
## camadas concêntricas de terreno (rmAddAreaTerrainLayer), conexões/vaus/desfiladeiros,
## fairlocs, grade real de passabilidade, triggers/VC e recursos por jogador.

const TILE_METERS: float = 2.0

## Códigos da grade de passabilidade (passability_grid)
const PASS_LAND: int = 0
const PASS_WATER: int = 1
const PASS_SHALLOWS: int = 2
const PASS_CLIFF_BLOCKED: int = 3
const PASS_ICE_NO_BUILD: int = 4

## Tabelas oficiais de clifftypes.xmb (data/aom_official/clifftypes.json)
const CLIFF_TYPES: Dictionary = {
	"norse": {"top": "SnowB", "side": "CliffNorseA", "edge": "CliffNorseB"},
	"greek": {"top": "GrassDirt25", "side": "CliffGreekA", "edge": "GrassDirt50"},
	"greek rock": {"top": "CliffGreekA", "side": "CliffGreekA", "edge": "CliffGreekB"},
	"egyptian": {"top": "SandA", "side": "CliffEgyptianA", "edge": "SandDirt50"},
	"hades": {"top": "Hades9", "side": "HadesCliff", "edge": "HadesBuildable2"},
}

## Tabelas oficiais de forest.xmb (data/aom_official/forest.json)
const FOREST_TYPES: Dictionary = {
	"oak forest": {"floor": "ForestFloorOak", "trees": ["Oak Tree"]},
	"palm forest": {"floor": "ForestFloorPalm", "trees": ["Palm"]},
	"pine forest": {"floor": "ForestFloorPine", "trees": ["Pine"]},
	"snow pine forest": {"floor": "ForestFloorPineSnow", "trees": ["Pine Snow"]},
	"autumn oak forest": {"floor": "ForestFloorOak", "trees": ["Oak Autumn"]},
	"mixed oak forest": {"floor": "ForestFloorPine", "trees": ["Pine", "Oak Tree"]},
	"minxed oak forest": {"floor": "ForestFloorPine", "trees": ["Pine", "Oak Tree"]},
	"mixed pine forest": {"floor": "ForestFloorPineSnow", "trees": ["Pine", "Pine Snow"]},
	"hades forest": {"floor": "ForestFloorDeadPine", "trees": ["Pine Dead"]},
	"mixed palm forest": {"floor": "ForestFloorPalm", "trees": ["Palm", "Oak Tree"]},
	"savannah forest": {"floor": "ForestFloorSavannah", "trees": ["Savannah Tree"]},
	"tundra forest": {"floor": "ForestFloorTundra", "trees": ["Pine Snow", "Pine"]},
	"marsh forest": {"floor": "ForestFloorMarsh", "trees": ["Oak Tree", "Palm"]},
	"gaia forest": {"floor": "ForestFloorGaia", "trees": ["Oak Tree"]},
}

var rng := RandomNumberGenerator.new()
var map_size_x: float = 258.0
var map_size_z: float = 258.0
var grid_w: int = 129
var grid_h: int = 129
var sea_level: float = 0.0
var sea_type: String = "mediterranean sea"
var base_terrain: String = "GrassDirt25"
var lighting_set: String = ""
var vc_file: String = ""
var gaia_civ: int = 0
var dominant_cliff_type: String = ""

var heights: PackedFloat32Array = PackedFloat32Array()
var terrain_grid: PackedStringArray = PackedStringArray()
var water_grid: PackedByteArray = PackedByteArray()
var cliff_grid: PackedByteArray = PackedByteArray()       # 0=normal, 1=parede penhasco, 2=rampa
var no_build_grid: PackedByteArray = PackedByteArray()    # 0=construível, 1=proibido construir
var passability_grid: PackedByteArray = PackedByteArray() # PASS_*
var near_water_grid: PackedByteArray = PackedByteArray()  # 1=próximo de água real (praia/costa)
var _base_was_water: bool = false

var num_players: int = 2
var player_locs: Array[Vector2] = []
var player_teams: Array[int] = [0, 0, 1]
var player_cultures: Array[int] = [0, 0, 2]
var player_civs: Array[int] = [0, 0, 2]
var player_bonus_resources: Dictionary = {} # pid -> {"food": 0.0, "wood": 0.0, "gold": 0.0, "favor": 0.0}

var _placement_team: int = -1
var _placement_sec_min: float = 0.0
var _placement_sec_max: float = 1.0
var _team_spacing_mod: float = 1.0
var _player_areas: Dictionary = {} # pid -> aid
var _team_areas: Dictionary = {}   # tid -> aid

var _classes: Dictionary = {}      # name -> id
var _class_areas: Dictionary = {}  # class_id -> Array[Vector2]
var _constraints: Array[Dictionary] = []
var _areas: Array[Dictionary] = []
var _area_names: Dictionary = {}   # name -> id
var _object_defs: Array[Dictionary] = []
var _placed_objects: Array[Dictionary] = []
var _class_discs: Dictionary = {}   # class_id -> Array[Vector3] (x, z, raio em metros)
var _tag_grid: Dictionary = {}      # tag -> { Vector2i(célula) -> Array[Vector2] }
var _tag_cache: Dictionary = {}     # tipo (minúsculo) -> PackedStringArray
const TAG_CELL_M: float = 12.0
var _fair_locs: Array[Dictionary] = []
var _placed_fair_locs: Dictionary = {}
var _connections: Array[Dictionary] = []

var _triggers: Array[Dictionary] = []
var _trigger_names: Dictionary = {}
var _active_trigger_id: int = -1

var map_rules: Dictionary = {}


func setup(p_seed: int, p_num_players: int = 2, p_cultures: Array[int] = [], p_civs: Array[int] = []) -> void:
	rng.seed = p_seed
	num_players = maxi(2, p_num_players)
	player_locs.clear()
	player_teams.clear()
	player_cultures.clear()
	player_civs.clear()
	player_bonus_resources.clear()
	for i in range(num_players + 1):
		player_locs.append(Vector2(0.5, 0.5))
		player_teams.append(0 if i == 0 else ((i - 1) % 2))
		var cul: int = p_cultures[i] if i < p_cultures.size() else (0 if i <= 1 else 2)
		var civ: int = p_civs[i] if i < p_civs.size() else cul
		player_cultures.append(cul)
		player_civs.append(civ)
		player_bonus_resources[i] = {"food": 0.0, "wood": 0.0, "gold": 0.0, "favor": 0.0}


# ── Utilitários & Matemática ─────────────────────────────────────────────────

func rmSetStatusText(_txt: Variant, _pct: Variant) -> void:
	pass

func rmEchoInfo(_txt: Variant) -> void:
	pass

func rmRandFloat(lo: Variant, hi: Variant) -> float:
	var a: float = float(lo)
	var b: float = float(hi)
	return rng.randf_range(minf(a, b), maxf(a, b))

func rmRandInt(lo: Variant, hi: Variant) -> int:
	var a: int = int(lo)
	var b: int = int(hi)
	return rng.randi_range(mini(a, b), maxi(a, b))

func rmDegreesToRadians(deg: Variant) -> float:
	return deg_to_rad(float(deg))

func rmXTilesToFraction(tiles: Variant) -> float:
	return float(tiles) / float(maxi(1, grid_w))

func rmZTilesToFraction(tiles: Variant) -> float:
	return float(tiles) / float(maxi(1, grid_h))

func rmXFractionToMeters(frac: Variant) -> float:
	return float(frac) * map_size_x

func rmAreaTilesToFraction(tiles: Variant) -> float:
	return float(tiles) / float(maxi(1, grid_w * grid_h))

func rmAreaFractionToTiles(frac: Variant) -> int:
	return int(float(frac) * float(grid_w * grid_h))


# ── Mapa & Terreno ───────────────────────────────────────────────────────────

func rmSetMapSize(sx: Variant, sz: Variant) -> void:
	map_size_x = maxf(80.0, float(sx))
	map_size_z = maxf(80.0, float(sz))
	grid_w = maxi(32, int(round(map_size_x / TILE_METERS)))
	grid_h = maxi(32, int(round(map_size_z / TILE_METERS)))
	var total: int = (grid_w + 1) * (grid_h + 1)
	heights.resize(total)
	heights.fill(0.0)
	terrain_grid.resize(total)
	terrain_grid.fill(base_terrain)
	water_grid.resize(total)
	water_grid.fill(0)
	cliff_grid.resize(total)
	cliff_grid.fill(0)
	no_build_grid.resize(total)
	no_build_grid.fill(0)
	passability_grid.resize(total)
	passability_grid.fill(PASS_LAND)

func rmSetSeaLevel(lvl: Variant) -> void:
	sea_level = float(lvl)

func rmSetSeaType(stype: Variant) -> void:
	sea_type = String(stype)

func rmSetLightingSet(lset: Variant) -> void:
	lighting_set = String(lset)

func rmTerrainInitialize(ttype: Variant, height: Variant = 0.0) -> void:
	var ts: String = String(ttype)
	var h: float = float(height)
	base_terrain = ts
	terrain_grid.fill(ts)
	var tl: String = ts.to_lower()
	if tl.contains("water"):
		_base_was_water = true
		water_grid.fill(1)
		heights.fill(sea_level - 3.6)
	else:
		_base_was_water = false
		water_grid.fill(0)
		heights.fill(h)
		if tl.contains("cliff"):
			cliff_grid.fill(1)
			if dominant_cliff_type == "":
				if tl.contains("norse"): dominant_cliff_type = "norse"
				elif tl.contains("egypt"): dominant_cliff_type = "egyptian"
				elif tl.contains("hades"): dominant_cliff_type = "hades"
				else: dominant_cliff_type = "greek"

func rmSetGaiaCiv(civ: Variant) -> void:
	gaia_civ = int(civ)

func rmAddPlayerResource(pid: Variant, res: Variant, amt: Variant) -> void:
	var p: int = int(pid)
	var rk: String = String(res).to_lower().strip_edges()
	if not player_bonus_resources.has(p):
		player_bonus_resources[p] = {"food": 0.0, "wood": 0.0, "gold": 0.0, "favor": 0.0}
	if player_bonus_resources[p].has(rk):
		player_bonus_resources[p][rk] = float(player_bonus_resources[p][rk]) + float(amt)


# ── Jogadores ────────────────────────────────────────────────────────────────

func rmSetTeamSpacingModifier(mod: Variant) -> void:
	_team_spacing_mod = clampf(float(mod), 0.25, 2.0)

func rmSetPlacementTeam(t: Variant) -> void:
	_placement_team = int(t)

func rmSetPlacementSection(a: Variant, b: Variant) -> void:
	_placement_sec_min = float(a)
	_placement_sec_max = float(b)

func _target_players_for_placement() -> Array[int]:
	var pids: Array[int] = []
	for i in range(1, num_players + 1):
		if _placement_team < 0 or rmGetPlayerTeam(i) == _placement_team:
			pids.append(i)
	if pids.is_empty():
		for i in range(1, num_players + 1):
			pids.append(i)
	return pids

func rmPlacePlayersCircular(min_frac: Variant, max_frac: Variant, angle_var: Variant = 0.0) -> void:
	var r: float = clampf((float(min_frac) + float(max_frac)) * 0.5, 0.14, 0.44)
	var av: float = float(angle_var)
	var pids: Array[int] = _target_players_for_placement()
	var sec_span: float = _placement_sec_max - _placement_sec_min
	if sec_span <= 0.01:
		sec_span = 1.0
	var start_ang: float = _placement_sec_min * TAU + rng.randf_range(0.0, TAU if sec_span >= 0.99 else 0.12)
	for idx in range(pids.size()):
		var pid: int = pids[idx]
		var frac_t: float = (float(idx) + 0.5) / float(maxi(1, pids.size())) if sec_span < 0.99 else float(idx) / float(maxi(1, pids.size()))
		var ang: float = start_ang + frac_t * sec_span * TAU + rng.randf_range(-av, av)
		var px: float = clampf(0.5 + cos(ang) * r, 0.10, 0.90)
		var pz: float = clampf(0.5 + sin(ang) * r, 0.10, 0.90)
		player_locs[pid] = Vector2(px, pz)
		_record_class_pos(rmClassID("player"), _frac_to_world(px, pz))

func rmPlacePlayersSquare(dist: Variant, dist_var: Variant = 0.05, spacing_var: Variant = 0.05) -> void:
	# O percurso começa no meio da borda inferior: 0.25 esquerda, 0.5 cima, 0.75 direita.
	var pids: Array[int] = _target_players_for_placement()
	var span: float = _placement_sec_max - _placement_sec_min
	if span <= 0.01:
		span = 1.0
	var base_dist: float = clampf(float(dist), 0.05, 0.44)
	var distance_var: float = clampf(absf(float(dist_var)), 0.0, 0.15)
	var spacing: float = clampf(absf(float(spacing_var)), 0.0, 0.15)
	var start: float = _placement_sec_min
	for idx in range(pids.size()):
		var pid: int = pids[idx]
		var part: float = float(idx) / float(maxi(1, pids.size())) if span >= 0.99 else (float(idx) + 0.5) / float(maxi(1, pids.size()))
		var t: float = fposmod(start + part * span + rng.randf_range(-spacing, spacing) / float(maxi(1, pids.size())), 1.0)
		var r: float = clampf(base_dist + rng.randf_range(-distance_var, distance_var), 0.05, 0.44)
		var edge: float = t * 4.0
		var offset: Vector2
		if edge < 1.0:
			offset = Vector2(-minf(edge * 2.0, 1.0) * r, (-1.0 + maxf(0.0, edge - 0.5) * 2.0) * r)
		elif edge < 2.0:
			var e: float = edge - 1.0
			offset = Vector2((-1.0 + maxf(0.0, e - 0.5) * 2.0) * r, minf(e * 2.0, 1.0) * r)
		elif edge < 3.0:
			var e: float = edge - 2.0
			offset = Vector2(minf(e * 2.0, 1.0) * r, (1.0 - maxf(0.0, e - 0.5) * 2.0) * r)
		else:
			var e: float = edge - 3.0
			offset = Vector2((1.0 - maxf(0.0, e - 0.5) * 2.0) * r, -minf(e * 2.0, 1.0) * r)
		var loc: Vector2 = Vector2(clampf(0.5 + offset.x, 0.06, 0.94), clampf(0.5 + offset.y, 0.06, 0.94))
		player_locs[pid] = loc
		_record_class_pos(rmClassID("player"), _frac_to_world(loc.x, loc.y))

func rmPlacePlayersLine(x1: Variant, z1: Variant, x2: Variant, z2: Variant, _dist: Variant = 0.0, _var: Variant = 0.0) -> void:
	var pids: Array[int] = _target_players_for_placement()
	for idx in range(pids.size()):
		var pid: int = pids[idx]
		var t: float = 0.5 if pids.size() == 1 else float(idx) / float(pids.size() - 1)
		var px: float = clampf(lerpf(float(x1), float(x2), t), 0.08, 0.92)
		var pz: float = clampf(lerpf(float(z1), float(z2), t), 0.08, 0.92)
		player_locs[pid] = Vector2(px, pz)
		_record_class_pos(rmClassID("player"), _frac_to_world(px, pz))

func rmPlayerLocXFraction(pid: Variant) -> float:
	return player_locs[clampi(int(pid), 0, player_locs.size() - 1)].x

func rmPlayerLocZFraction(pid: Variant) -> float:
	return player_locs[clampi(int(pid), 0, player_locs.size() - 1)].y

func rmGetPlayerCulture(pid: Variant) -> int:
	return player_cultures[clampi(int(pid), 0, player_cultures.size() - 1)]

func rmGetPlayerTeam(pid: Variant) -> int:
	return player_teams[clampi(int(pid), 0, player_teams.size() - 1)]

func rmGetPlayerCiv(pid: Variant) -> int:
	return player_civs[clampi(int(pid), 0, player_civs.size() - 1)]

func rmGetNumberPlayersOnTeam(tid: Variant) -> int:
	var t: int = int(tid)
	var c: int = 0
	for i in range(1, num_players + 1):
		if player_teams[i] == t:
			c += 1
	return maxi(1, c)


# ── Classes & Restrições ─────────────────────────────────────────────────────

func rmDefineClass(cname: Variant) -> int:
	var n: String = String(cname)
	if not _classes.has(n):
		var cid: int = _classes.size()
		_classes[n] = cid
		_class_areas[cid] = []
		_class_discs[cid] = []
	return _classes[n]

func rmClassID(cname: Variant) -> int:
	return rmDefineClass(cname)

func _record_class_pos(cid: int, world_pos: Vector2, radius_m: float = 0.0) -> void:
	if not _class_areas.has(cid):
		_class_areas[cid] = []
	_class_areas[cid].append(world_pos)
	if not _class_discs.has(cid):
		_class_discs[cid] = []
	_class_discs[cid].append(Vector3(world_pos.x, world_pos.y, radius_m))

func rmCreateBoxConstraint(_name: Variant, x1: Variant, z1: Variant, x2: Variant, z2: Variant, fail_inside: Variant = null) -> int:
	_constraints.append({
		"kind": "box",
		"x1": minf(float(x1), float(x2)), "z1": minf(float(z1), float(z2)),
		"x2": maxf(float(x1), float(x2)), "z2": maxf(float(z1), float(z2)),
		"fail_inside": bool(fail_inside) if fail_inside != null else false
	})
	return _constraints.size() - 1

func rmCreateClassDistanceConstraint(_name: Variant, cid: Variant, dist: Variant) -> int:
	_constraints.append({"kind": "class_dist", "cid": int(cid), "dist": float(dist)})
	return _constraints.size() - 1

func rmCreateTypeDistanceConstraint(_name: Variant, obj_type: Variant, dist: Variant) -> int:
	_constraints.append({"kind": "type_dist", "type": String(obj_type).to_lower(), "dist": float(dist)})
	return _constraints.size() - 1

func rmCreateTerrainDistanceConstraint(_name: Variant, ttype: Variant, passable: Variant, dist: Variant) -> int:
	_constraints.append({"kind": "terrain_dist", "type": String(ttype).to_lower(), "passable": bool(passable), "dist": float(dist)})
	return _constraints.size() - 1

func rmCreateTerrainMaxDistanceConstraint(_name: Variant, ttype: Variant, passable: Variant, dist: Variant) -> int:
	_constraints.append({"kind": "terrain_max", "type": String(ttype).to_lower(), "passable": bool(passable), "dist": float(dist)})
	return _constraints.size() - 1

func rmCreateEdgeDistanceConstraint(_name: Variant, area_or_dist: Variant, dist_opt: Variant = null) -> int:
	if dist_opt != null:
		_constraints.append({"kind": "area_edge_dist", "aid": int(area_or_dist), "dist": float(dist_opt)})
	else:
		_constraints.append({"kind": "edge_dist", "dist": float(area_or_dist)})
	return _constraints.size() - 1

func rmCreateAreaDistanceConstraint(_name: Variant, aid: Variant, dist: Variant) -> int:
	_constraints.append({"kind": "area_dist", "aid": int(aid), "dist": float(dist)})
	return _constraints.size() - 1

func rmCreateCliffRampConstraint(_name: Variant, aid: Variant) -> int:
	_constraints.append({"kind": "cliff_ramp", "aid": int(aid)})
	return _constraints.size() - 1

func rmCreateCliffEdgeMaxDistanceConstraint(_name: Variant, aid: Variant, dist: Variant) -> int:
	_constraints.append({"kind": "cliff_edge_max", "aid": int(aid), "dist": float(dist)})
	return _constraints.size() - 1


# ── Áreas (Multi-Blob, Penhascos + Rampas, Camadas Concêntricas) ─────────────

func rmCreateArea(aname: Variant, parent: Variant = -1) -> int:
	var n: String = String(aname)
	var aid: int = _areas.size()
	_area_names[n] = aid
	_areas.append({
		"id": aid, "name": n, "parent": int(parent),
		"size_min": 0.01, "size_max": 0.02,
		"loc": Vector2(0.5, 0.5), "has_loc": false,
		"terrain": "", "forest": "", "water": "",
		"base_height": 0.0, "has_height": false,
		"cliff_height": 0.0, "cliff_type": "",
		"cliff_paint_side": true, "cliff_paint_top": false, "cliff_paint_edge": true,
		"cliff_edge_count": 0, "cliff_edge_size": 0.0, "cliff_edge_var": 0.0, "cliff_edge_spacing": 0.0,
		"cliff_avoid_classes": [],
		"terrain_layers": [], "layer_variance": false,
		"min_blobs": 1, "max_blobs": 1, "min_blob_dist": 0.0, "max_blob_dist": 0.0,
		"coherence": 0.5, "smooth_dist": 2, "height_blend": 2,
		"classes": [], "constraints": [], "built": false,
		"radius_m": 12.0, "segments": [], "points": [], "ramp_points": []
	})
	return aid

func rmAreaID(aname: Variant) -> int:
	return int(_area_names.get(String(aname), -1))

func rmSetAreaSize(aid: Variant, smin: Variant, smax: Variant = -1.0) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["size_min"] = float(smin)
		_areas[a]["size_max"] = float(smin) if float(smax) < 0.0 else float(smax)

func rmSetAreaLocation(aid: Variant, fx: Variant, fz: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["loc"] = Vector2(float(fx), float(fz))
		_areas[a]["has_loc"] = true

func rmSetAreaLocPlayer(aid: Variant, pid: Variant) -> void:
	rmSetAreaLocation(aid, rmPlayerLocXFraction(pid), rmPlayerLocZFraction(pid))

func rmSetAreaLocTeam(aid: Variant, tid: Variant) -> void:
	var t: int = int(tid)
	for i in range(1, num_players + 1):
		if rmGetPlayerTeam(i) == t:
			rmSetAreaLocPlayer(aid, i)
			return
	rmSetAreaLocPlayer(aid, clampi(t + 1, 1, num_players))

func rmSetAreaTerrainType(aid: Variant, ttype: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["terrain"] = String(ttype)

func rmSetAreaForestType(aid: Variant, ftype: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["forest"] = String(ftype)

func rmSetAreaWaterType(aid: Variant, wtype: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		var wt: String = String(wtype)
		_areas[a]["water"] = wt
		if sea_type.is_empty() and not wt.is_empty():
			sea_type = wt

func rmSetAreaBaseHeight(aid: Variant, h: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["base_height"] = float(h)
		_areas[a]["has_height"] = true

func rmSetAreaCliffHeight(aid: Variant, h: Variant, _a: Variant = 0.0, _b: Variant = 0.0) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["cliff_height"] = float(h)

func rmSetAreaCliffType(aid: Variant, ctype: Variant) -> void:
	var a: int = int(aid)
	var ct: String = String(ctype).strip_edges().to_lower()
	if a >= 0 and a < _areas.size():
		_areas[a]["cliff_type"] = ct
	if dominant_cliff_type == "" and ct != "":
		dominant_cliff_type = ct

func rmSetAreaCliffPainting(aid: Variant, paint_side: Variant, paint_top: Variant, paint_edge: Variant, _d: Variant = 0.0, _e: Variant = false) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["cliff_paint_side"] = bool(paint_side)
		_areas[a]["cliff_paint_top"] = bool(paint_top)
		_areas[a]["cliff_paint_edge"] = bool(paint_edge)

func rmSetAreaCliffEdge(aid: Variant, count: Variant, size: Variant, variance: Variant, spacing: Variant, _map_edge: Variant = 0) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["cliff_edge_count"] = maxi(0, int(count))
		_areas[a]["cliff_edge_size"] = clampf(float(size), 0.0, 1.0)
		_areas[a]["cliff_edge_var"] = float(variance)
		_areas[a]["cliff_edge_spacing"] = float(spacing)

func rmAddAreaCliffEdgeAvoidClass(aid: Variant, cid: Variant, dist: Variant = 0.0) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["cliff_avoid_classes"].append({"cid": int(cid), "dist": float(dist)})

func rmAddAreaTerrainLayer(aid: Variant, ttype: Variant, min_d: Variant, max_d: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["terrain_layers"].append({"terrain": String(ttype), "min_d": float(min_d), "max_d": float(max_d)})

func rmSetAreaTerrainLayerVariance(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["layer_variance"] = bool(v)

func rmAddAreaToClass(aid: Variant, cid: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["classes"].append(int(cid))

func rmAddAreaConstraint(aid: Variant, cid: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["constraints"].append(int(cid))

func rmSetAreaCoherence(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["coherence"] = clampf(float(v), 0.0, 1.0)

func rmSetAreaMinBlobs(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["min_blobs"] = maxi(1, int(v))

func rmSetAreaMaxBlobs(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["max_blobs"] = maxi(1, int(v))

func rmSetAreaMinBlobDistance(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["min_blob_dist"] = maxf(0.0, float(v))

func rmSetAreaMaxBlobDistance(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["max_blob_dist"] = maxf(0.0, float(v))

func rmSetAreaSmoothDistance(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["smooth_dist"] = maxi(1, int(v))

func rmSetAreaHeightBlend(aid: Variant, v: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size(): _areas[a]["height_blend"] = maxi(1, int(v))

func rmSetAreaWarnFailure(_aid: Variant, _v: Variant) -> void:
	pass

func rmAddAreaInfluenceSegment(aid: Variant, x1: Variant, z1: Variant, x2: Variant, z2: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["segments"].append([Vector2(float(x1), float(z1)), Vector2(float(x2), float(z2))])

func rmAddAreaInfluencePoint(aid: Variant, x: Variant, z: Variant) -> void:
	var a: int = int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["points"].append(Vector2(float(x), float(z)))

func rmSetPlayerArea(pid: Variant, aid: Variant) -> void:
	_player_areas[int(pid)] = int(aid)

func rmSetTeamArea(tid: Variant, aid: Variant) -> void:
	_team_areas[int(tid)] = int(aid)


func rmBuildArea(aid_v: Variant) -> bool:
	var aid: int = int(aid_v)
	if aid < 0 or aid >= _areas.size() or _areas[aid]["built"]:
		return false
	var area: Dictionary = _areas[aid]

	var center_frac: Vector2 = area["loc"]
	if not area["has_loc"]:
		var segs: Array = area.get("segments", [])
		var pts: Array = area.get("points", [])
		if not segs.is_empty():
			var s0: Array = segs[0]
			center_frac = (s0[0] + s0[1]) * 0.5
		elif not pts.is_empty():
			center_frac = pts[0]
		else:
			var found: bool = false
			var parent_id: int = int(area.get("parent", -1))
			for _try in range(40):
				var cand_f: Vector2
				if parent_id >= 0 and parent_id < _areas.size() and _areas[parent_id]["built"]:
					var p_loc: Vector2 = _areas[parent_id]["loc"]
					var p_r_frac: float = float(_areas[parent_id]["radius_m"]) / maxf(1.0, map_size_x)
					cand_f = p_loc + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, p_r_frac * 0.85)
					cand_f = Vector2(clampf(cand_f.x, 0.06, 0.94), clampf(cand_f.y, 0.06, 0.94))
				else:
					cand_f = Vector2(rng.randf_range(0.08, 0.92), rng.randf_range(0.08, 0.92))
				var cand_w: Vector2 = _frac_to_world(cand_f.x, cand_f.y)
				if _check_constraints(cand_w, area["constraints"], 1.0, true):
					center_frac = cand_f
					found = true
					break
			if not found:
				center_frac = Vector2(rng.randf_range(0.14, 0.86), rng.randf_range(0.14, 0.86))
		area["loc"] = center_frac
		area["has_loc"] = true

	var center_w: Vector2 = _frac_to_world(center_frac.x, center_frac.y)
	# Quando o script passa rmSetAreaLocation(rand, rand) + constraints (ex.: 60 poças de Tundra ou colinas de Alfheim),
	# rejeita a área se violar player/settlement/pond constraints (evita poças sobre o TC e respeita failCount!).
	if area["has_loc"] and not area["constraints"].is_empty():
		var aname_l: String = String(area["name"]).to_lower()
		var is_core_player: bool = aname_l.begins_with("player") or aname_l.begins_with("team") or aname_l.begins_with("core") or aname_l.begins_with("forest one") or aname_l.begins_with("forest two")
		if not is_core_player and not _check_constraints(center_w, area["constraints"], 1.0, true):
			return false
	area["built"] = true
	var area_frac: float = rng.randf_range(float(area["size_min"]), float(area["size_max"]))
	var radius_m: float = sqrt(maxf(0.0001, area_frac) * map_size_x * map_size_z / PI)
	# Em mapas como Watering Hole / Marsh / Archipelago, rmSetAreaSize(id, 1.0, 1.0) significa
	# "crescer até encostar nas constraints de classe (center/island/bonusIsland)", preservando os canais de água!
	if area_frac >= 0.75 and not area["constraints"].is_empty():
		var max_r: float = map_size_x * 0.34
		for c_id in area["constraints"]:
			var c_idx: int = int(c_id)
			if c_idx < 0 or c_idx >= _constraints.size():
				continue
			var c: Dictionary = _constraints[c_idx]
			if String(c.get("kind", "")) == "class_dist":
				var cid_avoid: int = int(c.get("cid", -1))
				var req_gap: float = float(c.get("dist", 15.0))
				for p_avoid in _class_areas.get(cid_avoid, []):
					var d_p: float = center_w.distance_to(p_avoid)
					if d_p > 4.0:
						max_r = minf(max_r, maxf(24.0, d_p - req_gap))
		radius_m = minf(radius_m, max_r)
	area["radius_m"] = radius_m

	for cid in area["classes"]:
		_record_class_pos(int(cid), center_w, radius_m)

	var coherence: float = float(area.get("coherence", 0.5))
	var smooth_d: float = float(area.get("smooth_dist", 2))
	var h_blend: float = float(area.get("height_blend", 2))
	var blend_tiles: float = clampf(h_blend + smooth_d * 0.16, 2.0, 12.0)
	var p1: float = rng.randf_range(0.0, TAU)
	var p2: float = rng.randf_range(0.0, TAU)
	var amp: float = (1.0 - coherence) * 0.28
	var is_water_area: bool = String(area["water"]) != ""
	var is_forest_area: bool = String(area["forest"]) != ""
	var segs_arr: Array = area.get("segments", [])
	var pts_arr: Array = area.get("points", [])

	# Pré-calcula arcos de penhasco e rampas se for área com cliff
	var cliff_arcs: Array = _compute_cliff_arcs(area, center_w, radius_m)

	var centers_to_paint: Array[Dictionary] = []
	if not segs_arr.is_empty():
		var strip_r: float = clampf(radius_m * 0.36, 6.0, 28.0)
		var r_tiles_s: int = maxi(2, int(strip_r / TILE_METERS))
		for seg in segs_arr:
			var a_w: Vector2 = _frac_to_world(seg[0].x, seg[0].y)
			var b_w: Vector2 = _frac_to_world(seg[1].x, seg[1].y)
			var seg_len: float = maxf(1.0, a_w.distance_to(b_w))
			var steps: int = maxi(6, int(seg_len / (TILE_METERS * 2.0)))
			for s_i in range(steps + 1):
				centers_to_paint.append({"pos": a_w.lerp(b_w, float(s_i) / float(steps)), "r_tiles": r_tiles_s})
	else:
		# Crescimento orgânico multi-blob fiel ao BRandomMapGenerator
		var min_b: int = int(area.get("min_blobs", 1))
		var max_b: int = maxi(min_b, int(area.get("max_blobs", 1)))
		var n_blobs: int = mini(7, rng.randi_range(min_b, max_b))
		var base_r_tiles: int = maxi(2, int(radius_m / TILE_METERS))
		if n_blobs <= 1 and pts_arr.is_empty():
			centers_to_paint.append({"pos": center_w, "r_tiles": base_r_tiles})
		else:
			var sub_r_tiles: int = maxi(2, int(float(base_r_tiles) / sqrt(float(maxi(1, n_blobs))) * 1.18))
			var min_bd: float = float(area.get("min_blob_dist", 0.0))
			var max_bd: float = maxf(min_bd, float(area.get("max_blob_dist", radius_m * 0.45)))
			if max_bd <= 0.1:
				max_bd = radius_m * 0.45
			centers_to_paint.append({"pos": center_w, "r_tiles": sub_r_tiles})
			for _b in range(n_blobs - 1):
				var b_ang: float = rng.randf_range(0.0, TAU)
				var b_dist: float = rng.randf_range(min_bd, max_bd)
				var bp: Vector2 = center_w + Vector2(cos(b_ang) * b_dist, sin(b_ang) * b_dist)
				centers_to_paint.append({"pos": bp, "r_tiles": maxi(2, int(float(sub_r_tiles) * rng.randf_range(0.80, 1.12)))})
			for ip in pts_arr:
				centers_to_paint.append({"pos": _frac_to_world(ip.x, ip.y), "r_tiles": maxi(2, int(float(sub_r_tiles) * 0.85))})

	var paint_discs: Array = []
	for entry_d in centers_to_paint:
		paint_discs.append(Vector3(entry_d["pos"].x, entry_d["pos"].y, float(entry_d["r_tiles"]) * TILE_METERS * 0.92))
	area["discs"] = paint_discs

	for entry in centers_to_paint:
		_paint_disk_area(area, entry["pos"], int(entry["r_tiles"]), blend_tiles, amp, p1, p2, is_water_area, is_forest_area, cliff_arcs)
		for cid in area["classes"]:
			if entry["pos"].distance_to(center_w) > 4.0:
				_record_class_pos(int(cid), entry["pos"], float(entry["r_tiles"]) * TILE_METERS)

	# Floresta oficial usando forest.json (piso + espécies exatas)
	if is_forest_area:
		var fkey: String = String(area["forest"]).to_lower().strip_edges()
		var fspec: Dictionary = FOREST_TYPES.get(fkey, {"floor": "ForestFloorOak", "trees": ["Oak Tree"]})
		var tree_types: Array = fspec["trees"]
		var tree_count: int = clampi(int(PI * radius_m * radius_m / 20.0), 12, 70)
		for _t in range(tree_count):
			var pick_c: Dictionary = centers_to_paint[rng.randi_range(0, centers_to_paint.size() - 1)]
			var sub_r_m: float = float(pick_c["r_tiles"]) * TILE_METERS
			var ang: float = rng.randf_range(0.0, TAU)
			var dist: float = sqrt(rng.randf()) * sub_r_m * 0.88
			var tx: float = pick_c["pos"].x + cos(ang) * dist
			var tz: float = pick_c["pos"].y + sin(ang) * dist
			var t_choice: String = String(tree_types[rng.randi_range(0, tree_types.size() - 1)])
			var t_pos := Vector2(tx, tz)
			if absf(tx) > map_size_x * 0.5 - 3.0 or absf(tz) > map_size_z * 0.5 - 3.0:
				continue
			if not _terrain_ok_for_type(t_choice.to_lower(), t_pos):
				continue
			if _any_within("abstractsettlement", t_pos, 14.0):
				continue
			_add_placed({
				"type": t_choice, "pos": Vector3(tx, 0.0, tz), "owner": 0, "class_ids": area["classes"]
			})
	return true


func _compute_cliff_arcs(area: Dictionary, center_w: Vector2, radius_m: float) -> Array:
	var arcs: Array = []
	var has_cliff: bool = (absf(float(area["cliff_height"])) > 0.1 or String(area["cliff_type"]) != "")
	if not has_cliff:
		return arcs
	var edge_count: int = int(area.get("cliff_edge_count", 0))
	var edge_size: float = float(area.get("cliff_edge_size", 0.0))
	if edge_count <= 0 or edge_size <= 0.01:
		# Penhasco contínuo com 1 rampa padrão voltada para o centro do mapa
		var to_center_ang: float = (Vector2.ZERO - center_w).angle()
		var ramp_w: float = 0.55
		arcs.append([fposmod(to_center_ang + ramp_w * 0.5, TAU), TAU - ramp_w])
		area["ramp_points"].append(center_w + Vector2.from_angle(to_center_ang) * radius_m)
		return arcs
	# Múltiplos segmentos de penhasco com aberturas de rampa entre eles (Acropolis, Erebus, Highland)
	var sector: float = TAU / float(edge_count)
	var arc_w: float = clampf(edge_size * TAU, 0.25, sector * 0.86)
	var base_phase: float = (Vector2.ZERO - center_w).angle() + sector * 0.5
	for i in range(edge_count):
		var start_a: float = fposmod(base_phase + float(i) * sector, TAU)
		arcs.append([start_a, arc_w])
		var ramp_mid: float = fposmod(start_a + arc_w + (sector - arc_w) * 0.5, TAU)
		area["ramp_points"].append(center_w + Vector2.from_angle(ramp_mid) * radius_m)
	return arcs


func _angle_in_cliff_arcs(ang: float, arcs: Array) -> bool:
	if arcs.is_empty():
		return false
	var a: float = fposmod(ang, TAU)
	for arc in arcs:
		var s: float = float(arc[0])
		var w: float = float(arc[1])
		var diff: float = fposmod(a - s, TAU)
		if diff <= w:
			return true
	return false


func _paint_disk_area(
	area: Dictionary, center_w: Vector2, r_tiles: int, blend_tiles: float,
	amp: float, p1: float, p2: float, is_water_area: bool, is_forest_area: bool, cliff_arcs: Array
) -> void:
	var gx_c: int = int((center_w.x + map_size_x * 0.5) / TILE_METERS)
	var gz_c: int = int((center_w.y + map_size_z * 0.5) / TILE_METERS)
	var r_outer: int = r_tiles + int(ceil(blend_tiles)) + 2
	var layers: Array = area.get("terrain_layers", [])
	var has_cliff: bool = not cliff_arcs.is_empty()
	var ctype_key: String = String(area.get("cliff_type", "greek")).to_lower()
	var cspec: Dictionary = CLIFF_TYPES.get(ctype_key, CLIFF_TYPES["greek"])
	var fkey: String = String(area.get("forest", "")).to_lower().strip_edges()
	var ffloor: String = String(FOREST_TYPES.get(fkey, {"floor": "ForestFloorOak"})["floor"])
	var target_h: float = float(area["base_height"]) if area["has_height"] else float(area["cliff_height"])
	var has_target_h: bool = area["has_height"] or absf(float(area["cliff_height"])) > 0.01

	for dz in range(-r_outer, r_outer + 1):
		for dx in range(-r_outer, r_outer + 1):
			var gx: int = gx_c + dx
			var gz: int = gz_c + dz
			if gx < 0 or gx > grid_w or gz < 0 or gz > grid_h:
				continue
			var ang: float = atan2(float(dz), float(dx))
			var organic_r: float = float(r_tiles) * (1.0 + amp * sin(ang * 3.0 + p1) + (amp * 0.5) * cos(ang * 5.0 + p2))
			var d: float = sqrt(float(dx * dx + dz * dz))
			var on_cliff_arc: bool = has_cliff and _angle_in_cliff_arcs(ang, cliff_arcs)
			var eff_blend: float = 1.4 if on_cliff_arc else blend_tiles
			if d > organic_r + eff_blend:
				continue

			var t: float = clampf(1.0 - maxf(0.0, d - (organic_r - eff_blend * 0.30)) / maxf(1.0, eff_blend * 1.30), 0.0, 1.0)
			t = t * t * (3.0 - 2.0 * t)
			var idx: int = gz * (grid_w + 1) + gx

			if is_water_area:
				heights[idx] = lerpf(heights[idx], sea_level - 4.0, t)
				if d <= organic_r:
					water_grid[idx] = 1
					cliff_grid[idx] = 0
					terrain_grid[idx] = "water"
			else:
				if has_target_h:
					heights[idx] = lerpf(heights[idx], target_h, t)
				elif water_grid[idx] == 1 and String(area["terrain"]) != "":
					heights[idx] = lerpf(heights[idx], sea_level + 1.4, t)

				if has_cliff and d > organic_r - 2.2 and d <= organic_r + eff_blend:
					if on_cliff_arc:
						cliff_grid[idx] = 1
						if bool(area.get("cliff_paint_side", true)):
							terrain_grid[idx] = String(cspec["side"])
					else:
						cliff_grid[idx] = 2 # Rampa navegável!
						if String(area["terrain"]) != "":
							terrain_grid[idx] = String(area["terrain"])
				elif d <= organic_r:
					water_grid[idx] = 0
					if not has_cliff or d <= organic_r - 2.2:
						cliff_grid[idx] = 0
					# Camadas concêntricas (rmAddAreaTerrainLayer)
					var edge_d: float = organic_r - d
					var layer_applied: bool = false
					for lyr in layers:
						var ld_min: float = float(lyr["min_d"])
						var ld_max: float = float(lyr["max_d"])
						if edge_d >= ld_min and edge_d <= ld_max:
							terrain_grid[idx] = String(lyr["terrain"])
							layer_applied = true
							break
					if not layer_applied:
						if String(area["terrain"]) != "":
							terrain_grid[idx] = String(area["terrain"])
						elif is_forest_area:
							terrain_grid[idx] = ffloor
						elif has_cliff and bool(area.get("cliff_paint_top", false)):
							terrain_grid[idx] = String(cspec["top"])

func rmBuildAllAreas() -> void:
	for i in range(_areas.size()):
		if not _areas[i]["built"]:
			rmBuildArea(i)


# ── Objetos ──────────────────────────────────────────────────────────────────

func rmCreateObjectDef(oname: Variant) -> int:
	_object_defs.append({
		"name": String(oname), "items": [], "classes": [], "constraints": [],
		"min_dist": 0.0, "max_dist": 0.0
	})
	return _object_defs.size() - 1

func rmAddObjectDefItem(oid: Variant, item_type: Variant, count: Variant, cluster_dist: Variant) -> void:
	var o: int = int(oid)
	if o >= 0 and o < _object_defs.size():
		_object_defs[o]["items"].append({
			"type": String(item_type),
			"count": maxi(1, int(round(float(count)))),
			"cluster": float(cluster_dist)
		})

func rmAddObjectDefToClass(oid: Variant, cid: Variant) -> void:
	var o: int = int(oid)
	if o >= 0 and o < _object_defs.size(): _object_defs[o]["classes"].append(int(cid))

func rmSetObjectDefMinDistance(oid: Variant, d: Variant) -> void:
	var o: int = int(oid)
	if o >= 0 and o < _object_defs.size(): _object_defs[o]["min_dist"] = float(d)

func rmSetObjectDefMaxDistance(oid: Variant, d: Variant) -> void:
	var o: int = int(oid)
	if o >= 0 and o < _object_defs.size(): _object_defs[o]["max_dist"] = float(d)

func rmAddObjectDefConstraint(oid: Variant, cid: Variant) -> void:
	if oid == null or cid == null:
		return
	var o: int = int(oid)
	if o < 0:
		var fair_idx: int = -o - 1
		if fair_idx < _fair_locs.size():
			_fair_locs[fair_idx]["constraints"].append(int(cid))
		return
	if o >= 0 and o < _object_defs.size(): _object_defs[o]["constraints"].append(int(cid))

func rmPlaceObjectDefPerPlayer(oid: Variant, use_player_owner: Variant, count: Variant = 1) -> void:
	var use_own: bool = bool(use_player_owner)
	var cnt: int = int(count)
	for pid in range(1, num_players + 1):
		var owner: int = pid if use_own else 0
		var loc: Vector2 = player_locs[pid]
		rmPlaceObjectDefAtLoc(oid, owner, loc.x, loc.y, cnt)

# ── Tipos abstratos do AoM + índice espacial ──────────────────────────────────
# O .xs original usa tipos abstratos (AbstractSettlement, food, herdable, huntable,
# animalPredator, Building, unit, tree, bush...). Cada objeto colocado recebe as tags
# equivalentes para que rmCreateTypeDistanceConstraint funcione como no motor original.

const _HUNTABLE_KEYS: Array = ["deer", "elk", "boar", "gazelle", "zebra", "giraffe", "caribou", "aurochs", "elephant", "hippo", "rhino", "walrus", "water buffalo", "monkey", "baboon", "crowned crane", "yak"]
const _HERDABLE_KEYS: Array = ["goat", "pig", "cow", "chicken"]
const _PREDATOR_KEYS: Array = ["wolf", "lion", "bear", "hyena", "crocodile"]
const _BUILDING_KEYS: Array = ["settlement", "tower", "fortress", "hill fort", "migdol", "palace", "citadel"]
const _UNIT_KEYS: Array = ["villager", "priest", "ulfsark", "skraeling", "transport ship", "scout", "ox cart"]
const _TREE_KEYS: Array = ["tree", "pine", "palm", "oak", "gaia forest"]
const _WATER_KEYS: Array = ["fish", "whale", "orca", "shark", "seaweed", "transport ship", "serpent", "water decoration", "water lil"]
const _FREE_KEYS: Array = ["hawk", "vulture", "seagull", "harpy", "mist", "papyrus", "water reeds", "sand drift", "shade of erebus", "pestilence", "snow drift"]
const _CRITICAL_KEYS: Array = ["gold", "berry", "goat", "pig", "cow", "chicken", "deer", "boar", "tower", "settlement", "villager", "priest", "ulfsark", "scout"]
const _TAG_ALIAS: Dictionary = {
	"abstractgold": "gold", "abstractfood": "food", "abstracthuntable": "huntable",
	"abstractherdable": "herdable", "abstractpredator": "animalpredator", "abstracttower": "tower",
	"abstractbuilding": "building", "abstractunit": "unit", "abstractfish": "fish",
	"abstracttree": "tree", "abstractrelic": "relic",
}

func _contains_any(t: String, keys: Array) -> bool:
	for k in keys:
		if t.contains(String(k)):
			return true
	return false

func _tags_for_type(t: String) -> PackedStringArray:
	if _tag_cache.has(t):
		return _tag_cache[t]
	var tags := PackedStringArray()
	tags.append("all")
	tags.append(t)
	var clean: String = t.replace("-", " ").replace("_", " ")
	for tok in clean.split(" ", false):
		tags.append(String(tok))
	var is_statue: bool = t.contains("statue") or t.contains("columns") or t.contains("ruins")
	if t.begins_with("settlement") or t == "citadel center":
		tags.append("abstractsettlement")
	var huntable: bool = (not is_statue) and _contains_any(t, _HUNTABLE_KEYS)
	var herdable: bool = (not is_statue) and _contains_any(t, _HERDABLE_KEYS)
	var predator: bool = (not is_statue) and _contains_any(t, _PREDATOR_KEYS)
	if huntable: tags.append("huntable")
	if herdable: tags.append("herdable")
	if predator: tags.append("animalpredator")
	if huntable or herdable or t.contains("berry") or t.contains("fish") or t.contains("whale"):
		tags.append("food")
	if (not is_statue) and _contains_any(t, _BUILDING_KEYS):
		tags.append("building")
	if _contains_any(t, _UNIT_KEYS):
		tags.append("unit")
	if _contains_any(t, _TREE_KEYS) and not t.contains("tree house"):
		tags.append("tree")
	_tag_cache[t] = tags
	return tags

func _add_placed(obj: Dictionary) -> void:
	_placed_objects.append(obj)
	var p3: Vector3 = obj["pos"]
	var p2 := Vector2(p3.x, p3.z)
	var cell := Vector2i(int(floor(p2.x / TAG_CELL_M)), int(floor(p2.y / TAG_CELL_M)))
	for tag in _tags_for_type(String(obj["type"]).to_lower()):
		var grid: Dictionary = _tag_grid.get(tag, {})
		if not _tag_grid.has(tag):
			_tag_grid[tag] = grid
		if not grid.has(cell):
			grid[cell] = []
		grid[cell].append(p2)

func _any_within(tag_in: String, pos: Vector2, d: float) -> bool:
	var tag: String = String(_TAG_ALIAS.get(tag_in, tag_in))
	var grid: Dictionary = _tag_grid.get(tag, {})
	if grid.is_empty():
		return false
	var cr: int = int(ceil(d / TAG_CELL_M))
	var c0 := Vector2i(int(floor(pos.x / TAG_CELL_M)), int(floor(pos.y / TAG_CELL_M)))
	var d2: float = d * d
	for dz in range(-cr, cr + 1):
		for dx in range(-cr, cr + 1):
			var arr: Variant = grid.get(Vector2i(c0.x + dx, c0.y + dz))
			if arr == null:
				continue
			for p in arr:
				if (p as Vector2).distance_squared_to(pos) < d2:
					return true
	return false

## 0 = terra, 1 = água, 2 = livre (aves, névoa, papiro...)
func _placement_kind(t: String) -> int:
	if _contains_any(t, _FREE_KEYS):
		return 2
	if _contains_any(t, _WATER_KEYS):
		return 1
	return 0

func _terrain_ok_for_type(t: String, pos: Vector2) -> bool:
	var kind: int = _placement_kind(t)
	if kind == 2 or water_grid.is_empty():
		return true
	var gx: int = clampi(int(round((pos.x + map_size_x * 0.5) / TILE_METERS)), 0, grid_w)
	var gz: int = clampi(int(round((pos.y + map_size_z * 0.5) / TILE_METERS)), 0, grid_h)
	var idx: int = gz * (grid_w + 1) + gx
	if idx < 0 or idx >= water_grid.size():
		return true
	var is_w: bool = water_grid[idx] == 1
	if kind == 1:
		return is_w
	if is_w or heights[idx] < sea_level - 0.20:
		return false
	if not cliff_grid.is_empty() and cliff_grid[idx] == 1:
		return false
	if t == "settlement" or t == "settlement level 1" or t == "citadel center":
		for dz in range(-2, 3):
			for dx in range(-2, 3):
				var nx: int = clampi(gx + dx, 0, grid_w)
				var nz: int = clampi(gz + dz, 0, grid_h)
				var nidx: int = nz * (grid_w + 1) + nx
				if water_grid[nidx] == 1 or heights[nidx] < sea_level - 0.20 or (not cliff_grid.is_empty() and cliff_grid[nidx] == 1):
					return false
	return true

func _def_is_critical(odef: Dictionary, owner: int, origin: Vector2, random_loc: bool) -> bool:
	if random_loc:
		return false
	var near: bool = owner > 0
	if not near:
		for pid in range(1, num_players + 1):
			if origin.distance_to(_frac_to_world(player_locs[pid].x, player_locs[pid].y)) < 80.0:
				near = true
				break
	if not near:
		return false
	for it in odef["items"]:
		if _contains_any(String(it["type"]).to_lower(), _CRITICAL_KEYS):
			return true
	return false

func _random_point_in_area(aid: int) -> Vector2:
	if aid < 0 or aid >= _areas.size():
		return Vector2.ZERO
	var discs: Array = _areas[aid].get("discs", [])
	if discs.is_empty():
		return _frac_to_world(_areas[aid]["loc"].x, _areas[aid]["loc"].y)
	var d: Vector3 = discs[rng.randi_range(0, discs.size() - 1)]
	var ang: float = rng.randf_range(0.0, TAU)
	var rr: float = sqrt(rng.randf()) * maxf(1.0, d.z)
	return Vector2(d.x + cos(ang) * rr, d.y + sin(ang) * rr)

func _point_in_area(aid: int, pos: Vector2) -> bool:
	if aid < 0 or aid >= _areas.size():
		return false
	var discs: Array = _areas[aid].get("discs", [])
	for disc in discs:
		var d: Vector3 = disc
		if pos.distance_squared_to(Vector2(d.x, d.y)) <= d.z * d.z:
			return true
	return false

## Núcleo de colocação fiel ao motor do AoM:
##  - min/max padrão = 0; fx/fz < 0 => local aleatório do mapa; aid >= 0 => dentro da área
##  - restrições valem para cada item; falha => objeto NÃO é colocado (sem empilhar na origem)
##  - itens do mesmo grupo não se bloqueiam entre si
##  - base de jogador (ouro/frutas/rebanho/torre/TC): relaxa 50% e 100% das distâncias antes de desistir
func _place_def(oid: int, owner: int, count: int, fx: float, fz: float, aid: int) -> void:
	if oid < 0 or oid >= _object_defs.size() or count <= 0:
		return
	var odef: Dictionary = _object_defs[oid]
	var random_loc: bool = aid < 0 and (fx < 0.0 or fz < 0.0)
	var origin_fixed: Vector2 = Vector2.ZERO if (random_loc or aid >= 0) else _frac_to_world(fx, fz)
	var min_d: float = float(odef["min_dist"])
	var max_d: float = maxf(min_d, float(odef["max_dist"]))
	var half_x: float = map_size_x * 0.5 - 3.0
	var half_z: float = map_size_z * 0.5 - 3.0
	var critical: bool = _def_is_critical(odef, owner, origin_fixed, random_loc or aid >= 0)
	var stages: Array = [[1.0, 192 if aid >= 0 else 72]]
	if critical:
		stages.append([0.5, 48])
		stages.append([0.0, 48])
	var fixed_spot: bool = (max_d - min_d) < 0.5 and not random_loc and aid < 0

	for _c in range(count):
		var pos := Vector2.ZERO
		var used_relax: float = 1.0
		var placed_ok: bool = false
		for st in stages:
			var relax: float = float(st[0])
			var tries: int = 1 if fixed_spot else int(st[1])
			for _try in range(tries):
				var origin: Vector2 = origin_fixed
				if random_loc:
					origin = Vector2(rng.randf_range(-half_x, half_x), rng.randf_range(-half_z, half_z))
				elif aid >= 0:
					origin = _random_point_in_area(aid)
				var ang: float = rng.randf_range(0.0, TAU)
				var dist: float = min_d
				if max_d > min_d:
					dist = sqrt(rng.randf_range(min_d * min_d, max_d * max_d))
				var cand: Vector2 = origin + Vector2(cos(ang) * dist, sin(ang) * dist)
				if absf(cand.x) > half_x or absf(cand.y) > half_z:
					continue
				if aid >= 0 and not _point_in_area(aid, cand):
					continue
				if not _terrain_ok_for_def(odef, cand):
					continue
				if _check_constraints(cand, odef["constraints"], relax):
					pos = cand
					used_relax = relax
					placed_ok = true
					break
			if placed_ok:
				break
		if not placed_ok:
			continue

		var group: Array[Dictionary] = []
		for item in odef["items"]:
			var itype: String = String(item["type"])
			var itype_l: String = itype.to_lower()
			var icnt: int = int(item["count"])
			var icluster: float = float(item["cluster"])
			for _k in range(icnt):
				var p: Vector2 = pos
				var item_ok: bool = false
				var jtries: int = 1 if icluster <= 0.01 else 12
				for _j in range(jtries):
					var cand_i: Vector2 = pos
					if icluster > 0.01:
						var j_ang: float = rng.randf_range(0.0, TAU)
						cand_i = pos + Vector2.from_angle(j_ang) * rng.randf_range(0.0, icluster)
					cand_i.x = clampf(cand_i.x, -half_x, half_x)
					cand_i.y = clampf(cand_i.y, -half_z, half_z)
					if not _terrain_ok_for_type(itype_l, cand_i):
						continue
					if icluster > 0.01 and not _check_constraints(cand_i, odef["constraints"], used_relax):
						continue
					p = cand_i
					item_ok = true
					break
				if not item_ok:
					continue
				group.append({
					"type": itype, "pos": Vector3(p.x, 0.0, p.y), "owner": owner,
					"oid": oid, "class_ids": odef["classes"]
				})
		for g in group:
			_add_placed(g)
			var gp: Vector3 = g["pos"]
			for cid in odef["classes"]:
				_record_class_pos(int(cid), Vector2(gp.x, gp.z))

func _terrain_ok_for_def(odef: Dictionary, cand: Vector2) -> bool:
	for it in odef["items"]:
		if not _terrain_ok_for_type(String(it["type"]).to_lower(), cand):
			return false
	return true

func rmPlaceObjectDefAtLoc(oid_v: Variant, owner_v: Variant, fx: Variant, fz: Variant, count_v: Variant = 1) -> void:
	_place_def(int(oid_v), int(owner_v), maxi(0, int(count_v)), float(fx), float(fz), -1)

func rmPlaceObjectDefInArea(oid: Variant, owner: Variant, aid_v: Variant, count: Variant = 1) -> void:
	var aid: int = int(aid_v)
	if aid >= 0 and aid < _areas.size():
		_place_def(int(oid), int(owner), maxi(0, int(count)), 0.5, 0.5, aid)
	else:
		_place_def(int(oid), int(owner), maxi(0, int(count)), -1.0, -1.0, -1)

func rmPlaceObjectDefAtAreaLoc(oid: Variant, owner: Variant, aid_v: Variant, count: Variant = 1) -> void:
	var aid: int = int(aid_v)
	if aid >= 0 and aid < _areas.size():
		var loc: Vector2 = _areas[aid]["loc"]
		_place_def(int(oid), int(owner), maxi(0, int(count)), loc.x, loc.y, -1)
	else:
		_place_def(int(oid), int(owner), maxi(0, int(count)), -1.0, -1.0, -1)

func rmPlaceObjectDefInRandomAreaOfClass(oid: Variant, owner: Variant, cid_v: Variant, count: Variant = 1) -> void:
	var cid: int = int(cid_v)
	var matching: Array[int] = []
	for i in range(_areas.size()):
		if cid in _areas[i]["classes"]:
			matching.append(i)
	if not matching.is_empty():
		var pick: int = matching[rng.randi_range(0, matching.size() - 1)]
		rmPlaceObjectDefInArea(oid, owner, pick, count)
	else:
		rmPlaceObjectDefAtLoc(oid, owner, rng.randf_range(0.2, 0.8), rng.randf_range(0.2, 0.8), count)

func rmGetNumberUnitsPlaced(oid_v: Variant) -> int:
	var oid: int = int(oid_v)
	var total: int = 0
	for obj in _placed_objects:
		if int(obj.get("oid", -1)) == oid:
			total += 1
	return total


func _check_constraints(pos: Vector2, cids: Array, relax: float = 1.0, for_area: bool = false) -> bool:
	var fx: float = (pos.x + map_size_x * 0.5) / maxf(1.0, map_size_x)
	var fz: float = (pos.y + map_size_z * 0.5) / maxf(1.0, map_size_z)
	for cid_v in cids:
		var cid: int = int(cid_v)
		if cid < 0 or cid >= _constraints.size():
			continue
		var c: Dictionary = _constraints[cid]
		match String(c["kind"]):
			"box":
				var inside: bool = (fx >= float(c["x1"]) and fx <= float(c["x2"]) and fz >= float(c["z1"]) and fz <= float(c["z2"]))
				if bool(c.get("fail_inside", false)):
					if inside: return false
				else:
					if not inside: return false
			"class_dist":
				var min_d: float = float(c["dist"]) * relax
				if for_area:
					for p2 in _class_areas.get(int(c["cid"]), []):
						if pos.distance_to(p2) < min_d:
							return false
				else:
					for disc in _class_discs.get(int(c["cid"]), []):
						if Vector2(disc.x, disc.y).distance_to(pos) - disc.z < min_d:
							return false
			"type_dist":
				var min_td: float = float(c["dist"]) * relax
				if min_td > 0.0 and _any_within(String(c["type"]), pos, min_td):
					return false
			"edge_dist":
				var m: float = float(c["dist"])
				if absf(pos.x) > map_size_x * 0.5 - m or absf(pos.y) > map_size_z * 0.5 - m:
					return false
			"area_edge_dist":
				var aid_e: int = int(c["aid"])
				if aid_e >= 0 and aid_e < _areas.size():
					var ac: Vector2 = _frac_to_world(_areas[aid_e]["loc"].x, _areas[aid_e]["loc"].y)
					var max_r: float = maxf(2.0, float(_areas[aid_e].get("radius_m", 12.0)) - float(c["dist"]))
					if pos.distance_to(ac) > max_r:
						return false
			"area_dist":
				var aid_d: int = int(c["aid"])
				if aid_d >= 0 and aid_d < _areas.size():
					var ac2: Vector2 = _frac_to_world(_areas[aid_d]["loc"].x, _areas[aid_d]["loc"].y)
					if pos.distance_to(ac2) < float(c["dist"]):
						return false
			"terrain_dist":
				var gx: int = clampi(int((pos.x + map_size_x * 0.5) / TILE_METERS), 0, grid_w)
				var gz: int = clampi(int((pos.y + map_size_z * 0.5) / TILE_METERS), 0, grid_h)
				var idx: int = gz * (grid_w + 1) + gx
				var tt: String = String(c["type"])
				var want_pass: bool = bool(c["passable"])
				if tt.contains("water"):
					if want_pass and water_grid[idx] == 1:
						return false
					elif not want_pass and water_grid[idx] == 0:
						return false
				elif tt.contains("land"):
					if want_pass and water_grid[idx] == 0:
						return false
					elif not want_pass and water_grid[idx] == 1:
						return false
				elif tt.contains("cliff"):
					if cliff_grid[idx] == 1:
						return false
			"terrain_max":
				var gx_m: int = clampi(int((pos.x + map_size_x * 0.5) / TILE_METERS), 0, grid_w)
				var gz_m: int = clampi(int((pos.y + map_size_z * 0.5) / TILE_METERS), 0, grid_h)
				var tt_m: String = String(c["type"])
				var rad_t: int = maxi(1, mini(14, int(float(c["dist"]) / TILE_METERS)))
				var found_t: bool = false
				for dz_m in range(-rad_t, rad_t + 1, maxi(1, rad_t / 3)):
					for dx_m in range(-rad_t, rad_t + 1, maxi(1, rad_t / 3)):
						var nx: int = clampi(gx_m + dx_m, 0, grid_w)
						var nz: int = clampi(gz_m + dz_m, 0, grid_h)
						var nidx: int = nz * (grid_w + 1) + nx
						if (tt_m.contains("land") and water_grid[nidx] == 0) or (tt_m.contains("water") and water_grid[nidx] == 1):
							found_t = true
							break
					if found_t:
						break
				if not found_t:
					return false
			"cliff_ramp":
				var aid_r: int = int(c["aid"])
				if aid_r >= 0 and aid_r < _areas.size():
					for rp in _areas[aid_r].get("ramp_points", []):
						if pos.distance_to(rp) < 8.0:
							return false
	return true


# ── FairLocs & Conexões (Rios, Vaus, Desfiladeiros) ──────────────────────────

func rmAddFairLoc(name: Variant, forward: Variant, inside: Variant, min_d: Variant, max_d: Variant, dist_between: Variant = 0.0, edge_dist: Variant = 0.0, _player_area: Variant = false, _team_area: Variant = false) -> int:
	_fair_locs.append({
		"name": String(name), "forward": bool(forward), "inside": bool(inside),
		"min": float(min_d), "max": float(max_d), "between": float(dist_between), "edge": float(edge_dist),
		"constraints": []
	})
	# IDs separados dos object defs: alguns RMS usam rmAddObjectDefConstraint no FairLoc.
	return -_fair_locs.size()

func rmAddFairLocConstraint(fid: Variant, cid: Variant) -> void:
	var f: int = -int(fid) - 1 if int(fid) < 0 else int(fid)
	if f >= 0 and f < _fair_locs.size():
		_fair_locs[f]["constraints"].append(int(cid))

func rmPlaceFairLocs() -> bool:
	_placed_fair_locs.clear()
	if _fair_locs.is_empty():
		return false
	for pid in range(1, num_players + 1):
		var list: Array[Vector2] = []
		var p_w: Vector2 = _frac_to_world(player_locs[pid].x, player_locs[pid].y)
		var to_center: Vector2 = (Vector2.ZERO - p_w)
		var base_ang: float = to_center.angle() if to_center.length() > 1.0 else 0.0
		for fl in _fair_locs:
			var chosen: Vector2 = Vector2.ZERO
			var found: bool = false
			for _try in range(96):
				var spread: float = PI * 0.45 if bool(fl["forward"]) else PI
				var ang: float = base_ang + rng.randf_range(-spread, spread)
				if not bool(fl["forward"]):
					ang += PI
				var dist: float = rng.randf_range(float(fl["min"]), float(fl["max"]))
				var cand: Vector2 = p_w + Vector2(cos(ang) * dist, sin(ang) * dist)
				var edge_m: float = maxf(10.0, float(fl["edge"]))
				if absf(cand.x) > map_size_x * 0.5 - edge_m or absf(cand.y) > map_size_z * 0.5 - edge_m:
					continue
				if not _terrain_ok_for_type(String(fl["name"]).to_lower(), cand):
					continue
				if not _check_constraints(cand, fl["constraints"]):
					continue
				var too_close: bool = false
				for placed in list:
					if cand.distance_to(_frac_to_world(placed.x, placed.y)) < float(fl["between"]):
						too_close = true
						break
				if too_close:
					continue
				for other_list in _placed_fair_locs.values():
					for placed in other_list:
						if cand.distance_to(_frac_to_world(placed.x, placed.y)) < float(fl["between"]):
							too_close = true
							break
					if too_close:
						break
				if too_close:
					continue
				chosen = cand
				found = true
				break
			if not found:
				_placed_fair_locs.clear()
				return false
			var fx: float = clampf((chosen.x + map_size_x * 0.5) / maxf(1.0, map_size_x), 0.06, 0.94)
			var fz: float = clampf((chosen.y + map_size_z * 0.5) / maxf(1.0, map_size_z), 0.06, 0.94)
			list.append(Vector2(fx, fz))
		_placed_fair_locs[pid] = list
	return true

func rmGetNumberFairLocs(pid: Variant = 1) -> int:
	var list: Array = _placed_fair_locs.get(int(pid), [])
	return list.size()

func rmFairLocXFraction(pid: Variant, idx: Variant = 0) -> float:
	var list: Array = _placed_fair_locs.get(int(pid), [])
	if list.is_empty():
		return 0.5
	return list[clampi(int(idx), 0, list.size() - 1)].x

func rmFairLocZFraction(pid: Variant, idx: Variant = 0) -> float:
	var list: Array = _placed_fair_locs.get(int(pid), [])
	if list.is_empty():
		return 0.5
	return list[clampi(int(idx), 0, list.size() - 1)].y

func rmResetFairLocs() -> void:
	_fair_locs.clear()
	_placed_fair_locs.clear()

func rmCreateConnection(cname: Variant) -> int:
	_connections.append({
		"name": String(cname), "type": 0, "width": 10.0, "base_height": 0.0, "has_height": false,
		"height_blend": 2, "smooth_dist": 2, "pos_variance": 0.15,
		"areas": [], "classes": [], "replacements": [], "terrain": "",
		"start_constraints": [], "end_constraints": [], "terrain_costs": {}
	})
	return _connections.size() - 1

func rmSetConnectionType(id: Variant, t: Variant, _a: Variant = true, _b: Variant = 0.0) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["type"] = int(t)

func rmSetConnectionWidth(id: Variant, w: Variant, _v: Variant = 0.0) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["width"] = maxf(4.0, float(w))

func rmSetConnectionBaseHeight(id: Variant, h: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size():
		_connections[i]["base_height"] = float(h)
		_connections[i]["has_height"] = true

func rmSetConnectionHeightBlend(id: Variant, b: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["height_blend"] = maxi(1, int(b))

func rmSetConnectionSmoothDistance(id: Variant, d: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["smooth_dist"] = maxi(1, int(d))

func rmSetConnectionWarnFailure(_id: Variant, _w: Variant) -> void:
	pass

func rmSetConnectionTerrainCost(id: Variant, terrain: Variant, cost: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size():
		_connections[i]["terrain_costs"][String(terrain).to_lower()] = maxf(0.0, float(cost))

func rmSetConnectionPositionVariance(id: Variant, v: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["pos_variance"] = clampf(float(v), 0.0, 0.5)

func rmAddConnectionArea(id: Variant, aid: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["areas"].append(int(aid))

func rmAddConnectionToClass(id: Variant, cid: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size(): _connections[i]["classes"].append(int(cid))

func rmAddConnectionStartConstraint(id: Variant, cid: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size():
		_connections[i]["start_constraints"].append(int(cid))

func rmAddConnectionEndConstraint(id: Variant, cid: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size():
		_connections[i]["end_constraints"].append(int(cid))

func rmAddConnectionTerrainReplacement(id: Variant, from_t: Variant, to_t: Variant) -> void:
	var i: int = int(id)
	if i >= 0 and i < _connections.size():
		var to_s: String = String(to_t)
		_connections[i]["replacements"].append({"from": String(from_t).to_lower(), "to": to_s})
		if to_s != "":
			_connections[i]["terrain"] = to_s

func rmBuildConnection(id_v: Variant) -> void:
	var id: int = int(id_v)
	if id < 0 or id >= _connections.size():
		return
	var conn: Dictionary = _connections[id]
	var pts: Array[Vector2] = []
	for aid in conn["areas"]:
		var a: int = int(aid)
		if a >= 0 and a < _areas.size():
			pts.append(_frac_to_world(_areas[a]["loc"].x, _areas[a]["loc"].y))
	if pts.size() < 2 and int(conn["type"]) >= 1:
		for pid in range(1, num_players + 1):
			pts.append(_frac_to_world(player_locs[pid].x, player_locs[pid].y))
	if pts.size() < 2:
		return
	pts[0] = _connection_valid_endpoint(pts[0], conn["start_constraints"])
	pts[pts.size() - 1] = _connection_valid_endpoint(pts[pts.size() - 1], conn["end_constraints"])

	var r_tiles: int = maxi(2, int((float(conn["width"]) * 0.5) / TILE_METERS))
	var blend_r: float = float(r_tiles) + clampf(float(conn.get("height_blend", 2)), 1.0, 4.0)
	var tname: String = String(conn["terrain"])
	var repls: Array = conn.get("replacements", [])
	var var_amp: float = float(conn.get("pos_variance", 0.15))

	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var perp: Vector2 = (b - a).rotated(PI * 0.5).normalized()
		var bend: float = rng.randf_range(-1.0, 1.0) * a.distance_to(b) * var_amp * 0.35
		if not conn["terrain_costs"].is_empty():
			var best_cost: float = INF
			for bend_idx in range(-3, 4):
				var candidate_bend: float = float(bend_idx) * a.distance_to(b) * var_amp * 0.12
				var candidate_cost: float = _connection_route_cost(a, b, perp, candidate_bend, conn["terrain_costs"])
				if candidate_cost < best_cost:
					best_cost = candidate_cost
					bend = candidate_bend
		var steps: int = maxi(10, int(a.distance_to(b) / TILE_METERS))
		for s in range(steps + 1):
			var st: float = float(s) / float(steps)
			var p: Vector2 = a.lerp(b, st) + perp * (sin(st * PI) * bend)
			if s % 4 == 0:
				for cid in conn["classes"]:
					_record_class_pos(int(cid), p)
			var gx_c: int = int((p.x + map_size_x * 0.5) / TILE_METERS)
			var gz_c: int = int((p.y + map_size_z * 0.5) / TILE_METERS)
			var ir: int = int(ceil(blend_r))
			for dz in range(-ir, ir + 1):
				for dx in range(-ir, ir + 1):
					var d: float = sqrt(float(dx * dx + dz * dz))
					if d > blend_r:
						continue
					var gx: int = gx_c + dx
					var gz: int = gz_c + dz
					if gx < 0 or gx > grid_w or gz < 0 or gz > grid_h:
						continue
					var idx: int = gz * (grid_w + 1) + gx
					var w: float = clampf(1.0 - maxf(0.0, d - float(r_tiles)) / maxf(1.0, blend_r - float(r_tiles)), 0.0, 1.0)
					w = w * w * (3.0 - 2.0 * w)
					var was_water: bool = (water_grid[idx] == 1)
					if d <= float(r_tiles):
						water_grid[idx] = 0
						cliff_grid[idx] = 0
					if conn["has_height"]:
						heights[idx] = lerpf(heights[idx], float(conn["base_height"]), w)
					elif was_water or heights[idx] < sea_level + 0.3:
						heights[idx] = lerpf(heights[idx], sea_level + 0.35, w)
					if d <= float(r_tiles):
						var cur_t: String = terrain_grid[idx].to_lower()
						var replaced: bool = false
						for rp in repls:
							if cur_t.contains(String(rp["from"])) or String(rp["from"]) == "water" and was_water:
								if String(rp["to"]) != "":
									terrain_grid[idx] = String(rp["to"])
									replaced = true
									break
						if not replaced and tname != "":
							terrain_grid[idx] = tname


func _connection_valid_endpoint(origin: Vector2, constraints: Array) -> Vector2:
	if constraints.is_empty() or _check_constraints(origin, constraints):
		return origin
	var best: Vector2 = origin
	var best_distance: float = INF
	for radius in [6.0, 12.0, 20.0, 32.0]:
		for angle_idx in range(16):
			var angle: float = TAU * float(angle_idx) / 16.0
			var candidate: Vector2 = origin + Vector2(cos(angle), sin(angle)) * radius
			if absf(candidate.x) > map_size_x * 0.5 or absf(candidate.y) > map_size_z * 0.5:
				continue
			if _check_constraints(candidate, constraints) and radius < best_distance:
				best = candidate
				best_distance = radius
		if best_distance < INF:
			break
	return best


func _connection_route_cost(a: Vector2, b: Vector2, perp: Vector2, bend: float, costs: Dictionary) -> float:
	var total: float = 0.0
	for sample_idx in range(1, 20):
		var fraction: float = float(sample_idx) / 20.0
		var pos: Vector2 = a.lerp(b, fraction) + perp * sin(fraction * PI) * bend
		var gx: int = clampi(int((pos.x + map_size_x * 0.5) / TILE_METERS), 0, grid_w)
		var gz: int = clampi(int((pos.y + map_size_z * 0.5) / TILE_METERS), 0, grid_h)
		var terrain: String = terrain_grid[gz * (grid_w + 1) + gx].to_lower()
		var terrain_cost: float = 1.0
		for cost_name in costs:
			if terrain.contains(String(cost_name)):
				terrain_cost = maxf(terrain_cost, float(costs[cost_name]))
		total += terrain_cost
	return total + absf(bend) * 0.01


# ── Triggers, Vitória & Metadados ────────────────────────────────────────────

func rmCreateTrigger(tname: Variant) -> int:
	var n: String = String(tname)
	var tid: int = _triggers.size()
	_trigger_names[n] = tid
	_triggers.append({"name": n, "active": true, "loop": false, "priority": 1, "conditions": [], "effects": []})
	_active_trigger_id = tid
	return tid

func rmTriggerID(tname: Variant) -> int:
	return int(_trigger_names.get(String(tname), -1))

func rmSwitchToTrigger(tid: Variant) -> void:
	_active_trigger_id = int(tid)

func rmSetTriggerPriority(p: Variant) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		_triggers[_active_trigger_id]["priority"] = int(p)

func rmSetTriggerActive(a: Variant) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		_triggers[_active_trigger_id]["active"] = bool(a)

func rmSetTriggerLoop(l: Variant) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		_triggers[_active_trigger_id]["loop"] = bool(l)

func rmAddTriggerCondition(c: Variant) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		_triggers[_active_trigger_id]["conditions"].append({"type": String(c), "params": {}})

func rmSetTriggerConditionParam(p: Variant, v: Variant, _add: Variant = false) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		var conds: Array = _triggers[_active_trigger_id]["conditions"]
		if not conds.is_empty():
			conds[conds.size() - 1]["params"][String(p)] = String(v)

func rmSetTriggerConditionParamInt(p: Variant, v: Variant, _add: Variant = false) -> void:
	rmSetTriggerConditionParam(p, str(int(v)))

func rmAddTriggerEffect(e: Variant) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		_triggers[_active_trigger_id]["effects"].append({"type": String(e), "params": {}})

func rmSetTriggerEffectParam(p: Variant, v: Variant, _add: Variant = false) -> void:
	if _active_trigger_id >= 0 and _active_trigger_id < _triggers.size():
		var effs: Array = _triggers[_active_trigger_id]["effects"]
		if not effs.is_empty():
			effs[effs.size() - 1]["params"][String(p)] = String(v)

func rmSetTriggerEffectParamInt(p: Variant, v: Variant, _add: Variant = false) -> void:
	rmSetTriggerEffectParam(p, str(int(v)))

func rmSetTriggerEffectParamFloat(p: Variant, v: Variant, _add: Variant = false) -> void:
	rmSetTriggerEffectParam(p, str(float(v)))

func rmSetVCFile(filename: Variant) -> void:
	vc_file = String(filename)

func PlayerNameString(pid: Variant) -> String:
	return "Jogador %d" % int(pid)

func PlayerIDNameString(pid: Variant) -> String:
	return "Jogador %d" % int(pid)

func rmGetPlayerName(player_id: Variant) -> String:
	var pid: int = int(player_id) if player_id != null else 1
	return "Jogador %d" % pid


# ── Finalização: Grade de Passabilidade, Regras Especiais & Conectividade ────

func finalize_grids() -> void:
	var row: int = grid_w + 1
	var total: int = row * (grid_h + 1)
	if passability_grid.size() != total:
		passability_grid.resize(total)
	if no_build_grid.size() != total:
		no_build_grid.resize(total)
	if near_water_grid.size() != total:
		near_water_grid.resize(total)
	near_water_grid.fill(0)

	# 1. Alinha o nível da água com a convenção real do Bang! Engine:
	# Em mapas iniciados em terra (ex.: Mediterranean, Oasis, Anatolia), rmSetSeaLevel(0.0) + land=0.0
	# significa que os corpos d'água escavados ficam abaixo da margem (~0.85m abaixo do solo seco),
	# evitando Z-fighting e listras sobre o terreno plano!
	var initial_water: int = 0
	var dry_sum: float = 0.0
	var dry_cnt: int = 0
	for idx0 in range(total):
		var tl0: String = terrain_grid[idx0].to_lower()
		var ice0: bool = tl0.contains("icea") or tl0.contains("iceb") or tl0.contains("icec")
		if ice0:
			water_grid[idx0] = 0
		if water_grid[idx0] == 1:
			initial_water += 1
		else:
			dry_sum += heights[idx0]
			dry_cnt += 1
	if not _base_was_water and initial_water > 30 and dry_cnt > 0:
		var dry_base: float = dry_sum / float(dry_cnt)
		if sea_level >= dry_base - 0.35:
			sea_level = dry_base - 0.85
		for idxw in range(total):
			if water_grid[idxw] == 1 and heights[idxw] > sea_level - 0.65:
				heights[idxw] = sea_level - 1.4

	# 2. Suavização orgânica do relevo (2 passadas leves apenas em tiles sem penhasco real)
	# Elimina degraus quadrados nas colinas e cria praias/margens graduais como no AoM original.
	for _pass in range(2):
		var smoothed: PackedFloat32Array = heights.duplicate()
		for gz in range(1, grid_h):
			for gx in range(1, grid_w):
				var idx: int = gz * row + gx
				if cliff_grid[idx] == 1:
					continue
				if cliff_grid[idx - 1] == 1 or cliff_grid[idx + 1] == 1 or cliff_grid[idx - row] == 1 or cliff_grid[idx + row] == 1:
					continue
				smoothed[idx] = (heights[idx] * 4.0 + heights[idx - 1] + heights[idx + 1] + heights[idx - row] + heights[idx + row]) / 8.0
		heights = smoothed

	# 2.5 Nivelamento oficial do AoM sob cada Centro Urbano / Assentamento (evita fundação em declive)
	for obj_s in _placed_objects:
		var ot_s: String = String(obj_s["type"]).to_lower()
		if ot_s == "settlement level 1" or ot_s == "citadel center" or ot_s == "settlement":
			var sp: Vector3 = obj_s["pos"]
			var cx: int = clampi(int(round((sp.x + map_size_x * 0.5) / TILE_METERS)), 0, grid_w)
			var cz: int = clampi(int(round((sp.z + map_size_z * 0.5) / TILE_METERS)), 0, grid_h)
			var base_h: float = heights[cz * row + cx]
			var flat_r: int = 4
			var blend_r: int = 7
			for dz in range(-blend_r, blend_r + 1):
				var nz: int = cz + dz
				if nz < 0 or nz > grid_h:
					continue
				for dx in range(-blend_r, blend_r + 1):
					var nx: int = cx + dx
					if nx < 0 or nx > grid_w:
						continue
					var dist_t: float = sqrt(float(dx * dx + dz * dz))
					if dist_t > float(blend_r):
						continue
					var nidx: int = nz * row + nx
					if water_grid[nidx] == 1 or cliff_grid[nidx] == 1:
						continue
					var w_flat: float = 1.0 if dist_t <= float(flat_r) else (1.0 - (dist_t - float(flat_r)) / float(blend_r - flat_r))
					w_flat = w_flat * w_flat * (3.0 - 2.0 * w_flat)
					heights[nidx] = lerpf(heights[nidx], base_h, w_flat)

	# 3. Marca faixa costeira real (até 3 tiles de distância de tiles de água) para splat de praia
	var water_count: int = 0
	for gz in range(grid_h + 1):
		for gx in range(grid_w + 1):
			var idx: int = gz * row + gx
			var tl: String = terrain_grid[idx].to_lower()
			var is_ice: bool = tl.contains("icea") or tl.contains("iceb") or tl.contains("icec")
			if is_ice:
				water_grid[idx] = 0
			elif water_grid[idx] == 1 or (initial_water > 30 and heights[idx] < sea_level - 0.20):
				water_grid[idx] = 1
				water_count += 1
				for dz in range(-3, 4):
					var nz: int = gz + dz
					if nz < 0 or nz > grid_h:
						continue
					for dx in range(-3, 4):
						var nx: int = gx + dx
						if nx >= 0 and nx <= grid_w:
							near_water_grid[nz * row + nx] = 1

	# 4. Preenche passability_grid e no_build_grid sem bloquear colinas caminháveis!
	for gz in range(grid_h + 1):
		for gx in range(grid_w + 1):
			var idx: int = gz * row + gx
			var h: float = heights[idx]
			var tl: String = terrain_grid[idx].to_lower()
			var is_ice: bool = tl.contains("icea") or tl.contains("iceb") or tl.contains("icec")
			var slope: float = 0.0
			if gx < grid_w:
				slope = maxf(slope, absf(heights[idx + 1] - h))
			if gz < grid_h:
				slope = maxf(slope, absf(heights[idx + row] - h))

			if is_ice:
				# Ghost Lake: gelo sólido navegável a pé, mas proibido construir!
				water_grid[idx] = 0
				passability_grid[idx] = PASS_ICE_NO_BUILD
				no_build_grid[idx] = 1
			elif water_grid[idx] == 1:
				passability_grid[idx] = PASS_WATER
				no_build_grid[idx] = 1
			elif near_water_grid[idx] == 1 and h < sea_level + 0.18 and (tl.contains("river") or tl.contains("shallow") or tl.contains("mud") or tl.contains("marsh")):
				passability_grid[idx] = PASS_SHALLOWS
				no_build_grid[idx] = 1
			elif cliff_grid[idx] == 1 or (cliff_grid[idx] != 2 and slope > 2.8):
				passability_grid[idx] = PASS_CLIFF_BLOCKED
				no_build_grid[idx] = 1
			else:
				passability_grid[idx] = PASS_LAND
				no_build_grid[idx] = 0

	# Extrai regras especiais dos objetos e triggers gerados pelo .xs
	var has_starting_tc: bool = false
	var has_citadel: bool = false
	var has_plenty_vault: bool = false
	var plenty_vault_pos: Vector3 = Vector3.ZERO
	var has_snow_weather: bool = false
	for obj in _placed_objects:
		var ot: String = String(obj["type"]).to_lower()
		if ot == "settlement level 1":
			has_starting_tc = true
		elif ot == "citadel center":
			has_starting_tc = true
			has_citadel = true
		elif ot.contains("plenty vault"):
			has_plenty_vault = true
			plenty_vault_pos = obj["pos"]
	for tr in _triggers:
		for ef in tr.get("effects", []):
			if String(ef.get("type", "")).to_lower() == "render snow":
				has_snow_weather = true

	var is_island: bool = _check_players_separated_by_water()
	map_rules = {
		"is_nomad": (not has_starting_tc),
		"is_sudden_death": (has_citadel or vc_file.to_lower().contains("suddendeath")),
		"is_king_of_the_hill": has_plenty_vault,
		"plenty_vault_pos": plenty_vault_pos,
		"has_snow_weather": has_snow_weather,
		"has_water": water_count > 30,
		"water_ratio": float(water_count) / float(maxi(1, total)),
		"is_island_map": is_island,
		"lighting_set": lighting_set,
		"sea_type": sea_type,
		"sea_level": sea_level,
		"vc_file": vc_file,
	}


func _check_players_separated_by_water() -> bool:
	if num_players < 2:
		return false
	var row: int = grid_w + 1
	var p1_w: Vector2 = _frac_to_world(player_locs[1].x, player_locs[1].y)
	var p2_w: Vector2 = _frac_to_world(player_locs[2].x, player_locs[2].y)
	var sx: int = clampi(int((p1_w.x + map_size_x * 0.5) / TILE_METERS), 0, grid_w)
	var sz: int = clampi(int((p1_w.y + map_size_z * 0.5) / TILE_METERS), 0, grid_h)
	var tx: int = clampi(int((p2_w.x + map_size_x * 0.5) / TILE_METERS), 0, grid_w)
	var tz: int = clampi(int((p2_w.y + map_size_z * 0.5) / TILE_METERS), 0, grid_h)

	# BFS em passo de 2 tiles para verificar se há caminho terrestre entre P1 e P2
	var visited := PackedByteArray()
	visited.resize(row * (grid_h + 1))
	var queue: Array[int] = [sz * row + sx]
	visited[sz * row + sx] = 1
	var head: int = 0
	var dirs: Array[Vector2i] = [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]
	while head < queue.size():
		var cur: int = queue[head]
		head += 1
		var cx: int = cur % row
		var cz: int = cur / row
		if absi(cx - tx) <= 4 and absi(cz - tz) <= 4:
			return false # Conectados por terra/vau/gelo!
		for d in dirs:
			var nx: int = cx + d.x
			var nz: int = cz + d.y
			if nx < 0 or nx > grid_w or nz < 0 or nz > grid_h:
				continue
			var nidx: int = nz * row + nx
			if visited[nidx] == 1:
				continue
			var pcode: int = passability_grid[nidx]
			if pcode == PASS_WATER or pcode == PASS_CLIFF_BLOCKED:
				continue
			visited[nidx] = 1
			queue.append(nidx)
	return true


func _frac_to_world(fx: float, fz: float) -> Vector2:
	return Vector2((fx - 0.5) * map_size_x, (fz - 0.5) * map_size_z)

class_name RmsRuntime
extends RefCounted
## Runtime completo da API `rm*` do Age of Mythology para executar scripts `.xs` reais.

const TILE_METERS := 2.0

var rng := RandomNumberGenerator.new()
var map_size_x: float = 220.0
var map_size_z: float = 220.0
var grid_w: int = 110
var grid_h: int = 110
var sea_level: float = 0.0
var sea_type: String = "mediterranean sea"
var base_terrain: String = "GrassDirt25"
var lighting_set: String = ""

var heights: PackedFloat32Array = PackedFloat32Array()
var terrain_grid: PackedStringArray = PackedStringArray()
var water_grid: PackedByteArray = PackedByteArray()

var num_players: int = 2
var player_locs: Array[Vector2] = [] # frações 0..1
var player_teams: Array[int] = [0, 1, 2]
var player_cultures: Array[int] = [0, 0, 2]

var _classes: Dictionary = {} # name -> id
var _class_areas: Dictionary = {} # class_id -> Array[Vector2] (posições em metros)
var _constraints: Array[Dictionary] = []
var _areas: Array[Dictionary] = []
var _area_names: Dictionary = {} # name -> id
var _object_defs: Array[Dictionary] = []
var _placed_objects: Array[Dictionary] = [] # { "type": String, "pos": Vector3, "owner": int, "class_ids": Array }
var _fair_locs: Array[Dictionary] = []
var _placed_fair_locs: Dictionary = {} # pid -> Array[Vector2]
var _connections: Array[Dictionary] = []

func setup(p_seed: int, p_num_players: int = 2) -> void:
	rng.seed = p_seed
	num_players = maxi(2, p_num_players)
	player_locs.clear()
	for i in range(num_players + 1):
		player_locs.append(Vector2(0.5, 0.5))

# ── Utilitários & Matemática ─────────────────────────────────────────────────

func rmSetStatusText(_txt: String, _pct: float) -> void: pass
func rmEchoInfo(txt: String) -> void: print("[RMS] ", txt)
func rmRandFloat(lo: float, hi: float) -> float: return rng.randf_range(lo, hi)
func rmRandInt(lo: int, hi: int) -> int: return rng.randi_range(lo, hi)
func rmDegreesToRadians(deg: float) -> float: return deg_to_rad(deg)
func rmXTilesToFraction(tiles: int) -> float: return float(tiles) / float(maxi(1, grid_w))
func rmZTilesToFraction(tiles: int) -> float: return float(tiles) / float(maxi(1, grid_h))
func rmXFractionToMeters(frac: float) -> float: return frac * map_size_x
func rmAreaTilesToFraction(tiles: int) -> float: return float(tiles) / float(maxi(1, grid_w * grid_h))
func rmAreaFractionToTiles(frac: float) -> int: return int(frac * float(grid_w * grid_h))

# ── Mapa & Terreno ───────────────────────────────────────────────────────────

func rmSetMapSize(sx: float, sz: float) -> void:
	map_size_x = maxf(80.0, sx)
	map_size_z = maxf(80.0, sz)
	grid_w = maxi(32, int(map_size_x / TILE_METERS))
	grid_h = maxi(32, int(map_size_z / TILE_METERS))
	var total := (grid_w + 1) * (grid_h + 1)
	heights.resize(total)
	heights.fill(0.0)
	terrain_grid.resize(total)
	water_grid.resize(total)
	water_grid.fill(0)

func rmSetSeaLevel(lvl: float) -> void:
	sea_level = lvl

func rmSetSeaType(stype: String) -> void:
	sea_type = stype

func rmSetLightingSet(lset: String) -> void:
	lighting_set = lset

func rmTerrainInitialize(ttype: String, height: float = 0.0) -> void:
	base_terrain = ttype
	terrain_grid.fill(ttype)
	if ttype.to_lower().contains("water"):
		water_grid.fill(1)
		heights.fill(sea_level - 2.0)
	else:
		water_grid.fill(0)
		heights.fill(height)

func rmSetGaiaCiv(_civ: int) -> void: pass
func rmAddPlayerResource(_pid: int, _res: String, _amt: float) -> void: pass

# ── Jogadores ────────────────────────────────────────────────────────────────

func rmPlacePlayersCircular(min_frac: float, max_frac: float, angle_var: float = 0.0) -> void:
	var r := (min_frac + max_frac) * 0.5
	var start_ang := rng.randf_range(0.0, TAU)
	for i in range(1, num_players + 1):
		var ang := start_ang + (float(i - 1) / float(num_players)) * TAU + rng.randf_range(-angle_var, angle_var)
		var px := clampf(0.5 + cos(ang) * r, 0.12, 0.88)
		var pz := clampf(0.5 + sin(ang) * r, 0.12, 0.88)
		player_locs[i] = Vector2(px, pz)
		_record_class_pos(rmClassID("player"), _frac_to_world(px, pz))

func rmPlacePlayersSquare(dist: float, _min_frac: float = 0.0, _max_frac: float = 0.0) -> void:
	rmPlacePlayersCircular(clampf(dist / maxf(1.0, map_size_x), 0.25, 0.4), 0.4, 0.15)

func rmPlacePlayersLine(x1: float, z1: float, x2: float, z2: float, _dist: float = 0.0, _var: float = 0.0) -> void:
	for i in range(1, num_players + 1):
		var t := float(i - 1) / float(maxi(1, num_players - 1))
		var px := lerpf(x1, x2, t)
		var pz := lerpf(z1, z2, t)
		player_locs[i] = Vector2(px, pz)
		_record_class_pos(rmClassID("player"), _frac_to_world(px, pz))

func rmPlayerLocXFraction(pid: int) -> float:
	return player_locs[clampi(pid, 0, player_locs.size() - 1)].x

func rmPlayerLocZFraction(pid: int) -> float:
	return player_locs[clampi(pid, 0, player_locs.size() - 1)].y

func rmSetTeamSpacingModifier(_mod: float) -> void: pass
func rmSetPlacementTeam(_t: int) -> void: pass
func rmSetPlacementSection(_a: float, _b: float) -> void: pass
func rmGetPlayerCulture(pid: int) -> int: return player_cultures[clampi(pid, 0, player_cultures.size() - 1)]
func rmGetPlayerTeam(pid: int) -> int: return player_teams[clampi(pid, 0, player_teams.size() - 1)]
func rmGetPlayerCiv(_pid: int) -> int: return 0
func rmGetNumberPlayersOnTeam(_tid: int) -> int: return 1

# ── Classes & Restrições ─────────────────────────────────────────────────────

func rmDefineClass(cname: String) -> int:
	if not _classes.has(cname):
		var cid := _classes.size()
		_classes[cname] = cid
		_class_areas[cid] = []
	return _classes[cname]

func rmClassID(cname: String) -> int:
	return rmDefineClass(cname)

func _record_class_pos(cid: int, world_pos: Vector2) -> void:
	if not _class_areas.has(cid):
		_class_areas[cid] = []
	_class_areas[cid].append(world_pos)

func rmCreateBoxConstraint(_name: String, x1: float, z1: float, x2: float, z2: float, _fail_inside: Variant = null) -> int:
	_constraints.append({"kind": "box", "x1": x1, "z1": z1, "x2": x2, "z2": z2})
	return _constraints.size() - 1

func rmCreateClassDistanceConstraint(_name: String, cid: int, dist: float) -> int:
	_constraints.append({"kind": "class_dist", "cid": cid, "dist": dist})
	return _constraints.size() - 1

func rmCreateTypeDistanceConstraint(_name: String, obj_type: String, dist: float) -> int:
	_constraints.append({"kind": "type_dist", "type": obj_type.to_lower(), "dist": dist})
	return _constraints.size() - 1

func rmCreateTerrainDistanceConstraint(_name: String, ttype: String, passable: bool, dist: float) -> int:
	_constraints.append({"kind": "terrain_dist", "type": ttype.to_lower(), "passable": passable, "dist": dist})
	return _constraints.size() - 1

func rmCreateTerrainMaxDistanceConstraint(_name: String, ttype: String, passable: bool, dist: float) -> int:
	_constraints.append({"kind": "terrain_max", "type": ttype.to_lower(), "passable": passable, "dist": dist})
	return _constraints.size() - 1

func rmCreateEdgeDistanceConstraint(_name: String, area_or_dist: Variant, dist_opt: Variant = null) -> int:
	if dist_opt != null:
		_constraints.append({"kind": "area_edge_dist", "aid": int(area_or_dist), "dist": float(dist_opt)})
	else:
		_constraints.append({"kind": "edge_dist", "dist": float(area_or_dist)})
	return _constraints.size() - 1

func rmCreateAreaDistanceConstraint(_name: String, aid: int, dist: float) -> int:
	_constraints.append({"kind": "area_dist", "aid": aid, "dist": dist})
	return _constraints.size() - 1

func rmCreateCliffRampConstraint(_name: String, _aid: int) -> int: return 0
func rmCreateCliffEdgeMaxDistanceConstraint(_name: String, _aid: int, _dist: float) -> int: return 0

# ── Áreas ────────────────────────────────────────────────────────────────────

func rmCreateArea(aname: String, _parent: int = -1) -> int:
	var aid := _areas.size()
	_area_names[aname] = aid
	_areas.append({
		"id": aid, "name": aname,
		"size_min": 0.01, "size_max": 0.02,
		"loc": Vector2(0.5, 0.5), "has_loc": false,
		"terrain": "", "forest": "", "water": "",
		"base_height": 0.0, "has_height": false,
		"cliff_height": 0.0, "classes": [], "constraints": [], "built": false,
		"radius_m": 12.0, "segments": [], "points": []
	})
	return aid

func rmAreaID(aname: String) -> int:
	return _area_names.get(aname, -1)

func rmSetAreaSize(aid: int, smin: float, smax: float = -1.0) -> void:
	if aid >= 0 and aid < _areas.size():
		_areas[aid]["size_min"] = smin
		_areas[aid]["size_max"] = smin if smax < 0.0 else smax

func rmSetAreaLocation(aid: int, fx: float, fz: float) -> void:
	if aid >= 0 and aid < _areas.size():
		_areas[aid]["loc"] = Vector2(fx, fz)
		_areas[aid]["has_loc"] = true

func rmSetAreaLocPlayer(aid: int, pid: int) -> void:
	rmSetAreaLocation(aid, rmPlayerLocXFraction(pid), rmPlayerLocZFraction(pid))

func rmSetAreaLocTeam(aid: int, tid: int) -> void:
	rmSetAreaLocPlayer(aid, clampi(tid + 1, 1, num_players))

func rmSetAreaTerrainType(aid: int, ttype: String) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["terrain"] = ttype

func rmSetAreaForestType(aid: int, ftype: String) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["forest"] = ftype

func rmSetAreaWaterType(aid: int, wtype: String) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["water"] = wtype

func rmSetAreaBaseHeight(aid: int, h: float) -> void:
	if aid >= 0 and aid < _areas.size():
		_areas[aid]["base_height"] = h
		_areas[aid]["has_height"] = true

func rmSetAreaCliffHeight(aid: int, h: float, _a: float = 0.0, _b: float = 0.0) -> void:
	if aid >= 0 and aid < _areas.size():
		_areas[aid]["cliff_height"] = h

func rmAddAreaToClass(aid: int, cid: int) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["classes"].append(cid)

func rmAddAreaConstraint(aid: int, cid: int) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["constraints"].append(cid)

func rmSetAreaCoherence(aid: int, v: float) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["coherence"] = clampf(v, 0.0, 1.0)
func rmSetAreaMinBlobs(_aid: int, _v: int) -> void: pass
func rmSetAreaMaxBlobs(_aid: int, _v: int) -> void: pass
func rmSetAreaMinBlobDistance(_aid: int, _v: float) -> void: pass
func rmSetAreaMaxBlobDistance(_aid: int, _v: float) -> void: pass
func rmSetAreaSmoothDistance(aid: int, v: int) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["smooth_dist"] = maxi(1, v)
func rmSetAreaHeightBlend(aid: int, v: int) -> void:
	if aid >= 0 and aid < _areas.size(): _areas[aid]["height_blend"] = maxi(1, v)
func rmSetAreaWarnFailure(_aid: int, _v: bool) -> void: pass
func rmAddAreaTerrainLayer(_aid: int, _t: String, _a: float, _b: float) -> void: pass
func rmSetAreaTerrainLayerVariance(_aid: int, _v: bool) -> void: pass
func rmSetAreaCliffType(_aid: int, _t: String) -> void: pass
func rmSetAreaCliffPainting(_aid: int, _a: bool, _b: bool, _c: bool, _d: float = 0.0, _e: bool = false) -> void: pass
func rmSetAreaCliffEdge(_aid: int, _a: int, _b: float, _c: float, _d: float, _e: int) -> void: pass
func rmAddAreaInfluenceSegment(aid: int, x1: float, z1: float, x2: float, z2: float) -> void:
	if aid >= 0 and aid < _areas.size():
		_areas[aid]["segments"].append([Vector2(x1, z1), Vector2(x2, z2)])
func rmSetPlayerArea(_pid: int, _aid: int) -> void: pass
func rmSetTeamArea(_tid: int, _aid: int) -> void: pass

func rmBuildArea(aid: int) -> bool:
	if aid < 0 or aid >= _areas.size() or _areas[aid]["built"]:
		return false
	var area: Dictionary = _areas[aid]
	area["built"] = true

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
			center_frac = Vector2(rng.randf_range(0.14, 0.86), rng.randf_range(0.14, 0.86))
			for _try in range(28):
				var cand_f := Vector2(rng.randf_range(0.10, 0.90), rng.randf_range(0.10, 0.90))
				var cand_w := _frac_to_world(cand_f.x, cand_f.y)
				if _check_constraints(cand_w, area["constraints"]):
					center_frac = cand_f
					break
		area["loc"] = center_frac
		area["has_loc"] = true

	var center_w := _frac_to_world(center_frac.x, center_frac.y)
	var area_frac := rng.randf_range(float(area["size_min"]), float(area["size_max"]))
	var radius_m := sqrt(maxf(0.0001, area_frac) * map_size_x * map_size_z / PI)
	area["radius_m"] = radius_m

	for cid in area["classes"]:
		_record_class_pos(cid, center_w)

	var coherence: float = float(area.get("coherence", 0.5))
	var blend_tiles: float = clampf(float(area.get("height_blend", 2)) + float(area.get("smooth_dist", 2)) * 0.15, 2.0, 8.0)
	var p1 := rng.randf_range(0.0, TAU)
	var p2 := rng.randf_range(0.0, TAU)
	var amp := (1.0 - coherence) * 0.28
	var is_water_area := String(area["water"]) != ""
	var is_forest_area := String(area["forest"]) != ""
	var segs_arr: Array = area.get("segments", [])

	if not segs_arr.is_empty():
		var strip_r := clampf(radius_m * 0.35, 6.0, 26.0)
		var r_tiles_s := maxi(2, int(strip_r / TILE_METERS))
		for seg in segs_arr:
			var a_w := _frac_to_world(seg[0].x, seg[0].y)
			var b_w := _frac_to_world(seg[1].x, seg[1].y)
			var seg_len := maxf(1.0, a_w.distance_to(b_w))
			var steps := maxi(6, int(seg_len / (TILE_METERS * 2.0)))
			for s_i in range(steps + 1):
				var sp := a_w.lerp(b_w, float(s_i) / float(steps))
				_paint_disk_area(area, sp, r_tiles_s, blend_tiles, amp, p1, p2, is_water_area, is_forest_area)
	else:
		var r_tiles := maxi(2, int(radius_m / TILE_METERS))
		_paint_disk_area(area, center_w, r_tiles, blend_tiles, amp, p1, p2, is_water_area, is_forest_area)

	if is_forest_area:
		var ftype := String(area["forest"])
		var tree_count := clampi(int(PI * radius_m * radius_m / 18.0), 14, 65)
		for _t in range(tree_count):
			var ang := rng.randf_range(0.0, TAU)
			var dist := sqrt(rng.randf()) * radius_m * 0.90
			var tx := center_w.x + cos(ang) * dist
			var tz := center_w.y + sin(ang) * dist
			_placed_objects.append({
				"type": "Tree:" + ftype, "pos": Vector3(tx, 0.0, tz), "owner": 0, "class_ids": area["classes"]
			})
	return true

func _paint_disk_area(area: Dictionary, center_w: Vector2, r_tiles: int, blend_tiles: float, amp: float, p1: float, p2: float, is_water_area: bool, is_forest_area: bool) -> void:
	var gx_c := int((center_w.x + map_size_x * 0.5) / TILE_METERS)
	var gz_c := int((center_w.y + map_size_z * 0.5) / TILE_METERS)
	var r_outer := r_tiles + int(ceil(blend_tiles))
	for dz in range(-r_outer, r_outer + 1):
		for dx in range(-r_outer, r_outer + 1):
			var gx := gx_c + dx
			var gz := gz_c + dz
			if gx < 0 or gx > grid_w or gz < 0 or gz > grid_h:
				continue
			var ang := atan2(float(dz), float(dx))
			var organic_r := float(r_tiles) * (1.0 + amp * sin(ang * 3.0 + p1) + (amp * 0.5) * cos(ang * 5.0 + p2))
			var d := sqrt(float(dx * dx + dz * dz))
			if d > organic_r + blend_tiles:
				continue
			var t := clampf(1.0 - maxf(0.0, d - (organic_r - blend_tiles * 0.35)) / maxf(1.0, blend_tiles * 1.35), 0.0, 1.0)
			t = t * t * (3.0 - 2.0 * t)
			var idx := gz * (grid_w + 1) + gx
			if is_water_area:
				heights[idx] = lerpf(heights[idx], sea_level - 1.8, t)
				if d <= organic_r:
					water_grid[idx] = 1
					terrain_grid[idx] = "water"
			else:
				if area["has_height"]:
					heights[idx] = lerpf(heights[idx], float(area["base_height"]), t)
				elif float(area["cliff_height"]) != 0.0:
					heights[idx] = lerpf(heights[idx], float(area["cliff_height"]), t)
				elif water_grid[idx] == 1 and String(area["terrain"]) != "":
					heights[idx] = lerpf(heights[idx], sea_level + 1.2, t)
				if d <= organic_r:
					water_grid[idx] = 0
					if String(area["terrain"]) != "":
						terrain_grid[idx] = String(area["terrain"])
					elif is_forest_area:
						terrain_grid[idx] = "ForestFloor"

func rmBuildAllAreas() -> void:
	for i in range(_areas.size()):
		if not _areas[i]["built"]:
			rmBuildArea(i)

# ── Objetos ──────────────────────────────────────────────────────────────────

func rmCreateObjectDef(oname: String) -> int:
	_object_defs.append({
		"name": oname, "items": [], "classes": [], "constraints": [],
		"min_dist": 0.0, "max_dist": 10.0
	})
	return _object_defs.size() - 1

func rmAddObjectDefItem(oid: int, item_type: String, count: int, cluster_dist: float) -> void:
	if oid >= 0 and oid < _object_defs.size():
		_object_defs[oid]["items"].append({"type": item_type, "count": count, "cluster": cluster_dist})

func rmAddObjectDefToClass(oid: int, cid: int) -> void:
	if oid >= 0 and oid < _object_defs.size(): _object_defs[oid]["classes"].append(cid)

func rmSetObjectDefMinDistance(oid: int, d: float) -> void:
	if oid >= 0 and oid < _object_defs.size(): _object_defs[oid]["min_dist"] = d

func rmSetObjectDefMaxDistance(oid: int, d: float) -> void:
	if oid >= 0 and oid < _object_defs.size(): _object_defs[oid]["max_dist"] = d

func rmAddObjectDefConstraint(oid: Variant, cid: Variant) -> void:
	if oid == null or cid == null:
		return
	if oid >= 0 and oid < _object_defs.size(): _object_defs[oid]["constraints"].append(cid)

func rmPlaceObjectDefPerPlayer(oid: int, use_player_owner: bool, count: int = 1) -> void:
	for pid in range(1, num_players + 1):
		var owner := pid if use_player_owner else 0
		var loc := player_locs[pid]
		rmPlaceObjectDefAtLoc(oid, owner, loc.x, loc.y, count)

func rmPlaceObjectDefAtLoc(oid: int, owner: int, fx: float, fz: float, count: int = 1) -> void:
	if oid < 0 or oid >= _object_defs.size():
		return
	var odef: Dictionary = _object_defs[oid]
	var origin := _frac_to_world(fx, fz)
	for _c in range(count):
		var pos := origin
		for _try in range(25):
			var ang := rng.randf_range(0.0, TAU)
			var dist := rng.randf_range(float(odef["min_dist"]), float(odef["max_dist"]))
			var cand := origin + Vector2(cos(ang) * dist, sin(ang) * dist)
			if _check_constraints(cand, odef["constraints"]):
				pos = cand
				break
		for item in odef["items"]:
			for _k in range(int(item["count"])):
				var j_ang := rng.randf_range(0.0, TAU)
				var j_dist := rng.randf_range(0.0, float(item["cluster"]))
				var p := pos + Vector2(cos(j_ang) * j_dist, sin(j_ang) * j_dist)
				_placed_objects.append({
					"type": String(item["type"]),
					"pos": Vector3(p.x, 0.0, p.y),
					"owner": owner,
					"class_ids": odef["classes"]
				})
				for cid in odef["classes"]:
					_record_class_pos(cid, p)

func rmPlaceObjectDefInArea(oid: int, owner: int, aid: int, count: int = 1) -> void:
	if aid >= 0 and aid < _areas.size():
		var loc: Vector2 = _areas[aid]["loc"]
		rmPlaceObjectDefAtLoc(oid, owner, loc.x, loc.y, count)
	else:
		rmPlaceObjectDefAtLoc(oid, owner, 0.5, 0.5, count)

func rmPlaceObjectDefAtAreaLoc(oid: int, owner: int, aid: int, count: int = 1) -> void:
	rmPlaceObjectDefInArea(oid, owner, aid, count)

func rmPlaceObjectDefInRandomAreaOfClass(oid: int, owner: int, cid: int, count: int = 1) -> void:
	var matching: Array[int] = []
	for i in range(_areas.size()):
		if cid in _areas[i]["classes"]:
			matching.append(i)
	if not matching.is_empty():
		var pick := matching[rng.randi_range(0, matching.size() - 1)]
		rmPlaceObjectDefInArea(oid, owner, pick, count)
	else:
		rmPlaceObjectDefAtLoc(oid, owner, rng.randf_range(0.2, 0.8), rng.randf_range(0.2, 0.8), count)

func rmGetNumberUnitsPlaced(_oid: int) -> int: return 1

func _check_constraints(pos: Vector2, cids: Array) -> bool:
	var fx := (pos.x + map_size_x * 0.5) / map_size_x
	var fz := (pos.y + map_size_z * 0.5) / map_size_z
	for cid in cids:
		if cid < 0 or cid >= _constraints.size():
			continue
		var c: Dictionary = _constraints[cid]
		match String(c["kind"]):
			"box":
				if fx < float(c["x1"]) or fx > float(c["x2"]) or fz < float(c["z1"]) or fz > float(c["z2"]):
					return false
			"class_dist":
				for p2 in _class_areas.get(int(c["cid"]), []):
					if pos.distance_to(p2) < float(c["dist"]):
						return false
			"edge_dist":
				var m := float(c["dist"])
				if absf(pos.x) > map_size_x * 0.5 - m or absf(pos.y) > map_size_z * 0.5 - m:
					return false
			"area_edge_dist":
				var aid_e: int = int(c["aid"])
				if aid_e >= 0 and aid_e < _areas.size():
					var ac := _frac_to_world(_areas[aid_e]["loc"].x, _areas[aid_e]["loc"].y)
					var max_r: float = maxf(2.0, float(_areas[aid_e].get("radius_m", 12.0)) - float(c["dist"]))
					if pos.distance_to(ac) > max_r:
						return false
			"area_dist":
				var aid_d: int = int(c["aid"])
				if aid_d >= 0 and aid_d < _areas.size():
					var ac2 := _frac_to_world(_areas[aid_d]["loc"].x, _areas[aid_d]["loc"].y)
					if pos.distance_to(ac2) < float(c["dist"]):
						return false
			"terrain_dist":
				var gx := clampi(int((pos.x + map_size_x * 0.5) / TILE_METERS), 0, grid_w)
				var gz := clampi(int((pos.y + map_size_z * 0.5) / TILE_METERS), 0, grid_h)
				var idx := gz * (grid_w + 1) + gx
				var tt := String(c["type"])
				if tt.contains("water") and water_grid[idx] == 1:
					return false
	return true

# ── FairLocs, Conexões & Triggers ────────────────────────────────────────────

func rmAddFairLoc(name: String, forward: bool, inside: bool, min_d: float, max_d: float, dist_between: float = 0.0, edge_dist: float = 0.0, _player_area: bool = false, _team_area: bool = false) -> int:
	_fair_locs.append({
		"name": name, "forward": forward, "inside": inside,
		"min": min_d, "max": max_d, "between": dist_between, "edge": edge_dist,
		"constraints": []
	})
	return _fair_locs.size() - 1

func rmAddFairLocConstraint(fid: int, cid: int) -> void:
	if fid >= 0 and fid < _fair_locs.size():
		_fair_locs[fid]["constraints"].append(cid)

func rmPlaceFairLocs() -> void:
	_placed_fair_locs.clear()
	for pid in range(1, num_players + 1):
		var list: Array[Vector2] = []
		var p_w := _frac_to_world(player_locs[pid].x, player_locs[pid].y)
		var to_center := (Vector2.ZERO - p_w)
		var base_ang := to_center.angle() if to_center.length() > 1.0 else 0.0
		for fl in _fair_locs:
			var chosen := p_w + Vector2(cos(base_ang), sin(base_ang)) * ((float(fl["min"]) + float(fl["max"])) * 0.5)
			for _try in range(30):
				var spread := PI * 0.45 if bool(fl["forward"]) else PI
				var ang := base_ang + rng.randf_range(-spread, spread)
				if not bool(fl["forward"]):
					ang += PI
				var dist := rng.randf_range(float(fl["min"]), float(fl["max"]))
				var cand := p_w + Vector2(cos(ang) * dist, sin(ang) * dist)
				var edge_m := maxf(10.0, float(fl["edge"]))
				if absf(cand.x) > map_size_x * 0.5 - edge_m or absf(cand.y) > map_size_z * 0.5 - edge_m:
					continue
				if _check_constraints(cand, fl["constraints"]):
					chosen = cand
					break
			var fx := clampf((chosen.x + map_size_x * 0.5) / map_size_x, 0.06, 0.94)
			var fz := clampf((chosen.y + map_size_z * 0.5) / map_size_z, 0.06, 0.94)
			list.append(Vector2(fx, fz))
		_placed_fair_locs[pid] = list

func rmGetNumberFairLocs(pid: int = 1) -> int:
	var list: Array = _placed_fair_locs.get(pid, [])
	return list.size()

func rmFairLocXFraction(pid: int, idx: int = 0) -> float:
	var list: Array = _placed_fair_locs.get(pid, [])
	if list.is_empty():
		return 0.5
	return list[clampi(idx, 0, list.size() - 1)].x

func rmFairLocZFraction(pid: int, idx: int = 0) -> float:
	var list: Array = _placed_fair_locs.get(pid, [])
	if list.is_empty():
		return 0.5
	return list[clampi(idx, 0, list.size() - 1)].y

func rmResetFairLocs() -> void:
	_fair_locs.clear()
	_placed_fair_locs.clear()

func rmCreateConnection(cname: String) -> int:
	_connections.append({"name": cname, "type": 0, "width": 8.0, "base_height": 0.0, "has_height": false, "areas": [], "terrain": ""})
	return _connections.size() - 1
func rmSetConnectionType(id: int, t: int, _a: bool = true, _b: float = 0.0) -> void:
	if id >= 0 and id < _connections.size(): _connections[id]["type"] = t
func rmSetConnectionWidth(id: int, w: float, _v: float = 0.0) -> void:
	if id >= 0 and id < _connections.size(): _connections[id]["width"] = maxf(4.0, w)
func rmSetConnectionBaseHeight(id: int, h: float) -> void:
	if id >= 0 and id < _connections.size():
		_connections[id]["base_height"] = h
		_connections[id]["has_height"] = true
func rmSetConnectionHeightBlend(_id: int, _b: int) -> void: pass
func rmSetConnectionSmoothDistance(_id: int, _d: int) -> void: pass
func rmSetConnectionWarnFailure(_id: int, _w: bool) -> void: pass
func rmSetConnectionTerrainCost(_id: int, _t: String, _c: float) -> void: pass
func rmSetConnectionPositionVariance(_id: int, _v: float) -> void: pass
func rmAddConnectionArea(id: int, aid: int) -> void:
	if id >= 0 and id < _connections.size(): _connections[id]["areas"].append(aid)
func rmAddConnectionToClass(_id: int, _cid: int) -> void: pass
func rmAddConnectionStartConstraint(_id: int, _cid: int) -> void: pass
func rmAddConnectionEndConstraint(_id: int, _cid: int) -> void: pass
func rmAddConnectionTerrainReplacement(id: int, _a: String, b: String) -> void:
	if id >= 0 and id < _connections.size() and b != "": _connections[id]["terrain"] = b
func rmBuildConnection(id: int) -> void:
	if id < 0 or id >= _connections.size():
		return
	var conn: Dictionary = _connections[id]
	var pts: Array[Vector2] = []
	for aid in conn["areas"]:
		if aid >= 0 and aid < _areas.size():
			pts.append(_frac_to_world(_areas[aid]["loc"].x, _areas[aid]["loc"].y))
	if pts.size() < 2 and int(conn["type"]) >= 1:
		for pid in range(1, num_players + 1):
			pts.append(_frac_to_world(player_locs[pid].x, player_locs[pid].y))
	if pts.size() < 2:
		return
	var r_tiles := maxi(2, int((float(conn["width"]) * 0.5) / TILE_METERS))
	var tname := String(conn["terrain"])
	for i in range(pts.size() - 1):
		var a := pts[i]
		var b := pts[i + 1]
		var steps := maxi(8, int(a.distance_to(b) / TILE_METERS))
		for s in range(steps + 1):
			var p := a.lerp(b, float(s) / float(steps))
			var gx_c := int((p.x + map_size_x * 0.5) / TILE_METERS)
			var gz_c := int((p.y + map_size_z * 0.5) / TILE_METERS)
			for dz in range(-r_tiles, r_tiles + 1):
				for dx in range(-r_tiles, r_tiles + 1):
					if dx * dx + dz * dz > r_tiles * r_tiles:
						continue
					var gx := gx_c + dx
					var gz := gz_c + dz
					if gx < 0 or gx > grid_w or gz < 0 or gz > grid_h:
						continue
					var idx := gz * (grid_w + 1) + gx
					water_grid[idx] = 0
					if conn["has_height"]:
						heights[idx] = float(conn["base_height"])
					elif heights[idx] < sea_level + 0.4:
						heights[idx] = sea_level + 0.6
					if tname != "":
						terrain_grid[idx] = tname

func rmCreateTrigger(_n: String) -> int: return 0
func rmTriggerID(_n: String) -> int: return 0
func rmSwitchToTrigger(_id: int) -> void: pass
func rmSetTriggerPriority(_p: int) -> void: pass
func rmSetTriggerActive(_a: bool) -> void: pass
func rmSetTriggerLoop(_l: bool) -> void: pass
func rmAddTriggerCondition(_c: String) -> void: pass
func rmSetTriggerConditionParam(_p: String, _v: String) -> void: pass
func rmSetTriggerConditionParamInt(_p: String, _v: int) -> void: pass
func rmAddTriggerEffect(_e: String) -> void: pass
func rmSetTriggerEffectParam(_p: String, _v: String) -> void: pass
func rmSetTriggerEffectParamInt(_p: String, _v: int) -> void: pass
func rmSetTriggerEffectParamFloat(_p: String, _v: float) -> void: pass
func PlayerNameString(pid: int) -> String: return "Player %d" % pid
func PlayerIDNameString(pid: int) -> String: return "Player %d" % pid

func _frac_to_world(fx: float, fz: float) -> Vector2:
	return Vector2((fx - 0.5) * map_size_x, (fz - 0.5) * map_size_z)


# --- APIs rm* complementares para 100% de cobertura dos 48 scripts .xs oficiais ---
func rmAddAreaCliffEdgeAvoidClass(_aid: Variant, _cid: Variant, _dist: Variant = 0.0) -> void:
	pass


func rmAddAreaInfluencePoint(aid: Variant, x: Variant, z: Variant) -> void:
	var a := int(aid)
	if a >= 0 and a < _areas.size():
		_areas[a]["points"].append(Vector2(float(x), float(z)))


func rmGetPlayerName(player_id: Variant) -> String:
	var pid: int = int(player_id) if player_id != null else 1
	return "Jogador %d" % pid


func rmSetVCFile(_filename: Variant) -> void:
	pass

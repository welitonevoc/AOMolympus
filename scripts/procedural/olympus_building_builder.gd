class_name OlympusBuildingBuilder
extends RefCounted

## Gerador Procedural de Construcoes (Piloto GDScript -> arquitetura 1:1 para porte C++ GDExtension).
## Gera uma unica ArrayMesh multi-surface por (civ, building_kind, age_tier, faction) com cache em memoria.

static var _mesh_cache: Dictionary = {}
static var _material_cache: Dictionary = {}
static var _texture_cache: Dictionary = {}


static func build_greek_zeus_house(age_tier: int = 1, faction: String = "player") -> Node3D:
	var tier: int = clampi(age_tier, 1, 4)
	var cache_key: String = "greek_zeus_house_v2_%d_%s" % [tier, faction]
	var mesh: ArrayMesh = _mesh_cache.get(cache_key, null) as ArrayMesh
	if mesh == null:
		mesh = _generate_greek_zeus_house_mesh(tier, faction)
		_mesh_cache[cache_key] = mesh

	var root: Node3D = Node3D.new()
	root.name = "ProceduralGreekZeusHouse_Age%d" % tier

	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "HouseMesh"
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(mi)
	return root


static func _generate_greek_zeus_house_mesh(age_tier: int, faction: String) -> ArrayMesh:
	var mesh: ArrayMesh = ArrayMesh.new()

	# 1) Patio ladrilhado + muro baixo perimetral com pilares e abertura frontal
	var st_stone: SurfaceTool = _begin_surface()
	# Piso do patio (levemente elevado sobre Y=0)
	_add_box(st_stone, Vector3(0.0, 0.05, 0.0), Vector3(4.30, 0.10, 4.30))
	# Degraus frontais da casa (3 degraus)
	_add_box(st_stone, Vector3(0.0, 0.12, 1.24), Vector3(1.16, 0.08, 0.48))
	_add_box(st_stone, Vector3(0.0, 0.20, 1.12), Vector3(1.04, 0.08, 0.34))
	_add_box(st_stone, Vector3(0.0, 0.28, 1.00), Vector3(0.92, 0.08, 0.22))
	# Pedestais das tochas na entrada
	_add_box(st_stone, Vector3(-0.62, 0.24, 1.18), Vector3(0.20, 0.28, 0.20))
	_add_box(st_stone, Vector3(0.62, 0.24, 1.18), Vector3(0.20, 0.28, 0.20))

	# Muro perimetral (altura 0.44, espessura 0.16)
	var wall_y: float = 0.32
	# Muro traseiro (-Z)
	_add_box(st_stone, Vector3(0.0, wall_y, -2.06), Vector3(4.12, 0.44, 0.16))
	# Muros laterais (-X e +X)
	_add_box(st_stone, Vector3(-2.06, wall_y, 0.0), Vector3(0.16, 0.44, 4.12))
	_add_box(st_stone, Vector3(2.06, wall_y, 0.0), Vector3(0.16, 0.44, 4.12))
	# Muro frontal com abertura central de 1.36m
	_add_box(st_stone, Vector3(-1.37, wall_y, 2.06), Vector3(1.38, 0.44, 0.16))
	_add_box(st_stone, Vector3(1.37, wall_y, 2.06), Vector3(1.38, 0.44, 0.16))

	# Pilares do muro (4 cantos + 2 da entrada + 2 intermediarios laterais)
	var pillar_positions: Array = [
		Vector3(-2.06, 0.38, -2.06), Vector3(2.06, 0.38, -2.06),
		Vector3(-2.06, 0.38, 2.06), Vector3(2.06, 0.38, 2.06),
		Vector3(-0.70, 0.38, 2.06), Vector3(0.70, 0.38, 2.06),
		Vector3(-2.06, 0.38, 0.0), Vector3(2.06, 0.38, 0.0),
	]
	for p in pillar_positions:
		var pos: Vector3 = p
		_add_box(st_stone, pos, Vector3(0.26, 0.56, 0.26))
		_add_box(st_stone, pos + Vector3(0.0, 0.30, 0.0), Vector3(0.32, 0.07, 0.32))

	# Beiral branco sob o telhado e frontao da porta
	var house_h: float = 1.66 if age_tier == 1 else (1.80 if age_tier == 2 else 1.94)
	var house_base_y: float = 0.10
	var eave_y: float = house_base_y + house_h + 0.22
	_add_box(st_stone, Vector3(0.0, eave_y, -0.18), Vector3(2.58, 0.12, 2.38))
	# Pequeno frontao de pedra sobre a porta
	_add_box(st_stone, Vector3(0.0, house_base_y + 1.28, 0.96), Vector3(1.06, 0.09, 0.20))
	_add_gable_end(st_stone, Vector3(0.0, house_base_y + 1.32, 0.96), 1.04, 0.24, 0.16)
	_commit_surface(st_stone, mesh, _get_material("marble_blocks", faction))

	# 2) Paredes da casa em marmore branco
	var st_wall: SurfaceTool = _begin_surface()
	_add_box(st_wall, Vector3(0.0, house_base_y + house_h * 0.5, -0.18), Vector3(2.26, house_h, 2.06))
	_commit_surface(st_wall, mesh, _get_material("marble_blocks", faction))

	# 3) Pilastras douradas nos cantos, friso superior/inferior, emblemas no frontao e esfera no topo
	var st_gold: SurfaceTool = _begin_surface()
	# Pilastras douradas nos 4 cantos
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(st_gold, Vector3(sx * 1.12, house_base_y + house_h * 0.5, -0.18 + sz * 1.02), Vector3(0.20, house_h, 0.20))
	# Friso dourado inferior e superior em toda a volta
	_add_box(st_gold, Vector3(0.0, house_base_y + 0.10, -0.18), Vector3(2.38, 0.14, 2.18))
	_add_box(st_gold, Vector3(0.0, house_base_y + house_h + 0.09, -0.18), Vector3(2.42, 0.18, 2.22))
	# Moldura dourada das janelas laterais
	for sx in [-1.0, 1.0]:
		_add_box(st_gold, Vector3(sx * 1.15, house_base_y + 0.92, -0.18), Vector3(0.08, 0.56, 0.66))
		_add_gable_end(st_gold, Vector3(sx * 1.16, house_base_y + 1.22, -0.18), 0.12, 0.18, 0.72)

	# Frontao: ornamento dourado + esfera dourada no pico
	var roof_base_y: float = eave_y + 0.06
	var roof_peak_h: float = 0.88 if age_tier < 3 else 0.98
	# Moldura dourada do timpano frontal
	_add_box(st_gold, Vector3(0.0, roof_base_y + 0.05, 0.95), Vector3(2.34, 0.09, 0.08))
	# Ornamento central em relevo no frontao
	_add_cylinder(st_gold, Vector3(0.0, roof_base_y + roof_peak_h * 0.38, 0.97), 0.22, 0.16, 0.06, 10, true)
	_add_box(st_gold, Vector3(-0.36, roof_base_y + roof_peak_h * 0.22, 0.97), Vector3(0.38, 0.10, 0.05))
	_add_box(st_gold, Vector3(0.36, roof_base_y + roof_peak_h * 0.22, 0.97), Vector3(0.38, 0.10, 0.05))
	# Acroterio + esfera dourada no topo do telhado
	var peak_y: float = roof_base_y + roof_peak_h + 0.10
	_add_box(st_gold, Vector3(0.0, peak_y, 0.96), Vector3(0.18, 0.16, 0.18))
	_add_sphere(st_gold, Vector3(0.0, peak_y + 0.18, 0.96), 0.14, 10, 8)
	# Braseiros dourados das tochas
	_add_cylinder(st_gold, Vector3(-0.62, 0.42, 1.18), 0.08, 0.12, 0.10, 8)
	_add_cylinder(st_gold, Vector3(0.62, 0.42, 1.18), 0.08, 0.12, 0.10, 8)
	_commit_surface(st_gold, mesh, _get_material("gold", faction))

	# 4) Telhado azul-real de Zeus em telhas + timpanos
	var st_roof: SurfaceTool = _begin_surface()
	_add_gable_roof(st_roof, Vector3(0.0, roof_base_y, -0.18), 2.72, 2.52, roof_peak_h, 0.12)
	_add_box(st_roof, Vector3(0.0, roof_base_y + roof_peak_h + 0.05, -0.18), Vector3(0.20, 0.10, 2.58))
	_add_gable_end(st_roof, Vector3(0.0, roof_base_y, 0.91), 2.40, roof_peak_h, 0.10)
	_add_gable_end(st_roof, Vector3(0.0, roof_base_y, -1.27), 2.40, roof_peak_h, 0.10)
	_commit_surface(st_roof, mesh, _get_material("roof_blue", faction))

	# 5) Madeira: porta dupla, venezianas das janelas e troncos das oliveiras
	var st_wood: SurfaceTool = _begin_surface()
	# Porta dupla frontal
	_add_box(st_wood, Vector3(0.0, house_base_y + 0.68, 0.87), Vector3(0.76, 1.06, 0.08))
	# Batentes da porta
	_add_box(st_wood, Vector3(-0.42, house_base_y + 0.68, 0.89), Vector3(0.10, 1.12, 0.10))
	_add_box(st_wood, Vector3(0.42, house_base_y + 0.68, 0.89), Vector3(0.10, 1.12, 0.10))
	# Janelas laterais com venezianas abertas
	for sx in [-1.0, 1.0]:
		_add_box(st_wood, Vector3(sx * 1.16, house_base_y + 0.92, -0.18), Vector3(0.06, 0.44, 0.36))
		_add_box(st_wood, Vector3(sx * 1.18, house_base_y + 0.92, -0.44), Vector3(0.05, 0.44, 0.18))
		_add_box(st_wood, Vector3(sx * 1.18, house_base_y + 0.92, 0.08), Vector3(0.05, 0.44, 0.18))
	# Troncos das 2 oliveiras nos cantos do patio
	_add_cylinder(st_wood, Vector3(-1.58, 0.46, -1.48), 0.08, 0.06, 0.72, 7)
	_add_cylinder(st_wood, Vector3(1.58, 0.46, -1.48), 0.08, 0.06, 0.72, 7)
	_commit_surface(st_wood, mesh, _get_material("wood", faction))

	# 6) Anforas gregas em terracota nos cantos e perto da entrada
	var st_amphora: SurfaceTool = _begin_surface()
	var amphora_positions: Array = [
		Vector3(-1.02, 0.10, 1.38),
		Vector3(1.02, 0.10, 1.38),
		Vector3(-1.58, 0.10, 0.65),
		Vector3(1.58, 0.10, 0.65),
	]
	for a_pos in amphora_positions:
		var ap: Vector3 = a_pos
		_add_cylinder(st_amphora, ap + Vector3(0.0, 0.16, 0.0), 0.09, 0.14, 0.32, 8)
		_add_cylinder(st_amphora, ap + Vector3(0.0, 0.36, 0.0), 0.14, 0.06, 0.10, 8)
		_add_cylinder(st_amphora, ap + Vector3(0.0, 0.44, 0.0), 0.06, 0.09, 0.08, 8)
	_commit_surface(st_amphora, mesh, _get_material("terracotta", faction))

	# 7) Vegetacao (copas das oliveiras + arbustos nos cantos do patio)
	var st_foliage: SurfaceTool = _begin_surface()
	# Copas das 2 oliveiras
	for tx in [-1.58, 1.58]:
		_add_sphere(st_foliage, Vector3(tx, 0.96, -1.48), 0.44, 8, 6)
		_add_sphere(st_foliage, Vector3(tx - 0.20, 0.86, -1.36), 0.28, 7, 5)
		_add_sphere(st_foliage, Vector3(tx + 0.20, 0.88, -1.60), 0.28, 7, 5)
	# Arbustos nos cantos frontais
	_add_sphere(st_foliage, Vector3(-1.56, 0.24, 1.56), 0.24, 7, 5)
	_add_sphere(st_foliage, Vector3(1.56, 0.24, 1.56), 0.24, 7, 5)
	_commit_surface(st_foliage, mesh, _get_material("foliage", faction))

	# 8) Chamas das 2 tochas da entrada (emissivas)
	var st_flame: SurfaceTool = _begin_surface()
	_add_cylinder(st_flame, Vector3(-0.62, 0.56, 1.18), 0.06, 0.01, 0.20, 6)
	_add_cylinder(st_flame, Vector3(0.62, 0.56, 1.18), 0.06, 0.01, 0.20, 6)
	_commit_surface(st_flame, mesh, _get_material("flame", faction))

	return mesh


static func _begin_surface() -> SurfaceTool:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _commit_surface(st: SurfaceTool, mesh: ArrayMesh, mat: Material) -> void:
	st.generate_normals()
	st.commit(mesh)
	var surf_idx: int = mesh.get_surface_count() - 1
	if surf_idx >= 0:
		mesh.surface_set_material(surf_idx, mat)


static func _get_material(kind: String, faction: String) -> StandardMaterial3D:
	var key: String = "%s_%s" % [kind, faction] if kind == "roof_blue" else kind
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.roughness = 0.85
	mat.metallic = 0.0
	match kind:
		"marble_blocks":
			mat.albedo_color = Color(0.95, 0.94, 0.91)
			mat.albedo_texture = _get_marble_block_texture()
			mat.uv1_scale = Vector3(2.0, 2.0, 2.0)
			mat.uv1_triplanar = true
			mat.roughness = 0.78
		"roof_blue":
			var is_player: bool = (faction == "player")
			mat.albedo_color = Color(0.18, 0.44, 0.86) if is_player else Color(0.74, 0.18, 0.18)
			mat.albedo_texture = _get_roof_tile_texture()
			mat.uv1_scale = Vector3(3.0, 3.0, 3.0)
			mat.uv1_triplanar = true
			mat.roughness = 0.62
		"gold":
			mat.albedo_color = Color(0.88, 0.71, 0.24)
			mat.metallic = 0.78
			mat.roughness = 0.30
		"wood":
			mat.albedo_color = Color(0.38, 0.24, 0.13)
			mat.roughness = 0.86
		"terracotta":
			mat.albedo_color = Color(0.68, 0.36, 0.21)
			mat.roughness = 0.80
		"foliage":
			mat.albedo_color = Color(0.28, 0.45, 0.19)
			mat.roughness = 0.90
		"flame":
			mat.albedo_color = Color(1.0, 0.72, 0.20)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.58, 0.14)
			mat.emission_energy_multiplier = 2.2
	_material_cache[key] = mat
	return mat


static func _get_marble_block_texture() -> ImageTexture:
	if _texture_cache.has("marble_blocks"):
		return _texture_cache["marble_blocks"] as ImageTexture
	var size: int = 128
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		var row: int = y / 32
		var in_row_y: int = y % 32
		for x in range(size):
			var offset_x: int = 32 if (row % 2 == 1) else 0
			var in_col_x: int = (x + offset_x) % 64
			var is_mortar: bool = (in_row_y <= 1 or in_col_x <= 1)
			var shade: float = 0.78 if is_mortar else (0.94 + 0.05 * sin(float(x * 7 + y * 13) * 0.1))
			img.set_pixel(x, y, Color(shade, shade * 0.99, shade * 0.96, 1.0))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_texture_cache["marble_blocks"] = tex
	return tex


static func _get_roof_tile_texture() -> ImageTexture:
	if _texture_cache.has("roof_tiles"):
		return _texture_cache["roof_tiles"] as ImageTexture
	var size: int = 128
	var img: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		var row: int = y / 16
		var in_row_y: int = y % 16
		for x in range(size):
			var offset_x: int = 16 if (row % 2 == 1) else 0
			var in_col_x: int = (x + offset_x) % 32
			var is_seam: bool = (in_row_y <= 1 or in_col_x <= 1)
			var v: float = 0.65 if is_seam else (0.88 + 0.08 * (float(in_row_y) / 16.0))
			img.set_pixel(x, y, Color(v, v, v, 1.0))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_texture_cache["roof_tiles"] = tex
	return tex


static func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(d)


static func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


static func _add_box(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var h: Vector3 = size * 0.5
	var p000: Vector3 = center + Vector3(-h.x, -h.y, -h.z)
	var p100: Vector3 = center + Vector3(h.x, -h.y, -h.z)
	var p110: Vector3 = center + Vector3(h.x, h.y, -h.z)
	var p010: Vector3 = center + Vector3(-h.x, h.y, -h.z)
	var p001: Vector3 = center + Vector3(-h.x, -h.y, h.z)
	var p101: Vector3 = center + Vector3(h.x, -h.y, h.z)
	var p111: Vector3 = center + Vector3(h.x, h.y, h.z)
	var p011: Vector3 = center + Vector3(-h.x, h.y, h.z)

	_add_quad(st, p001, p101, p111, p011)
	_add_quad(st, p100, p000, p010, p110)
	_add_quad(st, p101, p100, p110, p111)
	_add_quad(st, p000, p001, p011, p010)
	_add_quad(st, p011, p111, p110, p010)
	_add_quad(st, p000, p100, p101, p001)


static func _add_cylinder(
	st: SurfaceTool,
	center: Vector3,
	r_bottom: float,
	r_top: float,
	height: float,
	segments: int = 10,
	face_z: bool = false
) -> void:
	var hy: float = height * 0.5
	for i in range(segments):
		var a0: float = TAU * float(i) / float(segments)
		var a1: float = TAU * float(i + 1) / float(segments)
		var c0: float = cos(a0)
		var s0: float = sin(a0)
		var c1: float = cos(a1)
		var s1: float = sin(a1)

		var b0: Vector3
		var b1: Vector3
		var t0: Vector3
		var t1: Vector3
		var cap_t: Vector3
		var cap_b: Vector3
		if face_z:
			b0 = center + Vector3(c0 * r_bottom, s0 * r_bottom, -hy)
			b1 = center + Vector3(c1 * r_bottom, s1 * r_bottom, -hy)
			t0 = center + Vector3(c0 * r_top, s0 * r_top, hy)
			t1 = center + Vector3(c1 * r_top, s1 * r_top, hy)
			cap_t = center + Vector3(0.0, 0.0, hy)
			cap_b = center + Vector3(0.0, 0.0, -hy)
		else:
			b0 = center + Vector3(c0 * r_bottom, -hy, s0 * r_bottom)
			b1 = center + Vector3(c1 * r_bottom, -hy, s1 * r_bottom)
			t0 = center + Vector3(c0 * r_top, hy, s0 * r_top)
			t1 = center + Vector3(c1 * r_top, hy, s1 * r_top)
			cap_t = center + Vector3(0.0, hy, 0.0)
			cap_b = center + Vector3(0.0, -hy, 0.0)

		_add_quad(st, b0, b1, t1, t0)
		_add_tri(st, cap_t, t0, t1)
		_add_tri(st, cap_b, b1, b0)


static func _add_sphere(
	st: SurfaceTool,
	center: Vector3,
	radius: float,
	rings: int = 8,
	sectors: int = 8
) -> void:
	for r in range(rings):
		var theta0: float = PI * float(r) / float(rings)
		var theta1: float = PI * float(r + 1) / float(rings)
		var y0: float = cos(theta0) * radius
		var y1: float = cos(theta1) * radius
		var rr0: float = sin(theta0) * radius
		var rr1: float = sin(theta1) * radius
		for s in range(sectors):
			var phi0: float = TAU * float(s) / float(sectors)
			var phi1: float = TAU * float(s + 1) / float(sectors)
			var p00: Vector3 = center + Vector3(cos(phi0) * rr0, y0, sin(phi0) * rr0)
			var p10: Vector3 = center + Vector3(cos(phi1) * rr0, y0, sin(phi1) * rr0)
			var p01: Vector3 = center + Vector3(cos(phi0) * rr1, y1, sin(phi0) * rr1)
			var p11: Vector3 = center + Vector3(cos(phi1) * rr1, y1, sin(phi1) * rr1)
			_add_quad(st, p00, p10, p11, p01)


static func _add_gable_end(st: SurfaceTool, base_center: Vector3, width: float, height: float, depth: float) -> void:
	var hw: float = width * 0.5
	var hd: float = depth * 0.5
	var fl: Vector3 = base_center + Vector3(-hw, 0.0, hd)
	var fr: Vector3 = base_center + Vector3(hw, 0.0, hd)
	var ft: Vector3 = base_center + Vector3(0.0, height, hd)
	var bl: Vector3 = base_center + Vector3(-hw, 0.0, -hd)
	var br: Vector3 = base_center + Vector3(hw, 0.0, -hd)
	var bt: Vector3 = base_center + Vector3(0.0, height, -hd)

	_add_tri(st, fl, fr, ft)
	_add_tri(st, br, bl, bt)
	_add_quad(st, bl, fl, ft, bt)
	_add_quad(st, fr, br, bt, ft)


static func _add_gable_roof(
	st: SurfaceTool,
	base_center: Vector3,
	width: float,
	length: float,
	peak_h: float,
	thickness: float
) -> void:
	var hw: float = width * 0.5
	var hl: float = length * 0.5
	var y0: float = base_center.y
	var y1: float = base_center.y + peak_h
	var ty: float = thickness

	var fl_t: Vector3 = Vector3(base_center.x - hw, y0 + ty, base_center.z + hl)
	var bl_t: Vector3 = Vector3(base_center.x - hw, y0 + ty, base_center.z - hl)
	var ft_t: Vector3 = Vector3(base_center.x, y1 + ty, base_center.z + hl)
	var bt_t: Vector3 = Vector3(base_center.x, y1 + ty, base_center.z - hl)
	var fr_t: Vector3 = Vector3(base_center.x + hw, y0 + ty, base_center.z + hl)
	var br_t: Vector3 = Vector3(base_center.x + hw, y0 + ty, base_center.z - hl)

	var fl_b: Vector3 = Vector3(base_center.x - hw, y0, base_center.z + hl)
	var bl_b: Vector3 = Vector3(base_center.x - hw, y0, base_center.z - hl)
	var ft_b: Vector3 = Vector3(base_center.x, y1, base_center.z + hl)
	var bt_b: Vector3 = Vector3(base_center.x, y1, base_center.z - hl)
	var fr_b: Vector3 = Vector3(base_center.x + hw, y0, base_center.z + hl)
	var br_b: Vector3 = Vector3(base_center.x + hw, y0, base_center.z - hl)

	_add_quad(st, bl_t, fl_t, ft_t, bt_t)
	_add_quad(st, ft_t, fr_t, br_t, bt_t)
	_add_quad(st, fl_b, bl_b, bt_b, ft_b)
	_add_quad(st, fr_b, ft_b, bt_b, br_b)
	_add_quad(st, fl_b, ft_b, ft_t, fl_t)
	_add_quad(st, ft_b, fr_b, fr_t, ft_t)
	_add_quad(st, bt_b, bl_b, bl_t, bt_t)
	_add_quad(st, br_b, bt_b, bt_t, br_t)
	_add_quad(st, bl_b, fl_b, fl_t, bl_t)
	_add_quad(st, fr_b, br_b, br_t, fr_t)

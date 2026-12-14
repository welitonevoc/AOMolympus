class_name OlympusBuildingBuilder
extends RefCounted

## Gerador Procedural de Construcoes (Piloto GDScript -> arquitetura 1:1 para porte C++ GDExtension).
## Gera uma unica ArrayMesh multi-surface por (civ, building_kind, age_tier, faction) com cache em memoria.

static var _mesh_cache: Dictionary = {}
static var _material_cache: Dictionary = {}


static func build_greek_zeus_house(age_tier: int = 1, faction: String = "player") -> Node3D:
	var tier: int = clampi(age_tier, 1, 4)
	var cache_key: String = "greek_zeus_house_%d_%s" % [tier, faction]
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

	# 1) Fundacao de pedra calcarea (plinto + degraus de entrada)
	var st_stone: SurfaceTool = _begin_surface()
	_add_box(st_stone, Vector3(0.0, 0.14, 0.0), Vector3(3.30, 0.28, 2.75))
	_add_box(st_stone, Vector3(0.0, 0.07, 1.52), Vector3(1.25, 0.14, 0.36))
	_add_box(st_stone, Vector3(0.0, 0.20, 1.42), Vector3(1.05, 0.12, 0.24))
	# Anexo lateral de pedra a partir da Era 2
	if age_tier >= 2:
		_add_box(st_stone, Vector3(1.92, 0.11, -0.15), Vector3(1.10, 0.22, 1.75))
	_commit_surface(st_stone, mesh, _get_material("stone", faction))

	# 2) Paredes de estuque/marmore grego + colunas doricas + frontoes
	var st_marble: SurfaceTool = _begin_surface()
	var wall_h: float = 1.62 if age_tier == 1 else (1.78 if age_tier == 2 else 1.95)
	var wall_cy: float = 0.28 + wall_h * 0.5
	# Corpo principal
	_add_box(st_marble, Vector3(0.0, wall_cy, -0.18), Vector3(2.85, wall_h, 1.95))
	# Pilastras de canto
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(st_marble, Vector3(sx * 1.40, wall_cy, -0.18 + sz * 0.95), Vector3(0.22, wall_h + 0.06, 0.22))
	# Entablamento (viga superior sob o telhado)
	_add_box(st_marble, Vector3(0.0, 0.28 + wall_h + 0.09, 0.08), Vector3(3.16, 0.18, 2.66))

	# Colunas doricas do portico frontal
	var col_xs: Array[float] = [-1.18, 1.18] if age_tier == 1 else [-1.22, -0.52, 0.52, 1.22]
	var col_h: float = wall_h - 0.14
	for cx in col_xs:
		# Base da coluna
		_add_box(st_marble, Vector3(cx, 0.34, 1.18), Vector3(0.30, 0.12, 0.30))
		# Fuste cilindrico
		_add_cylinder(st_marble, Vector3(cx, 0.40 + col_h * 0.5, 1.18), 0.11, 0.095, col_h, 10)
		# Capitel dorico
		_add_box(st_marble, Vector3(cx, 0.40 + col_h + 0.05, 1.18), Vector3(0.30, 0.10, 0.30))

	# Anexo lateral na Era 2+
	if age_tier >= 2:
		var annex_h: float = wall_h * 0.72
		_add_box(st_marble, Vector3(1.88, 0.22 + annex_h * 0.5, -0.15), Vector3(0.96, annex_h, 1.50))

	# Timpano / frontao triangular frontal e traseiro
	var roof_base_y: float = 0.28 + wall_h + 0.18
	var roof_peak_h: float = 0.88 if age_tier < 3 else 1.02
	_add_gable_end(st_marble, Vector3(0.0, roof_base_y, 1.38), 3.12, roof_peak_h, 0.12)
	_add_gable_end(st_marble, Vector3(0.0, roof_base_y, -1.22), 3.12, roof_peak_h, 0.12)
	_commit_surface(st_marble, mesh, _get_material("marble", faction))

	# 3) Telhado de terracota grega (duas aguas + cumeeira + telhado do anexo)
	var st_roof: SurfaceTool = _begin_surface()
	_add_gable_roof(st_roof, Vector3(0.0, roof_base_y, 0.08), 3.46, 2.94, roof_peak_h, 0.14)
	# Cumeeira
	_add_box(st_roof, Vector3(0.0, roof_base_y + roof_peak_h + 0.05, 0.08), Vector3(0.22, 0.12, 3.00))
	if age_tier >= 2:
		var annex_roof_y: float = 0.22 + wall_h * 0.72 + 0.04
		_add_sloped_roof_right(st_roof, Vector3(1.92, annex_roof_y, -0.15), 1.24, 1.72, 0.34, 0.10)
	_commit_surface(st_roof, mesh, _get_material("terracotta", faction))

	# 4) Madeira escura (porta, moldura da porta, janelas e vigas)
	var st_wood: SurfaceTool = _begin_surface()
	# Porta principal
	_add_box(st_wood, Vector3(0.0, 0.28 + 0.58, 0.81), Vector3(0.68, 1.16, 0.08))
	# Verga e batentes
	_add_box(st_wood, Vector3(0.0, 0.28 + 1.20, 0.83), Vector3(0.86, 0.12, 0.10))
	# Janelas frontais
	for wx in [-0.88, 0.88]:
		_add_box(st_wood, Vector3(wx, 0.28 + 0.92, 0.81), Vector3(0.42, 0.48, 0.08))
	# Janelas laterais
	_add_box(st_wood, Vector3(-1.44, 0.28 + 0.96, -0.18), Vector3(0.08, 0.50, 0.56))
	if age_tier == 1:
		_add_box(st_wood, Vector3(1.44, 0.28 + 0.96, -0.18), Vector3(0.08, 0.50, 0.56))
	_commit_surface(st_wood, mesh, _get_material("wood", faction))

	# 5) Cor de faccao (Azul Real de Zeus / Carmesim inimigo) — faixa/estandarte e toldo
	var st_team: SurfaceTool = _begin_surface()
	# Faixa decorativa sob o frontao
	_add_box(st_team, Vector3(0.0, roof_base_y - 0.08, 1.42), Vector3(2.90, 0.11, 0.06))
	# Estandarte frontal de Zeus na lateral do portico
	_add_box(st_team, Vector3(-1.18, 0.28 + wall_h * 0.62, 1.32), Vector3(0.24, 0.68, 0.04))
	_add_box(st_team, Vector3(1.18, 0.28 + wall_h * 0.62, 1.32), Vector3(0.24, 0.68, 0.04))
	_commit_surface(st_team, mesh, _get_material("team", faction))

	# 6) Detalhes em Bronze/Ouro de Zeus (emblema no frontao + acroterio no topo)
	var st_gold: SurfaceTool = _begin_surface()
	# Escudo/disco solar no centro do frontao
	_add_cylinder(st_gold, Vector3(0.0, roof_base_y + roof_peak_h * 0.42, 1.45), 0.22, 0.22, 0.06, 12, true)
	# Acroterio dourado no pico frontal do telhado (mais elaborado na Era 3+)
	var peak_y: float = roof_base_y + roof_peak_h + 0.16
	_add_box(st_gold, Vector3(0.0, peak_y, 1.48), Vector3(0.18, 0.24, 0.12))
	if age_tier >= 3:
		_add_box(st_gold, Vector3(0.0, peak_y + 0.16, 1.48), Vector3(0.32, 0.08, 0.10))
	_commit_surface(st_gold, mesh, _get_material("gold", faction))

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
	var key: String = "%s_%s" % [kind, faction] if kind == "team" else kind
	if _material_cache.has(key):
		return _material_cache[key] as StandardMaterial3D

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.roughness = 0.85
	mat.metallic = 0.0
	match kind:
		"stone":
			mat.albedo_color = Color(0.64, 0.61, 0.55)
			mat.roughness = 0.92
		"marble":
			mat.albedo_color = Color(0.91, 0.88, 0.81)
			mat.roughness = 0.72
		"terracotta":
			mat.albedo_color = Color(0.71, 0.30, 0.18)
			mat.roughness = 0.82
		"wood":
			mat.albedo_color = Color(0.31, 0.20, 0.12)
			mat.roughness = 0.88
		"team":
			mat.albedo_color = Color(0.12, 0.36, 0.78) if faction == "player" else Color(0.74, 0.16, 0.16)
			mat.roughness = 0.65
		"gold":
			mat.albedo_color = Color(0.86, 0.69, 0.25)
			mat.metallic = 0.78
			mat.roughness = 0.32
	_material_cache[key] = mat
	return mat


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

	# Frente (+Z)
	_add_quad(st, p001, p101, p111, p011)
	# Tras (-Z)
	_add_quad(st, p100, p000, p010, p110)
	# Direita (+X)
	_add_quad(st, p101, p100, p110, p111)
	# Esquerda (-X)
	_add_quad(st, p000, p001, p011, p010)
	# Topo (+Y)
	_add_quad(st, p011, p111, p110, p010)
	# Base (-Y)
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

	# Vertices superiores (aba esquerda, cumeeira, aba direita)
	var fl_t: Vector3 = Vector3(base_center.x - hw, y0 + ty, base_center.z + hl)
	var bl_t: Vector3 = Vector3(base_center.x - hw, y0 + ty, base_center.z - hl)
	var ft_t: Vector3 = Vector3(base_center.x, y1 + ty, base_center.z + hl)
	var bt_t: Vector3 = Vector3(base_center.x, y1 + ty, base_center.z - hl)
	var fr_t: Vector3 = Vector3(base_center.x + hw, y0 + ty, base_center.z + hl)
	var br_t: Vector3 = Vector3(base_center.x + hw, y0 + ty, base_center.z - hl)

	# Vertices inferiores
	var fl_b: Vector3 = Vector3(base_center.x - hw, y0, base_center.z + hl)
	var bl_b: Vector3 = Vector3(base_center.x - hw, y0, base_center.z - hl)
	var ft_b: Vector3 = Vector3(base_center.x, y1, base_center.z + hl)
	var bt_b: Vector3 = Vector3(base_center.x, y1, base_center.z - hl)
	var fr_b: Vector3 = Vector3(base_center.x + hw, y0, base_center.z + hl)
	var br_b: Vector3 = Vector3(base_center.x + hw, y0, base_center.z - hl)

	# Superficies externas do telhado
	_add_quad(st, bl_t, fl_t, ft_t, bt_t)
	_add_quad(st, ft_t, fr_t, br_t, bt_t)
	# Superficies inferiores
	_add_quad(st, fl_b, bl_b, bt_b, ft_b)
	_add_quad(st, fr_b, ft_b, bt_b, br_b)
	# Bordas frontais e traseiras
	_add_quad(st, fl_b, ft_b, ft_t, fl_t)
	_add_quad(st, ft_b, fr_b, fr_t, ft_t)
	_add_quad(st, bt_b, bl_b, bl_t, bt_t)
	_add_quad(st, br_b, bt_b, bt_t, br_t)
	# Beirais laterais
	_add_quad(st, bl_b, fl_b, fl_t, bl_t)
	_add_quad(st, fr_b, br_b, br_t, fr_t)


static func _add_sloped_roof_right(
	st: SurfaceTool,
	base_center: Vector3,
	width: float,
	length: float,
	drop_h: float,
	thickness: float
) -> void:
	var hw: float = width * 0.5
	var hl: float = length * 0.5
	var y_high: float = base_center.y + drop_h
	var y_low: float = base_center.y

	var fl_t: Vector3 = Vector3(base_center.x - hw, y_high + thickness, base_center.z + hl)
	var bl_t: Vector3 = Vector3(base_center.x - hw, y_high + thickness, base_center.z - hl)
	var fr_t: Vector3 = Vector3(base_center.x + hw, y_low + thickness, base_center.z + hl)
	var br_t: Vector3 = Vector3(base_center.x + hw, y_low + thickness, base_center.z - hl)

	var fl_b: Vector3 = Vector3(base_center.x - hw, y_high, base_center.z + hl)
	var bl_b: Vector3 = Vector3(base_center.x - hw, y_high, base_center.z - hl)
	var fr_b: Vector3 = Vector3(base_center.x + hw, y_low, base_center.z + hl)
	var br_b: Vector3 = Vector3(base_center.x + hw, y_low, base_center.z - hl)

	_add_quad(st, fl_t, fr_t, br_t, bl_t)
	_add_quad(st, bl_b, br_b, fr_b, fl_b)
	_add_quad(st, fl_b, fr_b, fr_t, fl_t)
	_add_quad(st, br_b, bl_b, bl_t, br_t)
	_add_quad(st, fr_b, br_b, br_t, fr_t)

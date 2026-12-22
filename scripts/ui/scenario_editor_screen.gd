class_name ScenarioEditorScreen
extends Control
## Editor de Cenários do Age of Mythology: Olympus (Fase 1).
## Layout fiel ao extraido/data2/uieditormenu.xmb (data/aom_official/editor_menu.json):
## - EditorMenu (topo), ToolBar, Viewport 3D via AomScxLoader, Painel de Pincel (esq),
##   Paleta (centro-baixo) e AGameMinimap (dir).

signal closed()

const AomScxLoader = preload("res://scripts/world/aom_scx_loader.gd")
const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")
const DEFAULT_SCX: String = "res://data/menu/~aom_pgs_atlantis.scx"

var _status_lbl: Label
var _brush_title_lbl: Label
var _palette_info_lbl: Label
var _viewport_world: Node3D
var _active_tool: String = "Terreno"
var _scenario_data: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_load_scenario(DEFAULT_SCX)


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.10, 0.11, 0.14, 1.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Viewport 3D central
	var vp_container := SubViewportContainer.new()
	vp_container.name = "EditorViewportContainer"
	vp_container.anchor_left = 0.0
	vp_container.anchor_top = 0.0
	vp_container.anchor_right = 1.0
	vp_container.anchor_bottom = 1.0
	vp_container.offset_top = 64.0
	vp_container.offset_bottom = -168.0
	vp_container.stretch = true
	add_child(vp_container)

	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp_container.add_child(vp)

	_viewport_world = Node3D.new()
	vp.add_child(_viewport_world)

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.34, 0.58)
	sky_mat.sky_horizon_color = Color(0.58, 0.72, 0.86)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	var we := WorldEnvironment.new()
	we.environment = env
	_viewport_world.add_child(we)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	_viewport_world.add_child(light)

	# Barra superior (EditorMenu)
	var menu_bar := PanelContainer.new()
	menu_bar.anchor_left = 0.0
	menu_bar.anchor_top = 0.0
	menu_bar.anchor_right = 1.0
	menu_bar.anchor_bottom = 0.0
	menu_bar.offset_bottom = 30.0
	add_child(menu_bar)

	var menu_hbox := HBoxContainer.new()
	menu_hbox.add_theme_constant_override("separation", 6)
	menu_bar.add_child(menu_hbox)

	for m_name: String in ["Arquivo", "Editar", "Objetos", "Terreno", "Cenário", "Triggers", "Cinemática", "Câmera", "Ajuda"]:
		var mb := Button.new()
		mb.text = m_name
		mb.flat = true
		mb.add_theme_font_size_override("font_size", 12)
		mb.pressed.connect(func() -> void: _set_status("Menu: %s (em breve)" % m_name))
		menu_hbox.add_child(mb)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_hbox.add_child(spacer)

	var close_btn := Button.new()
	close_btn.text = "SAIR DO EDITOR"
	close_btn.add_theme_font_size_override("font_size", 12)
	close_btn.pressed.connect(func() -> void: closed.emit())
	menu_hbox.add_child(close_btn)

	# ToolBar (FileFunctions, EditFunctions, CopyPaste, BrushandElevation, Tools, UnitFunctions, Lighting, Triggers)
	var tool_bar := PanelContainer.new()
	tool_bar.anchor_left = 0.0
	tool_bar.anchor_top = 0.0
	tool_bar.anchor_right = 1.0
	tool_bar.anchor_bottom = 0.0
	tool_bar.offset_top = 30.0
	tool_bar.offset_bottom = 64.0
	add_child(tool_bar)

	var tool_hbox := HBoxContainer.new()
	tool_hbox.add_theme_constant_override("separation", 4)
	tool_bar.add_child(tool_hbox)

	var tools: Array[String] = ["Terreno", "Elevação", "Objeto", "Deletar", "Água", "Montanha", "Cânion", "Penhasco", "Floresta"]
	for t_name: String in tools:
		var tb := Button.new()
		tb.text = t_name
		tb.add_theme_font_size_override("font_size", 11)
		tb.pressed.connect(func() -> void: _select_tool(t_name))
		tool_hbox.add_child(tb)

	# Faixa inferior (Painel de pincel + Paleta + AGameMinimap)
	var bottom_panel := PanelContainer.new()
	bottom_panel.anchor_left = 0.0
	bottom_panel.anchor_top = 1.0
	bottom_panel.anchor_right = 1.0
	bottom_panel.anchor_bottom = 1.0
	bottom_panel.offset_top = -168.0
	bottom_panel.offset_bottom = 0.0
	add_child(bottom_panel)

	var bottom_hbox := HBoxContainer.new()
	bottom_hbox.add_theme_constant_override("separation", 10)
	bottom_panel.add_child(bottom_hbox)

	# Esquerda: BrushFunctions (equivalente a 0..254)
	var brush_box := VBoxContainer.new()
	brush_box.custom_minimum_size = Vector2(240.0, 0.0)
	bottom_hbox.add_child(brush_box)
	_brush_title_lbl = Label.new()
	_brush_title_lbl.text = "Pincel: Terreno"
	_brush_title_lbl.add_theme_font_size_override("font_size", 14)
	brush_box.add_child(_brush_title_lbl)
	var size_lbl := Label.new()
	size_lbl.text = "Tamanho do pincel"
	size_lbl.add_theme_font_size_override("font_size", 12)
	brush_box.add_child(size_lbl)
	var size_slider := HSlider.new()
	size_slider.min_value = 1.0
	size_slider.max_value = 20.0
	size_slider.value = 4.0
	brush_box.add_child(size_slider)

	# Centro: ToolPalette (equivalente a 256..800)
	var palette_box := VBoxContainer.new()
	palette_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(palette_box)
	_palette_info_lbl = Label.new()
	_palette_info_lbl.text = "Paleta: selecione uma ferramenta na barra superior."
	_palette_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	palette_box.add_child(_palette_info_lbl)
	_status_lbl = Label.new()
	_status_lbl.text = "Editor pronto (Fase 1)."
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", Color(0.92, 0.85, 0.62, 0.95))
	palette_box.add_child(_status_lbl)

	# Direita: AGameMinimap (equivalente a 813..1003)
	var minimap_box := PanelContainer.new()
	minimap_box.custom_minimum_size = Vector2(180.0, 0.0)
	bottom_hbox.add_child(minimap_box)
	var mm_lbl := Label.new()
	mm_lbl.text = "Minimapa\n(AGameMinimap)"
	mm_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mm_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	minimap_box.add_child(mm_lbl)


func _select_tool(tool_name: String) -> void:
	_active_tool = tool_name
	_brush_title_lbl.text = "Pincel: %s" % tool_name
	_palette_info_lbl.text = "Ferramenta ativa: %s (edição interativa na Fase 2/3)." % tool_name
	_set_status("Ferramenta selecionada: %s" % tool_name)


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg


func _load_scenario(scx_path: String) -> void:
	if not FileAccess.file_exists(scx_path):
		_set_status("Cenário não encontrado: %s" % scx_path)
		return
	_scenario_data = AomScxLoader.load_scenario(scx_path)
	if _scenario_data.is_empty():
		_set_status("Falha ao ler cenário: %s" % scx_path)
		return
	var terrain: Dictionary = _scenario_data.get("terrain", {})
	var width: int = int(terrain.get("width", 0))
	var height: int = int(terrain.get("height", 0))
	var cell_size: float = float(terrain.get("cell_size", 2.0))
	var elevations: Array = terrain.get("elevations", [])
	var obj_count: int = int(_scenario_data.get("object_count", 0))

	if width > 0 and height > 0 and elevations.size() == (width + 1) * (height + 1):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row: int in range(height):
			for col: int in range(width):
				var i_a: int = row * (width + 1) + col
				var i_b: int = i_a + 1
				var i_c: int = i_a + width + 1
				var i_d: int = i_c + 1
				var pts: Array[Vector3] = [
					Vector3(float(col) * cell_size, float(elevations[i_a]), float(row) * cell_size),
					Vector3(float(col) * cell_size, float(elevations[i_c]), float(row + 1) * cell_size),
					Vector3(float(col + 1) * cell_size, float(elevations[i_b]), float(row) * cell_size),
					Vector3(float(col + 1) * cell_size, float(elevations[i_b]), float(row) * cell_size),
					Vector3(float(col) * cell_size, float(elevations[i_c]), float(row + 1) * cell_size),
					Vector3(float(col + 1) * cell_size, float(elevations[i_d]), float(row + 1) * cell_size),
				]
				for p: Vector3 in pts:
					st.set_uv(Vector2(p.x * 0.05, p.z * 0.05))
					st.add_vertex(p)
		st.generate_normals()
		var mesh: ArrayMesh = st.commit()
		var mat: Material
		if AomTerrain.has_biome_textures("nordic_tundra"):
			mat = AomTerrain.make_splat_material("nordic_tundra", 1337)
		else:
			var std := StandardMaterial3D.new()
			std.albedo_color = Color(0.35, 0.48, 0.32)
			std.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat = std
		mesh.surface_set_material(0, mat)
		var mi := MeshInstance3D.new()
		mi.name = "EditorTerrain"
		mi.mesh = mesh
		_viewport_world.add_child(mi)

	var cam := Camera3D.new()
	var cuts: Array = _scenario_data.get("camera_cuts", [])
	if not cuts.is_empty():
		var cut: Array = cuts[0]
		if cut.size() >= 4:
			var p: Array = cut[0]
			var x: Array = cut[3]
			var y: Array = cut[2]
			var z: Array = cut[1]
			cam.transform = Transform3D(Basis(-Vector3(x[0], x[1], x[2]), Vector3(y[0], y[1], y[2]), -Vector3(z[0], z[1], z[2])), Vector3(p[0], p[1], p[2]))
	else:
		cam.position = Vector3(float(width) * cell_size * 0.5, 45.0, float(height) * cell_size * 1.1)
		cam.look_at(Vector3(float(width) * cell_size * 0.5, 0.0, float(height) * cell_size * 0.5))
	cam.current = true
	_viewport_world.add_child(cam)

	_set_status("Carregado: %s (%dx%d, %d objetos)" % [scx_path.get_file(), width, height, obj_count])

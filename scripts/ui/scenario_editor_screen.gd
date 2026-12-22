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
var _vp_container: SubViewportContainer
var _camera: Camera3D
var _terrain_mesh_inst: MeshInstance3D
var _objects_root: Node3D
var _minimap_rect: TextureRect
var _active_tool: String = "Terreno"
var _brush_size: float = 4.0
var _paint_color: Color = Color(0.32, 0.50, 0.24)
var _paint_label: String = "Grama"
var _selected_object_type: String = "Rock Granite Big"
var _scenario_data: Dictionary = {}
var _map_width: int = 0
var _map_height: int = 0
var _cell_size: float = 2.0
var _elevations: PackedFloat32Array = PackedFloat32Array()
var _vertex_colors: PackedColorArray = PackedColorArray()
var _touch_points: Dictionary = {}
var _last_pinch_dist: float = 0.0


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
	_vp_container = SubViewportContainer.new()
	_vp_container.name = "EditorViewportContainer"
	_vp_container.anchor_left = 0.0
	_vp_container.anchor_top = 0.0
	_vp_container.anchor_right = 1.0
	_vp_container.anchor_bottom = 1.0
	_vp_container.offset_top = 64.0
	_vp_container.offset_bottom = -168.0
	_vp_container.stretch = true
	_vp_container.gui_input.connect(_on_viewport_gui_input)
	add_child(_vp_container)

	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp_container.add_child(vp)

	_viewport_world = Node3D.new()
	vp.add_child(_viewport_world)
	_objects_root = Node3D.new()
	_objects_root.name = "EditorObjects"
	_viewport_world.add_child(_objects_root)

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
		var captured: String = m_name
		mb.pressed.connect(func() -> void: _on_editor_menu_clicked(captured))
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

	var playtest_btn := Button.new()
	playtest_btn.text = "PLAYTEST"
	playtest_btn.add_theme_font_size_override("font_size", 11)
	playtest_btn.pressed.connect(_on_playtest_pressed)
	tool_hbox.add_child(playtest_btn)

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
	size_slider.value = _brush_size
	size_slider.value_changed.connect(func(v: float) -> void: _brush_size = v)
	brush_box.add_child(size_slider)

	# Centro: ToolPalette (equivalente a 256..800)
	var palette_box := VBoxContainer.new()
	palette_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(palette_box)
	_palette_info_lbl = Label.new()
	_palette_info_lbl.text = "Paleta: selecione uma ferramenta na barra superior."
	_palette_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	palette_box.add_child(_palette_info_lbl)
	var swatch_hbox := HBoxContainer.new()
	swatch_hbox.add_theme_constant_override("separation", 6)
	palette_box.add_child(swatch_hbox)
	var swatches: Array[Dictionary] = [
		{"nome": "Grama", "cor": Color(0.32, 0.50, 0.24)},
		{"nome": "Terra", "cor": Color(0.48, 0.36, 0.24)},
		{"nome": "Areia", "cor": Color(0.76, 0.66, 0.42)},
		{"nome": "Neve", "cor": Color(0.86, 0.90, 0.94)},
		{"nome": "Pedra", "cor": Color(0.48, 0.50, 0.52)},
	]
	for sw: Dictionary in swatches:
		var sb := Button.new()
		sb.text = String(sw["nome"])
		sb.add_theme_font_size_override("font_size", 11)
		var sn: String = String(sw["nome"])
		var sc: Color = sw["cor"] as Color
		sb.pressed.connect(func() -> void:
			_paint_label = sn
			_paint_color = sc
			_select_tool("Terreno")
			_set_status("Pincel de terreno: %s" % sn)
		)
		swatch_hbox.add_child(sb)
	var obj_opt := OptionButton.new()
	obj_opt.name = "ObjectSelector"
	var obj_types: Array[String] = ["Rock Granite Big", "Iceberg", "Tundra Tree", "Swordsman", "Archer Atlantean", "Flying Medic", "Guild", "Settlement Level 1"]
	for ot: String in obj_types:
		obj_opt.add_item(ot)
	obj_opt.item_selected.connect(func(idx: int) -> void:
		_selected_object_type = obj_types[idx]
		_select_tool("Objeto")
		_set_status("Objeto selecionado: %s" % _selected_object_type)
	)
	swatch_hbox.add_child(obj_opt)
	_status_lbl = Label.new()
	_status_lbl.text = "Editor pronto (Fase 1)."
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", Color(0.92, 0.85, 0.62, 0.95))
	palette_box.add_child(_status_lbl)

	# Direita: AGameMinimap (equivalente a 813..1003)
	var minimap_box := PanelContainer.new()
	minimap_box.custom_minimum_size = Vector2(168.0, 0.0)
	bottom_hbox.add_child(minimap_box)
	_minimap_rect = TextureRect.new()
	_minimap_rect.name = "AGameMinimapTexture"
	_minimap_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_minimap_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_minimap_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_minimap_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	minimap_box.add_child(_minimap_rect)


func _select_tool(tool_name: String) -> void:
	_active_tool = tool_name
	_brush_title_lbl.text = "Pincel: %s" % tool_name
	_palette_info_lbl.text = "Ferramenta ativa: %s | Toque/clique no terreno para aplicar." % tool_name
	_set_status("Ferramenta selecionada: %s" % tool_name)


func _on_viewport_gui_input(event: InputEvent) -> void:
	if _camera == null:
		return
	# Controles touch (Android): 2 dedos = pinch zoom + pan
	if event is InputEventScreenTouch:
		var st_ev: InputEventScreenTouch = event as InputEventScreenTouch
		if st_ev.pressed:
			_touch_points[st_ev.index] = st_ev.position
			if _touch_points.size() == 2:
				var pts: Array = _touch_points.values()
				_last_pinch_dist = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
		else:
			_touch_points.erase(st_ev.index)
			if _touch_points.size() < 2:
				_last_pinch_dist = 0.0
		return
	if event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_touch_points[sd.index] = sd.position
		if _touch_points.size() >= 2:
			var pts: Array = _touch_points.values()
			var dist: float = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if _last_pinch_dist > 0.0:
				var delta_d: float = dist - _last_pinch_dist
				_camera.position += -_camera.global_transform.basis.z * (delta_d * 0.12)
			_last_pinch_dist = dist
			var right: Vector3 = _camera.global_transform.basis.x
			var fwd: Vector3 = Vector3(_camera.global_transform.basis.z.x, 0.0, _camera.global_transform.basis.z.z).normalized()
			_camera.position += (-right * sd.relative.x + fwd * sd.relative.y) * 0.08
		return
	# Controles de câmera: scroll = zoom, arraste com botão do meio = pan
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_camera.position += -_camera.global_transform.basis.z * 4.0
			return
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_camera.position += _camera.global_transform.basis.z * 4.0
			return
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
			var ray_orig: Vector3 = _camera.project_ray_origin(mb.position)
			var ray_dir: Vector3 = _camera.project_ray_normal(mb.position)
			var hit_var: Variant = Plane(Vector3.UP, 0.0).intersects_ray(ray_orig, ray_dir)
			if hit_var != null:
				_apply_brush_at(hit_var as Vector3, mb.button_index == MOUSE_BUTTON_RIGHT)
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			var right: Vector3 = _camera.global_transform.basis.x
			var fwd: Vector3 = Vector3(_camera.global_transform.basis.z.x, 0.0, _camera.global_transform.basis.z.z).normalized()
			_camera.position += (-right * mm.relative.x + fwd * mm.relative.y) * 0.12


func _apply_brush_at(world_pos: Vector3, secondary: bool) -> void:
	var gx: int = int(round(world_pos.x / maxf(0.1, _cell_size)))
	var gz: int = int(round(world_pos.z / maxf(0.1, _cell_size)))
	match _active_tool:
		"Elevação":
			_sculpt_elevation(world_pos, -1.0 if secondary else 1.0)
			_set_status("Elevação aplicada em (%d, %d) raio %.0f" % [gx, gz, _brush_size])
		"Objeto":
			var model: Node3D = _instantiate_editor_object(_selected_object_type)
			if model != null:
				model.position = world_pos
				_objects_root.add_child(model)
				_set_status("Objeto '%s' adicionado em (%.1f, %.1f)" % [_selected_object_type, world_pos.x, world_pos.z])
		"Deletar":
			var removed: int = 0
			for child: Node in _objects_root.get_children():
				if child is Node3D:
					var n3: Node3D = child as Node3D
					if n3.position.distance_to(world_pos) <= maxf(2.0, _brush_size * _cell_size):
						n3.queue_free()
						removed += 1
			_set_status("Removidos %d objeto(s) perto de (%d, %d)" % [removed, gx, gz])
		"Montanha":
			_sculpt_elevation(world_pos, 3.0)
			_set_status("Montanha criada em (%d, %d) raio %.0f" % [gx, gz, _brush_size])
		"Cânion":
			_sculpt_elevation(world_pos, -3.0)
			_set_status("Cânion escavado em (%d, %d) raio %.0f" % [gx, gz, _brush_size])
		"Penhasco":
			_flatten_plateau(world_pos, 4.5)
			_set_status("Penhasco/platô nivelado em (%d, %d)" % [gx, gz])
		"Água":
			_sculpt_elevation(world_pos, -2.5)
			_ensure_editor_water()
			_set_status("Água escavada em (%d, %d)" % [gx, gz])
		"Terreno":
			_paint_terrain(world_pos, _paint_color)
			_set_status("Pintado '%s' em (%d, %d) raio %.0f" % [_paint_label, gx, gz, _brush_size])
		"Floresta":
			_place_forest_cluster(world_pos)
			_set_status("Floresta adicionada em (%d, %d) raio %.0f" % [gx, gz, _brush_size])
		_:
			_set_status("%s em célula (%d, %d) raio %.0f" % [_active_tool, gx, gz, _brush_size])


func _flatten_plateau(world_pos: Vector3, target_h: float) -> void:
	if _map_width <= 0 or _map_height <= 0 or _elevations.is_empty():
		return
	var r_world: float = _brush_size * _cell_size
	var changed: bool = false
	for row: int in range(_map_height + 1):
		for col: int in range(_map_width + 1):
			var vx: float = float(col) * _cell_size
			var vz: float = float(row) * _cell_size
			if Vector2(vx - world_pos.x, vz - world_pos.z).length() <= r_world:
				_elevations[row * (_map_width + 1) + col] = target_h
				changed = true
	if changed:
		_rebuild_terrain_mesh()


func _ensure_editor_water() -> void:
	if _viewport_world.get_node_or_null("EditorWater") != null:
		return
	var wm := PlaneMesh.new()
	wm.size = Vector2(float(_map_width) * _cell_size * 2.0, float(_map_height) * _cell_size * 2.0)
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.06, 0.30, 0.56, 0.85)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var wi := MeshInstance3D.new()
	wi.name = "EditorWater"
	wi.mesh = wm
	wi.material_override = wmat
	wi.position = Vector3(float(_map_width) * _cell_size * 0.5, -0.4, float(_map_height) * _cell_size * 0.5)
	_viewport_world.add_child(wi)


func _place_forest_cluster(world_pos: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var count: int = clampi(int(_brush_size), 2, 10)
	for _i: int in range(count):
		var angle: float = rng.randf_range(0.0, TAU)
		var dist: float = rng.randf_range(0.5, _brush_size * _cell_size * 0.8)
		var px: float = world_pos.x + cos(angle) * dist
		var pz: float = world_pos.z + sin(angle) * dist
		var tree: Node3D = ModelLibrary.get_nature_flora_mesh("tree", "nordic_tundra")
		if tree != null:
			tree.position = Vector3(px, world_pos.y, pz)
			_objects_root.add_child(tree)


func _paint_terrain(world_pos: Vector3, col: Color) -> void:
	if _map_width <= 0 or _map_height <= 0 or _vertex_colors.is_empty():
		return
	var r_world: float = _brush_size * _cell_size
	var changed: bool = false
	for row: int in range(_map_height + 1):
		for col_i: int in range(_map_width + 1):
			var vx: float = float(col_i) * _cell_size
			var vz: float = float(row) * _cell_size
			var d: float = Vector2(vx - world_pos.x, vz - world_pos.z).length()
			if d <= r_world:
				var falloff: float = clampf(1.0 - (d / maxf(0.1, r_world)), 0.0, 1.0)
				var idx: int = row * (_map_width + 1) + col_i
				_vertex_colors[idx] = _vertex_colors[idx].lerp(col, falloff)
				changed = true
	if changed:
		_rebuild_terrain_mesh()


func _sculpt_elevation(world_pos: Vector3, direction: float) -> void:
	if _map_width <= 0 or _map_height <= 0 or _elevations.is_empty():
		return
	var r_world: float = _brush_size * _cell_size
	var changed: bool = false
	for row: int in range(_map_height + 1):
		for col: int in range(_map_width + 1):
			var vx: float = float(col) * _cell_size
			var vz: float = float(row) * _cell_size
			var d: float = Vector2(vx - world_pos.x, vz - world_pos.z).length()
			if d <= r_world:
				var falloff: float = 1.0 - (d / maxf(0.1, r_world))
				var idx: int = row * (_map_width + 1) + col
				_elevations[idx] += direction * falloff * 0.85
				changed = true
	if changed:
		_rebuild_terrain_mesh()


func _set_status(msg: String) -> void:
	if _status_lbl != null:
		_status_lbl.text = msg


func _on_editor_menu_clicked(menu_name: String) -> void:
	match menu_name:
		"Arquivo":
			_save_editor_scenario()
		"Editar":
			_show_forbidden_proto_dialog()
		"Terreno":
			_select_tool("Terreno")
		"Cenário":
			_show_scenario_summary_dialog()
		"Objetos":
			_show_player_data_dialog()
		"Triggers":
			_show_diplomacy_dialog()
		"Cinemática":
			_load_editor_autosave()
		"Câmera":
			_show_screenshot_dialog()
		"Ajuda":
			_show_object_info_dialog()
		_:
			_set_status("Menu: %s" % menu_name)


func _load_editor_autosave() -> void:
	var save_path: String = "user://editor_autosave.json"
	if not FileAccess.file_exists(save_path):
		_set_status("Nenhum salvamento encontrado em %s" % save_path)
		return
	var f := FileAccess.open(save_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed as Dictionary
	var raw_elev: Variant = d.get("elevations", [])
	if raw_elev is Array and (raw_elev as Array).size() == _elevations.size():
		for i: int in range(_elevations.size()):
			_elevations[i] = float((raw_elev as Array)[i])
		_rebuild_terrain_mesh()
		_set_status("Autosave carregado de %s" % save_path)


func _show_forbidden_proto_dialog() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Protounidades Proibidas (ForbiddenProtoDlg)"
	dlg.dialog_text = "Jogador 1–12: nenhuma protounidade bloqueada.\nSelecione e marque unidades no cenário para proibir."
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _show_object_info_dialog() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Info do Objeto (ObjectInfoDlg)"
	var total_objs: int = _objects_root.get_child_count() if _objects_root != null else 0
	dlg.dialog_text = "Tipo selecionado: %s\nObjetos ativos na cena: %d\nFerramenta: %s (raio %.0f)" % [
		_selected_object_type, total_objs, _active_tool, _brush_size
	]
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _show_screenshot_dialog() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Captura de Tela (ScreenshotDialog)"
	var img: Image = get_viewport().get_texture().get_image()
	var out_path: String = "user://editor_screenshot.png"
	if img != null:
		img.save_png(out_path)
		dlg.dialog_text = "Captura salva em: %s" % out_path
	else:
		dlg.dialog_text = "Não foi possível capturar o viewport atual."
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _save_editor_scenario() -> String:
	var save_path: String = "user://editor_autosave.json"
	var elev_arr: Array[float] = []
	for e: float in _elevations:
		elev_arr.append(e)
	var placed: Array[Dictionary] = []
	if _objects_root != null:
		for child: Node in _objects_root.get_children():
			if child is Node3D:
				var n3: Node3D = child as Node3D
				placed.append({"pos": [n3.position.x, n3.position.y, n3.position.z], "name": n3.name})
	var payload: Dictionary = {
		"source": String(_scenario_data.get("source", DEFAULT_SCX)),
		"width": _map_width,
		"height": _map_height,
		"cell_size": _cell_size,
		"elevations": elev_arr,
		"placed_objects": placed,
	}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		_set_status("Erro ao salvar em %s" % save_path)
		return ""
	f.store_string(JSON.stringify(payload))
	_set_status("Salvo: %s (%d vértices, %d objetos)" % [save_path, elev_arr.size(), placed.size()])
	return save_path


func _on_playtest_pressed() -> void:
	_save_editor_scenario()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _show_scenario_summary_dialog() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Resumo do Cenário (ScenarioSummaryDialog)"
	var obj_count: int = int(_scenario_data.get("object_count", 0))
	var custom_count: int = _objects_root.get_child_count() if _objects_root != null else 0
	dlg.dialog_text = "Dimensão: %dx%d (célula %.1f)\nObjetos originais: %d\nObjetos adicionados: %d\nFerramenta ativa: %s" % [
		_map_width, _map_height, _cell_size, obj_count, custom_count, _active_tool
	]
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _show_player_data_dialog() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Dados dos Jogadores (PlayerDataDialog)"
	var lines: PackedStringArray = PackedStringArray()
	for i: int in range(1, 13):
		lines.append("Jogador %d — Civilização: Padrão | Time: %d" % [i, 1 if i <= 6 else 2])
	dlg.dialog_text = "\n".join(lines)
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _show_diplomacy_dialog() -> void:
	var dlg := AcceptDialog.new()
	dlg.title = "Diplomacia (PlayerDiplomacyDialog)"
	dlg.dialog_text = "Time 1 (Jogadores 1–6): Aliados\nTime 2 (Jogadores 7–12): Aliados\nTime 1 vs Time 2: Inimigos"
	dlg.confirmed.connect(func() -> void: dlg.queue_free())
	dlg.close_requested.connect(func() -> void: dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _load_scenario(scx_path: String) -> void:
	if not FileAccess.file_exists(scx_path):
		_set_status("Cenário não encontrado: %s" % scx_path)
		return
	_scenario_data = AomScxLoader.load_scenario(scx_path)
	if _scenario_data.is_empty():
		_set_status("Falha ao ler cenário: %s" % scx_path)
		return
	var terrain: Dictionary = _scenario_data.get("terrain", {})
	_map_width = int(terrain.get("width", 0))
	_map_height = int(terrain.get("height", 0))
	_cell_size = float(terrain.get("cell_size", 2.0))
	var raw_elev: Array = terrain.get("elevations", [])
	_elevations = PackedFloat32Array()
	_vertex_colors = PackedColorArray()
	for e: Variant in raw_elev:
		_elevations.append(float(e))
		_vertex_colors.append(Color(1.0, 1.0, 1.0))
	var obj_count: int = int(_scenario_data.get("object_count", 0))

	if _map_width > 0 and _map_height > 0 and _elevations.size() == (_map_width + 1) * (_map_height + 1):
		_rebuild_terrain_mesh()
	_spawn_scenario_objects()

	_camera = Camera3D.new()
	var cuts: Array = _scenario_data.get("camera_cuts", [])
	if not cuts.is_empty():
		var cut: Array = cuts[0]
		if cut.size() >= 4:
			var p: Array = cut[0]
			var x: Array = cut[3]
			var y: Array = cut[2]
			var z: Array = cut[1]
			_camera.transform = Transform3D(Basis(-Vector3(x[0], x[1], x[2]), Vector3(y[0], y[1], y[2]), -Vector3(z[0], z[1], z[2])), Vector3(p[0], p[1], p[2]))
	else:
		_camera.position = Vector3(float(_map_width) * _cell_size * 0.5, 45.0, float(_map_height) * _cell_size * 1.1)
		_camera.look_at(Vector3(float(_map_width) * _cell_size * 0.5, 0.0, float(_map_height) * _cell_size * 0.5))
	_camera.current = true
	_viewport_world.add_child(_camera)

	_set_status("Carregado: %s (%dx%d, %d objetos)" % [scx_path.get_file(), _map_width, _map_height, obj_count])


func _instantiate_editor_object(kind: String) -> Node3D:
	if kind == "Tundra Tree":
		return ModelLibrary.get_nature_flora_mesh("tree", "nordic_tundra")
	var paths: Dictionary = {
		"Swordsman": "res://models/civilizations/atlantean/swordsman/swordsman_base.glb",
		"Archer Atlantean": "res://models/civilizations/atlantean/archer_atlantean/archer_atlantean_base.glb",
		"Flying Medic": "res://models/civilizations/atlantean/flying_medic/flying_medic_base.glb",
		"Guild": "res://models/civilizations/atlantean/cidade/guild/guild_base.glb",
		"Settlement Level 1": "res://models/civilizations/egyptian/cidade/settlement_level_1/settlement_level_1_base.glb",
		"Rock Granite Big": "res://models/civilizations/norse/rock_snow/rock_snow_base.glb",
		"Rock Granite Sprite": "res://models/civilizations/norse/rock_snow/rock_snow_base.glb",
		"Iceberg": "res://models/civilizations/norse/ice_block/ice_block_base.glb",
	}
	if not paths.has(kind):
		return null
	var p: String = String(paths[kind])
	if not ResourceLoader.exists(p):
		return null
	var sc: PackedScene = load(p) as PackedScene
	return sc.instantiate() as Node3D if sc != null else null


func _spawn_scenario_objects() -> void:
	var objects: Array = _scenario_data.get("objects", [])
	if objects.is_empty() or _objects_root == null:
		return
	var paths: Dictionary = {
		"Swordsman": "res://models/civilizations/atlantean/swordsman/swordsman_base.glb",
		"Archer Atlantean": "res://models/civilizations/atlantean/archer_atlantean/archer_atlantean_base.glb",
		"Flying Medic": "res://models/civilizations/atlantean/flying_medic/flying_medic_base.glb",
		"Guild": "res://models/civilizations/atlantean/cidade/guild/guild_base.glb",
		"Settlement Level 1": "res://models/civilizations/egyptian/cidade/settlement_level_1/settlement_level_1_base.glb",
		"Rock Granite Big": "res://models/civilizations/norse/rock_snow/rock_snow_base.glb",
		"Rock Granite Sprite": "res://models/civilizations/norse/rock_snow/rock_snow_base.glb",
		"Iceberg": "res://models/civilizations/norse/ice_block/ice_block_base.glb",
	}
	var cache: Dictionary = {}
	for entry: Variant in objects:
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry as Dictionary
		var kind: String = String(d.get("type", ""))
		var model: Node3D
		if kind == "Tundra Tree":
			model = ModelLibrary.get_nature_flora_mesh("tree", "nordic_tundra")
		elif paths.has(kind):
			var p: String = String(paths[kind])
			if not cache.has(p):
				cache[p] = load(p) if ResourceLoader.exists(p) else null
			var sc: PackedScene = cache[p] as PackedScene
			if sc != null:
				model = sc.instantiate() as Node3D
		if model == null:
			continue
		var pos: Array = d.get("position", [])
		if pos.size() < 3:
			model.queue_free()
			continue
		model.position = Vector3(float(pos[0]), float(pos[1]), float(pos[2]))
		var rot: Array = d.get("rotation", [])
		var scl: Array = d.get("scale", [])
		if rot.size() == 9 and scl.size() == 3:
			model.basis = Basis(
				Vector3(float(rot[0]), float(rot[1]), float(rot[2])),
				Vector3(float(rot[3]), float(rot[4]), float(rot[5])),
				Vector3(float(rot[6]), float(rot[7]), float(rot[8]))
			).scaled(Vector3(float(scl[0]), float(scl[1]), float(scl[2])))
		_objects_root.add_child(model)


func _rebuild_terrain_mesh() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row: int in range(_map_height):
		for col: int in range(_map_width):
			var i_a: int = row * (_map_width + 1) + col
			var i_b: int = i_a + 1
			var i_c: int = i_a + _map_width + 1
			var i_d: int = i_c + 1
			var i_list: Array[int] = [i_a, i_c, i_b, i_b, i_c, i_d]
			var pts: Array[Vector3] = [
				Vector3(float(col) * _cell_size, _elevations[i_a], float(row) * _cell_size),
				Vector3(float(col) * _cell_size, _elevations[i_c], float(row + 1) * _cell_size),
				Vector3(float(col + 1) * _cell_size, _elevations[i_b], float(row) * _cell_size),
				Vector3(float(col + 1) * _cell_size, _elevations[i_b], float(row) * _cell_size),
				Vector3(float(col) * _cell_size, _elevations[i_c], float(row + 1) * _cell_size),
				Vector3(float(col + 1) * _cell_size, _elevations[i_d], float(row + 1) * _cell_size),
			]
			for pi: int in range(pts.size()):
				var p: Vector3 = pts[pi]
				var vi: int = i_list[pi]
				if vi >= 0 and vi < _vertex_colors.size():
					st.set_color(_vertex_colors[vi])
				st.set_uv(Vector2(p.x * 0.05, p.z * 0.05))
				st.add_vertex(p)
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	var std := StandardMaterial3D.new()
	std.vertex_color_use_as_albedo = true
	std.roughness = 0.92
	std.metallic = 0.0
	std.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0, std)
	if _terrain_mesh_inst == null:
		_terrain_mesh_inst = MeshInstance3D.new()
		_terrain_mesh_inst.name = "EditorTerrain"
		_viewport_world.add_child(_terrain_mesh_inst)
	_terrain_mesh_inst.mesh = mesh
	_refresh_minimap()


func _refresh_minimap() -> void:
	if _minimap_rect == null or _map_width <= 0 or _map_height <= 0 or _elevations.is_empty():
		return
	var img := Image.create(_map_width + 1, _map_height + 1, false, Image.FORMAT_RGBA8)
	for row: int in range(_map_height + 1):
		for col: int in range(_map_width + 1):
			var idx: int = row * (_map_width + 1) + col
			var h: float = _elevations[idx]
			var base: Color = _vertex_colors[idx] if idx < _vertex_colors.size() else Color(0.45, 0.55, 0.42)
			var shade: float = clampf(0.55 + h * 0.04, 0.25, 1.15)
			var c := Color(base.r * shade, base.g * shade, base.b * shade, 1.0)
			if h < -0.2:
				c = Color(0.08, 0.30, 0.56, 1.0)
			img.set_pixel(col, row, c)
	if _objects_root != null:
		for child: Node in _objects_root.get_children():
			if child is Node3D:
				var n3: Node3D = child as Node3D
				var mx: int = clampi(int(round(n3.position.x / maxf(0.1, _cell_size))), 0, _map_width)
				var mz: int = clampi(int(round(n3.position.z / maxf(0.1, _cell_size))), 0, _map_height)
				img.set_pixel(mx, mz, Color(0.95, 0.85, 0.25, 1.0))
	_minimap_rect.texture = ImageTexture.create_from_image(img)

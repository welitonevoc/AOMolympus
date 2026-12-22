class_name TitleScreen
extends Control
## Tela de Menu Principal e Submenus Completos para Age of Mythology: Olympus (Godot 4 Android).
## Fornece navegacao tatil completa para:
## - Batalha Rapida (Skirmish) com escolha de Panteao, Deus Maior, Bioma, Dificuldade e Vitoria
## - Modo Campanha Mitologica (Capitulos I a V com lore, objetivos e dificuldade)
## - Multiplayer em Tempo Real (LAN / ENet com descoberta UDP e conexao direta por IP)
## - Compendio Mitologico / Enciclopedia (Deuses, Unidades Miticas, Exercitos e Edificacoes)
## - Painel de Configuracoes & Video (Audio, Sliders, FPS 30/60/Livre, Resolucao e Controles)
## - Dialogo de Confirmacao de Saida

const MAIN_SCENE_PATH: String = "res://scenes/main.tscn"
const AomScxLoader = preload("res://scripts/world/aom_scx_loader.gd")
const AomCpnLoader = preload("res://scripts/campaign/aom_cpn_loader.gd")
const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")
const OlympusCinematicPlayer = preload("res://scripts/ui/olympus_cinematic_player.gd")
const OlympusLocalizationManager = preload("res://scripts/core/olympus_localization_manager.gd")
const OlympusTypography = preload("res://scripts/ui/olympus_typography.gd")
const GaleriaOlympusScript = preload("res://scripts/ui/galeria_olympus.gd")
const RewardsModalScript = preload("res://scripts/ui/olympus_rewards_modal.gd")

# ── Painéis Principais ───────────────────────────────────────────────────────
var _main_menu_panel: Control
var _continue_btn: Button
var _rewards_btn: Button
var _top_rewards_btn: Button
var _commander_lbl: Label
var _ambrosia_pill_lbl: Label
var _oracle_card_lbl: Label
var _skirmish_modal: PanelContainer
var _campaign_modal: PanelContainer
var _multiplayer_modal: PanelContainer
var _compendium_modal: PanelContainer
var _settings_modal: PanelContainer
var _quit_modal: PanelContainer
var _original_submenus: Dictionary = {}
var _galeria_olympus: CanvasLayer
var _rewards_modal: CanvasLayer
var _titans_menu_overlay: TitansMenuOverlay

# ── Seleções de Skirmish ────────────────────────────────────────────────────
var _selected_pantheon: String = "greek"
var _selected_major_god: String = "zeus_major"
var _selected_rival_pantheon: String = "random"
var _selected_biome: String = "mediterranean"
var _selected_random_map: String = "cidadela_do_olimpo"
var _selected_difficulty: String = "normal"
var _selected_victory: String = "conquest"
var _selected_resources: String = "standard"
var _selected_starting_age: int = 1
var _selected_map_size: String = "standard"

var _pantheon_buttons: Dictionary = {}
var _major_god_buttons: Dictionary = {}
var _major_gods_container: HBoxContainer
var _rival_buttons: Dictionary = {}
var _biome_buttons: Dictionary = {}
var _map_preset_buttons: Dictionary = {}
var _diff_buttons: Dictionary = {}
var _victory_buttons: Dictionary = {}
var _resource_buttons: Dictionary = {}
var _starting_age_buttons: Dictionary = {}
var _map_size_buttons: Dictionary = {}
var _skirmish_desc_lbl: Label

# Elementos do Card de Visualização do Deus Maior (Coluna Direita do Skirmish)
var _preview_pantheon_tag_lbl: Label
var _preview_god_name_lbl: Label
var _preview_god_portrait_rect: TextureRect
var _preview_god_title_lbl: Label
var _preview_god_lore_lbl: Label
var _preview_god_bonus_vbox: VBoxContainer
var _preview_god_power_lbl: Label
var _preview_map_preview_rect: TextureRect
var _preview_biome_desc_lbl: Label
var _preview_summary_lbl: Label


# ── Seleções de Campanha ────────────────────────────────────────────────────
var _selected_chapter: String = "olympus_dawn"
var _selected_campaign_diff: String = "normal"
var _chapter_buttons: Dictionary = {}
var _campaign_diff_buttons: Dictionary = {}
var _chapter_title_lbl: Label
var _chapter_briefing_lbl: Label
var _chapter_objectives_vbox: VBoxContainer

# ── Controles de Multiplayer ────────────────────────────────────────────────
var _mp_status_lbl: Label
var _mp_player_name_edit: LineEdit
var _mp_ip_edit: LineEdit
var _mp_server_list_vbox: VBoxContainer
var _discovered_servers: Dictionary = {}
var _titans_menu_scenario: Dictionary = {}

# ── Controles de Compêndio (Enciclopédia) ───────────────────────────────────
var _compendium_tab: String = "gods"
var _compendium_tab_buttons: Dictionary = {}
var _compendium_list_vbox: VBoxContainer
var _compendium_item_buttons: Dictionary = {}
var _compendium_title_lbl: Label
var _compendium_category_lbl: Label
var _compendium_lore_lbl: Label
var _compendium_stats_vbox: VBoxContainer
var _compendium_special_lbl: Label
var _compendium_search_edit: LineEdit
var _compendium_current_items: Array = []

# ── Controles de Configurações ──────────────────────────────────────────────
var _vol_master_slider: HSlider
var _vol_music_slider: HSlider
var _vol_sfx_slider: HSlider
var _vol_master_val_lbl: Label
var _vol_music_val_lbl: Label
var _vol_sfx_val_lbl: Label
var _fps_btn_30: Button
var _fps_btn_60: Button
var _fps_btn_max: Button
var _res_btn_75: Button
var _res_btn_100: Button
var _res_btn_125: Button
var _cam_sens_slider: HSlider
var _cam_sens_lbl: Label
var _audio_toggle_btn: Button
var _audio_status_lbl: Label


func _ready() -> void:
	theme = AomUiThemeLoader.build_olympus_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	_load_titans_menu_scenario()
	_build_background_backdrop()
	_build_main_menu_hub()
	_build_original_submenus()
	_build_skirmish_modal()
	_build_campaign_modal()
	_build_multiplayer_modal()
	_build_compendium_modal()
	_build_settings_modal()
	_build_quit_dialog()
	_build_galeria_olympus()
	_build_rewards_modal()
	if OlympusProfileManager != null:
		OlympusProfileManager.rewards_updated.connect(_refresh_rewards_badge)
		OlympusProfileManager.profile_changed.connect(_refresh_rewards_badge)
		_refresh_rewards_badge()
	_build_version_footer()

	if MultiplayerManager != null:
		MultiplayerManager.lan_server_found.connect(_on_lan_server_found)
		MultiplayerManager.server_created.connect(_on_server_created)
		MultiplayerManager.connection_succeeded.connect(_on_connection_succeeded)
		MultiplayerManager.connection_failed.connect(_on_connection_failed)

	_titans_menu_overlay = get_node_or_null("TitansMenuOverlay") as TitansMenuOverlay
	if _titans_menu_overlay != null:
		_titans_menu_overlay.tutorial_solicitado.connect(_open_original_learn_menu)
		_titans_menu_overlay.campanha_solicitada.connect(_open_original_campaign_menu)
		_titans_menu_overlay.um_jogador_solicitado.connect(_open_original_single_player_menu)
		_titans_menu_overlay.start_requested.connect(_launch_original_random_map)
		_titans_menu_overlay.multiplayer_solicitado.connect(_open_original_multiplayer_menu)
		_titans_menu_overlay.opcoes_solicitada.connect(func() -> void:
			if _titans_menu_overlay != null and _titans_menu_overlay.abrir_opcoes_oficiais():
				return
			_open_settings_modal()
		)
		_titans_menu_overlay.mais_solicitado.connect(_open_original_more_menu)
		_titans_menu_overlay.sair_solicitado.connect(_open_quit_dialog)
		_titans_menu_overlay.menu_opcao_selecionada.connect(func(_opcao: String) -> void: pass)
		_set_main_menu_visible(true)


func _set_main_menu_visible(visivel: bool) -> void:
	if _titans_menu_overlay != null:
		if visivel:
			_titans_menu_overlay.mostrar_menu_principal()
		else:
			_titans_menu_overlay.esconder_tudo()
		if _main_menu_panel != null:
			_main_menu_panel.visible = false
		return
	if _main_menu_panel != null:
		_main_menu_panel.visible = visivel


func _load_titans_menu_scenario() -> void:
	const SCX_PATH: String = "res://data/menu/~aom_pgs_atlantis.scx"
	var loaded: Dictionary = AomScxLoader.load_scenario(SCX_PATH)
	if loaded.is_empty():
		push_error("TitleScreen: falha ao carregar cenário oficial %s via AomScxLoader." % SCX_PATH)
		return
	_titans_menu_scenario = loaded
	set_meta("titans_menu_scenario", _titans_menu_scenario)


func _build_titans_scenario_view() -> bool:
	var objects: Array = _titans_menu_scenario.get("objects", [])
	var cuts: Array = _titans_menu_scenario.get("camera_cuts", [])
	if objects.is_empty() or cuts.is_empty():
		return false
	var container := SubViewportContainer.new()
	container.name = "TitansScenarioView"
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	container.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.34, 0.58)
	sky_mat.sky_horizon_color = Color(0.58, 0.72, 0.86)
	sky_mat.ground_bottom_color = Color(0.12, 0.22, 0.32)
	sky_mat.ground_horizon_color = Color(0.45, 0.56, 0.68)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	world.add_child(world_env)
	var camera := Camera3D.new()
	world.add_child(camera)
	var cut: Array = cuts[0]
	if cut.size() >= 4:
		var p: Array = cut[0]
		var x: Array = cut[3]
		var y: Array = cut[2]
		var z: Array = cut[1]
		camera.transform = Transform3D(Basis(-Vector3(x[0], x[1], x[2]), Vector3(y[0], y[1], y[2]), -Vector3(z[0], z[1], z[2])), Vector3(p[0], p[1], p[2]))
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	world.add_child(light)
	_build_titans_terrain(world)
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
		if not entry is Dictionary:
			continue
		var kind: String = str(entry.get("type", ""))
		var model: Node3D
		if kind == "Tundra Tree":
			model = ModelLibrary.get_nature_flora_mesh("tree", "nordic_tundra")
		elif paths.has(kind):
			var path: String = paths[kind]
			if not cache.has(path):
				cache[path] = load(path) if ResourceLoader.exists(path) else null
			var scene: PackedScene = cache[path] as PackedScene
			if scene != null:
				model = scene.instantiate() as Node3D
		if model == null:
			continue
		var pos: Array = entry.get("position", [])
		if pos.size() < 3:
			model.queue_free()
			continue
		world.add_child(model)
		model.position = Vector3(pos[0], pos[1], pos[2])
		var rot: Array = entry.get("rotation", [])
		var scl: Array = entry.get("scale", [])
		if rot.size() == 9 and scl.size() == 3:
			model.basis = Basis(Vector3(rot[0], rot[1], rot[2]), Vector3(rot[3], rot[4], rot[5]), Vector3(rot[6], rot[7], rot[8])).scaled(Vector3(scl[0], scl[1], scl[2]))
	return true


func _build_titans_terrain(world: Node3D) -> void:
	var terrain: Dictionary = _titans_menu_scenario.get("terrain", {})
	var width: int = int(terrain.get("width", 0))
	var height: int = int(terrain.get("height", 0))
	var elevations: Array = terrain.get("elevations", [])
	var cell_size: float = float(terrain.get("cell_size", 2.0))
	if width <= 0 or height <= 0 or elevations.size() != (width + 1) * (height + 1):
		push_warning("Titans: dados de terreno ausentes ou incompletos")
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var min_elev: float = 0.0
	var max_elev: float = 1.0
	for e: Variant in elevations:
		var fv: float = float(e)
		if fv < min_elev:
			min_elev = fv
		if fv > max_elev:
			max_elev = fv
	var elev_span: float = maxf(0.1, max_elev - min_elev)
	for row in range(height):
		for col in range(width):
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
				var t: float = clampf((p.y - min_elev) / elev_span, 0.0, 1.0)
				var vcol := Color(0.24, 0.36, 0.22).lerp(Color(0.58, 0.62, 0.56), t)
				if t > 0.72:
					vcol = vcol.lerp(Color(0.86, 0.90, 0.94), (t - 0.72) / 0.28)
				st.set_color(vcol)
				st.set_uv(Vector2(p.x * 0.05, p.z * 0.05))
				st.add_vertex(p)
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	var material: Material
	if AomTerrain.has_biome_textures("nordic_tundra"):
		material = AomTerrain.make_splat_material("nordic_tundra", 1337)
	else:
		var std_mat := StandardMaterial3D.new()
		std_mat.vertex_color_use_as_albedo = true
		std_mat.roughness = 0.92
		std_mat.metallic = 0.0
		std_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		material = std_mat
	mesh.surface_set_material(0, material)
	var terrain_instance := MeshInstance3D.new()
	terrain_instance.name = "TitansTerrain"
	terrain_instance.mesh = mesh
	world.add_child(terrain_instance)

	# Plano de água do cenário original
	var water_heights: Array = terrain.get("water_heights", [])
	var sea_y: float = 0.0
	for wh: Variant in water_heights:
		var wf: float = float(wh)
		if wf > sea_y:
			sea_y = wf
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(float(width) * cell_size * 2.5, float(height) * cell_size * 2.5)
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.08, 0.28, 0.48, 0.86)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.roughness = 0.22
	water_mat.metallic = 0.05
	water_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var water_inst := MeshInstance3D.new()
	water_inst.name = "TitansWater"
	water_inst.mesh = water_mesh
	water_inst.material_override = water_mat
	water_inst.position = Vector3(float(width) * cell_size * 0.5, sea_y, float(height) * cell_size * 0.5)
	world.add_child(water_inst)


# ── Fundo Visual Mitológico Dinâmico ──────────────────────────────────────────
func _build_background_backdrop() -> void:
	if _build_titans_scenario_view():
		return
	# Usa o fundo do menu de The Titans: o original é composto por blocos
	# 1024x768 descritos em uipregame.xmb.
	var classic_bg_path: String = "res://assets/textures/ui/aom_original/ui_generic_pregame_background.png"
	if ResourceLoader.exists(classic_bg_path):
		var classic_bg := TextureRect.new()
		classic_bg.name = "OriginalAoMPreGameBackground"
		classic_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		classic_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		classic_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		classic_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		classic_bg.texture = load(classic_bg_path) as Texture2D
		add_child(classic_bg)
		var shade := ColorRect.new()
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		shade.color = Color(0.02, 0.025, 0.04, 0.25)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)
		_build_original_aom_frame()
		return
	# Fundo base de obsidiana profunda
	var bg_base := ColorRect.new()
	bg_base.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_base.color = Color(0.02, 0.03, 0.06, 1.0)
	if not _titans_menu_scenario.is_empty():
		bg_base.set_meta("scenario_source", String(_titans_menu_scenario.get("source", "")))
		bg_base.set_meta("scenario_map_size", _titans_menu_scenario.get("map_size", []))
		bg_base.set_meta("scenario_terrain", _titans_menu_scenario.get("terrain", []))
	add_child(bg_base)
	_build_original_aom_frame()
	# O menu original não possui os efeitos animados do layout antigo.
	return

	# Arte Heroica Ilustrada: Cidadela do Monte Olimpo em Alta Resolução (Padrão Olympus)
	var hero_rect := TextureRect.new()
	# A arte conceitual antiga contém a moldura vermelha; o menu original usa
	# fundo neutro atrás das peças XMB.
	hero_rect.visible = false
	hero_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	hero_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	hero_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hero_tex: Texture2D = AomUiThemeLoader.get_menu_artwork("title")
	if hero_tex == null:
		hero_tex = _load_ui_texture("res://assets/ui/backgrounds/olympus_citadel_hero.jpg")
	if hero_tex == null:
		hero_tex = _load_ui_texture("res://assets/ui/backgrounds/olympus_loading_screen.png")
	if hero_tex != null:
		hero_rect.texture = hero_tex
	add_child(hero_rect)
	AomUiThemeLoader.attach_olympus_live_fx(self, hero_rect)

	# Vinheta de Gradiente Celestial e Obsidiana (deixa a Cidadela do Olimpo brilhar)
	var vignette := ColorRect.new()
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.color = Color(0.03, 0.05, 0.09, 0.44)
	add_child(vignette)

	# Partículas Míticas: Poeira de Ouro e Chispas Divinas Flutuantes
	var particles := CPUParticles2D.new()
	particles.position = Vector2(960, 540)
	particles.amount = 28
	particles.lifetime = 7.0
	particles.preprocess = 3.0
	particles.speed_scale = 0.8
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	particles.emission_rect_extents = Vector2(960, 540)
	particles.direction = Vector2(0.2, -1.0)
	particles.spread = 35.0
	particles.gravity = Vector2(0, -6)
	particles.initial_velocity_min = 8.0
	particles.initial_velocity_max = 24.0
	particles.scale_amount_min = 1.5
	particles.scale_amount_max = 3.5
	particles.color = Color(0.96, 0.88, 0.54, 0.45)
	add_child(particles)

	# Moldura de Borda Dourada Imperial (Topo e Base)
	var top_accent := ColorRect.new()
	top_accent.custom_minimum_size = Vector2(0, 4)
	top_accent.color = Color("#d4af37")
	top_accent.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(top_accent)

	var bot_accent := ColorRect.new()
	bot_accent.custom_minimum_size = Vector2(0, 3)
	bot_accent.color = Color(0.83, 0.69, 0.22, 0.5)
	bot_accent.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	add_child(bot_accent)


# ── Hub Principal do Menu (Layout Widescreen Épico estilo AAA RTS) ───────────
func _build_main_menu_hub() -> void:
	# O menu principal usa exclusivamente o layout original do AoM.
	_build_original_aom_menu()
	return



func _build_original_aom_menu() -> bool:
	# Layout MainMenuOptions da definição original data2/uipregamenew.xmb (1024x768).
	# The Titans (data2) takes precedence over the base data, just like AoM.
	var canvas := Control.new()
	canvas.name = "OriginalAoMMenuCanvas"
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.z_index = 20
	canvas.visible = true
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not _titans_menu_scenario.is_empty():
		canvas.set_meta("scenario_source", String(_titans_menu_scenario.get("source", "")))
		canvas.set_meta("scenario_sha256", String(_titans_menu_scenario.get("sha256", "")))
		canvas.set_meta("scenario_camera_cuts", _titans_menu_scenario.get("camera_cuts", []))
		canvas.set_meta("scenario_objects", _titans_menu_scenario.get("objects", []))
	add_child(canvas)
	if not _titans_menu_scenario.is_empty():
		var scenario_data := Node.new()
		scenario_data.name = "OriginalTitansScenarioData"
		scenario_data.set_meta("source", String(_titans_menu_scenario.get("source", "")))
		scenario_data.set_meta("map_size", _titans_menu_scenario.get("map_size", []))
		scenario_data.set_meta("terrain", _titans_menu_scenario.get("terrain", []))
		scenario_data.set_meta("water", _titans_menu_scenario.get("water", []))
		scenario_data.set_meta("elevations", _titans_menu_scenario.get("elevations", []))
		scenario_data.set_meta("objects", _titans_menu_scenario.get("objects", []))
		scenario_data.set_meta("camera_cuts", _titans_menu_scenario.get("camera_cuts", []))
		canvas.add_child(scenario_data)
	_main_menu_panel = canvas

	# O layout original ocupa 1024x768. Anchors normalizados preservam as
	# coordenadas de XMB em telas de outras proporções.
	var frame := Panel.new()
	frame.name = "MainMenuFrame"
	frame.anchor_left = 395.0 / 1024.0
	frame.anchor_top = 300.0 / 768.0
	frame.anchor_right = 620.0 / 1024.0
	frame.anchor_bottom = 680.0 / 768.0
	frame.add_theme_stylebox_override("panel", _make_original_aom_panel_style())
	canvas.add_child(frame)
	var original_menu_background := TextureRect.new()
	original_menu_background.name = "OriginalAoMMenuBackground"
	original_menu_background.anchor_left = 395.0 / 1024.0
	original_menu_background.anchor_top = 300.0 / 768.0
	original_menu_background.anchor_right = 620.0 / 1024.0
	original_menu_background.anchor_bottom = 680.0 / 768.0
	original_menu_background.texture = load("res://assets/textures/ui/aom_original/ui_ui_background_dark_blue_transparent.png") as Texture2D
	original_menu_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	original_menu_background.stretch_mode = TextureRect.STRETCH_TILE
	original_menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(original_menu_background)

	# Logotipo Titans usando texturas originais (duas peças: Left + Right)
	# conforme definido no uipregamenew.xmb do AoM original.
	var logo_left := TextureRect.new()
	logo_left.name = "AoMTitanLogoLeft"
	logo_left.z_index = 30
	logo_left.anchor_left = 0.25
	logo_left.anchor_top = 0.025
	logo_left.anchor_right = 0.50
	logo_left.anchor_bottom = 0.19
	logo_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex_left := load("res://assets/textures/ui/aom_original/ui_x_title_.png") as Texture2D
	if tex_left != null:
		logo_left.texture = tex_left
	canvas.add_child(logo_left)

	var logo_right := TextureRect.new()
	logo_right.name = "AoMTitanLogoRight"
	logo_right.z_index = 30
	logo_right.anchor_left = 0.50
	logo_right.anchor_top = 0.025
	logo_right.anchor_right = 0.75
	logo_right.anchor_bottom = 0.19
	logo_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo_right.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex_right := load("res://assets/textures/ui/aom_original/ui_x_title_titan.png") as Texture2D
	if tex_right != null:
		logo_right.texture = tex_right
	canvas.add_child(logo_right)

	# Faixa de expansao "THE TITANS" abaixo do logo
	var expansao := TextureRect.new()
	expansao.name = "TitansExpansion"
	expansao.z_index = 30
	expansao.anchor_left = 0.25
	expansao.anchor_top = 0.19
	expansao.anchor_right = 0.75
	expansao.anchor_bottom = 0.25
	expansao.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	expansao.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	expansao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex_exp := load("res://assets/textures/ui/aom_original/ui_x_title_titan.png") as Texture2D
	if tex_exp != null:
		expansao.texture = tex_exp
	canvas.add_child(expansao)

	var panel := Panel.new()
	panel.name = "MainMenuOptions"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.anchor_left = 400.0 / 1024.0
	panel.anchor_top = 310.0 / 768.0
	panel.anchor_right = 620.0 / 1024.0
	panel.anchor_bottom = 620.0 / 768.0
	panel.add_theme_stylebox_override("panel", _make_original_aom_menu_panel_style())
	canvas.add_child(panel)

	var labels: Array[String] = ["APRENDER A JOGAR", "CAMPANHA", "UM JOGADOR", "MULTIJOGADOR", "OPÇÕES", "MAIS", "SAIR"]
	var actions: Array[Callable] = [_open_original_learn_menu, _open_original_campaign_menu, _open_original_single_player_menu, _open_original_multiplayer_menu, _open_settings_modal, _open_original_more_menu, _open_quit_dialog]
	var top_positions: Array[float] = [325.0, 365.0, 405.0, 445.0, 485.0, 525.0, 573.0]
	for index in range(labels.size()):
		_add_original_menu_button(canvas, labels[index], actions[index], top_positions[index])
	return true


func _build_original_aom_frame() -> void:
	var frame := Control.new()
	frame.name = "OriginalAoMGreekFrame"
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	_add_frame_piece(frame, "ui_ui_border_greek_top_left_corner.png", 0.0, 0.0, 32.0, 32.0)
	_add_frame_piece(frame, "ui_ui_border_greek_top_right_corner.png", 992.0, 0.0, 32.0, 32.0)
	_add_frame_piece(frame, "ui_ui_border_greek_bottom_left_corner.png", 0.0, 736.0, 32.0, 32.0)
	_add_frame_piece(frame, "ui_ui_border_greek_bottom_right_corner.png", 992.0, 736.0, 32.0, 32.0)
	_add_frame_piece(frame, "ui_ui_border_greek_top_middle.png", 32.0, 0.0, 960.0, 16.0)
	_add_frame_piece(frame, "ui_ui_border_greek_bottom_middle.png", 32.0, 752.0, 960.0, 16.0)
	_add_frame_piece(frame, "ui_ui_border_greek_left_middle.png", 0.0, 32.0, 8.0, 704.0)
	_add_frame_piece(frame, "ui_ui_border_greek_right_middle.png", 1016.0, 32.0, 8.0, 704.0)


func _add_frame_piece(parent: Control, file_name: String, x: float, y: float, w: float, h: float) -> void:
	var path := "res://assets/textures/ui/aom_original/" + file_name
	if not ResourceLoader.exists(path):
		return
	var piece := TextureRect.new()
	piece.texture = load(path) as Texture2D
	piece.anchor_left = x / 1024.0
	piece.anchor_top = y / 768.0
	piece.anchor_right = (x + w) / 1024.0
	piece.anchor_bottom = (y + h) / 768.0
	piece.offset_left = 0.0
	piece.offset_top = 0.0
	piece.offset_right = 0.0
	piece.offset_bottom = 0.0
	piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piece.stretch_mode = TextureRect.STRETCH_TILE
	piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(piece)


func _add_original_menu_button(parent: Control, label_text: String, callback: Callable, top: float) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.name = "AoMMenuButton_" + label_text.replace(" ", "")
	btn.anchor_left = 417.0 / 1024.0
	btn.anchor_top = top / 768.0
	btn.anchor_right = 591.0 / 1024.0
	btn.anchor_bottom = (top + 32.0) / 768.0
	_apply_original_menu_button_style(btn)
	btn.pressed.connect(callback)
	parent.add_child(btn)


func _apply_original_menu_button_style(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#fef3c7"))
	btn.add_theme_color_override("font_hover_color", Color("#fef3c7"))
	btn.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.65))
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_stylebox_override("normal", _make_original_aom_button_style(0))
	btn.add_theme_stylebox_override("hover", _make_original_aom_button_style(1))
	btn.add_theme_stylebox_override("pressed", _make_original_aom_button_style(2))
	btn.add_theme_stylebox_override("focus", _make_original_aom_button_style(0))
	btn.add_theme_stylebox_override("disabled", _make_original_aom_button_style(0))
	btn.focus_mode = Control.FOCUS_NONE


func _make_original_aom_button_style(state: int) -> StyleBox:
	var state_name: String = "ui_button_main.png"
	if state == 1:
		state_name = "ui_button_main_rollover.png"
	elif state == 2:
		state_name = "ui_button_main_clicked.png"
	var texture_path: String = "res://assets/textures/ui/aom_original/" + state_name
	if not ResourceLoader.exists(texture_path):
		texture_path = "res://assets/textures/ui/ui_generic_button.png"
	if ResourceLoader.exists(texture_path):
		var texture := load(texture_path) as Texture2D
		if texture != null:
			var style := StyleBoxTexture.new()
			style.texture = texture
			style.texture_margin_left = 32.0
			style.texture_margin_right = 32.0
			style.texture_margin_top = 8.0
			style.texture_margin_bottom = 8.0
			style.content_margin_left = 12.0
			style.content_margin_right = 12.0
			style.content_margin_top = 2.0
			style.content_margin_bottom = 2.0
			return style
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.14, 0.12, 0.10, 0.96) if state != 1 else Color(0.32, 0.25, 0.13, 0.98)
	style.border_color = Color(0.55, 0.42, 0.22, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)
	return style


func _make_original_aom_menu_panel_style() -> StyleBox:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101c2d")
	style.border_color = Color(0.60, 0.49, 0.29, 0.72)
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)
	style.content_margin_left = 0
	style.content_margin_right = 0
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	return style


func _make_original_aom_panel_style() -> StyleBox:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.02, 0.03, 0.18)
	style.border_color = Color(0.46, 0.38, 0.24, 0.50)
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)
	return style


func _on_watch_cinematic_pressed() -> void:
	OlympusCinematicPlayer.play_cinematic("res://assets/videos/olympus_intro.ogv", "Age of Mythology: Olympus — A Queda do Tártaro")


func _update_continue_button() -> void:
	if _continue_btn == null:
		return
	if SaveLoadSystem != null and SaveLoadSystem.has_save():
		var meta: Dictionary = SaveLoadSystem.get_save_metadata()
		if meta.is_empty():
			_continue_btn.text = "CONTINUAR (SAVE CORROMPIDO)"
			_continue_btn.disabled = true
			return
		var summary: String = String(meta.get("summary", ""))
		if summary.is_empty():
			_continue_btn.text = "CONTINUAR PARTIDA SALVA"
		else:
			_continue_btn.text = "CONTINUAR: %s" % summary
		_continue_btn.disabled = false
	else:
		_continue_btn.text = "CONTINUAR (SEM SAVE)"
		_continue_btn.disabled = true


func _on_continue_pressed() -> void:
	if SaveLoadSystem != null and SaveLoadSystem.has_save():
		var ok: bool = SaveLoadSystem.load_game()
		if not ok:
			_update_continue_button()


# Perfis Detalhados dos Deuses Maiores para o Card de Visualização (Coluna Direita do Skirmish)
const MAJOR_GOD_PROFILES: Dictionary = {
	"zeus_major": {
		"name": "Zeus (Rei dos Deuses)",
		"title": "Senhor do Monte Olimpo & Mestre dos Céus",
		"lore": "Soberano dos deuses olímpicos. Despeja a fúria dos relâmpagos sobre as fileiras inimigas e fortalece a infantaria de hoplitas com poder sagrado.",
		"bonuses": [
			"+100 Ouro no início da partida",
			"Hoplitas causam +25% de dano a criaturas míticas",
			"Santuários geram favor divino mais rapidamente"
		],
		"power": "Raio Fulminante (Elimina uma unidade-alvo instantaneamente)"
	},
	"poseidon_major": {
		"name": "Posídon (Deus dos Mares)",
		"title": "Abalador da Terra & Senhor dos Oceanos",
		"lore": "Mestre das marés profundas e dos terremotos. Fornece aos generais uma cavalaria veloz e a força dos abalos sísmicos contra fortalezas.",
		"bonuses": [
			"Cavalaria Prodromos 15% mais barata e veloz",
			"Cavalos de guerra geram recursos adicionais",
			"Portos e pesca produzem 25% a mais"
		],
		"power": "Tremor Oceânico (Abalo sísmico que desmorona muralhas e torres)"
	},
	"hades_major": {
		"name": "Hades (Mestre do Submundo)",
		"title": "Senhor do Tártaro & Guardião das Almas",
		"lore": "Guardião das riquezas subterrâneas e do submundo. Concede arqueiros de longo alcance e faz com que guerreiros mortos retornem como sombras vingativas.",
		"bonuses": [
			"Arqueiros Toxotes com +2 de alcance de disparo",
			"Minas de ouro contêm +20% de reserva mineral",
			"Guerreiros caídos têm chance de virar Sombra Defensora"
		],
		"power": "Abóbada das Almas (Invoca guerreiros espectrais das sombras)"
	},
	"ra_major": {
		"name": "Rá (Deus do Sol)",
		"title": "Soberano de Heliópolis & Luz da Criação",
		"lore": "O grande deus sol egípcio. Seus sacerdotes e faraós abençoam a terra fértil do Nilo, gerando colheitas abundantes e crescimento célere.",
		"bonuses": [
			"Faraós abençoam monumentos gerando favor duplo",
			"Fazendas e celeiros produzem 20% mais rápido",
			"Carros de guerra com velocidade ampliada"
		],
		"power": "Chuva Abençoada (Aumenta a velocidade de coleta em 200% por 30s)"
	},
	"isis_major": {
		"name": "Ísis (Rainha da Magia)",
		"title": "Protetora Universal & Senhora dos Feitiços",
		"lore": "Deusa da maternidade, da cura e da proteção sagrada. Seus monumentos criam auras sagradas que bloqueiam poderes divinos rivais.",
		"bonuses": [
			"Monumentos criam aura protetora contra poderes inimigos",
			"Melhorias econômicas 20% mais baratas",
			"Sacerdotes curam soldados à distância"
		],
		"power": "Escudo de Ísis (Protege o assentamento contra dano sagrado)"
	},
	"set_major": {
		"name": "Set (Senhor do Caos)",
		"title": "Deus das Tempestades de Areia & Feras do Deserto",
		"lore": "O soberano do deserto vermelho e das tempestades causticantes. Seus sacerdotes conseguem converter animais selvagens em ferozes bestas de combate.",
		"bonuses": [
			"Sacerdotes podem converter animais do mapa para seu exército",
			"Arqueiros e infantaria no deserto têm bônus de velocidade",
			"Unidades míticas custam 15% menos favor"
		],
		"power": "Feras do Deserto (Invoca uma matilha de hienas e serpentes)"
	},
	"thor_major": {
		"name": "Thor (Campeão do Trovão)",
		"title": "Portador de Mjolnir & Protetor de Midgard",
		"lore": "O mais valente dos guerreiros divinos. Seus armeiros anões forjam as armas e proteções mais resistentes de toda a mitologia nórdica.",
		"bonuses": [
			"Pode recrutar Anões no Centro da Cidade desde a 1ª Era",
			"Forja de Thor tem melhorias de ataque e defesa exclusivas",
			"Armeiros custam metade da madeira"
		],
		"power": "Mina de Ouro Anã (Faz brotar uma rica mina de ouro no local)"
	},
	"odin_major": {
		"name": "Odin (Pai de Todos)",
		"title": "Mestre de Asgard & Soberano das Runas",
		"lore": "O rei de Asgard que tudo enxerga através dos corvos Hugin e Munin. Concede regeneração passiva de vida e fervor marcial a seus exércitos.",
		"bonuses": [
			"Todas as unidades nórdicas regeneram vida continuamente",
			"Hersirs e guerreiros causam +20% de dano quando agrupados",
			"Cavalaria Jarl com +15% de vida máxima"
		],
		"power": "Corvos Espiões (Revelam partes estratégicas do mapa)"
	},
	"loki_major": {
		"name": "Loki (O Trapaceiro)",
		"title": "Mestre das Chamas & Deus da Astúcia",
		"lore": "O ardiloso metamorfo nórdico. Concede aos guerreiros em fúria a capacidade de invocar monstros míticos diretamente no campo de batalha.",
		"bonuses": [
			"Unidades míticas custam 20% menos favor nos templos",
			"Hersirs em combate invocam criaturas míticas aleatórias",
			"Carroças de bois movem-se 25% mais rápido"
		],
		"power": "Visão Arcana (Revela a base inimiga e enfraquece sentinelas)"
	},
	"freyr_major": {
		"name": "Freyr (Senhor da Fartura)",
		"title": "Deus da Primavera & da Paz Fértil",
		"lore": "Deus Vanir da fertilidade, da colheita e do sol poente. Garante estruturas vigorosas e estoques abundantes de comida para o exército nórdico.",
		"bonuses": [
			"+120 de Alimento inicial",
			"Todas as edificações têm +15% de pontos de vida",
			"Colheita e caça com velocidade ampliada"
		],
		"power": "Bênção da Fartura (Multiplica a colheita dos aldeões)"
	},
	"kronos_major": {
		"name": "⏳ Cronos (Senhor do Tempo)",
		"title": "Rei dos Titãs & Mestre das Eras",
		"lore": "O líder dos titãs originais. Capaz de desconstruir o tempo para teletransportar edifícios e acelerar a construção de toda a Atlântida.",
		"bonuses": [
			"Pode desconstruir edificações inimigas revertendo os custos",
			"Pode teletransportar seus prédios para novas posições no mapa",
			"Armas de cerco e autômatos 20% mais rápidos"
		],
		"power": "⏳ Desconstrução (Desmonta uma edificação inimiga instantaneamente)"
	},
	"oranos_major": {
		"name": "Urano (O Firmamento)",
		"title": "Titã do Céu Primordial & das Alturas",
		"lore": "A personificação do cosmos. Concede aos atlantes portais celestiais para mover exércitos inteiros através do mapa num piscar de olhos.",
		"bonuses": [
			"Pode construir Passagens Celestiais para transporte imediato",
			"Linha de visão de todas as unidades ampliada em +30%",
			"Infantaria Murmillo e Arqueiros Contarii mais velozes"
		],
		"power": "Onda de Choque (Arremessa todas as tropas inimigas pelos ares)"
	},
	"gaia_major": {
		"name": "Gaia (Mãe Terra)",
		"title": "Criadora Primordial & Protetora da Vida",
		"lore": "A deusa criadora de toda a terra. Espalha florestas sagradas e uma vegetação vivificante que cura aliados e impede os inimigos de construírem perto.",
		"bonuses": [
			"Vegetação Sagrada regenera edifícios e tropas atlantes",
			"Inimigos não podem construir sobre a vegetação de Gaia",
			"Melhorias econômicas custam 25% menos recursos"
		],
		"power": "Floresta de Gaia (Faz crescer um denso bosque de madeira e proteção)"
	},
	"fuxi_major": {
		"name": "Fu Xi (Mestre dos Trigramas)",
		"title": "Patrono da Filosofia & Primeiro Imperador",
		"lore": "Criador do I Ching e dos métodos de engenharia chineses. Concede edificações rápidas, baratas e uma infantaria imperial disciplinada.",
		"bonuses": [
			"Custo de madeira para todas as edificações reduzido em 20%",
			"Construção de prédios 25% mais veloz",
			"Alabardeiros e Chu-Ko-Nu com bônus de formação"
		],
		"power": "Visão dos Trigramas (Prevê os movimentos do exército rival)"
	},
	"nuwa_major": {
		"name": "Nü Wa (Criadora da Humanidade)",
		"title": "Senhora da Argila & Restauradora dos Céus",
		"lore": "A deusa benevolente que moldou os seres humanos a partir da argila amarela. Garante aldeões incansáveis e grande bônus de população.",
		"bonuses": [
			"Aldeões movem-se e coletam recursos 15% mais rápido",
			"Cada Centro da Cidade suporta +5 de população extra",
			"Gera favor adicional ao construir casas e muralhas"
		],
		"power": "Barro Sagrado (Reconverte solo e acelera a criação de aldeões)"
	},
	"shennong_major": {
		"name": "Shennong (Imperador dos Grãos)",
		"title": "Pai da Agricultura & Mestre das Ervas",
		"lore": "O imperador agricultor que catalogou centenas de plantas medicinais e ensinou o arado à humanidade. Suas fazendas são as mais produtivas do mundo.",
		"bonuses": [
			"Fazendas fornecem tanto Alimento quanto Madeira ao serem colhidas",
			"Melhorias agrícolas disponíveis uma Era mais cedo",
			"Soldados curam ferimentos leves ao consumir rações"
		],
		"power": "Grande Safra (Preenche instantaneamente os celeiros da cidade)"
	}
}

## Submenus originais do AoM (uipregamenew.xmb).
## Estes painéis substituem os modais Olympus que antes eram acessados diretamente
## no menu principal. Os modais de jogo existentes continuam sendo destinos finais.
func _build_original_submenus() -> void:
	_original_submenus["learn"] = _make_original_submenu("APRENDER A JOGAR", [
		["TUTORIAL", Callable(self, "_open_learn_to_play_lessons")],
		["CINEMÁTICA NÓRDICA", Callable(self, "_show_original_notice").bind("Cinemática nórdica", "aomspno.scn" )],
		["CINEMÁTICA EGÍPCIA", Callable(self, "_show_original_notice").bind("Cinemática egípcia", "aomspeg.scn" )],
		["CINEMÁTICA ATLANTE", Callable(self, "_show_original_notice").bind("Cinemática atlante", "aomxtutorial.scx" )]
	], "_open_original_main_menu")

	_original_submenus["campaign"] = _make_original_submenu("CAMPANHA", [
		["CAMPANHA DE AGE OF MYTHOLOGY", Callable(self, "_open_campaign_modal")],
		["CAMPANHA DE THE TITANS", Callable(self, "_open_campaign_modal")],
		["CARREGAR JOGO SALVO", Callable(self, "_on_continue_pressed")]
	], "_open_original_main_menu")

	_original_submenus["single_player"] = _make_original_submenu("UM JOGADOR", [
		["MAPA ALEATÓRIO", Callable(self, "_open_original_random_map_setup")],
		["CAMPANHA", Callable(self, "_open_original_campaign_menu")],
		["CARREGAR CENÁRIO", Callable(self, "_show_original_notice").bind("Carregar cenário", "O navegador de cenários será conectado aos arquivos .scn/.scx do AoM." )],
		["JOGOS GRAVADOS", Callable(self, "_show_original_notice").bind("Jogos gravados", "O navegador de jogos gravados será conectado aos arquivos de replay do AoM." )]
	], "_open_original_main_menu")

	_original_submenus["multiplayer"] = _make_original_submenu("MULTIJOGADOR", [
		["PVP / PARTIDAS RANQUEADAS", Callable(self, "_show_original_notice").bind("PVP online", "A página de login e as partidas ranqueadas serão implementadas depois." )],
		["LAN / IP DIRETO", Callable(self, "_open_multiplayer_modal")],
		["CONFIGURAÇÃO RÁPIDA", Callable(self, "_open_multiplayer_modal")],
		["CONFIGURAÇÃO AVANÇADA", Callable(self, "_open_multiplayer_modal")]
	], "_open_original_main_menu")

	_original_submenus["more"] = _make_original_submenu("MAIS", [
		["EDITOR", Callable(self, "_show_original_notice").bind("Editor", "O editor de cenários será conectado ao modo Editor do AoM." )],
		["HISTÓRIA", Callable(self, "_open_compendium_modal")],
		["FILMES", Callable(self, "_open_original_movies_menu")],
		["SOBRE AGE OF MYTHOLOGY", Callable(self, "_show_original_notice").bind("Sobre Age of Mythology", "Age of Mythology: Olympus\nBaseado na estrutura de menus do AoM original." )],
		["ATUALIZAR AoM", Callable(self, "_show_original_notice").bind("Atualizar AoM", "A atualização automática original não está disponível no Android." )]
	], "_open_original_main_menu")

	_original_submenus["movies"] = _make_original_submenu("FILMES", [
		["CINEMÁTICA DE AGE OF MYTHOLOGY", Callable(self, "_show_original_notice").bind("Cinemática AoM", "AOMCinematic.aom" )],
		["CINEMÁTICA DE THE TITANS", Callable(self, "_show_original_notice").bind("Cinemática Titans", "AOMXCinematic.aom" )],
		["CRÉDITOS DE AGE OF MYTHOLOGY", Callable(self, "_show_original_notice").bind("Créditos AoM", "credits.aom" )],
		["CRÉDITOS DE THE TITANS", Callable(self, "_show_original_notice").bind("Créditos Titans", "XCredits.aom" )]
	], "_open_original_more_menu")


func _make_original_submenu(title_text: String, entries: Array, back_method: String) -> PanelContainer:
	var modal := _create_base_modal(title_text, 620.0, 500.0)
	var content := modal.get_node("VBox/Content") as VBoxContainer
	for entry in entries:
		var button := _make_action_button(String(entry[0]), false, 520.0, 44.0)
		_apply_original_menu_button_style(button)
		var action: Callable = entry[1] as Callable
		button.pressed.connect(action)
		content.add_child(button)
	var separator := HSeparator.new()
	content.add_child(separator)
	var back_button := _make_action_button("VOLTAR", false, 520.0, 44.0)
	_apply_original_menu_button_style(back_button)
	back_button.pressed.connect(Callable(self, back_method))
	content.add_child(back_button)
	return modal


func _open_original_submenu(name: String) -> void:
	_set_main_menu_visible(false)
	for key in _original_submenus:
		(_original_submenus[key] as PanelContainer).visible = (key == name)


func _hide_original_submenus() -> void:
	for key in _original_submenus:
		(_original_submenus[key] as PanelContainer).visible = false


func _open_original_main_menu() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(true)


func _open_original_learn_menu() -> void:
	var help_dialog := AcceptDialog.new()
	help_dialog.title = "AJUDA — APRENDER A JOGAR"
	help_dialog.dialog_text = "ECONOMIA\nColete comida, madeira e ouro. Construa casas para aumentar a população.\n\nCOMBATE\nSelecione unidades e toque no destino ou em um inimigo para atacar. Use formações e posturas no painel de comando.\n\nDEUSES E PODERES\nAvance de Era, construa templos e acumule Favor para usar Poderes Divinos.\n\nMULTIJOGADOR\nUse LAN / Direct IP para hospedar ou entrar em uma sala. Na sala, escolha deus, mapa, equipes e marque Pronto.\n\nOBJETIVOS\nConsulte o painel de objetivos no HUD durante campanhas e cenários."
	help_dialog.min_size = Vector2i(560, 420)
	add_child(help_dialog)
	help_dialog.confirmed.connect(help_dialog.queue_free)
	help_dialog.canceled.connect(help_dialog.queue_free)
	help_dialog.popup_centered()


func _open_learn_to_play_lessons() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "TUTORIAL — LEARN TO PLAY"
	dialog.ok_button_text = "Fechar"
	dialog.min_size = Vector2i(680, 480)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	dialog.add_child(root)
	var map_preview := TextureRect.new()
	map_preview.name = "TutorialCampaignMap"
	map_preview.custom_minimum_size = Vector2(620.0, 300.0)
	map_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	map_preview.texture = load("res://assets/textures/ui/aom_original/campmap_atlantis1.png") as Texture2D
	root.add_child(map_preview)
	var campaign: Dictionary = AomCpnLoader.load_campaign("res://data/aom_official/learn_to_play.cpn")
	var first_lessons: Array = campaign.get("scenarios", [])
	for scenario: Dictionary in first_lessons:
		if not String(scenario.get("filename", "")).to_lower().contains("aomsp"):
			continue
		for marker: Dictionary in scenario.get("overlays", []):
			var texture_name: String = String(marker.get("texture", "")).replace("ui\\", "") + ".png"
			var offset_parts: PackedStringArray = String(marker.get("offset", "0 0")).split(" ")
			var marker_position := Vector2(float(offset_parts[0]), float(offset_parts[1])) if offset_parts.size() >= 2 else Vector2.ZERO
			var marker_rect := TextureRect.new()
			marker_rect.texture = load("res://assets/textures/ui/aom_original/" + texture_name) as Texture2D
			marker_rect.position = marker_position * 0.42
			marker_rect.custom_minimum_size = Vector2(14.0, 14.0)
			marker_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			marker_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			map_preview.add_child(marker_rect)
	var intro := Label.new()
	var lesson_count: int = 0
	for campaign_scenario: Dictionary in campaign.get("scenarios", []):
		if String(campaign_scenario.get("filename", "")).to_lower().contains("aomsp"):
			lesson_count += 1
	intro.text = "LEARN TO PLAY — mapa de campanha original (%d lições). Selecione um ponto para iniciar o cenário oficial." % lesson_count
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	var lessons: Array[Dictionary] = []
	for scenario: Dictionary in campaign.get("scenarios", []):
		var filename: String = String(scenario.get("filename", ""))
		if not filename.to_lower().contains("aomsp"):
			continue
		lessons.append({"title": String(scenario.get("display_name", "Lição")), "description": String(scenario.get("description", "")), "scenario": filename})
	if lessons.is_empty():
		lessons = [{"title": "Learn To Play", "description": "Manifesto .cpn não encontrado no pacote.", "scenario": ""}]
	for lesson: Dictionary in lessons:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var text := Label.new()
		text.text = "%s\\n%s" % [lesson["title"], lesson["description"]]
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(text)
		var button := Button.new()
		button.text = "Abrir"
		button.pressed.connect(func() -> void:
			var scenario_path: String = "res://assets/scenarios/" + String(lesson["scenario"]).replace("\\", "/") + ".aomscn"
			var available: bool = AomCpnLoader.scenario_source_exists("res://assets/scenarios", String(lesson["scenario"]))
			if available:
				var loaded: Dictionary = AomScxLoader.load_scenario(scenario_path)
				if loaded.is_empty():
					_show_original_notice(String(lesson["title"]), "O arquivo oficial foi encontrado, mas não pôde ser decodificado pelo leitor AoM.")
					return
				Engine.set_meta("aom_tutorial_scenario", loaded)
				Engine.set_meta("aom_tutorial_scenario_path", scenario_path)
				GameState.start_campaign_chapter("tutorial_%s" % String(lesson["scenario"]).get_file().get_basename(), "normal")
				get_tree().change_scene_to_file(MAIN_SCENE_PATH)
			else:
				_show_original_notice(String(lesson["title"]), "Fonte oficial ausente no pacote Godot: %s" % scenario_path))
		row.add_child(button)
		root.add_child(row)
	add_child(dialog)
	dialog.popup_centered()


func _open_original_campaign_menu() -> void:
	_open_original_submenu("campaign")


func _open_original_single_player_menu() -> void:
	_open_original_submenu("single_player")


func _open_original_random_map_setup() -> void:
	_hide_original_submenus()
	if _titans_menu_overlay != null:
		_titans_menu_overlay.mostrar_submenu("skirmish_setup")


func _launch_original_random_map(config: Dictionary) -> void:
	var map_id: String = String(config.get("map", "mediterranean")).to_lower()
	if map_id == "random":
		var map_ids: Array[String] = AomRandomMapCatalog.get_order()
		map_id = String(map_ids[randi_range(0, map_ids.size() - 1)])
	var pantheon: String = _selected_pantheon
	var god_name: String = String(config.get("god", "Zeus")).to_lower()
	var god_to_pantheon: Dictionary = {"zeus":"greek", "poseidon":"greek", "hades":"greek", "rá":"egyptian", "ra":"egyptian", "ísis":"egyptian", "isis":"egyptian", "set":"egyptian", "odin":"norse", "thor":"norse", "loki":"norse", "oranos":"atlantean", "cronos":"atlantean", "gaia":"atlantean"}
	pantheon = String(god_to_pantheon.get(god_name, pantheon))
	var god_ids: Dictionary = {"zeus":"zeus_major", "poseidon":"poseidon_major", "hades":"hades_major", "rá":"ra_major", "ra":"ra_major", "ísis":"isis_major", "isis":"isis_major", "set":"set_major", "odin":"odin_major", "thor":"thor_major", "loki":"loki_major", "oranos":"oranos_major", "cronos":"kronos_major", "gaia":"gaia_major"}
	var major_god: String = String(god_ids.get(god_name, "%s_major" % pantheon))
	var map_spec: Dictionary = AomRandomMapCatalog.get_map(map_id)
	var difficulty: String = "moderate"
	match int(config.get("difficulty", 1)):
		0: difficulty = "easy"
		2: difficulty = "hard"
		3: difficulty = "titan"
	var game_type: String = "conquest"
	match String(config.get("game_type", "Supremacy")):
		"Supremacy": game_type = "supremacy"
		"Deathmatch": game_type = "deathmatch"
		"Conquest": game_type = "conquest"
		"Lightning": game_type = "lightning"
	var starting_resources: String = "deathmatch" if game_type in ["deathmatch", "lightning"] else "standard"
	var player_configs: Array[Dictionary] = config.get("player_configs", [])
	GameState.start_new_match(pantheon, String(map_spec.get("default_biome", "mediterranean")), difficulty, -1, "", "", major_god, game_type, starting_resources, 1, "epic" if bool(config.get("large_map", false)) else "standard", map_id, int(config.get("players_count", 2)), player_configs)
	GameState.fog_enabled = String(config.get("visibility", "Normal")) != "Revealed"
	GameState.match_settings["revealed_map"] = not GameState.fog_enabled
	_hide_original_submenus()
	_set_main_menu_visible(false)
	var err: Error = get_tree().change_scene_to_file(MAIN_SCENE_PATH)
	if err != OK:
		push_error("Falha ao iniciar mapa aleatório %s: %d" % [map_id, err])


func _open_original_multiplayer_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/mp_lobby.tscn")


func _open_original_more_menu() -> void:
	_open_original_submenu("more")


func _open_original_movies_menu() -> void:
	_open_original_submenu("movies")


func _show_original_notice(title_text: String, message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = title_text
	dialog.dialog_text = message
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(520, 220))


# ── Submenu 1: Batalha Rápida (Skirmish) — Layout em 2 Colunas RTS ──────────
func _build_skirmish_modal() -> void:
	_skirmish_modal = _create_base_modal("ESCARAMUÇA — UM JOGADOR", 1080, 620)
	var content: VBoxContainer = _skirmish_modal.get_node("VBox/Content") as VBoxContainer

	# ══════════════════════════════════════════════════════════════════════════
	# PÁGINA 1: PANTEÃO & DEUSES MAIORES
	# ══════════════════════════════════════════════════════════════════════════
	var page1 := HBoxContainer.new()
	page1.name = "Page1Gods"
	page1.custom_minimum_size = Vector2(1040, 480)
	page1.add_theme_constant_override("separation", 18)
	content.add_child(page1)

	var p1_left := PanelContainer.new()
	p1_left.custom_minimum_size = Vector2(560, 480)
	p1_left.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.06, 0.04, 0.94), 6))
	page1.add_child(p1_left)

	var p1_vbox := VBoxContainer.new()
	p1_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p1_vbox.add_theme_constant_override("separation", 14)
	p1_left.add_child(p1_vbox)

	p1_vbox.add_child(_make_section_title("1. ESCOLHA SEU PANTEÃO"))
	var p_grid := GridContainer.new()
	p_grid.columns = 2
	p_grid.add_theme_constant_override("h_separation", 10)
	p_grid.add_theme_constant_override("v_separation", 10)
	p1_vbox.add_child(p_grid)

	var opt_btn: Button = null
	for pid in PantheonCatalog.PANTHEON_ORDER:
		var p_data: Dictionary = PantheonCatalog.get_pantheon(pid)
		opt_btn = Button.new()
		opt_btn.text = "%s" % p_data.get("name", pid)
		opt_btn.custom_minimum_size = Vector2(255, 44)
		opt_btn.add_theme_font_size_override("font_size", 14)
		opt_btn.pressed.connect(func() -> void: _select_pantheon(pid))
		p_grid.add_child(opt_btn)
		_pantheon_buttons[pid] = opt_btn

	p1_vbox.add_child(_make_section_title("2. ESCOLHA SEU DEUS MAIOR"))
	_major_gods_container = HBoxContainer.new()
	_major_gods_container.alignment = BoxContainer.ALIGNMENT_BEGIN
	_major_gods_container.add_theme_constant_override("separation", 10)
	p1_vbox.add_child(_major_gods_container)

	# Coluna Direita Página 1: Card do Deus Maior
	var p1_right := PanelContainer.new()
	p1_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p1_right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p1_right.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.15, 0.96), 10))
	page1.add_child(p1_right)

	var god_scroll := ScrollContainer.new()
	god_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	god_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	god_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	p1_right.add_child(god_scroll)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 8)
	god_scroll.add_child(right_vbox)

	_preview_pantheon_tag_lbl = Label.new()
	_preview_pantheon_tag_lbl.text = "[ CIVILIZAÇÃO GREGA ]"
	_preview_pantheon_tag_lbl.add_theme_font_size_override("font_size", 12)
	_preview_pantheon_tag_lbl.add_theme_color_override("font_color", Color("#d4af37"))
	right_vbox.add_child(_preview_pantheon_tag_lbl)

	_preview_god_name_lbl = Label.new()
	_preview_god_name_lbl.add_theme_font_size_override("font_size", 22)
	_preview_god_name_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
	right_vbox.add_child(_preview_god_name_lbl)

	var portrait_frame := PanelContainer.new()
	portrait_frame.custom_minimum_size = Vector2(430, 220)
	portrait_frame.clip_contents = true
	portrait_frame.add_theme_stylebox_override("panel", _make_frame_style(Color(0.85, 0.70, 0.25, 0.90), 8, 2))
	right_vbox.add_child(portrait_frame)

	_preview_god_portrait_rect = TextureRect.new()
	_preview_god_portrait_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_god_portrait_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_god_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_god_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_frame.add_child(_preview_god_portrait_rect)

	_preview_god_title_lbl = Label.new()
	_preview_god_title_lbl.add_theme_font_size_override("font_size", 12)
	_preview_god_title_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	right_vbox.add_child(_preview_god_title_lbl)

	_preview_god_lore_lbl = Label.new()
	_preview_god_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_god_lore_lbl.add_theme_font_size_override("font_size", 12)
	_preview_god_lore_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	right_vbox.add_child(_preview_god_lore_lbl)

	var bonus_title := Label.new()
	bonus_title.text = "Bênçãos & Vantagens Divinas:"
	bonus_title.add_theme_font_size_override("font_size", 12)
	bonus_title.add_theme_color_override("font_color", Color("#e5c158"))
	right_vbox.add_child(bonus_title)

	_preview_god_bonus_vbox = VBoxContainer.new()
	_preview_god_bonus_vbox.add_theme_constant_override("separation", 3)
	right_vbox.add_child(_preview_god_bonus_vbox)

	var power_title := Label.new()
	power_title.text = "Poder Divino Primordial:"
	power_title.add_theme_font_size_override("font_size", 12)
	power_title.add_theme_color_override("font_color", Color("#38bdf8"))
	right_vbox.add_child(power_title)

	_preview_god_power_lbl = Label.new()
	_preview_god_power_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_god_power_lbl.add_theme_font_size_override("font_size", 12)
	_preview_god_power_lbl.add_theme_color_override("font_color", Color("#7dd3fc"))
	right_vbox.add_child(_preview_god_power_lbl)

	# ══════════════════════════════════════════════════════════════════════════
	# PÁGINA 2: REGRAS DA PARTIDA & PREVIEW DO MAPA
	# ══════════════════════════════════════════════════════════════════════════
	var page2 := HBoxContainer.new()
	page2.name = "Page2Rules"
	page2.visible = false
	page2.custom_minimum_size = Vector2(1040, 480)
	page2.add_theme_constant_override("separation", 18)
	content.add_child(page2)

	var p2_left := PanelContainer.new()
	p2_left.custom_minimum_size = Vector2(560, 480)
	p2_left.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.10, 0.14, 0.92), 10))
	page2.add_child(p2_left)

	var s_vbox := VBoxContainer.new()
	s_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_vbox.add_theme_constant_override("separation", 14)
	p2_left.add_child(s_vbox)

	s_vbox.add_child(_make_section_title("REGRAS DA PARTIDA & MAPA"))
	var cfg_grid := GridContainer.new()
	cfg_grid.columns = 2
	cfg_grid.add_theme_constant_override("h_separation", 16)
	cfg_grid.add_theme_constant_override("v_separation", 14)
	s_vbox.add_child(cfg_grid)

	# Oponente IA
	var rival_box := VBoxContainer.new()
	rival_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var r_lbl := Label.new()
	r_lbl.text = "Oponente (IA)"
	r_lbl.add_theme_font_size_override("font_size", 13)
	r_lbl.add_theme_color_override("font_color", Color("#d4af37"))
	rival_box.add_child(r_lbl)
	var rival_opt := OptionButton.new()
	rival_opt.custom_minimum_size = Vector2(250, 40)
	var rival_ids: Array[String] = ["random", "greek", "egyptian", "norse", "atlantean", "chinese"]
	var rival_labels: Array[String] = ["Aleatório", "Grego", "Egípcio", "Nórdico", "Atlante", "Chinês"]
	for i in range(rival_ids.size()):
		rival_opt.add_item(rival_labels[i])
	rival_opt.item_selected.connect(func(idx: int) -> void: _select_rival_pantheon(rival_ids[idx]))
	rival_box.add_child(rival_opt)
	cfg_grid.add_child(rival_box)

	# Dificuldade
	var diff_box := VBoxContainer.new()
	diff_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var d_lbl_t := Label.new()
	d_lbl_t.text = "Dificuldade"
	d_lbl_t.add_theme_font_size_override("font_size", 13)
	d_lbl_t.add_theme_color_override("font_color", Color("#d4af37"))
	diff_box.add_child(d_lbl_t)
	var diff_opt := OptionButton.new()
	diff_opt.custom_minimum_size = Vector2(250, 40)
	var diff_ids: Array[String] = ["easy", "normal", "hard"]
	for did in diff_ids:
		var d_data: Dictionary = PantheonCatalog.get_ai_difficulty(did)
		diff_opt.add_item("%s (%s)" % [d_data.get("name", did), d_data.get("label", "")])
	diff_opt.select(1)
	diff_opt.item_selected.connect(func(idx: int) -> void: _select_difficulty(diff_ids[idx]))
	diff_box.add_child(diff_opt)
	cfg_grid.add_child(diff_box)

	# Mapa
	var map_box := VBoxContainer.new()
	map_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var m_lbl := Label.new()
	m_lbl.text = "Mapa"
	m_lbl.add_theme_font_size_override("font_size", 13)
	m_lbl.add_theme_color_override("font_color", Color("#d4af37"))
	map_box.add_child(m_lbl)
	var map_opt := OptionButton.new()
	map_opt.custom_minimum_size = Vector2(250, 40)
	var map_ids: Array[String] = []
	for mid: String in AomRandomMapCatalog.get_order():
		map_ids.append(mid)
		var m_data: Dictionary = AomRandomMapCatalog.get_map(mid)
		map_opt.add_item("%s %s" % [m_data.get("icon", ""), m_data.get("name", mid)])
	map_opt.item_selected.connect(func(idx: int) -> void: _select_random_map(map_ids[idx]))
	map_box.add_child(map_opt)
	cfg_grid.add_child(map_box)

	# Tamanho do Mapa
	var size_box := VBoxContainer.new()
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sz_lbl := Label.new()
	sz_lbl.text = "Tamanho do Mapa"
	sz_lbl.add_theme_font_size_override("font_size", 13)
	sz_lbl.add_theme_color_override("font_color", Color("#d4af37"))
	size_box.add_child(sz_lbl)
	var size_opt := OptionButton.new()
	size_opt.custom_minimum_size = Vector2(250, 40)
	var size_ids: Array[String] = []
	for ms_id in PantheonCatalog.MAP_SIZE_ORDER:
		size_ids.append(ms_id)
		var ms_data: Dictionary = PantheonCatalog.get_map_size(ms_id)
		size_opt.add_item(" %s" % ms_data.get("name", ms_id))
	size_opt.select(1)
	size_opt.item_selected.connect(func(idx: int) -> void: _select_map_size(size_ids[idx]))
	size_box.add_child(size_opt)
	cfg_grid.add_child(size_box)

	# Recursos Iniciais
	var res_box := VBoxContainer.new()
	res_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var res_lbl_t := Label.new()
	res_lbl_t.text = "Recursos Iniciais"
	res_lbl_t.add_theme_font_size_override("font_size", 13)
	res_lbl_t.add_theme_color_override("font_color", Color("#d4af37"))
	res_box.add_child(res_lbl_t)
	var res_opt := OptionButton.new()
	res_opt.custom_minimum_size = Vector2(250, 40)
	var res_ids: Array[String] = ["standard", "abundant", "deathmatch"]
	for lbl in ["Padrão", "Abundante (+800)", "Deathmatch (10.000)"]:
		res_opt.add_item(lbl)
	res_opt.item_selected.connect(func(idx: int) -> void: _select_resources(res_ids[idx]))
	res_box.add_child(res_opt)
	cfg_grid.add_child(res_box)

	# Era Inicial + Vitória
	var age_box := VBoxContainer.new()
	age_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var age_lbl := Label.new()
	age_lbl.text = "Era Inicial & Vitória"
	age_lbl.add_theme_font_size_override("font_size", 13)
	age_lbl.add_theme_color_override("font_color", Color("#d4af37"))
	age_box.add_child(age_lbl)
	var av_row := HBoxContainer.new()
	av_row.add_theme_constant_override("separation", 8)
	age_box.add_child(av_row)
	var age_opt := OptionButton.new()
	age_opt.custom_minimum_size = Vector2(121, 40)
	var age_vals: Array[int] = [1, 2, 3, 5]
	for albl in ["I • Arcaica", "II • Clássica", "III • Heroica", "V • Divina"]:
		age_opt.add_item(albl)
	age_opt.item_selected.connect(func(idx: int) -> void: _select_starting_age(age_vals[idx]))
	av_row.add_child(age_opt)

	var vic_opt := OptionButton.new()
	vic_opt.custom_minimum_size = Vector2(121, 40)
	var vic_ids: Array[String] = ["conquest", "wonder", "regicide"]
	for vlbl in ["Conquista", "Maravilha", "Regicídio"]:
		vic_opt.add_item(vlbl)
	vic_opt.item_selected.connect(func(idx: int) -> void: _select_victory(vic_ids[idx]))
	av_row.add_child(vic_opt)
	cfg_grid.add_child(age_box)

	# Coluna Direita Página 2: Imagem e Informações do Mapa
	var p2_right := PanelContainer.new()
	p2_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p2_right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p2_right.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.15, 0.96), 10))
	page2.add_child(p2_right)

	var map_info_vbox := VBoxContainer.new()
	map_info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_info_vbox.add_theme_constant_override("separation", 10)
	p2_right.add_child(map_info_vbox)

	var biome_box_title := Label.new()
	biome_box_title.text = "CENÁRIO DE BATALHA ESCOLHIDO"
	biome_box_title.add_theme_font_size_override("font_size", 14)
	biome_box_title.add_theme_color_override("font_color", Color("#4ade80"))
	map_info_vbox.add_child(biome_box_title)

	var map_frame := PanelContainer.new()
	map_frame.custom_minimum_size = Vector2(430, 230)
	map_frame.clip_contents = true
	map_frame.add_theme_stylebox_override("panel", _make_frame_style(Color(0.29, 0.87, 0.50, 0.75), 8, 2))
	map_info_vbox.add_child(map_frame)

	_preview_map_preview_rect = TextureRect.new()
	_preview_map_preview_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_map_preview_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_map_preview_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_map_preview_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	map_frame.add_child(_preview_map_preview_rect)

	_preview_biome_desc_lbl = Label.new()
	_preview_biome_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_biome_desc_lbl.add_theme_font_size_override("font_size", 13)
	_preview_biome_desc_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	map_info_vbox.add_child(_preview_biome_desc_lbl)

	_preview_summary_lbl = Label.new()
	_preview_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_summary_lbl.add_theme_font_size_override("font_size", 12)
	_preview_summary_lbl.add_theme_color_override("font_color", Color("#38bdf8"))
	map_info_vbox.add_child(_preview_summary_lbl)

	# ── AÇÕES DA BASE DO MODAL (Navegação entre Páginas) ───────────────────
	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_row.add_theme_constant_override("separation", 20)
	content.add_child(action_row)

	var back_menu_btn := _make_action_button("VOLTAR AO MENU", false, 180, 46)
	var prev_page_btn := _make_action_button("⬅ VOLTAR (DEUSES)", false, 200, 46)
	prev_page_btn.visible = false
	var next_page_btn := _make_action_button("PRÓXIMO: REGRAS E MAPA ", true, 260, 46)
	var start_btn := _make_action_button("INICIAR BATALHA", true, 240, 46)
	start_btn.visible = false

	back_menu_btn.pressed.connect(func() -> void:
		_skirmish_modal.visible = false
		_set_main_menu_visible(true)
	)
	next_page_btn.pressed.connect(func() -> void:
		page1.visible = false
		page2.visible = true
		back_menu_btn.visible = false
		next_page_btn.visible = false
		prev_page_btn.visible = true
		start_btn.visible = true
	)
	prev_page_btn.pressed.connect(func() -> void:
		page2.visible = false
		page1.visible = true
		prev_page_btn.visible = false
		start_btn.visible = false
		back_menu_btn.visible = true
		next_page_btn.visible = true
	)
	start_btn.pressed.connect(_launch_skirmish)

	action_row.add_child(back_menu_btn)
	action_row.add_child(prev_page_btn)
	action_row.add_child(next_page_btn)
	action_row.add_child(start_btn)

	_rebuild_major_god_buttons()
	_refresh_skirmish_highlights()


func _rebuild_major_god_buttons() -> void:
	for child in _major_gods_container.get_children():
		child.queue_free()
	_major_god_buttons.clear()

	var gods_info: Dictionary = PantheonCatalog.DIVINE_GODS.get(_selected_pantheon, {})
	var majors: Array = gods_info.get("majors", [])
	if majors.is_empty():
		return

	# Garante que o deus selecionado é do panteão atual
	if not majors.has(_selected_major_god):
		_selected_major_god = majors[0]

	var count: int = majors.size()
	var god_btn_width: float = clampf(floorf((595.0 - float(count - 1) * 6.0) / float(count)), 120.0, 195.0)

	for god_id in majors:
		var god_name: String = god_id.replace("_major", "").capitalize()
		var btn := Button.new()
		btn.text = " %s" % god_name
		btn.custom_minimum_size = Vector2(god_btn_width, 40)
		btn.add_theme_font_size_override("font_size", 12)
		btn.pivot_offset = Vector2(god_btn_width * 0.5, 20.0)
		btn.pressed.connect(func() -> void:
			_selected_major_god = god_id
			var t := create_tween()
			t.tween_property(btn, "scale", Vector2(0.94, 0.94), 0.06)
			t.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.25).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
			_refresh_skirmish_highlights()
		)
		_major_gods_container.add_child(btn)
		_major_god_buttons[god_id] = btn


func _select_pantheon(pid: String) -> void:
	_selected_pantheon = pid
	_rebuild_major_god_buttons()
	_refresh_skirmish_highlights()


func _select_rival_pantheon(rid: String) -> void:
	_selected_rival_pantheon = rid
	_refresh_skirmish_highlights()


func _select_biome(bid: String) -> void:
	_selected_biome = bid
	_refresh_skirmish_highlights()


func _select_random_map(mid: String) -> void:
	_selected_random_map = mid
	var spec: Dictionary = AomRandomMapCatalog.get_map(mid)
	if not spec.is_empty():
		_selected_biome = String(spec.get("default_biome", "mediterranean"))
		if _preview_biome_desc_lbl != null:
			_preview_biome_desc_lbl.text = "%s %s [%s] — %s\n%s" % [
				spec.get("icon", ""),
				spec.get("name", mid),
				spec.get("patron_deity", "Panteão Livre"),
				spec.get("tagline", ""),
				spec.get("description", "")
			]
	for k in _map_preset_buttons.keys():
		var btn: Button = _map_preset_buttons[k]
		if is_instance_valid(btn):
			btn.modulate = Color(1.0, 0.9, 0.45, 1.0) if k == mid else Color(1.0, 1.0, 1.0, 0.85)
	_refresh_skirmish_highlights()


func _select_difficulty(did: String) -> void:
	_selected_difficulty = did
	_refresh_skirmish_highlights()


func _select_resources(res_mode: String) -> void:
	_selected_resources = res_mode
	_refresh_skirmish_highlights()


func _select_starting_age(age_val: int) -> void:
	_selected_starting_age = age_val
	_refresh_skirmish_highlights()


func _select_victory(vid: String) -> void:
	_selected_victory = vid
	_refresh_skirmish_highlights()


func _select_map_size(ms_id: String) -> void:
	_selected_map_size = ms_id
	_refresh_skirmish_highlights()


func _apply_choice_btn_state(btn: Button, selected: bool) -> void:
	if btn == null:
		return
	btn.add_theme_stylebox_override("normal", _make_btn_style(selected))
	btn.add_theme_stylebox_override("hover", _make_btn_style(selected))
	btn.add_theme_stylebox_override("pressed", _make_btn_style(true))
	var col: Color = Color("#0b0f18") if selected else Color("#e2e8f0")
	btn.add_theme_color_override("font_color", col)
	btn.add_theme_color_override("font_hover_color", col)
	btn.add_theme_color_override("font_pressed_color", Color("#0b0f18"))


func _refresh_skirmish_highlights() -> void:
	var btn: Button = null
	for pid in _pantheon_buttons:
		btn = _pantheon_buttons[pid]
		_apply_choice_btn_state(btn, pid == _selected_pantheon)

	for gid in _major_god_buttons:
		btn = _major_god_buttons[gid]
		_apply_choice_btn_state(btn, gid == _selected_major_god)

	for rid in _rival_buttons:
		btn = _rival_buttons[rid]
		_apply_choice_btn_state(btn, rid == _selected_rival_pantheon)

	for bid in _biome_buttons:
		btn = _biome_buttons[bid]
		_apply_choice_btn_state(btn, bid == _selected_biome)

	for did in _diff_buttons:
		btn = _diff_buttons[did]
		_apply_choice_btn_state(btn, did == _selected_difficulty)

	for rmode in _resource_buttons:
		btn = _resource_buttons[rmode]
		_apply_choice_btn_state(btn, rmode == _selected_resources)

	for age_val in _starting_age_buttons:
		btn = _starting_age_buttons[age_val]
		_apply_choice_btn_state(btn, age_val == _selected_starting_age)

	for vid in _victory_buttons:
		btn = _victory_buttons[vid]
		_apply_choice_btn_state(btn, vid == _selected_victory)

	for sid in _map_size_buttons:
		btn = _map_size_buttons[sid]
		_apply_choice_btn_state(btn, sid == _selected_map_size)

	# Atualiza o Card de Visualização do Deus Maior (Coluna Direita)
	var p_data: Dictionary = PantheonCatalog.get_pantheon(_selected_pantheon)
	var p_name_str: String = String(p_data.get("name", _selected_pantheon)).to_upper()
	_preview_pantheon_tag_lbl.text = "[ CIVILIZAÇÃO %s ]" % p_name_str

	var god_profile: Dictionary = MAJOR_GOD_PROFILES.get(_selected_major_god, {})
	if god_profile.is_empty():
		var god_display: String = _selected_major_god.replace("_major", "").capitalize()
		_preview_god_name_lbl.text = " %s" % god_display
		_preview_god_title_lbl.text = "Divindade Patrona"
		_preview_god_lore_lbl.text = "Deus maior consagrado a guiar sua civilização rumo à glória."
		_preview_god_power_lbl.text = "Poder Divino Primordial"
	else:
		_preview_god_name_lbl.text = god_profile.get("name", "")
		_preview_god_title_lbl.text = god_profile.get("title", "")
		_preview_god_lore_lbl.text = god_profile.get("lore", "")
		_preview_god_power_lbl.text = god_profile.get("power", "")

		for child in _preview_god_bonus_vbox.get_children():
			child.queue_free()

		for bonus in god_profile.get("bonuses", []):
			var b_lbl := Label.new()
			b_lbl.text = "• %s" % bonus
			b_lbl.add_theme_font_size_override("font_size", 11)
			b_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
			_preview_god_bonus_vbox.add_child(b_lbl)

	# Carrega e exibe o retrato ilustrado do Deus Maior com efeito de transição
	if _preview_god_portrait_rect:
		var portrait_path := "res://assets/ui/portraits/%s.jpg" % _selected_major_god
		var god_tex: Texture2D = _load_ui_texture(portrait_path)
		if god_tex:
			_preview_god_portrait_rect.texture = god_tex
			_preview_god_portrait_rect.modulate = Color(1.0, 1.0, 1.0, 0.3)
			_preview_god_portrait_rect.pivot_offset = Vector2(181.0, 83.0)
			_preview_god_portrait_rect.scale = Vector2(0.97, 0.97)
			var p_tween := create_tween().set_parallel(true)
			p_tween.tween_property(_preview_god_portrait_rect, "modulate", Color.WHITE, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			p_tween.tween_property(_preview_god_portrait_rect, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)

	# Atualiza o preview do mapa autoral selecionado
	var m_spec: Dictionary = AomRandomMapCatalog.get_map(_selected_random_map)
	if not m_spec.is_empty():
		_preview_biome_desc_lbl.text = "%s %s [%s] — %s\n%s" % [
			m_spec.get("icon", ""),
			m_spec.get("name", _selected_random_map),
			m_spec.get("patron_deity", "Panteão Livre"),
			m_spec.get("tagline", ""),
			m_spec.get("description", "")
		]
	for mk in _map_preset_buttons.keys():
		var m_btn: Button = _map_preset_buttons[mk]
		if is_instance_valid(m_btn):
			m_btn.modulate = Color(1.0, 0.9, 0.45, 1.0) if mk == _selected_random_map else Color(1.0, 1.0, 1.0, 0.85)

	# Carrega e exibe a vinheta panorâmica do bioma/mapa
	if _preview_map_preview_rect:
		var candidate_paths: Array[String] = [
			"res://assets/ui/maps/%s.jpg" % _selected_biome,
			"res://assets/ui/maps/olympus_tactical_map_%s.png" % _selected_biome,
			"res://assets/ui/maps/%s.png" % _selected_biome,
			"res://assets/ui/maps/olympus_tactical_map_megarandom.png"
		]
		var map_tex: Texture2D = null
		for mp in candidate_paths:
			map_tex = _load_ui_texture(mp)
			if map_tex != null:
				break
		if map_tex != null:
			_preview_map_preview_rect.texture = map_tex
			_preview_map_preview_rect.modulate = Color(1.0, 1.0, 1.0, 0.4)
			var m_tween := create_tween()
			m_tween.tween_property(_preview_map_preview_rect, "modulate", Color.WHITE, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Resumo da configuração selecionada
	var rival_str: String = "Aleatório"
	if _selected_rival_pantheon != "random":
		var rp_data: Dictionary = PantheonCatalog.get_pantheon(_selected_rival_pantheon)
		rival_str = String(rp_data.get("name", _selected_rival_pantheon))

	var res_str: String = "Padrão"
	if _selected_resources == "abundant": res_str = "Abundante"
	elif _selected_resources == "deathmatch": res_str = "Deathmatch"

	var vic_str: String = "Conquista"
	if _selected_victory == "wonder": vic_str = "Maravilha"
	elif _selected_victory == "regicide": vic_str = "Regicídio"

	var ms_data: Dictionary = PantheonCatalog.get_map_size(_selected_map_size)
	var map_str: String = String(ms_data.get("short_name", _selected_map_size))

	_preview_summary_lbl.text = "IA: %s | Rival: %s | Mapa: %s | Recursos: %s | Era: T%d | Vitória: %s" % [
		_selected_difficulty.capitalize(),
		rival_str,
		map_str,
		res_str,
		_selected_starting_age,
		vic_str
	]



# ── Submenu 2: Campanha Mitológica ──────────────────────────────────────────
func _build_campaign_modal() -> void:
	_campaign_modal = _create_base_modal("MODO CAMPANHA MITOLÓGICA", 880, 580)
	var content: VBoxContainer = _campaign_modal.get_node("VBox/Content") as VBoxContainer

	# Linha de Capítulos
	var c_row := HBoxContainer.new()
	c_row.alignment = BoxContainer.ALIGNMENT_CENTER
	c_row.add_theme_constant_override("separation", 6)
	content.add_child(c_row)

	var chapter_order: Array = ["olympus_dawn", "nile_eclipse", "midgard_frost", "atlantis_rise", "erebus_reckoning"]
	var completed_chapters: Array = []
	var profile: Node = get_node_or_null("/root/OlympusProfileManager")
	if profile != null and profile.get("completed_campaign_chapters") is Array:
		completed_chapters = profile.get("completed_campaign_chapters")
	for chapter_index: int in chapter_order.size():
		var cid: String = chapter_order[chapter_index]
		var ch_btn := Button.new()
		var chapter_text: String = ""
		if cid == "olympus_dawn": chapter_text = "Cap. I\n(Olimpo)"
		elif cid == "nile_eclipse": chapter_text = "Cap. II\n(Nilo)"
		elif cid == "midgard_frost": chapter_text = "Cap. III\n(Midgard)"
		elif cid == "atlantis_rise": chapter_text = "Cap. IV\n(Atlântida)"
		elif cid == "erebus_reckoning": chapter_text = "Cap. V\n(Érebo)"
		ch_btn.text = chapter_text + ("\n✓ CONCLUÍDO" if completed_chapters.has(cid) else "")
		var locked: bool = chapter_index > 0 and not completed_chapters.has(chapter_order[chapter_index - 1])
		ch_btn.disabled = locked
		ch_btn.tooltip_text = "Concluído — jogar novamente" if completed_chapters.has(cid) else ("Bloqueado — conclua o capítulo anterior" if locked else "Selecionar capítulo")
		ch_btn.set_meta("completed", completed_chapters.has(cid))
		ch_btn.custom_minimum_size = Vector2(150, 48)
		ch_btn.add_theme_font_size_override("font_size", 12)
		ch_btn.pressed.connect(func() -> void: _select_chapter(cid))
		c_row.add_child(ch_btn)
		_chapter_buttons[cid] = ch_btn

	# Painel de Detalhes do Capítulo
	var detail_panel := PanelContainer.new()
	detail_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.15, 0.92), 8))
	content.add_child(detail_panel)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 8)
	detail_panel.add_child(detail_vbox)

	_chapter_title_lbl = Label.new()
	_chapter_title_lbl.add_theme_font_size_override("font_size", 16)
	_chapter_title_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
	detail_vbox.add_child(_chapter_title_lbl)

	_chapter_briefing_lbl = Label.new()
	_chapter_briefing_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chapter_briefing_lbl.add_theme_font_size_override("font_size", 13)
	_chapter_briefing_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	detail_vbox.add_child(_chapter_briefing_lbl)

	var obj_head := Label.new()
	obj_head.text = "Objetivos Principais & Secundários:"
	obj_head.add_theme_font_size_override("font_size", 12)
	obj_head.add_theme_color_override("font_color", Color("#94a3b8"))
	detail_vbox.add_child(obj_head)

	_chapter_objectives_vbox = VBoxContainer.new()
	_chapter_objectives_vbox.add_theme_constant_override("separation", 4)
	detail_vbox.add_child(_chapter_objectives_vbox)

	# Dificuldade da Campanha
	content.add_child(_make_section_title("DIFICULDADE NARRATIVA:"))
	var diff_row := HBoxContainer.new()
	diff_row.alignment = BoxContainer.ALIGNMENT_CENTER
	diff_row.add_theme_constant_override("separation", 10)
	content.add_child(diff_row)

	var c_diffs: Dictionary = {
		"easy": "Modo História",
		"normal": "Moderado",
		"hard": "Heroico"
	}
	for diff_id in c_diffs:
		var diff_btn := Button.new()
		diff_btn.text = c_diffs[diff_id]
		diff_btn.custom_minimum_size = Vector2(170, 38)
		diff_btn.add_theme_font_size_override("font_size", 12)
		diff_btn.pressed.connect(func() -> void:
			_selected_campaign_diff = diff_id
			for k in _campaign_diff_buttons:
				_campaign_diff_buttons[k].add_theme_stylebox_override("normal", _make_btn_style(k == diff_id))
		)
		diff_row.add_child(diff_btn)
		_campaign_diff_buttons[diff_id] = diff_btn

	# Ações
	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	action_row.add_theme_constant_override("separation", 18)
	content.add_child(action_row)

	var play_cap_btn := _make_action_button("INICIAR CAPÍTULO", true, 240, 50)
	play_cap_btn.pressed.connect(_launch_campaign)
	action_row.add_child(play_cap_btn)

	var back_btn := _make_action_button("VOLTAR", false, 150, 50)
	back_btn.pressed.connect(func() -> void: _campaign_modal.visible = false; _set_main_menu_visible(true))
	action_row.add_child(back_btn)

	_select_chapter(_selected_chapter)
	if _campaign_diff_buttons.has("normal"):
		_campaign_diff_buttons["normal"].add_theme_stylebox_override("normal", _make_btn_style(true))


func _select_chapter(cid: String) -> void:
	_selected_chapter = cid
	for k in _chapter_buttons:
		var btn: Button = _chapter_buttons[k]
		btn.add_theme_stylebox_override("normal", _make_btn_style(k == cid))
		btn.add_theme_color_override("font_color", Color("#86efac") if bool(btn.get_meta("completed", false)) else Color("#e2e8f0"))

	var ch: Dictionary = CampaignManager.get_chapter(cid)
	var profile: Node = get_node_or_null("/root/OlympusProfileManager")
	var completed: bool = profile != null and profile.get("completed_campaign_chapters") is Array and profile.get("completed_campaign_chapters").has(cid)
	_chapter_title_lbl.text = "%s  ✓ CONCLUÍDA" % ch.get("title", cid) if completed else ch.get("title", cid)
	_chapter_title_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 16, Color("#f6e08b"), 2)
	_chapter_briefing_lbl.text = ch.get("briefing", "")
	if completed:
		_chapter_briefing_lbl.text += "\n\nCampanha concluída — disponível para rejogar."
	_chapter_briefing_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.LORE, 13, Color("#e2e8f0"))

	for child in _chapter_objectives_vbox.get_children():
		child.queue_free()

	for obj in ch.get("objectives", []):
		var lbl := Label.new()
		lbl.text = "• %s" % obj.get("label", "")
		lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 12, Color("#fde047"), 1)
		_chapter_objectives_vbox.add_child(lbl)


# ── Submenu 3: Multiplayer Local LAN ────────────────────────────────────────
func _build_multiplayer_modal() -> void:
	_multiplayer_modal = _create_base_modal("MULTIPLAYER LOCAL (WI-FI / LAN)", 800, 560)
	var content: VBoxContainer = _multiplayer_modal.get_node("VBox/Content") as VBoxContainer

	var name_box := HBoxContainer.new()
	name_box.alignment = BoxContainer.ALIGNMENT_CENTER
	name_box.add_theme_constant_override("separation", 12)
	content.add_child(name_box)

	var name_lbl := Label.new()
	name_lbl.text = "Nome de Comandante:"
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_box.add_child(name_lbl)

	_mp_player_name_edit = LineEdit.new()
	_mp_player_name_edit.text = "Comandante Olimpo"
	_mp_player_name_edit.custom_minimum_size = Vector2(240, 40)
	name_box.add_child(_mp_player_name_edit)

	var host_join_row := HBoxContainer.new()
	host_join_row.alignment = BoxContainer.ALIGNMENT_CENTER
	host_join_row.add_theme_constant_override("separation", 14)
	content.add_child(host_join_row)

	var host_btn := _make_action_button("CRIAR SALA (HOST)", true, 220, 46)
	host_btn.pressed.connect(_host_lan_match)
	host_join_row.add_child(host_btn)

	var scan_btn := _make_action_button("BUSCAR SALAS NA LAN", false, 220, 46)
	scan_btn.pressed.connect(_scan_lan_matches)
	host_join_row.add_child(scan_btn)

	# Conexão direta por IP
	var direct_ip_row := HBoxContainer.new()
	direct_ip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	direct_ip_row.add_theme_constant_override("separation", 10)
	content.add_child(direct_ip_row)

	var ip_lbl := Label.new()
	ip_lbl.text = "IP Direto:"
	ip_lbl.add_theme_font_size_override("font_size", 12)
	direct_ip_row.add_child(ip_lbl)

	_mp_ip_edit = LineEdit.new()
	_mp_ip_edit.placeholder_text = "192.168.1.100"
	_mp_ip_edit.custom_minimum_size = Vector2(180, 36)
	direct_ip_row.add_child(_mp_ip_edit)

	var connect_ip_btn := _make_action_button("Conectar", false, 110, 36)
	connect_ip_btn.pressed.connect(func() -> void:
		var target_ip: String = _mp_ip_edit.text.strip_edges()
		if not target_ip.is_empty():
			_mp_status_lbl.text = "Conectando diretamente ao IP %s..." % target_ip
			MultiplayerManager.join_game(target_ip)
	)
	direct_ip_row.add_child(connect_ip_btn)

	_mp_status_lbl = Label.new()
	_mp_status_lbl.text = "Status: Aguardando ação (Conecte os dispositivos no mesmo Wi-Fi)"
	_mp_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mp_status_lbl.add_theme_font_size_override("font_size", 12)
	_mp_status_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	content.add_child(_mp_status_lbl)

	var list_scroll := ScrollContainer.new()
	list_scroll.custom_minimum_size = Vector2(0, 150)
	content.add_child(list_scroll)

	_mp_server_list_vbox = VBoxContainer.new()
	_mp_server_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mp_server_list_vbox.add_theme_constant_override("separation", 8)
	list_scroll.add_child(_mp_server_list_vbox)

	var back_btn := _make_action_button("VOLTAR AO MENU", false, 180, 46)
	back_btn.pressed.connect(func() -> void: _multiplayer_modal.visible = false; _set_main_menu_visible(true))
	content.add_child(back_btn)


# ── Submenu 4: Compêndio Mitológico (Códice do Olimpo) ────────────────────────
func _build_compendium_modal() -> void:
	_compendium_modal = _create_base_modal("CÓDICE DO OLIMPO & ENCICLOPÉDIA MITOLÓGICA", 980, 640)
	var content: VBoxContainer = _compendium_modal.get_node("VBox/Content") as VBoxContainer

	# Abas do Códice (8 Categorias)
	var tab_scroll := ScrollContainer.new()
	tab_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	tab_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tab_scroll.custom_minimum_size = Vector2(940, 44)
	content.add_child(tab_scroll)

	var tab_row := HBoxContainer.new()
	tab_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	tab_row.add_theme_constant_override("separation", 6)
	tab_scroll.add_child(tab_row)

	var tabs: Dictionary = {
		"gods": "Deuses",
		"myth_units": "Míticas",
		"heroes": "Heróis",
		"military": "Exércitos",
		"civilizations": "Civilizações",
		"buildings": "Edificações",
		"techs": "Tecnologias",
		"mechanics": "Regras & Eras"
	}

	for tab_id in tabs:
		var btn := Button.new()
		btn.text = tabs[tab_id]
		btn.custom_minimum_size = Vector2(115, 38)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(func() -> void: _select_compendium_tab(tab_id))
		tab_row.add_child(btn)
		_compendium_tab_buttons[tab_id] = btn

	# Barra de Pesquisa Rápida em Tempo Real
	_compendium_search_edit = LineEdit.new()
	_compendium_search_edit.placeholder_text = "Pesquisar em mais de 800 verbetes por nome, criatura, bênção divina ou poder..."
	_compendium_search_edit.custom_minimum_size = Vector2(940, 36)
	_compendium_search_edit.add_theme_font_size_override("font_size", 12)
	_compendium_search_edit.text_changed.connect(_on_compendium_search_changed)
	content.add_child(_compendium_search_edit)

	# Layout Dividido: Lista à esquerda + Detalhes à direita
	var split_box := HBoxContainer.new()
	split_box.custom_minimum_size = Vector2(940, 430)
	split_box.add_theme_constant_override("separation", 14)
	content.add_child(split_box)

	# Lista de Itens (Coluna Esquerda)
	var list_panel := PanelContainer.new()
	list_panel.custom_minimum_size = Vector2(320, 430)
	list_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.05, 0.07, 0.12, 0.9), 8))
	split_box.add_child(list_panel)

	var list_scroll := ScrollContainer.new()
	list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.add_child(list_scroll)

	_compendium_list_vbox = VBoxContainer.new()
	_compendium_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_compendium_list_vbox.add_theme_constant_override("separation", 4)
	list_scroll.add_child(_compendium_list_vbox)

	# Ficha Técnica Detalhada (Coluna Direita)
	var sheet_panel := PanelContainer.new()
	sheet_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.10, 0.16, 0.94), 8))
	split_box.add_child(sheet_panel)

	var sheet_vbox := VBoxContainer.new()
	sheet_vbox.add_theme_constant_override("separation", 8)
	sheet_panel.add_child(sheet_vbox)

	_compendium_title_lbl = Label.new()
	_compendium_title_lbl.add_theme_font_size_override("font_size", 18)
	_compendium_title_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
	sheet_vbox.add_child(_compendium_title_lbl)

	_compendium_category_lbl = Label.new()
	_compendium_category_lbl.add_theme_font_size_override("font_size", 11)
	_compendium_category_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	sheet_vbox.add_child(_compendium_category_lbl)

	_compendium_special_lbl = Label.new()
	_compendium_special_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_compendium_special_lbl.add_theme_font_size_override("font_size", 12)
	_compendium_special_lbl.add_theme_color_override("font_color", Color("#38bdf8"))
	sheet_vbox.add_child(_compendium_special_lbl)

	# Scroll de Lore Mitológico e Histórico
	var lore_scroll := ScrollContainer.new()
	lore_scroll.custom_minimum_size = Vector2(0, 180)
	lore_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet_vbox.add_child(lore_scroll)

	_compendium_lore_lbl = Label.new()
	_compendium_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_compendium_lore_lbl.add_theme_font_size_override("font_size", 12)
	_compendium_lore_lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
	_compendium_lore_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lore_scroll.add_child(_compendium_lore_lbl)

	var stat_title := Label.new()
	stat_title.text = "Atributos, Origem & Detalhes:"
	stat_title.add_theme_font_size_override("font_size", 11)
	stat_title.add_theme_color_override("font_color", Color("#d4af37"))
	sheet_vbox.add_child(stat_title)

	var stats_scroll := ScrollContainer.new()
	stats_scroll.custom_minimum_size = Vector2(0, 80)
	stats_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sheet_vbox.add_child(stats_scroll)

	_compendium_stats_vbox = VBoxContainer.new()
	_compendium_stats_vbox.add_theme_constant_override("separation", 3)
	stats_scroll.add_child(_compendium_stats_vbox)

	# Botão Voltar
	var back_btn := _make_action_button("VOLTAR AO MENU PRINCIPAL", false, 240, 42)
	back_btn.pressed.connect(func() -> void: _compendium_modal.visible = false; _set_main_menu_visible(true))
	content.add_child(back_btn)

	_select_compendium_tab("gods")


func _select_compendium_tab(tab_id: String) -> void:
	_compendium_tab = tab_id
	for k in _compendium_tab_buttons:
		_compendium_tab_buttons[k].add_theme_stylebox_override("normal", _make_btn_style(k == tab_id))

	if _compendium_search_edit != null:
		_compendium_search_edit.text = ""

	_compendium_current_items = _get_compendium_items_for_tab(tab_id)
	_populate_compendium_list(_compendium_current_items)


func _on_compendium_search_changed(query: String) -> void:
	var q := query.to_lower().strip_edges()
	if q.is_empty():
		_populate_compendium_list(_compendium_current_items)
		return

	var filtered: Array = []
	for item in _compendium_current_items:
		var name_str: String = String(item.get("name", "")).to_lower()
		var lore_str: String = String(item.get("lore", "")).to_lower()
		if q in name_str or q in lore_str:
			filtered.append(item)

	_populate_compendium_list(filtered)


func _populate_compendium_list(items: Array) -> void:
	for child in _compendium_list_vbox.get_children():
		child.queue_free()
	_compendium_item_buttons.clear()

	for item_data in items:
		var i_id: String = item_data.get("id", "")
		var i_name: String = item_data.get("name", i_id)
		var btn := Button.new()
		btn.text = i_name
		btn.custom_minimum_size = Vector2(290, 34)
		btn.add_theme_font_size_override("font_size", 11)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void: _show_compendium_item(item_data))
		_compendium_list_vbox.add_child(btn)
		_compendium_item_buttons[i_id] = btn

	if not items.is_empty():
		_show_compendium_item(items[0])
	else:
		_compendium_title_lbl.text = "Nenhum resultado"
		_compendium_category_lbl.text = ""
		_compendium_lore_lbl.text = "Nenhum verbete encontrado para a pesquisa informada."
		_compendium_special_lbl.text = ""
		for child in _compendium_stats_vbox.get_children():
			child.queue_free()


func _show_compendium_item(data: Dictionary) -> void:
	_compendium_title_lbl.text = data.get("name", "")
	_compendium_category_lbl.text = data.get("category", "")
	_compendium_lore_lbl.text = data.get("lore", "")

	for child in _compendium_stats_vbox.get_children():
		child.queue_free()

	for stat in data.get("stats", []):
		var lbl := Label.new()
		lbl.text = "• %s" % stat
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		_compendium_stats_vbox.add_child(lbl)

	var spec: String = data.get("special", "")
	_compendium_special_lbl.text = "Habilidade / Poder Especial: %s" % spec if not spec.is_empty() else ""


func _get_compendium_items_for_tab(tab_id: String) -> Array:
	var list: Array = []
	var category_key: String = tab_id
	match tab_id:
		"military": category_key = "units_military"
		"myth_units": category_key = "units_myth"

	var raw_entries: Array = []
	var codex_node: Node = get_node_or_null("/root/OlympusCodex")
	if codex_node != null:
		raw_entries = codex_node.get_entries_by_category(category_key)

	for entry in raw_entries:
		var meta: Dictionary = entry.get("metadata", {})
		var stats_list: Array = []
		for k in meta:
			stats_list.append("%s: %s" % [String(k).capitalize(), meta[k]])

		var pantheon_name: String = String(entry.get("pantheon", "geral")).capitalize()
		var p_icon := ""
		match entry.get("pantheon", ""):
			"greek": p_icon = ""
			"egyptian": p_icon = ""
			"norse": p_icon = ""
			"atlantean": p_icon = ""
			"chinese": p_icon = ""

		var item: Dictionary = {
			"id": entry.get("id", ""),
			"name": "%s %s" % [p_icon, entry.get("title", "")],
			"category": "Panteão %s · %s" % [pantheon_name, String(entry.get("category", "")).replace("_", " ").capitalize()],
			"lore": entry.get("lore", entry.get("summary", "")),
			"stats": stats_list,
			"special": meta.get("ataque especial", meta.get("poder divino", ""))
		}
		list.append(item)

	return list


# ── Submenu 5: Configurações & Gráficos ──────────────────────────────────────
func _build_settings_modal() -> void:
	_settings_modal = _create_base_modal("CONFIGURAÇÕES & PERFORMANCE MOBILE", 800, 620)
	var content: VBoxContainer = _settings_modal.get_node("VBox/Content") as VBoxContainer

	# Áudio - Sliders Independentes
	content.add_child(_make_section_title("ÁUDIO E VOLUMES INDEPENDENTES:"))
	var audio_grid := GridContainer.new()
	audio_grid.columns = 3
	audio_grid.add_theme_constant_override("h_separation", 16)
	audio_grid.add_theme_constant_override("v_separation", 8)
	content.add_child(audio_grid)

	# 1. Master
	var m_lbl := Label.new()
	m_lbl.text = "Volume Geral:"
	audio_grid.add_child(m_lbl)
	_vol_master_slider = HSlider.new()
	_vol_master_slider.min_value = 0.0
	_vol_master_slider.max_value = 100.0
	_vol_master_slider.value = 85.0
	_vol_master_slider.custom_minimum_size = Vector2(240, 24)
	_vol_master_slider.value_changed.connect(func(val: float) -> void:
		_vol_master_val_lbl.text = "%d%%" % int(val)
	)
	audio_grid.add_child(_vol_master_slider)
	_vol_master_val_lbl = Label.new()
	_vol_master_val_lbl.text = "85%"
	audio_grid.add_child(_vol_master_val_lbl)

	# 2. Música
	var mus_lbl := Label.new()
	mus_lbl.text = "Música Mitológica:"
	audio_grid.add_child(mus_lbl)
	_vol_music_slider = HSlider.new()
	_vol_music_slider.min_value = 0.0
	_vol_music_slider.max_value = 100.0
	_vol_music_slider.value = 75.0
	_vol_music_slider.custom_minimum_size = Vector2(240, 24)
	_vol_music_slider.value_changed.connect(func(val: float) -> void:
		_vol_music_val_lbl.text = "%d%%" % int(val)
	)
	audio_grid.add_child(_vol_music_slider)
	_vol_music_val_lbl = Label.new()
	_vol_music_val_lbl.text = "75%"
	audio_grid.add_child(_vol_music_val_lbl)

	# 3. SFX
	var sfx_lbl := Label.new()
	sfx_lbl.text = "Efeitos & Combate:"
	audio_grid.add_child(sfx_lbl)
	_vol_sfx_slider = HSlider.new()
	_vol_sfx_slider.min_value = 0.0
	_vol_sfx_slider.max_value = 100.0
	_vol_sfx_slider.value = 90.0
	_vol_sfx_slider.custom_minimum_size = Vector2(240, 24)
	_vol_sfx_slider.value_changed.connect(func(val: float) -> void:
		_vol_sfx_val_lbl.text = "%d%%" % int(val)
	)
	audio_grid.add_child(_vol_sfx_slider)
	_vol_sfx_val_lbl = Label.new()
	_vol_sfx_val_lbl.text = "90%"
	audio_grid.add_child(_vol_sfx_val_lbl)

	# Botão Mudo
	var mudo_row := HBoxContainer.new()
	mudo_row.add_theme_constant_override("separation", 14)
	content.add_child(mudo_row)

	_audio_status_lbl = Label.new()
	_audio_status_lbl.text = "Status: Áudio Ativo"
	_audio_status_lbl.add_theme_font_size_override("font_size", 12)
	mudo_row.add_child(_audio_status_lbl)

	_audio_toggle_btn = _make_action_button("Alternar Mudo", false, 140, 36)
	_audio_toggle_btn.pressed.connect(_toggle_audio)
	mudo_row.add_child(_audio_toggle_btn)

	# Alerta Visual de Ataque (Borda Vermelha estilo Rise of Kingdoms)
	var alert_row := HBoxContainer.new()
	alert_row.add_theme_constant_override("separation", 12)
	content.add_child(alert_row)
	var alert_lbl := Label.new()
	alert_lbl.text = "Alerta de Ataque (Borda Vermelha): Ativo" if GameState.under_attack_border_enabled else "Alerta de Ataque (Borda Vermelha): Desativado"
	alert_lbl.add_theme_font_size_override("font_size", 14)
	alert_lbl.add_theme_color_override("font_color", Color("#4ade80") if GameState.under_attack_border_enabled else Color("#f87171"))
	alert_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alert_row.add_child(alert_lbl)
	var alert_btn := _make_action_button("Alternar", false, 140, 36)
	alert_btn.pressed.connect(func() -> void:
		GameState.under_attack_border_enabled = not GameState.under_attack_border_enabled
		alert_lbl.text = "Alerta de Ataque (Borda Vermelha): Ativo" if GameState.under_attack_border_enabled else "Alerta de Ataque (Borda Vermelha): Desativado"
		alert_lbl.add_theme_color_override("font_color", Color("#4ade80") if GameState.under_attack_border_enabled else Color("#f87171"))
	)
	alert_row.add_child(alert_btn)

	# Taxa de Quadros (FPS)
	content.add_child(_make_section_title("TAXA DE QUADROS / ECONOMIA DE BATERIA:"))
	var fps_row := HBoxContainer.new()
	fps_row.alignment = BoxContainer.ALIGNMENT_CENTER
	fps_row.add_theme_constant_override("separation", 12)
	content.add_child(fps_row)

	_fps_btn_30 = _make_action_button("30 FPS (Bateria)", false, 180, 42)
	_fps_btn_30.pressed.connect(func() -> void: _set_target_fps(30))
	fps_row.add_child(_fps_btn_30)

	_fps_btn_60 = _make_action_button("60 FPS (Padrão)", true, 180, 42)
	_fps_btn_60.pressed.connect(func() -> void: _set_target_fps(60))
	fps_row.add_child(_fps_btn_60)

	_fps_btn_max = _make_action_button("Sem Limite (120Hz)", false, 180, 42)
	_fps_btn_max.pressed.connect(func() -> void: _set_target_fps(0))
	fps_row.add_child(_fps_btn_max)

	# Presets Gráficos do Olimpo
	content.add_child(_make_section_title("PRESETS GRÁFICOS DO OLIMPO (FIDELIDADE MOBILE):"))
	var preset_row := HBoxContainer.new()
	preset_row.alignment = BoxContainer.ALIGNMENT_CENTER
	preset_row.add_theme_constant_override("separation", 10)
	content.add_child(preset_row)

	var p_eco := _make_action_button("Econômico", false, 170, 40)
	p_eco.pressed.connect(func() -> void:
		OlympusGfxManager.set_preset(OlympusGfxManager.QualityTier.BATTERY_SAVER)
	)
	preset_row.add_child(p_eco)

	var p_bal := _make_action_button("Equilibrado", true, 170, 40)
	p_bal.pressed.connect(func() -> void:
		OlympusGfxManager.set_preset(OlympusGfxManager.QualityTier.BALANCED)
	)
	preset_row.add_child(p_bal)

	var p_high := _make_action_button("Olímpico", false, 170, 40)
	p_high.pressed.connect(func() -> void:
		OlympusGfxManager.set_preset(OlympusGfxManager.QualityTier.OLYMPUS_HIGH)
	)
	preset_row.add_child(p_high)

	var p_ultra := _make_action_button("Divino Ultra", false, 170, 40)
	p_ultra.pressed.connect(func() -> void:
		OlympusGfxManager.set_preset(OlympusGfxManager.QualityTier.DIVINE_ULTRA)
	)
	preset_row.add_child(p_ultra)

	# Escala de Resolução
	content.add_child(_make_section_title("ESCALA DE RESOLUÇÃO (DESEMPENHO MOBILE):"))
	var res_row := HBoxContainer.new()
	res_row.alignment = BoxContainer.ALIGNMENT_CENTER
	res_row.add_theme_constant_override("separation", 12)
	content.add_child(res_row)

	_res_btn_75 = _make_action_button("75% (Modo Desempenho)", false, 200, 38)
	_res_btn_75.pressed.connect(func() -> void: _set_resolution_scale(0.75))
	res_row.add_child(_res_btn_75)

	_res_btn_100 = _make_action_button("100% (Nativo Equilibrado)", true, 200, 38)
	_res_btn_100.pressed.connect(func() -> void: _set_resolution_scale(1.0))
	res_row.add_child(_res_btn_100)

	_res_btn_125 = _make_action_button("125% (Alta Nitidez)", false, 200, 38)
	_res_btn_125.pressed.connect(func() -> void: _set_resolution_scale(1.25))
	res_row.add_child(_res_btn_125)

	# Idioma e Localização Internacional (Inspirado nas pastas de LCID 1025 a 3082)
	content.add_child(_make_section_title("IDIOMA E LOCALIZAÇÃO (INTERNACIONAL):"))
	var lang_scroll := ScrollContainer.new()
	lang_scroll.custom_minimum_size = Vector2(0, 48)
	lang_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	lang_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(lang_scroll)

	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	lang_scroll.add_child(lang_row)

	var curr_loc: String = OlympusLocalizationManager.instance.get_current_locale() if OlympusLocalizationManager.instance != null else "pt_BR"
	for loc_info: Dictionary in OlympusLocalizationManager.SUPPORTED_LOCALES:
		var code: String = String(loc_info.get("code", "pt_BR"))
		var flag: String = String(loc_info.get("flag", ""))
		var name_str: String = String(loc_info.get("name", code))
		var is_selected: bool = (code == curr_loc)
		var btn := _make_action_button("%s %s" % [flag, name_str], is_selected, 130, 36)
		btn.pressed.connect(func() -> void:
			if OlympusLocalizationManager.instance != null:
				OlympusLocalizationManager.instance.set_locale(code)
			for child in lang_row.get_children():
				if child is Button:
					child.add_theme_stylebox_override("normal", _make_btn_style(child == btn))
		)
		lang_row.add_child(btn)

	# Ações de Saída do Modal
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	content.add_child(spacer)

	var back_btn := _make_action_button("SALVAR & CONCLUÍDO", true, 220, 48)
	back_btn.pressed.connect(func() -> void: _settings_modal.visible = false; _set_main_menu_visible(true))
	content.add_child(back_btn)


func _set_resolution_scale(scale_val: float) -> void:
	get_viewport().scaling_3d_scale = scale_val
	_res_btn_75.add_theme_stylebox_override("normal", _make_btn_style(scale_val == 0.75))
	_res_btn_100.add_theme_stylebox_override("normal", _make_btn_style(scale_val == 1.0))
	_res_btn_125.add_theme_stylebox_override("normal", _make_btn_style(scale_val == 1.25))


# ── Submenu 6: Diálogo de Saída do Jogo ─────────────────────────────────────
func _build_quit_dialog() -> void:
	_quit_modal = _create_base_modal("SAIR DO JOGO", 520, 240)
	var content: VBoxContainer = _quit_modal.get_node("VBox/Content") as VBoxContainer

	var msg_lbl := Label.new()
	msg_lbl.text = "Deseja realmente sair de Age of Mythology: Olympus?\nTodo progresso salvo em nuvem/disco está protegido."
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_lbl.add_theme_font_size_override("font_size", 13)
	msg_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	content.add_child(msg_lbl)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 14)
	content.add_child(spacer)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	content.add_child(btn_row)

	var confirm_btn := _make_action_button("SIM, SAIR", true, 160, 46)
	confirm_btn.pressed.connect(func() -> void: get_tree().quit())
	btn_row.add_child(confirm_btn)

	var cancel_btn := _make_action_button("CANCELAR", false, 140, 46)
	cancel_btn.pressed.connect(func() -> void: _quit_modal.visible = false; _set_main_menu_visible(true))
	btn_row.add_child(cancel_btn)


# ── Rodapé de Versão ────────────────────────────────────────────────────────
func _build_version_footer() -> void:
	var footer_lbl := Label.new()
	footer_lbl.text = "v1.2.0-final · Godot 4.3+ Mobile · 5 Panteões (16 Deuses) · Multiplayer ENet/LAN"
	footer_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	footer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_lbl.add_theme_font_size_override("font_size", 11)
	footer_lbl.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75, 0.6))
	add_child(footer_lbl)


# ── Ações e Transições de Telas ─────────────────────────────────────────────
func _open_skirmish_modal() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(false)
	_skirmish_modal.visible = true


func _open_campaign_modal() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(false)
	_campaign_modal.visible = true


func _open_multiplayer_modal() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(false)
	_multiplayer_modal.visible = true


func _open_compendium_modal() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(false)
	_compendium_modal.visible = true


func _open_settings_modal() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(false)
	_settings_modal.visible = true


func _open_quit_dialog() -> void:
	_hide_original_submenus()
	_set_main_menu_visible(false)
	_quit_modal.visible = true


# ── Submenu 7: Galeria Olympus 3D ───────────────────────────────────────────
const GALERIA_TSCN_PATH: String = "res://scenes/galeria_olympus.tscn"

func _build_galeria_olympus() -> void:
	var galeria_scene: PackedScene = load(GALERIA_TSCN_PATH)
	if galeria_scene == null:
		push_error("Falha ao carregar cena da Galeria Olympus: %s" % GALERIA_TSCN_PATH)
		return
	_galeria_olympus = galeria_scene.instantiate() as CanvasLayer
	_galeria_olympus.name = "GaleriaOlympus"
	_galeria_olympus.visible = false
	_galeria_olympus.gallery_closed.connect(func() -> void:
		_set_main_menu_visible(true)
	)
	add_child(_galeria_olympus)


func _open_galeria_olympus() -> void:
		if _galeria_olympus != null and is_instance_valid(_galeria_olympus):
			_hide_original_submenus()
			_set_main_menu_visible(false)
			_galeria_olympus.visible = true
			_galeria_olympus.open_gallery()
		else:
			push_error("[TitleScreen] GaleriaOlympus não instanciada")


func _build_rewards_modal() -> void:
	_rewards_modal = RewardsModalScript.new()
	_rewards_modal.name = "OlympusRewardsModal"
	_rewards_modal.closed.connect(func() -> void:
		_set_main_menu_visible(true)
		_refresh_rewards_badge()
	)
	add_child(_rewards_modal)


func _open_rewards_modal() -> void:
	if _rewards_modal != null and is_instance_valid(_rewards_modal):
		_set_main_menu_visible(false)
		_rewards_modal.open_modal()


func _refresh_rewards_badge() -> void:
	if OlympusProfileManager == null:
		return
	var prof: Dictionary = OlympusProfileManager.get_profile_summary()
	var pending: int = int(prof.get("pending_rewards", 0))
	if _commander_lbl != null and is_instance_valid(_commander_lbl):
		_commander_lbl.text = "%s (%s)  •  Nv. %d" % [
			String(prof.get("name", "Comandante")),
			String(prof.get("title", "")),
			int(prof.get("level", 1)),
		]
	if _ambrosia_pill_lbl != null and is_instance_valid(_ambrosia_pill_lbl):
		_ambrosia_pill_lbl.text = " %d Ambrósia  |  ELO %d  |  %d dia(s)" % [
			int(prof.get("ambrosia", 0)),
			int(prof.get("elo", 1000)),
			int(prof.get("daily_streak", 0)),
		]
	if _top_rewards_btn != null and is_instance_valid(_top_rewards_btn):
		_top_rewards_btn.text = "FAVOR DO OLIMPO (%d)" % pending if pending > 0 else "FAVOR DO OLIMPO"
	if _rewards_btn != null and is_instance_valid(_rewards_btn):
		_rewards_btn.text = "RECOMPENSAS (%d)" % pending if pending > 0 else "RECOMPENSAS"
	if _oracle_card_lbl != null and is_instance_valid(_oracle_card_lbl):
		var trib_line: String = "Tributo do Dia %d PRONTO para resgatar!" % OlympusProfileManager.get_next_tribute_day() if OlympusProfileManager.can_claim_daily_tribute() else "Tributo de hoje já resgatado (Sequência: %d)." % int(prof.get("daily_streak", 0))
		var q_done: int = 0
		for q in OlympusProfileManager.daily_quests:
			if q is Dictionary and int(q.get("progress", 0)) >= int(q.get("target", 1)):
				q_done += 1
		_oracle_card_lbl.text = "%s\n Oráculos Diários: %d/%d prontos.\n Recompensas pendentes: %d" % [
			trib_line, q_done, OlympusProfileManager.daily_quests.size(), pending
		]


func _open_training_arena() -> void:
	Engine.set_meta("arena_test_mode", true)
	Engine.set_meta("arena_unit_data", {})
	var pantheon: String = String(GameState.active_pantheon) if GameState != null else "greek"
	if pantheon.is_empty():
		pantheon = "greek"
	if GameState != null:
		GameState.active_pantheon = pantheon
	_set_main_menu_visible(false)
	var err: Error = get_tree().change_scene_to_file(MAIN_SCENE_PATH)
	if err != OK:
		push_error("Falha ao abrir a arena de treino: %d" % err)


func _launch_skirmish() -> void:
		var chosen_rival: String = _selected_rival_pantheon if _selected_rival_pantheon != "random" else ""
		GameState.start_new_match(
			_selected_pantheon,
			_selected_biome,
			_selected_difficulty,
			-1,
			"",
			chosen_rival,
			_selected_major_god,
			_selected_victory,
			_selected_resources,
			_selected_starting_age,
			_selected_map_size,
			_selected_random_map
		)
		var err: Error = get_tree().change_scene_to_file(MAIN_SCENE_PATH)
		if err != OK:
			push_error("Falha ao abrir a cena principal %s: %d" % [MAIN_SCENE_PATH, err])


func _launch_campaign() -> void:
	GameState.start_campaign_chapter(_selected_chapter, _selected_campaign_diff)
	var err: Error = get_tree().change_scene_to_file(MAIN_SCENE_PATH)
	if err != OK:
		push_error("Falha ao abrir a cena principal %s: %d" % [MAIN_SCENE_PATH, err])


func _host_lan_match() -> void:
	if MultiplayerManager != null:
		var p_name: String = _mp_player_name_edit.text.strip_edges()
		if p_name.is_empty(): p_name = "Comandante Olimpo"
		MultiplayerManager.local_player_info["name"] = p_name
		MultiplayerManager.local_player_info["pantheon"] = _selected_pantheon
		var ok: bool = MultiplayerManager.host_game()
		if ok:
			_mp_status_lbl.text = "Sala criada com sucesso! Aguardando oponentes na LAN..."
			_mp_status_lbl.add_theme_color_override("font_color", Color("#4ade80"))
		else:
			_mp_status_lbl.text = "Falha ao iniciar servidor ENet local."
			_mp_status_lbl.add_theme_color_override("font_color", Color("#f87171"))


func _scan_lan_matches() -> void:
	if MultiplayerManager != null:
		_mp_status_lbl.text = "Buscando salas locais via broadcast UDP (porta 7778)..."
		MultiplayerManager.start_lan_discovery()


func _on_lan_server_found(server_info: Dictionary) -> void:
	var s_ip: String = String(server_info.get("ip", ""))
	if s_ip.is_empty() or _discovered_servers.has(s_ip):
		return
	_discovered_servers[s_ip] = server_info

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)

	var lbl := Label.new()
	lbl.text = "Sala: %s (%s) · IP: %s" % [
		server_info.get("name", "Host"),
		server_info.get("pantheon", "greek"),
		s_ip
	]
	lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(lbl)

	var join_btn := _make_action_button("Entrar", true, 90, 36)
	join_btn.pressed.connect(func() -> void:
		_mp_status_lbl.text = "Conectando ao host %s..." % s_ip
		MultiplayerManager.join_game(s_ip)
	)
	row.add_child(join_btn)
	_mp_server_list_vbox.add_child(row)


func _on_server_created() -> void:
	_mp_status_lbl.text = "Host ativo na porta %d. Carregando batalha..." % MultiplayerManager.DEFAULT_PORT
	await get_tree().create_timer(1.0).timeout
	_launch_skirmish()


func _on_connection_succeeded() -> void:
	_mp_status_lbl.text = "Conectado ao Host com sucesso! Entrando na partida..."
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file(MAIN_SCENE_PATH)


func _on_connection_failed() -> void:
	_mp_status_lbl.text = "Erro: Conexão recusada ou tempo esgotado."
	_mp_status_lbl.add_theme_color_override("font_color", Color("#f87171"))


func _toggle_audio() -> void:
	GameState.toggle_audio_muted()
	_audio_status_lbl.text = "Status: Áudio Mudo" if GameState.audio_muted else "Status: Áudio Ativo"
	_audio_status_lbl.add_theme_color_override("font_color", Color("#f87171") if GameState.audio_muted else Color("#4ade80"))


func _set_target_fps(fps: int) -> void:
	Engine.max_fps = fps
	_fps_btn_30.add_theme_stylebox_override("normal", _make_btn_style(fps == 30))
	_fps_btn_60.add_theme_stylebox_override("normal", _make_btn_style(fps == 60))
	_fps_btn_max.add_theme_stylebox_override("normal", _make_btn_style(fps == 0))


# ── Utilitários de Estilo e Layout ──────────────────────────────────────────
func _create_base_modal(title_text: String, w: float, h: float) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(w, h)
	pc.set_anchors_preset(Control.PRESET_CENTER)
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_BOTH
	pc.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.06, 0.11, 0.98), 12))
	pc.visible = false
	add_child(pc)

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 12)
	pc.add_child(vbox)

	var top := HBoxContainer.new()
	vbox.add_child(top)

	var title_lbl := Label.new()
	title_lbl.text = title_text
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 16, Color("#f6e08b"), 2)
	top.add_child(title_lbl)

	var close_btn := Button.new()
	close_btn.text = ""
	close_btn.custom_minimum_size = Vector2(36, 30)
	close_btn.add_theme_font_size_override("font_size", 12)
	close_btn.add_theme_color_override("font_color", Color("#ef4444"))
	close_btn.add_theme_stylebox_override("normal", _make_btn_style(false))
	close_btn.pressed.connect(func() -> void:
		AudioDirector.play_ui_sfx("click")
		pc.visible = false
		_set_main_menu_visible(true)
	)
	top.add_child(close_btn)

	var content := VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 10)
	vbox.add_child(content)

	return pc


func _make_menu_button(label_text: String, primary: bool) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(360, 52)
	btn.pivot_offset = Vector2(180, 26)
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", Color("#1b1103") if primary else Color("#fef3c7"))
	btn.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.65))
	btn.add_theme_constant_override("outline_size", 1 if primary else 2)
	btn.add_theme_stylebox_override("normal", AomUiThemeLoader.make_olympus_button_style(primary, false))
	btn.add_theme_stylebox_override("hover", AomUiThemeLoader.make_olympus_button_style(primary, true))
	btn.add_theme_stylebox_override("pressed", AomUiThemeLoader.make_olympus_button_style(true, false))
	btn.pressed.connect(func() -> void:
		AudioDirector.play_ui_sfx("button")
		var t := create_tween()
		t.tween_property(btn, "scale", Vector2(0.96, 0.96), 0.05)
		t.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.22).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	)
	return btn


func _make_action_button(label_text: String, primary: bool, min_w: float, min_h: float) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(min_w, min_h)
	btn.pivot_offset = Vector2(min_w * 0.5, min_h * 0.5)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("#1b1103") if primary else Color("#fef3c7"))
	btn.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.65))
	btn.add_theme_constant_override("outline_size", 1 if primary else 2)
	btn.add_theme_stylebox_override("normal", AomUiThemeLoader.make_olympus_button_style(primary, false))
	btn.add_theme_stylebox_override("hover", AomUiThemeLoader.make_olympus_button_style(primary, true))
	btn.add_theme_stylebox_override("pressed", AomUiThemeLoader.make_olympus_button_style(true, false))
	btn.pressed.connect(func() -> void:
		AudioDirector.play_ui_sfx("button")
		var t := create_tween()
		t.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.05)
		t.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.22).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
	)
	return btn


func _make_section_title(text_val: String) -> Label:
	var lbl := Label.new()
	lbl.text = text_val
	lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 13, Color("#fde047"), 1)
	return lbl


func _make_panel_style(_bg: Color, _radius: int) -> StyleBox:
	return AomUiThemeLoader.make_olympus_panel_style()


func _make_btn_style(primary: bool, hover: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if primary:
		sb.bg_color = Color("#e5c158") if hover else Color("#d4af37")
		sb.border_color = Color("#f6e08b")
	else:
		sb.bg_color = Color("#243044") if hover else Color("#141b29")
		sb.border_color = Color(0.83, 0.69, 0.22, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	return sb


func _make_frame_style(border_col: Color, radius: int, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.09, 0.96)
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _load_ui_texture(res_path: String) -> Texture2D:
	if ResourceLoader.exists(res_path):
		var res: Resource = load(res_path)
		if res is Texture2D:
			return res
	var global_path: String = ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(global_path):
		var img := Image.new()
		var err := img.load(global_path)
		if err == OK:
			return ImageTexture.create_from_image(img)
	return null

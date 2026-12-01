class_name TitleScreen
extends Control

signal game_started(config: Dictionary)
signal game_loaded(save_id: String)
signal options_opened()
signal game_quit()

enum MenuState {
	MAIN_MENU,
	CAMPAIGN_SUBMENU,
	SINGLE_PLAYER_SUBMENU,
	MULTIPLAYER_SUBMENU,
	OPTIONS_SUBMENU,
	MORE_SUBMENU
}

var main_vbox: VBoxContainer
var background: TextureRect
var current_state: MenuState = MenuState.MAIN_MENU
var submenu_stack: Array[MenuState] = []

func _ready() -> void:
	print("[TitleScreen] _ready() CHAMADO")
	print("[TitleScreen] self:", self)
	print("[TitleScreen] is_inside_tree:", is_inside_tree())
	_create_background()
	_create_main_vbox()
	_show_main_menu()
	print("[TitleScreen] Menu inicial carregado com submenus AoM-style")

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_READY:
			print("[TitleScreen] NOTIFICATION_READY")
		NOTIFICATION_SCENE_INSTANTIATED:
			print("[TitleScreen] NOTIFICATION_SCENE_INSTANTIATED")
		NOTIFICATION_ENTER_TREE:
			print("[TitleScreen] NOTIFICATION_ENTER_TREE")
		NOTIFICATION_EXIT_TREE:
			print("[TitleScreen] NOTIFICATION_EXIT_TREE")

var diorama_camera: Camera3D
var diorama_angle: float = 0.0

func _create_background() -> void:
	var svc := SubViewportContainer.new()
	svc.name = "BgViewportContainer"
	svc.anchors_preset = Control.PRESET_FULL_RECT
	svc.stretch = true
	svc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(svc)
	move_child(svc, 0)

	var sv := SubViewport.new()
	sv.name = "BgViewport"
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sv.own_world_3d = true
	svc.add_child(sv)

	# Céu e iluminação estilo Olimpo
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.16, 0.28)
	sky_mat.sky_horizon_color = Color(0.55, 0.42, 0.28)
	sky_mat.ground_bottom_color = Color(0.08, 0.07, 0.06)
	sky_mat.ground_horizon_color = Color(0.35, 0.28, 0.20)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.6

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	sv.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35.0, 40.0, 0.0)
	sun.light_color = Color(1.0, 0.90, 0.72)
	sun.light_energy = 1.4
	sun.shadow_enabled = true
	sv.add_child(sun)

	# Chão de mármore
	var ground := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 18.0
	cyl.bottom_radius = 18.0
	cyl.height = 0.5
	ground.mesh = cyl
	ground.position = Vector3(0.0, -0.25, 0.0)
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.22, 0.20, 0.17)
	gmat.roughness = 0.85
	ground.material_override = gmat
	sv.add_child(ground)

	# Carregar modelo 3D oficial (templo grego ou unidade)
	_spawn_diorama_model(sv)

	diorama_camera = Camera3D.new()
	sv.add_child(diorama_camera)
	diorama_camera.position = Vector3(0.0, 4.5, 11.0)
	diorama_camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)

	# Overlay escuro sutil para legibilidade dos botões
	var overlay := ColorRect.new()
	overlay.name = "BgOverlay"
	overlay.anchors_preset = Control.PRESET_FULL_RECT
	overlay.color = Color(0.04, 0.04, 0.06, 0.35)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	move_child(overlay, 1)

func _spawn_diorama_model(parent: Node) -> void:
	var candidates := [
		"res://models/civilizations/gregos/cidade/templo/templo_base.glb",
		"res://models/civilizations/gregos/zeus/zeus_base.glb",
		"res://models/civilizations/gregos/hoplita/hoplita_base.glb",
	]
	for path in candidates:
		if FileAccess.file_exists(path):
			var bytes := FileAccess.get_file_as_bytes(path)
			if bytes.size() > 0:
				var gltf := GLTFDocument.new()
				var state := GLTFState.new()
				if gltf.append_from_buffer(bytes, "", state) == OK:
					var scene_node := gltf.generate_scene(state)
					if scene_node != null:
						parent.add_child(scene_node)
						return

func _process(delta: float) -> void:
	if diorama_camera != null:
		diorama_angle += delta * 0.12
		var radius := 11.0
		diorama_camera.position = Vector3(sin(diorama_angle) * radius, 4.5, cos(diorama_angle) * radius)
		diorama_camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)

func _create_main_vbox() -> void:
	var panel := PanelContainer.new()
	panel.name = "MainMenuPanel"
	panel.anchors_preset = Control.PRESET_CENTER
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -200
	panel.offset_top = -230
	panel.offset_right = 200
	panel.offset_bottom = 230
	var panel_tex := "res://assets/textures/ui/ui_generic_dialog_box.png"
	if ResourceLoader.exists(panel_tex):
		var sb := StyleBoxTexture.new()
		sb.texture = load(panel_tex) as Texture2D
		sb.texture_margin_left = 16
		sb.texture_margin_top = 16
		sb.texture_margin_right = 16
		sb.texture_margin_bottom = 16
		sb.content_margin_left = 24
		sb.content_margin_top = 20
		sb.content_margin_right = 24
		sb.content_margin_bottom = 20
		panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)

	main_vbox = VBoxContainer.new()
	main_vbox.name = "MainVBox"
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_theme_constant_override("separation", 12)
	panel.add_child(main_vbox)

func _clear_vbox() -> void:
	for child in main_vbox.get_children():
		child.queue_free()

func _show_main_menu() -> void:
	current_state = MenuState.MAIN_MENU
	submenu_stack.clear()
	_clear_vbox()
	
	_add_title_label("Age of Mythology: Olympus")
	
	# Botões principais (ordem do uipregamenew.json)
	_add_main_button("Campanha", _on_campaign_pressed)
	_add_main_button("Jogador Único", _on_single_player_pressed)
	_add_main_button("Multijogador", _on_multiplayer_pressed)
	_add_main_button("Opções", _on_options_pressed)
	_add_main_button("Mais...", _on_more_pressed)
	_add_main_button("Sair", _on_exit_pressed)
	
	_add_version_label()
	_animate_menu_enter()

func _on_campaign_pressed() -> void:
	_show_submenu(MenuState.CAMPAIGN_SUBMENU, "Campanha", [
		{"text": "Nova Campanha", "callback": _on_new_campaign},
		{"text": "Continuar Campanha", "callback": _on_continue_campaign},
		{"text": "Selecionar Missão", "callback": _on_select_mission},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_single_player_pressed() -> void:
	_show_submenu(MenuState.SINGLE_PLAYER_SUBMENU, "Jogador Único", [
		{"text": "Partida Padrão", "callback": _on_standard_game},
		{"text": "Partida Personalizada", "callback": _on_custom_game},
		{"text": "Cenário", "callback": _on_scenario},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_multiplayer_pressed() -> void:
	_show_submenu(MenuState.MULTIPLAYER_SUBMENU, "Multijogador", [
		{"text": "Criar Partida", "callback": _on_create_multiplayer},
		{"text": "Entrar em Partida", "callback": _on_join_multiplayer},
		{"text": "LAN / Local", "callback": _on_lan_game},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_options_pressed() -> void:
	_show_submenu(MenuState.OPTIONS_SUBMENU, "Opções", [
		{"text": "Gráficos", "callback": _on_graphics_options},
		{"text": "Áudio", "callback": _on_audio_options},
		{"text": "Controles", "callback": _on_controls_options},
		{"text": "Gameplay", "callback": _on_gameplay_options},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_more_pressed() -> void:
	_show_submenu(MenuState.MORE_SUBMENU, "Mais", [
		{"text": "Créditos", "callback": _on_credits},
		{"text": "Enciclopédia", "callback": _on_encyclopedia},
		{"text": "Tutoriais", "callback": _on_tutorials},
		{"text": "Mods", "callback": _on_mods},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _show_submenu(state: MenuState, title: String, items: Array[Dictionary]) -> void:
	submenu_stack.append(current_state)
	current_state = state
	_clear_vbox()
	
	_add_title_label(title)
	
	for item in items:
		_add_main_button(item["text"], item["callback"])
	
	_add_version_label()
	_animate_menu_enter()

func _add_title_label(text: String) -> void:
	var header_box := PanelContainer.new()
	header_box.custom_minimum_size = Vector2(340, 48)
	var tb_path := "res://assets/textures/misc/titlebar.png"
	if ResourceLoader.exists(tb_path):
		var tb_sb := StyleBoxTexture.new()
		tb_sb.texture = load(tb_path) as Texture2D
		tb_sb.texture_margin_left = 8
		tb_sb.texture_margin_top = 8
		tb_sb.texture_margin_right = 8
		tb_sb.texture_margin_bottom = 8
		header_box.add_theme_stylebox_override("panel", tb_sb)
	var label := Label.new()
	label.name = "TitleLabel"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color(0.96, 0.88, 0.55, 1.0))
	header_box.add_child(label)
	main_vbox.add_child(header_box)

	var sep_path := "res://assets/textures/ui/uimenuseparator.png"
	if ResourceLoader.exists(sep_path):
		var sep := TextureRect.new()
		sep.texture = load(sep_path) as Texture2D
		sep.custom_minimum_size = Vector2(320, 10)
		sep.stretch_mode = TextureRect.STRETCH_SCALE
		main_vbox.add_child(sep)

func _add_main_button(text: String, callback: Callable) -> void:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(320, 50)
	btn.pivot_offset = btn.custom_minimum_size / 2.0
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.7, 1.0))
	var btn_tex_path := "res://assets/textures/misc/greek button background.png"
	if not ResourceLoader.exists(btn_tex_path):
		btn_tex_path = "res://assets/textures/ui/ui_generic_button.png"
	if ResourceLoader.exists(btn_tex_path):
		var n_tex := StyleBoxTexture.new()
		n_tex.texture = load(btn_tex_path) as Texture2D
		n_tex.texture_margin_left = 16
		n_tex.texture_margin_top = 12
		n_tex.texture_margin_right = 16
		n_tex.texture_margin_bottom = 12
		var h_tex := n_tex.duplicate() as StyleBoxTexture
		h_tex.modulate_color = Color(1.3, 1.18, 0.85, 1.0)
		var p_tex := n_tex.duplicate() as StyleBoxTexture
		p_tex.modulate_color = Color(0.75, 0.7, 0.6, 1.0)
		btn.add_theme_stylebox_override("normal", n_tex)
		btn.add_theme_stylebox_override("hover", h_tex)
		btn.add_theme_stylebox_override("pressed", p_tex)
		btn.add_theme_stylebox_override("focus", h_tex)
	else:
		var normal_sb := StyleBoxFlat.new()
		normal_sb.bg_color = Color(0.14, 0.11, 0.08, 0.92)
		normal_sb.border_color = Color(0.76, 0.60, 0.24, 0.9)
		normal_sb.set_border_width_all(2)
		normal_sb.set_corner_radius_all(6)
		var hover_sb := normal_sb.duplicate() as StyleBoxFlat
		hover_sb.bg_color = Color(0.24, 0.18, 0.11, 0.98)
		hover_sb.border_color = Color(0.98, 0.82, 0.35, 1.0)
		var pressed_sb := normal_sb.duplicate() as StyleBoxFlat
		pressed_sb.bg_color = Color(0.10, 0.08, 0.05, 1.0)
		btn.add_theme_stylebox_override("normal", normal_sb)
		btn.add_theme_stylebox_override("hover", hover_sb)
		btn.add_theme_stylebox_override("pressed", pressed_sb)
		btn.add_theme_stylebox_override("focus", hover_sb)
	btn.pressed.connect(callback)
	_connect_button_animations(btn)
	main_vbox.add_child(btn)

func _add_version_label() -> void:
	var version = Label.new()
	version.name = "VersionLabel"
	version.text = "v0.1.0 - Olympus Build"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 12)
	version.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 1.0))
	version.custom_minimum_size = Vector2(320, 20)
	main_vbox.add_child(version)

# --- Animações ---

func _animate_menu_enter() -> void:
	var delay := 0.0
	for child in main_vbox.get_children():
		if not (child is Control) or child.is_queued_for_deletion():
			continue
		var ctrl := child as Control
		ctrl.modulate.a = 0.0
		var tween := create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(ctrl, "modulate:a", 1.0, 0.25).set_delay(delay)
		delay += 0.04

func _connect_button_animations(btn: Button) -> void:
	var normal_color := Color(0.9, 0.9, 0.85, 1.0)
	var hover_color := Color(1.0, 0.92, 0.65, 1.0)
	btn.mouse_entered.connect(func() -> void:
		var t := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.set_parallel(true)
		t.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.12)
		t.tween_property(btn, "modulate", hover_color, 0.12)
	)
	btn.mouse_exited.connect(func() -> void:
		var t := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.set_parallel(true)
		t.tween_property(btn, "scale", Vector2.ONE, 0.12)
		t.tween_property(btn, "modulate", normal_color, 0.12)
	)
	btn.button_down.connect(func() -> void:
		var t := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(btn, "scale", Vector2(0.96, 0.96), 0.06)
	)
	btn.button_up.connect(func() -> void:
		var t := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.08)
	)

# --- Callbacks dos submenus ---

func _on_new_campaign() -> void:
	print("[TitleScreen] Nova Campanha")
	GameState.active_campaign_id = "fall_of_the_trident_01"
	GameState.active_pantheon = "greek"
	game_started.emit({"mode": "campaign", "type": "new", "chapter": "fall_of_the_trident_01"})
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_continue_campaign() -> void:
	print("[TitleScreen] Continuar Campanha")
	if GameState.active_campaign_id == "":
		GameState.active_campaign_id = "fall_of_the_trident_01"
	game_loaded.emit("campaign_latest")
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_select_mission() -> void:
	_show_submenu(MenuState.CAMPAIGN_SUBMENU, "Fall of the Trident", [
		{"text": "1. Atlantis", "callback": func() -> void: _start_campaign_mission("atlantis_01", "greek")},
		{"text": "2. Greece", "callback": func() -> void: _start_campaign_mission("greece_01", "greek")},
		{"text": "3. Egypt", "callback": func() -> void: _start_campaign_mission("egypt_01", "egyptian")},
		{"text": "4. Norselands", "callback": func() -> void: _start_campaign_mission("norse_01", "norse")},
		{"text": "Voltar", "callback": _on_campaign_pressed}
	])

func _start_campaign_mission(chapter_id: String, pantheon: String) -> void:
	GameState.active_campaign_id = chapter_id
	GameState.active_pantheon = pantheon
	game_started.emit({"mode": "campaign", "type": "mission", "chapter": chapter_id})
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_standard_game() -> void:
	get_tree().change_scene_to_file("res://scenes/pre_game_menu.tscn")

func _on_custom_game() -> void:
	print("[TitleScreen] Partida Personalizada")

func _on_scenario() -> void:
	print("[TitleScreen] Cenário")

var mp_pantheon: String = "greek"
var mp_god: String = "zeus_major"
var mp_biome: String = "mediterranean"

func _on_create_multiplayer() -> void:
	get_tree().change_scene_to_file("res://scenes/mp_lobby.tscn")

func _select_mp_pantheon(pantheon: String, god: String) -> void:
	mp_pantheon = pantheon
	mp_god = god
	print("[TitleScreen] Panteão selecionado: ", pantheon, " (", god, ")")

func _start_multiplayer_match() -> void:
	GameState.active_campaign_id = ""
	GameState.active_pantheon = mp_pantheon
	GameState.active_major_god = mp_god
	GameState.active_biome = mp_biome
	game_started.emit({"mode": "multiplayer_host", "pantheon": mp_pantheon, "god": mp_god, "biome": mp_biome})
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_join_multiplayer() -> void:
	print("[TitleScreen] Entrar em Partida")

func _on_lan_game() -> void:
	print("[TitleScreen] LAN / Local")

func _on_graphics_options() -> void:
	print("[TitleScreen] Opções de Gráficos")
	options_opened.emit()

func _on_audio_options() -> void:
	print("[TitleScreen] Opções de Áudio")
	options_opened.emit()

func _on_controls_options() -> void:
	print("[TitleScreen] Opções de Controles")
	options_opened.emit()

func _on_gameplay_options() -> void:
	print("[TitleScreen] Opções de Gameplay")
	options_opened.emit()

func _on_credits() -> void:
	print("[TitleScreen] Créditos")

func _on_encyclopedia() -> void:
	print("[TitleScreen] Enciclopédia")

func _on_tutorials() -> void:
	print("[TitleScreen] Tutoriais")

func _on_mods() -> void:
	print("[TitleScreen] Mods")

func _on_exit_pressed() -> void:
	print("[TitleScreen] Sair do jogo")
	game_quit.emit()
	get_tree().quit()

# --- Navegação ---

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if current_state != MenuState.MAIN_MENU:
			_go_back()
		else:
			_on_exit_pressed()

func _go_back() -> void:
	if submenu_stack.size() > 0:
		var prev_state = submenu_stack.pop_back()
		match prev_state:
			MenuState.MAIN_MENU: _show_main_menu()
			MenuState.CAMPAIGN_SUBMENU: _on_campaign_pressed()
			MenuState.SINGLE_PLAYER_SUBMENU: _on_single_player_pressed()
			MenuState.MULTIPLAYER_SUBMENU: _on_multiplayer_pressed()
			MenuState.OPTIONS_SUBMENU: _on_options_pressed()
			MenuState.MORE_SUBMENU: _on_more_pressed()
	else:
		_show_main_menu()

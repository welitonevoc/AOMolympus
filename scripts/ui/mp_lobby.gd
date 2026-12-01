extends Control

## Lobby Multijogador estilo Age of Mythology (uimpsetupfinal)

const MAJOR_GODS := [
	{"label": "Zeus (Grego)", "pantheon": "greek", "id": "zeus_major"},
	{"label": "Poseidon (Grego)", "pantheon": "greek", "id": "poseidon_major"},
	{"label": "Hades (Grego)", "pantheon": "greek", "id": "hades_major"},
	{"label": "Ísis (Egípcio)", "pantheon": "egyptian", "id": "isis_major"},
	{"label": "Rá (Egípcio)", "pantheon": "egyptian", "id": "ra_major"},
	{"label": "Set (Egípcio)", "pantheon": "egyptian", "id": "set_major"},
	{"label": "Odin (Nórdico)", "pantheon": "norse", "id": "odin_major"},
	{"label": "Thor (Nórdico)", "pantheon": "norse", "id": "thor_major"},
	{"label": "Loki (Nórdico)", "pantheon": "norse", "id": "loki_major"},
	{"label": "Cronos (Atlante)", "pantheon": "atlantean", "id": "kronos_major"},
	{"label": "Oranos (Atlante)", "pantheon": "atlantean", "id": "oranos_major"},
	{"label": "Gaia (Atlante)", "pantheon": "atlantean", "id": "gaia_major"},
]

const PLAYER_COLORS := [
	Color(0.2, 0.45, 0.95),
	Color(0.9, 0.2, 0.2),
	Color(0.2, 0.8, 0.3),
	Color(0.95, 0.8, 0.15),
]

var host_god_select: OptionButton
var enemy_god_select: OptionButton
var game_type_select: OptionButton
var map_select: OptionButton
var size_select: OptionButton
var res_select: OptionButton
var fog_select: OptionButton

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.color = Color(0.08, 0.07, 0.06, 1.0)
	add_child(bg)

	var root := VBoxContainer.new()
	root.anchors_preset = Control.PRESET_FULL_RECT
	root.offset_left = 24
	root.offset_top = 20
	root.offset_right = -24
	root.offset_bottom = -20
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	var title := Label.new()
	title.text = "Criar Partida Multijogador — Age of Mythology: Olympus"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	root.add_child(title)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 20)
	root.add_child(body)

	# Esquerda: Slots de Jogadores
	var players_panel := _make_panel("Jogadores")
	players_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(players_panel)
	var players_box := players_panel.get_node("InnerVBox") as VBoxContainer

	host_god_select = _add_player_slot(players_box, "1. Host (Você)", 0, 0, true)
	enemy_god_select = _add_player_slot(players_box, "2. IA (Normal)", 6, 1, false)
	_add_player_slot(players_box, "3. Aberto / Vazio", 3, 2, false)
	_add_player_slot(players_box, "4. Aberto / Vazio", 9, 3, false)

	# Direita: Configurações da Partida
	var settings_panel := _make_panel("Configurações da Partida")
	settings_panel.custom_minimum_size = Vector2(360, 0)
	body.add_child(settings_panel)
	var settings_box := settings_panel.get_node("InnerVBox") as VBoxContainer

	game_type_select = _add_setting(settings_box, "Tipo de Jogo:", ["Supremacy", "Conquest", "Lightning", "Deathmatch"])
	map_select = _add_setting(settings_box, "Mapa:", ["Mediterrâneo", "Nilo", "Midgard", "Olimpo"])
	size_select = _add_setting(settings_box, "Tamanho:", ["Pequeno", "Padrão", "Grande"])
	size_select.selected = 1
	res_select = _add_setting(settings_box, "Recursos:", ["Padrão", "Alto", "Infinito"])
	fog_select = _add_setting(settings_box, "Visibilidade:", ["Normal (Fog)", "Revelado"])

	# Rodapé
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 16)
	root.add_child(footer)

	var back_btn := Button.new()
	back_btn.text = "Voltar"
	back_btn.custom_minimum_size = Vector2(150, 44)
	back_btn.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)
	footer.add_child(back_btn)

	var start_btn := Button.new()
	start_btn.text = "Iniciar Partida"
	start_btn.custom_minimum_size = Vector2(200, 44)
	start_btn.pressed.connect(_on_launch_pressed)
	footer.add_child(start_btn)

func _make_panel(heading: String) -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.11, 0.09, 0.95)
	sb.border_color = Color(0.76, 0.60, 0.24, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.name = "InnerVBox"
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var lbl := Label.new()
	lbl.text = heading
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	vbox.add_child(lbl)
	return panel

func _add_player_slot(parent: VBoxContainer, slot_name: String, default_god: int, color_idx: int, is_host: bool) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var color_box := ColorRect.new()
	color_box.custom_minimum_size = Vector2(20, 28)
	color_box.color = PLAYER_COLORS[color_idx % PLAYER_COLORS.size()]
	row.add_child(color_box)

	var name_lbl := Label.new()
	name_lbl.text = slot_name
	name_lbl.custom_minimum_size = Vector2(150, 0)
	row.add_child(name_lbl)

	var god_opt := OptionButton.new()
	god_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for g in MAJOR_GODS:
		god_opt.add_item(g["label"])
	god_opt.selected = default_god
	row.add_child(god_opt)

	var team_opt := OptionButton.new()
	for t in range(1, 5):
		team_opt.add_item("Time " + str(t))
	team_opt.selected = 0 if is_host else 1
	row.add_child(team_opt)

	return god_opt

func _add_setting(parent: VBoxContainer, label_text: String, options: Array) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(120, 0)
	row.add_child(lbl)

	var opt := OptionButton.new()
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for o in options:
		opt.add_item(str(o))
	row.add_child(opt)
	return opt

func _on_launch_pressed() -> void:
	var host_god: Dictionary = MAJOR_GODS[host_god_select.selected]
	var enemy_god: Dictionary = MAJOR_GODS[enemy_god_select.selected]
	var biomes := ["mediterranean", "nile", "midgard", "olympus"]
	var sizes := ["small", "standard", "large"]
	var modes := ["supremacy", "conquest", "lightning", "deathmatch"]

	GameState.active_campaign_id = ""
	GameState.active_pantheon = host_god["pantheon"]
	GameState.active_major_god = host_god["id"]
	GameState.enemy_pantheon = enemy_god["pantheon"]
	GameState.victory_condition = modes[game_type_select.selected]
	GameState.active_biome = biomes[map_select.selected]
	GameState.active_map_size = sizes[size_select.selected]
	GameState.fog_enabled = (fog_select.selected == 0)

	get_tree().change_scene_to_file("res://scenes/main.tscn")

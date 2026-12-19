# Pre-Game Menu Script - Age of Mythology: Olympus (Jogador Único / Partida Padrão)
# Baseado no fluxo oficial AoM (uipregame / game.cfg)
# Godot 4
extends Control

signal game_starting(map_size: String, civ1: String, civ2: String, settings: Dictionary)
signal signal_difficulty_changed(difficulty: int)
signal signal_map_selected(map_type: String)

const MAJOR_GODS := [
	{"id": "zeus_major", "label": "Zeus (Grego)", "pantheon": "greek"},
	{"id": "poseidon_major", "label": "Poseidon (Grego)", "pantheon": "greek"},
	{"id": "hades_major", "label": "Hades (Grego)", "pantheon": "greek"},
	{"id": "ra_major", "label": "Rá (Egípcio)", "pantheon": "egyptian"},
	{"id": "isis_major", "label": "Ísis (Egípcio)", "pantheon": "egyptian"},
	{"id": "set_major", "label": "Set (Egípcio)", "pantheon": "egyptian"},
	{"id": "odin_major", "label": "Odin (Nórdico)", "pantheon": "norse"},
	{"id": "thor_major", "label": "Thor (Nórdico)", "pantheon": "norse"},
	{"id": "loki_major", "label": "Loki (Nórdico)", "pantheon": "norse"},
	{"id": "kronos_major", "label": "Kronos (Atlante)", "pantheon": "atlantean"},
	{"id": "oranos_major", "label": "Oranos (Atlante)", "pantheon": "atlantean"},
	{"id": "gaia_major", "label": "Gaia (Atlante)", "pantheon": "atlantean"},
]

const DIFFICULTIES := ["Fácil", "Moderado", "Difícil", "Titã"]
const BIOMES := ["mediterranean", "desert", "norse", "atlantis"]
const MAP_SIZES := ["Pequeno", "Normal", "Grande"]
const GAME_MODES := ["Supremacia", "Conquista", "Deathmatch", "Relâmpago"]

var player_god_idx: int = 0
var enemy_god_idx: int = 6 # Odin padrão
var selected_difficulty: int = 1
var selected_biome: String = "mediterranean"
var selected_size: int = 1
var selected_mode: int = 0

var p1_god_opt: OptionButton
var ai_god_opt: OptionButton
var diff_opt: OptionButton
var biome_opt: OptionButton
var size_opt: OptionButton
var mode_opt: OptionButton
var fog_chk: CheckButton
var revealed_map_chk: CheckButton
var shared_resources_chk: CheckButton
var shared_population_chk: CheckButton
var locked_teams_chk: CheckButton
var cheats_chk: CheckButton
var record_game_chk: CheckButton
var coop_game_chk: CheckButton
var restrict_pauses_chk: CheckButton
var common_language_chk: CheckButton
var resources_opt: OptionButton

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.08, 0.07, 0.06, 1.0)
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 24
	root.offset_top = 18
	root.offset_right = -24
	root.offset_bottom = -18
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	# Header
	var header := HBoxContainer.new()
	root.add_child(header)

	var back_btn := Button.new()
	back_btn.text = "< Voltar"
	back_btn.pressed.connect(_on_back_pressed)
	header.add_child(back_btn)

	var title := Label.new()
	title.text = "Jogador Único — Partida Padrão (Skirmish)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	header.add_child(title)

	# Body
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 20)
	root.add_child(body)

	# Left Panel: Jogadores (Você vs IA)
	var players_panel := _make_panel("Jogadores")
	players_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(players_panel)
	var p_vbox := players_panel.get_node("InnerVBox") as VBoxContainer

	var p1_lbl := Label.new()
	p1_lbl.text = "Você (Time 1) — Deus Maior:"
	p_vbox.add_child(p1_lbl)
	p1_god_opt = OptionButton.new()
	for g in MAJOR_GODS:
		p1_god_opt.add_item(g["label"])
	p1_god_opt.select(player_god_idx)
	p1_god_opt.item_selected.connect(func(idx: int): player_god_idx = idx)
	p_vbox.add_child(p1_god_opt)

	var ai_lbl := Label.new()
	ai_lbl.text = "Oponente IA (Time 2) — Deus Maior:"
	p_vbox.add_child(ai_lbl)
	ai_god_opt = OptionButton.new()
	for g in MAJOR_GODS:
		ai_god_opt.add_item(g["label"])
	ai_god_opt.select(enemy_god_idx)
	ai_god_opt.item_selected.connect(func(idx: int): enemy_god_idx = idx)
	p_vbox.add_child(ai_god_opt)

	var diff_lbl := Label.new()
	diff_lbl.text = "Dificuldade da IA:"
	p_vbox.add_child(diff_lbl)
	diff_opt = OptionButton.new()
	for d in DIFFICULTIES:
		diff_opt.add_item(d)
	diff_opt.select(selected_difficulty)
	diff_opt.item_selected.connect(func(idx: int):
		selected_difficulty = idx
		signal_difficulty_changed.emit(idx)
	)
	p_vbox.add_child(diff_opt)

	# Right Panel: Configurações do Mapa e Regras
	var settings_panel := _make_panel("Configurações da Partida")
	settings_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(settings_panel)
	var s_vbox := settings_panel.get_node("InnerVBox") as VBoxContainer

	var b_lbl := Label.new()
	b_lbl.text = "Mapa / Bioma:"
	s_vbox.add_child(b_lbl)
	biome_opt = OptionButton.new()
	for b in BIOMES:
		biome_opt.add_item(b.capitalize())
	biome_opt.item_selected.connect(func(idx: int):
		selected_biome = BIOMES[idx]
		signal_map_selected.emit(selected_biome)
	)
	s_vbox.add_child(biome_opt)

	var m_lbl := Label.new()
	m_lbl.text = "Modo de Jogo:"
	s_vbox.add_child(m_lbl)
	mode_opt = OptionButton.new()
	for m in GAME_MODES:
		mode_opt.add_item(m)
	mode_opt.item_selected.connect(func(idx: int): selected_mode = idx)
	s_vbox.add_child(mode_opt)

	var sz_lbl := Label.new()
	sz_lbl.text = "Tamanho do Mapa:"
	s_vbox.add_child(sz_lbl)
	size_opt = OptionButton.new()
	for sz in MAP_SIZES:
		size_opt.add_item(sz)
	size_opt.select(selected_size)
	size_opt.item_selected.connect(func(idx: int): selected_size = idx)
	s_vbox.add_child(size_opt)

	fog_chk = CheckButton.new()
	fog_chk.text = "Névoa de Guerra (Fog of War)"
	fog_chk.button_pressed = true
	s_vbox.add_child(fog_chk)

	resources_opt = OptionButton.new()
	resources_opt.add_item("Recursos escassos")
	resources_opt.add_item("Recursos normais")
	resources_opt.add_item("Recursos abundantes")
	resources_opt.select(1)
	s_vbox.add_child(resources_opt)
	for item in [["Mapa revelado", "revealed_map"], ["Recursos compartilhados", "shared_resources"], ["População compartilhada", "shared_population"], ["Equipes bloqueadas", "locked_teams"], ["Permitir cheats", "cheats"], ["Gravar partida", "record_game"], ["Partida cooperativa", "coop_game"], ["Limitar pausas", "restrict_pauses"], ["Restringir ao idioma comum", "common_language"]]:
		var check := CheckButton.new()
		check.text = String(item[0])
		s_vbox.add_child(check)
		match String(item[1]):
			"revealed_map": revealed_map_chk = check
			"shared_resources": shared_resources_chk = check
			"shared_population": shared_population_chk = check
			"locked_teams": locked_teams_chk = check
			"cheats": cheats_chk = check
			"record_game":
				record_game_chk = check
				check.button_pressed = GameState.default_record_game
			"coop_game": coop_game_chk = check
			"restrict_pauses": restrict_pauses_chk = check
			"common_language":
				common_language_chk = check
				check.button_pressed = GameState.default_common_language

	var res_lbl := Label.new()
	res_lbl.text = "Recursos Iniciais (AoM Padrão):\nMadeira: 300 | Comida: 250 | Ouro: 100"
	res_lbl.add_theme_color_override("font_color", Color(0.75, 0.75, 0.7))
	s_vbox.add_child(res_lbl)

	# Start Button
	var start_btn := Button.new()
	start_btn.text = "Iniciar Partida"
	start_btn.custom_minimum_size = Vector2(0, 44)
	start_btn.pressed.connect(_on_start_game)
	root.add_child(start_btn)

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
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.add_theme_color_override("font_color", Color(0.96, 0.86, 0.52))
	vbox.add_child(lbl)
	return panel

func _on_start_game() -> void:
	var p1: Dictionary = MAJOR_GODS[player_god_idx]
	var ai: Dictionary = MAJOR_GODS[enemy_god_idx]
	var match_settings: Dictionary = {
		"difficulty": DIFFICULTIES[selected_difficulty],
		"mode": GAME_MODES[selected_mode],
		"fog_of_war": fog_chk.button_pressed,
		"visibility": "revealed" if revealed_map_chk.button_pressed else "normal",
		"world_resources": resources_opt.get_item_text(resources_opt.selected),
		"shared_resources": shared_resources_chk.button_pressed,
		"shared_population": shared_population_chk.button_pressed,
		"locked_teams": locked_teams_chk.button_pressed,
		"cheats": cheats_chk.button_pressed,
		"record_game": record_game_chk.button_pressed,
		"coop_game": coop_game_chk.button_pressed,
		"restrict_pauses": restrict_pauses_chk.button_pressed,
		"common_language": common_language_chk.button_pressed,
	}
	GameState.match_settings = match_settings.duplicate(true)
	game_starting.emit(MAP_SIZES[selected_size], p1["pantheon"], ai["pantheon"], match_settings)
	GameState.active_campaign_id = ""
	GameState.active_pantheon = p1["pantheon"]
	GameState.active_major_god = p1["id"]
	GameState.active_biome = selected_biome
	var resource_label: String = resources_opt.get_item_text(resources_opt.selected)
	GameState.starting_resources_mode = "abundant" if resource_label == "Recursos abundantes" else ("scarce" if resource_label == "Recursos escassos" else "standard")
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")

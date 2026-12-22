class_name MobileHUD
extends CanvasLayer
## HUD tatica Android (Bronze Imperial & Obsidiana — Fase 4) otimizada para polegares:
## - Faixa superior compacta (recursos, Era I-V, Neblina, Audio, Dia/Noite e Base)
## - Barra de Poderes Divinos (canto superior esquerdo) com custo de Favor e recarga ao vivo
## - Painel de Objetivos de Campanha (quando em Modo Campanha)
## - Minimapa Tatico Interativo (canto superior direito)
## - Zona do polegar esquerdo (Caixa, Aldeao, Exercito e resumo vivo)
## - Zona do polegar direito (Central contextual: 7 construcoes, treino cultural, 5 formacoes, 3 posturas, Heroi)
## - Tela inicial com abas Escaramuca Livre e Campanha Mitologica (5 Capitulos)

var _world: Node3D
var _camera_rig: Node3D
var _fog_system: Node3D
var _power_system: Node3D
var _minimap: Control

var _food_lbl: Label
var _wood_lbl: Label
var _gold_lbl: Label
var _favor_lbl: Label
var _pop_lbl: Label
var _age_lbl: Label
var _age_badge_icon: TextureRect = null
var _age_roman_labels: Array[Label] = []
var _match_time_lbl: Label
var _match_elapsed_seconds: float = 0.0
var _match_timer_accum: float = 0.0
var _game_menu_modal: Control = null
var _age_advancement_modal: Control = null
var _age_modal_cards_container: HBoxContainer = null
var _age_modal_title_lbl: Label = null
var _age_modal_subtitle_lbl: Label = null
var _age_modal_emblem_lbl: Label = null
var _age_modal_emblem_icon: TextureRect = null
var _age_modal_age_name_lbl: Label = null
var _age_modal_cost_lbl: Label = null
var _age_modal_time_lbl: Label = null
var _portrait_cache: Dictionary = {}
var _day_night_btn: Button
var _fog_btn: Button
var _audio_btn: Button
var _priority_btn: Button

var _power_bar_row: HBoxContainer
var _power_bar_left: HBoxContainer
var _power_bar_right: HBoxContainer
var _power_buttons: Dictionary = {}
var _campaign_panel: PanelContainer
var _campaign_title_lbl: Label
var _campaign_obj_vbox: VBoxContainer

# --- Era dos Deuses (T5) — Painel de invocacao divina ---
var _divine_panel: PanelContainer
var _divine_panel_visible: bool = false
var _divine_grid: GridContainer
var _divine_btn: Button  # Botao "Era dos Deuses" na top bar
var _divine_god_buttons: Dictionary = {}  # god_kind -> Button

var _box_btn: Button
var _selection_title: Label
var _selection_status: Label
var _command_grid: GridContainer
var _age_progress_bar: ProgressBar
var _top_age_progress_bar: ProgressBar
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _gfx_btn: Button

# --- Códice do Olimpo — Modal Rápido In-Game ---
var _codex_modal: PanelContainer
var _codex_modal_title: Label
var _codex_modal_category: Label
var _codex_modal_lore: Label
var _codex_modal_meta: VBoxContainer

# --- Card Central Clássico de Inspeção de Unidade / Edifício ---
var _unit_card_panel: PanelContainer
var _unit_card_portrait: TextureRect
var _unit_card_name: Label
var _unit_card_lvl: Label
var _unit_card_hp_bar: ProgressBar
var _unit_card_hp_lbl: Label
var _unit_card_stats_row: HBoxContainer
var _unit_card_banner_lbl: Label
var _unit_card_portrait_icon: Label

# --- Regras AoM: Cronometro de Maravilha e Dialogos de Gatilho ---
var _wonder_panel: PanelContainer
var _wonder_lbl: Label
var _wonder_progress_bar: ProgressBar
var _active_wonder_times: Dictionary = {"player": -1.0, "enemy": -1.0}

var _dialogue_panel: PanelContainer
var _tutorial_panel: PanelContainer
var _tutorial_step_lbl: Label
var _tutorial_text_lbl: Label
var _tutorial_steps: Array[String] = []
var _tutorial_step_idx: int = 0
var _dialogue_speaker_lbl: Label
var _dialogue_text_lbl: Label
var _dialogue_tween: Tween

var _start_overlay: ColorRect
var _start_mode: String = "skirmish"
var _skirmish_box: VBoxContainer
var _campaign_box: VBoxContainer
var _mode_skirmish_btn: Button
var _mode_campaign_btn: Button
var _chosen_pantheon: String = "greek"
var _chosen_biome: String = "mediterranean"
var _chosen_difficulty: String = "normal"
var _chosen_chapter: String = "olympus_dawn"
var _chosen_resources_mode: String = "standard"
var _pantheon_buttons: Dictionary = {}
var _biome_buttons: Dictionary = {}
var _diff_buttons: Dictionary = {}
var _res_mode_buttons: Dictionary = {}
var _chapter_buttons: Dictionary = {}
var _chosen_random_map_preset: String = "cidadela_do_olimpo"
var _random_map_buttons: Dictionary = {}
var _random_map_desc_label: Label
var _pantheon_desc_label: Label
var _chapter_desc_label: Label

var _end_overlay: ColorRect
var _end_title_label: Label
var _end_subtitle_label: Label
var _hud_refresh_accum: float = 0.0


func _ready() -> void:
	var _olympus_theme: Theme = AomUiThemeLoader.build_olympus_theme()
	call_deferred("_apply_olympus_theme_to_controls", _olympus_theme)
	layer = 10
	_world = get_node_or_null("../BattleWorld") as Node3D
	_camera_rig = get_node_or_null("../TouchRTSCamera") as Node3D
	_fog_system = get_node_or_null("../FogOfWarSystem") as Node3D
	_power_system = get_node_or_null("../DivinePowerSystem") as Node3D

	_build_classic_hud_frame()
	_build_top_bar()
	_build_divine_power_bar()
	_build_campaign_objectives_panel()
	_build_minimap_dock()
	_build_bottom_left_zone()
	_build_unit_inspection_card()
	_build_bottom_right_commands()
	_build_toast_banner()
	_build_wonder_countdown_panel()
	_build_narrative_dialogue_panel()
	_build_tutorial_panel()
	_build_pantheon_start_overlay()
	_build_end_match_overlay()
	_build_divine_invocation_ui()
	_build_age_advancement_modal()
	_connect_world_rules_and_triggers()

	GameState.match_started_signal.connect(_on_match_started)
	GameState.match_ended.connect(_on_match_ended)
	GameState.resources_changed.connect(_on_resources_changed)
	GameState.population_changed.connect(_on_population_changed)
	GameState.age_changed.connect(_on_age_changed)
	GameState.age_advance_progress.connect(_on_age_advance_progress)
	GameState.minor_god_chosen_signal.connect(func(_a: int, _s: Dictionary) -> void: _rebuild_divine_power_bar())
	GameState.lighting_changed.connect(_on_lighting_changed)
	GameState.fog_toggled.connect(_on_fog_toggled)
	GameState.audio_muted_changed.connect(_on_audio_muted_changed)
	GameState.selection_changed.connect(_on_selection_changed)
	GameState.build_mode_changed.connect(_on_build_mode_changed)
	GameState.power_target_mode_changed.connect(_on_power_target_mode_changed)
	GameState.campaign_objectives_changed.connect(_on_campaign_objectives_changed)
	GameState.formation_changed.connect(_on_tactics_changed)
	GameState.stance_changed.connect(_on_tactics_changed)
	GameState.notification_emitted.connect(_on_notification)
	if GameState.has_signal("player_under_attack"):
		GameState.player_under_attack.connect(_on_player_under_attack)
	_build_under_attack_vignette()
	GameState.divine_summoned_signal.connect(_on_divine_summoned)
	GameState.divine_summon_blocked.connect(_on_divine_summon_blocked)
	GameState.villager_priority_changed.connect(_on_villager_priority_changed)
	GameState.wonder_age_activated.connect(_on_wonder_age_activated)
	GameState.titan_summoned.connect(_on_titan_summoned)

	if SaveLoadSystem != null:
		SaveLoadSystem.load_completed.connect(func(_ok: bool) -> void:
			_sync_all_hud_state()
		)

	# Se a partida já estiver em andamento (ou veio de savegame), sincroniza o HUD imediatamente
	if GameState.match_started:
		_sync_all_hud_state()


func _sync_all_hud_state() -> void:
	if _start_overlay != null:
		_start_overlay.visible = false
	if _end_overlay != null:
		_end_overlay.visible = false
	_on_resources_changed(GameState.resources)
	_on_population_changed(GameState.population_used, GameState.population_cap)
	_on_age_changed(GameState.current_age)
	if GameState.is_wonder_age and _age_lbl != null:
		_age_lbl.text = "🌟 Era da Maravilha"
	_update_priority_btn_label(GameState.villager_priority_preset)
	_rebuild_divine_power_bar()
	_rebuild_command_grid()
	_on_tactics_changed("")
	if _minimap != null:
		_minimap.queue_redraw()


func _process(delta: float) -> void:
	if GameState.match_started and GameState.match_result.is_empty():
		_match_elapsed_seconds += delta
		_match_timer_accum += delta
		if _match_timer_accum >= 1.0:
			_match_timer_accum = 0.0
			_update_match_time_display()

	if not GameState.match_started:
		return
	if GameState.selected_entities.size() == 1 and is_instance_valid(GameState.selected_entities[0]):
		var ent: Node = GameState.selected_entities[0]
		if ent.has_method("get_status_text"):
			_selection_status.text = ent.get_status_text()
	_box_btn.button_pressed = GameState.box_select_mode

	_hud_refresh_accum += delta
	if _hud_refresh_accum >= 0.35:
		_hud_refresh_accum = 0.0
		_refresh_power_buttons_state()


var _classic_hud_frame: TextureRect = null
var _classic_hud_top_frame: TextureRect = null

func _apply_olympus_theme_to_controls(t: Theme) -> void:
	if t == null:
		return
	for child in get_children():
		if child is Control:
			(child as Control).theme = t


func _build_classic_hud_frame() -> void:
	const FRAME_PATH: String = "res://assets/ui/aom/hud_greek_frame.png"
	var tex: Texture2D = null
	if ResourceLoader.exists(FRAME_PATH):
		tex = load(FRAME_PATH) as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(FRAME_PATH)
		if FileAccess.file_exists(abs_path):
			var img: Image = Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	if tex == null:
		return

	# 1. No AoM original (uimain.xmb) o topo é aberto: oculta a faixa preta gigante de ponta a ponta
	_classic_hud_top_frame = TextureRect.new()
	_classic_hud_top_frame.name = "ClassicGreekTopFrame"
	_classic_hud_top_frame.visible = false
	_classic_hud_top_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_classic_hud_top_frame)

	# 2. Container transparente raiz para os cards flutuantes inferiores (mapa 3D visível entre os cards)
	_classic_hud_frame = TextureRect.new()
	_classic_hud_frame.name = "ClassicGreekBottomFrame"
	_classic_hud_frame.texture = null
	_classic_hud_frame.anchor_left = 0.0
	_classic_hud_frame.anchor_right = 1.0
	_classic_hud_frame.anchor_top = 0.78
	_classic_hud_frame.anchor_bottom = 1.0
	_classic_hud_frame.offset_left = 10.0
	_classic_hud_frame.offset_right = -10.0
	_classic_hud_frame.offset_top = 0.0
	_classic_hud_frame.offset_bottom = -8.0
	_classic_hud_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_classic_hud_frame)


const DEBUG_HUD_SLOTS: bool = false

const HUD_SLOTS: Dictionary = {
	"resources": Rect2(0.0000, 0.0000, 0.0000, 0.0000),
	"commands":  Rect2(0.0000, 0.0000, 0.4400, 1.0000),
	"portrait":  Rect2(0.4550, 0.0800, 0.1000, 0.8600),
	"info":      Rect2(0.5620, 0.0800, 0.2150, 0.8600),
	"minimap":   Rect2(0.7650, 0.0800, 0.2200, 0.8400),
	"enemies":   Rect2(0.3477, 0.0238, 0.2910, 0.1190),
}

func _attach_to_hud_slot(ctrl: Control, slot_name: String, pad: float = 0.0) -> void:
	var r: Rect2 = HUD_SLOTS.get(slot_name, Rect2(0.0, 0.0, 1.0, 1.0))
	ctrl.anchor_left = r.position.x
	ctrl.anchor_top = r.position.y
	ctrl.anchor_right = r.end.x
	ctrl.anchor_bottom = r.end.y
	ctrl.offset_left = pad
	ctrl.offset_top = pad
	ctrl.offset_right = -pad
	ctrl.offset_bottom = -pad
	if _classic_hud_frame != null:
		_classic_hud_frame.add_child(ctrl)
	else:
		add_child(ctrl)


func _build_top_bar() -> void:
	# 1. Container invisível para manter ativas as referências dos botões de controle e debug
	# sem exibi-los na tela de jogo (atendendo à solicitação "esconder isso aí")
	var hidden_controls := Control.new()
	hidden_controls.name = "HiddenActionControls"
	hidden_controls.visible = false
	add_child(hidden_controls)

	var base_btn := _make_action_button("🏛 Base", false, 68.0, 40.0)
	base_btn.pressed.connect(func() -> void:
		if _world != null:
			_world.focus_town_center()
	)
	hidden_controls.add_child(base_btn)

	_priority_btn = _make_action_button("⚖️ Equil", false, 82.0, 40.0)
	_priority_btn.pressed.connect(func() -> void:
		var next_preset: String = GameState.cycle_villager_priority()
		_update_priority_btn_label(next_preset)
	)
	hidden_controls.add_child(_priority_btn)

	_fog_btn = _make_action_button("🌫 Neblina", false, 78.0, 40.0)
	_fog_btn.pressed.connect(func() -> void: GameState.toggle_fog_of_war())
	hidden_controls.add_child(_fog_btn)

	_audio_btn = _make_action_button("🔊 Som", false, 64.0, 40.0)
	_audio_btn.pressed.connect(func() -> void: GameState.toggle_audio_muted())
	hidden_controls.add_child(_audio_btn)

	_day_night_btn = _make_action_button("🌙 Noite", false, 72.0, 40.0)
	_day_night_btn.pressed.connect(func() -> void: GameState.toggle_day_night())
	hidden_controls.add_child(_day_night_btn)

	_gfx_btn = _make_action_button("🖥️ GFX", false, 72.0, 40.0)
	_gfx_btn.pressed.connect(_on_cycle_gfx_preset_pressed)
	hidden_controls.add_child(_gfx_btn)

	var atmos_btn := _make_action_button("🌤️ Clima", false, 72.0, 40.0)
	atmos_btn.pressed.connect(_on_cycle_atmosphere_pressed)
	hidden_controls.add_child(atmos_btn)

	var save_btn := _make_action_button("💾 Salvar", false, 72.0, 40.0)
	save_btn.pressed.connect(func() -> void:
		SaveLoadSystem.save_game(_world, _camera_rig)
	)
	hidden_controls.add_child(save_btn)

	var load_btn := _make_action_button("📂 Carregar", false, 78.0, 40.0)
	load_btn.pressed.connect(func() -> void:
		SaveLoadSystem.load_game()
	)
	hidden_controls.add_child(load_btn)

	_divine_btn = _make_action_button("⚡ Deuses", true, 78.0, 40.0)
	_divine_btn.visible = false
	_divine_btn.pressed.connect(func() -> void:
		_toggle_divine_panel()
	)
	hidden_controls.add_child(_divine_btn)

	# 2. Medalhão Circular Imperial Ômega (Canto Superior Esquerdo - Abre Menu de Jogo)
	_build_omega_emblem()

	# 3. Placa Imperial Suspensa Centralizada de Recursos, Era e Tempo de Partida
	_build_imperial_resource_tablet()


func _build_omega_emblem() -> void:
	var omega_btn := Button.new()
	omega_btn.name = "OmegaEmblemBtn"
	omega_btn.anchor_left = 0.0
	omega_btn.anchor_top = 0.0
	omega_btn.offset_left = 16.0
	omega_btn.offset_top = 10.0
	omega_btn.custom_minimum_size = Vector2(54.0, 54.0)
	omega_btn.focus_mode = Control.FOCUS_NONE

	var sb_normal := StyleBoxFlat.new()
	sb_normal.bg_color = Color(0.06, 0.12, 0.22, 0.96) # Azul Egeu profundo imperial
	sb_normal.border_color = Color(0.88, 0.74, 0.32, 1.0) # Ouro imperial
	sb_normal.border_width_left = 3
	sb_normal.border_width_top = 3
	sb_normal.border_width_right = 3
	sb_normal.border_width_bottom = 3
	sb_normal.set_corner_radius_all(27)
	sb_normal.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	sb_normal.shadow_size = 6
	sb_normal.shadow_offset = Vector2(0.0, 2.0)

	var sb_hover := sb_normal.duplicate() as StyleBoxFlat
	sb_hover.border_color = Color(1.0, 0.90, 0.45, 1.0)
	sb_hover.bg_color = Color(0.09, 0.18, 0.32, 0.98)

	var sb_pressed := sb_normal.duplicate() as StyleBoxFlat
	sb_pressed.border_color = Color(0.72, 0.58, 0.20, 1.0)
	sb_pressed.bg_color = Color(0.04, 0.08, 0.16, 0.98)

	omega_btn.add_theme_stylebox_override("normal", sb_normal)
	omega_btn.add_theme_stylebox_override("hover", sb_hover)
	omega_btn.add_theme_stylebox_override("pressed", sb_pressed)
	omega_btn.add_theme_stylebox_override("focus", sb_normal)

	omega_btn.text = "Ω"
	omega_btn.add_theme_font_size_override("font_size", 28)
	omega_btn.add_theme_color_override("font_color", Color("#ffd700"))
	omega_btn.add_theme_color_override("font_hover_color", Color("#fff3b0"))
	omega_btn.add_theme_color_override("font_pressed_color", Color("#d4af37"))

	omega_btn.pressed.connect(func() -> void:
		_toggle_game_menu()
	)
	add_child(omega_btn)


func _toggle_game_menu() -> void:
	if _game_menu_modal != null and is_instance_valid(_game_menu_modal):
		_game_menu_modal.visible = not _game_menu_modal.visible
		return
	_build_game_menu_modal()


func _build_game_menu_modal() -> void:
	_game_menu_modal = Control.new()
	_game_menu_modal.name = "GameMenuModal"
	_game_menu_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game_menu_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_game_menu_modal)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.04, 0.08, 0.78)
	_game_menu_modal.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220.0
	panel.offset_right = 220.0
	panel.offset_top = -230.0
	panel.offset_bottom = 230.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var sb_menu := StyleBoxFlat.new()
	sb_menu.bg_color = Color(0.06, 0.08, 0.14, 0.98)
	sb_menu.border_color = Color(0.88, 0.74, 0.32, 1.0)
	sb_menu.border_width_left = 3
	sb_menu.border_width_right = 3
	sb_menu.border_width_top = 3
	sb_menu.border_width_bottom = 3
	sb_menu.set_corner_radius_all(10)
	sb_menu.shadow_color = Color(0.0, 0.0, 0.0, 0.75)
	sb_menu.shadow_size = 14
	panel.add_theme_stylebox_override("panel", sb_menu)
	_game_menu_modal.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(vbox)

	var title_lbl := Label.new()
	title_lbl.text = "🏛️ AGE OF MYTHOLOGY: OLYMPUS"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 15, Color("#ffd700"), 2)
	vbox.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "MENU DE OPÇÕES & GESTÃO DA PARTIDA"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 11, Color("#94a3b8"), 1)
	vbox.add_child(sub_lbl)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	# Grid de Configurações Táticas e Visuais (2 Colunas)
	var opt_grid := GridContainer.new()
	opt_grid.columns = 2
	opt_grid.add_theme_constant_override("h_separation", 8)
	opt_grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(opt_grid)

	# 1. GFX Preset
	var cur_gfx: Node = get_node_or_null("/root/OlympusGfxManager")
	var initial_gfx_name: String = "Normal"
	if cur_gfx != null:
		var p_info: Dictionary = cur_gfx.call("get_preset_info", int(cur_gfx.get("current_tier")))
		initial_gfx_name = String(p_info.get("name", "Perfil")).split(" ")[0]
	var gfx_btn := _make_menu_modal_btn("🖥️ GFX: %s" % initial_gfx_name, Color("#38bdf8"))
	gfx_btn.custom_minimum_size = Vector2(188.0, 34.0)
	gfx_btn.pressed.connect(func() -> void:
		_on_cycle_gfx_preset_pressed()
		var gfx: Node = get_node_or_null("/root/OlympusGfxManager")
		if gfx != null:
			var p_info: Dictionary = gfx.call("get_preset_info", int(gfx.get("current_tier")))
			gfx_btn.text = "🖥️ GFX: %s" % String(p_info.get("name", "Perfil")).split(" ")[0]
	)
	opt_grid.add_child(gfx_btn)

	# 2. Neblina de Guerra
	var fog_btn := _make_menu_modal_btn("🌫️ Neblina: %s" % ("ON" if GameState.fog_enabled else "OFF"), Color("#a78bfa"))
	fog_btn.custom_minimum_size = Vector2(188.0, 34.0)
	fog_btn.pressed.connect(func() -> void:
		GameState.toggle_fog_of_war()
		fog_btn.text = "🌫️ Neblina: %s" % ("ON" if GameState.fog_enabled else "OFF")
	)
	opt_grid.add_child(fog_btn)

	# 3. Áudio / Som
	var audio_btn := _make_menu_modal_btn("🔊 Som: %s" % ("MUDO" if GameState.audio_muted else "ATIVO"), Color("#4ade80"))
	audio_btn.custom_minimum_size = Vector2(188.0, 34.0)
	audio_btn.pressed.connect(func() -> void:
		GameState.toggle_audio_muted()
		audio_btn.text = "🔊 Som: %s" % ("MUDO" if GameState.audio_muted else "ATIVO")
	)
	opt_grid.add_child(audio_btn)

	# 4. Dia / Noite
	var day_night_btn := _make_menu_modal_btn("☀️ / 🌙 Dia & Noite", Color("#fde047"))
	day_night_btn.custom_minimum_size = Vector2(188.0, 34.0)
	day_night_btn.pressed.connect(func() -> void:
		GameState.toggle_day_night()
	)
	opt_grid.add_child(day_night_btn)

	# 5. Clima Mítico
	var atmos_btn := _make_menu_modal_btn("🌤️ Clima & Céu", Color("#f97316"))
	atmos_btn.custom_minimum_size = Vector2(188.0, 34.0)
	atmos_btn.pressed.connect(func() -> void:
		_on_cycle_atmosphere_pressed()
	)
	opt_grid.add_child(atmos_btn)

	# 6. Prioridade de Aldeões
	var priority_btn := _make_menu_modal_btn("⚖️ Aldeões: %s" % GameState.villager_priority_preset.capitalize(), Color("#e879f9"))
	priority_btn.custom_minimum_size = Vector2(188.0, 34.0)
	priority_btn.pressed.connect(func() -> void:
		var next_p: String = GameState.cycle_villager_priority()
		priority_btn.text = "⚖️ Aldeões: %s" % next_p.capitalize()
	)
	opt_grid.add_child(priority_btn)

	var cam_pitch_btn := _make_menu_modal_btn("🎥 Câmera: Clássica (48°)", Color("#f59e0b"))
	cam_pitch_btn.custom_minimum_size = Vector2(188.0, 34.0)
	cam_pitch_btn.pressed.connect(func() -> void:
		if _camera_rig != null and _camera_rig.has_method("cycle_pitch_preset"):
			var preset_lbl: String = String(_camera_rig.call("cycle_pitch_preset"))
			cam_pitch_btn.text = "🎥 Câmera: %s" % preset_lbl
	)
	opt_grid.add_child(cam_pitch_btn)

	var sep2 := HSeparator.new()
	vbox.add_child(sep2)

	# Ações de Gestão de Partida (Linhas inteiras)
	var save_btn := _make_menu_modal_btn("💾 Salvar Partida", Color("#38bdf8"))
	save_btn.pressed.connect(func() -> void:
		SaveLoadSystem.save_game(_world, _camera_rig)
		_on_notification("Partida salva com sucesso!", false)
		_game_menu_modal.visible = false
	)
	vbox.add_child(save_btn)

	var load_btn := _make_menu_modal_btn("📂 Carregar Partida", Color("#a78bfa"))
	load_btn.pressed.connect(func() -> void:
		SaveLoadSystem.load_game()
		_game_menu_modal.visible = false
	)
	vbox.add_child(load_btn)

	var resume_btn := _make_menu_modal_btn("▶️ Continuar Partida", Color("#22c55e"))
	resume_btn.pressed.connect(func() -> void:
		_game_menu_modal.visible = false
	)
	vbox.add_child(resume_btn)

	var quit_btn := _make_menu_modal_btn("🏛️ Sair para o Menu Principal", Color("#ef4444"))
	quit_btn.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)
	vbox.add_child(quit_btn)


func _make_menu_modal_btn(text: String, accent_color: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(260.0, 36.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.14, 0.22, 0.95)
	sb.border_color = accent_color
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", sb)

	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(0.14, 0.20, 0.32, 0.98)
	sb_h.border_color = Color(1.0, 1.0, 1.0, 1.0)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", Color("#f8fafc"))
	return btn


func _build_imperial_resource_tablet() -> void:
	# Container Principal Centralizado no Topo (Relógio e Era logo abaixo dos 4 Poderes Divinos)
	var top_vbox := VBoxContainer.new()
	top_vbox.name = "ImperialTopBarRoot"
	top_vbox.anchor_left = 0.5
	top_vbox.anchor_right = 0.5
	top_vbox.anchor_top = 0.0
	top_vbox.anchor_bottom = 0.0
	top_vbox.offset_left = -275.0
	top_vbox.offset_right = 275.0
	top_vbox.offset_top = 86.0
	top_vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top_vbox.add_theme_constant_override("separation", 3)
	top_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(top_vbox)

	# 1. BARRA HORIZONTAL FLUTUANTE DE RECURSOS (Topo Direito)
	var res_panel := PanelContainer.new()
	res_panel.name = "FloatingResourcesBar"
	res_panel.anchor_left = 1.0
	res_panel.anchor_right = 1.0
	res_panel.anchor_top = 0.0
	res_panel.anchor_bottom = 0.0
	res_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	res_panel.offset_left = -360.0
	res_panel.offset_right = -14.0
	res_panel.offset_top = 16.0
	var res_sb := StyleBoxFlat.new()
	res_sb.bg_color = Color(0.04, 0.06, 0.10, 0.88)
	res_sb.border_color = Color(0.83, 0.69, 0.25, 0.90)
	res_sb.set_border_width_all(1)
	res_sb.set_corner_radius_all(8)
	res_sb.content_margin_left = 8
	res_sb.content_margin_right = 8
	res_sb.content_margin_top = 4
	res_sb.content_margin_bottom = 4
	res_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	res_sb.shadow_size = 6
	res_panel.add_theme_stylebox_override("panel", res_sb)
	add_child(res_panel)

	var res_col := HBoxContainer.new()
	res_col.name = "ImperialResourcesColumn"
	res_col.add_theme_constant_override("separation", 6)
	res_panel.add_child(res_col)

	var make_res_box := func(item_container: Control) -> PanelContainer:
		var box := PanelContainer.new()
		box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var sb_box := StyleBoxFlat.new()
		sb_box.bg_color = Color(0.14, 0.11, 0.09, 0.72)
		sb_box.border_color = Color(0.68, 0.53, 0.31, 0.65)
		sb_box.set_border_width_all(1)
		sb_box.set_corner_radius_all(3)
		sb_box.content_margin_left = 6
		sb_box.content_margin_right = 6
		sb_box.content_margin_top = 1
		sb_box.content_margin_bottom = 1
		box.add_theme_stylebox_override("panel", sb_box)
		box.add_child(item_container)
		return box

	# 1B. 4 SLOTS DE PODERES DIVINOS encaixados nos pixels exatos dos 4 nichos escuros da moldura superior
	var powers_dock := HBoxContainer.new()
	powers_dock.name = "ClassicDivinePowersDock"
	powers_dock.anchor_left = 0.4258
	powers_dock.anchor_right = 0.5801
	powers_dock.anchor_top = 0.0
	powers_dock.anchor_bottom = 0.0
	powers_dock.offset_left = 0.0
	powers_dock.offset_right = 0.0
	powers_dock.offset_top = 29.0
	powers_dock.offset_bottom = 83.0
	powers_dock.add_theme_constant_override("separation", 10)
	add_child(powers_dock)
	_power_bar_row = powers_dock

	# 1. Alimento (Carne HD)
	var food_data := _make_imperial_resource_item("res://assets/ui/icons/resources/olympus_res_resource_food.png", "🥩", "1,420")
	_food_lbl = food_data["label"]
	res_col.add_child(make_res_box.call(food_data["container"]))

	# 2. Madeira (Feixe de Madeira HD)
	var wood_data := _make_imperial_resource_item("res://assets/ui/icons/resources/olympus_res_resource_wood.png", "🪵", "2,150")
	_wood_lbl = wood_data["label"]
	res_col.add_child(make_res_box.call(wood_data["container"]))

	# 3. Ouro (Pilha de Ouro HD)
	var gold_data := _make_imperial_resource_item("res://assets/ui/icons/resources/olympus_res_resource_gold.png", "🪙", "1,880")
	_gold_lbl = gold_data["label"]
	res_col.add_child(make_res_box.call(gold_data["container"]))

	# 4. Favor Divino (Escudo Grego HD)
	var favor_data := _make_imperial_resource_item("res://assets/ui/icons/resources/olympus_res_resource_favor.png", "🛡️", "460")
	_favor_lbl = favor_data["label"]
	res_col.add_child(make_res_box.call(favor_data["container"]))

	# 5. População (Guerreiros Espartanos HD)
	var pop_data := _make_imperial_resource_item("res://assets/ui/icons/resources/olympus_res_resource_population.png", "👥", "85/120")
	_pop_lbl = pop_data["label"]
	res_col.add_child(make_res_box.call(pop_data["container"]))

	# 2. LINHA SUPERIOR CENTRAL: 2 Poderes na Esquerda | Relógio e Seletor de Era no Meio | 2 Poderes na Direita
	var sub_row := HBoxContainer.new()
	sub_row.name = "ImperialSubRow"
	sub_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sub_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub_row.add_theme_constant_override("separation", 6)
	top_vbox.add_child(sub_row)

	# Bloco Esquerdo: 2 Poderes Divinos (Era 1 e Era 2)
	_power_bar_left = HBoxContainer.new()
	_power_bar_left.name = "PowerBarLeft"
	_power_bar_left.alignment = BoxContainer.ALIGNMENT_CENTER
	_power_bar_left.add_theme_constant_override("separation", 4)
	sub_row.add_child(_power_bar_left)

	# Bloco Central: Emblema com Era e Relógio de Partida
	var center_badge := _build_center_era_and_clock_badge()
	sub_row.add_child(center_badge)

	# Bloco Direito: 2 Poderes Divinos (Era 3 e Era 4)
	_power_bar_right = HBoxContainer.new()
	_power_bar_right.name = "PowerBarRight"
	_power_bar_right.alignment = BoxContainer.ALIGNMENT_CENTER
	_power_bar_right.add_theme_constant_override("separation", 4)
	sub_row.add_child(_power_bar_right)


func _build_center_era_and_clock_badge() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "CenterEraClockBadge"
	panel.custom_minimum_size = Vector2(200.0, 36.0)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.11, 0.93)
	sb.border_color = Color(0.92, 0.78, 0.35, 0.92)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 3
	sb.border_blend = true
	sb.set_corner_radius_all(8)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.60)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0.0, 4.0)
	sb.anti_aliasing = true
	panel.add_theme_stylebox_override("panel", sb)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 8)
	m.add_theme_constant_override("margin_right", 8)
	m.add_theme_constant_override("margin_top", 2)
	m.add_theme_constant_override("margin_bottom", 2)
	panel.add_child(m)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	m.add_child(vbox)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(hbox)

	# Botão de Era (interativo — medalhão da Era I-V + nome)
	var age_btn := Button.new()
	age_btn.name = "ImperialAgeBtn"
	age_btn.focus_mode = Control.FOCUS_NONE
	age_btn.flat = true
	age_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	age_btn.custom_minimum_size = Vector2(142.0, 30.0)
	age_btn.pressed.connect(_on_age_badge_pressed)

	var age_btn_row := HBoxContainer.new()
	age_btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	age_btn_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	age_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	age_btn_row.add_theme_constant_override("separation", 5)
	age_btn.add_child(age_btn_row)

	_age_badge_icon = TextureRect.new()
	_age_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_age_badge_icon.custom_minimum_size = Vector2(24.0, 24.0)
	_age_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_age_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_age_badge_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var init_age_tex: Texture2D = _resolve_age_icon(GameState.current_age)
	_age_badge_icon.texture = init_age_tex
	_age_badge_icon.visible = init_age_tex != null
	age_btn_row.add_child(_age_badge_icon)

	var cur_age_name: String = PantheonCatalog.get_age_name(GameState.current_age)
	_age_lbl = Label.new()
	_age_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_age_lbl.text = cur_age_name if init_age_tex != null else ("🏛️ %s ⚡" % cur_age_name)
	_age_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 11, Color("#fef3c7"), 1)
	_age_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_age_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_age_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_age_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	age_btn_row.add_child(_age_lbl)
	hbox.add_child(age_btn)

	# Divisor vertical dourado
	var sep := Label.new()
	sep.text = "|"
	sep.add_theme_color_override("font_color", Color(0.85, 0.72, 0.32, 0.4))
	sep.add_theme_font_size_override("font_size", 12)
	sep.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hbox.add_child(sep)

	# Relógio de Partida
	_match_time_lbl = Label.new()
	_match_time_lbl.name = "ImperialMatchTimeLbl"
	_match_time_lbl.text = "⏱️ 00:00"
	_match_time_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_match_time_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 11, Color("#fde047"), 1)
	hbox.add_child(_match_time_lbl)

	# Barra de progresso discreta abaixo do tempo/era (visível apenas ao evoluir de era)
	_top_age_progress_bar = ProgressBar.new()
	_top_age_progress_bar.name = "TopAgeProgressBar"
	_top_age_progress_bar.min_value = 0.0
	_top_age_progress_bar.max_value = 100.0
	_top_age_progress_bar.value = 0.0
	_top_age_progress_bar.show_percentage = false
	_top_age_progress_bar.custom_minimum_size = Vector2(0.0, 4.0)
	_top_age_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_age_progress_bar.visible = false

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.02, 0.03, 0.06, 0.85)
	bar_bg.set_corner_radius_all(2)
	_top_age_progress_bar.add_theme_stylebox_override("background", bar_bg)

	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#f59e0b")
	bar_fill.set_corner_radius_all(2)
	_top_age_progress_bar.add_theme_stylebox_override("fill", bar_fill)
	vbox.add_child(_top_age_progress_bar)

	return panel


func _on_age_badge_pressed() -> void:
	if GameState.is_advancing_age:
		GameState.notify("Já avançando para a próxima Era...", false)
		return
	if GameState.current_age >= 5:
		GameState.notify("Era Máxima (%s) já alcançada!" % PantheonCatalog.get_age_name(5), false)
		return
	var target_age: int = GameState.current_age + 1
	_open_age_advancement_modal(target_age)


func _update_match_time_display() -> void:
	if _match_time_lbl == null:
		return
	var total_sec: int = int(_match_elapsed_seconds)
	var mins: int = total_sec / 60
	var secs: int = total_sec % 60
	if mins >= 60:
		var hours: int = mins / 60
		mins = mins % 60
		_match_time_lbl.text = "⏱️ %02d:%02d:%02d" % [hours, mins, secs]
	else:
		_match_time_lbl.text = "⏱️ %02d:%02d" % [mins, secs]


func _make_tablet_wing(is_left: bool) -> Control:
	var wing := Panel.new()
	wing.custom_minimum_size = Vector2(16.0, 36.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.72, 0.58, 0.22, 0.95) # Bronze/ouro antigo metálico
	sb.border_color = Color(0.92, 0.82, 0.45, 1.0) # Borda ouro brilhante
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	if is_left:
		sb.border_width_left = 3
		sb.border_width_right = 0
		sb.corner_radius_top_left = 6
		sb.corner_radius_bottom_left = 2
	else:
		sb.border_width_right = 3
		sb.border_width_left = 0
		sb.corner_radius_top_right = 6
		sb.corner_radius_bottom_right = 2
	wing.add_theme_stylebox_override("panel", sb)
	return wing


func _make_imperial_resource_item(icon_path: String, fallback_emoji: String, initial_val: String) -> Dictionary:
	var item_hbox := HBoxContainer.new()
	item_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	item_hbox.add_theme_constant_override("separation", 5)

	var icon_loaded: bool = false
	if not icon_path.is_empty():
		var tex: Texture2D = null
		# Carregamento direto de alta fidelidade: ignora .ctex corrompido ou desatualizado
		var global_p: String = ProjectSettings.globalize_path(icon_path)
		if FileAccess.file_exists(global_p):
			var img := Image.load_from_file(global_p)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
		if tex == null and ResourceLoader.exists(icon_path):
			tex = load(icon_path) as Texture2D

		if tex != null:
			var trect := TextureRect.new()
			trect.texture = tex
			trect.custom_minimum_size = Vector2(22.0, 22.0)
			trect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			trect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			item_hbox.add_child(trect)
			icon_loaded = true

	if not icon_loaded:
		var fallback_lbl := Label.new()
		fallback_lbl.text = fallback_emoji
		fallback_lbl.add_theme_font_size_override("font_size", 14)
		item_hbox.add_child(fallback_lbl)

	var val_lbl := Label.new()
	val_lbl.text = initial_val
	val_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.RESOURCE_VALUE, 13, Color("#fef3c7"), 2)
	item_hbox.add_child(val_lbl)

	return {"container": item_hbox, "label": val_lbl}


func _make_imperial_divider() -> Control:
	var sep := Label.new()
	sep.text = "|"
	sep.add_theme_font_size_override("font_size", 14)
	sep.add_theme_color_override("font_color", Color(0.83, 0.69, 0.22, 0.45))
	sep.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return sep


func _format_number(val: int) -> String:
	var s: String = str(abs(val))
	var res: String = ""
	var count: int = 0
	for i in range(s.length() - 1, -1, -1):
		res = s[i] + res
		count += 1
		if count % 3 == 0 and i > 0:
			res = "," + res
	return ("-" if val < 0 else "") + res


func _on_cycle_atmosphere_pressed() -> void:
	var atmos := get_node_or_null("/root/OlympusAtmosphereDirector") as OlympusAtmosphereDirector
	if atmos != null:
		atmos.cycle_next_preset()
		var p_name := OlympusAtmosphereDirector.get_current_preset_name()
		GameState.notify("Atmosfera Mítica: %s" % p_name, false)


func _on_cycle_gfx_preset_pressed() -> void:
	var gfx: Node = get_node_or_null("/root/OlympusGfxManager")
	if gfx == null:
		return
	var cur: int = int(gfx.get("current_tier"))
	var next_tier: int = (cur + 1) % 4
	gfx.call("set_quality_preset", next_tier, true)
	var p_info: Dictionary = gfx.call("get_preset_info", next_tier)
	var t_name: String = String(p_info.get("name", "Perfil"))
	if _gfx_btn != null:
		var short_name: String = t_name.split(" ")[0]
		_gfx_btn.text = "🖥️ %s" % short_name
	GameState.notify("Perfil Gráfico: %s (%s, %s)" % [t_name, String(p_info.get("res_scale", "")), String(p_info.get("fps_cap", ""))], false)



func _build_divine_power_bar() -> void:
	# A barra de poderes divinos agora é integrada diretamente na Top Bar (2 à esquerda, Relógio e Era no centro, 2 à direita)
	_rebuild_divine_power_bar()


func _rebuild_divine_power_bar() -> void:
	if _power_bar_row != null:
		for child in _power_bar_row.get_children():
			child.queue_free()
	if _power_bar_left != null:
		for child in _power_bar_left.get_children():
			child.queue_free()
	if _power_bar_right != null:
		for child in _power_bar_right.get_children():
			child.queue_free()
	_power_buttons.clear()

	var pids: Array[String] = DivinePowerCatalog.get_canonical_hud_powers(GameState.active_pantheon)
	if GameState.is_wonder_age and not pids.has("titangate"):
		pids.append("titangate")

	for i in range(pids.size()):
		var pid: String = pids[i]
		var spec: Dictionary = DivinePowerCatalog.get_power(pid)
		if spec.is_empty():
			continue
		var btn := _make_divine_power_button(pid, spec)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_power_buttons[pid] = btn
		if _power_bar_row != null:
			_power_bar_row.add_child(btn)
		elif i < 2 and _power_bar_left != null:
			_power_bar_left.add_child(btn)
		elif _power_bar_right != null:
			_power_bar_right.add_child(btn)

	_refresh_power_buttons_state()


func _get_power_symbol(pid: String) -> String:
	match pid.to_lower():
		"bolt", "lightning": return "⚡"
		"restoration", "heal": return "💚"
		"bronze", "armor": return "🛡️"
		"earthquake", "quake": return "🌋"
		"meteor", "fire": return "☄️"
		"prosperity", "gold": return "🪙"
		"plenty": return "🌾"
		"eclipse": return "🌑"
		"frost": return "❄️"
		"flamingweapons": return "🔥"
		"titangate": return "🏛️"
		_: return "✨"


func _resolve_god_power_icon(pid: String) -> Texture2D:
	var low: String = pid.to_lower()
	var slug: String = low
	match low:
		"restoration", "heal", "healingspring": slug = "healing_spring"
		"flamingweapons", "flaming_weapons": slug = "flaming_weapons"
		"meteor", "fire": slug = "firestorm"
		"ceasefire": slug = "cease_fire"
		"locust", "locustswarm": slug = "locust_swarm"
		"greathunt": slug = "great_hunt"
		"walkingwoods": slug = "walking_woods"
		"underworld", "underworldpassage": slug = "underworld_passage"
		"gold", "creategold": slug = "create_gold"
		"quake": slug = "earthquake"
		"plenty": slug = "prosperity"
		"titangate": slug = "titangate"
	var custom_tex: Texture2D = DivinePowerCatalog.get_power_icon(slug)
	if custom_tex == null and slug != low:
		custom_tex = DivinePowerCatalog.get_power_icon(low)
	if custom_tex != null:
		return custom_tex
	var p1: String = "res://assets/ui/icons/gods/olympus_deity_god_power_%s_icon.png" % slug
	if ResourceLoader.exists(p1):
		return load(p1) as Texture2D
	var p2: String = "res://assets/ui/icons/gods/olympus_deity_god_power_%s_icons.png" % slug
	if ResourceLoader.exists(p2):
		return load(p2) as Texture2D
	return null


func _make_divine_power_button(pid: String, spec: Dictionary) -> Button:
	var btn := Button.new()
	btn.name = "PowerBtn_" + pid
	btn.custom_minimum_size = Vector2(46.0, 46.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.tooltip_text = String(spec.get("name", pid))
	var gp_tex: Texture2D = _resolve_god_power_icon(pid)
	if gp_tex != null:
		btn.icon = gp_tex
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.add_theme_font_size_override("font_size", 20)
	btn.pressed.connect(func() -> void:
		if _power_system != null:
			_power_system.request_power(pid)
	)
	return btn


func _refresh_power_buttons_state() -> void:
	for pid in _power_buttons.keys():
		var btn: Button = _power_buttons[pid]
		if not is_instance_valid(btn):
			continue
		var spec: Dictionary = DivinePowerCatalog.get_power(pid)
		if spec.is_empty():
			continue
		var req_age: int = int(spec.get("min_age", 1))
		var cd: float = _power_system.get_cooldown_remaining(pid) if _power_system != null else 0.0
		var _casts: int = _power_system.get_cast_count(pid) if (_power_system != null and _power_system.has_method("get_cast_count")) else 0
		var cost: int = int(_power_system.get_effective_favor_cost(pid)) if (_power_system != null and _power_system.has_method("get_effective_favor_cost")) else int(spec.get("favor_cost", 0))
		var is_targeted: bool = GameState.pending_power_id == pid
		var can_afford: bool = GameState.can_afford({"favor": float(cost)})

		var short_name: String = String(spec.get("short", pid))
		var sym: String = "" if btn.icon != null else _get_power_symbol(pid)
		btn.tooltip_text = "%s (%d Favor)" % [short_name, cost]
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(4)
		sb.border_blend = true
		sb.anti_aliasing = true

		if GameState.current_age < req_age:
			btn.text = sym
			btn.disabled = true
			sb.bg_color = Color(0.05, 0.05, 0.07, 0.45)
			sb.border_color = Color(0.35, 0.32, 0.28, 0.35)
			sb.set_border_width_all(1)
			btn.add_theme_color_override("font_color", Color(0.65, 0.65, 0.65, 0.35))
			btn.add_theme_color_override("font_disabled_color", Color(0.65, 0.65, 0.65, 0.35))
		elif cd > 0.0:
			btn.text = "%.0fs" % cd
			btn.disabled = true
			sb.bg_color = Color(0.03, 0.09, 0.17, 0.78)
			sb.border_color = Color(0.22, 0.74, 0.97, 0.75)
			sb.set_border_width_all(1)
			btn.add_theme_color_override("font_color", Color("#38bdf8"))
			btn.add_theme_color_override("font_disabled_color", Color("#38bdf8"))
		else:
			btn.text = sym
			btn.disabled = not can_afford
			btn.add_theme_color_override("font_disabled_color", Color(0.65, 0.65, 0.65, 0.55))

			if is_targeted:
				sb.bg_color = Color(0.88, 0.73, 0.28, 0.98)
				sb.border_color = Color(1.0, 0.97, 0.78, 1.0)
				sb.border_width_left = 2
				sb.border_width_right = 2
				sb.border_width_top = 2
				sb.border_width_bottom = 3
				sb.shadow_color = Color(1.0, 0.85, 0.35, 0.65)
				sb.shadow_size = 10
				btn.add_theme_color_override("font_color", Color("#0b0f18"))
			else:
				sb.bg_color = Color(0.06, 0.11, 0.20, 0.94) if can_afford else Color(0.05, 0.07, 0.11, 0.78)
				sb.border_color = Color(0.92, 0.78, 0.35, 0.92) if can_afford else Color(0.40, 0.35, 0.25, 0.45)
				sb.border_width_left = 1
				sb.border_width_right = 1
				sb.border_width_top = 2
				sb.border_width_bottom = 3
				if can_afford:
					sb.shadow_color = Color(0.25, 0.68, 1.0, 0.32)
					sb.shadow_size = 7
					sb.shadow_offset = Vector2(0.0, 2.0)
				btn.add_theme_color_override("font_color", Color("#fef3c7") if can_afford else Color(0.7, 0.7, 0.7, 0.55))

		btn.add_theme_stylebox_override("normal", sb)
		var sb_hover := sb.duplicate() as StyleBoxFlat
		sb_hover.border_color = Color(1.0, 0.92, 0.52, 1.0)
		sb_hover.bg_color = sb.bg_color.lightened(0.12)
		btn.add_theme_stylebox_override("hover", sb_hover)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("disabled", sb)


func _build_campaign_objectives_panel() -> void:
	_campaign_panel = PanelContainer.new()
	_campaign_panel.anchor_left = 0.0
	_campaign_panel.anchor_right = 0.0
	_campaign_panel.anchor_top = 0.0
	_campaign_panel.anchor_bottom = 0.0
	_campaign_panel.offset_left = 14.0
	_campaign_panel.offset_right = 310.0
	_campaign_panel.offset_top = 126.0
	_campaign_panel.offset_bottom = 264.0
	_campaign_panel.visible = false
	_campaign_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.05, 0.07, 0.11, 0.86), 8))
	add_child(_campaign_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	_campaign_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	_campaign_title_lbl = Label.new()
	_campaign_title_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
	_campaign_title_lbl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(_campaign_title_lbl)

	_campaign_obj_vbox = VBoxContainer.new()
	_campaign_obj_vbox.add_theme_constant_override("separation", 3)
	vbox.add_child(_campaign_obj_vbox)


func _build_minimap_dock() -> void:
	# Minimapa Tático REDONDO flutuante no canto inferior direito (medalhão circular com borda dourada)
	var dock := PanelContainer.new()
	dock.name = "MinimapTacticalDock"
	dock.clip_contents = true
	dock.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	dock.anchor_left = 1.0
	dock.anchor_right = 1.0
	dock.anchor_top = 1.0
	dock.anchor_bottom = 1.0
	dock.offset_left = -248.0
	dock.offset_right = -28.0
	dock.offset_top = -232.0
	dock.offset_bottom = -12.0
	dock.custom_minimum_size = Vector2(220.0, 220.0)
	var mm_sb := StyleBoxFlat.new()
	mm_sb.bg_color = Color(0.03, 0.05, 0.09, 0.94)
	mm_sb.border_color = Color(0.88, 0.74, 0.30, 0.98)
	mm_sb.set_border_width_all(3)
	mm_sb.set_corner_radius_all(110)
	mm_sb.set_content_margin_all(4)
	mm_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	mm_sb.shadow_size = 10
	dock.add_theme_stylebox_override("panel", mm_sb)
	add_child(dock)

	# 1. O Minimapa Tático Quadrado limpo
	_minimap = TacticalMinimap.new()
	_minimap.name = "TacticalMinimap"
	_minimap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_minimap.custom_minimum_size = Vector2.ZERO
	_minimap.debug_draw_bounds = DEBUG_HUD_SLOTS
	dock.add_child(_minimap)
	if _world != null and _camera_rig != null:
		_minimap.bind(_world, _camera_rig, _fog_system)

	# 2. Barra superior de atalhos táticos (ao lado do ícone Ômega, canto superior esquerdo)
	var top_shortcuts := HBoxContainer.new()
	top_shortcuts.name = "ClassicTopShortcutsBar"
	top_shortcuts.anchor_left = 0.0
	top_shortcuts.anchor_right = 0.0
	top_shortcuts.anchor_top = 0.0
	top_shortcuts.anchor_bottom = 0.0
	top_shortcuts.offset_left = 74.0
	top_shortcuts.offset_top = 18.0
	top_shortcuts.add_theme_constant_override("separation", 6)
	add_child(top_shortcuts)

	var idle_btn := _make_orbital_minimap_button("👨‍🌾", "Focar Aldeão Ocioso")
	idle_btn.pressed.connect(func() -> void:
		if _world != null:
			_world.focus_idle_villager()
	)
	top_shortcuts.add_child(idle_btn)

	var army_btn := _make_orbital_minimap_button("⚔️", "Selecionar Todo o Exército")
	army_btn.pressed.connect(func() -> void:
		if _world != null:
			_world.select_all_military()
	)
	top_shortcuts.add_child(army_btn)

	var base_btn := _make_orbital_minimap_button("🏛", "Focar Base / Centro Urbano")
	base_btn.pressed.connect(func() -> void:
		if _world != null:
			_world.focus_town_center()
	)
	top_shortcuts.add_child(base_btn)

	# 3. Botão do Códice Mitológico posicionado no canto superior direito do painel de informações/descrição
	var codex_holder := Control.new()
	codex_holder.name = "ClassicCodexButtonHolder"
	codex_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_attach_to_hud_slot(codex_holder, "info", 4.0)

	var codex_btn := _make_orbital_minimap_button("📖", "Códice Mitológico do Olimpo")
	codex_btn.anchor_left = 1.0
	codex_btn.anchor_right = 1.0
	codex_btn.anchor_top = 0.0
	codex_btn.anchor_bottom = 0.0
	codex_btn.offset_left = -32.0
	codex_btn.offset_right = 0.0
	codex_btn.offset_top = 2.0
	codex_btn.offset_bottom = 34.0
	codex_btn.pressed.connect(_on_codex_quick_inspect_pressed)
	codex_holder.add_child(codex_btn)


func _make_orbital_minimap_button(icon_text: String, tooltip: String) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(32.0, 32.0)
	btn.size = Vector2(32.0, 32.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.tooltip_text = tooltip
	btn.text = icon_text
	btn.add_theme_font_size_override("font_size", 13)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.08, 0.14, 0.96)
	sb.border_color = Color(0.85, 0.72, 0.32, 1.0)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(16)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	sb.shadow_size = 4
	btn.add_theme_stylebox_override("normal", sb)

	var sb_hover := sb.duplicate() as StyleBoxFlat
	sb_hover.border_color = Color(1.0, 0.95, 0.55, 1.0)
	sb_hover.bg_color = Color(0.12, 0.18, 0.28, 0.98)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_stylebox_override("focus", sb)
	return btn


func _build_bottom_left_zone() -> void:
	# Os atalhos essenciais agora são os botões orbitais dourados do minimapa.
	# Mantemos _box_btn instanciado para compatibilidade interna com GameState.box_select_mode.
	_box_btn = Button.new()
	_box_btn.toggle_mode = true
	_box_btn.visible = false
	add_child(_box_btn)


func _build_unit_inspection_card() -> void:
	# Barra decorativa oculta para não sobrepor a borda grega superior da dock
	var enemies_bar := HBoxContainer.new()
	enemies_bar.name = "ClassicEnemiesBar"
	enemies_bar.visible = false
	enemies_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_attach_to_hud_slot(enemies_bar, "enemies", 0.0)

	# 1. RETRATO/FOTO CENTRAL moderno (medalhão obsidiana + filete dourado)
	var portrait_box := PanelContainer.new()
	portrait_box.name = "ClassicUnitPortraitBox"
	var p_sb := StyleBoxFlat.new()
	p_sb.bg_color = Color(0.07, 0.10, 0.16, 0.94)
	p_sb.border_color = Color(0.85, 0.70, 0.28, 0.95)
	p_sb.set_border_width_all(2)
	p_sb.set_corner_radius_all(8)
	portrait_box.add_theme_stylebox_override("panel", p_sb)
	_attach_to_hud_slot(portrait_box, "portrait", 6.0)

	_unit_card_portrait = TextureRect.new()
	_unit_card_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_unit_card_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_unit_card_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_unit_card_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_unit_card_portrait.visible = false
	portrait_box.add_child(_unit_card_portrait)

	_unit_card_portrait_icon = Label.new()
	_unit_card_portrait_icon.text = "🏛️"
	_unit_card_portrait_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_unit_card_portrait_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_unit_card_portrait_icon.add_theme_font_size_override("font_size", 52)
	portrait_box.add_child(_unit_card_portrait_icon)

	# 2. INFORMAÇÕES DA UNIDADE/EDIFÍCIO em card flutuante independente
	_unit_card_panel = PanelContainer.new()
	_unit_card_panel.clip_contents = true
	var info_sb := StyleBoxFlat.new()
	info_sb.bg_color = Color(0.04, 0.06, 0.10, 0.88)
	info_sb.border_color = Color(0.83, 0.69, 0.25, 0.92)
	info_sb.set_border_width_all(1)
	info_sb.border_width_top = 2
	info_sb.set_corner_radius_all(10)
	info_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	info_sb.shadow_size = 8
	_unit_card_panel.add_theme_stylebox_override("panel", info_sb)
	_attach_to_hud_slot(_unit_card_panel, "info", 2.0)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 0)
	_unit_card_panel.add_child(outer_vbox)

	var margin := MarginContainer.new()
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	outer_vbox.add_child(margin)

	var main_hbox := HBoxContainer.new()
	main_hbox.add_theme_constant_override("separation", 4)
	margin.add_child(main_hbox)

	# Informações textuais, barra de HP cristalina e atributos
	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 4)
	main_hbox.add_child(info_vbox)

	# Título em linha própria com clip_text e alto contraste sobre o mármore
	_unit_card_name = Label.new()
	_unit_card_name.text = "Nenhuma seleção"
	_unit_card_name.clip_text = true
	_unit_card_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_unit_card_name.custom_minimum_size = Vector2.ZERO
	_unit_card_name.add_theme_color_override("font_color", Color("#fde68a"))
	_unit_card_name.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.90))
	_unit_card_name.add_theme_constant_override("outline_size", 2)
	_unit_card_name.add_theme_font_size_override("font_size", 15)
	_unit_card_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.add_child(_unit_card_name)

	# Badge de Nível / Tipo ("Edifício" / "Lvl 1") em linha própria para nunca sobrepor a coluna
	var lvl_badge := PanelContainer.new()
	lvl_badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var lvl_sb := StyleBoxFlat.new()
	lvl_sb.bg_color = Color(0.22, 0.15, 0.08, 0.16)
	lvl_sb.border_color = Color(0.42, 0.30, 0.14, 0.65)
	lvl_sb.set_border_width_all(1)
	lvl_sb.set_corner_radius_all(4)
	lvl_sb.content_margin_left = 6
	lvl_sb.content_margin_right = 6
	lvl_sb.content_margin_top = 1
	lvl_sb.content_margin_bottom = 1
	lvl_badge.add_theme_stylebox_override("panel", lvl_sb)
	info_vbox.add_child(lvl_badge)

	_unit_card_lvl = Label.new()
	_unit_card_lvl.text = "Lvl 1"
	_unit_card_lvl.add_theme_color_override("font_color", Color("#2b1d10"))
	_unit_card_lvl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.80))
	_unit_card_lvl.add_theme_constant_override("outline_size", 1)
	_unit_card_lvl.add_theme_font_size_override("font_size", 11)
	lvl_badge.add_child(_unit_card_lvl)

	# Barra de Vida Cristalina (Verde Esmeralda com borda luminosa superior)
	var hp_container := Control.new()
	hp_container.custom_minimum_size = Vector2(0.0, 20.0)
	info_vbox.add_child(hp_container)

	_unit_card_hp_bar = ProgressBar.new()
	_unit_card_hp_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_unit_card_hp_bar.min_value = 0.0
	_unit_card_hp_bar.max_value = 100.0
	_unit_card_hp_bar.value = 100.0
	_unit_card_hp_bar.show_percentage = false
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.06, 0.08, 0.13, 0.92)
	hp_bg.border_color = Color(0.83, 0.69, 0.22, 0.50)
	hp_bg.set_border_width_all(1)
	hp_bg.set_corner_radius_all(5)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color("#10b981")
	hp_fill.border_color = Color("#6ee7b7")
	hp_fill.border_width_top = 2
	hp_fill.border_blend = true
	hp_fill.set_corner_radius_all(4)
	_unit_card_hp_bar.add_theme_stylebox_override("background", hp_bg)
	_unit_card_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	hp_container.add_child(_unit_card_hp_bar)

	_unit_card_hp_lbl = Label.new()
	_unit_card_hp_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_unit_card_hp_lbl.text = "HP: --/--"
	_unit_card_hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_unit_card_hp_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_unit_card_hp_lbl.add_theme_font_size_override("font_size", 11)
	_unit_card_hp_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	_unit_card_hp_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_unit_card_hp_lbl.add_theme_constant_override("shadow_offset_x", 1)
	_unit_card_hp_lbl.add_theme_constant_override("shadow_offset_y", 1)
	hp_container.add_child(_unit_card_hp_lbl)

	# Linha de Atributos (Ataque, Armadura, Velocidade, Alcance)
	_unit_card_stats_row = HBoxContainer.new()
	_unit_card_stats_row.add_theme_constant_override("separation", 8)
	info_vbox.add_child(_unit_card_stats_row)

	# Banner de Habilidade Ativa em Pílula Dourada Translúcida
	var banner_pill := PanelContainer.new()
	var banner_sb := StyleBoxFlat.new()
	banner_sb.bg_color = Color(0.85, 0.70, 0.24, 0.11)
	banner_sb.border_color = Color(0.85, 0.70, 0.24, 0.35)
	banner_sb.set_border_width_all(1)
	banner_sb.set_corner_radius_all(6)
	banner_sb.content_margin_left = 8
	banner_sb.content_margin_right = 8
	banner_sb.content_margin_top = 4
	banner_sb.content_margin_bottom = 4
	banner_pill.add_theme_stylebox_override("panel", banner_sb)
	info_vbox.add_child(banner_pill)

	_unit_card_banner_lbl = Label.new()
	_unit_card_banner_lbl.text = "PRONTO PARA BATALHA"
	_unit_card_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_unit_card_banner_lbl.clip_text = true
	_unit_card_banner_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_unit_card_banner_lbl.custom_minimum_size = Vector2.ZERO
	_unit_card_banner_lbl.add_theme_font_size_override("font_size", 11)
	_unit_card_banner_lbl.add_theme_color_override("font_color", Color("#2b1d10"))
	_unit_card_banner_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.85))
	_unit_card_banner_lbl.add_theme_constant_override("outline_size", 2)
	banner_pill.add_child(_unit_card_banner_lbl)

	# Variáveis legadas mantidas para não quebrar compatibilidade
	_selection_title = _unit_card_name
	_selection_status = _unit_card_banner_lbl


func _build_bottom_right_commands() -> void:
	# Menu de construção/comandos filho direto da moldura inferior via HUD_SLOTS["commands"]
	# Usa Control (não PanelContainer) para nunca expandir além dos limites do slot sobre o Pilar 1
	var panel := Control.new()
	panel.name = "ClassicCommandsSlot"
	panel.clip_contents = true
	var cmd_sb := StyleBoxFlat.new()
	cmd_sb.bg_color = Color(0.04, 0.06, 0.10, 0.88)
	cmd_sb.border_color = Color(0.83, 0.69, 0.25, 0.92)
	cmd_sb.set_border_width_all(1)
	cmd_sb.border_width_top = 2
	cmd_sb.set_corner_radius_all(10)
	cmd_sb.content_margin_left = 8
	cmd_sb.content_margin_right = 8
	cmd_sb.content_margin_top = 8
	cmd_sb.content_margin_bottom = 8
	cmd_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	cmd_sb.shadow_size = 8
	panel.add_theme_stylebox_override("panel", cmd_sb)
	_attach_to_hud_slot(panel, "commands", 2.0)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer_vbox.add_theme_constant_override("separation", 0)
	panel.add_child(outer_vbox)

	# Cabeçalho oculto no modo moldura clássica (apenas ícones sobre o mármore, igual ao AoM original)
	var header_panel := PanelContainer.new()
	header_panel.visible = false
	outer_vbox.add_child(header_panel)

	var margin := MarginContainer.new()
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 4)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	outer_vbox.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	_age_progress_bar = ProgressBar.new()
	_age_progress_bar.min_value = 0.0
	_age_progress_bar.max_value = 100.0
	_age_progress_bar.custom_minimum_size = Vector2(0.0, 14.0)
	_age_progress_bar.visible = false
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color("#d4af37")
	bar_fill.set_corner_radius_all(4)
	_age_progress_bar.add_theme_stylebox_override("fill", bar_fill)
	vbox.add_child(_age_progress_bar)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	_command_grid = GridContainer.new()
	_command_grid.columns = 4
	_command_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_command_grid.add_theme_constant_override("h_separation", 5)
	_command_grid.add_theme_constant_override("v_separation", 5)
	scroll.add_child(_command_grid)


func _build_toast_banner() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.anchor_bottom = 0.0
	_toast_panel.offset_left = -230.0
	_toast_panel.offset_right = 230.0
	_toast_panel.offset_top = 118.0
	_toast_panel.offset_bottom = 158.0
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.15, 0.95), 18, Color(0.83, 0.69, 0.22, 0.65), true))
	add_child(_toast_panel)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 6)
	m.add_theme_constant_override("margin_bottom", 6)
	_toast_panel.add_child(m)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 13)
	m.add_child(_toast_label)


func _build_wonder_countdown_panel() -> void:
	_wonder_panel = PanelContainer.new()
	_wonder_panel.anchor_left = 0.5
	_wonder_panel.anchor_right = 0.5
	_wonder_panel.anchor_top = 0.0
	_wonder_panel.anchor_bottom = 0.0
	_wonder_panel.offset_left = -170.0
	_wonder_panel.offset_right = 170.0
	_wonder_panel.offset_top = 64.0
	_wonder_panel.offset_bottom = 114.0
	_wonder_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wonder_panel.visible = false
	_wonder_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.15, 0.94), 12, Color(0.83, 0.69, 0.22, 0.75), true))
	add_child(_wonder_panel)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 12)
	m.add_theme_constant_override("margin_right", 12)
	m.add_theme_constant_override("margin_top", 4)
	m.add_theme_constant_override("margin_bottom", 4)
	_wonder_panel.add_child(m)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	m.add_child(vbox)

	_wonder_lbl = Label.new()
	_wonder_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wonder_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wonder_lbl.add_theme_font_size_override("font_size", 12)
	_wonder_lbl.text = "🏛️ MARAVILHA: 10:00"
	vbox.add_child(_wonder_lbl)

	_wonder_progress_bar = ProgressBar.new()
	_wonder_progress_bar.custom_minimum_size = Vector2(0.0, 6.0)
	_wonder_progress_bar.show_percentage = false
	_wonder_progress_bar.max_value = 600.0
	_wonder_progress_bar.value = 600.0
	vbox.add_child(_wonder_progress_bar)


func _build_narrative_dialogue_panel() -> void:
	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.anchor_left = 0.5
	_dialogue_panel.anchor_right = 0.5
	_dialogue_panel.anchor_top = 1.0
	_dialogue_panel.anchor_bottom = 1.0
	_dialogue_panel.offset_left = -260.0
	_dialogue_panel.offset_right = 260.0
	_dialogue_panel.offset_top = -240.0
	_dialogue_panel.offset_bottom = -160.0
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_panel.visible = false
	_dialogue_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.06, 0.1, 0.96), 14, Color(0.83, 0.69, 0.22, 0.8), true))
	add_child(_dialogue_panel)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 8)
	_dialogue_panel.add_child(m)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	m.add_child(vbox)

	_dialogue_speaker_lbl = Label.new()
	_dialogue_speaker_lbl.add_theme_font_size_override("font_size", 13)
	_dialogue_speaker_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
	vbox.add_child(_dialogue_speaker_lbl)

	_dialogue_text_lbl = Label.new()
	_dialogue_text_lbl.add_theme_font_size_override("font_size", 11)
	_dialogue_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text_lbl.add_theme_color_override("font_color", Color("#f1f5f9"))
	vbox.add_child(_dialogue_text_lbl)


func _connect_world_rules_and_triggers() -> void:
	if not is_instance_valid(_world):
		_world = get_node_or_null("../BattleWorld") as Node3D
	if is_instance_valid(_world):
		if _world.has_method("get_victory_rules"):
			var rules: OlympusVictoryRules = _world.get_victory_rules()
			if is_instance_valid(rules):
				if not rules.wonder_countdown_started.is_connected(_on_wonder_countdown_started):
					rules.wonder_countdown_started.connect(_on_wonder_countdown_started)
				if not rules.wonder_countdown_updated.is_connected(_on_wonder_countdown_updated):
					rules.wonder_countdown_updated.connect(_on_wonder_countdown_updated)
				if not rules.wonder_countdown_cancelled.is_connected(_on_wonder_countdown_cancelled):
					rules.wonder_countdown_cancelled.connect(_on_wonder_countdown_cancelled)
		if _world.has_method("get_trigger_engine"):
			var trig_eng: OlympusTriggerEngine = _world.get_trigger_engine()
			if is_instance_valid(trig_eng):
				if not trig_eng.dialogue_requested.is_connected(_on_trigger_dialogue_requested):
					trig_eng.dialogue_requested.connect(_on_trigger_dialogue_requested)


func _on_wonder_countdown_started(faction: String, duration: float) -> void:
	if _wonder_panel == null or _wonder_lbl == null or _wonder_progress_bar == null:
		return
	_active_wonder_times[faction] = duration
	_wonder_panel.visible = true
	_wonder_progress_bar.max_value = duration
	_wonder_progress_bar.value = duration
	_refresh_wonder_banner()


func _on_wonder_countdown_updated(faction: String, remaining_seconds: float) -> void:
	if _wonder_panel == null or _wonder_lbl == null or _wonder_progress_bar == null:
		return
	_active_wonder_times[faction] = remaining_seconds
	_wonder_panel.visible = true
	_refresh_wonder_banner()


func _on_wonder_countdown_cancelled(faction: String, _reason: String) -> void:
	_active_wonder_times[faction] = -1.0
	if float(_active_wonder_times.get("player", -1.0)) <= 0.0 and float(_active_wonder_times.get("enemy", -1.0)) <= 0.0:
		if _wonder_panel != null:
			_wonder_panel.visible = false
	else:
		_refresh_wonder_banner()


func _refresh_wonder_banner() -> void:
	var p_rem: float = float(_active_wonder_times.get("player", -1.0))
	var e_rem: float = float(_active_wonder_times.get("enemy", -1.0))

	if p_rem <= 0.0 and e_rem <= 0.0:
		_wonder_panel.visible = false
		return

	_wonder_panel.visible = true

	if p_rem > 0.0 and e_rem > 0.0:
		var p_str: String = "%02d:%02d" % [int(p_rem) / 60, int(p_rem) % 60]
		var e_str: String = "%02d:%02d" % [int(e_rem) / 60, int(e_rem) % 60]
		_wonder_lbl.text = "🏛️ ALIADA: %s  |  ⚠️ INIMIGA: %s" % [p_str, e_str]
		_wonder_lbl.add_theme_color_override("font_color", Color("#f59e0b"))
		_wonder_progress_bar.value = minf(p_rem, e_rem)
	elif p_rem > 0.0:
		var p_str: String = "%02d:%02d" % [int(p_rem) / 60, int(p_rem) % 60]
		_wonder_lbl.text = "🏛️ MARAVILHA ALIADA: %s" % p_str
		_wonder_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
		_wonder_progress_bar.value = p_rem
	else:
		var e_str: String = "%02d:%02d" % [int(e_rem) / 60, int(e_rem) % 60]
		_wonder_lbl.text = "⚠️ MARAVILHA INIMIGA: %s" % e_str
		_wonder_lbl.add_theme_color_override("font_color", Color("#f87171"))
		_wonder_progress_bar.value = e_rem


func _on_trigger_dialogue_requested(speaker: String, title: String, text: String, duration: float, _portrait: String) -> void:
	if _dialogue_panel == null or _dialogue_speaker_lbl == null or _dialogue_text_lbl == null:
		return
	_dialogue_speaker_lbl.text = "%s — %s" % [speaker, title] if not title.is_empty() else speaker
	_dialogue_text_lbl.text = text
	_dialogue_panel.visible = true
	_dialogue_panel.modulate.a = 0.0

	if _dialogue_tween != null and _dialogue_tween.is_valid():
		_dialogue_tween.kill()

	_dialogue_tween = create_tween()
	_dialogue_tween.tween_property(_dialogue_panel, "modulate:a", 1.0, 0.25)
	_dialogue_tween.tween_interval(maxf(1.5, duration))
	_dialogue_tween.tween_property(_dialogue_panel, "modulate:a", 0.0, 0.35)
	_dialogue_tween.tween_callback(func() -> void:
		_dialogue_panel.visible = false
	)


func _build_pantheon_start_overlay() -> void:
	_start_overlay = ColorRect.new()
	_start_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_start_overlay.color = Color(0.04, 0.06, 0.1, 0.9)
	if GameState.match_started or GameState.active_campaign_id.begins_with("tutorial_"):
		_start_overlay.visible = false
	add_child(_start_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_start_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(780.0, 535.0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.1, 0.16, 0.96), 14))
	center.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "Age of Mythology: Olympus — Android (Godot 4)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#f6e08b"))
	title.add_theme_font_size_override("font_size", 21)
	vbox.add_child(title)

	var prof_node: Node = get_node_or_null("/root/OlympusProfileManager")
	if prof_node != null and prof_node.has_method("get_profile_summary"):
		var s: Dictionary = prof_node.get_profile_summary()
		var prof_badge := Label.new()
		prof_badge.text = "👑 Comandante: %s %s · %s · ELO: %d (Nível %d · %d Vitórias)" % [
			String(s.get("flag", "🏛️")),
			String(s.get("name", "Comandante")),
			String(s.get("title", "Arconte")),
			int(s.get("elo", 1000)),
			int(s.get("level", 1)),
			int(s.get("won", 0))
		]
		prof_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		prof_badge.add_theme_color_override("font_color", Color("#cbd5e1"))
		prof_badge.add_theme_font_size_override("font_size", 13)
		vbox.add_child(prof_badge)

	# Abas: Escaramuca vs Campanha Mitologica
	var tab_row := HBoxContainer.new()
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 12)
	vbox.add_child(tab_row)

	_mode_skirmish_btn = _make_action_button("Escaramuca Livre", true, 210.0, 42.0)
	_mode_skirmish_btn.pressed.connect(func() -> void: _set_start_mode("skirmish"))
	tab_row.add_child(_mode_skirmish_btn)

	_mode_campaign_btn = _make_action_button("Campanha Mitologica (5 Caps)", false, 230.0, 42.0)
	_mode_campaign_btn.pressed.connect(func() -> void: _set_start_mode("campaign"))
	tab_row.add_child(_mode_campaign_btn)

	# === PAINEL ESCARAMUCA ===
	_skirmish_box = VBoxContainer.new()
	_skirmish_box.add_theme_constant_override("separation", 8)
	vbox.add_child(_skirmish_box)

	var p_row := HBoxContainer.new()
	p_row.alignment = BoxContainer.ALIGNMENT_CENTER
	p_row.add_theme_constant_override("separation", 8)
	_skirmish_box.add_child(p_row)
	for pid in PantheonCatalog.PANTHEON_ORDER:
		var p: Dictionary = PantheonCatalog.get_pantheon(pid)
		var p_btn := _make_action_button("%s\n(%s)" % [p["name"], p["deity"]], pid == _chosen_pantheon, 128.0, 52.0)
		p_btn.pressed.connect(func() -> void: _select_start_pantheon(pid))
		p_row.add_child(p_btn)
		_pantheon_buttons[pid] = p_btn

	_pantheon_desc_label = Label.new()
	_pantheon_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pantheon_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_pantheon_desc_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_pantheon_desc_label.add_theme_font_size_override("font_size", 13)
	_skirmish_box.add_child(_pantheon_desc_label)

	var b_lbl := _make_metric_label("Bioma do Mapa Procedural:", Color("#f6e08b"))
	b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skirmish_box.add_child(b_lbl)

	var b_row := HBoxContainer.new()
	b_row.alignment = BoxContainer.ALIGNMENT_CENTER
	b_row.add_theme_constant_override("separation", 8)
	_skirmish_box.add_child(b_row)
	for bid in PantheonCatalog.BIOME_ORDER:
		var bm: Dictionary = PantheonCatalog.get_biome(bid)
		var b_btn := _make_action_button(String(bm["name"]), bid == _chosen_biome, 160.0, 42.0)
		b_btn.pressed.connect(func() -> void: _select_start_biome(bid))
		b_row.add_child(b_btn)
		_biome_buttons[bid] = b_btn

	var m_lbl := _make_metric_label("Mapa Mítico / Topografia Procedural:", Color("#f6e08b"))
	m_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skirmish_box.add_child(m_lbl)

	var m_scroll := ScrollContainer.new()
	m_scroll.custom_minimum_size = Vector2(0.0, 50.0)
	m_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	m_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_skirmish_box.add_child(m_scroll)

	var m_row := HBoxContainer.new()
	m_row.alignment = BoxContainer.ALIGNMENT_CENTER
	m_row.add_theme_constant_override("separation", 8)
	m_scroll.add_child(m_row)

	for mid: String in AomRandomMapCatalog.get_order():
		var m_spec: Dictionary = AomRandomMapCatalog.get_map(mid)
		var icon: String = String(m_spec.get("icon", "🗺️"))
		var m_name: String = String(m_spec.get("name", mid))
		var m_btn := _make_action_button("%s %s" % [icon, m_name], mid == _chosen_random_map_preset, 185.0, 42.0)
		m_btn.pressed.connect(func() -> void: _select_start_random_map(mid))
		m_row.add_child(m_btn)
		_random_map_buttons[mid] = m_btn

	_random_map_desc_label = Label.new()
	_random_map_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_random_map_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_random_map_desc_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_random_map_desc_label.add_theme_font_size_override("font_size", 12)
	_skirmish_box.add_child(_random_map_desc_label)

	var d_lbl := _make_metric_label("Dificuldade da IA Oponente:", Color("#f6e08b"))
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skirmish_box.add_child(d_lbl)

	var d_row := HBoxContainer.new()
	d_row.alignment = BoxContainer.ALIGNMENT_CENTER
	d_row.add_theme_constant_override("separation", 10)
	_skirmish_box.add_child(d_row)
	for did in PantheonCatalog.DIFFICULTY_ORDER:
		var d_spec: Dictionary = PantheonCatalog.get_ai_difficulty(did)
		var d_btn := _make_action_button("%s (%s)" % [d_spec["name"], d_spec["label"]], did == _chosen_difficulty, 188.0, 42.0)
		d_btn.pressed.connect(func() -> void: _select_start_difficulty(did))
		d_row.add_child(d_btn)
		_diff_buttons[did] = d_btn

	var r_lbl := _make_metric_label("Recursos Iniciais (Preset de Partida AoM):", Color("#f6e08b"))
	r_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skirmish_box.add_child(r_lbl)

	var r_row := HBoxContainer.new()
	r_row.alignment = BoxContainer.ALIGNMENT_CENTER
	r_row.add_theme_constant_override("separation", 8)
	_skirmish_box.add_child(r_row)
	for rid in ["standard", "deathmatch", "lightning", "hardcore"]:
		var r_spec: Dictionary = OlympusStartupConfig.RESOURCE_PRESETS.get(rid, {})
		var r_btn := _make_action_button(String(r_spec.get("name", rid)), rid == _chosen_resources_mode, 155.0, 40.0)
		r_btn.pressed.connect(func() -> void: _select_start_resource_mode(rid))
		r_row.add_child(r_btn)
		_res_mode_buttons[rid] = r_btn

	# === PAINEL CAMPANHA ===
	_campaign_box = VBoxContainer.new()
	_campaign_box.add_theme_constant_override("separation", 8)
	_campaign_box.visible = false
	vbox.add_child(_campaign_box)

	var c_grid := GridContainer.new()
	c_grid.columns = 2
	c_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c_grid.add_theme_constant_override("h_separation", 10)
	c_grid.add_theme_constant_override("v_separation", 8)
	_campaign_box.add_child(c_grid)

	var all_campaign_ids: Array[String] = [
		"olympus_dawn",
		"nile_eclipse",
		"midgard_frost",
		"atlantis_rise",
		"erebus_reckoning",
		"helade_01_argos",
		"osiris_01_nile",
		"fiordes_01_midgard",
		"olympus_01_confronto",
		"atlante_01_resurge"
	]

	for cid in all_campaign_ids:
		var ch: Dictionary = CampaignManager.get_chapter(cid)
		if ch.is_empty():
			continue
		var title_txt: String = String(ch.get("title", cid))
		var c_btn := _make_action_button(title_txt, cid == _chosen_chapter, 330.0, 44.0)
		c_btn.pressed.connect(func() -> void: _select_start_chapter(cid))
		c_grid.add_child(c_btn)
		_chapter_buttons[cid] = c_btn

	_chapter_desc_label = Label.new()
	_chapter_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chapter_desc_label.add_theme_color_override("font_color", Color("#e2e8f0"))
	_chapter_desc_label.add_theme_font_size_override("font_size", 13)
	_campaign_box.add_child(_chapter_desc_label)

	_select_start_pantheon(_chosen_pantheon)
	_select_start_biome(_chosen_biome)
	_select_start_random_map(_chosen_random_map_preset)
	_select_start_difficulty(_chosen_difficulty)
	_select_start_resource_mode(_chosen_resources_mode)
	_select_start_chapter(_chosen_chapter)

	var start_btn := _make_action_button("Iniciar Batalha", true, 250.0, 50.0)
	start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_btn.pressed.connect(func() -> void:
		_start_overlay.visible = false
		if _start_mode == "campaign":
			GameState.start_campaign_chapter(_chosen_chapter)
		else:
			GameState.start_new_match(_chosen_pantheon, _chosen_biome, _chosen_difficulty, -1, "", "", "", "conquest", _chosen_resources_mode, 1, GameState.active_map_size, _chosen_random_map_preset)
	)
	vbox.add_child(start_btn)


func _set_start_mode(mode: String) -> void:
	_start_mode = mode
	var is_camp: bool = mode == "campaign"
	_skirmish_box.visible = not is_camp
	_campaign_box.visible = is_camp
	_mode_skirmish_btn.add_theme_stylebox_override("normal", _make_btn_style(not is_camp))
	_mode_skirmish_btn.add_theme_color_override("font_color", Color("#0d121c") if not is_camp else Color("#f1f5f9"))
	_mode_campaign_btn.add_theme_stylebox_override("normal", _make_btn_style(is_camp))
	_mode_campaign_btn.add_theme_color_override("font_color", Color("#0d121c") if is_camp else Color("#f1f5f9"))


func _build_end_match_overlay() -> void:
	_end_overlay = ColorRect.new()
	_end_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_overlay.color = Color(0.03, 0.05, 0.09, 0.86)
	_end_overlay.visible = false
	add_child(_end_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540.0, 270.0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.1, 0.16, 0.96), 14))
	center.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	margin.add_child(vbox)

	_end_title_label = Label.new()
	_end_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_title_label.add_theme_font_size_override("font_size", 28)
	vbox.add_child(_end_title_label)

	_end_subtitle_label = Label.new()
	_end_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_end_subtitle_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_end_subtitle_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_end_subtitle_label)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	vbox.add_child(btn_row)

	var rematch_btn := _make_action_button("Revanche Rapida", true, 188.0, 52.0)
	rematch_btn.pressed.connect(func() -> void:
		_end_overlay.visible = false
		if not GameState.active_campaign_id.is_empty():
			GameState.start_campaign_chapter(GameState.active_campaign_id)
		else:
			GameState.start_new_match(_chosen_pantheon, _chosen_biome, _chosen_difficulty, -1, "", "", "", "conquest", "standard", 1, GameState.active_map_size, _chosen_random_map_preset)
	)
	btn_row.add_child(rematch_btn)

	var change_btn := _make_action_button("Configurar Partida", false, 160.0, 52.0)
	change_btn.pressed.connect(func() -> void:
		_end_overlay.visible = false
		_start_overlay.visible = true
	)
	btn_row.add_child(change_btn)

	var menu_btn := _make_action_button("Menu Principal", false, 160.0, 52.0)
	menu_btn.pressed.connect(func() -> void:
		_end_overlay.visible = false
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)
	btn_row.add_child(menu_btn)


func _build_divine_invocation_ui() -> void:
	# Painel modal central (overlay) da Era dos Deuses
	_divine_panel = PanelContainer.new()
	_divine_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_divine_panel.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.06, 0.1, 0.85), 0))
	_divine_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_divine_panel.visible = false
	add_child(_divine_panel)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_divine_panel.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(700.0, 520.0)
	card.add_theme_stylebox_override("panel", _make_panel_style(Color(0.07, 0.1, 0.16, 0.96), 14))
	center.add_child(card)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "Era dos Deuses — Invocacao Divina"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("#f6e08b"))
	title.add_theme_font_size_override("font_size", 20)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Escolha um deus do seu panteao para invocar como unidade epica."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_color_override("font_color", Color("#cbd5e1"))
	subtitle.add_theme_font_size_override("font_size", 12)
	vbox.add_child(subtitle)

	var limits_lbl := Label.new()
	limits_lbl.text = "Limites: 1 Maior por panteao · 2 Menores por panteao · Max 3 divindades no campo"
	limits_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	limits_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	limits_lbl.add_theme_color_override("font_color", Color("#94a3b8"))
	limits_lbl.add_theme_font_size_override("font_size", 11)
	vbox.add_child(limits_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	_divine_grid = GridContainer.new()
	_divine_grid.columns = 2
	_divine_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_divine_grid.add_theme_constant_override("h_separation", 8)
	_divine_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_divine_grid)

	var close_btn := _make_action_button("Fechar", true, 160.0, 44.0)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func() -> void: _toggle_divine_panel())
	vbox.add_child(close_btn)


func _toggle_divine_panel() -> void:
	_divine_panel_visible = not _divine_panel_visible
	_divine_panel.visible = _divine_panel_visible
	if _divine_panel_visible:
		_rebuild_divine_panel()


func _rebuild_divine_panel() -> void:
	for child in _divine_grid.get_children():
		child.queue_free()
	_divine_god_buttons.clear()

	var pantheon_id: String = GameState.active_pantheon
	var gods: Dictionary = PantheonCatalog.get_divine_gods(pantheon_id)

	# Ordena: Maiores primeiro, depois Menores
	var ordered: Array[String] = []
	for g in gods.get("majors", []):
		ordered.append(g)
	for g in gods.get("minors", []):
		ordered.append(g)

	for god_kind in ordered:
		var profile: Dictionary = ModelLibrary.DIVINE_PROFILES.get(god_kind, {})
		if profile.is_empty():
			continue
		var tier: String = profile.get("tier", "minor")
		var tier_label: String = "MAIOR" if tier == "major" else "menor"
		var pop_cost: int = int(profile.get("pop_cost", 6))
		var favor_cost: int = int(profile.get("favor_cost", 0))
		var rc: Dictionary = profile.get("resource_cost", {"food": 0, "wood": 0, "gold": 0})
		var cost_txt: String = PantheonCatalog.format_cost(rc) + " / %d Fav" % favor_cost

		# Verifica se pode invocar
		var check: Dictionary = GameState.can_summon_divine(god_kind)
		var already: bool = god_kind in GameState.divine_gods_summoned
		var blocked_reason: String = "" if check["allowed"] else check["reason"]

		var label_txt: String = "%s\n[%s] %s\n%s\nPop %d" % [
			_divine_god_display_name(god_kind),
			tier_label.to_upper(),
			cost_txt,
			profile.get("power_name", "—"),
			pop_cost,
		]

		var btn := _make_action_button(label_txt, check["allowed"] and not already, 320.0, 72.0)
		btn.disabled = not check["allowed"] or already
		if already:
			btn.text = "%s\n[JA INVOCADO]" % label_txt.split("\n")[0]
		elif blocked_reason != "":
			btn.text = "%s\n[%s]" % [label_txt, blocked_reason]

		var target_gk := god_kind
		btn.pressed.connect(func() -> void:
			_on_attempt_summon(target_gk)
		)
		_divine_grid.add_child(btn)
		_divine_god_buttons[god_kind] = btn

		# Destaque visual por tier
		if tier == "major":
			btn.add_theme_color_override("font_color", Color("#fbbf24"))
		else:
			btn.add_theme_color_override("font_color", Color("#a855f7"))


func _on_attempt_summon(god_kind: String) -> void:
	var check: Dictionary = GameState.can_summon_divine(god_kind)
	if not check["allowed"]:
		GameState.notify(check["reason"], true)
		return
	var ok: bool = GameState.summon_divine_god(god_kind)
	if ok:
		_toggle_divine_panel()
		_rebuild_command_grid()


func _on_divine_summoned(god_kind: String, _tier: String) -> void:
	GameState.notify("Deus %s invocado com sucesso!" % god_kind, false)
	_rebuild_divine_panel()
	_rebuild_command_grid()


func _on_divine_summon_blocked(reason: String) -> void:
	GameState.notify(reason, true)


func _divine_god_display_name(god_kind: String) -> String:
	var base: String = god_kind.replace("_major", "").replace("_minor", "")
	var parts: PackedStringArray = base.split("_")
	var result: String = ""
	for p in parts:
		if p != "":
			result += p.substr(0, 1).to_upper() + p.substr(1) + " "
	return result.strip_edges()


func _select_start_pantheon(pid: String) -> void:
	_chosen_pantheon = pid
	var p: Dictionary = PantheonCatalog.get_pantheon(pid)
	var bm: Dictionary = PantheonCatalog.get_biome(_chosen_biome)
	_pantheon_desc_label.text = "%s · %s · Mapa: %s" % [p["architecture_label"], p["bonus_label"], bm["subtitle"]]
	_highlight_choice_group(_pantheon_buttons, pid)


func _select_start_biome(bid: String) -> void:
	_chosen_biome = bid
	_highlight_choice_group(_biome_buttons, bid)
	_select_start_pantheon(_chosen_pantheon)


func _select_start_difficulty(did: String) -> void:
	_chosen_difficulty = did
	_highlight_choice_group(_diff_buttons, did)


func _select_start_resource_mode(rid: String) -> void:
	_chosen_resources_mode = rid
	_highlight_choice_group(_res_mode_buttons, rid)


func _select_start_chapter(cid: String) -> void:
	_chosen_chapter = cid
	_highlight_choice_group(_chapter_buttons, cid)
	var ch: Dictionary = CampaignManager.get_chapter(cid)
	if not ch.is_empty():
		var p_name: String = String(ch.get("pantheon", "greek")).capitalize()
		var p: Dictionary = PantheonCatalog.get_pantheon(String(ch.get("pantheon", "greek")))
		if not p.is_empty() and p.has("name"):
			p_name = String(p["name"])
		var bm_name: String = String(ch.get("biome", "mediterranean")).capitalize()
		var bm: Dictionary = PantheonCatalog.get_biome(String(ch.get("biome", "mediterranean")))
		if not bm.is_empty() and bm.has("name"):
			bm_name = String(bm["name"])
		_chapter_desc_label.text = "%s (%s · %s)\n%s" % [
			ch.get("title", cid),
			p_name,
			bm_name,
			ch.get("briefing", "")
		]


func _select_start_random_map(mid: String) -> void:
	_chosen_random_map_preset = mid
	_highlight_choice_group(_random_map_buttons, mid)
	var spec: Dictionary = AomRandomMapCatalog.get_map(mid)
	if not spec.is_empty():
		var default_biome: String = String(spec.get("default_biome", ""))
		if not default_biome.is_empty():
			_select_start_biome(default_biome)
		if _random_map_desc_label != null:
			var deity: String = String(spec.get("patron_deity", "Panteão Livre"))
			_random_map_desc_label.text = "%s %s [%s] — %s\n%s" % [
				spec.get("icon", "🗺️"),
				spec.get("name", mid),
				deity,
				spec.get("tagline", ""),
				spec.get("description", "")
			]


func _highlight_choice_group(btn_map: Dictionary, active_key: String) -> void:
	for key in btn_map.keys():
		var btn: Button = btn_map[key]
		var is_active: bool = key == active_key
		btn.add_theme_stylebox_override("normal", _make_btn_style(is_active))
		btn.add_theme_color_override("font_color", Color("#0d121c") if is_active else Color("#f1f5f9"))


func _rebuild_command_grid() -> void:
	for child in _command_grid.get_children():
		child.queue_free()

	if not GameState.pending_power_id.is_empty():
		_command_grid.columns = 3
		var cancel_p := _make_action_button("Cancelar Poder", true, 174.0, 52.0)
		cancel_p.pressed.connect(func() -> void: GameState.cancel_power_target_mode())
		_command_grid.add_child(cancel_p)
		return

	if not GameState.pending_build_kind.is_empty():
		_command_grid.columns = 3
		var cancel_btn := _make_action_button("Cancelar Obra", true, 174.0, 52.0)
		cancel_btn.pressed.connect(func() -> void: GameState.cancel_build_mode())
		_command_grid.add_child(cancel_btn)
		return

	var sel: Array = GameState.selected_entities
	if sel.is_empty():
		_command_grid.columns = 3
		var tc_btn := _make_action_button("Ir ao Centro", false, 174.0, 52.0)
		tc_btn.pressed.connect(func() -> void:
			if _world != null:
				_world.focus_town_center()
		)
		_command_grid.add_child(tc_btn)

		var army_btn := _make_action_button("Selecionar Exercito", true, 174.0, 52.0)
		army_btn.pressed.connect(func() -> void:
			if _world != null:
				_world.select_all_military()
		)
		_command_grid.add_child(army_btn)
		return

	if not is_instance_valid(sel[0]):
		return
	var first: Node = sel[0]

	if ("faction" in first) and first.faction == "enemy":
		_command_grid.columns = 3
		var info_btn := _make_action_button("Alvo Inimigo\n(Toque c/ tropas p/ atacar)", false, 174.0, 52.0)
		info_btn.disabled = true
		_command_grid.add_child(info_btn)

		var rally_btn := _make_action_button("Chamar Exercito", true, 174.0, 52.0)
		rally_btn.pressed.connect(func() -> void:
			if _world != null:
				_world.select_all_military()
		)
		_command_grid.add_child(rally_btn)
		return

	if first is BuildingActor:
		_command_grid.columns = 3
		if not first.is_constructed:
			var wip_btn := _make_action_button("Construcao em Obra", false, 174.0, 52.0)
			wip_btn.disabled = true
			_command_grid.add_child(wip_btn)
			return

		var trainable: Array[String] = PantheonCatalog.get_trainable_units(first.building_kind)
		for u_kind in trainable:
			var u_spec: Dictionary = PantheonCatalog.get_unit_spec(first.pantheon_id, u_kind)
			var req_age: int = int(u_spec.get("min_age", 1))
			var locked: bool = GameState.current_age < req_age
			var label_txt: String = "%s\n[Era %d]" % [u_spec["display_name"], req_age] if locked else "%s\n(%s)" % [
				u_spec["display_name"],
				PantheonCatalog.format_cost(u_spec["cost"]),
			]
			var train_btn := _make_action_button(label_txt, not locked and u_kind in ["villager", "infantry", "myth"], 174.0, 52.0)
			train_btn.disabled = locked
			train_btn.pressed.connect(func() -> void: first.queue_unit(u_kind))
			_command_grid.add_child(train_btn)

		if first.faction == "player" and not first.is_dead():
			if first.is_constructed:
				var rot_l := _make_action_button("↺ -45°", false, 84.0, 48.0)
				rot_l.pressed.connect(func() -> void:
					if is_instance_valid(first):
						first.rotation_degrees.y = wrapf(first.rotation_degrees.y - 45.0, 0.0, 360.0)
				)
				_command_grid.add_child(rot_l)
				var rot_r := _make_action_button("↻ +45°", false, 84.0, 48.0)
				rot_r.pressed.connect(func() -> void:
					if is_instance_valid(first):
						first.rotation_degrees.y = wrapf(first.rotation_degrees.y + 45.0, 0.0, 360.0)
				)
				_command_grid.add_child(rot_r)
				if first.building_kind == "wall":
					var gate_btn := _make_action_button("Portão\n(20 Mad)", true, 114.0, 48.0)
					gate_btn.pressed.connect(func() -> void:
						if is_instance_valid(first) and not first.is_dead() and GameState.spend_resources({"wood": 20}):
							first.convert_to_gate()
							GameState.notify("Portão construído na muralha!", false)
							_rebuild_command_grid()
					)
					_command_grid.add_child(gate_btn)
			var del_b_btn := _make_action_button("Demolir\n(Excluir)", true, 128.0, 48.0)
			del_b_btn.pressed.connect(func() -> void:
				if is_instance_valid(first) and not first.is_dead():
					first.take_damage(999999.0, "enemy")
				GameState.set_selection([])
				_rebuild_command_grid()
			)
			_command_grid.add_child(del_b_btn)

		if first.building_kind == "town_center":
			if GameState.current_age < 5:
				var next_age: int = GameState.current_age + 1
				var cost_txt: String = PantheonCatalog.format_cost(PantheonCatalog.get_age_cost(next_age))
				var age_btn := _make_action_button("Avancar %s\n(%s)" % [PantheonCatalog.get_age_name(next_age), cost_txt], false, 174.0, 52.0)
				var next_age_tex: Texture2D = _resolve_age_icon(next_age)
				if next_age_tex != null:
					age_btn.icon = next_age_tex
					age_btn.expand_icon = true
				age_btn.disabled = GameState.is_advancing_age
				age_btn.pressed.connect(func() -> void: _open_age_advancement_modal(next_age))
				_command_grid.add_child(age_btn)
			else:
				var max_btn := _make_action_button(PantheonCatalog.get_age_name(5), false, 174.0, 52.0)
				var max_age_tex: Texture2D = _resolve_age_icon(5)
				if max_age_tex != null:
					max_btn.icon = max_age_tex
					max_btn.expand_icon = true
				max_btn.disabled = true
				_command_grid.add_child(max_btn)
			# Tecnologias oficiais do Centro Urbano (AoM): Alvenaria -> Arquitetos e Vigília Urbana
			var mason_tier: int = int(GameState.get_meta("tc_masonry_tier", 0))
			if mason_tier < 2:
				var m_names: Array[String] = ["Alvenaria", "Arquitetos"]
				var m_ages: Array[int] = [2, 3]
				var m_costs: Array[Dictionary] = [{"wood": 150, "gold": 150}, {"wood": 250, "gold": 200}]
				var m_locked: bool = GameState.current_age < m_ages[mason_tier]
				var m_cost: Dictionary = m_costs[mason_tier]
				var m_txt: String = "%s\n[Era %d]" % [m_names[mason_tier], m_ages[mason_tier]] if m_locked else "%s\n(%s)" % [m_names[mason_tier], PantheonCatalog.format_cost(m_cost)]
				var m_btn := _make_action_button(m_txt, false, 174.0, 52.0)
				m_btn.disabled = m_locked
				m_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(m_cost):
						GameState.set_meta("tc_masonry_tier", mason_tier + 1)
						for b in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(b) and b is BuildingActor:
								var ba: BuildingActor = b as BuildingActor
								ba.max_hp = int(round(float(ba.max_hp) * 1.20))
								ba.current_hp = mini(ba.max_hp, int(round(float(ba.current_hp) * 1.20)))
						GameState.notify("%s pesquisada! (+20%% HP em edificios)" % m_names[mason_tier], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(m_btn)
			if not bool(GameState.get_meta("tc_town_watch_done", false)):
				var tw_locked: bool = GameState.current_age < 2
				var tw_cost: Dictionary = {"food": 100, "gold": 50}
				var tw_txt: String = "Vigilia Urbana\n[Era 2]" if tw_locked else "Vigilia Urbana\n(%s)" % PantheonCatalog.format_cost(tw_cost)
				var tw_btn := _make_action_button(tw_txt, false, 174.0, 52.0)
				tw_btn.disabled = tw_locked
				tw_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(tw_cost):
						GameState.set_meta("tc_town_watch_done", true)
						for b in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(b) and b is BuildingActor:
								(b as BuildingActor).vision_radius += 4.0
						GameState.notify("Vigilia Urbana pesquisada! (+4m visao nos edificios)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(tw_btn)
		elif first.building_kind in ["barracks", "archery", "stable"]:
			var line_role: String = "infantry" if first.building_kind == "barracks" else ("archer" if first.building_kind == "archery" else "cavalry")
			var meta_key: String = "%s_line_tier" % line_role
			var line_tier: int = int(GameState.get_meta(meta_key, 0))
			if line_tier < 3:
				var line_label: String = "Infantaria" if line_role == "infantry" else ("Arqueiro" if line_role == "archer" else "Cavalaria")
				var tier_suffix: Array = ["Media", "Pesada", "Campea"] if line_role != "archer" else ["Medio", "Pesado", "Campeao"]
				var tier_ages: Array[int] = [2, 3, 4]
				var tier_costs: Array[Dictionary] = [{"wood": 100, "gold": 100}, {"wood": 200, "gold": 200}, {"wood": 300, "gold": 300}]
				var tier_mults: Array[float] = [1.10, 1.15, 1.20]
				var req_a: int = tier_ages[line_tier]
				var t_locked: bool = GameState.current_age < req_a
				var t_cost: Dictionary = tier_costs[line_tier]
				var upg_name: String = "%s %s" % [line_label, tier_suffix[line_tier]]
				var upg_txt: String = "%s\n[Era %d]" % [upg_name, req_a] if t_locked else "%s\n(%s)" % [upg_name, PantheonCatalog.format_cost(t_cost)]
				var upg_btn := _make_action_button(upg_txt, false, 174.0, 52.0)
				upg_btn.disabled = t_locked
				upg_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(t_cost):
						var mult: float = tier_mults[line_tier]
						GameState.set_meta(meta_key, line_tier + 1)
						for u in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(u) and u is UnitActor and String((u as UnitActor).role) == line_role:
								var ua: UnitActor = u as UnitActor
								ua.max_hp = int(round(float(ua.max_hp) * mult))
								ua.current_hp = mini(ua.max_hp, int(round(float(ua.current_hp) * mult)))
								ua.base_attack *= mult
								ua.attack_hack *= mult
								ua.attack_pierce *= mult
						GameState.notify("%s pesquisada! (+%d%% HP/Ataque)" % [upg_name, int(round((mult - 1.0) * 100.0))], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(upg_btn)
		elif first.building_kind == "armory":
			var metal_names: Array[String] = ["Cobre", "Bronze", "Ferro"]
			var metal_ages: Array[int] = [2, 3, 4]
			var metal_costs: Array[Dictionary] = [{"food": 100, "gold": 100}, {"food": 200, "gold": 200}, {"food": 300, "gold": 300}]
			var w_tier: int = int(GameState.get_meta("armory_weapons_tier", 0))
			if w_tier < 3:
				var w_req: int = metal_ages[w_tier]
				var w_locked: bool = GameState.current_age < w_req
				var w_cost: Dictionary = metal_costs[w_tier]
				var w_txt: String = "Armas de %s\n[Era %d]" % [metal_names[w_tier], w_req] if w_locked else "Armas de %s\n(%s)" % [metal_names[w_tier], PantheonCatalog.format_cost(w_cost)]
				var w_btn := _make_action_button(w_txt, false, 174.0, 52.0)
				w_btn.disabled = w_locked
				w_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(w_cost):
						GameState.set_meta("armory_weapons_tier", w_tier + 1)
						for u in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(u) and u is UnitActor and String((u as UnitActor).role) in ["infantry", "archer", "cavalry"]:
								var ua: UnitActor = u as UnitActor
								ua.base_attack *= 1.10
								ua.attack_hack *= 1.10
								ua.attack_pierce *= 1.10
						GameState.notify("Armas de %s pesquisadas! (+10%% Ataque humano)" % metal_names[w_tier], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(w_btn)
			var a_tier: int = int(GameState.get_meta("armory_armor_tier", 0))
			if a_tier < 3:
				var a_req: int = metal_ages[a_tier]
				var a_locked: bool = GameState.current_age < a_req
				var a_cost: Dictionary = metal_costs[a_tier]
				var a_txt: String = "Armadura %s\n[Era %d]" % [metal_names[a_tier], a_req] if a_locked else "Armadura %s\n(%s)" % [metal_names[a_tier], PantheonCatalog.format_cost(a_cost)]
				var a_btn := _make_action_button(a_txt, false, 174.0, 52.0)
				a_btn.disabled = a_locked
				a_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(a_cost):
						GameState.set_meta("armory_armor_tier", a_tier + 1)
						for u in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(u) and u is UnitActor and String((u as UnitActor).role) in ["infantry", "archer", "cavalry"]:
								var ua: UnitActor = u as UnitActor
								ua.hack_armor = minf(0.85, ua.hack_armor + 0.08)
								ua.pierce_armor = minf(0.85, ua.pierce_armor + 0.08)
						GameState.notify("Armadura de %s pesquisada! (+8%% Armadura humana)" % metal_names[a_tier], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(a_btn)
			var s_tier: int = int(GameState.get_meta("armory_shields_tier", 0))
			if s_tier < 3:
				var s_req: int = metal_ages[s_tier]
				var s_locked: bool = GameState.current_age < s_req
				var s_cost: Dictionary = metal_costs[s_tier]
				var s_txt: String = "Escudos %s\n[Era %d]" % [metal_names[s_tier], s_req] if s_locked else "Escudos %s\n(%s)" % [metal_names[s_tier], PantheonCatalog.format_cost(s_cost)]
				var s_btn := _make_action_button(s_txt, false, 174.0, 52.0)
				s_btn.disabled = s_locked
				s_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(s_cost):
						GameState.set_meta("armory_shields_tier", s_tier + 1)
						for u in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(u) and u is UnitActor and String((u as UnitActor).role) in ["infantry", "archer", "cavalry"]:
								var ua: UnitActor = u as UnitActor
								ua.pierce_armor = minf(0.90, ua.pierce_armor + 0.10)
						GameState.notify("Escudos de %s pesquisados! (+10%% Armadura Pierce)" % metal_names[s_tier], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(s_btn)
		elif first.building_kind == "dock":
			if not bool(GameState.get_meta("dock_purse_seine_done", false)):
				var ps_lck: bool = GameState.current_age < 2
				var ps_cost: Dictionary = {"food": 100, "gold": 100}
				var ps_btn := _make_action_button("Redes de Pesca\n[Era 2]" if ps_lck else "Redes de Pesca\n(%s)" % PantheonCatalog.format_cost(ps_cost), false, 174.0, 52.0)
				ps_btn.disabled = ps_lck
				ps_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(ps_cost):
						GameState.set_meta("dock_purse_seine_done", true)
						GameState.notify("Redes de Pesca pesquisadas! (+25%% coleta naval)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(ps_btn)
			if not bool(GameState.get_meta("dock_reinforced_hull_done", false)):
				var rh_lck: bool = GameState.current_age < 3
				var rh_cost: Dictionary = {"wood": 150, "gold": 150}
				var rh_btn := _make_action_button("Casco Reforcado\n[Era 3]" if rh_lck else "Casco Reforcado\n(%s)" % PantheonCatalog.format_cost(rh_cost), false, 174.0, 52.0)
				rh_btn.disabled = rh_lck
				rh_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(rh_cost):
						GameState.set_meta("dock_reinforced_hull_done", true)
						GameState.notify("Casco Reforcado pesquisado! (+20%% HP naval)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(rh_btn)
		elif first.building_kind == "market":
			var sell_f := _make_action_button("Vender Alim\n(-100 -> +75 Ouro)", false, 174.0, 52.0)
			sell_f.pressed.connect(func() -> void:
				if GameState.spend_resources({"food": 100}):
					GameState.add_resources(0.0, 0.0, 75.0, 0.0)
					GameState.notify("Vendeu 100 Alimento por +75 Ouro.", false)
			)
			_command_grid.add_child(sell_f)
			var sell_w := _make_action_button("Vender Mad\n(-100 -> +75 Ouro)", false, 174.0, 52.0)
			sell_w.pressed.connect(func() -> void:
				if GameState.spend_resources({"wood": 100}):
					GameState.add_resources(0.0, 0.0, 75.0, 0.0)
					GameState.notify("Vendeu 100 Madeira por +75 Ouro.", false)
			)
			_command_grid.add_child(sell_w)
			var buy_f := _make_action_button("Comprar Alim\n(-130 Ouro -> +100)", false, 174.0, 52.0)
			buy_f.pressed.connect(func() -> void:
				if GameState.spend_resources({"gold": 130}):
					GameState.add_resources(100.0, 0.0, 0.0, 0.0)
					GameState.notify("Comprou +100 Alimento por 130 Ouro.", false)
			)
			_command_grid.add_child(buy_f)
			var buy_w := _make_action_button("Comprar Mad\n(-130 Ouro -> +100)", false, 174.0, 52.0)
			buy_w.pressed.connect(func() -> void:
				if GameState.spend_resources({"gold": 130}):
					GameState.add_resources(0.0, 100.0, 0.0, 0.0)
					GameState.notify("Comprou +100 Madeira por 130 Ouro.", false)
			)
			_command_grid.add_child(buy_w)
			if not bool(GameState.get_meta("market_coinage_done", false)):
				var cn_lck: bool = GameState.current_age < 3
				var cn_cost: Dictionary = {"food": 150, "wood": 150}
				var cn_btn := _make_action_button("Cunhagem\n[Era 3]" if cn_lck else "Cunhagem\n(%s)" % PantheonCatalog.format_cost(cn_cost), false, 174.0, 52.0)
				cn_btn.disabled = cn_lck
				cn_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(cn_cost):
						GameState.set_meta("market_coinage_done", true)
						GameState.notify("Cunhagem pesquisada! (+20%% ouro das Caravanas)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(cn_btn)
		elif first.building_kind == "temple":
			if not bool(GameState.get_meta("temple_myth_devotion_done", false)):
				var md_lck: bool = GameState.current_age < 2
				var md_cost: Dictionary = {"gold": 100, "favor": 15}
				var md_btn := _make_action_button("Fervor Mitologico\n[Era 2]" if md_lck else "Fervor Mitologico\n(%s)" % PantheonCatalog.format_cost(md_cost), false, 174.0, 52.0)
				md_btn.disabled = md_lck
				md_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(md_cost):
						GameState.set_meta("temple_myth_devotion_done", true)
						for u in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(u) and u is UnitActor and String((u as UnitActor).role) == "myth":
								var ua: UnitActor = u as UnitActor
								ua.max_hp = int(round(float(ua.max_hp) * 1.20))
								ua.current_hp = mini(ua.max_hp, int(round(float(ua.current_hp) * 1.20)))
								ua.base_attack *= 1.20
								ua.attack_hack *= 1.20
								ua.attack_crush *= 1.20
						GameState.notify("Fervor Mitologico pesquisado! (+20%% HP/Ataque Mitico)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(md_btn)
			if not bool(GameState.get_meta("temple_secrets_titans_done", false)):
				var st_lck: bool = GameState.current_age < 4
				var st_cost: Dictionary = {"food": 800, "wood": 800, "gold": 800, "favor": 50}
				var st_btn := _make_action_button("Segredos Titas\n[Era 4]" if st_lck else "Segredos Titas\n(%s)" % PantheonCatalog.format_cost(st_cost), false, 174.0, 52.0)
				st_btn.disabled = st_lck
				st_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(st_cost):
						GameState.set_meta("temple_secrets_titans_done", true)
						GameState.notify("Segredos dos Titas pesquisado! Portao do Tita liberado!", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(st_btn)
			if not bool(GameState.get_meta("temple_omniscience_done", false)):
				var om_lck: bool = GameState.current_age < 4
				var om_cost: Dictionary = {"gold": 500, "favor": 50}
				var om_btn := _make_action_button("Onisciencia\n[Era 4]" if om_lck else "Onisciencia\n(%s)" % PantheonCatalog.format_cost(om_cost), false, 174.0, 52.0)
				om_btn.disabled = om_lck
				om_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(om_cost):
						GameState.set_meta("temple_omniscience_done", true)
						for n in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(n) and "vision_radius" in n:
								n.vision_radius += 8.0
						GameState.notify("Onisciencia pesquisada! (+8m visao global)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(om_btn)
		elif first.building_kind == "wall":
			var w_tier: int = int(GameState.get_meta("wall_line_tier", 0))
			if w_tier < 3:
				var wn: Array[String] = ["Muro de Pedra", "Muralha Fortificada", "Muralha Cidadela"]
				var wa: Array[int] = [2, 3, 4]
				var wc: Array[Dictionary] = [{"wood": 150, "gold": 100}, {"wood": 250, "gold": 200}, {"wood": 350, "gold": 300}]
				var wm: Array[float] = [1.65, 1.50, 1.50]
				var w_lck: bool = GameState.current_age < wa[w_tier]
				var w_btn := _make_action_button("%s\n[Era %d]" % [wn[w_tier], wa[w_tier]] if w_lck else "%s\n(%s)" % [wn[w_tier], PantheonCatalog.format_cost(wc[w_tier])], false, 174.0, 52.0)
				w_btn.disabled = w_lck
				w_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(wc[w_tier]):
						GameState.set_meta("wall_line_tier", w_tier + 1)
						for b in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(b) and b is BuildingActor and String((b as BuildingActor).building_kind) == "wall":
								var ba: BuildingActor = b as BuildingActor
								ba.max_hp = int(round(float(ba.max_hp) * wm[w_tier]))
								ba.current_hp = mini(ba.max_hp, int(round(float(ba.current_hp) * wm[w_tier])))
						GameState.notify("%s pesquisada! (+%d%% HP nas Muralhas)" % [wn[w_tier], int(round((wm[w_tier] - 1.0) * 100.0))], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(w_btn)
		elif first.building_kind == "sky_passage":
			var tp_btn := _make_action_button("Teleportar Tropas\n(Passagem Celeste)", true, 174.0, 52.0)
			tp_btn.pressed.connect(func() -> void:
				var dest: BuildingActor = null
				for b in get_tree().get_nodes_in_group("faction_player"):
					if is_instance_valid(b) and b is BuildingActor and b != first and String((b as BuildingActor).building_kind) == "sky_passage" and (b as BuildingActor).is_constructed:
						dest = b as BuildingActor
						break
				if dest == null:
					GameState.notify("Construa outra Passagem Celeste para teleportar tropas!", true)
					return
				var moved: int = 0
				for u in get_tree().get_nodes_in_group("faction_player"):
					if is_instance_valid(u) and u is UnitActor and not (u as UnitActor).is_dead():
						var ua: UnitActor = u as UnitActor
						if ua.global_position.distance_to(first.global_position) <= 14.0:
							var angle: float = float(moved) * 0.9
							var off := Vector3(cos(angle) * 4.5, 0.0, sin(angle) * 4.5)
							ua.global_position = dest.global_position + off
							ua.global_position.y = AomTerrainRuntime.get_height(ua.global_position.x, ua.global_position.z)
							moved += 1
				if moved > 0:
					AudioDirector.play_sfx_3d("god_power", dest.global_position, GameState.active_pantheon)
					GameState.notify("%d unidade(s) teleportada(s) pela Passagem Celeste!" % moved, false)
				else:
					GameState.notify("Aproxime suas tropas (ate 14m) da Passagem Celeste!", true)
			)
			_command_grid.add_child(tp_btn)
		elif first.building_kind == "fortress":
			if not bool(GameState.get_meta("siege_engineers_done", false)):
				var se_locked: bool = GameState.current_age < 3
				var se_cost: Dictionary = {"wood": 200, "gold": 150}
				var se_txt: String = "Engenharia Cerco\n[Era 3]" if se_locked else "Engenharia Cerco\n(%s)" % PantheonCatalog.format_cost(se_cost)
				var se_btn := _make_action_button(se_txt, false, 174.0, 52.0)
				se_btn.disabled = se_locked
				se_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(se_cost):
						GameState.set_meta("siege_engineers_done", true)
						for u in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(u) and u is UnitActor and String((u as UnitActor).role) == "siege":
								var ua: UnitActor = u as UnitActor
								ua.base_attack *= 1.20
								ua.attack_crush *= 1.20
						GameState.notify("Engenharia de Cerco pesquisada! (+20%% dano de Cerco)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(se_btn)
		elif first.building_kind == "tower":
			var tw_tier: int = int(GameState.get_meta("tower_line_tier", 0))
			if tw_tier < 3:
				var tn: Array[String] = ["Torre de Vigia", "Torre de Guarda", "Torre Balista"]
				var ta: Array[int] = [2, 3, 4]
				var tc: Array[Dictionary] = [{"wood": 100, "gold": 100}, {"wood": 200, "gold": 200}, {"wood": 300, "gold": 300}]
				var tm: Array[float] = [1.25, 1.25, 1.30]
				var t_lck: bool = GameState.current_age < ta[tw_tier]
				var t_txt: String = "%s\n[Era %d]" % [tn[tw_tier], ta[tw_tier]] if t_lck else "%s\n(%s)" % [tn[tw_tier], PantheonCatalog.format_cost(tc[tw_tier])]
				var tb := _make_action_button(t_txt, false, 174.0, 52.0)
				tb.disabled = t_lck
				tb.pressed.connect(func() -> void:
					if GameState.spend_resources(tc[tw_tier]):
						GameState.set_meta("tower_line_tier", tw_tier + 1)
						for b in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(b) and b is BuildingActor and String((b as BuildingActor).building_kind) == "tower":
								var ba: BuildingActor = b as BuildingActor
								ba.max_hp = int(round(float(ba.max_hp) * tm[tw_tier]))
								ba.current_hp = mini(ba.max_hp, int(round(float(ba.current_hp) * tm[tw_tier])))
								ba.age_tier = mini(5, ba.age_tier + 1)
						GameState.notify("%s pesquisada! (+%d%% HP/Ataque)" % [tn[tw_tier], int(round((tm[tw_tier] - 1.0) * 100.0))], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(tb)
			if not bool(GameState.get_meta("tower_crenellations_done", false)):
				var cr_lck: bool = GameState.current_age < 3
				var cr_cost: Dictionary = {"wood": 150, "gold": 100}
				var cr_txt: String = "Seteiras\n[Era 3]" if cr_lck else "Seteiras\n(%s)" % PantheonCatalog.format_cost(cr_cost)
				var cr_btn := _make_action_button(cr_txt, false, 174.0, 52.0)
				cr_btn.disabled = cr_lck
				cr_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(cr_cost):
						GameState.set_meta("tower_crenellations_done", true)
						for b in get_tree().get_nodes_in_group("faction_player"):
							if is_instance_valid(b) and b is BuildingActor and String((b as BuildingActor).building_kind) == "tower":
								(b as BuildingActor).vision_radius += 3.0
						GameState.notify("Seteiras pesquisadas! (+3m alcance nas Torres)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(cr_btn)
		elif first.building_kind == "storehouse":
			var wood_t: int = int(GameState.get_meta("eco_wood_tier", 0))
			if wood_t < 3:
				var wn: Array[String] = ["Machado Manual", "Serra de Arco", "Carpinteiros"]
				var wa: Array[int] = [1, 2, 3]
				var wc: Array[Dictionary] = [{"food": 75, "gold": 50}, {"food": 150, "gold": 100}, {"food": 250, "gold": 150}]
				var w_lck: bool = GameState.current_age < wa[wood_t]
				var w_btn := _make_action_button("%s\n[Era %d]" % [wn[wood_t], wa[wood_t]] if w_lck else "%s\n(%s)" % [wn[wood_t], PantheonCatalog.format_cost(wc[wood_t])], false, 174.0, 52.0)
				w_btn.disabled = w_lck
				w_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(wc[wood_t]):
						GameState.set_meta("eco_wood_tier", wood_t + 1)
						GameState.notify("%s pesquisado! (+15%% coleta de Madeira)" % wn[wood_t], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(w_btn)
			var gold_t: int = int(GameState.get_meta("eco_gold_tier", 0))
			if gold_t < 3:
				var gn: Array[String] = ["Picareta", "Poco de Mina", "Pedreira"]
				var ga: Array[int] = [1, 2, 3]
				var gc: Array[Dictionary] = [{"food": 75, "wood": 50}, {"food": 150, "wood": 100}, {"food": 250, "wood": 150}]
				var g_lck: bool = GameState.current_age < ga[gold_t]
				var g_btn := _make_action_button("%s\n[Era %d]" % [gn[gold_t], ga[gold_t]] if g_lck else "%s\n(%s)" % [gn[gold_t], PantheonCatalog.format_cost(gc[gold_t])], false, 174.0, 52.0)
				g_btn.disabled = g_lck
				g_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(gc[gold_t]):
						GameState.set_meta("eco_gold_tier", gold_t + 1)
						GameState.notify("%s pesquisada! (+15%% coleta de Ouro)" % gn[gold_t], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(g_btn)
		elif first.building_kind == "granary":
			var food_t: int = int(GameState.get_meta("eco_food_tier", 0))
			if food_t < 3:
				var fn: Array[String] = ["Caes de Caca", "Arado", "Irrigacao"]
				var fa: Array[int] = [1, 2, 3]
				var fc: Array[Dictionary] = [{"wood": 50, "gold": 50}, {"wood": 120, "gold": 100}, {"wood": 220, "gold": 150}]
				var f_lck: bool = GameState.current_age < fa[food_t]
				var f_btn := _make_action_button("%s\n[Era %d]" % [fn[food_t], fa[food_t]] if f_lck else "%s\n(%s)" % [fn[food_t], PantheonCatalog.format_cost(fc[food_t])], false, 174.0, 52.0)
				f_btn.disabled = f_lck
				f_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(fc[food_t]):
						GameState.set_meta("eco_food_tier", food_t + 1)
						GameState.notify("%s pesquisado! (+15%% coleta de Alimento)" % fn[food_t], false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(f_btn)
			if not bool(GameState.get_meta("granary_husbandry_done", false)):
				var hb_cost: Dictionary = {"wood": 75, "gold": 75}
				var hb_btn := _make_action_button("Pecuaria\n(%s)" % PantheonCatalog.format_cost(hb_cost), false, 174.0, 52.0)
				hb_btn.pressed.connect(func() -> void:
					if GameState.spend_resources(hb_cost):
						GameState.set_meta("granary_husbandry_done", true)
						GameState.notify("Pecuaria pesquisada! (+20%% coleta de rebanho/alimento)", false)
						_rebuild_command_grid()
				)
				_command_grid.add_child(hb_btn)
		elif trainable.is_empty():
			var back_btn := _make_action_button("Centro Urbano", false, 174.0, 52.0)
			back_btn.pressed.connect(func() -> void:
				if _world != null:
					_world.focus_town_center()
			)
			_command_grid.add_child(back_btn)
		return

		if first.faction == "player" and not first.is_dead():
			if first.is_constructed:
				var rot_l := _make_action_button("↺ -45°", false, 84.0, 48.0)
				rot_l.pressed.connect(func() -> void:
					if is_instance_valid(first):
						first.rotation_degrees.y = wrapf(first.rotation_degrees.y - 45.0, 0.0, 360.0)
				)
				_command_grid.add_child(rot_l)
				var rot_r := _make_action_button("↻ +45°", false, 84.0, 48.0)
				rot_r.pressed.connect(func() -> void:
					if is_instance_valid(first):
						first.rotation_degrees.y = wrapf(first.rotation_degrees.y + 45.0, 0.0, 360.0)
				)
				_command_grid.add_child(rot_r)
				if first.building_kind == "wall":
					var gate_btn := _make_action_button("Portão\n(20 Mad)", true, 114.0, 48.0)
					gate_btn.pressed.connect(func() -> void:
						if is_instance_valid(first) and not first.is_dead() and GameState.spend_resources({"wood": 20}):
							first.convert_to_gate()
							GameState.notify("Portão construído na muralha!", false)
							_rebuild_command_grid()
					)
					_command_grid.add_child(gate_btn)
			var del_b_btn := _make_action_button("Demolir\n(Excluir)", true, 128.0, 48.0)
			del_b_btn.pressed.connect(func() -> void:
				if is_instance_valid(first) and not first.is_dead():
					first.take_damage(999999.0, "enemy")
				GameState.set_selection([])
				_rebuild_command_grid()
			)
			_command_grid.add_child(del_b_btn)
	if first is UnitActor:
		var has_military: bool = false
		var has_promotable: bool = false
		var has_myth: bool = false
		var player_units: Array = []
		for ent in sel:

			if is_instance_valid(ent) and ent is UnitActor and ent.faction == "player" and not ent.is_dead():
				player_units.append(ent)
				if ent.unit_kind != "villager":
					has_military = true
				if ent.can_promote_to_hero():
					has_promotable = true
				if not ent.special_ability_id.is_empty():
					has_myth = true

		if not has_military:
			_command_grid.columns = 3
			if has_promotable:
				var promo_v := _make_action_button(
					"Promover Heroi\n(%s)" % PantheonCatalog.format_cost(PantheonCatalog.HERO_PROMOTION_COST),
					true,
					174.0,
					48.0
				)
				promo_v.pressed.connect(func() -> void: _promote_selected_units(player_units))
				_command_grid.add_child(promo_v)

			for b_kind in PantheonCatalog.VILLAGER_BUILD_ORDER:
				var spec: Dictionary = PantheonCatalog.get_building_spec(b_kind)
				var b_req_age: int = int(spec.get("min_age", 1))
				var b_locked: bool = GameState.current_age < b_req_age
				var b_cost: Dictionary = PantheonCatalog.get_building_cost(GameState.active_pantheon, b_kind)
				var btn_txt: String = "%s\n[Era %d]" % [spec["name"], b_req_age] if b_locked else "%s\n(%s)" % [
					spec["name"],
					PantheonCatalog.format_cost(b_cost),
				]
				var btn := _make_action_button(btn_txt, false, 174.0, 48.0)
				if b_kind == "titan_gate":
					var tg_path: String = "res://assets/ui/icons/buildings/olympus_struct_building_titan_gate.png"
					if ResourceLoader.exists(tg_path):
						btn.icon = load(tg_path) as Texture2D
						btn.expand_icon = true
				btn.disabled = b_locked
				btn.pressed.connect(func() -> void: GameState.enter_build_mode(b_kind))
				_command_grid.add_child(btn)
		else:
			_command_grid.columns = 3
			for fid in PantheonCatalog.FORMATION_ORDER:
				var f_spec: Dictionary = PantheonCatalog.get_formation(fid)
				var is_active: bool = GameState.active_formation == fid
				var f_btn := _make_action_button(String(f_spec["short"]), is_active, 114.0, 48.0)
				f_btn.pressed.connect(func() -> void: GameState.set_formation(fid))
				_command_grid.add_child(f_btn)

			var stance_spec: Dictionary = PantheonCatalog.get_stance(GameState.active_stance)
			var stance_btn := _make_action_button("Postura:\n%s" % stance_spec["name"], false, 114.0, 48.0)
			stance_btn.pressed.connect(func() -> void: _cycle_stance())
			_command_grid.add_child(stance_btn)

			var stop_btn := _make_action_button("Parar", false, 114.0, 48.0)
			stop_btn.pressed.connect(func() -> void:
				for u in player_units:
					if is_instance_valid(u):
						u.command_stop()
				GameState.notify("Unidades em espera.", false)
			)
			_command_grid.add_child(stop_btn)

			if has_promotable:
				var promo_btn := _make_action_button(
					"Heroi\n(%s)" % PantheonCatalog.format_cost(PantheonCatalog.HERO_PROMOTION_COST),
					true,
					114.0,
					48.0
				)
				promo_btn.pressed.connect(func() -> void: _promote_selected_units(player_units))
				_command_grid.add_child(promo_btn)

			if has_myth:
				var myth_first: UnitActor = null
				for u in player_units:
					if not u.special_ability_id.is_empty():
						myth_first = u
						break
				if myth_first != null:
					var cast_txt: String = "Auto: %s\n(%s)" % [
						"ON" if myth_first.special_auto_cast else "OFF",
						myth_first.special_ability_name
					]
					var auto_btn := _make_action_button(cast_txt, myth_first.special_auto_cast, 114.0, 48.0)
					auto_btn.pressed.connect(func() -> void:
						for u in player_units:
							if not u.special_ability_id.is_empty():
								u.toggle_special_auto_cast()
						_rebuild_command_grid()
					)
					_command_grid.add_child(auto_btn)

					var cd_ready: bool = myth_first.special_ability_timer <= 0.0
					var trigger_txt: String = "%s\n(%s)" % [
						myth_first.special_ability_name,
						"Pronto" if cd_ready else "%.1fs" % myth_first.special_ability_timer
					]
					var trigger_btn := _make_action_button(trigger_txt, cd_ready, 114.0, 48.0)
					trigger_btn.disabled = not cd_ready
					trigger_btn.pressed.connect(func() -> void:
						for u in player_units:
							if not u.special_ability_id.is_empty():
								u.cast_special_ability()
						_rebuild_command_grid()
					)
					_command_grid.add_child(trigger_btn)

			var del_u_btn := _make_action_button("Excluir\nUnidade", true, 114.0, 48.0)
			del_u_btn.pressed.connect(func() -> void:
				for u in player_units:
					if is_instance_valid(u) and not u.is_dead():
						u.take_damage(999999.0, "enemy")
				GameState.set_selection([])
				_rebuild_command_grid()
			)
			_command_grid.add_child(del_u_btn)


func _cycle_stance() -> void:
	var idx: int = PantheonCatalog.STANCE_ORDER.find(GameState.active_stance)
	var next_idx: int = (idx + 1) % PantheonCatalog.STANCE_ORDER.size()
	GameState.set_stance(PantheonCatalog.STANCE_ORDER[next_idx])


func _promote_selected_units(units: Array) -> void:
	var promoted: int = 0

	for u in units:
		if is_instance_valid(u) and u.can_promote_to_hero():
			if u.promote_to_hero():
				promoted += 1
			else:
				break
	if promoted > 0:
		_rebuild_command_grid()


func _on_match_started(_player_pid: String, _enemy_pid: String) -> void:
	_match_elapsed_seconds = 0.0
	_match_timer_accum = 0.0
	_update_match_time_display()
	if _start_overlay != null:
		_start_overlay.visible = false
	_end_overlay.visible = false
	if _wonder_panel != null:
		_wonder_panel.visible = false
	if _dialogue_panel != null:
		_dialogue_panel.visible = false
	_connect_world_rules_and_triggers()
	_rebuild_divine_power_bar()
	_rebuild_command_grid()
	if _minimap != null:
		_minimap.queue_redraw()


func _on_match_ended(result: String) -> void:
	var p: Dictionary = PantheonCatalog.get_pantheon(GameState.active_pantheon)
	var ep: Dictionary = PantheonCatalog.get_pantheon(GameState.enemy_pantheon)
	var bm: Dictionary = PantheonCatalog.get_biome(GameState.active_biome)
	var diff: Dictionary = PantheonCatalog.get_ai_difficulty(GameState.ai_difficulty)
	if result == "victory":
		_end_title_label.text = "VITORIA OLIMPICA!"
		_end_title_label.add_theme_color_override("font_color", Color("#f6e08b"))
		_end_subtitle_label.text = "%s derrotaram %s (%s) em %s na %s!" % [
			p["name"],
			ep["name"],
			diff["name"],
			bm["name"],
			PantheonCatalog.get_age_name(GameState.current_age),
		]
	else:
		_end_title_label.text = "DERROTA EM BATALHA"
		_end_title_label.add_theme_color_override("font_color", Color("#fca5a5"))
		_end_subtitle_label.text = "Seu Centro Urbano caiu diante de %s (%s) em %s." % [
			ep["name"],
			diff["name"],
			bm["name"],
		]
	_end_overlay.visible = true


func _on_campaign_objectives_changed(chapter_id: String, title: String, objectives: Array) -> void:
	if chapter_id.is_empty():
		_campaign_panel.visible = false
		return
	_campaign_panel.visible = true
	AudioDirector.play_ui_sfx("objective")
	_campaign_title_lbl.text = title
	for child in _campaign_obj_vbox.get_children():
		child.queue_free()
	for obj in objectives:
		var lbl := Label.new()
		var done: bool = bool(obj.get("done", false))
		lbl.text = "%s %s" % ["[OK]" if done else "[ ]", String(obj.get("label", ""))]
		lbl.add_theme_color_override("font_color", Color("#4ade80") if done else Color("#e2e8f0"))
		lbl.add_theme_font_size_override("font_size", 12)
		_campaign_obj_vbox.add_child(lbl)


func _on_resources_changed(res: Dictionary) -> void:
	if _food_lbl != null:
		_food_lbl.text = _format_number(int(res.get("food", 0)))
	if _wood_lbl != null:
		_wood_lbl.text = _format_number(int(res.get("wood", 0)))
	if _gold_lbl != null:
		_gold_lbl.text = _format_number(int(res.get("gold", 0)))
	if _favor_lbl != null:
		_favor_lbl.text = _format_number(int(res.get("favor", 0)))


func _on_population_changed(used: int, cap: int) -> void:
	if _pop_lbl != null:
		_pop_lbl.text = "%d/%d" % [used, cap]


func _resolve_age_icon(age: int) -> Texture2D:
	var clamped_age: int = clampi(age, 1, 5)
	var path: String = "res://assets/ui/icons/ages/olympus_age_%d.png" % clamped_age
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _update_top_age_badge(age: int, custom_text: String = "") -> void:
	var tex: Texture2D = _resolve_age_icon(age)
	if _age_badge_icon != null:
		_age_badge_icon.texture = tex
		_age_badge_icon.visible = tex != null
	if _age_lbl != null:
		if not custom_text.is_empty():
			_age_lbl.text = custom_text
		elif tex != null:
			_age_lbl.text = PantheonCatalog.get_age_name(age)
		else:
			_age_lbl.text = "🏛️ %s ⚡" % PantheonCatalog.get_age_name(age)


func _on_age_changed(new_age: int) -> void:
	if GameState.is_wonder_age:
		_update_top_age_badge(new_age, "🌟 Era da Maravilha")
	else:
		_update_top_age_badge(new_age)
	for idx in range(_age_roman_labels.size()):
		var lbl: Label = _age_roman_labels[idx]
		if lbl != null:
			if idx == new_age - 1:
				lbl.add_theme_color_override("font_color", Color("#ffd97d"))
			elif idx < new_age - 1:
				lbl.add_theme_color_override("font_color", Color("#d8b96a"))
			else:
				lbl.add_theme_color_override("font_color", Color(0.75, 0.72, 0.66, 0.55))
	_refresh_power_buttons_state()
	_rebuild_command_grid()
	if new_age >= 5:
		_divine_btn.visible = true
		_divine_btn.text = "⚡ Deuses (T5)"


func _on_wonder_age_activated(_faction: String) -> void:
	if _age_lbl != null:
		_age_lbl.text = "🌟 Era da Maravilha"
	_rebuild_divine_power_bar()
	_rebuild_command_grid()


func _on_titan_summoned(_faction: String, _pantheon: String, titan_name: String) -> void:
	_on_notification("💥 %s despertou no campo de batalha!" % titan_name, true)
	_rebuild_command_grid()


func _on_age_advance_progress(active: bool, target_age: int, ratio: float) -> void:
	if _age_progress_bar != null:
		_age_progress_bar.visible = active
		_age_progress_bar.value = ratio * 100.0
	if _top_age_progress_bar != null:
		_top_age_progress_bar.visible = active
		_top_age_progress_bar.value = ratio * 100.0
	if active:
		_update_top_age_badge(target_age, "%s (%.0f%%)" % [PantheonCatalog.get_age_name(target_age), ratio * 100.0])
	else:
		if GameState.is_wonder_age:
			_update_top_age_badge(GameState.current_age, "🌟 Era da Maravilha")
		else:
			_update_top_age_badge(GameState.current_age)
	if not active:
		_rebuild_command_grid()


func _on_lighting_changed(is_night: bool) -> void:
	_day_night_btn.text = "☀️ Dia" if is_night else "🌙 Noite"


func _on_fog_toggled(enabled: bool) -> void:
	_fog_btn.text = "🌫 Neblina" if enabled else "🗺️ Livre"


func _on_audio_muted_changed(muted: bool) -> void:
	_audio_btn.text = "🔇 Mudo" if muted else "🔊 Som"


func _on_villager_priority_changed(preset: String) -> void:
	_update_priority_btn_label(preset)


func _update_priority_btn_label(preset: String) -> void:
	if _priority_btn == null:
		return
	var label_map: Dictionary = {
		"balanced": "⚖️ Equil",
		"age_rush": "⚡ Rush",
		"military": "⚔️ Militar",
		"off": "🛑 Manual"
	}
	_priority_btn.text = label_map.get(preset, "⚖️ Equil")


func _on_power_target_mode_changed(_power_id: String) -> void:
	_refresh_power_buttons_state()
	_rebuild_command_grid()


func _on_selection_changed(selected_nodes: Array) -> void:
	if _unit_card_stats_row != null:
		for c in _unit_card_stats_row.get_children():
			c.queue_free()

	if selected_nodes.is_empty():
		_unit_card_name.text = "Nenhuma seleção"
		_unit_card_lvl.text = ""
		_unit_card_hp_bar.value = 0.0
		_unit_card_hp_lbl.text = "-- / --"
		_set_unit_card_portrait_texture(null, "🏛️")
		_unit_card_banner_lbl.text = "TOQUE EM UMA UNIDADE OU CONSTRUÇÃO"
	elif selected_nodes.size() == 1 and is_instance_valid(selected_nodes[0]):
		var ent: Node = selected_nodes[0]
		var display_n: String = ent.get_display_name() if ent.has_method("get_display_name") else String(ent.name)
		_unit_card_name.text = display_n
		
		# Ícone de retrato temático
		var portrait_tex: Texture2D = _resolve_entity_portrait_texture(ent)
		if ent is BuildingActor:
			_set_unit_card_portrait_texture(portrait_tex, "🏛️")
			_unit_card_lvl.text = "Edifício"
		elif ent is UnitActor:
			var icon_map: Dictionary = {
				"villager": "👨‍🌾",
				"infantry": "🛡️",
				"archer": "🏹",
				"cavalry": "🐎",
				"siege": "🪵",
				"myth": "⚡",
				"hero": "⭐",
				"titan": "💥"
			}
			_set_unit_card_portrait_texture(portrait_tex, String(icon_map.get(ent.unit_kind, "⚔️")))
			_unit_card_lvl.text = "Lvl %d" % int(ent.veterancy_level if "veterancy_level" in ent else 1)
		else:
			_set_unit_card_portrait_texture(portrait_tex, "⚔️")
			_unit_card_lvl.text = "1"

		# HP
		if "current_hp" in ent and "max_hp" in ent:
			var cur_hp: float = float(ent.current_hp)
			var max_hp: float = float(ent.max_hp)
			_unit_card_hp_bar.max_value = max_hp
			_unit_card_hp_bar.value = cur_hp
			_unit_card_hp_lbl.text = "%d / %d" % [int(cur_hp), int(max_hp)]
		else:
			_unit_card_hp_bar.value = 100.0
			_unit_card_hp_lbl.text = "100%"

		# Linha de Atributos Compactos
		if _unit_card_stats_row != null:
			if "base_damage" in ent:
				var atk_lbl := Label.new()
				atk_lbl.text = "⚔️ %d" % int(ent.base_damage)
				atk_lbl.add_theme_font_size_override("font_size", 11)
				atk_lbl.add_theme_color_override("font_color", Color("#fca5a5"))
				_unit_card_stats_row.add_child(atk_lbl)
			if "armor_hack" in ent:
				var arm_lbl := Label.new()
				arm_lbl.text = "🛡️ %.0f%%" % (float(ent.armor_hack) * 100.0)
				arm_lbl.add_theme_font_size_override("font_size", 11)
				arm_lbl.add_theme_color_override("font_color", Color("#93c5fd"))
				_unit_card_stats_row.add_child(arm_lbl)
			if "move_speed" in ent:
				var spd_lbl := Label.new()
				spd_lbl.text = "🐎 %.1f" % float(ent.move_speed)
				spd_lbl.add_theme_font_size_override("font_size", 11)
				spd_lbl.add_theme_color_override("font_color", Color("#fde047"))
				_unit_card_stats_row.add_child(spd_lbl)

		var st: String = ent.get_status_text() if ent.has_method("get_status_text") else "EM PRONTIDÃO"
		_unit_card_banner_lbl.text = st.to_upper()
	else:
		var form_name: String = String(PantheonCatalog.get_formation(GameState.active_formation)["name"])
		var stance_name: String = String(PantheonCatalog.get_stance(GameState.active_stance)["name"])
		_unit_card_name.text = "%d Unidades" % selected_nodes.size()
		_unit_card_lvl.text = "Exército"
		_set_unit_card_portrait_texture(null, "⚔️")
		_unit_card_hp_bar.value = 100.0
		_unit_card_hp_lbl.text = "MÚLTIPLOS"
		_unit_card_banner_lbl.text = "FORMAÇÃO: %s · POSTURA: %s" % [form_name.to_upper(), stance_name.to_upper()]

	_rebuild_command_grid()


func _set_unit_card_portrait_texture(tex: Texture2D, fallback_emoji: String) -> void:
	if _unit_card_portrait != null and tex != null:
		_unit_card_portrait.texture = tex
		_unit_card_portrait.visible = true
		if _unit_card_portrait_icon != null:
			_unit_card_portrait_icon.visible = false
	else:
		if _unit_card_portrait != null:
			_unit_card_portrait.texture = null
			_unit_card_portrait.visible = false
		if _unit_card_portrait_icon != null:
			_unit_card_portrait_icon.text = fallback_emoji
			_unit_card_portrait_icon.visible = true


func _resolve_entity_portrait_texture(ent: Node) -> Texture2D:
	var icon_path: String = ""
	if ent is BuildingActor:
		var b_actor := ent as BuildingActor
		if b_actor.building_kind == "titan_gate":
			icon_path = "res://assets/ui/icons/buildings/olympus_struct_building_titan_gate.png"
	elif ent is UnitActor:
		var u_actor := ent as UnitActor
		if u_actor.unit_kind == "titan":
			match u_actor.pantheon_id:
				"greek":
					icon_path = "res://assets/ui/icons/skills/olympus_ability_special_x_titan_greek.png"
				"egyptian":
					icon_path = "res://assets/ui/icons/skills/olympus_ability_special_x_titan_egyptian.png"
				"norse":
					icon_path = "res://assets/ui/icons/skills/olympus_ability_special_x_titan_norse.png"
				"atlantean":
					icon_path = "res://assets/ui/icons/skills/olympus_ability_special_x_atlantean_titan_icons.png"
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		return load(icon_path) as Texture2D
	return null


func _on_build_mode_changed(_kind: String) -> void:
	_rebuild_command_grid()


func _on_tactics_changed(_id: String) -> void:
	_on_selection_changed(GameState.selected_entities)


func _on_notification(message: String, is_warning: bool) -> void:
	_toast_label.text = "✦ %s ✦" % message
	_toast_label.add_theme_color_override("font_color", Color("#fca5a5") if is_warning else Color("#f6e08b"))
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(_toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.tween_callback(func() -> void: _toast_panel.visible = false)


func _show_toast(message: String, is_warning: bool = false) -> void:
	_on_notification(message, is_warning)


func _make_metric_label(text_val: String, color: Color) -> Label:
	var lbl := Label.new()
	lbl.text = text_val
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", 13)
	return lbl


func _make_resource_pill(icon_str: String, initial_val: String, text_color: Color, icon_path: String = "") -> Dictionary:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _make_panel_style(Color(0.08, 0.12, 0.18, 0.8), 7, Color(0.83, 0.69, 0.22, 0.28), false))
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 7)
	m.add_theme_constant_override("margin_right", 7)
	m.add_theme_constant_override("margin_top", 3)
	m.add_theme_constant_override("margin_bottom", 3)
	pill.add_child(m)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	m.add_child(h)

	var icon_loaded: bool = false
	if not icon_path.is_empty():
		var tex: Texture2D = null
		if ResourceLoader.exists(icon_path):
			tex = load(icon_path) as Texture2D
		elif FileAccess.file_exists(ProjectSettings.globalize_path(icon_path)):
			var img := Image.new()
			if img.load(ProjectSettings.globalize_path(icon_path)) == OK:
				tex = ImageTexture.create_from_image(img)
		if tex != null:
			var trect := TextureRect.new()
			trect.texture = tex
			trect.custom_minimum_size = Vector2(16.0, 16.0)
			trect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			trect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			h.add_child(trect)
			icon_loaded = true

	if not icon_loaded:
		var icon_lbl := Label.new()
		icon_lbl.text = icon_str
		icon_lbl.add_theme_font_size_override("font_size", 13)
		h.add_child(icon_lbl)

	var val_lbl := Label.new()
	val_lbl.text = initial_val
	val_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.RESOURCE_VALUE, 13, text_color, 2)
	h.add_child(val_lbl)

	return {"container": pill, "label": val_lbl}


func _make_action_button(label_text: String, primary: bool, min_w: float, min_h: float) -> Button:
	var btn := Button.new()
	btn.text = label_text
	var compact_w: float = minf(min_w, 96.0) if min_w >= 120.0 else min_w
	btn.custom_minimum_size = Vector2(compact_w, maxf(min_h, 48.0))
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	btn.clip_text = true
	var text_col: Color = Color("#fef3c7") if primary else Color("#f1e6cf")
	OlympusTypography.apply_to_button(btn, OlympusTypography.Style.TACTICAL, 10, text_col)
	btn.add_theme_stylebox_override("normal", _make_btn_style(primary, false, false))
	btn.add_theme_stylebox_override("hover", _make_btn_style(primary, true, false))
	btn.add_theme_stylebox_override("pressed", _make_btn_style(primary, false, true))
	btn.add_theme_stylebox_override("disabled", _make_btn_style_disabled())
	btn.pressed.connect(func() -> void: AudioDirector.play_ui_sfx("button"))
	return btn


func _make_panel_style(bg: Color, radius: int, border_col: Color = Color(0.66, 0.51, 0.30, 0.95), shadow: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	# Converte painéis azul-escuros antigos para pedra grega esculpida (#2d241d) mantendo a opacidade
	if bg.b > bg.r + 0.015:
		sb.bg_color = Color(0.20, 0.16, 0.13, maxf(bg.a, 0.94))
	else:
		sb.bg_color = bg
	sb.border_color = Color(0.64, 0.50, 0.31, maxf(border_col.a, 0.90))
	sb.border_width_left = 3
	sb.border_width_right = 3
	sb.border_width_top = 3
	sb.border_width_bottom = 4
	sb.border_blend = true
	sb.set_corner_radius_all(mini(radius, 5))
	sb.anti_aliasing = true
	if shadow:
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


func _make_btn_style(primary: bool, hover: bool = false, pressed: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.border_blend = true
	sb.anti_aliasing = true
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	if primary:
		# Terracota / Bronze esculpido (estilo botões "Aldeão Grego" / "Herói Grego" do AoM)
		if pressed:
			sb.bg_color = Color("#3e2416")
			sb.border_color = Color("#b88d4c")
			sb.border_width_top = 2
			sb.border_width_bottom = 1
		elif hover:
			sb.bg_color = Color("#734529")
			sb.border_color = Color("#e8c37a")
			sb.border_width_top = 2
			sb.border_width_bottom = 3
		else:
			sb.bg_color = Color("#593520")
			sb.border_color = Color("#c49a56")
			sb.border_width_top = 2
			sb.border_width_bottom = 3
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
		sb.shadow_size = 5
		sb.shadow_offset = Vector2(0.0, 2.0)
	else:
		# Pedra / Bronze escuro envelhecido
		if pressed:
			sb.bg_color = Color("#211a14")
			sb.border_color = Color("#b59053")
			sb.border_width_top = 2
			sb.border_width_bottom = 1
		elif hover:
			sb.bg_color = Color("#4a3a2d")
			sb.border_color = Color("#d1aa64")
			sb.border_width_top = 2
			sb.border_width_bottom = 3
		else:
			sb.bg_color = Color("#342920")
			sb.border_color = Color("#8f6f42")
			sb.border_width_top = 2
			sb.border_width_bottom = 3
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0.0, 2.0)
	sb.set_corner_radius_all(4)
	return sb


func _make_btn_style_disabled() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.14, 0.11, 0.09, 0.72)
	sb.border_color = Color(0.38, 0.30, 0.21, 0.45)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.anti_aliasing = true
	return sb


# ── Códice do Olimpo — Modal Rápido de Inspeção Tática In-Game ────────────────
func _on_codex_quick_inspect_pressed() -> void:
	if GameState.selected_entities.is_empty():
		_open_codex_quick_inspect("greek")
		return

	var ent: Node = GameState.selected_entities[0]
	var key: String = ""
	if ent.has_method("get_unit_kind"):
		key = String(ent.get_unit_kind())
	elif "unit_kind" in ent:
		key = String(ent.unit_kind)
	elif "building_kind" in ent:
		key = String(ent.building_kind)
	else:
		key = String(ent.name).to_lower()

	_open_codex_quick_inspect(key)


func _open_codex_quick_inspect(lookup_key: String) -> void:
	var codex_node: Node = get_node_or_null("/root/OlympusCodex")
	if codex_node == null:
		return
	var entry: Dictionary = codex_node.get_entry(lookup_key)
	if entry.is_empty():
		_show_toast("Nenhum verbete encontrado no Códice para: %s" % lookup_key)
		return

	if _codex_modal == null:
		_build_codex_quick_modal()

	_codex_modal_title.text = "🏛️ %s" % String(entry.get("title", lookup_key))
	_codex_modal_category.text = "Panteão %s · %s" % [
		String(entry.get("pantheon", "Geral")).capitalize(),
		String(entry.get("category", "")).replace("_", " ").capitalize()
	]
	_codex_modal_lore.text = String(entry.get("lore", entry.get("summary", "")))

	for child in _codex_modal_meta.get_children():
		child.queue_free()

	var meta: Dictionary = entry.get("metadata", {})
	for k in meta:
		var lbl := Label.new()
		lbl.text = "• %s: %s" % [String(k).capitalize(), meta[k]]
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		_codex_modal_meta.add_child(lbl)

	_codex_modal.visible = true


func _build_codex_quick_modal() -> void:
	_codex_modal = PanelContainer.new()
	_codex_modal.set_anchors_preset(Control.PRESET_CENTER)
	_codex_modal.custom_minimum_size = Vector2(580, 420)
	_codex_modal.offset_left = -290.0
	_codex_modal.offset_right = 290.0
	_codex_modal.offset_top = -210.0
	_codex_modal.offset_bottom = 210.0
	_codex_modal.add_theme_stylebox_override("panel", _make_panel_style(Color(0.04, 0.06, 0.10, 0.96), 12, Color(0.83, 0.69, 0.22, 0.65), true))
	add_child(_codex_modal)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	_codex_modal.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var header_row := HBoxContainer.new()
	vbox.add_child(header_row)

	_codex_modal_title = Label.new()
	_codex_modal_title.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 18, Color("#f6e08b"))
	_codex_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(_codex_modal_title)

	var close_btn := Button.new()
	close_btn.text = "✕ Fechar"
	close_btn.custom_minimum_size = Vector2(80, 32)
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.pressed.connect(func() -> void: _codex_modal.visible = false)
	header_row.add_child(close_btn)

	_codex_modal_category = Label.new()
	_codex_modal_category.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 11, Color("#94a3b8"))
	vbox.add_child(_codex_modal_category)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 180)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_codex_modal_lore = Label.new()
	_codex_modal_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_codex_modal_lore.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.LORE, 13, Color("#e2e8f0"))
	_codex_modal_lore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_codex_modal_lore)

	_codex_modal_meta = VBoxContainer.new()
	_codex_modal_meta.add_theme_constant_override("separation", 3)
	vbox.add_child(_codex_modal_meta)


# ── Modal Monumental de Avanço de Era com Escolha de Deuses Menores (Estilo AoM Retold) ──
func _build_age_advancement_modal() -> void:
	_age_advancement_modal = Control.new()
	_age_advancement_modal.name = "AgeAdvancementModal"
	_age_advancement_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_age_advancement_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_age_advancement_modal.visible = false
	add_child(_age_advancement_modal)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.04, 0.07, 0.88)
	_age_advancement_modal.add_child(backdrop)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -470.0
	panel.offset_right = 470.0
	panel.offset_top = -280.0
	panel.offset_bottom = 280.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var sb_adv := StyleBoxFlat.new()
	sb_adv.bg_color = Color(0.05, 0.07, 0.12, 0.98)
	sb_adv.border_color = Color(0.88, 0.74, 0.32, 1.0)
	sb_adv.border_width_left = 3
	sb_adv.border_width_right = 3
	sb_adv.border_width_top = 3
	sb_adv.border_width_bottom = 3
	sb_adv.set_corner_radius_all(12)
	sb_adv.shadow_color = Color(0.0, 0.0, 0.0, 0.85)
	sb_adv.shadow_size = 20
	panel.add_theme_stylebox_override("panel", sb_adv)
	_age_advancement_modal.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	margin.add_child(main_vbox)

	# 1. Cabeçalho Majestoso
	var header_row := HBoxContainer.new()
	main_vbox.add_child(header_row)

	var header_text_box := VBoxContainer.new()
	header_text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(header_text_box)

	_age_modal_title_lbl = Label.new()
	_age_modal_title_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 17, Color("#ffd700"))
	header_text_box.add_child(_age_modal_title_lbl)

	_age_modal_subtitle_lbl = Label.new()
	_age_modal_subtitle_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 11, Color("#94a3b8"))
	header_text_box.add_child(_age_modal_subtitle_lbl)

	var close_btn := Button.new()
	close_btn.text = "✕ Fechar"
	close_btn.custom_minimum_size = Vector2(80, 32)
	OlympusTypography.apply_to_button(close_btn, OlympusTypography.Style.TACTICAL, 11, Color("#f1f5f9"))
	close_btn.add_theme_stylebox_override("normal", _make_btn_style(false, false, false))
	close_btn.add_theme_stylebox_override("hover", _make_btn_style(false, true, false))
	close_btn.add_theme_stylebox_override("pressed", _make_btn_style(false, false, true))
	close_btn.pressed.connect(_close_age_advancement_modal)
	header_row.add_child(close_btn)

	# Linha divisória em ouro
	var div_top := ColorRect.new()
	div_top.custom_minimum_size = Vector2(0, 2)
	div_top.color = Color(0.88, 0.74, 0.32, 0.65)
	main_vbox.add_child(div_top)

	# 2. Corpo do Modal (Medalhão da Era à esquerda + Cards de Deuses à direita)
	var body_row := HBoxContainer.new()
	body_row.add_theme_constant_override("separation", 14)
	body_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(body_row)

	# Coluna Esquerda: Medalhão da Era
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(115, 0)
	left_col.alignment = BoxContainer.ALIGNMENT_CENTER
	left_col.add_theme_constant_override("separation", 6)
	body_row.add_child(left_col)

	var emblem_box := PanelContainer.new()
	emblem_box.custom_minimum_size = Vector2(86, 86)
	emblem_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sb_emblem := StyleBoxFlat.new()
	sb_emblem.bg_color = Color(0.08, 0.11, 0.18, 0.98)
	sb_emblem.border_color = Color(0.92, 0.80, 0.40, 1.0)
	sb_emblem.border_width_left = 3
	sb_emblem.border_width_right = 3
	sb_emblem.border_width_top = 3
	sb_emblem.border_width_bottom = 3
	sb_emblem.set_corner_radius_all(43)
	sb_emblem.shadow_color = Color(0.88, 0.74, 0.32, 0.35)
	sb_emblem.shadow_size = 6
	emblem_box.add_theme_stylebox_override("panel", sb_emblem)
	left_col.add_child(emblem_box)

	_age_modal_emblem_icon = TextureRect.new()
	_age_modal_emblem_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_age_modal_emblem_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_age_modal_emblem_icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_age_modal_emblem_icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_age_modal_emblem_icon.visible = false
	emblem_box.add_child(_age_modal_emblem_icon)

	_age_modal_emblem_lbl = Label.new()
	_age_modal_emblem_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_age_modal_emblem_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_age_modal_emblem_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 34, Color("#fef08a"))
	emblem_box.add_child(_age_modal_emblem_lbl)

	_age_modal_age_name_lbl = Label.new()
	_age_modal_age_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_age_modal_age_name_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 12, Color("#e2e8f0"), 1)
	left_col.add_child(_age_modal_age_name_lbl)

	var div_left := ColorRect.new()
	div_left.custom_minimum_size = Vector2(70, 1)
	div_left.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	div_left.color = Color(0.88, 0.74, 0.32, 0.4)
	left_col.add_child(div_left)

	_age_modal_cost_lbl = Label.new()
	_age_modal_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_age_modal_cost_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 11, Color("#38bdf8"))
	left_col.add_child(_age_modal_cost_lbl)

	_age_modal_time_lbl = Label.new()
	_age_modal_time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_age_modal_time_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 10, Color("#94a3b8"))
	left_col.add_child(_age_modal_time_lbl)

	# Divisor Vertical
	var v_sep := ColorRect.new()
	v_sep.custom_minimum_size = Vector2(2, 0)
	v_sep.color = Color(0.88, 0.74, 0.32, 0.35)
	body_row.add_child(v_sep)

	# Coluna Direita: Cards dos Deuses Menores
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_row.add_child(scroll)

	_age_modal_cards_container = HBoxContainer.new()
	_age_modal_cards_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_age_modal_cards_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_age_modal_cards_container.add_theme_constant_override("separation", 14)
	scroll.add_child(_age_modal_cards_container)


func _open_age_advancement_modal(target_age: int = 0) -> void:
	if _age_advancement_modal == null:
		return
	if target_age <= 0:
		target_age = GameState.current_age + 1
	target_age = clampi(target_age, 2, 5)

	var panteao_id: String = GameState.active_pantheon
	var panteao_info: Dictionary = PantheonCatalog.get_pantheon(panteao_id)
	var panteao_name: String = String(panteao_info.get("name", "Grego")).to_upper()
	var age_name: String = PantheonCatalog.get_age_name(target_age)
	var roman: String = _get_age_roman(target_age)
	var cost: Dictionary = PantheonCatalog.get_age_cost(target_age)
	var adv_time: float = PantheonCatalog.get_age_advance_time(target_age)

	# Atualiza cabeçalho e medalhão
	_age_modal_title_lbl.text = "🏛️ PANTEÃO %s · AVANÇO DE ERA 🏛️" % panteao_name
	_age_modal_subtitle_lbl.text = "Escolha o Deus Protetor que abençoará sua civilização na %s (%s)" % [age_name, roman]
	_age_modal_emblem_lbl.text = roman
	var modal_age_tex: Texture2D = _resolve_age_icon(target_age)
	if _age_modal_emblem_icon != null and modal_age_tex != null:
		_age_modal_emblem_icon.texture = modal_age_tex
		_age_modal_emblem_icon.visible = true
		_age_modal_emblem_lbl.visible = false
	else:
		if _age_modal_emblem_icon != null:
			_age_modal_emblem_icon.visible = false
		_age_modal_emblem_lbl.visible = true
	_age_modal_age_name_lbl.text = age_name.to_upper()
	_age_modal_cost_lbl.text = "Custo:\n%s" % PantheonCatalog.format_cost(cost)
	_age_modal_time_lbl.text = "⏱️ Tempo: %ds" % int(adv_time)

	# Limpa cards anteriores
	for child in _age_modal_cards_container.get_children():
		child.queue_free()

	# Obtém as opções de Deuses Menores para esta Era
	var choices: Array[Dictionary] = PantheonCatalog.get_minor_god_choices(panteao_id, target_age)
	if choices.is_empty():
		choices = PantheonCatalog.get_minor_god_choices("greek", target_age)

	var can_afford: bool = GameState.can_afford(cost)

	for god in choices:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(360, 0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var sb_card := StyleBoxFlat.new()
		sb_card.bg_color = Color(0.07, 0.09, 0.15, 0.98)
		sb_card.border_color = Color(0.72, 0.60, 0.28, 0.85)
		sb_card.border_width_left = 2
		sb_card.border_width_right = 2
		sb_card.border_width_top = 2
		sb_card.border_width_bottom = 2
		sb_card.set_corner_radius_all(10)
		sb_card.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
		sb_card.shadow_size = 6
		card.add_theme_stylebox_override("panel", sb_card)
		_age_modal_cards_container.add_child(card)

		var card_margin := MarginContainer.new()
		card_margin.add_theme_constant_override("margin_left", 12)
		card_margin.add_theme_constant_override("margin_right", 12)
		card_margin.add_theme_constant_override("margin_top", 10)
		card_margin.add_theme_constant_override("margin_bottom", 10)
		card.add_child(card_margin)

		var card_vbox := VBoxContainer.new()
		card_vbox.add_theme_constant_override("separation", 6)
		card_margin.add_child(card_vbox)

		# Cabeçalho do Deus Menor
		var g_name_lbl := Label.new()
		g_name_lbl.text = String(god.get("name", "Deus Menor")).to_upper()
		g_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g_name_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.HEADING, 16, Color("#fef08a"))
		card_vbox.add_child(g_name_lbl)

		var g_title_lbl := Label.new()
		g_title_lbl.text = String(god.get("title", ""))
		g_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		g_title_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 10, Color("#7dd3fc"))
		card_vbox.add_child(g_title_lbl)

		var div_god := ColorRect.new()
		div_god.custom_minimum_size = Vector2(0, 1)
		div_god.color = Color(0.88, 0.74, 0.32, 0.3)
		card_vbox.add_child(div_god)

		# Linha Central: Retrato + 3 Caixas de Dádivas
		var mid_row := HBoxContainer.new()
		mid_row.add_theme_constant_override("separation", 8)
		card_vbox.add_child(mid_row)

		# Retrato do Deus
		var portrait_panel := PanelContainer.new()
		portrait_panel.custom_minimum_size = Vector2(90, 115)
		portrait_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var sb_port := StyleBoxFlat.new()
		sb_port.bg_color = Color(0.04, 0.05, 0.09)
		sb_port.border_color = Color(0.88, 0.74, 0.32, 0.7)
		sb_port.set_border_width_all(1)
		sb_port.set_corner_radius_all(6)
		portrait_panel.add_theme_stylebox_override("panel", sb_port)
		mid_row.add_child(portrait_panel)

		var port_tex_rect := TextureRect.new()
		port_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		port_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		port_tex_rect.custom_minimum_size = Vector2(88, 113)
		var p_tex: Texture2D = _load_portrait_texture(String(god.get("portrait", "")))
		if p_tex != null:
			port_tex_rect.texture = p_tex
		portrait_panel.add_child(port_tex_rect)

		# 3 Caixas de Dádivas
		var gifts_vbox := VBoxContainer.new()
		gifts_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gifts_vbox.add_theme_constant_override("separation", 4)
		mid_row.add_child(gifts_vbox)

		# 1. Poder Divino Box
		var gp_spec: Dictionary = god.get("god_power", {})
		var gp_box := _build_blessing_item(
			"⚡ PODER: %s" % String(gp_spec.get("name", "Poder")),
			String(gp_spec.get("desc", "")),
			Color("#38bdf8")
		)
		gifts_vbox.add_child(gp_box)

		# 2. Unidade Mítica Box
		var mu_spec: Dictionary = god.get("myth_unit", {})
		var mu_box := _build_blessing_item(
			"🦁 MÍTICA: %s" % String(mu_spec.get("name", "Criatura")),
			String(mu_spec.get("desc", "")),
			Color("#fbbf24")
		)
		gifts_vbox.add_child(mu_box)

		# 3. Tecnologia Divina Box
		var tech_spec: Dictionary = god.get("tech", {})
		var tech_box := _build_blessing_item(
			"📜 MELHORIA: %s" % String(tech_spec.get("name", "Tecnologia")),
			String(tech_spec.get("desc", "")),
			Color("#c084fc")
		)
		gifts_vbox.add_child(tech_box)

		# Bônus Passivos e Vantagens da Civilização
		var passives_box := VBoxContainer.new()
		passives_box.add_theme_constant_override("separation", 2)
		card_vbox.add_child(passives_box)

		var pass_title := Label.new()
		pass_title.text = "VANTAGENS E BÔNUS PASSIVOS:"
		pass_title.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 10, Color("#fde047"))
		passives_box.add_child(pass_title)

		var passives_list: Array = god.get("passives", [])
		for p_text in passives_list:
			var p_lbl := Label.new()
			p_lbl.text = String(p_text)
			p_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			p_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 10, Color("#cbd5e1"))
			passives_box.add_child(p_lbl)

		# Botão de Ação / Confirmação
		var advance_btn := Button.new()
		advance_btn.custom_minimum_size = Vector2(0, 42)
		if can_afford:
			advance_btn.text = "⚡ EVOLUIR COM %s" % String(god.get("name", "")).to_upper()
			OlympusTypography.apply_to_button(advance_btn, OlympusTypography.Style.HEADING, 12, Color("#0d121c"))
			advance_btn.add_theme_stylebox_override("normal", _make_btn_style(true, false, false))
			advance_btn.add_theme_stylebox_override("hover", _make_btn_style(true, true, false))
			advance_btn.add_theme_stylebox_override("pressed", _make_btn_style(true, false, true))
			var chosen_god: Dictionary = god.duplicate(true)
			advance_btn.pressed.connect(func() -> void: _confirm_age_advancement(chosen_god))
		else:
			var missing_parts: Array[String] = []
			for r in cost.keys():
				var cur_r: int = int(GameState.resources.get(r, 0))
				var req_r: int = int(cost[r])
				if cur_r < req_r:
					missing_parts.append("%d %s" % [req_r - cur_r, r.capitalize()])
			advance_btn.text = "🔒 Falta: %s" % (", ".join(missing_parts))
			advance_btn.disabled = true
			OlympusTypography.apply_to_button(advance_btn, OlympusTypography.Style.TACTICAL, 11, Color("#94a3b8"))
			advance_btn.add_theme_stylebox_override("disabled", _make_btn_style_disabled())
		card_vbox.add_child(advance_btn)

	_age_advancement_modal.visible = true


func _build_blessing_item(item_title: String, item_desc: String, accent_color: Color) -> PanelContainer:
	var box := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.10, 0.85)
	sb.border_color = accent_color
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	box.add_theme_stylebox_override("panel", sb)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	box.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 1)
	margin.add_child(vbox)

	var t_lbl := Label.new()
	t_lbl.text = item_title
	t_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 10, accent_color, 1)
	vbox.add_child(t_lbl)

	var d_lbl := Label.new()
	d_lbl.text = item_desc
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_lbl.label_settings = OlympusTypography.get_label_settings(OlympusTypography.Style.TACTICAL, 9, Color("#cbd5e1"))
	vbox.add_child(d_lbl)

	return box


func _close_age_advancement_modal() -> void:
	if _age_advancement_modal != null:
		_age_advancement_modal.visible = false


func _confirm_age_advancement(god: Dictionary) -> void:
	_close_age_advancement_modal()
	var success: bool = GameState.begin_age_advance(god)
	if success:
		AudioDirector.play_sfx_3d("divine_power", Vector3.ZERO, GameState.active_pantheon)
		_rebuild_divine_power_bar()


func _get_age_roman(age: int) -> String:
	match age:
		1: return "I"
		2: return "II"
		3: return "III"
		4: return "IV"
		5: return "V"
		_: return str(age)


func _load_portrait_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if _portrait_cache.has(path):
		return _portrait_cache[path] as Texture2D
	var global_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(global_p):
		var img := Image.load_from_file(global_p)
		if img != null and not img.is_empty():
			var tex := ImageTexture.create_from_image(img)
			_portrait_cache[path] = tex
			return tex
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			_portrait_cache[path] = tex
			return tex
	return null


# ==============================================================================
# ALERTA DE ATAQUE ESTILO RISE OF KINGDOMS (Borda Vermelha Pulsante)
# ==============================================================================
var _under_attack_vignette: Control = null
var _under_attack_tween: Tween = null


func _build_under_attack_vignette() -> void:
	if _under_attack_vignette != null:
		return
	var root := Control.new()
	root.name = "UnderAttackVignette"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.z_index = 90
	root.modulate.a = 0.0
	add_child(root)
	_under_attack_vignette = root

	var edge_size: float = 46.0
	var red_solid := Color(0.88, 0.04, 0.04, 0.72)
	var red_clear := Color(0.88, 0.04, 0.04, 0.0)

	# 4 bordas com gradiente (top, bottom, left, right)
	var specs: Array = [
		[Vector2(0.0, 0.0), Vector2(0.0, 1.0), 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, edge_size],
		[Vector2(0.0, 1.0), Vector2(0.0, 0.0), 0.0, 1.0, 1.0, 1.0, 0.0, -edge_size, 0.0, 0.0],
		[Vector2(0.0, 0.0), Vector2(1.0, 0.0), 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, edge_size, 0.0],
		[Vector2(1.0, 0.0), Vector2(0.0, 0.0), 1.0, 0.0, 1.0, 1.0, -edge_size, 0.0, 0.0, 0.0],
	]
	for sp in specs:
		var g := Gradient.new()
		g.colors = PackedColorArray([red_solid, red_clear])
		var gtex := GradientTexture2D.new()
		gtex.gradient = g
		gtex.fill_from = sp[0]
		gtex.fill_to = sp[1]
		gtex.width = 64
		gtex.height = 64
		var tex_rect := TextureRect.new()
		tex_rect.texture = gtex
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tex_rect.anchor_left = sp[2]
		tex_rect.anchor_top = sp[3]
		tex_rect.anchor_right = sp[4]
		tex_rect.anchor_bottom = sp[5]
		tex_rect.offset_left = sp[6]
		tex_rect.offset_top = sp[7]
		tex_rect.offset_right = sp[8]
		tex_rect.offset_bottom = sp[9]
		root.add_child(tex_rect)


func _on_player_under_attack(_world_pos: Vector3, _victim_name: String) -> void:
	if not GameState.under_attack_border_enabled:
		return
	if _under_attack_vignette == null:
		_build_under_attack_vignette()
	if _under_attack_vignette == null:
		return
	if _under_attack_tween != null and _under_attack_tween.is_valid():
		_under_attack_tween.kill()
	_under_attack_tween = create_tween()
	# 3 pulsos vermelhos intensos seguidos de fade-out suave (estilo Rise of Kingdoms)
	for _i in range(3):
		_under_attack_tween.tween_property(_under_attack_vignette, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
		_under_attack_tween.tween_property(_under_attack_vignette, "modulate:a", 0.28, 0.45).set_trans(Tween.TRANS_SINE)
	_under_attack_tween.tween_property(_under_attack_vignette, "modulate:a", 0.0, 0.80).set_trans(Tween.TRANS_SINE)


func _build_tutorial_panel() -> void:
	if GameState == null or not GameState.active_campaign_id.begins_with("tutorial_"):
		return
	var steps: Array[String] = []
	const TUT_PATH: String = "res://data/aom_official/tutorial_instructions.json"
	if FileAccess.file_exists(TUT_PATH):
		var f := FileAccess.open(TUT_PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				var entry: Variant = (parsed as Dictionary).get(GameState.active_campaign_id, {})
				if entry is Dictionary:
					var arr: Variant = (entry as Dictionary).get("instructions", [])
					if arr is Array:
						for it: Variant in (arr as Array):
							var s: String = String(it).strip_edges()
							if not s.is_empty():
								steps.append(s)
	if steps.is_empty():
		return
	_tutorial_steps = steps
	_tutorial_step_idx = 0

	_tutorial_panel = PanelContainer.new()
	_tutorial_panel.name = "TutorialInstructionPanel"
	_tutorial_panel.anchor_left = 0.0
	_tutorial_panel.anchor_right = 0.0
	_tutorial_panel.anchor_top = 0.0
	_tutorial_panel.anchor_bottom = 0.0
	_tutorial_panel.offset_left = 14.0
	_tutorial_panel.offset_right = 340.0
	_tutorial_panel.offset_top = 82.0
	_tutorial_panel.offset_bottom = 206.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.08, 0.88)
	sb.border_color = Color(0.72, 0.60, 0.32, 0.90)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	_tutorial_panel.add_theme_stylebox_override("panel", sb)
	add_child(_tutorial_panel)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	_tutorial_panel.add_child(m)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	m.add_child(vb)

	_tutorial_step_lbl = Label.new()
	_tutorial_step_lbl.add_theme_font_size_override("font_size", 14)
	_tutorial_step_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.42))
	vb.add_child(_tutorial_step_lbl)

	_tutorial_text_lbl = Label.new()
	_tutorial_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tutorial_text_lbl.add_theme_font_size_override("font_size", 13)
	_tutorial_text_lbl.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94))
	_tutorial_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(_tutorial_text_lbl)

	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_END
	hb.add_theme_constant_override("separation", 8)
	vb.add_child(hb)

	var prev_btn := Button.new()
	prev_btn.text = "< Anterior"
	prev_btn.custom_minimum_size = Vector2(96.0, 34.0)
	prev_btn.pressed.connect(func() -> void:
		if _tutorial_step_idx > 0:
			_tutorial_step_idx -= 1
			_refresh_tutorial_panel()
	)
	hb.add_child(prev_btn)

	var next_btn := Button.new()
	next_btn.text = "Proximo >"
	next_btn.custom_minimum_size = Vector2(96.0, 34.0)
	next_btn.pressed.connect(func() -> void:
		if _tutorial_step_idx + 1 < _tutorial_steps.size():
			_tutorial_step_idx += 1
			_refresh_tutorial_panel()
	)
	hb.add_child(next_btn)

	var close_btn := Button.new()
	close_btn.text = "Fechar"
	close_btn.custom_minimum_size = Vector2(76.0, 34.0)
	close_btn.pressed.connect(func() -> void:
		if is_instance_valid(_tutorial_panel):
			_tutorial_panel.visible = false
	)
	hb.add_child(close_btn)

	_refresh_tutorial_panel()


func _refresh_tutorial_panel() -> void:
	if _tutorial_step_lbl == null or _tutorial_text_lbl == null or _tutorial_steps.is_empty():
		return
	_tutorial_step_lbl.text = "Tutorial AoM — %d / %d" % [_tutorial_step_idx + 1, _tutorial_steps.size()]
	_tutorial_text_lbl.text = _tutorial_steps[_tutorial_step_idx]

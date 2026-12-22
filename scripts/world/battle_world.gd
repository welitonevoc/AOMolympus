class_name BattleWorld
extends Node3D
## Arena 3D principal do Age of Mythology: Olympus no Godot 4 (Fase 3).
## Integra RmsBridge (.xs oficiais do AoM), FogOfWarSystem, EnemyAIController,
## base do jogador + cidadela inimiga evolutiva, projeteis 3D e deteccao de Vitoria/Derrota.

const ARENA_SIZE: float = 220.0
const PLAYER_BASE_POS: Vector3 = Vector3(-66.0, 0.0, 60.0)
const ENEMY_BASE_POS: Vector3 = Vector3(66.0, 0.0, -60.0)

var arena_size: float = 220.0
var player_base_pos: Vector3 = Vector3(-66.0, 0.0, 60.0)
var enemy_base_pos: Vector3 = Vector3(66.0, 0.0, -60.0)

var _sun_light: DirectionalLight3D
var _world_env: WorldEnvironment
var _sky_mat: ProceduralSkyMaterial
var _nav_region: NavigationRegion3D
var _terrain_holder: Node3D
var _entities_root: Node3D
var _projectiles_root: Node3D
var _camera_rig: Node3D
var _fog_system: Node3D
var _ai_controller: Node
var _power_system: Node3D
var _post_game_menu: Control
var _post_game_result: String = ""
var _match_end_reason: String = ""
var _battle_hud: Node = null  # Referência ao BattleScreen (Painel H)
var _victory_rules: OlympusVictoryRules = null
var _trigger_engine: OlympusTriggerEngine = null
var _startup_config: OlympusStartupConfig = null
var _command_bindings: OlympusCommandBindings = null
var _last_idle_villager_idx: int = -1
var _auto_economy_timer: float = 0.0
var _mp_snapshot_timer: float = 0.0
var _koth_vault_node: Node3D = null
var _koth_owner: String = ""
var _koth_timer: float = 480.0
var _koth_warned_120: bool = false
var _koth_warned_30: bool = false
var _koth_resources_enabled: bool = false
var _koth_enable_timer: float = 30.0
var _active_map_rules: Dictionary = {}
var _rms_environment_triggers: Node = null


func _process(delta: float) -> void:
	var f_gen: float = OlympusRelicCatalog.get_effect_bonus(1, "favor_gen")
	var g_gen: float = OlympusRelicCatalog.get_effect_bonus(1, "gold_gen")
	var fd_gen: float = OlympusRelicCatalog.get_effect_bonus(1, "food_gen")
	if f_gen > 0.0:
		GameState.add_resource("favor", f_gen * delta)
	if g_gen > 0.0:
		GameState.add_resource("gold", g_gen * delta)
	if fd_gen > 0.0:
		GameState.add_resource("food", fd_gen * delta)
	if not GameState.match_started:
		return
	if _koth_vault_node != null and not _koth_resources_enabled:
		_koth_enable_timer = maxf(0.0, _koth_enable_timer - delta)
		if _koth_enable_timer <= 0.0:
			_koth_resources_enabled = true
	if _koth_vault_node != null and is_instance_valid(_koth_vault_node):
		_process_koth_vault(delta)
	_auto_economy_timer += delta
	if _auto_economy_timer >= 2.5:
		_auto_economy_timer = 0.0
		_auto_assign_idle_villagers()
	if MultiplayerManager != null and MultiplayerManager.is_multiplayer_active and MultiplayerManager.is_host:
		_mp_snapshot_timer += delta
		if _mp_snapshot_timer >= 0.20:
			_mp_snapshot_timer = 0.0
			_send_mp_state_snapshot()


func _ready() -> void:
	add_to_group("battle_world")
	_terrain_holder = Node3D.new()
	_terrain_holder.name = "BiomeTerrain"
	add_child(_terrain_holder)

	_entities_root = Node3D.new()
	_entities_root.name = "Entities"
	add_child(_entities_root)

	_projectiles_root = Node3D.new()
	_projectiles_root.name = "Projectiles"
	add_child(_projectiles_root)

	_victory_rules = OlympusVictoryRules.new()
	_victory_rules.name = "VictoryRules"
	add_child(_victory_rules)
	_victory_rules.victory_evaluated.connect(_on_victory_evaluated)

	_trigger_engine = OlympusTriggerEngine.new()
	_trigger_engine.name = "TriggerEngine"
	add_child(_trigger_engine)

	_startup_config = OlympusStartupConfig.new()
	_startup_config.name = "StartupConfig"
	add_child(_startup_config)

	_command_bindings = OlympusCommandBindings.new()
	_command_bindings.name = "CommandBindings"
	add_child(_command_bindings)

	_setup_lighting_and_sky()
	_setup_navigation_mesh()

	_camera_rig = get_node_or_null("../TouchRTSCamera") as Node3D
	_fog_system = get_node_or_null("../FogOfWarSystem") as Node3D
	_ai_controller = get_node_or_null("../EnemyAIController") as Node
	_power_system = get_node_or_null("../DivinePowerSystem") as Node3D

	var selector: Node = get_node_or_null("../SelectionController")
	if selector != null and _camera_rig != null:
		selector.bind(self, _camera_rig, _power_system)
	if _ai_controller != null:
		_ai_controller.bind(self)
	if _power_system != null:
		_power_system.bind(self)
	if _command_bindings != null and _camera_rig != null:
		_command_bindings.bind(self, _camera_rig)

	# === BattleScreen / Painel H (HUD da Partida) ===
	_battle_hud = get_node_or_null("../BattleScreen")
	if _battle_hud != null:
		# Vincula o minimapa com mundo, câmera e neblina
		if _battle_hud.has_method("bind_minimap"):
			_battle_hud.bind_minimap(self, _camera_rig, _fog_system)

		# Conecta sinais do HUD com o BattleWorld
		_battle_hud.build_requested.connect(_on_hud_build_requested)
		_battle_hud.power_requested.connect(_on_hud_power_requested)
		_battle_hud.formation_requested.connect(_on_hud_formation_requested)
		_battle_hud.stance_requested.connect(_on_hud_stance_requested)
		_battle_hud.unit_command.connect(_on_hud_unit_command)

	GameState.match_started_signal.connect(_on_match_started)
	GameState.match_ended.connect(_on_match_ended)
	GameState.lighting_changed.connect(_apply_day_night_lighting)
	GameState.divine_summoned_signal.connect(_on_divine_summoned)
	if MultiplayerManager != null:
		MultiplayerManager.rts_command_received.connect(_on_mp_command_received)
		MultiplayerManager.state_snapshot_received.connect(_on_mp_state_snapshot_received)
		MultiplayerManager.player_connected.connect(_on_mp_player_reconnected)
		MultiplayerManager.full_state_reconnect_received.connect(_on_mp_full_state_reconnect)
	_apply_day_night_lighting(GameState.is_night)

	call_deferred("_setup_match_initialization")


func _on_match_ended(result: String) -> void:
	if _post_game_menu != null and is_instance_valid(_post_game_menu):
		return
	get_tree().paused = true
	_post_game_result = result
	var menu_script: Script = preload("res://scripts/ui/post_game_menu.gd")
	_post_game_menu = menu_script.new() as Control
	_post_game_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	_post_game_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_post_game_menu)
	var stats: Dictionary = {
		"Condição": GameState.victory_condition,
		"Dificuldade": GameState.ai_difficulty,
		"Deus": GameState.active_major_god,
		"Mapa": GameState.active_biome,
		"Poderes usados": GameState.powers_cast_count,
	}
	if not _match_end_reason.is_empty():
		stats["Motivo"] = _match_end_reason
	if result == "victory" and not GameState.active_campaign_id.is_empty() and OlympusCampaignSystem.instance != null:
		stats["Estrelas"] = OlympusCampaignSystem.instance.get_mission_stars(GameState.active_campaign_id)
	_post_game_menu.set_match_summary(result, stats)
	var campaign_index: int = CampaignManager.CHAPTER_ORDER.find(GameState.active_campaign_id)
	var has_next_chapter: bool = result == "victory" and campaign_index >= 0 and campaign_index + 1 < CampaignManager.CHAPTER_ORDER.size()
	_post_game_menu.set_campaign_next_available(has_next_chapter)
	_post_game_menu.main_menu.connect(_return_to_main_menu)
	_post_game_menu.replay_requested.connect(_replay_match)
	_post_game_menu.campaign_next.connect(_continue_campaign)


func _on_victory_evaluated(_mode: String, _winner_faction: String, reason: String) -> void:
	_match_end_reason = reason


func _return_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")


func _replay_match() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _continue_campaign() -> void:
	get_tree().paused = false
	if _post_game_result != "victory" or GameState.active_campaign_id.is_empty():
		_return_to_main_menu()
		return
	var current_index: int = CampaignManager.CHAPTER_ORDER.find(GameState.active_campaign_id)
	var next_id: String = ""
	if current_index >= 0 and current_index + 1 < CampaignManager.CHAPTER_ORDER.size():
		next_id = CampaignManager.CHAPTER_ORDER[current_index + 1]
	if next_id.is_empty():
		_return_to_main_menu()
		return
	var campaign_difficulty: String = String(GameState.match_settings.get("campaign_difficulty", ""))
	GameState.start_campaign_chapter(next_id, campaign_difficulty)
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _setup_match_initialization() -> void:
	if SaveLoadSystem != null and SaveLoadSystem.is_loading_from_save:
		SaveLoadSystem.apply_pending_to_world(self, _camera_rig)
	elif GameState.match_started:
		# Partida ja iniciada (ex: vindo da TitleScreen com start_new_match chamado antes da troca de cena).
		# Re-emite o sinal para que todos os subsistemas da cena (BattleWorld, EnemyAIController, FogOfWarSystem,
		# DivinePowerSystem, MobileHUD, AudioDirector, CampaignManager) recebam a notificacao sincronizada
		# apos todos os nos estarem totalmente prontos na arvore da cena.
		GameState.match_started_signal.emit(GameState.active_pantheon, GameState.enemy_pantheon)
	else:
		# Auto-inicia partida padrao de teste caso a cena seja aberta diretamente com parametros na ordem correta
		GameState.start_new_match(
			GameState.active_pantheon,
			GameState.active_biome,
			GameState.ai_difficulty,
			-1,
			"",
			GameState.enemy_pantheon,
			"",
			"conquest",
			GameState.starting_resources_mode,
			1,
			GameState.active_map_size
		)
	if Engine.get_meta("arena_test_mode", false):
		call_deferred("_setup_arena_test_dummy")


var _is_arena_mode: bool = false
var _arena_center_pos: Vector3 = Vector3.ZERO

func _setup_arena_test_dummy() -> void:
	Engine.set_meta("arena_test_mode", false)
	_is_arena_mode = true
	if is_instance_valid(_victory_rules):
		_victory_rules.queue_free()
		_victory_rules = null
	var udata: Dictionary = Engine.get_meta("arena_unit_data", {})
	var pantheon: String = String(udata.get("pantheon", GameState.active_pantheon))
	var uid: String = String(udata.get("id", "villager")).replace("olympus_", "")
	var center_pos: Vector3 = Vector3(0.0, 0.0, 0.0)
	for child in _entities_root.get_children():
		if child is UnitActor and String((child as UnitActor).faction) == "player":
			center_pos = (child as Node3D).position
			break
	_arena_center_pos = center_pos
	# Limpar centro urbano, aldeões, animais e inimigos da partida normal (Arena limpa)
	for child in _entities_root.get_children():
		child.queue_free()
	# Spawna apenas o Espantalho de Treino em Pose T (sem aldeão inicial)
	_spawn_arena_dummy(center_pos + Vector3(2.5, 0.0, 0.0))
	_build_arena_spawner_ui()


func _spawn_arena_dummy(pos: Vector3) -> void:
	var dummy: UnitActor = spawn_unit("villager", pos, "enemy", "greek")
	if dummy != null:
		dummy.set_meta("is_immortal_dummy", true)
		dummy.max_hp = 999999
		dummy.current_hp = 999999
		dummy.base_attack = 0.0
		dummy.base_speed = 0.0
		dummy.display_name = "Espantalho de Treino"
		for c in dummy.get_children():
			if c.name == "VisualHolder" or c is Node3D:
				for sub in c.get_children():
					sub.queue_free()
				var tpose := _build_arena_tpose_dummy()
				c.add_child(tpose)
				break


func _build_arena_spawner_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ArenaSpawnerLayer"
	layer.layer = 30
	add_child(layer)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -210
	panel.offset_right = -10
	panel.offset_top = -170
	panel.offset_bottom = 170
	layer.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🎯 ARENA — SPAWNER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var opt_unit := OptionButton.new()
	var unit_list: Array = [
		["⚡ Deus Zeus", "avatar_zeus"],
		["Aldeão", "villager"],
		["Hoplita", "hoplite"],
		["Arqueiro", "toxotes"],
		["Cavalaria", "hippikon"],
		["Herói Ajax", "hero_greek_ajax"],
		["Minotauro", "minotaur"],
		["Colosso", "colossus"],
		["⚡ Colosso de Zeus", "colossus_zeus"],
		["Centauro", "centaur"],
		["Ciclope", "cyclops"],
		["Espantalho (Pose T)", "dummy"],
	]
	for u in unit_list:
		opt_unit.add_item(String(u[0]))
	vbox.add_child(opt_unit)

	var opt_side := OptionButton.new()
	opt_side.add_item("Aliado (Player)")
	opt_side.add_item("Inimigo (Enemy)")
	vbox.add_child(opt_side)

	var opt_qty := OptionButton.new()
	opt_qty.add_item("1x")
	opt_qty.add_item("3x")
	opt_qty.add_item("5x")
	vbox.add_child(opt_qty)

	var btn_spawn := Button.new()
	btn_spawn.text = "+ Adicionar na Arena"
	btn_spawn.pressed.connect(func() -> void:
		var idx: int = opt_unit.selected
		var slug: String = String(unit_list[idx][1])
		var fac: String = "player" if opt_side.selected == 0 else "enemy"
		var qty_map: Array[int] = [1, 3, 5]
		var qty: int = qty_map[opt_qty.selected]
		for i in range(qty):
			var off_x: float = (-3.0 if fac == "player" else 3.0) + randf_range(-1.5, 1.5)
			var off_z: float = randf_range(-2.5, 2.5)
			var pos: Vector3 = _arena_center_pos + Vector3(off_x, 0.0, off_z)
			if slug == "dummy":
				_spawn_arena_dummy(pos)
			else:
				var sp_pantheon: String = "greek" if slug == "avatar_zeus" else GameState.active_pantheon
				var u: UnitActor = spawn_unit(slug, pos, fac, sp_pantheon)
				if u != null and fac == "enemy":
					u.set_stance("aggressive")
					for child in _entities_root.get_children():
						if child is UnitActor and String((child as UnitActor).faction) == "player" and (child as UnitActor).hp > 0.0:
							u.command_attack(child as Node3D)
							break
	)
	vbox.add_child(btn_spawn)

	var btn_clear := Button.new()
	btn_clear.text = "🗑 Limpar Arena"
	btn_clear.pressed.connect(func() -> void:
		for child in _entities_root.get_children():
			child.queue_free()
	)
	vbox.add_child(btn_clear)

	var btn_back := Button.new()
	btn_back.text = "← Voltar Menu"
	btn_back.pressed.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	)
	vbox.add_child(btn_back)


func _build_arena_tpose_dummy() -> Node3D:
	var root := Node3D.new()
	root.name = "TPoseDummy"
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.42, 0.27, 0.15)
	var straw := StandardMaterial3D.new()
	straw.albedo_color = Color(0.76, 0.64, 0.36)
	var target_mat := StandardMaterial3D.new()
	target_mat.albedo_color = Color(0.85, 0.18, 0.18)

	var post := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.08
	pm.bottom_radius = 0.10
	pm.height = 2.2
	post.mesh = pm
	post.position = Vector3(0.0, 1.1, 0.0)
	post.material_override = wood
	root.add_child(post)

	var arms := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(1.6, 0.14, 0.14)
	arms.mesh = am
	arms.position = Vector3(0.0, 1.55, 0.0)
	arms.material_override = wood
	root.add_child(arms)

	var torso := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.30
	tm.bottom_radius = 0.24
	tm.height = 0.85
	torso.mesh = tm
	torso.position = Vector3(0.0, 1.35, 0.0)
	torso.material_override = straw
	root.add_child(torso)

	var bullseye := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.20
	bm.bottom_radius = 0.20
	bm.height = 0.06
	bullseye.mesh = bm
	bullseye.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	bullseye.position = Vector3(-0.28, 1.38, 0.0)
	bullseye.material_override = target_mat
	root.add_child(bullseye)

	var head := MeshInstance3D.new()
	var hm := SphereMesh.new()
	hm.radius = 0.22
	head.mesh = hm
	head.position = Vector3(0.0, 1.98, 0.0)
	head.material_override = straw
	root.add_child(head)

	return root


func get_fog_system() -> FogOfWarSystem:
	return _fog_system


func _on_match_started(pantheon_id: String, enemy_pantheon_id: String) -> void:
	if not GameState.active_campaign_id.is_empty():
		var scn_res: Dictionary = OlympusScenarioCatalog.get_scenario(GameState.active_campaign_id)
		if not scn_res.is_empty():
			OlympusScenarioSpawner.apply_scenario_to_game_state(scn_res)
	elif is_instance_valid(_startup_config):
		_startup_config.apply_resource_preset(GameState.starting_resources_mode)

	for child in _entities_root.get_children():
		child.queue_free()
	for proj in _projectiles_root.get_children():
		proj.queue_free()

	if MultiplayerManager != null:
		MultiplayerManager.reset_net_ids()
		if _ai_controller != null:
			var is_tutorial: bool = GameState.active_campaign_id.begins_with("tutorial_")
			var ai_enabled: bool = (not is_tutorial) and (not MultiplayerManager.is_multiplayer_active or MultiplayerManager.has_ai_slots())
			_ai_controller.set_process(ai_enabled)
			_ai_controller.set_physics_process(ai_enabled)
			if is_tutorial:
				print("[AoM Tutorial] Modo cenario ativo (IA skirmish desativada).")

	# 1. Obtem tamanho dinamico da arena conforme o tamanho do mapa configurado
	arena_size = GameState.get_active_arena_size()
	_setup_navigation_mesh()
	var ratio: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("player_base_ratio", 0.32))
	player_base_pos = Vector3(-arena_size * ratio, 0.0, arena_size * (ratio * 0.90))
	enemy_base_pos = Vector3(arena_size * ratio, 0.0, -arena_size * (ratio * 0.90))

	# 2. Gera o mapa fielmente via RMS (.xs original do AoM) — exceto em tutoriais oficiais (.aomscn)
	var is_tutorial_scenario: bool = GameState.active_campaign_id.begins_with("tutorial_")
	var gen_result: Dictionary = {}
	var generated_from_xs: bool = false
	if not is_tutorial_scenario:
		var xs_path: String = _resolve_xs_map_path(GameState.active_random_map_preset)
		if xs_path.is_empty():
			xs_path = _resolve_xs_map_path(AomRandomMapCatalog.get_default_preset_id())
		if not xs_path.is_empty():
			gen_result = preload("res://scripts/rms/rms_bridge.gd").build_from_xs(
				xs_path,
				_terrain_holder,
				GameState.active_biome,
				GameState.active_map_size,
				GameState.map_seed,
				GameState.active_player_count,
				pantheon_id,
				enemy_pantheon_id,
				GameState.skirmish_player_configs
			)
			if not gen_result.is_empty():
				generated_from_xs = true
				arena_size = float(gen_result.get("arena_size", arena_size))
				player_base_pos = gen_result.get("player_base", player_base_pos)
				enemy_base_pos = gen_result.get("enemy_base", enemy_base_pos)
				_setup_navigation_mesh()
		else:
			push_error("BattleWorld: nenhum script .xs oficial encontrado para '%s'." % GameState.active_random_map_preset)
	else:
		print("[AoM Tutorial] Geracao RMS pulada — usando terreno e objetos do .aomscn oficial.")
	_active_map_rules = gen_result.get("map_rules", {})
	if is_instance_valid(_rms_environment_triggers):
		_rms_environment_triggers.queue_free()
	_rms_environment_triggers = null
	if generated_from_xs and String(GameState.active_random_map_preset).to_lower() in ["nomad", "tundra"]:
		var environment_triggers := preload("res://scripts/rms/rms_environment_triggers.gd").new()
		environment_triggers.configure(gen_result.get("rms_triggers", []), _terrain_holder)
		add_child(environment_triggers)
		_rms_environment_triggers = environment_triggers
	_koth_vault_node = null
	_koth_owner = ""
	_koth_timer = 480.0
	_koth_warned_120 = false
	_koth_warned_30 = false
	_koth_resources_enabled = false
	_koth_enable_timer = 30.0

	# Aplica recursos iniciais oficiais do AoM: The Titans por panteão (no modo padrão) + bônus do `.xs` (ex.: Nomad)
	if GameState.active_campaign_id.is_empty() and GameState.starting_resources_mode == "standard":
		var off_res: Dictionary = AomOfficialTables.get_starting_resources(pantheon_id)
		for rk in off_res.keys():
			GameState.resources[rk] = float(off_res[rk])
		var bonus_map: Dictionary = gen_result.get("player_bonus_resources", {})
		var p1_bonus: Dictionary = bonus_map.get(1, {})
		for bk in p1_bonus.keys():
			if float(p1_bonus[bk]) > 0.0:
				GameState.add_resource(String(bk), float(p1_bonus[bk]))

	# Iluminação oficial `.lgt` do mapa (ou ciclo dia/noite)
	var map_lgt: String = String(gen_result.get("lighting_set", ""))
	if not map_lgt.is_empty() and not GameState.is_night:
		OlympusAtmosphereDirector.set_lighting_set(map_lgt, 0.0)
	else:
		_apply_day_night_lighting(GameState.is_night)

	# 3. Instancia recursos, fauna, peixes e predadores do `.xs`
	_load_official_tutorial_data()
	_spawn_official_tutorial_objects()
	if not GameState.active_campaign_id.is_empty():
		var scn_setup: Dictionary = OlympusScenarioCatalog.get_scenario(GameState.active_campaign_id)
		if not scn_setup.is_empty():
			# Registra deferred via metodo de instancia para rodar apos OlympusTriggerEngine.reset_engine()
			call_deferred("_deferred_setup_scenario", scn_setup)
	var res_plan: Array = gen_result.get("resources", [])
	for item in res_plan:
		var r_pos: Vector3 = item["pos"]
		if String(item["kind"]) == "predator":
			_spawn_predator(String(item.get("variant", "wolf")), r_pos)
			continue
		if not generated_from_xs:
			for base_p in [player_base_pos, enemy_base_pos]:
				var diff_xz := Vector2(r_pos.x - base_p.x, r_pos.z - base_p.z)
				if diff_xz.length() < 11.0:
					var push_dir: Vector2 = diff_xz.normalized() if diff_xz.length_squared() > 0.01 else Vector2(1.0, 0.0)
					r_pos.x = base_p.x + push_dir.x * 13.5
					r_pos.z = base_p.z + push_dir.y * 13.5
		_spawn_resource(String(item["kind"]), r_pos, float(item["amount"]), String(item.get("variant", "")))

	# Recursos artificiais somente no gerador alternativo; mapas RMS preservam as posições do .xs.
	var half_lim: float = arena_size * 0.44
	for base_idx in range(0 if generated_from_xs else 2):
		var b_pos: Vector3 = player_base_pos if base_idx == 0 else enemy_base_pos
		var opp_pos: Vector3 = enemy_base_pos if base_idx == 0 else player_base_pos
		var fwd_v := Vector2(opp_pos.x - b_pos.x, opp_pos.z - b_pos.z)
		var fwd_dir: Vector2 = fwd_v.normalized() if fwd_v.length_squared() > 0.01 else Vector2(1.0, 0.0)
		var side_dir := Vector2(-fwd_dir.y, fwd_dir.x)

		# Contar minas de ouro e árvores próximas a este lado
		var near_gold_cnt: int = 0
		var close_gold: bool = false
		var near_wood_cnt: int = 0
		for r in get_tree().get_nodes_in_group("resources"):
			if r is ResourceNode:
				var rn := r as ResourceNode
				var d_xz: float = Vector2(rn.global_position.x - b_pos.x, rn.global_position.z - b_pos.z).length()
				if rn.resource_kind == "gold":
					if d_xz <= 28.0:
						close_gold = true
					if d_xz <= 68.0:
						near_gold_cnt += 1
				elif rn.resource_kind == "wood" and d_xz <= 60.0:
					near_wood_cnt += 1

		if not close_gold:
			var g0 := Vector3(
				clampf(b_pos.x - fwd_dir.x * 16.0 + side_dir.x * 5.0, -half_lim, half_lim),
				0.0,
				clampf(b_pos.z - fwd_dir.y * 16.0 + side_dir.y * 5.0, -half_lim, half_lim)
			)
			_spawn_resource("gold", g0, 3000.0, "")
			near_gold_cnt += 1

		var extra_gold_offsets: Array[Vector2] = [
			(-fwd_dir * 14.0 + side_dir * 34.0),
			(fwd_dir * 42.0 - side_dir * 22.0),
		]
		for off_g in extra_gold_offsets:
			if near_gold_cnt >= 3:
				break
			var gx: float = clampf(b_pos.x + off_g.x, -half_lim, half_lim)
			var gz: float = clampf(b_pos.z + off_g.y, -half_lim, half_lim)
			if not RmsBridge.is_water_at(gx, gz):
				_spawn_resource("gold", Vector3(gx, 0.0, gz), 2500.0, "")
				near_gold_cnt += 1

		# Garantir bosques densos de madeira (pelo menos 24 árvores por lado)
		if near_wood_cnt < 24:
			var grove_offsets: Array[Vector2] = [
				(-fwd_dir * 20.0 - side_dir * 16.0),
				(fwd_dir * 18.0 + side_dir * 26.0),
				(-fwd_dir * 8.0 + side_dir * 30.0),
			]
			for g_off in grove_offsets:
				var cx: float = clampf(b_pos.x + g_off.x, -half_lim, half_lim)
				var cz: float = clampf(b_pos.z + g_off.y, -half_lim, half_lim)
				if RmsBridge.is_water_at(cx, cz):
					continue
				for t_i in range(8):
					var t_ang: float = (float(t_i) / 8.0) * TAU + randf_range(-0.25, 0.25)
					var t_rad: float = randf_range(2.2, 6.5)
					var tx: float = clampf(cx + cos(t_ang) * t_rad, -half_lim, half_lim)
					var tz: float = clampf(cz + sin(t_ang) * t_rad, -half_lim, half_lim)
					if not RmsBridge.is_water_at(tx, tz):
						_spawn_resource("wood", Vector3(tx, 0.0, tz), 300.0, "oak")

	# 3.05 Assentamentos Neutros (`Settlement` do `.xs`) onde TCs podem ser erguidos
	# O `.xs` original determina quantos assentamentos cada mapa tem. Só gere
	# posições substitutas quando a geração não retornou nenhum.
	var xs_settlements: Array = gen_result.get("settlements", [])
	var spawned_settlements: Array[Vector3] = []
	for s_idx in range(xs_settlements.size()):
		var sp: Vector3 = xs_settlements[s_idx]
		_spawn_neutral_settlement_foundation(sp, s_idx)
		spawned_settlements.append(sp)

	if xs_settlements.is_empty():
		var fallback_nomad: bool = bool(_active_map_rules.get("is_nomad", false))
		var target_per_side: int = 3 if fallback_nomad else 2
		var min_settlement_gap: float = 50.0 if fallback_nomad else 24.0
		var next_s_idx: int = 0
		for base_idx in range(2):
			var b_pos: Vector3 = player_base_pos if base_idx == 0 else enemy_base_pos
			var opp_pos: Vector3 = enemy_base_pos if base_idx == 0 else player_base_pos
			var fwd_v := Vector2(opp_pos.x - b_pos.x, opp_pos.z - b_pos.z)
			var fwd_dir: Vector2 = fwd_v.normalized() if fwd_v.length_squared() > 0.01 else Vector2(1.0, 0.0)
			var side_dir := Vector2(-fwd_dir.y, fwd_dir.x)
			var desired_offsets: Array[Vector2] = [
				(-fwd_dir * 16.0 - side_dir * 38.0),
				(fwd_dir * 46.0 + side_dir * 26.0),
			]
			if fallback_nomad:
				desired_offsets.append(-fwd_dir * 28.0 + side_dir * 30.0)

			var side_count: int = 0
			for off_s in desired_offsets:
				if side_count >= target_per_side:
					break
				var sx: float = clampf(b_pos.x + off_s.x, -half_lim, half_lim)
				var sz: float = clampf(b_pos.z + off_s.y, -half_lim, half_lim)
				if RmsBridge.is_water_at(sx, sz):
					sx = clampf(b_pos.x + off_s.x - side_dir.x * 52.0, -half_lim, half_lim)
					sz = clampf(b_pos.z + off_s.y - side_dir.y * 52.0, -half_lim, half_lim)
				var cand_s := Vector3(sx, 0.0, sz)
				var too_close: bool = cand_s.distance_to(b_pos) < 26.0 or cand_s.distance_to(opp_pos) < 26.0
				for ex_s in spawned_settlements:
					if ex_s.distance_to(cand_s) < min_settlement_gap:
						too_close = true
						break
				if not too_close and not RmsBridge.is_water_at(sx, sz):
					_spawn_neutral_settlement_foundation(cand_s, next_s_idx)
					spawned_settlements.append(cand_s)
					next_s_idx += 1
					side_count += 1

	# 3.08 Plenty Vault (`King of the Hill`)
	if bool(_active_map_rules.get("is_king_of_the_hill", false)):
		var pv_pos: Vector3 = gen_result.get("plenty_vault_pos", Vector3.ZERO)
		_spawn_plenty_vault(pv_pos)

	# 3.1 Relíquias sagradas nas posições oficiais do `.xs` (fallback aleatório só se o `.xs` não gerar)
	var xs_relics: Array = gen_result.get("relics", [])
	var relic_count: int = xs_relics.size() if not xs_relics.is_empty() else int(gen_result.get("preset", {}).get("relic_count", 4))
	var relics: Array[Dictionary] = OlympusRelicCatalog.get_random_relics_for_map(relic_count)
	if not xs_relics.is_empty():
		for idx in range(mini(xs_relics.size(), relics.size())):
			_spawn_relic_altar(relics[idx], xs_relics[idx])
	else:
		var relic_angles: Array[float] = [PI * 0.25, -PI * 0.75, PI * 0.75, -PI * 0.25, 0.0, PI]
		for idx in range(relics.size()):
			var r_data: Dictionary = relics[idx]
			var ang: float = relic_angles[idx % relic_angles.size()] + randf_range(-0.2, 0.2)
			var dist: float = randf_range(arena_size * 0.18, arena_size * 0.32)
			var r_pos := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
			if r_pos.distance_to(player_base_pos) > 22.0 and r_pos.distance_to(enemy_base_pos) > 22.0:
				_spawn_relic_altar(r_data, r_pos)

	# 3.2 Torres iniciais do `.xs` (4 Torres de Vigia por jogador nos mapas padrão)
	var is_nomad: bool = bool(_active_map_rules.get("is_nomad", false))
	var is_sudden_death: bool = bool(_active_map_rules.get("is_sudden_death", false))
	if is_sudden_death and is_instance_valid(_victory_rules):
		_victory_rules.mode = OlympusVictoryRules.VictoryMode.SUDDEN_DEATH
	if not is_nomad:
		for tw_info in gen_result.get("starting_towers", []):
			var tw_owner: int = int(tw_info.get("owner", 0))
			var tw_fac: String = "player" if tw_owner == 1 else ("enemy" if tw_owner >= 2 and tw_owner <= GameState.active_player_count else "")
			if tw_fac != "":
				var tw_pan: String = _skirmish_pantheon_for_slot(tw_owner, pantheon_id if tw_fac == "player" else enemy_pantheon_id)
				spawn_building("tower", tw_info["pos"], true, tw_fac, tw_pan, 1, tw_owner, _rms_owner_team(gen_result, tw_owner))
		for sb_info in gen_result.get("starting_buildings", []):
			var sb_owner: int = int(sb_info.get("owner", 0))
			var sb_fac: String = "player" if sb_owner == 1 else ("enemy" if sb_owner >= 2 and sb_owner <= GameState.active_player_count else "")
			if sb_fac != "":
				var sb_pan: String = _skirmish_pantheon_for_slot(sb_owner, pantheon_id if sb_fac == "player" else enemy_pantheon_id)
				spawn_building(String(sb_info.get("kind", "fortress")), sb_info["pos"], true, sb_fac, sb_pan, 1, sb_owner, _rms_owner_team(gen_result, sb_owner))
		if generated_from_xs and not is_nomad and GameState.active_player_count > 2:
			var player_bases: Array = gen_result.get("player_bases", [])
			var player_teams: Array = gen_result.get("player_teams", [])
			for slot_id: int in range(3, mini(GameState.active_player_count, player_bases.size()) + 1):
				var slot_pos: Vector3 = player_bases[slot_id - 1] as Vector3
				var slot_pantheon: String = _skirmish_pantheon_for_slot(slot_id, enemy_pantheon_id)
				var team_id: int = int(player_teams[slot_id - 1]) if player_teams.size() >= slot_id else slot_id
				spawn_building("town_center", slot_pos, true, "enemy", slot_pantheon, 1, slot_id, team_id)
				var slot_major_god: String = _skirmish_major_god_for_slot(slot_id)
				var slot_roster: Array = AomOfficialTables.get_starting_units(slot_pantheon, slot_major_god)
				for unit_index: int in range(slot_roster.size()):
					var unit_angle: float = -0.9 + float(unit_index) / maxf(1.0, float(slot_roster.size() - 1)) * 1.8
					var unit_offset: Vector3 = Vector3(sin(unit_angle) * 8.0, 0.0, cos(unit_angle) * 8.0)
					spawn_unit(String(slot_roster[unit_index]), slot_pos + unit_offset, "enemy", slot_pantheon, slot_id, team_id)

	# 3.25 Navios de Transporte iniciais definidos no `.xs` (ex.: Vinlandsaga)
	if not is_nomad:
		for u_info in gen_result.get("xs_starting_units", []):
			if String(u_info.get("type", "")) == "transport_ship":
				var ts_owner: int = int(u_info.get("owner", 0))
				var ts_fac: String = "player" if ts_owner == 1 else ("enemy" if ts_owner >= 2 and ts_owner <= GameState.active_player_count else "")
				if ts_fac != "":
					var ts_pan: String = _skirmish_pantheon_for_slot(ts_owner, pantheon_id if ts_fac == "player" else enemy_pantheon_id)
					var transport: UnitActor = spawn_unit("transport_ship", u_info["pos"], ts_fac, ts_pan, ts_owner, _rms_owner_team(gen_result, ts_owner))
					if transport != null:
						transport.set_meta("slot_id", ts_owner)

	# 4. === BASE DO JOGADOR (Nomad = sem TC + aldeões espalhados; padrão = TC + Roster oficial `techtree101x`) ===
	var tc: BuildingActor = null
	var starting_villagers: Array = []
	var first_scout: UnitActor = null
	if is_nomad:
		GameState.notify("Modo Nômade: encontre um Assentamento Neutro e construa seu primeiro Centro da Cidade!", true)
		var xs_u: Array = gen_result.get("xs_starting_units", [])
		for u_info in xs_u:
			var nomad_owner: int = int(u_info.get("owner", 0))
			if nomad_owner == 1:
				var uk: String = _map_xs_unit_kind(String(u_info.get("type", "")))
				var nomad_is_user: bool = nomad_owner == 1
				var owner_pantheon: String = _skirmish_pantheon_for_slot(nomad_owner, pantheon_id if nomad_is_user else enemy_pantheon_id)
				var owner_faction: String = "player" if nomad_is_user else "enemy"
				var ua: UnitActor = spawn_unit(uk, u_info["pos"], owner_faction, owner_pantheon, nomad_owner, _rms_owner_team(gen_result, nomad_owner))
				if nomad_is_user and ua != null and uk == "villager":
					starting_villagers.append(ua)
		if starting_villagers.is_empty():
			for i in range(3):
				var u_fb: UnitActor = spawn_unit("villager", player_base_pos + Vector3(float(i - 1) * 8.0, 0.0, 6.0), "player", pantheon_id)
				if u_fb != null:
					starting_villagers.append(u_fb)
	else:
		tc = spawn_building("town_center", player_base_pos, true, "player", pantheon_id, 1, 1, _rms_owner_team(gen_result, 1))
		if is_sudden_death and tc != null:
			GameState.notify("Morte Súbita: sem assentamentos, você terá 2 minutos para recuperar um.", true)
		var player_roster: Array = AomOfficialTables.get_starting_units(pantheon_id, GameState.active_major_god)
		for i in range(player_roster.size()):
			var u_kind: String = String(player_roster[i])
			var angle: float = -0.9 + (float(i) / maxf(1.0, float(player_roster.size() - 1))) * 1.8
			var offset := Vector3(sin(angle) * 8.0, 0.0, cos(angle) * 8.0)
			var u_actor: UnitActor = spawn_unit(u_kind, player_base_pos + offset, "player", pantheon_id, 1, _rms_owner_team(gen_result, 1))
			if u_actor != null:
				if u_kind == "villager":
					starting_villagers.append(u_actor)
				elif u_kind == "scout" and first_scout == null:
					first_scout = u_actor

	if not starting_villagers.is_empty() and not is_nomad:
		call_deferred("_start_villager_demo_action", starting_villagers[0])
	if first_scout != null:
		first_scout.set_auto_scout(true)

	# 5. === CIDADELA INIMIGA (Nomad = sem TC + aldeões espalhados; padrão = TC + Roster oficial `techtree101x`) ===
	if is_nomad:
		var enemy_spawned: int = 0
		for u_info in gen_result.get("xs_starting_units", []):
			if int(u_info.get("owner", 0)) >= 2 and int(u_info.get("owner", 0)) <= GameState.active_player_count:
				var nomad_owner: int = int(u_info.get("owner", 0))
				var nomad_pantheon: String = _skirmish_pantheon_for_slot(nomad_owner, enemy_pantheon_id)
				spawn_unit(_map_xs_unit_kind(String(u_info.get("type", ""))), u_info["pos"], "enemy", nomad_pantheon, nomad_owner, _rms_owner_team(gen_result, nomad_owner))
				if nomad_owner == 2:
					enemy_spawned += 1
		if enemy_spawned == 0:
			for i in range(3):
				spawn_unit("villager", enemy_base_pos + Vector3(float(i - 1) * 8.0, 0.0, -6.0), "enemy", enemy_pantheon_id, 2, _rms_owner_team(gen_result, 2))
	else:
		var second_pantheon: String = _skirmish_pantheon_for_slot(2, enemy_pantheon_id)
		spawn_building("town_center", enemy_base_pos, true, "enemy", second_pantheon, 1, 2, _rms_owner_team(gen_result, 2))
		var enemy_roster: Array = AomOfficialTables.get_starting_units(second_pantheon)
		for i in range(enemy_roster.size()):
			var e_kind: String = String(enemy_roster[i])
			var e_angle: float = -0.9 + (float(i) / maxf(1.0, float(enemy_roster.size() - 1))) * 1.8
			var e_offset := Vector3(sin(e_angle) * 8.0, 0.0, -cos(e_angle) * 8.0)
			spawn_unit(e_kind, enemy_base_pos + e_offset, "enemy", second_pantheon, 2, _rms_owner_team(gen_result, 2))
	_spawn_additional_multiplayer_slots()

	# 6. Sincroniza Fog of War e limites da câmera com o tamanho da arena
	if _fog_system != null:
		if _fog_system.has_method("set_arena_size"):
			_fog_system.set_arena_size(arena_size)
		_fog_system.reset_fog()

	if _camera_rig != null:
		if "map_limit" in _camera_rig:
			var cam_limit: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("camera_limit", arena_size * 0.46))
			_camera_rig.map_limit = cam_limit
		if _camera_rig.has_method("focus_on"):
			var target_pos: Vector3 = tc.global_position if is_instance_valid(tc) else player_base_pos
			_camera_rig.focus_on(target_pos, true)
	if is_instance_valid(tc):
		GameState.set_selection([tc])
	_configure_skirmish_ai_slots(gen_result, generated_from_xs)


func _configure_skirmish_ai_slots(gen_result: Dictionary, generated_from_xs: bool) -> void:
	if not GameState.active_campaign_id.is_empty() or GameState.active_player_count < 2 or (MultiplayerManager != null and MultiplayerManager.is_multiplayer_active):
		return
	var teams: Array = gen_result.get("player_teams", [])
	var second_team: int = int(teams[1]) if teams.size() > 1 else 2
	var second_pantheon: String = _skirmish_pantheon_for_slot(2, GameState.enemy_pantheon)
	if _ai_controller != null and _ai_controller.has_method("configure_slot"):
		_ai_controller.call("configure_slot", 2, second_team, second_pantheon)
		_ai_controller.call("_on_match_started", GameState.active_pantheon, second_pantheon)
	if not generated_from_xs:
		return
	for slot_id: int in range(3, GameState.active_player_count + 1):
		var team_id: int = int(teams[slot_id - 1]) if teams.size() >= slot_id else slot_id
		var controller: EnemyAIController = get_node_or_null("EnemyAIControllerSlot%d" % slot_id) as EnemyAIController
		if controller == null:
			controller = EnemyAIController.new()
			controller.name = "EnemyAIControllerSlot%d" % slot_id
			controller.bind(self, _power_system)
			add_child(controller)
		var slot_pantheon: String = _skirmish_pantheon_for_slot(slot_id, GameState.enemy_pantheon)
		controller.configure_slot(slot_id, team_id, slot_pantheon)
		controller.call("_on_match_started", GameState.active_pantheon, slot_pantheon)


func _skirmish_pantheon_for_slot(slot_id: int, fallback_pantheon: String) -> String:
	if slot_id > 0 and slot_id <= GameState.skirmish_player_configs.size():
		return String(GameState.skirmish_player_configs[slot_id - 1].get("pantheon", fallback_pantheon))
	return fallback_pantheon


func _skirmish_major_god_for_slot(slot_id: int) -> String:
	if slot_id > 0 and slot_id <= GameState.skirmish_player_configs.size():
		var configured: String = String(GameState.skirmish_player_configs[slot_id - 1].get("major_god", ""))
		if not configured.is_empty():
			return configured
	return "%s_major" % _skirmish_pantheon_for_slot(slot_id, GameState.enemy_pantheon)


func _spawn_additional_multiplayer_slots() -> void:
	if MultiplayerManager == null or not MultiplayerManager.is_multiplayer_active:
		return
	if not MultiplayerManager.has_method("get_match_roster"):
		return
	var roster: Array[Dictionary] = MultiplayerManager.get_match_roster()
	var local_id: int = multiplayer.get_unique_id()
	var first_opponent_slot: int = -1
	for info in roster:
		if int(info.get("peer_id", -1)) != local_id:
			first_opponent_slot = int(info.get("slot_id", -1))
			break
	if first_opponent_slot < 0:
		return
	var extra_index: int = 0
	for info in roster:
		var slot_id: int = int(info.get("slot_id", -1))
		if int(info.get("peer_id", -1)) == local_id or slot_id == first_opponent_slot:
			continue
		var angle: float = (TAU * float(extra_index) / maxf(1.0, float(roster.size() - 2))) + 0.35
		var radius: float = arena_size * 0.30
		var slot_pos := Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		var slot_pantheon: String = String(info.get("pantheon", "greek"))
		var slot_tc: BuildingActor = spawn_building("town_center", slot_pos, true, "enemy", slot_pantheon, 1)
		if slot_tc != null:
			slot_tc.set_meta("slot_id", slot_id)
			slot_tc.set_meta("team_id", int(info.get("team_id", 2)))
		var slot_roster: Array = AomOfficialTables.get_starting_units(slot_pantheon)
		for unit_index in range(slot_roster.size()):
			var unit_angle: float = -0.9 + (float(unit_index) / maxf(1.0, float(slot_roster.size() - 1))) * 1.8
			var unit_offset := Vector3(sin(unit_angle) * 8.0, 0.0, cos(unit_angle) * 8.0)
			var spawned: UnitActor = spawn_unit(String(slot_roster[unit_index]), slot_pos + unit_offset, "enemy", slot_pantheon)
			if spawned != null:
				spawned.set_meta("slot_id", slot_id)
				spawned.set_meta("team_id", int(info.get("team_id", 2)))
		extra_index += 1


func _spawn_extra_local_players(raw_bases: Variant, pantheon_id: String) -> void:
	var bases: Array = raw_bases if raw_bases is Array else []
	var count: int = mini(GameState.active_player_count, 12)
	for slot_id: int in range(3, count + 1):
		var pos: Vector3
		if bases.size() >= slot_id:
			pos = bases[slot_id - 1] as Vector3
		else:
			var angle: float = -PI * 0.75 + TAU * float(slot_id - 1) / float(count)
			var radius: float = arena_size * 0.36
			var x: float = cos(angle) * radius
			var z: float = sin(angle) * radius
			pos = Vector3(x, AomTerrainRuntime.get_height(x, z), z)
		var slot_pantheon: String = _skirmish_pantheon_for_slot(slot_id, GameState.enemy_pantheon)
		var town_center: BuildingActor = spawn_building("town_center", pos, true, "enemy", slot_pantheon, 1)
		if town_center != null:
			town_center.set_meta("slot_id", slot_id)
			town_center.set_meta("team_id", slot_id)
		var roster: Array = AomOfficialTables.get_starting_units(slot_pantheon)
		for unit_index: int in range(roster.size()):
			var offset_angle: float = -0.9 + float(unit_index) / maxf(1.0, float(roster.size() - 1)) * 1.8
			var offset: Vector3 = Vector3(sin(offset_angle) * 8.0, 0.0, cos(offset_angle) * 8.0)
			var unit: UnitActor = spawn_unit(String(roster[unit_index]), pos + offset, "enemy", slot_pantheon)
			if unit != null:
				unit.set_meta("slot_id", slot_id)
				unit.set_meta("team_id", slot_id)


## ============================================================================
# Handlers dos sinais do BattleScreen / Painel H (HUD da Partida)
## ============================================================================

func _on_hud_build_requested(building_kind: String) -> void:
	GameState.enter_build_mode(building_kind)


func _on_hud_power_requested(power_id: String) -> void:
	if _power_system != null and _power_system.has_method("request_power"):
		_power_system.request_power(power_id)


func _on_hud_formation_requested(formation_id: String) -> void:
	GameState.set_formation(formation_id)


func _on_hud_stance_requested(stance_id: String) -> void:
	GameState.set_stance(stance_id)


func _on_hud_unit_command(command: String, target_object: Object) -> void:
	if target_object is UnitActor:
		match command:
			"move":
				# Posição alvo viria do clique no mapa; aqui usamos a posição atual como fallback
				# O clique no mapa deve ser tratado pelo SelectionController
				pass
			"attack":
				if target_object.has_method("command_attack"):
					target_object.command_attack(target_object)
			"stop":
				if target_object.has_method("command_stop"):
					target_object.command_stop()


func spawn_building(
	kind: String,
	world_pos: Vector3,
	starts_complete: bool = false,
	p_faction: String = "player",
	p_pantheon: String = "",
	p_age: int = -1,
	p_slot_id: int = -1,
	p_team_id: int = -1
) -> BuildingActor:
	if GameState.is_nomad_attack_building_blocked(kind):
		return null
	var pid: String = GameState.active_pantheon if p_pantheon.is_empty() else p_pantheon
	var age: int = (GameState.current_age if p_faction == "player" else GameState.enemy_age) if p_age < 1 else p_age
	var b := BuildingActor.new()
	if MultiplayerManager != null:
		b.net_id = MultiplayerManager.allocate_net_id()
	b.setup(pid, kind, age, starts_complete, p_faction)
	var building_team: int = p_team_id if p_team_id > 0 else (GameState.local_team_id if p_faction == "player" else 2)
	var owner_slot: int = p_slot_id if p_slot_id > 0 else (1 if p_faction == "player" else 2)
	if MultiplayerManager != null and MultiplayerManager.has_method("get_match_roster"):
		var roster: Array[Dictionary] = MultiplayerManager.get_match_roster()
		for slot_info in roster:
			if (p_faction == "player" and int(slot_info.get("peer_id", -1)) == multiplayer.get_unique_id()) or (p_faction == "enemy" and int(slot_info.get("peer_id", -1)) != multiplayer.get_unique_id()):
				owner_slot = int(slot_info.get("slot_id", owner_slot))
				building_team = int(slot_info.get("team_id", building_team))
				break
	b.set_meta("team_id", building_team)
	b.set_meta("slot_id", owner_slot)
	_apply_slot_color(b, owner_slot)
	if kind == "town_center":
		var claimed_settlement: Node3D = null
		if not starts_complete:
			for s in get_tree().get_nodes_in_group("neutral_settlements"):
				if s is Node3D and is_instance_valid(s) and (s as Node3D).global_position.distance_to(world_pos) < 10.0:
					world_pos = (s as Node3D).global_position
					claimed_settlement = s as Node3D
					claimed_settlement.visible = false
					claimed_settlement.remove_from_group("neutral_settlements")
					break
		if claimed_settlement == null:
			var victory_site := Node3D.new()
			victory_site.name = "VictorySettlementSite"
			victory_site.position = world_pos
			victory_site.add_to_group("victory_settlement_sites")
			_entities_root.add_child(victory_site)
			claimed_settlement = victory_site
		claimed_settlement.set_meta("occupying_center", b)
		b.building_destroyed.connect(func(_destroyed: Node) -> void:
			if claimed_settlement != null and is_instance_valid(claimed_settlement):
				claimed_settlement.set_meta("occupying_center", null)
				claimed_settlement.visible = true
				if not claimed_settlement.is_in_group("neutral_settlements"):
					claimed_settlement.add_to_group("neutral_settlements")
		)
	if kind == "dock":
		b.position = Vector3(world_pos.x, AomOfficialTables.get_active_sea_level() + 0.15, world_pos.z)
		var w_dir: Vector3 = _find_water_spawn_near(world_pos, world_pos) - world_pos
		w_dir.y = 0.0
		if w_dir.length_squared() > 0.25:
			b.rotation.y = atan2(w_dir.x, w_dir.z)
	else:
		b.position = Vector3(world_pos.x, AomTerrainRuntime.get_height(world_pos.x, world_pos.z), world_pos.z)
	b.training_completed.connect(_on_building_training_completed)
	b.projectile_requested.connect(_on_projectile_requested.bind(b))
	b.building_destroyed.connect(_on_building_destroyed)
	if kind == "divine_altar":
		b.construction_finished.connect(_on_divine_altar_finished)
	elif kind == "wonder":
		b.construction_finished.connect(_on_wonder_finished)
	elif kind == "titan_gate":
		b.construction_finished.connect(_on_titan_gate_finished)
	_entities_root.add_child(b)
	GameState.record_game_event("building_spawned", {
		"kind": kind,
		"faction": p_faction,
		"pantheon": pid,
		"position": [b.global_position.x, b.global_position.y, b.global_position.z],
		"completed": starts_complete,
	})
	return b


func spawn_unit(
	unit_kind: String,
	world_pos: Vector3,
	p_faction: String = "player",
	p_pantheon: String = "",
	p_slot_id: int = -1,
	p_team_id: int = -1
) -> UnitActor:
	var pid: String = GameState.active_pantheon if p_pantheon.is_empty() else p_pantheon
	var u := UnitActor.new()
	if MultiplayerManager != null:
		u.net_id = MultiplayerManager.allocate_net_id()
	u.setup(pid, unit_kind, p_faction)
	var unit_team: int = p_team_id if p_team_id > 0 else (GameState.local_team_id if p_faction == "player" else 2)
	var owner_slot: int = p_slot_id if p_slot_id > 0 else (1 if p_faction == "player" else 2)
	if MultiplayerManager != null and MultiplayerManager.has_method("get_match_roster"):
		var roster: Array[Dictionary] = MultiplayerManager.get_match_roster()
		for slot_info in roster:
			if (p_faction == "player" and int(slot_info.get("peer_id", -1)) == multiplayer.get_unique_id()) or (p_faction == "enemy" and int(slot_info.get("peer_id", -1)) != multiplayer.get_unique_id()):
				owner_slot = int(slot_info.get("slot_id", owner_slot))
				unit_team = int(slot_info.get("team_id", unit_team))
				break
	u.set_meta("team_id", unit_team)
	u.set_meta("slot_id", owner_slot)
	_apply_slot_color(u, owner_slot)
	var spawn_y: float = AomOfficialTables.get_active_sea_level() if u.is_naval_unit() else AomTerrainRuntime.get_height(world_pos.x, world_pos.z)
	u.position = Vector3(world_pos.x, spawn_y, world_pos.z)
	u.projectile_requested.connect(_on_projectile_requested.bind(u))
	_entities_root.add_child(u)
	GameState.record_game_event("unit_spawned", {
		"kind": unit_kind,
		"faction": p_faction,
		"pantheon": pid,
		"position": [u.global_position.x, u.global_position.y, u.global_position.z],
	})
	return u


func _rms_owner_team(gen_result: Dictionary, owner_slot: int) -> int:
	var teams: Array = gen_result.get("player_teams", [])
	if owner_slot >= 1 and teams.size() >= owner_slot:
		return int(teams[owner_slot - 1])
	return owner_slot


func _apply_slot_color(entity: Node, slot_id: int) -> void:
	var colors: Array[Color] = [Color("#3b82f6"), Color("#ef4444"), Color("#22c55e"), Color("#eab308"), Color("#a855f7"), Color("#f97316"), Color("#06b6d4"), Color("#ec4899"), Color("#84cc16"), Color("#14b8a6"), Color("#f43f5e"), Color("#8b5cf6")]
	if slot_id < 1 or slot_id > colors.size():
		return
	if GameState.skirmish_player_configs.size() >= slot_id:
		var configured_color: int = clampi(int(GameState.skirmish_player_configs[slot_id - 1].get("color_id", slot_id - 1)), 0, colors.size() - 1)
		if entity.has_method("set_slot_color"):
			entity.set_slot_color(colors[configured_color])
		entity.set_meta("color_id", configured_color)
		return
	if entity.has_method("set_slot_color"):
		entity.set_slot_color(colors[slot_id - 1])
	if GameState.skirmish_player_configs.size() >= slot_id:
		entity.set_meta("player_name", String(GameState.skirmish_player_configs[slot_id - 1].get("name", "Player %d" % slot_id)))


func spawn_villager(world_pos: Vector3) -> UnitActor:
	return spawn_unit("villager", world_pos, "player", GameState.active_pantheon)


func focus_town_center() -> void:
	if is_instance_valid(_command_bindings):
		_command_bindings.find_town_center()
		return
	if _camera_rig == null:
		return
	for tc in get_tree().get_nodes_in_group("player_town_centers"):
		if tc is BuildingActor and not tc.is_dead():
			_camera_rig.focus_on(tc.global_position)
			GameState.set_selection([tc])
			return
	_camera_rig.focus_on(player_base_pos)


func focus_idle_villager() -> void:
	if is_instance_valid(_command_bindings):
		_command_bindings.find_idle_villager()
		return
	if _camera_rig == null:
		return
	var idles: Array = []
	for v in get_tree().get_nodes_in_group("villagers"):
		if v is UnitActor and v.faction == "player" and not v.is_dead() and v.state == UnitActor.State.IDLE:
			idles.append(v)
	if idles.is_empty():
		_last_idle_villager_idx = -1
		GameState.notify("Nenhum aldeão ocioso no momento.", false)
		return
	_last_idle_villager_idx = (_last_idle_villager_idx + 1) % idles.size()
	var chosen: UnitActor = idles[_last_idle_villager_idx]
	_camera_rig.focus_on(chosen.global_position)
	GameState.set_selection([chosen])


func _start_villager_demo_action(v: UnitActor) -> void:
	if not is_instance_valid(v) or v.is_dead():
		return
	var nearest_tree: ResourceNode = null
	var min_dist_sq: float = 999999.0
	for r in get_tree().get_nodes_in_group("resources"):
		if r is ResourceNode and r.resource_kind == "wood" and not r.is_depleted():
			var d2: float = v.global_position.distance_squared_to(r.global_position)
			if d2 < min_dist_sq:
				min_dist_sq = d2
				nearest_tree = r
	if nearest_tree != null:
		v.command_gather(nearest_tree)
	else:
		v.command_move(player_base_pos + Vector3(-6.0, 0.0, 7.0))


func select_all_military() -> void:
	var army: Array = []
	for u in get_tree().get_nodes_in_group("military"):
		if u is UnitActor and u.faction == "player" and not u.is_dead():
			army.append(u)
	if army.is_empty():
		GameState.notify("Nenhuma unidade militar treinada ainda.", true)
		return
	GameState.set_selection(army)
	if _camera_rig != null:
		_camera_rig.focus_on(army[0].global_position)
	GameState.notify("%d guerreiros selecionados." % army.size(), false)


func select_all_villagers() -> void:
	var list: Array = []
	for v in get_tree().get_nodes_in_group("villagers"):
		if v is UnitActor and v.faction == "player" and not v.is_dead():
			list.append(v)
	if list.is_empty():
		GameState.notify("Nenhum aldeão encontrado no mapa.", true)
		return
	GameState.set_selection(list)
	if _camera_rig != null:
		_camera_rig.focus_on(list[0].global_position)
	GameState.notify("%d aldeões selecionados." % list.size(), false)


func select_units_by_role(role_kind: String) -> void:
	var list: Array = []
	for u in get_tree().get_nodes_in_group("units"):
		if u is UnitActor and u.faction == "player" and not u.is_dead():
			if role_kind == "villager" and u.unit_kind == "villager":
				list.append(u)
			elif role_kind == "cavalry" and u.role == "cavalry":
				list.append(u)
			elif role_kind == "archer" and u.role == "archer":
				list.append(u)
			elif role_kind == "infantry" and u.role == "infantry":
				list.append(u)
			elif role_kind == "myth" and (u.role in ["myth", "titan"] or u.unit_kind in ["centaur", "colossus", "cyclops", "minotaur", "hydra", "manticore", "medusa", "chimera"]):
				list.append(u)
	if list.is_empty():
		var role_names := {
			"villager": "aldeão",
			"cavalry": "cavalaria",
			"archer": "arqueiro",
			"infantry": "infantaria",
			"myth": "unidade mítica"
		}
		GameState.notify("Nenhum(a) %s disponível no momento." % role_names.get(role_kind, role_kind), true)
		return
	GameState.set_selection(list)
	if _camera_rig != null:
		_camera_rig.focus_on(list[0].global_position)
	GameState.notify("%d unidades selecionadas." % list.size(), false)


func _auto_assign_idle_villagers() -> void:
	if GameState.villager_priority_preset == "off":
		return
	var idles: Array = []
	var counts := {"food": 0, "wood": 0, "gold": 0}
	for v in get_tree().get_nodes_in_group("villagers"):
		if v is UnitActor and v.faction == "player" and not v.is_dead():
			if v.state == UnitActor.State.IDLE:
				idles.append(v)
			elif v.state == UnitActor.State.GATHERING or v.state == UnitActor.State.RETURNING:
				if v.carried_kind in counts:
					counts[v.carried_kind] += 1
				elif is_instance_valid(v.target_resource) and v.target_resource.resource_kind in counts:
					counts[v.target_resource.resource_kind] += 1

	if idles.is_empty():
		return

	for v in idles:
		var target_kind: String = GameState.get_target_resource_for_automation(counts)
		var nearest_res: ResourceNode = _find_nearest_resource_of_kind(v.global_position, target_kind)
		if nearest_res != null:
			v.command_gather(nearest_res)
			counts[target_kind] += 1


func _auto_assign_single_villager(v: UnitActor) -> void:
	if not is_instance_valid(v) or v.is_dead() or GameState.villager_priority_preset == "off":
		return
	var counts := {"food": 0, "wood": 0, "gold": 0}
	for node in get_tree().get_nodes_in_group("villagers"):
		if node is UnitActor and node.faction == "player" and not node.is_dead():
			if node.carried_kind in counts:
				counts[node.carried_kind] += 1
			elif is_instance_valid(node.target_resource) and node.target_resource.resource_kind in counts:
				counts[node.target_resource.resource_kind] += 1
	var target_kind: String = GameState.get_target_resource_for_automation(counts)
	var nearest_res: ResourceNode = _find_nearest_resource_of_kind(v.global_position, target_kind)
	if nearest_res != null:
		v.command_gather(nearest_res)


func _find_nearest_resource_of_kind(pos: Vector3, kind: String) -> ResourceNode:
	var best: ResourceNode = null
	var best_dist_sq: float = 999999.0
	for r in get_tree().get_nodes_in_group("resources"):
		if r is ResourceNode and not (r as ResourceNode).is_depleted() and (r as ResourceNode).resource_kind == kind:
			var res_node := r as ResourceNode
			var d2: float = pos.distance_squared_to(res_node.global_position)
			if d2 < best_dist_sq:
				best_dist_sq = d2
				best = res_node
	if best == null:
		for r in get_tree().get_nodes_in_group("resources"):
			if r is ResourceNode and not (r as ResourceNode).is_depleted():
				var res_node := r as ResourceNode
				var d2: float = pos.distance_squared_to(res_node.global_position)
				if d2 < best_dist_sq:
					best_dist_sq = d2
					best = res_node
	return best


func _on_building_training_completed(building: BuildingActor, unit_kind: String, spawn_pos: Vector3) -> void:
	var final_pos: Vector3 = spawn_pos
	if unit_kind in ["fishing_ship", "transport_ship", "trireme"]:
		final_pos = _find_water_spawn_near(building.global_position, spawn_pos)
	var u: UnitActor = spawn_unit(unit_kind, final_pos, building.faction, building.pantheon_id, building.slot_id, building.team_id)
	if u != null:
		var inherited_slot: int = int(building.get_meta("slot_id", 1 if building.faction == "player" else 2))
		var inherited_team: int = int(building.get_meta("team_id", GameState.local_team_id if building.faction == "player" else 2))
		u.set_meta("slot_id", inherited_slot)
		u.set_meta("team_id", inherited_team)
		_apply_slot_color(u, inherited_slot)
	if u != null and building.has_rally_point:
		u.command_move(building.rally_point)
	if building.faction == "player":
		var u_name: String = PantheonCatalog.get_unit_spec(building.pantheon_id, unit_kind)["display_name"]
		GameState.notify("%s pronto para combate!" % u_name, false)
		if unit_kind == "villager" and not building.has_rally_point and GameState.villager_priority_preset != "off":
			_auto_assign_single_villager(u)
		elif unit_kind == "fishing_ship" and not building.has_rally_point and u != null:
			var best_fish: ResourceNode = null
			var best_d: float = 1e9
			for r in get_tree().get_nodes_in_group("resources"):
				if r is ResourceNode and not (r as ResourceNode).is_depleted() and (r as ResourceNode).variant in ["fish", "whale"]:
					var d: float = (r as ResourceNode).global_position.distance_to(u.global_position)
					if d < best_d:
						best_d = d
						best_fish = r as ResourceNode
			if best_fish != null:
				u.command_gather(best_fish)


func _find_water_spawn_near(origin: Vector3, fallback: Vector3) -> Vector3:
	for r_i in range(4, 28, 3):
		var r: float = float(r_i)
		for a_i in range(12):
			var ang: float = float(a_i) * (TAU / 12.0)
			var p := origin + Vector3(cos(ang) * r, 0.0, sin(ang) * r)
			if RmsBridge.is_water_at(p.x, p.z):
				return Vector3(p.x, AomOfficialTables.get_active_sea_level(), p.z)
	return Vector3(fallback.x, AomOfficialTables.get_active_sea_level(), fallback.z)


func _on_divine_altar_finished(building: BuildingActor) -> void:
	if building.building_kind != "divine_altar":
		return
	if building.faction == "player":
		GameState.record_divine_altar_built()
		GameState.notify("Altar Divino construido! Invocacoes de deuses disponiveis na Era dos Deuses.", false)


func _on_wonder_finished(building: BuildingActor) -> void:
	if building.building_kind != "wonder":
		return
	GameState.activate_wonder_age(building.faction)
	if is_instance_valid(_victory_rules):
		_victory_rules.register_wonder_built(building.faction, building.team_id)


func _on_titan_gate_finished(building: BuildingActor) -> void:
	if building.building_kind != "titan_gate":
		return
	spawn_titan(building.faction, building.pantheon_id, building.global_position)


func spawn_titan(p_faction: String, p_pantheon: String, spawn_pos: Vector3) -> UnitActor:
	var titan_unit: UnitActor = spawn_unit("titan", spawn_pos, p_faction, p_pantheon)
	var titan_name: String = PantheonCatalog.get_unit_spec(p_pantheon, "titan")["display_name"]
	GameState.record_titan_summoned(p_faction, p_pantheon, titan_name)
	if _power_system != null:
		_power_system._spawn_sky_beam(spawn_pos, 4.0, Color("#f59e0b"))
		_power_system._spawn_ring_burst(spawn_pos, 12.0, Color("#ef4444"))
	return titan_unit


## Spawn o deus invocado no mundo do jogador.
func _on_divine_summoned(god_kind: String, tier: String) -> void:
	var spawn_pos: Vector3 = player_base_pos + Vector3(8.0, 0.0, 0.0)
	var u: UnitActor = spawn_unit(god_kind, spawn_pos, "player", GameState.active_pantheon)
	GameState.notify("Deus %s invocado no campo de batalha!" % _divine_display_name(god_kind), false)


func _divine_display_name(god_kind: String) -> String:
	var base: String = god_kind.replace("_major", "").replace("_minor", "")
	var parts: PackedStringArray = base.split("_")
	var result: String = ""
	for p in parts:
		if p != "":
			result += p.substr(0, 1).to_upper() + p.substr(1) + " "
	return result.strip_edges()


func _on_projectile_requested(
	start_pos: Vector3,
	target: Node3D,
	damage: float,
	p_faction: String,
	p_pantheon: String,
	kind: String,
	source: Node3D
) -> void:
	var proj := ProjectileActor.new()
	var attacker_team_id: int = int(source.get_meta("team_id", -1))
	proj.launch(start_pos, target, damage, p_faction, p_pantheon, kind, attacker_team_id)
	_projectiles_root.add_child(proj)


func _on_building_destroyed(building: BuildingActor) -> void:
	if is_instance_valid(_victory_rules):
		_victory_rules.register_building_destroyed(building)

	if building.building_kind == "divine_altar":
		if building.faction == "player":
			GameState.record_divine_altar_destroyed()
			GameState.notify("Altar Divino destruido! Nao eh possivel invocar deuses ate reconstruir.", true)
		return
	if building.building_kind == "wonder":
		GameState.record_wonder_destroyed(building.faction)
		return
	if building.building_kind != "town_center":
		return
	if _is_arena_mode:
		return
	if not is_instance_valid(_victory_rules):
		if building.faction == "enemy":
			var remaining_enemy: int = 0
			for tc in get_tree().get_nodes_in_group("enemy_town_centers"):
				if tc != building and is_instance_valid(tc):
					remaining_enemy += 1
			if remaining_enemy == 0:
				GameState.finish_match("victory")
		else:
			var remaining_player: int = 0
			for tc in get_tree().get_nodes_in_group("player_town_centers"):
				if tc != building and is_instance_valid(tc):
					remaining_player += 1
			if remaining_player == 0:
				GameState.finish_match("defeat")


func get_victory_rules() -> OlympusVictoryRules:
	return _victory_rules


func get_trigger_engine() -> OlympusTriggerEngine:
	return _trigger_engine


func _deferred_setup_scenario(scenario_data: Dictionary) -> void:
	OlympusScenarioSpawner.setup_scenario_in_world(self, scenario_data)


func get_startup_config() -> OlympusStartupConfig:
	return _startup_config


func get_command_bindings() -> OlympusCommandBindings:
	return _command_bindings


func spawn_resource_node(kind: String, pos: Vector3, amount: float) -> ResourceNode:
	return _spawn_resource(kind, pos, amount)


func _spawn_predator(species: String, pos: Vector3) -> void:
	var pr: Node3D = preload("res://scripts/entities/wild_predator.gd").new()
	pr.setup(species)
	pr.position = Vector3(pos.x, AomTerrainRuntime.get_height(pos.x, pos.z), pos.z)
	_entities_root.add_child(pr)


func _spawn_resource(kind: String, pos: Vector3, amount: float, variant: String = "") -> ResourceNode:
	var res := ResourceNode.new()
	res.setup(kind, amount, variant)
	res.position = Vector3(pos.x, AomOfficialTables.get_active_sea_level() if variant in ["fish", "whale"] else AomTerrainRuntime.get_height(pos.x, pos.z), pos.z)
	_entities_root.add_child(res)
	return res


func _load_official_tutorial_data() -> void:
	var raw: Variant = Engine.get_meta("aom_tutorial_scenario", {})
	if not raw is Dictionary or (raw as Dictionary).is_empty():
		return
	var data: Dictionary = raw as Dictionary
	var terrain: Dictionary = data.get("terrain", {})
	Engine.set_meta("aom_tutorial_object_count", int(data.get("object_count", 0)))
	Engine.set_meta("aom_tutorial_terrain", terrain)
	Engine.set_meta("aom_tutorial_camera_cuts", data.get("camera_cuts", []))
	var elevations: Array = terrain.get("elevations", [])
	var width: int = int(terrain.get("width", 0))
	var height: int = int(terrain.get("height", 0))
	if width > 0 and height > 0 and elevations.size() == (width + 1) * (height + 1):
		var heights := PackedFloat32Array()
		heights.resize(elevations.size())
		for i: int in range(elevations.size()):
			heights[i] = float(elevations[i]) * float(terrain.get("height_scale", 1.0))
		var step: float = float(terrain.get("cell_size", 2.0))
		AomTerrainRuntime.set_heightmap(width, float(width) * step * 0.5, step, heights)
		_build_official_tutorial_terrain_mesh(terrain, heights, width, height, step)
	# O mapa oficial permanece a fonte de verdade; a camada de jogo usa os dados
	# decodificados para objetivos e futuras entidades sem tentar importar o .scn como recurso Godot.
	print("[AoM Tutorial] Cenário oficial decodificado: %s (%d objetos)" % [String(data.get("source", "")), int(data.get("object_count", 0))])


func _build_official_tutorial_terrain_mesh(_terrain: Dictionary, heights: PackedFloat32Array, width: int, height: int, step: float) -> void:
	if _terrain_holder == null or width <= 0 or height <= 0:
		return
	for ch in _terrain_holder.get_children():
		ch.queue_free()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stride: int = width + 1
	var half_x: float = float(width) * step * 0.5
	var half_z: float = float(height) * step * 0.5
	for z: int in range(height):
		for x: int in range(width):
			var i00: int = z * stride + x
			var i10: int = i00 + 1
			var i01: int = i00 + stride
			var i11: int = i01 + 1
			var p00 := Vector3(float(x) * step - half_x, heights[i00], float(z) * step - half_z)
			var p10 := Vector3(float(x + 1) * step - half_x, heights[i10], float(z) * step - half_z)
			var p01 := Vector3(float(x) * step - half_x, heights[i01], float(z + 1) * step - half_z)
			var p11 := Vector3(float(x + 1) * step - half_x, heights[i11], float(z + 1) * step - half_z)
			var uv00 := Vector2(float(x) * step * 0.125, float(z) * step * 0.125)
			var uv10 := Vector2(float(x + 1) * step * 0.125, float(z) * step * 0.125)
			var uv01 := Vector2(float(x) * step * 0.125, float(z + 1) * step * 0.125)
			var uv11 := Vector2(float(x + 1) * step * 0.125, float(z + 1) * step * 0.125)
			st.set_uv(uv00); st.add_vertex(p00)
			st.set_uv(uv10); st.add_vertex(p10)
			st.set_uv(uv11); st.add_vertex(p11)
			st.set_uv(uv00); st.add_vertex(p00)
			st.set_uv(uv11); st.add_vertex(p11)
			st.set_uv(uv01); st.add_vertex(p01)
	st.generate_normals()
	var mat: Material = AomTerrainLibrary.make_splat_material(GameState.active_biome, GameState.map_seed)
	if mat == null:
		var fallback := StandardMaterial3D.new()
		fallback.cull_mode = BaseMaterial3D.CULL_DISABLED
		fallback.roughness = 0.92
		mat = fallback
	var mi := MeshInstance3D.new()
	mi.name = "OfficialTutorialTerrain"
	mi.mesh = st.commit()
	mi.material_override = mat
	_terrain_holder.add_child(mi)

	# Plano de agua/borda para evitar o vazio branco alem da malha oficial do .aomscn
	var water_mesh := PlaneMesh.new()
	water_mesh.size = Vector2(float(width) * step * 2.4, float(height) * step * 2.4)
	var water_mat := StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.14, 0.28, 0.40, 0.92)
	water_mat.roughness = 0.22
	water_mat.metallic = 0.08
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var water_mi := MeshInstance3D.new()
	water_mi.name = "OfficialTutorialWater"
	water_mi.mesh = water_mesh
	water_mi.material_override = water_mat
	water_mi.position = Vector3(0.0, -0.35, 0.0)
	_terrain_holder.add_child(water_mi)


func _spawn_official_tutorial_objects() -> void:
	var raw: Variant = Engine.get_meta("aom_tutorial_scenario", {})
	if not raw is Dictionary:
		return
	var data: Dictionary = raw as Dictionary
	var terrain: Dictionary = data.get("terrain", {})
	var width: int = int(terrain.get("width", 0))
	var height: int = int(terrain.get("height", 0))
	var step: float = float(terrain.get("cell_size", 2.0))
	var half_x: float = float(width) * step * 0.5
	var half_z: float = float(height) * step * 0.5
	var objects: Array = data.get("objects", [])
	var spawned_count: int = 0
	for item: Variant in objects:
		if not item is Dictionary:
			continue
		var obj: Dictionary = item
		var kind: String = _tutorial_object_kind(String(obj.get("type", "")))
		if kind.is_empty():
			continue
		var p: Array = obj.get("position", [])
		if p.size() < 3:
			continue
		var wx: float = float(p[0]) - half_x
		var wz: float = float(p[2]) - half_z
		var wy: float = AomTerrainRuntime.get_height(wx, wz)
		var pos := Vector3(wx, wy, wz)
		var owner: int = int(obj.get("player", 0))
		var faction: String = "player" if owner <= 1 else "enemy"
		var pantheon: String = GameState.active_pantheon if owner <= 1 else GameState.enemy_pantheon
		if kind == "building":
			spawn_building("town_center" if owner <= 1 else "house", pos, true, faction, pantheon, 1)
			spawned_count += 1
		elif kind == "resource_wood" or kind == "resource_food" or kind == "resource_gold":
			var rk: String = kind.replace("resource_", "")
			_spawn_resource(rk, pos, 300.0, "")
			spawned_count += 1
		else:
			spawn_unit(kind, pos, faction, pantheon, owner, 1)
			spawned_count += 1
	print("[AoM Tutorial] %d/%d objetos instanciados do cenario oficial." % [spawned_count, objects.size()])


func _tutorial_object_kind(raw_type: String) -> String:
	var value: String = raw_type.to_lower()
	if value.contains("villager") or value.contains("citizen"):
		return "villager"
	if value.contains("arkantos") or value.contains("hoplite") or value.contains("infantry") or value.contains("cyclops") or value.contains("pirate") or value.contains("hero"):
		return "hoplite"
	if value.contains("archer") or value.contains("toxotes"):
		return "archer"
	if value.contains("house") or value.contains("towncenter") or value.contains("town center") or value.contains("temple") or value.contains("barracks") or value.contains("settlement") or value.contains("dock") or value.contains("tower"):
		return "building"
	if value.contains("pine") or value.contains("tree") or value.contains("oak") or value.contains("palm") or value.contains("cypress"):
		return "resource_wood"
	if value.contains("berry") or value.contains("bush") or value.contains("boar") or value.contains("deer") or value.contains("goat"):
		return "resource_food"
	if value.contains("gold") or value.contains("mine"):
		return "resource_gold"
	return ""


func _resolve_xs_map_path(preset_id: String) -> String:
	return AomRandomMapCatalog.get_xs_path(preset_id)


func _map_xs_unit_kind(xs_type: String) -> String:
	var t: String = xs_type.to_lower()
	if t.contains("transport"): return "transport_ship"
	if t.contains("priest"): return "priest"
	if t.contains("ulfsark"): return "infantry"
	if t.contains("ox cart"): return "ox_cart"
	if t.contains("scout") or t.contains("oracle"): return "scout"
	return "villager"


func _spawn_neutral_settlement_foundation(pos: Vector3, idx: int) -> void:
	var spos := Vector3(pos.x, AomTerrainRuntime.get_height(pos.x, pos.z), pos.z)
	var holder := Node3D.new()
	holder.name = "NeutralSettlement_%d" % idx
	holder.position = spos
	holder.add_to_group("neutral_settlements")
	holder.add_to_group("victory_settlement_sites")
	_entities_root.add_child(holder)

	var inst: Node3D = ModelLibrary.create_neutral_settlement_visual()
	holder.add_child(inst)
	var body := StaticBody3D.new()
	body.name = "SettlementTouchTarget"
	body.collision_layer = 2
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(10.5, 2.0, 10.5)
	shape.shape = box
	shape.position.y = 0.5
	body.add_child(shape)
	holder.add_child(body)


func _spawn_plenty_vault(pos: Vector3) -> void:
	var v_pos := Vector3(pos.x, AomTerrainRuntime.get_height(pos.x, pos.z), pos.z)
	var root := Node3D.new()
	root.name = "PlentyVaultKOTH"
	root.position = v_pos
	root.add_to_group("plenty_vault")
	var base := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 2.6
	cyl.bottom_radius = 3.2
	cyl.height = 3.6
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#f59e0b")
	mat.emission_enabled = true
	mat.emission = Color("#fbbf24")
	mat.emission_energy_multiplier = 1.4
	cyl.material = mat
	base.mesh = cyl
	base.position = Vector3(0.0, 1.8, 0.0)
	root.add_child(base)
	var lbl := Label3D.new()
	lbl.name = "VaultLabel"
	lbl.text = "🏛️ Cofre da Abundância (Rei da Colina)"
	lbl.font_size = 22
	lbl.outline_size = 4
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0.0, 4.4, 0.0)
	root.add_child(lbl)
	_entities_root.add_child(root)
	_koth_vault_node = root


func _process_koth_vault(delta: float) -> void:
	var p_cnt: int = 0
	var e_cnt: int = 0
	var vp: Vector3 = _koth_vault_node.global_position
	for u in get_tree().get_nodes_in_group("faction_player"):
		if u is UnitActor and (u as UnitActor).current_hp > 0 and (u as Node3D).global_position.distance_to(vp) <= 14.0:
			p_cnt += 1
	for u in get_tree().get_nodes_in_group("faction_enemy"):
		if u is UnitActor and (u as UnitActor).current_hp > 0 and (u as Node3D).global_position.distance_to(vp) <= 14.0:
			e_cnt += 1
	var new_owner: String = _koth_owner
	if p_cnt > 0 and e_cnt == 0:
		new_owner = "player"
	elif e_cnt > 0 and p_cnt == 0:
		new_owner = "enemy"
	if new_owner != _koth_owner:
		_koth_owner = new_owner
		_koth_timer = 480.0
		_koth_warned_120 = false
		_koth_warned_30 = false
		if _koth_owner == "player":
			GameState.notify("Você capturou o Cofre da Abundância! Segure por 8:00 para vencer!", false)
		elif _koth_owner == "enemy":
			GameState.notify("⚠️ O inimigo capturou o Cofre da Abundância! Contagem iniciada (8:00)!", true)
	if _koth_owner != "":
		_koth_timer = maxf(0.0, _koth_timer - delta)
		if _koth_timer <= 120.0 and not _koth_warned_120:
			_koth_warned_120 = true
			GameState.notify("Rei da Colina: %s vencerá em 2 minutos se mantiver o Cofre." % ("você" if _koth_owner == "player" else "o inimigo"), _koth_owner == "enemy")
		if _koth_timer <= 30.0 and not _koth_warned_30:
			_koth_warned_30 = true
			GameState.notify("Rei da Colina: faltam 30 segundos!", _koth_owner == "enemy")
		if _koth_owner == "player" and _koth_resources_enabled:
			GameState.add_resource("food", 3.0 * delta)
			GameState.add_resource("wood", 3.0 * delta)
			GameState.add_resource("gold", 3.0 * delta)
		var lbl := _koth_vault_node.get_node_or_null("VaultLabel") as Label3D
		if lbl != null:
			var mins: int = int(_koth_timer) / 60
			var secs: int = int(_koth_timer) % 60
			lbl.text = "🏛️ Cofre (%s) — %d:%02d" % ["Você" if _koth_owner == "player" else "Inimigo", mins, secs]
		if _koth_timer <= 0.0:
			GameState.finish_match("victory" if _koth_owner == "player" else "defeat")


func _spawn_relic_altar(relic_data: Dictionary, pos: Vector3) -> Node3D:
	var altar := Node3D.new()
	altar.name = "RelicAltar_%s" % relic_data.get("id", "relic")
	altar.position = pos

	# Pedestal cilíndrico de mármore
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.8
	cyl.bottom_radius = 1.0
	cyl.height = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#e2e8f0")
	mat.roughness = 0.35
	mat.metallic = 0.15
	var mesh_inst := MeshInstance3D.new()
	mesh_inst.mesh = cyl
	mesh_inst.material_override = mat
	mesh_inst.position = Vector3(0.0, 0.45, 0.0)
	altar.add_child(mesh_inst)

	# Foco de luz sagrada
	var light := OmniLight3D.new()
	light.light_color = Color("#fef08a")
	light.light_energy = 1.8
	light.omni_range = 6.0
	light.position = Vector3(0.0, 1.3, 0.0)
	altar.add_child(light)

	# Label 3D com o ícone e nome da relíquia
	var lbl := Label3D.new()
	lbl.text = "%s %s" % [relic_data.get("icon", "✨"), relic_data.get("name", "Relíquia")]
	lbl.font_size = 18
	lbl.outline_size = 3
	lbl.outline_modulate = Color.BLACK
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0.0, 1.5, 0.0)
	altar.add_child(lbl)

	altar.set_meta("relic_id", relic_data.get("id", ""))
	altar.set_meta("is_relic", true)
	altar.add_to_group("relic_altars")
	_entities_root.add_child(altar)
	return altar


func _setup_lighting_and_sky() -> void:
	# Reutiliza o DirectionalLight3D e o WorldEnvironment existentes em Main (evita 2 sóis estourados
	# e evita que o WorldEnvironment duplicado de BattleWorld seja ignorado pelo Godot 4!).
	var existing_sun := get_node_or_null("../DirectionalLight3D") as DirectionalLight3D
	if existing_sun != null:
		_sun_light = existing_sun
	else:
		_sun_light = DirectionalLight3D.new()
		_sun_light.name = "SunMoonLight"
		add_child(_sun_light)
	_sun_light.shadow_enabled = true
	_sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun_light.directional_shadow_max_distance = 110.0
	_sun_light.shadow_bias = 0.04
	_sun_light.shadow_normal_bias = 1.6
	_sun_light.rotation_degrees = Vector3(-52.0, 32.0, 0.0)

	_sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = _sky_mat

	var existing_env := get_node_or_null("../WorldEnvironment") as WorldEnvironment
	if existing_env != null:
		_world_env = existing_env
	else:
		_world_env = WorldEnvironment.new()
		_world_env.name = "WorldEnvironment"
		add_child(_world_env)

	var env: Environment = _world_env.environment
	if env == null:
		env = Environment.new()
		_world_env.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.66, 0.72, 1.0)
	env.ambient_light_energy = 0.88
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_density = 0.0022

	# Vincula ao OlympusAtmosphereDirector para suporte aos 11 climas épicos
	var atmos := get_node_or_null("/root/OlympusAtmosphereDirector") as OlympusAtmosphereDirector
	if atmos != null:
		atmos.bind_world_nodes(_sun_light, _world_env, _sky_mat)


func _apply_day_night_lighting(is_night: bool) -> void:
	if _sun_light == null or _world_env == null or _world_env.environment == null:
		return

	var atmos := get_node_or_null("/root/OlympusAtmosphereDirector") as OlympusAtmosphereDirector
	if atmos != null:
		var target_preset := OlympusAtmosphereDirector.AtmospherePreset.NIGHT_TACTICAL if is_night else OlympusAtmosphereDirector.AtmospherePreset.OLYMPUS_GLORY
		atmos.apply_preset(target_preset, 1.2)
		return

	var env: Environment = _world_env.environment
	var biome: Dictionary = PantheonCatalog.get_biome(GameState.active_biome)
	if is_night:
		_sun_light.light_color = Color("#9cc4ff")
		_sun_light.light_energy = 0.92
		_sun_light.rotation_degrees = Vector3(-44.0, -28.0, 0.0)
		_sky_mat.sky_top_color = biome["night_sky_top"]
		_sky_mat.sky_horizon_color = biome["night_sky_horizon"]
		_sky_mat.ground_bottom_color = Color("#101b2c")
		_sky_mat.ground_horizon_color = biome["night_sky_horizon"]
		env.ambient_light_color = Color("#5878a8")
		env.ambient_light_energy = 0.72
		env.fog_light_color = biome["night_sky_horizon"]
		env.fog_density = 0.0052
	else:
		_sun_light.light_color = biome["day_sun"]
		_sun_light.light_energy = 1.45
		_sun_light.rotation_degrees = Vector3(-52.0, 32.0, 0.0)
		_sky_mat.sky_top_color = biome["day_sky_top"]
		_sky_mat.sky_horizon_color = biome["day_sky_horizon"]
		_sky_mat.ground_bottom_color = biome["ground_color"]
		_sky_mat.ground_horizon_color = biome["day_sky_horizon"]
		env.ambient_light_color = Color("#8fb4d8")
		env.ambient_light_energy = 0.58
		env.fog_light_color = biome["day_fog"]
		env.fog_density = 0.0038


func _setup_navigation_mesh() -> void:
	if _nav_region == null:
		_nav_region = NavigationRegion3D.new()
		_nav_region.name = "NavigationRegion3D"
		add_child(_nav_region)

	var nav_mesh := NavigationMesh.new()
	var half: float = arena_size * 0.48
	nav_mesh.vertices = PackedVector3Array([
		Vector3(-half, 0.0, -half),
		Vector3(half, 0.0, -half),
		Vector3(half, 0.0, half),
		Vector3(-half, 0.0, half),
	])
	nav_mesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	_nav_region.navigation_mesh = nav_mesh


func serialize_entities() -> Dictionary:
	var b_list: Array = []
	var u_list: Array = []
	var r_list: Array = []

	if _entities_root == null:
		return {"buildings": b_list, "units": u_list, "resources": r_list}

	for child in _entities_root.get_children():
		if child is BuildingActor and not child.is_dead():
			b_list.append({
				"kind": child.building_kind,
				"pos": [child.position.x, child.position.y, child.position.z],
				"faction": child.faction,
				"slot_id": int(child.get_meta("slot_id", 1 if child.faction == "player" else 2)),
				"team_id": int(child.get_meta("team_id", GameState.local_team_id if child.faction == "player" else 2)),
				"pantheon_id": child.pantheon_id,
				"age_tier": child.age_tier,
				"is_constructed": child.is_constructed,
				"build_progress": child.build_progress,
				"current_hp": child.current_hp,
				"max_hp": child.max_hp,
				"training_queue": Array(child.training_queue)
			})
		elif child is UnitActor and not child._dead:
			u_list.append({
				"kind": child.unit_kind,
				"pos": [child.position.x, child.position.y, child.position.z],
				"faction": child.faction,
				"slot_id": int(child.get_meta("slot_id", 1 if child.faction == "player" else 2)),
				"team_id": int(child.get_meta("team_id", GameState.local_team_id if child.faction == "player" else 2)),
				"pantheon_id": child.pantheon_id,
				"current_hp": child.current_hp,
				"max_hp": child.max_hp,
				"is_promoted_hero": child.is_promoted_hero,
				"carried_kind": child.carried_kind,
				"carried_amount": child.carried_amount,
				"role": child.role
			})
		elif child is ResourceNode and child.remaining > 0.01:
			r_list.append({
				"kind": child.resource_kind,
				"pos": [child.position.x, child.position.y, child.position.z],
				"remaining": child.remaining,
				"max_amount": child.max_amount
			})

	return {
		"buildings": b_list,
		"units": u_list,
		"resources": r_list
	}


func restore_entities(data: Dictionary) -> void:
	for child in _entities_root.get_children():
		child.queue_free()
	for proj in _projectiles_root.get_children():
		proj.queue_free()

	# Salva contagem esperada de população para restaurar após instanciacao
	var target_pop_cap: int = int(GameState.population_cap)
	var target_pop_used: int = int(GameState.population_used)
	GameState.population_cap = 0
	GameState.population_used = 0

	# 1. Re-cria o terreno procedural do bioma com a semente exata salva
	arena_size = GameState.get_active_arena_size()
	var base_ratio: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("player_base_ratio", 0.32))
	player_base_pos = Vector3(-arena_size * base_ratio, 0.0, arena_size * (base_ratio * 0.90))
	enemy_base_pos = Vector3(arena_size * base_ratio, 0.0, -arena_size * (base_ratio * 0.90))
	_setup_navigation_mesh()

	var restore_xs_path: String = _resolve_xs_map_path(GameState.active_random_map_preset)
	if restore_xs_path.is_empty():
		restore_xs_path = _resolve_xs_map_path(AomRandomMapCatalog.get_default_preset_id())
	if not restore_xs_path.is_empty():
		var restored_map: Dictionary = preload("res://scripts/rms/rms_bridge.gd").build_from_xs(
			restore_xs_path,
			_terrain_holder,
			GameState.active_biome,
			GameState.active_map_size,
			GameState.map_seed,
			GameState.active_player_count,
			GameState.active_pantheon,
			GameState.enemy_pantheon
		)
		if not restored_map.is_empty():
			arena_size = float(restored_map.get("arena_size", arena_size))
			player_base_pos = restored_map.get("player_base", player_base_pos)
			enemy_base_pos = restored_map.get("enemy_base", enemy_base_pos)
			_setup_navigation_mesh()
	_apply_day_night_lighting(GameState.is_night)

	# 2. Restaura Recursos
	var res_arr: Array = data.get("resources", [])
	for r_item in res_arr:
		if not (r_item is Dictionary):
			continue
		var res_pos: Vector3 = _parse_pos_safe(r_item.get("pos"))
		var r_node: ResourceNode = _spawn_resource(String(r_item.get("kind", "wood")), res_pos, float(r_item.get("max_amount", 450.0)))
		r_node.remaining = float(r_item.get("remaining", 450.0))
		var res_ratio: float = clampf(r_node.remaining / maxf(1.0, r_node.max_amount), 0.35, 1.0)
		if r_node._visual_root != null:
			r_node._visual_root.scale = Vector3.ONE * res_ratio

	# 3. Restaura Construções
	var b_arr: Array = data.get("buildings", [])
	var first_player_tc: BuildingActor = null
	for b_item in b_arr:
		if not (b_item is Dictionary):
			continue
		var b_pos: Vector3 = _parse_pos_safe(b_item.get("pos"))
		var is_const: bool = bool(b_item.get("is_constructed", true))
		var b_actor: BuildingActor = spawn_building(
			String(b_item.get("kind", "town_center")),
			b_pos,
			is_const,
			String(b_item.get("faction", "player")),
			String(b_item.get("pantheon_id", GameState.active_pantheon)),
			int(b_item.get("age_tier", 1))
		)
		b_actor.current_hp = int(b_item.get("current_hp", b_actor.max_hp))
		b_actor.max_hp = int(b_item.get("max_hp", b_actor.max_hp))
		b_actor.build_progress = float(b_item.get("build_progress", 1.0))
		b_actor.set_meta("slot_id", int(b_item.get("slot_id", b_actor.get_meta("slot_id", 1))))
		b_actor.set_meta("team_id", int(b_item.get("team_id", b_actor.get_meta("team_id", 1))))
		_apply_slot_color(b_actor, int(b_actor.get_meta("slot_id", 1)))
		b_actor._update_hp_bar()
		b_actor._apply_construction_visual()
		if b_item.has("training_queue") and b_item["training_queue"] is Array:
			for u_train in b_item["training_queue"]:
				b_actor.training_queue.append(String(u_train))
		if b_actor.faction == "player" and b_actor.building_kind == "town_center" and first_player_tc == null:
			first_player_tc = b_actor

	# 4. Restaura Unidades
	var u_arr: Array = data.get("units", [])
	for u_item in u_arr:
		if not (u_item is Dictionary):
			continue
		var u_pos: Vector3 = _parse_pos_safe(u_item.get("pos"))
		var u_actor: UnitActor = spawn_unit(
			String(u_item.get("kind", "villager")),
			u_pos,
			String(u_item.get("faction", "player")),
			String(u_item.get("pantheon_id", GameState.active_pantheon))
		)
		u_actor.current_hp = int(u_item.get("current_hp", u_actor.max_hp))
		u_actor.max_hp = int(u_item.get("max_hp", u_actor.max_hp))
		u_actor.set_meta("slot_id", int(u_item.get("slot_id", u_actor.get_meta("slot_id", 1))))
		u_actor.set_meta("team_id", int(u_item.get("team_id", u_actor.get_meta("team_id", 1))))
		_apply_slot_color(u_actor, int(u_actor.get_meta("slot_id", 1)))
		var is_hero: bool = bool(u_item.get("is_promoted_hero", false))
		if is_hero:
			u_actor.is_promoted_hero = true
			u_actor.role = "hero"
			u_actor.display_name = "%s (Heroi)" % u_actor.display_name
			u_actor._rebuild_visual()
		u_actor.carried_kind = String(u_item.get("carried_kind", ""))
		u_actor.carried_amount = float(u_item.get("carried_amount", 0.0))
		if u_actor.carried_amount > 0.0:
			u_actor._update_carry_visual(true)
		u_actor._update_hp_bar()

	# Garante contagem exata da população conforme o save
	GameState.population_cap = target_pop_cap
	GameState.population_used = target_pop_used
	GameState.population_changed.emit(GameState.population_used, GameState.population_cap)

	if _fog_system != null:
		_fog_system.reset_fog()

	if first_player_tc != null:
		GameState.set_selection([first_player_tc])
		if _camera_rig != null:
			_camera_rig.focus_on(first_player_tc.global_position)


func _parse_pos_safe(raw_pos: Variant) -> Vector3:
	if raw_pos is Array and raw_pos.size() >= 3:
		return Vector3(float(raw_pos[0]), float(raw_pos[1]), float(raw_pos[2]))
	return Vector3.ZERO


# ==============================================================================
# Sincronizacao Multiplayer (Host-Autoritativo + Snapshots Delta + Reconexao)
# ==============================================================================

func _find_unit_by_net_id(nid: int) -> UnitActor:
	for n in get_tree().get_nodes_in_group("units"):
		if n is UnitActor and (n as UnitActor).net_id == nid:
			return n as UnitActor
	return null


func _find_entity_by_net_id(nid: int) -> Node3D:
	var u: UnitActor = _find_unit_by_net_id(nid)
	if u != null:
		return u
	for b in get_tree().get_nodes_in_group("buildings"):
		if b is BuildingActor and (b as BuildingActor).net_id == nid:
			return b as BuildingActor
	return null


func _send_mp_state_snapshot() -> void:
	var units_snap: Array = []
	for n in get_tree().get_nodes_in_group("units"):
		if n is UnitActor and is_instance_valid(n):
			var u: UnitActor = n as UnitActor
			if u.net_id > 0:
				units_snap.append([u.net_id, snappedf(u.global_position.x, 0.05), snappedf(u.global_position.z, 0.05), u.current_hp])
	var bld_snap: Array = []
	for n in get_tree().get_nodes_in_group("buildings"):
		if n is BuildingActor and is_instance_valid(n):
			var b: BuildingActor = n as BuildingActor
			if b.net_id > 0:
				bld_snap.append([b.net_id, b.current_hp, int(b.build_progress * 100.0)])
	MultiplayerManager.send_state_snapshot({"u": units_snap, "b": bld_snap, "shared": {
		"enabled": GameState.shared_resources or GameState.shared_population,
		"resources": GameState.resources.duplicate(true),
		"population_used": GameState.population_used,
		"population_cap": GameState.population_cap,
	}})


func _on_mp_state_snapshot_received(snapshot: Dictionary) -> void:
	if MultiplayerManager != null and MultiplayerManager.is_host:
		return
	var shared_state: Dictionary = snapshot.get("shared", {})
	if not shared_state.is_empty():
		if GameState.shared_resources and shared_state.get("resources", {}) is Dictionary:
			GameState.resources = shared_state["resources"].duplicate(true)
			GameState.resources_changed.emit(GameState.resources.duplicate())
		if GameState.shared_population:
			GameState.population_used = int(shared_state.get("population_used", GameState.population_used))
			GameState.population_cap = int(shared_state.get("population_cap", GameState.population_cap))
			GameState.population_changed.emit(GameState.population_used, GameState.population_cap)
	var units_snap: Array = snapshot.get("u", [])
	for item in units_snap:
		if item is Array and item.size() >= 4:
			var u: UnitActor = _find_unit_by_net_id(int(item[0]))
			if u != null:
				var target_x: float = float(item[1])
				var target_z: float = float(item[2])
				var target_pos := Vector3(target_x, AomTerrainRuntime.get_height(target_x, target_z), target_z)
				if u.global_position.distance_to(target_pos) > 0.35:
					u.global_position = u.global_position.lerp(target_pos, 0.45)
				u.current_hp = int(item[3])
				u._update_hp_bar()
	var bld_snap: Array = snapshot.get("b", [])
	for item in bld_snap:
		if item is Array and item.size() >= 3:
			var ent: Node3D = _find_entity_by_net_id(int(item[0]))
			if ent is BuildingActor:
				var b: BuildingActor = ent as BuildingActor
				b.current_hp = int(item[1])
				b.build_progress = clampf(float(item[2]) / 100.0, 0.0, 1.0)


func _on_mp_command_received(command_name: String, data: Dictionary) -> void:
	match command_name:
		"move_units":
			var pos: Vector3 = _parse_pos_safe(data.get("position", []))
			var ids: Array = data.get("unit_ids", [])
			for i in range(ids.size()):
				var u: UnitActor = _find_unit_by_net_id(int(ids[i]))
				if u != null:
					var offset := Vector3(float(i % 4 - 1) * 1.8, 0.0, float(int(i / 4)) * 1.8)
					u.command_move(pos + offset)
		"attack_target":
			var target: Node3D = _find_entity_by_net_id(int(data.get("target_id", 0)))
			if target == null:
				return
			for raw_id in data.get("unit_ids", []):
				var u: UnitActor = _find_unit_by_net_id(int(raw_id))
				if u != null:
					u.command_attack(target)
		"gather_resource":
			var rpos: Vector3 = _parse_pos_safe(data.get("pos", []))
			var nearest_res: ResourceNode = null
			var best_d: float = 8.0
			for r in get_tree().get_nodes_in_group("resources"):
				if r is ResourceNode and not (r as ResourceNode).is_depleted():
					var d: float = (r as ResourceNode).global_position.distance_to(rpos)
					if d < best_d:
						best_d = d
						nearest_res = r as ResourceNode
			if nearest_res != null:
				for raw_id in data.get("unit_ids", []):
					var u: UnitActor = _find_unit_by_net_id(int(raw_id))
					if u != null:
						u.command_gather(nearest_res)
		"build_structure":
			var bpos: Vector3 = _parse_pos_safe(data.get("pos", []))
			var kind: String = String(data.get("kind", "house"))
			var fac: String = String(data.get("faction", "player"))
			var pan: String = String(data.get("pantheon", GameState.active_pantheon))
			var b: BuildingActor = spawn_building(kind, bpos, false, fac, pan)
			var builder: UnitActor = null
			for raw_builder_id in data.get("unit_ids", []):
				builder = _find_unit_by_net_id(int(raw_builder_id))
				if builder != null:
					break
			if b != null and builder != null:
				var inherited_slot: int = int(builder.get_meta("slot_id", 1 if fac == "player" else 2))
				b.set_meta("slot_id", inherited_slot)
				b.set_meta("team_id", int(builder.get_meta("team_id", GameState.local_team_id if fac == "player" else 2)))
				_apply_slot_color(b, inherited_slot)
			for raw_id in data.get("unit_ids", []):
				var u: UnitActor = _find_unit_by_net_id(int(raw_id))
				if u != null:
					u.command_build(b)
		"spawn_unit":
			var spos: Vector3 = _parse_pos_safe(data.get("pos", []))
			var spawned_unit: UnitActor = spawn_unit(String(data.get("kind", "villager")), spos, String(data.get("faction", "player")), String(data.get("pantheon", GameState.active_pantheon)))
			if spawned_unit != null:
				spawned_unit.set_meta("slot_id", int(data.get("sender_slot_id", spawned_unit.get_meta("slot_id", 1))))
				spawned_unit.set_meta("team_id", int(data.get("sender_team_id", spawned_unit.get_meta("team_id", 1))))
				_apply_slot_color(spawned_unit, int(spawned_unit.get_meta("slot_id", 1)))
		"cast_divine_power":
			var ppos: Vector3 = _parse_pos_safe(data.get("pos", []))
			if _power_system != null and _power_system.has_method("cast_power"):
				_power_system.set_meta("caster_team_id", int(data.get("caster_team_id", GameState.local_team_id)))
				_power_system.cast_power(String(data.get("power_id", "")), ppos, String(data.get("faction", "player")))
				_power_system.remove_meta("caster_team_id")


func _on_mp_player_reconnected(peer_id: int, _info: Dictionary) -> void:
	if not GameState.match_started or not MultiplayerManager.is_host:
		return
	if SaveLoadSystem != null and SaveLoadSystem.has_method("build_snapshot_dict"):
		var snap: Dictionary = SaveLoadSystem.build_snapshot_dict(self, _camera_rig)
		MultiplayerManager.send_reconnect_snapshot(peer_id, snap)


func _on_mp_full_state_reconnect(state_data: Dictionary) -> void:
	if not state_data.is_empty():
		restore_entities(state_data)

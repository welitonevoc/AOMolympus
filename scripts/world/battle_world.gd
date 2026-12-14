class_name BattleWorld
extends Node3D
## Arena 3D principal do Age of Mythology: Olympus no Godot 4 (Fase 3).
## Integra BiomeMapGenerator (4 biomas procedurais), FogOfWarSystem, EnemyAIController,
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
var _battle_hud: Node = null  # Referência ao BattleScreen (Painel H)
var _victory_rules: OlympusVictoryRules = null
var _trigger_engine: OlympusTriggerEngine = null
var _startup_config: OlympusStartupConfig = null
var _command_bindings: OlympusCommandBindings = null
var _last_idle_villager_idx: int = -1
var _auto_economy_timer: float = 0.0
var _mp_snapshot_timer: float = 0.0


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
	GameState.lighting_changed.connect(_apply_day_night_lighting)
	GameState.divine_summoned_signal.connect(_on_divine_summoned)
	if MultiplayerManager != null:
		MultiplayerManager.rts_command_received.connect(_on_mp_command_received)
		MultiplayerManager.state_snapshot_received.connect(_on_mp_state_snapshot_received)
		MultiplayerManager.player_connected.connect(_on_mp_player_reconnected)
		MultiplayerManager.full_state_reconnect_received.connect(_on_mp_full_state_reconnect)
	_apply_day_night_lighting(GameState.is_night)

	call_deferred("_setup_match_initialization")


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
			GameState.enemy_pantheon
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
			var is_pvp: bool = MultiplayerManager.has_human_opponent()
			_ai_controller.set_process(not is_pvp)
			_ai_controller.set_physics_process(not is_pvp)

	# 1. Obtem tamanho dinamico da arena conforme o tamanho do mapa configurado
	arena_size = GameState.get_active_arena_size()
	_setup_navigation_mesh()
	var ratio: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("player_base_ratio", 0.32))
	player_base_pos = Vector3(-arena_size * ratio, 0.0, arena_size * (ratio * 0.90))
	enemy_base_pos = Vector3(arena_size * ratio, 0.0, -arena_size * (ratio * 0.90))

	# 2. Gera o mapa via Motor Nativo AoM (se suportado), senão via RMS (.xs) ou BiomeMapGenerator
	var gen_result: Dictionary = preload("res://scripts/world/native_aom_map_generator.gd").build_map(
		GameState.active_random_map_preset,
		_terrain_holder,
		GameState.active_biome,
		arena_size,
		GameState.map_seed
	)
	if not gen_result.is_empty():
		arena_size = float(gen_result.get("arena_size", arena_size))
		player_base_pos = gen_result.get("player_base", player_base_pos)
		enemy_base_pos = gen_result.get("enemy_base", enemy_base_pos)
		_setup_navigation_mesh()
	else:
		var xs_path := "res://data/rm/%s.xs" % GameState.active_random_map_preset
		if FileAccess.file_exists(xs_path):
			gen_result = preload("res://scripts/rms/rms_bridge.gd").build_from_xs(
				xs_path,
				_terrain_holder,
				GameState.active_biome,
				GameState.active_map_size,
				GameState.map_seed,
				2
			)
			if not gen_result.is_empty():
				arena_size = float(gen_result.get("arena_size", arena_size))
				player_base_pos = gen_result.get("player_base", player_base_pos)
				enemy_base_pos = gen_result.get("enemy_base", enemy_base_pos)
				_setup_navigation_mesh()
	if gen_result.is_empty():
		gen_result = BiomeMapGenerator.build_biome_environment(
			_terrain_holder,
			GameState.active_biome,
			arena_size,
			player_base_pos,
			enemy_base_pos,
			GameState.map_seed
		)
	_apply_day_night_lighting(GameState.is_night)

	# 3. Instancia recursos procedurais do plano do bioma
	var res_plan: Array = gen_result.get("resources", [])
	for item in res_plan:
		if String(item["kind"]) == "predator":
			_spawn_predator(String(item.get("variant", "wolf")), item["pos"])
			continue
		_spawn_resource(String(item["kind"]), item["pos"], float(item["amount"]), String(item.get("variant", "")))

	# 3.1 Spawna relíquias sagradas dispersas pelo mapa (OlympusRelicCatalog)
	# No AoM clássico: relíquias ficam em pontos neutros disputados equidistantes das bases
	var relics: Array[Dictionary] = OlympusRelicCatalog.get_random_relics_for_map(int(gen_result.get("preset", {}).get("relic_count", 4)))
	var relic_angles: Array[float] = [PI * 0.25, -PI * 0.75, PI * 0.75, -PI * 0.25, 0.0, PI]
	for idx in range(relics.size()):
		var r_data: Dictionary = relics[idx]
		var ang: float = relic_angles[idx % relic_angles.size()] + randf_range(-0.2, 0.2)
		var dist: float = randf_range(arena_size * 0.18, arena_size * 0.32)
		var r_pos := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
		if r_pos.distance_to(player_base_pos) > 22.0 and r_pos.distance_to(enemy_base_pos) > 22.0:
			_spawn_relic_altar(r_data, r_pos)

	# 4. === BASE DO JOGADOR (Roster inicial oficial por panteão — AomOfficialTables) ===
	var tc: BuildingActor = spawn_building("town_center", player_base_pos, true, "player", pantheon_id, 1)

	var starting_villagers: Array = []
	var player_roster: Array = AomOfficialTables.get_starting_units(pantheon_id)
	var first_scout: UnitActor = null
	for i in range(player_roster.size()):
		var u_kind: String = String(player_roster[i])
		var angle: float = -0.9 + (float(i) / maxf(1.0, float(player_roster.size() - 1))) * 1.8
		var offset := Vector3(sin(angle) * 8.0, 0.0, cos(angle) * 8.0)
		var u_actor: UnitActor = spawn_unit(u_kind, player_base_pos + offset, "player", pantheon_id)
		if u_actor != null:
			if u_kind == "villager":
				starting_villagers.append(u_actor)
			elif u_kind == "scout" and first_scout == null:
				first_scout = u_actor

	if not starting_villagers.is_empty():
		call_deferred("_start_villager_demo_action", starting_villagers[0])
	if first_scout != null:
		first_scout.set_auto_scout(true)

	# 5. === CIDADELA INIMIGA (Roster inicial oficial por panteão — AomOfficialTables) ===
	spawn_building("town_center", enemy_base_pos, true, "enemy", enemy_pantheon_id, 1)
	var enemy_roster: Array = AomOfficialTables.get_starting_units(enemy_pantheon_id)
	for i in range(enemy_roster.size()):
		var e_kind: String = String(enemy_roster[i])
		var e_angle: float = -0.9 + (float(i) / maxf(1.0, float(enemy_roster.size() - 1))) * 1.8
		var e_offset := Vector3(sin(e_angle) * 8.0, 0.0, -cos(e_angle) * 8.0)
		spawn_unit(e_kind, enemy_base_pos + e_offset, "enemy", enemy_pantheon_id)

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
	p_age: int = -1
) -> BuildingActor:
	var pid: String = GameState.active_pantheon if p_pantheon.is_empty() else p_pantheon
	var age: int = (GameState.current_age if p_faction == "player" else GameState.enemy_age) if p_age < 1 else p_age
	var b := BuildingActor.new()
	if MultiplayerManager != null:
		b.net_id = MultiplayerManager.allocate_net_id()
	b.setup(pid, kind, age, starts_complete, p_faction)
	b.position = Vector3(world_pos.x, BiomeMapGenerator.get_height(world_pos.x, world_pos.z), world_pos.z)
	b.training_completed.connect(_on_building_training_completed)
	b.projectile_requested.connect(_on_projectile_requested)
	b.building_destroyed.connect(_on_building_destroyed)
	if kind == "divine_altar":
		b.construction_finished.connect(_on_divine_altar_finished)
	elif kind == "wonder":
		b.construction_finished.connect(_on_wonder_finished)
	elif kind == "titan_gate":
		b.construction_finished.connect(_on_titan_gate_finished)
	_entities_root.add_child(b)
	return b


func spawn_unit(
	unit_kind: String,
	world_pos: Vector3,
	p_faction: String = "player",
	p_pantheon: String = ""
) -> UnitActor:
	var pid: String = GameState.active_pantheon if p_pantheon.is_empty() else p_pantheon
	var u := UnitActor.new()
	if MultiplayerManager != null:
		u.net_id = MultiplayerManager.allocate_net_id()
	u.setup(pid, unit_kind, p_faction)
	u.position = Vector3(world_pos.x, BiomeMapGenerator.get_height(world_pos.x, world_pos.z), world_pos.z)
	u.projectile_requested.connect(_on_projectile_requested)
	_entities_root.add_child(u)
	return u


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
	var u: UnitActor = spawn_unit(unit_kind, spawn_pos, building.faction, building.pantheon_id)
	if u != null and building.has_rally_point:
		u.command_move(building.rally_point)
	if building.faction == "player":
		var u_name: String = PantheonCatalog.get_unit_spec(building.pantheon_id, unit_kind)["display_name"]
		GameState.notify("%s pronto para combate!" % u_name, false)
		if unit_kind == "villager" and not building.has_rally_point and GameState.villager_priority_preset != "off":
			_auto_assign_single_villager(u)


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
		_victory_rules.register_wonder_built(building.faction)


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
	kind: String
) -> void:
	var proj := ProjectileActor.new()
	proj.launch(start_pos, target, damage, p_faction, p_pantheon, kind)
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


func get_startup_config() -> OlympusStartupConfig:
	return _startup_config


func get_command_bindings() -> OlympusCommandBindings:
	return _command_bindings


func spawn_resource_node(kind: String, pos: Vector3, amount: float) -> ResourceNode:
	return _spawn_resource(kind, pos, amount)


func _spawn_predator(species: String, pos: Vector3) -> void:
	var pr: Node3D = preload("res://scripts/entities/wild_predator.gd").new()
	pr.setup(species)
	pr.position = Vector3(pos.x, BiomeMapGenerator.get_height(pos.x, pos.z), pos.z)
	_entities_root.add_child(pr)


func _spawn_resource(kind: String, pos: Vector3, amount: float, variant: String = "") -> ResourceNode:
	var res := ResourceNode.new()
	res.setup(kind, amount, variant)
	res.position = Vector3(pos.x, BiomeMapGenerator.get_height(pos.x, pos.z), pos.z)
	_entities_root.add_child(res)
	return res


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
	_entities_root.add_child(altar)
	return altar


func _setup_lighting_and_sky() -> void:
	_sun_light = DirectionalLight3D.new()
	_sun_light.name = "SunMoonLight"
	_sun_light.shadow_enabled = true
	_sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun_light.directional_shadow_max_distance = 90.0
	_sun_light.rotation_degrees = Vector3(-52.0, 32.0, 0.0)
	add_child(_sun_light)

	_sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = _sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_density = 0.0042

	_world_env = WorldEnvironment.new()
	_world_env.name = "WorldEnvironment"
	_world_env.environment = env
	add_child(_world_env)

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

	BiomeMapGenerator.build_biome_environment(
		_terrain_holder,
		GameState.active_biome,
		arena_size,
		player_base_pos,
		enemy_base_pos,
		GameState.map_seed
	)
	_apply_day_night_lighting(GameState.is_night)

	# 2. Restaura Recursos
	var res_arr: Array = data.get("resources", [])
	for r_item in res_arr:
		if not (r_item is Dictionary):
			continue
		var res_pos := _parse_pos_safe(r_item.get("pos"))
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
		var b_pos := _parse_pos_safe(b_item.get("pos"))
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
		var u_pos := _parse_pos_safe(u_item.get("pos"))
		var u_actor: UnitActor = spawn_unit(
			String(u_item.get("kind", "villager")),
			u_pos,
			String(u_item.get("faction", "player")),
			String(u_item.get("pantheon_id", GameState.active_pantheon))
		)
		u_actor.current_hp = int(u_item.get("current_hp", u_actor.max_hp))
		u_actor.max_hp = int(u_item.get("max_hp", u_actor.max_hp))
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
	MultiplayerManager.send_state_snapshot({"u": units_snap, "b": bld_snap})


func _on_mp_state_snapshot_received(snapshot: Dictionary) -> void:
	if MultiplayerManager != null and MultiplayerManager.is_host:
		return
	var units_snap: Array = snapshot.get("u", [])
	for item in units_snap:
		if item is Array and item.size() >= 4:
			var u: UnitActor = _find_unit_by_net_id(int(item[0]))
			if u != null:
				var target_x: float = float(item[1])
				var target_z: float = float(item[2])
				var target_pos := Vector3(target_x, BiomeMapGenerator.get_height(target_x, target_z), target_z)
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
			if kind == "town_center":
				for s in get_tree().get_nodes_in_group("neutral_settlements"):
					if s is Node3D and (s as Node3D).global_position.distance_to(bpos) < 8.0:
						s.queue_free()
						break
			for raw_id in data.get("unit_ids", []):
				var u: UnitActor = _find_unit_by_net_id(int(raw_id))
				if u != null:
					u.command_build(b)
		"spawn_unit":
			var spos: Vector3 = _parse_pos_safe(data.get("pos", []))
			spawn_unit(String(data.get("kind", "villager")), spos, String(data.get("faction", "player")), String(data.get("pantheon", GameState.active_pantheon)))
		"cast_divine_power":
			var ppos: Vector3 = _parse_pos_safe(data.get("pos", []))
			if _power_system != null and _power_system.has_method("cast_power"):
				_power_system.cast_power(String(data.get("power_id", "")), ppos, String(data.get("faction", "player")))


func _on_mp_player_reconnected(peer_id: int, _info: Dictionary) -> void:
	if not GameState.match_started or not MultiplayerManager.is_host:
		return
	if SaveLoadSystem != null and SaveLoadSystem.has_method("build_snapshot_dict"):
		var snap: Dictionary = SaveLoadSystem.build_snapshot_dict(self, _camera_rig)
		MultiplayerManager.send_reconnect_snapshot(peer_id, snap)


func _on_mp_full_state_reconnect(state_data: Dictionary) -> void:
	if not state_data.is_empty():
		restore_entities(state_data)

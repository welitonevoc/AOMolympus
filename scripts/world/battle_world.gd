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


func _process(delta: float) -> void:
	if not GameState.match_started:
		return
	_auto_economy_timer += delta
	if _auto_economy_timer >= 2.5:
		_auto_economy_timer = 0.0
		_auto_assign_idle_villagers()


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

	# 1. Obtem tamanho dinamico da arena conforme o tamanho do mapa configurado
	arena_size = GameState.get_active_arena_size()
	var ratio: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("player_base_ratio", 0.32))
	player_base_pos = Vector3(-arena_size * ratio, 0.0, arena_size * (ratio * 0.90))
	enemy_base_pos = Vector3(arena_size * ratio, 0.0, -arena_size * (ratio * 0.90))

	# 2. Gera o mapa procedural com os aneis concêntricos de recursos
	var gen_result: Dictionary = BiomeMapGenerator.build_biome_environment(
		_terrain_holder,
		GameState.active_biome,
		arena_size,
		player_base_pos,
		enemy_base_pos,
		GameState.map_seed
	)
	_apply_day_night_lighting(GameState.is_night)

	# 2.1 Navmesh que acompanha o relevo real (OBRIGATORIO depois do terreno).
	# O navmesh plano anterior deixava unidades presas em Y=0 em mapas com
	# platôs/vales (ex: Cidadela do Olimpo).
	_setup_navigation_mesh_from_terrain()

	# 3. Instancia recursos procedurais do plano do bioma
	var res_plan: Array = gen_result.get("resources", [])
	for item in res_plan:
		var kind: String = String(item["kind"])
		if kind == "predator":
			_spawn_predator(String(item.get("variant", "wolf")), item["pos"])
			continue
		if kind == "statue":
			# Estátua do deus maior (Acropolis original: 20-28m da TC)
			_spawn_major_god_statue(item["pos"])
			continue
		if kind == "settlement":
			# Assentamento neutro-expandido (Acropolis original: med settlement 30-60m)
			_spawn_neutral_settlement(item["pos"])
			continue
		_spawn_resource(kind, item["pos"], float(item["amount"]), String(item.get("variant", "")))

	# 3.1 Spawna relíquias sagradas dispersas pelo mapa (OlympusRelicCatalog)
	# No AoM clássico: relíquias ficam em pontos neutros disputados equidistantes das bases.
	# Acropolis original: distancia 60-150m da TC e 70m entre relíquias.
	var relics: Array[Dictionary] = OlympusRelicCatalog.get_random_relics_for_map(int(gen_result.get("preset", {}).get("relic_count", 4)))
	var is_acropolis: bool = String(gen_result.get("preset", {}).get("topography_type", "")) == "plateau"
	var relic_angles: Array[float] = [PI * 0.25, -PI * 0.75, PI * 0.75, -PI * 0.25, 0.0, PI]
	var relic_used: Array[Vector3] = []
	for idx in range(relics.size()):
		var r_data: Dictionary = relics[idx]
		var r_pos := Vector3.ZERO
		var placed: bool = false
		for _try in range(60):
			var ang: float = relic_angles[idx % relic_angles.size()] + randf_range(-0.35, 0.35)
			var dist: float = 0.0
			if is_acropolis:
				# 60-150m da TC do jogador
				dist = randf_range(60.0, minf(150.0, arena_size * 0.46))
			else:
				dist = randf_range(arena_size * 0.18, arena_size * 0.32)
			var cand := Vector3(cos(ang) * dist, 0.0, sin(ang) * dist)
			if cand.distance_to(player_base_pos) <= 22.0 or cand.distance_to(enemy_base_pos) <= 22.0:
				continue
			# Constraint "relic vs relic" = 70m (Acropolis)
			var min_sep: float = 70.0 if is_acropolis else 24.0
			var ok: bool = true
			for u in relic_used:
				if cand.distance_to(u) < min_sep:
					ok = false
					break
			if not ok:
				continue
			r_pos = cand
			placed = true
			break
		if placed:
			relic_used.append(r_pos)
			_spawn_relic_altar(r_data, r_pos)

	# 4. === BASE DO JOGADOR (Sudoeste) ===
	var tc: BuildingActor = spawn_building("town_center", player_base_pos, true, "player", pantheon_id, 1)
	spawn_building("barracks", player_base_pos + Vector3(8.5, 0.0, 3.5), true, "player", pantheon_id, 1)

	# 4.1 Torres de rampa (Acropolis original: 6 starting towers por jogador na rampa
	# do cliff — rmCreateCliffRampConstraint + rmPlaceObjectDefInArea).
	# No Acropolis, torres defendem a rampa de acesso ao platô.
	if is_acropolis:
		_spawn_acropolis_ramp_towers(player_base_pos, "player", pantheon_id)

	var starting_villagers: Array = []
	for offset in [Vector3(-4.0, 0.0, 4.5), Vector3(0.0, 0.0, 5.5), Vector3(4.0, 0.0, 4.5), Vector3(-2.0, 0.0, 7.0)]:
		var v: UnitActor = spawn_unit("villager", player_base_pos + offset, "player", pantheon_id)
		starting_villagers.append(v)

	if not starting_villagers.is_empty():
		call_deferred("_start_villager_demo_action", starting_villagers[0])

	spawn_unit("infantry", player_base_pos + Vector3(6.0, 0.0, -4.0), "player", pantheon_id)
	spawn_unit("infantry", player_base_pos + Vector3(8.0, 0.0, -3.0), "player", pantheon_id)
	spawn_unit("archer", player_base_pos + Vector3(5.0, 0.0, -6.0), "player", pantheon_id)
	spawn_unit("cavalry", player_base_pos + Vector3(9.5, 0.0, -5.0), "player", pantheon_id)
	spawn_unit("myth", player_base_pos + Vector3(3.0, 0.0, -7.0), "player", pantheon_id)

	# 5. === CIDADELA INIMIGA (Nordeste — gerida pela IA multi-dificuldade) ===
	spawn_building("town_center", enemy_base_pos, true, "enemy", enemy_pantheon_id, 1)
	spawn_building("barracks", enemy_base_pos + Vector3(-8.0, 0.0, 4.0), true, "enemy", enemy_pantheon_id, 1)
	spawn_building("tower", enemy_base_pos + Vector3(-7.5, 0.0, -5.0), true, "enemy", enemy_pantheon_id, 1)
	if is_acropolis:
		_spawn_acropolis_ramp_towers(enemy_base_pos, "enemy", enemy_pantheon_id)

	spawn_unit("infantry", enemy_base_pos + Vector3(-5.5, 0.0, 7.0), "enemy", enemy_pantheon_id)
	spawn_unit("infantry", enemy_base_pos + Vector3(-3.0, 0.0, 8.0), "enemy", enemy_pantheon_id)
	spawn_unit("archer", enemy_base_pos + Vector3(-8.0, 0.0, 5.5), "enemy", enemy_pantheon_id)
	if GameState.ai_difficulty != "easy":
		spawn_unit("cavalry", enemy_base_pos + Vector3(-10.5, 0.0, 9.5), "enemy", enemy_pantheon_id)
	if GameState.ai_difficulty == "hard":
		spawn_unit("myth", enemy_base_pos + Vector3(-4.0, 0.0, 4.5), "enemy", enemy_pantheon_id)

	# 6. Sincroniza Fog of War e limites da câmera com o tamanho da arena
	if _fog_system != null:
		if _fog_system.has_method("set_arena_size"):
			_fog_system.set_arena_size(arena_size)
		_fog_system.reset_fog()

	if _camera_rig != null:
		if "map_limit" in _camera_rig:
			var cam_limit: float = float(PantheonCatalog.get_map_size(GameState.active_map_size).get("camera_limit", arena_size * 0.46))
			_camera_rig.map_limit = cam_limit
		var target_pos: Vector3 = tc.global_position if is_instance_valid(tc) else player_base_pos
		if _camera_rig.has_method("focus_on"):
			_camera_rig.focus_on(target_pos, true)
		# Eleva o alvo da camera ate a altura real do terreno (ex: topo do platô
		# da Cidadela do Olimpo) para que a base nao fique oculta pelo relevo.
		if _camera_rig.has_method("set_focus_height"):
			var focus_y: float = BiomeMapGenerator.get_height(target_pos.x, target_pos.z)
			_camera_rig.set_focus_height(focus_y)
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
	if building.faction == "player":
		var u_name: String = PantheonCatalog.get_unit_spec(building.pantheon_id, unit_kind)["display_name"]
		GameState.notify("%s pronto para combate!" % u_name, false)
		if unit_kind == "villager" and GameState.villager_priority_preset != "off":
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


## Torres de rampa do Acropolis (Cidadela do Olimpo).
## Original: 6 "Starting tower" por jogador posicionadas NA RAMPA do cliff
## (rmCreateCliffRampConstraint + rmSetAreaCliffEdge). Defendem o acesso ao platô.
func _spawn_acropolis_ramp_towers(base_pos: Vector3, faction: String, pantheon_id: String) -> void:
	# A rampa fica no eixo base -> centro da arena
	var to_center := Vector3(-base_pos.x, 0.0, -base_pos.z).normalized()
	if to_center.length_squared() < 0.001:
		return
	var perp := Vector3(-to_center.z, 0.0, to_center.x)
	var ramp_r: float = arena_size * 0.22
	# 6 torres distribuidas ao longo da rampa, alternando lados
	for i in range(6):
		var t: float = 0.18 + 0.13 * float(i)
		var along: float = ramp_r * t
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var pos: Vector3 = base_pos + to_center * along + perp * (5.0 * side)
		spawn_building("tower", pos, true, faction, pantheon_id, 1)


## Estátua do deus maior (Acropolis original: "statue of major god", 20-28m da TC).
## Usa o modelo oficial grego (Nemean Lion statue) como representação da divindade.
func _spawn_major_god_statue(pos: Vector3) -> void:
	var candidates: Array[String] = [
		"res://models/civilizations/greek/statue_nemean_lion/statue_nemean_lion_base.glb",
		"res://models/civilizations/egyptian/cidade/statue_pharaoh/statue_pharaoh_base.glb",
	]
	var statue: Node3D = null
	for path in candidates:
		if not ResourceLoader.exists(path):
			continue
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		if packed == null:
			continue
		statue = packed.instantiate() as Node3D
		if statue != null:
			break
	if statue == null:
		# Fallback: obelisco simples
		statue = Node3D.new()
		var ob := CylinderMesh.new()
		ob.top_radius = 0.55
		ob.bottom_radius = 0.9
		ob.height = 4.2
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#d8d0bc")
		mat.roughness = 0.55
		var mi := MeshInstance3D.new()
		mi.mesh = ob
		mi.material_override = mat
		mi.position = Vector3(0.0, 2.1, 0.0)
		statue.add_child(mi)
	statue.name = "MajorGodStatue"
	statue.position = Vector3(pos.x, BiomeMapGenerator.get_height(pos.x, pos.z), pos.z)
	_entities_root.add_child(statue)

	# Pequeno halo luminoso para leitura tática
	var halo := OmniLight3D.new()
	halo.light_color = Color("#fde68a")
	halo.light_energy = 1.1
	halo.omni_range = 7.0
	halo.position = Vector3(0.0, 4.0, 0.0)
	statue.add_child(halo)


## Assentamento neutro-expandido (Acropolis original: "Settlement" / "med settlement").
## Permite Colonizacao de assentamentos neutros, como no AoM.
func _spawn_neutral_settlement(pos: Vector3) -> void:
	var settlement: Node3D = null
	var candidates: Array[String] = [
		"res://models/civilizations/greek/cidade/settlement_level_1/settlement_level_1_base.glb",
		"res://models/civilizations/egyptian/cidade/settlement_level_1/settlement_level_1_base.glb",
	]
	for path in candidates:
		if not ResourceLoader.exists(path):
			continue
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		if packed == null:
			continue
		settlement = packed.instantiate() as Node3D
		if settlement != null:
			break
	if settlement == null:
		settlement = Node3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 4.2
		cyl.bottom_radius = 4.8
		cyl.height = 1.6
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#b8ae98")
		mat.roughness = 0.85
		var mi := MeshInstance3D.new()
		mi.mesh = cyl
		mi.material_override = mat
		mi.position = Vector3(0.0, 0.8, 0.0)
		settlement.add_child(mi)
	settlement.name = "NeutralSettlement"
	settlement.position = Vector3(pos.x, BiomeMapGenerator.get_height(pos.x, pos.z), pos.z)
	settlement.add_to_group("neutral_settlements")
	_entities_root.add_child(settlement)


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

	# Detecta renderer mobile - ProceduralSkyMaterial não funciona bem no mobile renderer
	var is_mobile: bool = ProjectSettings.get_setting("rendering/rendering_method") == "mobile"

	if is_mobile:
		# Mobile: usa cor de fundo sólida + fog (sem ProceduralSkyMaterial)
		_sky_mat = null
		var env := Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color("#87ceeb")  # Azul céu padrão
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.tonemap_mode = Environment.TONE_MAPPER_ACES
		env.fog_enabled = true
		env.fog_density = 0.0042

		_world_env = WorldEnvironment.new()
		_world_env.name = "WorldEnvironment"
		_world_env.environment = env
		add_child(_world_env)

		# Vincula ao OlympusAtmosphereDirector (sem sky_mat)
		var atmos := get_node_or_null("/root/OlympusAtmosphereDirector") as OlympusAtmosphereDirector
		if atmos != null:
			atmos.bind_world_nodes(_sun_light, _world_env, null)
	else:
		# Desktop/Full: usa ProceduralSkyMaterial completo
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
		# Também atualiza o environment da câmera no mobile
		var is_mobile: bool = ProjectSettings.get_setting("rendering/rendering_method") == "mobile"
		if is_mobile and _camera_rig != null and _camera_rig.has_method("get_camera"):
			var cam: Camera3D = _camera_rig.get_camera()
			if cam != null and cam.environment != null:
				var biome: Dictionary = PantheonCatalog.get_biome(GameState.active_biome)
				if is_night:
					cam.environment.background_color = Color("#0c1830")
					cam.environment.ambient_light_color = Color("#5878a8")
					cam.environment.ambient_light_energy = 0.72
					cam.environment.fog_light_color = biome["night_sky_horizon"]
					cam.environment.fog_density = 0.0052
				else:
					cam.environment.background_color = biome["day_sky_horizon"]
					cam.environment.ambient_light_color = Color("#8fb4d8")
					cam.environment.ambient_light_energy = 0.58
					cam.environment.fog_light_color = biome["day_fog"]
					cam.environment.fog_density = 0.0038
		return

	var env: Environment = _world_env.environment
	var biome: Dictionary = PantheonCatalog.get_biome(GameState.active_biome)
	var is_mobile: bool = ProjectSettings.get_setting("rendering/rendering_method") == "mobile"

	if is_night:
		_sun_light.light_color = Color("#9cc4ff")
		_sun_light.light_energy = 0.92
		_sun_light.rotation_degrees = Vector3(-44.0, -28.0, 0.0)
		if not is_mobile and _sky_mat != null:
			_sky_mat.sky_top_color = biome["night_sky_top"]
			_sky_mat.sky_horizon_color = biome["night_sky_horizon"]
			_sky_mat.ground_bottom_color = Color("#101b2c")
			_sky_mat.ground_horizon_color = biome["night_sky_horizon"]
		else:
			# Mobile: muda cor de fundo do environment
			env.background_color = Color("#0c1830")
			# Atualiza também o environment da câmera
			if _camera_rig != null and _camera_rig.has_method("get_camera"):
				var cam: Camera3D = _camera_rig.get_camera()
				if cam != null and cam.environment != null:
					cam.environment.background_color = Color("#0c1830")
		env.ambient_light_color = Color("#5878a8")
		env.ambient_light_energy = 0.72
		env.fog_light_color = biome["night_sky_horizon"]
		env.fog_density = 0.0052
	else:
		_sun_light.light_color = biome["day_sun"]
		_sun_light.light_energy = 1.45
		_sun_light.rotation_degrees = Vector3(-52.0, 32.0, 0.0)
		if not is_mobile and _sky_mat != null:
			_sky_mat.sky_top_color = biome["day_sky_top"]
			_sky_mat.sky_horizon_color = biome["day_sky_horizon"]
			_sky_mat.ground_bottom_color = biome["ground_color"]
			_sky_mat.ground_horizon_color = biome["day_sky_horizon"]
		else:
			# Mobile: muda cor de fundo do environment
			env.background_color = biome["day_sky_horizon"]
			# Atualiza também o environment da câmera
			if _camera_rig != null and _camera_rig.has_method("get_camera"):
				var cam: Camera3D = _camera_rig.get_camera()
				if cam != null and cam.environment != null:
					cam.environment.background_color = biome["day_sky_horizon"]
		env.ambient_light_color = Color("#8fb4d8")
		env.ambient_light_energy = 0.58
		env.fog_light_color = biome["day_fog"]
		env.fog_density = 0.0038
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


## Gera navmesh que ACOMPANHA o relevo real do terreno (heightmap).
## Sem isso, unidades em mapas com platôs/vales (ex: Cidadela do Olimpo) ficam
## presas no nivel Y=0 do navmesh plano, enquanto o visual do terreno esta elevado.
## Cada celula do grid vira um poligono apenas se a inclinacao for caminhavel
## (slope <= max_slope), reproduzindo as "cliff edges" do AoM (rmSetAreaCliffType).
## max_slope default 0.72 (~36°) aceita as rampas do Acropolis e rejeita
## apenas penhascos intransponiveis.
func _setup_navigation_mesh_from_terrain(max_slope: float = 0.72) -> void:
	if _nav_region == null:
		_nav_region = NavigationRegion3D.new()
		_nav_region.name = "NavigationRegion3D"
		add_child(_nav_region)

	var nav_mesh := NavigationMesh.new()
	var grid: int = 32
	var half: float = arena_size * 0.48
	var step: float = (half * 2.0) / float(grid)
	var verts := PackedVector3Array()
	var cell_index: Array[PackedInt32Array] = []

	for gz in range(grid + 1):
		for gx in range(grid + 1):
			var wx: float = -half + float(gx) * step
			var wz: float = -half + float(gz) * step
			verts.append(Vector3(wx, BiomeMapGenerator.get_height(wx, wz), wz))

	for gz in range(grid):
		for gx in range(grid):
			var i00: int = gz * (grid + 1) + gx
			var i10: int = i00 + 1
			var i01: int = (gz + 1) * (grid + 1) + gx
			var i11: int = i01 + 1
			# Rejeita celulas com inclinacao excessiva (falésias / penhascos)
			var h00: float = verts[i00].y
			var h10: float = verts[i10].y
			var h01: float = verts[i01].y
			var h11: float = verts[i11].y
			var max_delta: float = maxf(
				maxf(absf(h10 - h00), absf(h01 - h00)),
				maxf(absf(h11 - h10), absf(h11 - h01))
			)
			if max_delta / step > max_slope:
				continue
			# Rejeita celulas submersas (agua) — unidades terrestres nao nadam
			if maxf(maxf(h00, h10), maxf(h01, h11)) < BiomeMapGenerator.get_water_level() + 0.05:
				continue
			cell_index.append(PackedInt32Array([i00, i10, i11, i01]))

	nav_mesh.vertices = verts
	for poly in cell_index:
		nav_mesh.add_polygon(poly)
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

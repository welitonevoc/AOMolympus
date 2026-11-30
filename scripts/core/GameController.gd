class_name GameController
extends Node

# Referências aos autoloads (configuradas no Project Settings)
@onready var game_state: GameState = get_node("/root/GameState")
@onready var battle_world: BattleWorld = get_node("/root/BattleWorld")
@onready var economy_manager: EconomyManager = get_node("/root/EconomyManager")
@onready var divine_power_system: DivinePowerSystem = get_node("/root/DivinePowerSystem")
@onready var unit_selection: UnitSelectionManager = get_node("/root/UnitSelectionManager")
@onready var combat_system: CombatSystem = get_node("/root/CombatSystem")
@onready var victory_rules: VictoryRules = get_node("/root/VictoryRules")

# Cenas de unidades e edifícios (configuradas no Inspector)
@export var villager_scene: PackedScene
@export var hoplite_scene: PackedScene
@export var toxotes_scene: PackedScene
@export var hippikon_scene: PackedScene
@export var minotaur_scene: PackedScene
@export var town_center_scene: PackedScene
@export var house_scene: PackedScene

# Estado do jogo
var player_owner: String = "player"
var enemy_owner: String = "enemy"
var match_active: bool = false

# Sinais
signal match_started(player_name: String, enemy_name: String)
signal match_ended(result: String)
signal unit_trained(unit_id: String)
signal building_built(building_id: String)
signal power_used(power_id: String)

func _ready() -> void:
	# Conectar sinais dos autoloads
	game_state.match_started_signal.connect(_on_match_started)
	game_state.match_ended.connect(_on_match_ended)
	game_state.resources_changed.connect(_on_resources_changed)
	game_state.population_changed.connect(_on_population_changed)
	game_state.age_changed.connect(_on_age_changed)

	battle_world.unit_spawned.connect(_on_unit_spawned)
	battle_world.unit_died.connect(_on_unit_died)
	battle_world.building_constructed.connect(_on_building_constructed)
	battle_world.building_destroyed.connect(_on_building_destroyed)
	battle_world.match_ended.connect(_on_match_ended)

	economy_manager.economy_tick.connect(_on_economy_tick)

	divine_power_system.power_activated.connect(_on_power_activated)
	divine_power_system.power_cooldown_started.connect(_on_power_cooldown_started)
	divine_power_system.power_cooldown_ended.connect(_on_power_cooldown_ended)

	unit_selection.selection_changed.connect(_on_selection_changed)

	combat_system.unit_attacked.connect(_on_unit_attacked)
	combat_system.unit_died.connect(_on_combat_unit_died)

	victory_rules.victory_achieved.connect(_on_victory_achieved)
	victory_rules.defeat_occurred.connect(_on_defeat_occurred)

	# Registrar poderes divinos no sistema
	_register_divine_powers()

	# Iniciar partida automaticamente
	start_match("Jogador", "Inimigo")

func _register_divine_powers() -> void:
	# Poderes do panteão grego (exemplo)
	divine_power_system.register_power("zeus_lightning", 45.0, 100)
	divine_power_system.register_power("zeus_meteor", 60.0, 150)
	divine_power_system.register_power("athena_wisdom", 30.0, 50)
	divine_power_system.register_power("poseidon_earthquake", 50.0, 120)
	divine_power_system.register_power("hades_plague", 55.0, 110)

func start_match(player_name: String, enemy_name: String) -> void:
	match_active = true
	game_state.start_match(player_name, enemy_name)

	# Spawnar Town Center do jogador
	var tc_position = Vector3(-50, 0, -50)
	battle_world.construct_building(town_center_scene, tc_position, player_owner)

	# Spawnar 3 aldeões iniciais
	for i in range(3):
		var pos = tc_position + Vector3(i * 3, 0, 0)
		battle_world.spawn_unit(villager_scene, pos, player_owner)

	# Spawnar Town Center do inimigo
	var enemy_tc_position = Vector3(50, 0, 50)
	battle_world.construct_building(town_center_scene, enemy_tc_position, enemy_owner)

	# Atualizar população inicial
	_update_population()

	match_started.emit(player_name, enemy_name)
	print("[GameController] Partida iniciada: " + player_name + " vs " + enemy_name)

func train_unit(unit_id: String, position: Vector3) -> bool:
	if not match_active:
		return false

	var unit_scene: PackedScene = _get_unit_scene(unit_id)
	if unit_scene == null:
		return false

	# Verificar custo
	var unit_data = _get_unit_data(unit_id)
	if unit_data == null:
		return false

	if not game_state.can_afford(
		unit_data.cost.get("food", 0),
		unit_data.cost.get("wood", 0),
		unit_data.cost.get("gold", 0),
		unit_data.cost.get("favor", 0)
	):
		print("[GameController] Recursos insuficientes para treinar: " + unit_id)
		return false

	# Verificar população
	if game_state.population_current + unit_data.population_cost > game_state.population_cap:
		print("[GameController] Limite de população atingido")
		return false

	# Deduzir recursos
	game_state.add_resources(
		-unit_data.cost.get("food", 0),
		-unit_data.cost.get("wood", 0),
		-unit_data.cost.get("gold", 0),
		-unit_data.cost.get("favor", 0)
	)

	# Spawnar unidade
	battle_world.spawn_unit(unit_scene, position, player_owner)
	game_state.set_population(game_state.population_current + unit_data.population_cost, game_state.population_cap)

	unit_trained.emit(unit_id)
	print("[GameController] Unidade treinada: " + unit_id)
	return true

func construct_building(building_id: String, position: Vector3) -> bool:
	if not match_active:
		return false

	var building_scene: PackedScene = _get_building_scene(building_id)
	if building_scene == null:
		return false

	var building_data = _get_building_data(building_id)
	if building_data == null:
		return false

	if not game_state.can_afford(
		building_data.cost.get("food", 0),
		building_data.cost.get("wood", 0),
		building_data.cost.get("gold", 0),
		building_data.cost.get("favor", 0)
	):
		print("[GameController] Recursos insuficientes para construir: " + building_id)
		return false

	game_state.add_resources(
		-building_data.cost.get("food", 0),
		-building_data.cost.get("wood", 0),
		-building_data.cost.get("gold", 0),
		-building_data.cost.get("favor", 0)
	)

	battle_world.construct_building(building_scene, position, player_owner)
	_update_population()

	building_built.emit(building_id)
	print("[GameController] Edifício construído: " + building_id)
	return true

func activate_divine_power(power_id: String, target_position: Vector3) -> bool:
	if not match_active:
		return false

	var success = divine_power_system.activate_power(power_id, target_position)
	if success:
		power_used.emit(power_id)
		print("[GameController] Poder divino ativado: " + power_id)
	return success

func select_unit(unit: Node, add_to_selection: bool = false) -> void:
	unit_selection.select_unit(unit, add_to_selection)

func clear_selection() -> void:
	unit_selection.clear_selection()

func get_selected_units() -> Array:
	return unit_selection.get_selected_units()

func issue_move_command(target_position: Vector3) -> void:
	var units = unit_selection.get_selected_units()
	for unit in units:
		if unit.has_method("move_to"):
			unit.move_to(target_position)

func issue_attack_command(target: Node) -> void:
	var units = unit_selection.get_selected_units()
	for unit in units:
		if unit.has_method("attack_target"):
			unit.attack_target(target)

func issue_gather_command(resource_type: String) -> void:
	var units = unit_selection.get_selected_units()
	for unit in units:
		if unit.has_method("gather"):
			unit.gather(resource_type)

func issue_build_command(building_type: String) -> void:
	var units = unit_selection.get_selected_units()
	for unit in units:
		if unit.has_method("build"):
			unit.build(building_type)

# --- Callbacks dos sinais ---

func _on_match_started(player_name: String, enemy_name: String) -> void:
	match_started.emit(player_name, enemy_name)

func _on_match_ended(result: String) -> void:
	match_active = false
	match_ended.emit(result)

func _on_resources_changed(food: int, wood: int, gold: int, favor: int) -> void:
	# Sinal para UI atualizar
	pass

func _on_population_changed(current: int, cap: int) -> void:
	# Sinal para UI atualizar
	pass

func _on_age_changed(age_index: Int) -> void:
	print("[GameController] Idade avançada para: " + str(age_index))

func _on_unit_spawned(unit: Node) -> void:
	# Conectar sinal de seleção da unidade (clique)
	if unit.has_method("is_selected"):
		pass

func _on_unit_died(unit: Node) -> void:
	# Atualizar população se for unidade do jogador
	if unit.owner == player_owner:
		var unit_data = _get_unit_data_by_node(unit)
		if unit_data != null:
			game_state.set_population(
				max(0, game_state.population_current - unit_data.population_cost),
				game_state.population_cap
			)
	_check_victory()

func _on_building_constructed(building: Node) -> void:
	_update_population()

func _on_building_destroyed(building: Node) -> void:
	_update_population()
	_check_victory()

func _on_economy_tick(food: int, wood: int, gold: int, favor: int) -> void:
	# Economia automática a cada 2.5s
	pass

func _on_power_activated(power_id: String, target_position: Vector3) -> void:
	print("[GameController] Poder ativado no mundo: " + power_id + " em " + str(target_position))

func _on_power_cooldown_started(power_id: String, cooldown: float) -> void:
	print("[GameController] Cooldown iniciado: " + power_id + " (" + str(cooldown) + "s)")

func _on_power_cooldown_ended(power_id: String) -> void:
	print("[GameController] Cooldown terminado: " + power_id)

func _on_selection_changed(selected_units: Array) -> void:
	# Sinal para UI destacar unidades selecionadas
	pass

func _on_unit_attacked(attacker: Node, target: Node, damage: float) -> void:
	print("[GameController] " + str(attacker) + " atacou " + str(target) + " com " + str(damage) + " de dano")

func _on_combat_unit_died(unit: Node) -> void:
	_on_unit_died(unit)

func _on_victory_achieved(winner: String) -> void:
	match_active = false
	match_ended.emit(winner)

func _on_defeat_occurred(loser: String) -> void:
	match_active = false
	match_ended.emit(loser)

# --- Helpers privados ---

func _update_population() -> void:
	var current: int = 0
	var cap: int = game_state.population_cap

	# Contar unidades do jogador
	for unit in battle_world.get_units_by_owner(player_owner):
		if unit.has_method("get_population_cost"):
			current += unit.population_cost
		elif unit.has("population_cost"):
			current += unit.population_cost

	# Adicionar bônus de população dos edifícios
	for building in battle_world.get_buildings_by_owner(player_owner):
		if building.has("population_cap_bonus"):
			cap += building.population_cap_bonus

	game_state.set_population(current, cap)

func _check_victory() -> void:
	var player_units = battle_world.get_units_by_owner(player_owner)
	var player_buildings = battle_world.get_buildings_by_owner(player_owner)
	var enemy_units = battle_world.get_units_by_owner(enemy_owner)
	var enemy_buildings = battle_world.get_buildings_by_owner(enemy_owner)

	victory_rules.check_victory(player_units, enemy_units, player_buildings, enemy_buildings)

func _get_unit_scene(unit_id: String) -> PackedScene:
	match unit_id:
		"villager": return villager_scene
		"hoplite": return hoplite_scene
		"toxotes": return toxotes_scene
		"hippikon": return hippikon_scene
		"minotaur": return minotaur_scene
		_: return null

func _get_building_scene(building_id: String) -> PackedScene:
	match building_id:
		"town_center": return town_center_scene
		"house": return house_scene
		_: return null

func _get_unit_data(unit_id: String) -> Dictionary:
	# Buscar dados da unidade pelo class_name
	var unit_class: Script = ClassDB.load("res://scripts/units/" + unit_id + ".gd")
	if unit_class == null:
		return null
	# Instanciar temporariamente para ler dados (ou usar um dicionário estático)
	var data: Dictionary = {}
	match unit_id:
		"villager":
			data = {"cost": {"food": 50, "wood": 0, "gold": 0, "favor": 0}, "population_cost": 1}
		"hoplite":
			data = {"cost": {"food": 60, "wood": 20, "gold": 0, "favor": 0}, "population_cost": 1}
		"toxotes":
			data = {"cost": {"food": 40, "wood": 30, "gold": 0, "favor": 0}, "population_cost": 1}
		"hippikon":
			data = {"cost": {"food": 80, "wood": 40, "gold": 0, "favor": 0}, "population_cost": 2}
		"minotaur":
			data = {"cost": {"food": 150, "wood": 0, "gold": 100, "favor": 50}, "population_cost": 3}
		_: return null
	return data

func _get_building_data(building_id: String) -> Dictionary:
	var data: Dictionary = {}
	match building_id:
		"town_center":
			data = {"cost": {"food": 400, "wood": 200, "gold": 0, "favor": 0}, "population_cap_bonus": 10}
		"house":
			data = {"cost": {"food": 0, "wood": 50, "gold": 0, "favor": 0}, "population_cap_bonus": 5}
		_: return null
	return data

func _get_unit_data_by_node(unit: Node) -> Dictionary:
	var unit_id: String = ""
	if unit.has("unit_id"):
		unit_id = unit.unit_id
	elif unit.get_class() == "Villager":
		unit_id = "villager"
	elif unit.get_class() == "Hoplite":
		unit_id = "hoplite"
	elif unit.get_class() == "Toxotes":
		unit_id = "toxotes"
	elif unit.get_class() == "Hippikon":
		unit_id = "hippikon"
	elif unit.get_class() == "Minotaur":
		unit_id = "minotaur"
	if unit_id != "":
		return _get_unit_data(unit_id)
	return null

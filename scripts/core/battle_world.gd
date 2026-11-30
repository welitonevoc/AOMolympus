extends Node3D

signal unit_selected(unit: Node3D)
signal unit_deselected(unit: Node3D)
signal building_placed(building: Node3D)
signal unit_trained(unit: Node3D)
signal unit_died(unit: Node3D)
signal combat_started(attacker: Node3D, target: Node3D)
signal combat_ended(attacker: Node3D, target: Node3D)
signal power_cast(power_id: String, position: Vector3)
signal match_started()
signal match_ended(result: String)

var map_size: float = 220.0
var terrain: Node3D = null
var units: Array = []
var buildings: Array = []
var selected_units: Array = []
var game_time: float = 0.0
var is_match_active: bool = false

# Economia automática (a cada 2.5s)
var economy_timer: float = 0.0
var economy_interval: float = 2.5

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if not is_match_active:
		return
	
	game_time += delta
	economy_timer += delta
	
	if economy_timer >= economy_interval:
		economy_timer = 0
		_process_economy()
	
	_update_combat(delta)

func _process_economy() -> void:
	# Geração automática de recursos
	var food_income: float = 0.0
	var wood_income: float = 0.0
	var gold_income: float = 0.0
	var favor_income: float = 0.0
	
	for building in buildings:
		var building_data = building.get_data()
		if building_data["type"] == "building":
			if building_data["subtype"] == "economic":
				food_income += 1.0
				wood_income += 0.5
			elif building_data["subtype"] == "religious":
				favor_income += 0.5
	
	GameState.add_resources(food_income, wood_income, gold_income, favor_income)

func _update_combat(delta: float) -> void:
	# Atualizar combates entre unidades
	for unit in units:
		if unit.get_data()["type"] != "unit":
			continue
		if unit.current_target and unit.current_target.is_queued_for_deletion():
			unit.current_target = null
		
		if unit.current_target:
			var distance = unit.global_position.distance_to(unit.current_target.global_position)
			var attack_range = unit.get_data()["attack"]["range"] if unit.get_data()["attack"] else 1.5
			
			if distance <= attack_range:
				unit.attack_cooldown += delta
				if unit.attack_cooldown >= 1.0:
					unit.attack_cooldown = 0
					_deal_damage(unit, unit.current_target)
			else:
				unit.move_toward(unit.current_target.global_position, delta)

func _deal_damage(attacker: Node3D, target: Node3D) -> void:
	var attacker_data = attacker.get_data()
	var target_data = target.get_data()
	
	var damage = OlympusUnitCatalog.calculate_damage(attacker_data, target_data)
	target.current_hp -= damage
	
	combat_started.emit(attacker, target)
	
	if target.current_hp <= 0:
		target.queue_free()
		units.erase(target) if target in units else null
		buildings.erase(target) if target in buildings else null
		unit_died.emit(target)
		combat_ended.emit(attacker, target)

func spawn_unit(unit_id: String, position: Vector3, owner: int = 0) -> Node3D:
	var unit_data = OlympusUnitCatalog.get_unit(unit_id)
	if unit_data.empty():
		return null
	
	var unit_scene = preload("res://scenes/units/unit_base.tscn")
	var unit = unit_scene.instantiate()
	unit.set_data(unit_data)
	unit.global_position = position
	unit.owner = owner
	unit.current_hp = unit_data["hp"]
	unit.attack_cooldown = 0.0
	unit.current_target = null
	
	add_child(unit)
	units.append(unit)
	
	return unit

func spawn_building(building_id: String, position: Vector3, owner: int = 0) -> Node3D:
	var building_data = OlympusUnitCatalog.get_unit(building_id)
	if building_data.empty():
		return null
	
	var building = BuildingActor.new()
	building.setup(
		building_data.get("pantheon", "greek"),
		building_id,
		1,
		true,
		"player" if owner == 0 else "enemy"
	)
	building.global_position = position
	building.max_hp = building_data.get("max_hp", 1000)
	building.current_hp = building.max_hp
	
	add_child(building)
	buildings.append(building)
	
	# Aplicar bônus de população
	var pop_bonus = building_data.get("population_cap_bonus", 0)
	if pop_bonus > 0:
		GameState.set_population(GameState.population_used, GameState.population_cap + pop_bonus)
	
	building_placed.emit(building)
	return building

func select_unit(unit: Node3D) -> void:
	for u in selected_units:
		u.deselect()
	selected_units.clear()
	selected_units.append(unit)
	unit.select()
	GameState.set_selection(selected_units.duplicate())
	unit_selected.emit(unit)

func deselect_all() -> void:
	for u in selected_units:
		u.deselect()
	selected_units.clear()
	GameState.set_selection([])

func cast_divine_power(power_id: String, position: Vector3) -> void:
	var power_data = DivinePowerCatalog.get_power(power_id)
	if power_data.empty():
		return
	
	if not GameState.can_afford(power_data["favor_cost"]):
		GameState.notify("Favor insuficiente", true)
		return
	
	GameState.spend_resources({"favor": power_data["favor_cost"]})
	power_cast.emit(power_id, position)
	GameState.notify("Poder divino lançado: " + power_data["name"])

func start_match() -> void:
	is_match_active = true
	GameState.start_match()
	match_started.emit()

func end_match(result: String) -> void:
	is_match_active = false
	GameState.end_match(result)
	match_ended.emit(result)

func get_units_in_area(position: Vector3, radius: float) -> Array:
	var result = []
	for unit in units:
		if unit.global_position.distance_to(position) <= radius:
			result.append(unit)
	return result

func get_buildings_in_area(position: Vector3, radius: float) -> Array:
	var result = []
	for building in buildings:
		if building.global_position.distance_to(position) <= radius:
			result.append(building)
	return result

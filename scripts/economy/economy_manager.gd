extends Node

signal resources_changed(resources: Dictionary)
signal resource_income_changed(income: Dictionary)
signal trade_route_created(route_id: String, source: String, target: String)
signal trade_route_destroyed(route_id: String)
signal tribute_sent(amount: float, resource: String, from: String, to: String)
signal build_efficiency_changed(civilization: String, efficiency: float)

@onready var game_config: GameConfig = get_node("/root/GameConfig")
@onready var game_state: GameState = get_node("/root/GameState")

## Taxas oficiais de coleta (unidades/s) e capacidade de carga base por panteão (AoM: The Titans protox)
const AOM_GATHER_RATES: Dictionary = {
	"greek": {"food": 0.70, "wood": 1.00, "gold": 0.75, "favor": 0.08},
	"egyptian": {"food": 0.63, "wood": 0.88, "gold": 0.68, "favor": 0.10},
	"norse": {"food": 0.68, "wood": 0.96, "gold": 0.85, "favor": 0.05},
	"atlantean": {"food": 1.65, "wood": 2.30, "gold": 1.75, "favor": 0.12},
}

const AOM_CARRY_CAPACITY: Dictionary = {
	"greek": {"food": 10.0, "wood": 10.0, "gold": 10.0},
	"egyptian": {"food": 10.0, "wood": 10.0, "gold": 10.0},
	"norse": {"food": 10.0, "wood": 10.0, "gold": 10.0},
	"atlantean": {"food": 0.0, "wood": 0.0, "gold": 0.0}, # Cidadão Atlante não precisa de dropoff
}

var economy_timer: float = 0.0
var economy_interval: float = 2.5

var income_per_second: Dictionary = {
	"food": 0.0,
	"wood": 0.0,
	"gold": 0.0,
	"favor": 0.0,
}

var trade_routes: Dictionary = {}
var pending_tributes: Array = []
var gatherers: Dictionary = {}

func _ready() -> void:
	game_state.resources_changed.connect(_on_resources_changed)
	print("[EconomyManager] Inicializado com GameConfig")

func _process(delta: float) -> void:
	if not game_state.match_started:
		return
	economy_timer += delta
	if economy_timer >= economy_interval:
		economy_timer = 0.0
		_process_economy_tick()
	_process_trade_routes(delta)
	_process_tributes(delta)

func _process_economy_tick() -> void:
	var food_income: float = 0.0
	var wood_income: float = 0.0
	var gold_income: float = 0.0
	var favor_income: float = 0.0

	var battle_world: Node = get_node_or_null("/root/BattleWorld")
	if battle_world != null:
		for building in battle_world.buildings:
			var building_data: Dictionary = building.get_data() if building.has_method("get_data") else {}
			if building_data.get("type") == "building":
				var subtype: String = building_data.get("subtype", "")
				if subtype == "economic":
					food_income += 1.0
					wood_income += 0.5
				elif subtype == "religious":
					favor_income += 0.5

	for unit_id in gatherers.keys():
		var gatherer: Dictionary = gatherers[unit_id]
		if gatherer == null:
			continue
		var resource_type: String = gatherer.resource_type
		var rate: float = gatherer.rate
		var eff: float = game_config.get_build_efficiency(game_state.active_pantheon)
		var final_rate: float = rate * eff * economy_interval
		if resource_type == "food":
			food_income += final_rate
		elif resource_type == "wood":
			wood_income += final_rate
		elif resource_type == "gold":
			gold_income += final_rate
		elif resource_type == "favor":
			favor_income += final_rate

	var regen: float = GameConfig.config.regeneration_rate
	if game_state.active_pantheon == "norse":
		favor_income += regen * economy_interval
	elif game_state.active_pantheon == "atlantean":
		favor_income += GameConfig.config.regeneration_rate_gaia * economy_interval

	income_per_second = {
		"food": food_income / economy_interval,
		"wood": wood_income / economy_interval,
		"gold": gold_income / economy_interval,
		"favor": favor_income / economy_interval,
	}

	game_state.add_resources(food_income, wood_income, gold_income, favor_income)
	resource_income_changed.emit(income_per_second.duplicate())

func get_aom_gather_rate(pantheon: String, resource_type: String) -> float:
	var civ_rates: Dictionary = AOM_GATHER_RATES.get(pantheon.to_lower(), AOM_GATHER_RATES["greek"])
	var base: float = float(civ_rates.get(resource_type.to_lower(), 0.70))
	var res_key: String = resource_type.to_lower()
	if res_key == "food":
		var ft: int = int(GameState.get_meta("eco_food_tier", 0))
		var husb: float = 0.20 if bool(GameState.get_meta("granary_husbandry_done", false)) else 0.0
		base *= (1.0 + 0.15 * float(ft) + husb)
	elif res_key == "wood":
		var wt: int = int(GameState.get_meta("eco_wood_tier", 0))
		base *= (1.0 + 0.15 * float(wt))
	elif res_key == "gold":
		var gt: int = int(GameState.get_meta("eco_gold_tier", 0))
		base *= (1.0 + 0.15 * float(gt))
	return base


func get_aom_carry_capacity(pantheon: String, resource_type: String) -> float:
	var civ_cap: Dictionary = AOM_CARRY_CAPACITY.get(pantheon.to_lower(), AOM_CARRY_CAPACITY["greek"])
	return float(civ_cap.get(resource_type.to_lower(), 10.0))


func register_gatherer(unit_id: String, resource_type: String, rate: float, dropoff_building: Node = null) -> void:
	var effective_rate: float = rate if rate > 0.0 else get_aom_gather_rate(game_state.active_pantheon, resource_type)
	gatherers[unit_id] = {
		"resource_type": resource_type,
		"rate": effective_rate,
		"building_dropoff": dropoff_building,
		"last_tick": Time.get_ticks_msec(),
	}
	print("[EconomyManager] Gatherer registrado: %s (%s, rate=%f)" % [unit_id, resource_type, effective_rate])

func unregister_gatherer(unit_id: String) -> void:
	gatherers.erase(unit_id)

func update_gatherer_rate(unit_id: String, new_rate: float) -> void:
	if gatherers.has(unit_id):
		gatherers[unit_id]["rate"] = new_rate

func create_trade_route(route_id: String, source_market: String, target_market: String, resource: String = "gold", distance: float = 100.0) -> bool:
	if trade_routes.has(route_id):
		push_warning("[EconomyManager] Rota já existe: " + route_id)
		return false
	if distance < GameConfig.config.min_trade_distance:
		push_warning("[EconomyManager] Distância menor que o mínimo (%f)" % GameConfig.config.min_trade_distance)
		return false
	var trade_factor: float = GameConfig.config.market_trade_factor
	var base_amount: float = 2.0 * (distance / 100.0) * trade_factor
	trade_routes[route_id] = {
		"source": source_market,
		"target": target_market,
		"resource": resource,
		"amount_per_tick": base_amount,
		"distance": distance,
		"last_tick": Time.get_ticks_msec(),
	}
	trade_route_created.emit(route_id, source_market, target_market)
	print("[EconomyManager] Rota criada: %s (%s -> %s, %s por tick)" % [route_id, source_market, target_market, resource])
	return true

func destroy_trade_route(route_id: String) -> bool:
	if not trade_routes.has(route_id):
		return false
	trade_routes.erase(route_id)
	trade_route_destroyed.emit(route_id)
	return true

func _process_trade_routes(delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	for route_id in trade_routes.keys():
		var route: Dictionary = trade_routes[route_id]
		if route == null:
			continue
		var elapsed: float = (now - route.last_tick) / 1000.0
		if elapsed >= economy_interval:
			route.last_tick = now
			var amount: float = route.amount_per_tick * (elapsed / economy_interval)
			var resource: String = route.resource
			var relation_bonus: float = game_config.get_trade_bonus("neutral")
			var final_amount: float = amount * relation_bonus
			var f_amount: float = 0.0
			var w_amount: float = 0.0
			var g_amount: float = 0.0
			var fa_amount: float = 0.0
			if resource == "food":
				f_amount = final_amount
			elif resource == "wood":
				w_amount = final_amount
			elif resource == "gold":
				g_amount = final_amount
			elif resource == "favor":
				fa_amount = final_amount
			game_state.add_resources(f_amount, w_amount, g_amount, fa_amount)

func send_tribute(amount: float, resource: String, from_faction: String, to_faction: String) -> bool:
	var current: float = game_state.resources.get(resource, 0.0)
	if current < amount:
		push_warning("[EconomyManager] Recursos insuficientes para tributo: %s %f < %f" % [resource, current, amount])
		return false
	var penalty: float = GameConfig.config.tribute_penalty
	var net_amount: float = amount * (1.0 - penalty)
	var tribute_id: String = "tribute_%d" % Time.get_ticks_msec()
	pending_tributes.append({
		"id": tribute_id,
		"amount": net_amount,
		"resource": resource,
		"from": from_faction,
		"to": to_faction,
		"tick_remaining": 3,
	})
	tribute_sent.emit(amount, resource, from_faction, to_faction)
	var f_amount: float = 0.0
	var w_amount: float = 0.0
	var g_amount: float = 0.0
	var fa_amount: float = 0.0
	if resource == "food":
		f_amount = -amount
	elif resource == "wood":
		w_amount = -amount
	elif resource == "gold":
		g_amount = -amount
	elif resource == "favor":
		fa_amount = -amount
	game_state.add_resources(f_amount, w_amount, g_amount, fa_amount)
	print("[EconomyManager] Tributo enviado: %f %s de %s para %s (neto: %f)" % [amount, resource, from_faction, to_faction, net_amount])
	return true

func _process_tributes(delta: float) -> void:
	var to_remove: Array = []
	for tribute in pending_tributes:
		tribute.tick_remaining -= 1
		if tribute.tick_remaining <= 0:
			var f_amount: float = 0.0
			var w_amount: float = 0.0
			var g_amount: float = 0.0
			var fa_amount: float = 0.0
			if tribute.resource == "food":
				f_amount = tribute.amount
			elif tribute.resource == "wood":
				w_amount = tribute.amount
			elif tribute.resource == "gold":
				g_amount = tribute.amount
			elif tribute.resource == "favor":
				fa_amount = tribute.amount
			game_state.add_resources(f_amount, w_amount, g_amount, fa_amount)
			to_remove.append(tribute)
	for t in to_remove:
		pending_tributes.erase(t)

func get_income_per_second() -> Dictionary:
	return income_per_second.duplicate()

func get_trade_factor() -> float:
	return GameConfig.config.market_trade_factor

func get_tribute_penalty() -> float:
	return GameConfig.config.tribute_penalty

func get_build_efficiency(civilization: String) -> float:
	return game_config.get_build_efficiency(civilization)

func get_market_cost(resource: String, base_cost: float, is_buying: bool) -> float:
	var delta: float = GameConfig.config.market_cost_delta_buy if is_buying else GameConfig.config.market_cost_delta_sell
	var min_cost: float = GameConfig.config.market_cost_min
	var max_cost: float = GameConfig.config.market_cost_max
	var new_cost: float = base_cost + delta
	return clampf(new_cost, min_cost, max_cost)

func _on_resources_changed(resources: Dictionary) -> void:
	pass

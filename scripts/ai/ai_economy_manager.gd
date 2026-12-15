class_name AIEconomyManager
extends RefCounted
## Gerenciador de Economia e Alocação de Recursos da IA (Age of Mythology: Olympus).
## Inspirado nas diretrizes de aomdefaultaieconomy.xs e aomdefaultaiprogress.xs.
## Controla taxas de coleta orgânica, transição para fazendas, reserva de recursos para avanço de Era
## e geração de Favor adaptada às mecânicas de cada um dos 5 panteões.

var _profile: Dictionary = {}
var _pantheon: String = "greek"
var _active_workers: int = 6
var _fishing_boats: int = 0
var _trade_caravans: int = 0
var _farming_active: bool = false
var _reserve_for_age_up: bool = false
var _train_timer: float = 5.0
var _trade_timer: float = 15.0
var _tech_timer: float = 18.0
var _econ_tech_tier: int = 0
var _wall_tech_tier: int = 0
var _escrow_pct: Dictionary = {"economy": 0.40, "military": 0.40, "age_up": 0.20}


func init_economy(profile: Dictionary, pantheon: String) -> void:
	_profile = profile
	_pantheon = pantheon
	_active_workers = 6
	_fishing_boats = 0
	_trade_caravans = 0
	_farming_active = false
	_reserve_for_age_up = false
	_train_timer = 5.0
	_trade_timer = 15.0
	_tech_timer = 18.0
	_econ_tech_tier = 0
	_wall_tech_tier = 0
	GameState.set_meta("ai_wall_tier", 0)


func update_tick(delta: float, ai_res: Dictionary, current_age: int, difficulty: Dictionary) -> void:
	var income_mult: float = float(difficulty.get("income_mult", 1.0))
	var pantheon_spec: Dictionary = PantheonCatalog.get_pantheon(_pantheon)
	var gather_mult: float = float(pantheon_spec.get("gather_multiplier", 1.0))

	# Escalonamento por Era (cada Era aumenta a eficiência de coleta)
	var age_boost: float = 1.0 + float(current_age - 1) * 0.18

	# Pesos do perfil da IA
	var weights: Dictionary = _profile.get("resource_weights", {
		"food": 0.35, "wood": 0.30, "gold": 0.25, "favor": 0.10
	})
	var food_w: float = float(weights.get("food", 0.35))
	var wood_w: float = float(weights.get("wood", 0.30))
	var gold_w: float = float(weights.get("gold", 0.25))
	var favor_w: float = float(weights.get("favor", 0.10))

	# Ajuste dinâmico de urgência: se estiver perto do avanço de Era, foca mais nos recursos requeridos
	var next_age: int = current_age + 1
	var max_age: int = int(difficulty.get("max_age", 5))
	if current_age < max_age:
		var cost: Dictionary = PantheonCatalog.get_age_cost(next_age)
		var food_need: float = float(cost.get("food", 0.0))
		var gold_need: float = float(cost.get("gold", 0.0))
		if float(ai_res.get("food", 0.0)) < food_need:
			food_w += 0.10
		if float(ai_res.get("gold", 0.0)) < gold_need:
			gold_w += 0.10

	# Crescimento orgânico cadenciado de trabalhadores até o teto do perfil
	var max_workers: int = int(_profile.get("max_workers", 20))
	_train_timer -= delta
	if _train_timer <= 0.0:
		_train_timer = 12.0
		if _active_workers < max_workers and float(ai_res.get("food", 0.0)) >= 50.0:
			_active_workers += 1
			ai_res["food"] = maxf(0.0, float(ai_res.get("food", 0.0)) - 50.0)

	# Transição de caça/arbustos para fazendas na Era 2+
	if current_age >= 2 and not _farming_active:
		_farming_active = true

	# Comércio late-game (AoModAIEcon.xs): caravanas na Era 3+ garantem ouro contínuo
	if current_age >= 3:
		_trade_timer -= delta
		if _trade_timer <= 0.0:
			_trade_timer = 16.0
			var max_caravans: int = 6 if current_age == 3 else 10
			if _trade_caravans < max_caravans and float(ai_res.get("food", 0.0)) >= 80.0 and float(ai_res.get("wood", 0.0)) >= 40.0:
				_trade_caravans += 1
				ai_res["food"] = maxf(0.0, float(ai_res.get("food", 0.0)) - 80.0)
				ai_res["wood"] = maxf(0.0, float(ai_res.get("wood", 0.0)) - 40.0)

	# Upgrades econômicos e de muralha por panteão (AoModAITechs*.xs — inclui Atlante e Nórdico)
	_tech_timer -= delta
	if _tech_timer <= 0.0:
		_tech_timer = 20.0
		_try_research_culture_upgrades(ai_res, current_age)

	# Geração base de recursos por trabalhador (+12% por tier de upgrade econômico)
	var tech_boost: float = 1.0 + float(_econ_tech_tier) * 0.12
	var base_worker_rate: float = 1.85 * income_mult * gather_mult * age_boost * tech_boost
	var total_econ_power: float = float(_active_workers) * base_worker_rate

	var fish_food: float = float(_fishing_boats) * 1.65 * income_mult * delta
	ai_res["food"] = float(ai_res.get("food", 0.0)) + (total_econ_power * food_w * delta) + fish_food
	ai_res["wood"] = float(ai_res.get("wood", 0.0)) + (total_econ_power * wood_w * delta)
	var trade_gold: float = float(_trade_caravans) * 1.15 * income_mult * delta
	ai_res["gold"] = float(ai_res.get("gold", 0.0)) + (total_econ_power * gold_w * delta) + trade_gold

	# Geração de Favor conforme a regra cultural do panteão
	var favor_rate: float = _calculate_favor_income(delta, current_age, favor_w, income_mult)
	ai_res["favor"] = minf(200.0, float(ai_res.get("favor", 0.0)) + favor_rate)


func should_save_for_age_up(current_age: int, ai_res: Dictionary, military_count: int, max_age: int) -> bool:
	if current_age >= max_age:
		return false

	var min_army: int = int(_profile.get("min_army_before_age_up", 3))
	var urgency: float = float(_profile.get("age_up_urgency", 0.6))

	# Se for RUSH ou se já atingiu o exército mínimo de segurança, prioriza guardar
	if military_count >= min_army or urgency >= 0.85:
		var next_cost: Dictionary = PantheonCatalog.get_age_cost(current_age + 1)
		var food_ratio: float = float(ai_res.get("food", 0.0)) / maxf(1.0, float(next_cost.get("food", 1.0)))
		var gold_ratio: float = float(ai_res.get("gold", 0.0)) / maxf(1.0, float(next_cost.get("gold", 1.0)))
		# Se já tem pelo menos 75% dos recursos do avanço de Era, reserva
		if food_ratio >= 0.75 and gold_ratio >= 0.75:
			return true

	return false


func _calculate_favor_income(delta: float, current_age: int, favor_weight: float, income_mult: float) -> float:
	var base: float = 1.2 * favor_weight * income_mult * (1.0 + float(current_age - 1) * 0.25)

	match _pantheon:
		"greek":
			# Gregos oram no templo (gera favor contínuo estável)
			return base * 1.35 * delta
		"egyptian":
			# Egípcios constroem monumentos (favor escalado pela era)
			return base * (1.1 + float(current_age) * 0.15) * delta
		"norse":
			# Nórdicos geram favor através do heroísmo e prontidão de guerra
			return base * 1.25 * delta
		"atlantean":
			# Atlantes geram favor através do controle territorial e oráculos
			return base * 1.40 * delta
		"chinese":
			# Chineses geram favor em altares e monges
			return base * 1.20 * delta
		_:
			return base * delta


func get_escrow_budget(bucket: String, ai_res: Dictionary) -> Dictionary:
	var pct: float = float(_escrow_pct.get(bucket, 0.33))
	if _reserve_for_age_up and bucket == "age_up":
		pct = maxf(pct, 0.65)
	elif _reserve_for_age_up and bucket == "military":
		pct = minf(pct, 0.20)
	return {
		"food": float(ai_res.get("food", 0.0)) * pct,
		"wood": float(ai_res.get("wood", 0.0)) * pct,
		"gold": float(ai_res.get("gold", 0.0)) * pct,
		"favor": float(ai_res.get("favor", 0.0)) * pct,
	}


func get_active_workers() -> int:
	return _active_workers


func set_fishing_ship_count(count: int) -> void:
	_fishing_boats = maxi(0, count)


func is_farming() -> bool:
	return _farming_active


func get_trade_caravans() -> int:
	return _trade_caravans


func _try_research_culture_upgrades(ai_res: Dictionary, current_age: int) -> void:
	# 1. Upgrades econômicos (Pickaxe / Hand Axe / Plow) — até 3 tiers conforme a Era
	var max_econ: int = mini(3, current_age)
	if _econ_tech_tier < max_econ:
		var wood_c: float = 120.0 + float(_econ_tech_tier) * 90.0
		var gold_c: float = 100.0 + float(_econ_tech_tier) * 80.0
		if float(ai_res.get("wood", 0.0)) >= wood_c + 120.0 and float(ai_res.get("gold", 0.0)) >= gold_c + 100.0:
			ai_res["wood"] = float(ai_res["wood"]) - wood_c
			ai_res["gold"] = float(ai_res["gold"]) - gold_c
			_econ_tech_tier += 1
			print("[EnemyAI] Upgrade econômico tier %d pesquisado (%s)." % [_econ_tech_tier, _pantheon])
			return

	# 2. Upgrades de muralha (AoModAITechsA/N/G/E) — inclui Atlante e Nórdico na Era 2+
	var max_wall: int = mini(3, maxi(0, current_age - 1))
	if _wall_tech_tier < max_wall:
		var w_gold: float = 160.0 + float(_wall_tech_tier) * 120.0
		if float(ai_res.get("gold", 0.0)) >= w_gold + 150.0:
			ai_res["gold"] = float(ai_res["gold"]) - w_gold
			_wall_tech_tier += 1
			GameState.set_meta("ai_wall_tier", _wall_tech_tier)
			print("[EnemyAI] Upgrade de muralha tier %d pesquisado (%s)." % [_wall_tech_tier, _pantheon])

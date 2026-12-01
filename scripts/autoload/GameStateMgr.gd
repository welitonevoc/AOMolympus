extends Node

## Estado global da partida RTS - Age of Mythology: Olympus

signal match_started_signal(pantheon_id: String, enemy_pantheon_id: String)
signal match_ended(result: String)
signal resources_changed(resources: Dictionary)
signal population_changed(used: int, cap: int)
signal age_changed(new_age: int)
signal enemy_age_changed(new_age: int)
signal age_advance_progress(active: bool, target_age: int, progress: float)
signal minor_god_chosen_signal(age: int, god_spec: Dictionary)
signal lighting_changed(is_night: bool)
signal fog_toggled(enabled: bool)
signal audio_muted_changed(muted: bool)
signal selection_changed(selected_nodes: Array)
signal build_mode_changed(building_kind: String)
signal power_target_mode_changed(power_id: String)
signal power_cast_signal(power_id: String, world_pos: Vector3)
signal campaign_objectives_changed(chapter_id: String, title: String, objectives: Array)
signal notification_emitted(message: String, is_warning: bool)
signal divine_summoned_signal(god_kind: String, tier: String)
signal divine_summon_blocked(reason: String)
signal villager_priority_changed(preset: String)
signal wonder_age_activated(faction: String)
signal titan_summoned(faction: String, pantheon_id: String, titan_name: String)
signal formation_changed(new_formation: String)
signal stance_changed(new_stance: String)

var active_pantheon: String = "greek"
var enemy_pantheon: String = "norse"
var active_major_god: String = "zeus_major"
var victory_condition: String = "conquest"
var starting_resources_mode: String = "standard"
var active_biome: String = "mediterranean"
var active_map_size: String = "standard"
var ai_difficulty: String = "normal"
var active_campaign_id: String = ""
var map_seed: int = 104729
var fog_enabled: bool = true
var audio_muted: bool = false
var match_started: bool = false
var match_result: String = ""
var is_night: bool = false

var game_config: GameConfig = null

var resources: Dictionary = {
	"food": 350.0,
	"wood": 300.0,
	"gold": 250.0,
	"favor": 20.0
}

func add_resources(food: float, wood: float, gold: float, favor: float) -> void:
	resources["food"] = maxf(0.0, resources.get("food", 0.0) + food)
	resources["wood"] = maxf(0.0, resources.get("wood", 0.0) + wood)
	resources["gold"] = maxf(0.0, resources.get("gold", 0.0) + gold)
	resources["favor"] = maxf(0.0, resources.get("favor", 0.0) + favor)
	resources_changed.emit(resources.duplicate())

var population_used: int = 0
var population_cap: int = 15

var current_age: int = 1
var enemy_age: int = 1
var is_advancing_age: bool = false
var _age_elapsed: float = 0.0
var _age_duration: float = 10.0
var active_random_map_preset: String = ""

var active_formation: String = "box"
var active_stance: String = "aggressive"

var selected_entities: Array = []
var pending_build_kind: String = ""
var pending_power_id: String = ""

var era_divine_unlocked: bool = false
var divine_gods_summoned: Array = []
var divine_altars_built: int = 0

var is_wonder_age: bool = false
var wonder_built: bool = false
var titan_active: bool = false

func _ready() -> void:
	print("[GameState] Estado inicial carregado")

func start_new_match(
	pantheon_id: String,
	biome_id: String = "mediterranean",
	difficulty_id: String = "normal",
	p_seed: int = -1,
	campaign_id: String = "",
	chosen_enemy_pantheon: String = "",
	major_god_id: String = "",
	victory_mode: String = "conquest",
	start_res_mode: String = "standard",
	start_age: int = 1,
	p_map_size: String = "standard",
	p_random_map_preset: String = ""
) -> void:
	active_pantheon = pantheon_id if PantheonCatalog.PANTHEONS.has(pantheon_id) else "greek"
	if chosen_enemy_pantheon != "" and PantheonCatalog.PANTHEONS.has(chosen_enemy_pantheon):
		enemy_pantheon = chosen_enemy_pantheon
	else:
		enemy_pantheon = _pick_rival_pantheon(active_pantheon)

	active_biome = biome_id if PantheonCatalog.BIOMES.has(biome_id) else "mediterranean"
	active_map_size = p_map_size if PantheonCatalog.MAP_SIZES.has(p_map_size) else "standard"
	if p_random_map_preset != "":
		active_random_map_preset = p_random_map_preset

	ai_difficulty = difficulty_id if PantheonCatalog.AI_DIFFICULTIES.has(difficulty_id) else "normal"
	active_campaign_id = campaign_id
	active_major_god = major_god_id if major_god_id != "" else "%s_major" % active_pantheon
	victory_condition = victory_mode
	starting_resources_mode = start_res_mode
	map_seed = int(Time.get_ticks_msec() % 999983) + 17 if p_seed < 0 else p_seed

	var p: Dictionary = PantheonCatalog.get_pantheon(active_pantheon)
	var bonus: Dictionary = p.get("starting_bonus", {})

	var base_food := float(GameConfig.config.starting_food)
	var base_wood := float(GameConfig.config.starting_wood)
	var base_gold := float(GameConfig.config.starting_gold)
	var base_favor := 20.0

	if start_res_mode == "abundant":
		base_food = 800.0
		base_wood = 750.0
		base_gold = 600.0
		base_favor = 60.0
	elif start_res_mode == "deathmatch":
		base_food = 10000.0
		base_wood = 10000.0
		base_gold = 10000.0
		base_favor = 500.0

	resources = {
		"food": base_food + float(bonus.get("food", 0)),
		"wood": base_wood + float(bonus.get("wood", 0)),
		"gold": base_gold + float(bonus.get("gold", 0)),
		"favor": base_favor + float(bonus.get("favor", 0)),
	}
	current_age = clampi(start_age, 1, 5)
	enemy_age = clampi(start_age, 1, 5)
	if current_age >= 5:
		era_divine_unlocked = true
	is_advancing_age = false
	_age_elapsed = 0.0
	population_used = 0
	population_cap = 0
	active_formation = "box"
	active_stance = "aggressive"
	selected_entities.clear()
	pending_build_kind = ""
	pending_power_id = ""
	match_result = ""
	match_started = true

	match_started_signal.emit(active_pantheon, enemy_pantheon)
	resources_changed.emit(resources.duplicate())
	population_changed.emit(population_used, population_cap)
	age_changed.emit(current_age)
	enemy_age_changed.emit(enemy_age)
	age_advance_progress.emit(false, current_age, 0.0)
	formation_changed.emit(active_formation)
	stance_changed.emit(active_stance)
	selection_changed.emit(selected_entities)
	build_mode_changed.emit("")
	power_target_mode_changed.emit("")

	var ep: Dictionary = PantheonCatalog.get_pantheon(enemy_pantheon)
	var bm: Dictionary = PantheonCatalog.get_biome(active_biome)
	var diff: Dictionary = PantheonCatalog.get_ai_difficulty(ai_difficulty)
	var p_current: Dictionary = PantheonCatalog.get_pantheon(active_pantheon)
	notify("%s vs %s · %s (%s)" % [p_current["name"], ep["name"], bm["name"], diff["name"]], false)

func _pick_rival_pantheon(player_pantheon: String) -> String:
	var pantheons: Array = PantheonCatalog.PANTHEONS.keys()
	var available: Array = []
	for p in pantheons:
		if p != player_pantheon:
			available.append(p)
	if available.size() > 0:
		return available[randi() % available.size()]
	return player_pantheon

func can_afford(cost: Dictionary) -> bool:
	for key in cost.keys():
		if float(resources.get(key, 0.0)) < float(cost[key]):
			return false
	return true

func spend_resources(cost: Dictionary) -> bool:
	if not can_afford(cost):
		notify("Recursos insuficientes (%s)." % PantheonCatalog.format_cost(cost), true)
		return false
	for key in cost.keys():
		resources[key] = maxf(0.0, float(resources.get(key, 0.0)) - float(cost[key]))
	resources_changed.emit(resources.duplicate())
	return true

func add_population_cap(delta_cap: int) -> void:
	population_cap = maxi(0, population_cap + delta_cap)
	population_changed.emit(population_used, population_cap)

func add_population_used(delta_used: int) -> void:
	population_used = maxi(0, population_used + delta_used)
	population_changed.emit(population_used, population_cap)

func has_population_room(needed: int = 1) -> bool:
	return population_used + needed <= population_cap

func notify(message: String, is_warning: bool) -> void:
	notification_emitted.emit(message, is_warning)
	print("[GameState] %s" % message)

func get_active_arena_size() -> float:
	var spec: Dictionary = PantheonCatalog.get_map_size(active_map_size)
	return float(spec.get("meters", 220.0))

func set_selection(entities: Array) -> void:
	for prev in selected_entities:
		if is_instance_valid(prev) and prev.has_method("set_selected"):
			prev.set_selected(false)
	selected_entities.clear()
	for ent in entities:
		if is_instance_valid(ent):
			selected_entities.append(ent)
			if ent.has_method("set_selected"):
				ent.set_selected(true)
	selection_changed.emit(selected_entities)

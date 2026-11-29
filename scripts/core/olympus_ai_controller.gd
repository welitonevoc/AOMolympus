extends Node

signal ai_action_taken(action: String, details: Dictionary)

var difficulty: String = "normal"  # easy, normal, hard, expert
var ai_player_id: int = 1
var update_interval: float = 2.0
var time_since_update: float = 0.0

var build_priorities: Array = ["house", "barracks", "temple", "town_center"]
var train_priorities: Array = ["villager", "hoplite", "toxicote", "hippikon"]

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# For single-player, always run AI. For multiplayer, only run on server.
	if Multiplayer.has_multiplayer_peer() and not Multiplayer.is_server():
		return
	time_since_update += delta
	if time_since_update >= update_interval:
		time_since_update = 0
		_update_ai()

func _update_ai() -> void:
	# Lógica simplificada de IA
	var action_taken: bool = false
	
	# Treinar aldeões se população baixa
	if not action_taken and difficulty != "easy":
		_try_train_unit("villager")
		action_taken = true
	
	# Construir edifícios prioritários
	if not action_taken:
		_try_build_building()
		action_taken = true
	
	# Atacar jogador se houver unidades militares
	if not action_taken:
		_try_attack()
		action_taken = true

func _try_train_unit(unit_id: String) -> void:
	var unit = OlympusUnitCatalog.get_unit(unit_id)
	if unit.empty():
		return
	ai_action_taken.emit("train_unit", {"unit_id": unit_id, "ai_player": ai_player_id})

func _try_build_building() -> void:
	for building_id in build_priorities:
		var building = OlympusUnitCatalog.get_unit(building_id)
		if not building.empty():
			ai_action_taken.emit("build_building", {"building_id": building_id, "ai_player": ai_player_id})
			break

func _try_attack() -> void:
	ai_action_taken.emit("attack_player", {"ai_player": ai_player_id})

func set_difficulty(diff: String) -> void:
	difficulty = diff
	if diff == "easy":
		update_interval = 4.0
	elif diff == "normal":
		update_interval = 2.0
	elif diff == "hard":
		update_interval = 1.0
	elif diff == "expert":
		update_interval = 0.5

class_name TechTreeResource
extends Resource

@export var dbid: int = 0
@export var name: String = ""
@export var displaynameid: int = 0
@export var editornameid: int = 0
@export var icon: String = ""
@export var buttonpos: Dictionary = {}

@export var age: int = 1
@export var culture: int = 0
@export var god: int = -1

@export var cost: Array[Dictionary] = []
@export var researchpoints: float = 0.0
@export var researchworkrate: float = 1.0

@export var prereqs: Array[int] = []
@export var prereq_logic: String = "AND"

@export var status: int = 0

@export var flag: Array[String] = []

@export var effects: Array[Dictionary] = []

@export var rollovertextid: int = 0
@export var research_complete_signal: String = ""

func get_research_time() -> float:
	if researchworkrate <= 0:
		return 0.0
	return researchpoints / researchworkrate

func get_cost(resource_type: String) -> float:
	for entry in cost:
		if entry.get("resourcetype") == resource_type:
			return float(entry.get("value1", 0))
	return 0.0

func are_prereqs_met(researched_tech_ids: Array[int]) -> bool:
	if prereqs.is_empty():
		return true
	if prereq_logic == "AND":
		for prereq_id in prereqs:
			if prereq_id not in researched_tech_ids:
				return false
		return true
	elif prereq_logic == "OR":
		for prereq_id in prereqs:
			if prereq_id in researched_tech_ids:
				return true
		return false
	return false

func is_available(researched_tech_ids: Array[int], current_age: int, player_culture: int, player_god: int) -> bool:
	if status == 2 or status == 4:
		return false
	if current_age < age:
		return false
	if culture != player_culture and culture != -1:
		return false
	if god != -1 and god != player_god:
		return false
	return are_prereqs_met(researched_tech_ids)

func apply_effects() -> Array[Dictionary]:
	var applied_effects: Array[Dictionary] = []
	for effect in effects:
		applied_effects.append({
			"type": effect.get("type", ""),
			"target": effect.get("target", 0),
			"value1": effect.get("value1", 0.0),
			"value2": effect.get("value2", 0.0),
			"value3": effect.get("value3", 0.0),
			"param": effect.get("param", ""),
			"applied": true
		})
	return applied_effects

func get_display_name() -> String:
	return name if name != "" else "Tech %d" % dbid

func to_debug_string() -> String:
	return "[TechTree] %s (dbid=%d, age=%d, culture=%d, status=%d, cost=%d items)" % [
		name, dbid, age, culture, status, cost.size()
	]

class_name ScenarioAIAdapter
extends RefCounted
## Adapta regras de IA específicas dos scripts .xs de campanha.

var scenario_id: String = ""

func configure(active_id: String) -> void:
	scenario_id = active_id.to_lower()

func is_scripted() -> bool:
	return scenario_id in ["aomx01p3", "aomx01p6", "aomx01p7", "aomx02p2", "aomx02p5", "aomx02p8", "aomx03p2", "aomx03p6", "aomx04p2", "aomx04p3", "aomx04p4"]

func military_population_limit(difficulty: String) -> int:
	if not is_scripted():
		return 999
	if scenario_id == "aomx01p7":
		return 100
	if scenario_id == "aomx02p8":
		match difficulty:
			"easy": return 19
			"moderate": return 29
			"hard": return 59
			"titan": return 89
			_: return 29
	if scenario_id == "aomx03p2":
		match difficulty:
			"easy": return 30
			"moderate": return 60
			"hard": return 100
			"titan": return 160
			_: return 60
	if scenario_id == "aomx03p6":
		match difficulty:
			"easy": return 20
			"moderate": return 40
			"hard": return 60
			"titan": return 120
			_: return 40
	if scenario_id in ["aomx01p3", "aomx01p6"]:
		return 30
	match difficulty:
		"easy": return 18
		"moderate": return 24
		"hard": return 30
		"titan": return 36
		_: return 24

func attack_interval(difficulty: String) -> float:
	if not is_scripted():
		return -1.0
	if scenario_id == "aomx01p7":
		return -1.0
	if scenario_id == "aomx02p8":
		return 120.0 if difficulty in ["easy", "moderate"] else 100.0
	if scenario_id == "aomx01p6":
		match difficulty:
			"easy": return 48.0
			"moderate": return 40.0
			"hard": return 32.0
			"titan": return 25.0
			_: return 40.0
	match difficulty:
		"easy": return 42.0
		"moderate": return 34.0
		"hard": return 27.0
		"titan": return 20.0
		_: return 34.0


func is_defensive_only() -> bool:
	return scenario_id in ["aomx01p7", "aomx03p2", "aomx03p6"]


func requires_naval_pressure() -> bool:
	return scenario_id in ["aomx02p2", "aomx02p5"]


func prefers_defensive_rush() -> bool:
	return scenario_id in ["aomx04p2", "aomx04p3", "aomx04p4"]

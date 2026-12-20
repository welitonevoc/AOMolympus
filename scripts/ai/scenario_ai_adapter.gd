class_name ScenarioAIAdapter
extends RefCounted
## Adapta regras de IA específicas dos scripts .xs de campanha.

var scenario_id: String = ""

func configure(active_id: String) -> void:
	scenario_id = active_id.to_lower()

func is_scripted() -> bool:
	return scenario_id == "aomx01p3"

func military_population_limit(difficulty: String) -> int:
	if not is_scripted():
		return 999
	match difficulty:
		"easy": return 18
		"moderate": return 24
		"hard": return 30
		"titan": return 36
		_: return 24

func attack_interval(difficulty: String) -> float:
	if not is_scripted():
		return -1.0
	match difficulty:
		"easy": return 42.0
		"moderate": return 34.0
		"hard": return 27.0
		"titan": return 20.0
		_: return 34.0

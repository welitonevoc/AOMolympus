class_name ScenarioAIAdapter
extends RefCounted
## Adapta regras de IA específicas dos scripts .xs de campanha.

var scenario_id: String = ""

func configure(active_id: String) -> void:
	scenario_id = active_id.to_lower()

func is_scripted() -> bool:
	return scenario_id in ["aomx01p3", "aomx01p6", "aomx01p7", "aomx02p2", "aomx02p5", "aomx02p8", "aomx03p2", "aomx03p6", "aomx04p2", "aomx04p3", "aomx04p4", "aomx05p2", "aomx05p3", "aomx06p2", "aomx06p4", "aomx06p5", "aomx07p2", "aomx07p3", "aomx07p4", "aomx07p6", "aomx08p3", "aomx08p4", "aomx08p6", "aomx09p2", "aomx09p3", "aomx09p6", "aomx10p2", "aomx10p4", "aomx11p2", "aomx11p3", "aomx11p4", "aomx11p6", "aomx11p7", "aomx11p8", "aomx11p9", "aomx11p10", "aomx12p2", "aomx12p3"]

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
	if scenario_id in ["aomx06p2", "aomx06p4", "aomx06p5"]:
		match difficulty:
			"easy": return 12 if scenario_id == "aomx06p2" else 40
			"moderate": return 25 if scenario_id == "aomx06p2" else 60
			"hard": return 50 if scenario_id == "aomx06p2" else 80
			"titan": return 100
			_: return 25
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
	return scenario_id in ["aomx01p7", "aomx03p2", "aomx03p6", "aomx06p2", "aomx06p4", "aomx06p5", "aomx07p3", "aomx07p4", "aomx07p6", "aomx08p4", "aomx08p6", "aomx09p2", "aomx09p3", "aomx09p6", "aomx10p4", "aomx11p2", "aomx11p3", "aomx11p4", "aomx11p6", "aomx11p7", "aomx11p8", "aomx11p9", "aomx11p10", "aomx12p3"]


func requires_naval_pressure() -> bool:
	return scenario_id in ["aomx02p2", "aomx02p5", "aomx05p3"]


func prefers_defensive_rush() -> bool:
	return scenario_id in ["aomx04p2", "aomx04p3", "aomx04p4"]


func prefers_rush() -> bool:
	return scenario_id == "aomx05p2"


func prefers_boom() -> bool:
	return scenario_id in ["aomx07p2", "aomx08p3", "aomx10p2", "aomx12p2"]


func is_trigger_controlled() -> bool:
	return scenario_id in ["aomx09p3", "aomx11p3", "aomx11p9", "aomx11p10"]

extends Node

var units: Dictionary = {}

func get_unit(dbid: int) -> Dictionary:
	return units.get(dbid, {})

func register_unit(dbid: int, data: Dictionary) -> void:
	units[dbid] = data

func get_all_units() -> Dictionary:
	return units.duplicate()

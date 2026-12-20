extends SceneTree

func _init() -> void:
	var ledger_script = preload("res://scripts/pvp/ranked_match_ledger.gd")
	var result: Dictionary = ledger_script.new([999]).run_self_tests()
	print("OK: ", result["ok"])
	print("ERRORS: ", result["errors"])
	quit(0 if result["ok"] else 1)

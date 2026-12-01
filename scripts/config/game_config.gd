extends Node

@export var config: GameConfigResource

func _ready() -> void:
	var loader := GameConfigLoader.new()
	config = loader.load_from_file("res://scripts/config/game.cfg")

	print("[GameConfig] Carregado com sucesso:")
	print("  Recursos iniciais: Wood %d, Food %d, Gold %d" % [
		config.starting_wood, config.starting_food, config.starting_gold
	])
	print("  Build efficiency: %f" % config.build_efficiency)
	print("  Prayer penalty: %f" % config.prayer_efficiency_linear_penalty)

func load_titans_config() -> void:
	var loader := GameConfigLoader.new()
	config = loader.load_from_file("res://scripts/config/gamex.cfg")
	print("[GameConfig] Configuração The Titans carregada: " + str(config))

func get_build_efficiency(civilization: String) -> float:
	return config.get_build_efficiency(civilization)

func get_trade_bonus(relation: String) -> float:
	return config.get_trade_bonus(relation)

func get_prayer_efficiency(prayers_count: int) -> float:
	return config.get_prayer_efficiency(prayers_count)

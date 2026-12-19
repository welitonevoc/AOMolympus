extends Node

signal tech_researched(dbid: int, tech_name: String)

var loader: TechTreeLoader

func _ready() -> void:
	loader = TechTreeLoader.new()
	var path := "res://data/olympus_tech_tree.json"
	if FileAccess.file_exists(path):
		if loader.load_from_json(path):
			print("[TechTree] Árvore de tecnologias carregada com sucesso!")
		else:
			push_warning("[TechTree] Falha ao carregar árvore de tecnologias")
	else:
		push_warning("[TechTree] Arquivo não encontrado: " + path)
		loader._is_loaded = true

func research_tech(dbid: int, player_culture: int, player_god: int, current_age: int, game_state_ref: Object = null) -> bool:
	var resource_state: Object = game_state_ref if game_state_ref != null else GameState
	var ok: bool = loader.research_tech(dbid, player_culture, player_god, current_age, resource_state)
	if ok:
		var t: TechTreeResource = loader.get_tech(dbid)
		var t_name: String = String(t.name) if t != null else str(dbid)
		tech_researched.emit(dbid, t_name)
	return ok


func get_age_tech_count(culture_id: int, age: int) -> int:
	return loader.get_techs_by_culture_and_age(culture_id, age).size()

func get_tech(dbid: int) -> TechTreeResource:
	return loader.get_tech(dbid)

func get_tech_by_name(name: String) -> TechTreeResource:
	return loader.get_tech_by_name(name)

func is_tech_researched(dbid: int) -> bool:
	return loader.is_tech_researched(dbid)

func set_map_tech_status(dbid: int, status: int) -> void:
	loader.set_map_tech_status(dbid, status)

func get_available_techs(current_age: int, player_culture: int, player_god: int) -> Array[TechTreeResource]:
	return loader.get_available_techs(current_age, player_culture, player_god)

func get_techs_by_culture_and_age(culture_id: int, age: int) -> Array[TechTreeResource]:
	return loader.get_techs_by_culture_and_age(culture_id, age)

func to_save_data() -> Dictionary:
	return loader.to_save_data()

func from_save_data(data: Dictionary) -> void:
	loader.from_save_data(data)

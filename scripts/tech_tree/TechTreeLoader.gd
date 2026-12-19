class_name TechTreeLoader
extends RefCounted

var _techs_by_dbid: Dictionary = {}
var _techs_by_name: Dictionary = {}
var _is_loaded: bool = false

var researched_techs: Array[int] = []
var _map_tech_statuses: Dictionary = {}

var _registered_units: Dictionary = {}
var _active_modifiers: Dictionary = {}

signal tech_researched(tech_dbid: int, tech_name: String, effects: Array[Dictionary])
signal tech_available(tech_dbid: int, tech_name: String)
signal tech_unavailable(tech_dbid: int, tech_name: String)

func load_from_json(path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[TechTreeLoader] Não foi possível abrir: " + path)
		return false
	var json_str := file.get_as_text()
	file.close()
	var json := JSON.new()
	var err := json.parse(json_str)
	if err != OK:
		push_error("[TechTreeLoader] Erro ao parsear JSON: %d" % err)
		return false
	var data: Dictionary = json.data
	if not data.has("techs"):
		data["techs"] = {}
	var techs: Dictionary = data["techs"]
	for tech_id in techs.keys():
		var tech_data: Dictionary = techs[tech_id]
		var tech := _json_to_tech(tech_id, tech_data)
		if tech != null:
			_techs_by_dbid[tech.dbid] = tech
			_techs_by_name[tech.name] = tech
	_is_loaded = true
	print("[TechTreeLoader] Carregadas %d tecnologias" % _techs_by_dbid.size())
	_update_availability()
	return true

func _json_to_tech(tech_id: String, data: Dictionary) -> TechTreeResource:
	var tech := TechTreeResource.new()
	tech.dbid = int(tech_id) if tech_id.is_valid_int() else 0
	tech.name = String(data.get("id", tech_id))
	tech.displaynameid = int(data.get("displaynameid", 0))
	tech.editornameid = int(data.get("editornameid", 0))
	tech.icon = String(data.get("icon", ""))
	tech.buttonpos = data.get("buttonpos", {}) as Dictionary
	tech.age = int(data.get("age", 1))
	tech.culture = int(data.get("culture", 0))
	tech.god = int(data.get("god", -1))
	tech.cost = _json_cost_to_tech(data.get("cost", []))
	tech.researchpoints = float(data.get("researchpoints", 0.0))
	tech.researchworkrate = float(data.get("researchworkrate", 1.0))
	tech.prereqs = _json_prereqs_to_tech(data.get("prereqs", []))
	tech.prereq_logic = String(data.get("prereq_logic", "AND"))
	tech.status = int(data.get("status", 0))
	var raw_flag: Array = data.get("flag", [])
	tech.flag = []
	for f in raw_flag:
		tech.flag.append(str(f))
	tech.effects = _json_effects_to_tech(data.get("effects", []))
	tech.rollovertextid = int(data.get("rollovertextid", 0))
	return tech

func _json_cost_to_tech(cost_array: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in cost_array:
		if entry is Dictionary:
			result.append({
				"resourcetype": entry.get("resourcetype", 0),
				"value1": float(entry.get("value1", 0)),
				"value2": float(entry.get("value2", 0)),
				"type": entry.get("type", 0)
			})
	return result

func _json_prereqs_to_tech(prereqs_array: Array) -> Array[int]:
	var result: Array[int] = []
	for prereq in prereqs_array:
		if prereq is int or prereq is float:
			result.append(int(prereq))
		elif prereq is String and prereq.is_valid_int():
			result.append(int(prereq))
	return result

func _json_effects_to_tech(effects_array: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for effect in effects_array:
		if effect is Dictionary:
			result.append({
				"type": String(effect.get("type", "")),
				"target": effect.get("target", 0),
				"value1": float(effect.get("value1", 0.0)),
				"value2": float(effect.get("value2", 0.0)),
				"value3": float(effect.get("value3", 0.0)),
				"param": String(effect.get("param", ""))
			})
	return result

func get_tech(dbid: int) -> TechTreeResource:
	return _techs_by_dbid.get(dbid, null)

func get_tech_by_name(name: String) -> TechTreeResource:
	return _techs_by_name.get(name, null)

func get_all_techs() -> Array[TechTreeResource]:
	return _techs_by_dbid.values()

func get_techs_by_culture(culture_id: int) -> Array[TechTreeResource]:
	var result: Array[TechTreeResource] = []
	for tech in _techs_by_dbid.values():
		if tech.culture == culture_id:
			result.append(tech)
	return result

func get_techs_by_age(age: int) -> Array[TechTreeResource]:
	var result: Array[TechTreeResource] = []
	for tech in _techs_by_dbid.values():
		if tech.age == age:
			result.append(tech)
	return result

func get_techs_by_culture_and_age(culture_id: int, age: int) -> Array[TechTreeResource]:
	var result: Array[TechTreeResource] = []
	for tech in _techs_by_dbid.values():
		if tech.culture == culture_id and tech.age == age:
			result.append(tech)
	return result

func get_available_techs(current_age: int, player_culture: int, player_god: int) -> Array[TechTreeResource]:
	var result: Array[TechTreeResource] = []
	for tech in _techs_by_dbid.values():
		if int(_map_tech_statuses.get(tech.dbid, -1)) == 0:
			continue
		if tech.is_available(researched_techs, current_age, player_culture, player_god):
			result.append(tech)
	return result

func set_map_tech_status(dbid: int, status: int) -> void:
	if dbid < 0:
		return
	_map_tech_statuses[dbid] = status
	var tech: TechTreeResource = get_tech(dbid)
	if tech == null:
		return
	tech.status = status
	if status == 4:
		if dbid not in researched_techs:
			researched_techs.append(dbid)
		apply_tech_effects_to_registered_units(tech)
	elif status == 0:
		researched_techs.erase(dbid)
		clear_tech_modifiers(dbid)

func get_researched_techs() -> Array[int]:
	return researched_techs.duplicate()

func is_tech_researched(dbid: int) -> bool:
	return dbid in researched_techs

func is_loaded() -> bool:
	return _is_loaded

func research_tech(dbid: int, player_culture: int, player_god: int, current_age: int, game_state_ref: Object = null) -> bool:
	var tech := get_tech(dbid)
	if tech == null:
		push_warning("[TechTreeLoader] Tech não encontrada: %d" % dbid)
		return false
	if int(_map_tech_statuses.get(dbid, -1)) == 0 or int(_map_tech_statuses.get(dbid, -1)) == 4 or not tech.is_available(researched_techs, current_age, player_culture, player_god):
		push_warning("[TechTreeLoader] Tech não disponível: %s" % tech.name)
		return false
	# Agrega entradas repetidas antes de cobrar: nenhuma pesquisa pode ficar gratuita.
	var cost: Dictionary = {}
	for entry in tech.cost:
		var res_type: int = int(entry.get("resourcetype", -1))
		var amount: float = float(entry.get("value1", 0.0))
		if res_type < 0 or res_type > 3 or not is_finite(amount) or amount < 0.0:
			push_warning("[TechTreeLoader] Custo inválido: %s" % tech.name)
			return false
		var resource_name: String = _res_type_to_name(res_type)
		cost[resource_name] = float(cost.get(resource_name, 0.0)) + amount
	if not cost.is_empty():
		if not is_instance_valid(game_state_ref) or not game_state_ref.has_method("spend_resources"):
			push_warning("[TechTreeLoader] Estado de recursos indisponível: %s" % tech.name)
			return false
		if not bool(game_state_ref.call("spend_resources", cost)):
			return false
	researched_techs.append(dbid)
	tech.status = 2
	var applied_effects := tech.apply_effects()
	apply_tech_effects_to_registered_units(tech)
	tech_researched.emit(dbid, tech.name, applied_effects)
	print("[TechTreeLoader] Tech pesquisada: %s (dbid=%d, efeitos=%d)" % [tech.name, dbid, applied_effects.size()])
	_update_availability()
	return true

func _res_type_to_name(res_type: int) -> String:
	match res_type:
		0: return "food"
		1: return "wood"
		2: return "gold"
		3: return "favor"
		_: return "food"

func _update_availability() -> void:
	pass

func register_unit(unit_proto_dbid: int, unit_node: Node3D) -> void:
	if not _registered_units.has(unit_proto_dbid):
		_registered_units[unit_proto_dbid] = []
	var units: Array[Node3D] = _registered_units[unit_proto_dbid]
	if unit_node not in units:
		units.append(unit_node)

func unregister_unit(unit_proto_dbid: int, unit_node: Node3D) -> void:
	if _registered_units.has(unit_proto_dbid):
		var units: Array[Node3D] = _registered_units[unit_proto_dbid]
		units.erase(unit_node)
		if units.is_empty():
			_registered_units.erase(unit_proto_dbid)

func apply_tech_effects_to_registered_units(tech: TechTreeResource) -> void:
	var affected_units: Array[Node3D] = []
	for effect in tech.effects:
		if effect.get("type") != "ModifyProtounit":
			continue
		var target_dbid := int(effect.get("target", 0))
		if not _registered_units.has(target_dbid):
			continue
		var field_name := _field_id_to_name(int(effect.get("value1", 0)))
		var value := float(effect.get("value2", 0.0))
		var operation := int(effect.get("value3", 0))
		if not _active_modifiers.has(tech.dbid):
			_active_modifiers[tech.dbid] = {}
		if not _active_modifiers[tech.dbid].has(target_dbid):
			_active_modifiers[tech.dbid][target_dbid] = {}
		_active_modifiers[tech.dbid][target_dbid][field_name] = {
			"value": value,
			"operation": operation
		}
		for unit in _registered_units[target_dbid]:
			if unit not in affected_units:
				affected_units.append(unit)
	for unit in affected_units:
		if unit.has_method("_apply_tech_modifiers"):
			unit._apply_tech_modifiers()

func clear_tech_modifiers(tech_dbid: int) -> void:
	if _active_modifiers.has(tech_dbid):
		_active_modifiers.erase(tech_dbid)

func get_active_modifiers(unit_proto_dbid: int, field_name: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for tech_dbid in _active_modifiers.keys():
		var unit_mods: Dictionary = _active_modifiers[tech_dbid].get(unit_proto_dbid, {})
		if unit_mods.has(field_name):
			var mod: Dictionary = unit_mods[field_name].duplicate()
			mod["tech_dbid"] = tech_dbid
			result.append(mod)
	return result

func apply_tech_effects_to_unit(tech: TechTreeResource, unit_proto_dbid: int) -> Dictionary:
	var modifications: Dictionary = {}
	if not _active_modifiers.has(tech.dbid):
		_active_modifiers[tech.dbid] = {}
	for effect in tech.effects:
		if effect.get("type") == "ModifyProtounit" and effect.get("target") == unit_proto_dbid:
			var field_id := int(effect.get("value1", 0))
			var value2 := float(effect.get("value2", 0.0))
			var operation := int(effect.get("value3", 0))
			var field_name := _field_id_to_name(field_id)
			if not _active_modifiers[tech.dbid].has(unit_proto_dbid):
				_active_modifiers[tech.dbid][unit_proto_dbid] = {}
			_active_modifiers[tech.dbid][unit_proto_dbid][field_name] = {
				"value": value2,
				"operation": operation
			}
			modifications[field_name] = {
				"value": value2,
				"operation": operation,
				"field_id": field_id,
				"tech_dbid": tech.dbid
			}
	return modifications

func _field_id_to_name(field_id: int) -> String:
	match field_id:
		1: return "maxhitpoints"
		2: return "initialhitpoints"
		3: return "maxvelocity"
		4: return "attack_hack"
		5: return "attack_pierce"
		6: return "attack_crush"
		7: return "armor_hack"
		8: return "armor_pierce"
		9: return "armor_crush"
		10: return "los"
		11: return "trainpoints"
		12: return "cost_food"
		13: return "cost_wood"
		14: return "cost_gold"
		15: return "cost_favor"
		16: return "populationcount"
		17: return "buildlimit"
		18: return "range"
		19: return "rechargetime"
		20: return "projectile"
		_: return "unknown_field_%d" % field_id

func to_save_data() -> Dictionary:
	var tech_statuses: Dictionary = {}
	for dbid in _techs_by_dbid.keys():
		var tech: TechTreeResource = _techs_by_dbid[dbid]
		tech_statuses[str(dbid)] = tech.status
	return {
		"researched_techs": researched_techs.duplicate(),
		"tech_statuses": tech_statuses
	}

func from_save_data(data: Dictionary) -> void:
	if data.has("researched_techs"):
		researched_techs = data["researched_techs"].duplicate()
	if data.has("tech_statuses"):
		for dbid_str in data["tech_statuses"].keys():
			var status: int = data["tech_statuses"][dbid_str]
			var dbid := int(dbid_str)
			var tech := get_tech(dbid)
			if tech != null:
				tech.status = int(status)

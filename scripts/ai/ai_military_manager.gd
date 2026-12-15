class_name AIMilitaryManager
extends RefCounted
## Gerenciador Militar Progressivo e Coordenador de Ondas Táticas (Age of Mythology: Olympus).
## Mapeia a arquitetura de aomxaimilitarymanager.xs (The Titans / AoMX).
## Controla pontos de reunião (Gather Points), escalonamento progressivo de ondas (Attack Size Multiplier),
## stances dinâmicas e seleção tática de alvos (estrangulamento econômico vs destruição de cidadela).

enum AttackPlan {
	ECONOMIC_RAID = 0,
	SIEGE_PUSH = 1,
	COUNTER_ATTACK = 2,
	CITADEL_ASSAULT = 3
}

var _profile: Dictionary = {}
var _pantheon: String = "greek"
var _wave_count: int = 0
var _gather_point: Vector3 = Vector3.ZERO
var _attack_size_mult: float = 1.0
var current_attack_plan: AttackPlan = AttackPlan.ECONOMIC_RAID
var _rng := RandomNumberGenerator.new()


func init_military_manager(profile: Dictionary, pantheon: String, base_pos: Vector3, rng_seed: int) -> void:
	_profile = profile
	_pantheon = pantheon
	_wave_count = 0
	_attack_size_mult = 1.0
	_rng.seed = rng_seed
	# Ponto de reunião militar posicionado ligeiramente à frente da base inimiga
	_gather_point = base_pos + Vector3(5.0, 0.0, 6.0)


func get_gather_point() -> Vector3:
	return _gather_point


func update_gather_point(base_pos: Vector3) -> void:
	_gather_point = base_pos + Vector3(5.0, 0.0, 6.0)


func get_current_wave_threshold(base_wave_size: int) -> int:
	var profile_mult: float = float(_profile.get("wave_size_mult", 1.0))
	var required: float = float(base_wave_size) * profile_mult * _attack_size_mult
	return maxi(3, int(round(required)))


func should_launch_wave(army_size: int, base_wave_size: int) -> bool:
	var threshold: int = get_current_wave_threshold(base_wave_size)
	return army_size >= threshold


func register_wave_launched() -> void:
	_wave_count += 1
	# Escalonamento progressivo inspirado em cMilitaryManagerAttackSizeMultiplier (+15% por onda)
	_attack_size_mult = minf(2.4, _attack_size_mult + 0.15)


func get_attack_wave_units(army: Array) -> Array:
	var out: Array = []
	var guard_count: int = int(_profile.get("min_guard_defenders", 2))
	for i in range(army.size()):
		if i < guard_count:
			continue
		var u: Node = army[i]
		if not is_instance_valid(u) or bool(u.call("is_dead") if u.has_method("is_dead") else false):
			continue
		if u is UnitActor and ((u as UnitActor).is_naval_unit() or (u as UnitActor).unit_kind in ["villager", "ox_cart"]):
			continue
		out.append(u)
	return out


func command_wave_march(wave_units: Array, target: Node3D) -> int:
	if wave_units.is_empty() or target == null:
		return 0

	var sent: int = 0
	var chosen_formation: String = _pick_wave_formation()

	for u in wave_units:
		if not is_instance_valid(u):
			continue
		if u.has_method("set_stance"):
			u.call("set_stance", "aggressive")
		if u.has_method("set_formation"):
			u.call("set_formation", chosen_formation)
		if u.has_method("command_attack"):
			u.call("command_attack", target)
			sent += 1

	return sent


func pick_attack_plan(enemy_age: int, army: Array, under_threat: bool) -> AttackPlan:
	if under_threat:
		current_attack_plan = AttackPlan.COUNTER_ATTACK
		return current_attack_plan

	var has_heavy: bool = false
	for u in army:
		if is_instance_valid(u) and u is UnitActor:
			var r: String = String((u as UnitActor).role)
			if r == "siege" or r == "myth" or r == "titan":
				has_heavy = true
				break

	if enemy_age >= 3 and has_heavy and _rng.randf() < 0.60:
		current_attack_plan = AttackPlan.SIEGE_PUSH
	elif _wave_count == 0 or _rng.randf() < 0.42:
		current_attack_plan = AttackPlan.ECONOMIC_RAID
	else:
		current_attack_plan = AttackPlan.CITADEL_ASSAULT
	return current_attack_plan


func get_attack_plan_name(plan: AttackPlan) -> String:
	match plan:
		AttackPlan.ECONOMIC_RAID: return "Raide Econômico"
		AttackPlan.SIEGE_PUSH: return "Cerco Tático"
		AttackPlan.COUNTER_ATTACK: return "Contra-ataque"
		AttackPlan.CITADEL_ASSAULT: return "Assalto à Cidadela"
		_: return "Marcha Tática"


func find_threat_near_any_settlement(tree: SceneTree, settlement_positions: Array[Vector3], radius: float) -> Dictionary:
	if tree == null or settlement_positions.is_empty():
		return {}
	var best_threat: Node3D = null
	var best_base: Vector3 = Vector3.ZERO
	var best_dist: float = radius + 0.01
	for base_pos in settlement_positions:
		for node in tree.get_nodes_in_group("faction_player"):
			if is_instance_valid(node) and node is Node3D and not bool(node.call("is_dead") if node.has_method("is_dead") else false):
				var d: float = (node as Node3D).global_position.distance_to(base_pos)
				if d < best_dist:
					best_dist = d
					best_threat = node as Node3D
					best_base = base_pos
	if best_threat != null:
		return {"threat": best_threat, "base_pos": best_base, "distance": best_dist}
	return {}


func pick_strategic_target(tree: SceneTree, tc_pos: Vector3, plan: int = -1) -> Node3D:
	# Modelo de planos de ataque específicos (AoModAIMil.xs):
	var threat: Node3D = _find_active_threat_near_base(tree, tc_pos, 28.0)
	if threat != null or plan == int(AttackPlan.COUNTER_ATTACK):
		if threat != null:
			return threat

	# Modo Rei da Colina (`king_of_the_hill.xs`): prioriza capturar e defender o Cofre da Abundância
	var rules: Dictionary = RmsBridge.get_active_map_rules()
	if bool(rules.get("is_king_of_the_hill", false)) and _rng.randf() < 0.70:
		for pv in tree.get_nodes_in_group("plenty_vault"):
			if is_instance_valid(pv) and pv is Node3D:
				return pv as Node3D

	var active_plan: int = plan if plan >= 0 else int(current_attack_plan)
	if active_plan == int(AttackPlan.ECONOMIC_RAID):
		var eco_target: Node3D = _find_exposed_player_worker(tree)
		if eco_target != null:
			return eco_target
		var eco_bldg: Node3D = _find_player_economic_building(tree)
		if eco_bldg != null:
			return eco_bldg
	elif active_plan == int(AttackPlan.SIEGE_PUSH):
		var mil_bldg: Node3D = _find_player_military_building(tree)
		if mil_bldg != null:
			return mil_bldg

	var player_tc: Node3D = _find_player_town_center(tree)
	if player_tc != null:
		return player_tc

	# Fallback para qualquer entidade do jogador
	for node in tree.get_nodes_in_group("faction_player"):
		if is_instance_valid(node) and not bool(node.call("is_dead") if node.has_method("is_dead") else false):
			return node as Node3D

	return null


func get_recommended_counter_role(tree: SceneTree) -> String:
	if tree == null:
		return "infantry"
	var counts: Dictionary = {"infantry": 0, "cavalry": 0, "archer": 0, "myth": 0}
	var scanned: int = 0
	for node in tree.get_nodes_in_group("faction_player"):
		if scanned >= 24:
			break
		if is_instance_valid(node) and node is UnitActor and not node.is_dead():
			scanned += 1
			var r: String = String(node.role)
			if counts.has(r):
				counts[r] = int(counts[r]) + 1
	var dominant: String = "infantry"
	var best_n: int = 0
	for k in counts.keys():
		if int(counts[k]) > best_n:
			best_n = int(counts[k])
			dominant = String(k)
	if best_n == 0:
		return "infantry"
	match dominant:
		"infantry": return "archer"
		"cavalry": return "infantry"
		"archer": return "cavalry"
		"myth": return "hero"
		_: return "infantry"


func _pick_wave_formation() -> String:
	match _pantheon:
		"greek": return "phalanx"
		"norse": return "wedge"
		"egyptian": return "line"
		"atlantean": return "staggered"
		"chinese": return "line"
		_: return "box"


func _find_active_threat_near_base(tree: SceneTree, base_pos: Vector3, radius: float) -> Node3D:
	for node in tree.get_nodes_in_group("faction_player"):
		if is_instance_valid(node) and node is Node3D and not bool(node.call("is_dead") if node.has_method("is_dead") else false):
			if (node as Node3D).global_position.distance_to(base_pos) <= radius:
				return node as Node3D
	return null


func _find_exposed_player_worker(tree: SceneTree) -> Node3D:
	for node in tree.get_nodes_in_group("faction_player"):
		if is_instance_valid(node) and node is UnitActor and not node.is_dead():
			if node.role == "worker" or node.unit_kind == "villager":
				return node as Node3D
	return null


func _find_player_economic_building(tree: SceneTree) -> Node3D:
	for node in tree.get_nodes_in_group("faction_player"):
		if is_instance_valid(node) and node is BuildingActor and not node.is_dead():
			if node.building_kind in ["farm", "storehouse", "granary", "market", "house"]:
				return node as Node3D
	return null


func _find_player_military_building(tree: SceneTree) -> Node3D:
	for node in tree.get_nodes_in_group("faction_player"):
		if is_instance_valid(node) and node is BuildingActor and not node.is_dead():
			if node.building_kind in ["fortress", "tower", "mirror_tower", "barracks", "archery", "stable"]:
				return node as Node3D
	return null


func _find_player_town_center(tree: SceneTree) -> Node3D:
	for tc in tree.get_nodes_in_group("player_town_centers"):
		if is_instance_valid(tc) and not bool(tc.call("is_dead") if tc.has_method("is_dead") else false):
			return tc as Node3D
	return null

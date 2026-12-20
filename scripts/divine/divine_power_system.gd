class_name DivinePowerSystem
extends Node3D
## Motor de execucao e VFX 3D mobile para os 30 Poderes Divinos (Fase 4).
## Controla recargas, validacao de Era/Favor, efeitos reais em unidades/edificios/recursos
## e particulas/malhas leves otimizadas para GPUs Android Adreno/Mali.

var world: Node3D
var _cooldowns_player: Dictionary = {}
var _cooldowns_enemy: Dictionary = {}
var _cast_counts_player: Dictionary = {}
var _cast_counts_enemy: Dictionary = {}
var _exclusion_zones: Array[Dictionary] = []


func bind(p_world: Node3D) -> void:
	world = p_world


func _ready() -> void:
	GameState.match_started_signal.connect(_on_match_started)


func _on_match_started(_p: String, _e: String) -> void:
	_cooldowns_player.clear()
	_cooldowns_enemy.clear()
	_cast_counts_player.clear()
	_cast_counts_enemy.clear()
	_exclusion_zones.clear()


func register_exclusion_zone(center: Vector3, radius: float, owner_faction: String, source_id: String = "monument") -> void:
	_exclusion_zones.append({
		"center": center,
		"radius": maxf(4.0, radius),
		"owner_faction": owner_faction,
		"source_id": source_id,
	})


func is_blocked_by_exclusion(world_pos: Vector3, caster_faction: String) -> bool:
	for zone in _exclusion_zones:
		if String(zone.get("owner_faction", "")) == caster_faction:
			continue
		var center: Vector3 = zone.get("center", Vector3.ZERO)
		var radius: float = float(zone.get("radius", 12.0))
		if Vector2(world_pos.x - center.x, world_pos.z - center.z).length() <= radius:
			return true
	return false


func _process(delta: float) -> void:
	if not GameState.match_started:
		return
	var cd_rate: float = 2.5 if GameState.is_wonder_age else 1.0
	for pid in _cooldowns_player.keys():
		var rem: float = float(_cooldowns_player[pid]) - (delta * cd_rate)
		if rem <= 0.0:
			_cooldowns_player.erase(pid)
		else:
			_cooldowns_player[pid] = rem

	for pid in _cooldowns_enemy.keys():
		var rem_e: float = float(_cooldowns_enemy[pid]) - (delta * cd_rate)
		if rem_e <= 0.0:
			_cooldowns_enemy.erase(pid)
		else:
			_cooldowns_enemy[pid] = rem_e


func get_cooldown_remaining(power_id: String, faction: String = "player") -> float:
	if faction == "enemy":
		return float(_cooldowns_enemy.get(power_id, 0.0))
	return float(_cooldowns_player.get(power_id, 0.0))


func get_cast_count(power_id: String, faction: String = "player") -> int:
	if faction == "enemy":
		return int(_cast_counts_enemy.get(power_id, 0))
	return int(_cast_counts_player.get(power_id, 0))


## Mecânica Retold: a cada uso do poder divino, o custo de Favor aumenta progressivamente (+50% por uso)
## Na Era da Maravilha (Wonder Age), o custo de Favor é reduzido em 50%.
func get_effective_favor_cost(power_id: String, faction: String = "player") -> float:
	var spec: Dictionary = DivinePowerCatalog.get_power(power_id)
	var base_cost: float = float(spec.get("favor_cost", 0.0))
	var casts: int = get_cast_count(power_id, faction)
	var cost: float = round(base_cost * (1.0 + 0.5 * float(casts)))
	if GameState.is_wonder_age and faction == "player":
		cost = maxf(5.0, round(cost * 0.5))
	return cost


func request_power(power_id: String) -> bool:
	var spec: Dictionary = DivinePowerCatalog.get_power(power_id)
	if spec.is_empty():
		return false
	var req_age: int = int(spec.get("min_age", 1))
	if GameState.current_age < req_age:
		GameState.notify("%s requer Era %d." % [spec.get("name", power_id), req_age], true)
		return false
	var cd: float = get_cooldown_remaining(power_id, "player")
	if cd > 0.0:
		GameState.notify("%s recarregando (%.0fs)." % [spec.get("name", power_id), cd], true)
		return false
	var favor_cost: float = get_effective_favor_cost(power_id, "player")
	if not GameState.can_afford({"favor": favor_cost}):
		GameState.notify("Favor insuficiente (%d Favor necessário para recast)." % int(favor_cost), true)
		return false

	if not bool(spec.get("targeted", true)):
		var center: Vector3 = BattleWorld.PLAYER_BASE_POS
		return cast_power(power_id, center, "player")

	GameState.enter_power_target_mode(power_id)
	return true


func cast_power(power_id: String, world_pos: Vector3, caster_faction: String = "player", caster_pantheon: String = "") -> bool:
	var spec: Dictionary = DivinePowerCatalog.get_power(power_id)
	if spec.is_empty():
		return false
	var is_player: bool = (caster_faction == "player")
	var acting_age: int = GameState.current_age if is_player else GameState.enemy_age
	var acting_pantheon: String = GameState.active_pantheon if is_player else (caster_pantheon if not caster_pantheon.is_empty() else GameState.enemy_pantheon)

	if acting_age < int(spec.get("min_age", 1)):
		return false
	if get_cooldown_remaining(power_id, caster_faction) > 0.0:
		return false
	if bool(spec.get("targeted", true)) and is_blocked_by_exclusion(world_pos, caster_faction):
		if is_player:
			GameState.notify("Área protegida contra Poderes Divinos inimigos!", true)
			GameState.cancel_power_target_mode()
		return false

	if is_player:
		var effective_cost: float = get_effective_favor_cost(power_id, "player")
		if not GameState.spend_resources({"favor": effective_cost}):
			GameState.cancel_power_target_mode()
			return false
		GameState.cancel_power_target_mode()
		GameState.record_power_cast(power_id, world_pos)
		GameState.record_game_event("divine_power_cast", {"power_id": power_id, "position": [world_pos.x, world_pos.y, world_pos.z]})
		_cooldowns_player[power_id] = float(spec["cooldown"])
		_cast_counts_player[power_id] = _cast_counts_player.get(power_id, 0) + 1
	else:
		_cooldowns_enemy[power_id] = float(spec["cooldown"])
		_cast_counts_enemy[power_id] = int(_cast_counts_enemy.get(power_id, 0)) + 1
		_cast_counts_enemy[power_id] = _cast_counts_enemy.get(power_id, 0) + 1

	var effect: String = String(spec["effect"])
	var radius: float = float(spec["radius"])
	var vfx_col: Color = spec["color"]

	var enemy_grp: String = "faction_enemy" if is_player else "faction_player"
	var ally_grp: String = "faction_player" if is_player else "faction_enemy"

	match effect:
		"resources":
			if is_player:
				GameState.add_resource("food", 200.0)
				GameState.add_resource("wood", 160.0)
				GameState.add_resource("gold", 140.0)
			else:
				var ai_node: Node = get_node_or_null("../EnemyAIController")
				if ai_node != null and ai_node.has_method("add_resources"):
					ai_node.call("add_resources", {"food": 200.0, "wood": 160.0, "gold": 140.0})
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"great_hunt":
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#86efac"), 24)
		"dwarven_mine":
			_spawn_ring_burst(world_pos, radius, Color("#eab308"))
			_spawn_sky_particles(world_pos, radius * 0.5, Color("#facc15"), 28)
		"spy":
			_spawn_sky_beam(world_pos, 1.2, Color("#a855f7"))
			_spawn_ring_burst(world_pos, radius, Color("#c084fc"))
		"fimbulwinter":
			_damage_and_freeze_enemies(world_pos, radius * 1.5, 95.0, 5.0, enemy_grp, caster_faction, acting_pantheon)
			_summon_allies(world_pos, "myth", 4, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius * 1.5, Color("#e0f2fe"), 48)
			_spawn_ring_burst(world_pos, radius * 1.5, Color("#bae6fd"))
		"undermine":
			_damage_enemies_in_area(world_pos, radius, 40.0, 380.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_quake_fissures(world_pos, radius)
			_spawn_ring_burst(world_pos, radius, Color("#78350f"))
		"damage":
			_damage_enemies_in_area(world_pos, radius, 150.0, 100.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"forestfire":
			_damage_enemies_in_area(world_pos, radius, 180.0, 160.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_scorch_decal(world_pos, radius * 0.8)
			_spawn_sky_particles(world_pos, radius, Color("#f97316"), 44)
			_spawn_ring_burst(world_pos, radius, Color("#ea580c"))
		"reverse_time":
			_heal_allies_in_area(world_pos, radius, 200.0, true, ally_grp)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
		"shockwave":
			_damage_and_freeze_enemies(world_pos, radius, 60.0, 3.5, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
		"chaos":
			_damage_enemies_in_area(world_pos, radius, 110.0, 90.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#ef4444"), 32)
			_spawn_ring_burst(world_pos, radius, Color("#dc2626"))
		"deconstruction":
			_damage_enemies_in_area(world_pos, radius, 0.0, 450.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius * 0.6, Color("#a855f7"), 28)
		"gaia_forest":
			_spawn_sky_particles(world_pos, radius, Color("#16a34a"), 36)
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
		"carnivora":
			_summon_allies(world_pos, "myth", 2, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#15803d"))
		"implode":
			_pull_and_damage_enemies(world_pos, radius * 1.4, 320.0, 350.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#9333ea"))
			_spawn_ring_burst(world_pos, radius * 1.4, Color("#c084fc"))
		"citadel":
			for b in get_tree().get_nodes_in_group("buildings"):
				if b is BuildingActor and b.faction == caster_faction and b.building_kind == "town_center" and not b.is_destroyed:
					if b.global_position.distance_to(world_pos) <= radius * 1.5:
						b.max_hp *= 1.5
						b.hp = b.max_hp
						_spawn_ring_burst(b.global_position, 6.0, Color("#f59e0b"))
						break
		"animals_of_set":
			_summon_allies(world_pos, "myth", 3, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#d97706"))
		"vision":
			_spawn_sky_beam(world_pos, 1.8, Color("#38bdf8"))
			_spawn_ring_burst(world_pos, radius * 2.0, Color("#0ea5e9"))
		"shifting_sands":
			_pull_and_damage_enemies(world_pos, radius, 0.0, 10.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#eab308"))
			_spawn_ring_burst(world_pos, radius, Color("#facc15"))
		"locust_swarm":
			_damage_enemies_in_area(world_pos, radius, 160.0, 180.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#65a30d"), 48)
			_spawn_ring_burst(world_pos, radius, Color("#84cc16"))
		"rain":
			if is_player:
				GameState.add_resource("food", 260.0)
				GameState.add_resource("wood", 140.0)
			else:
				var ai_node: Node = get_node_or_null("../EnemyAIController")
				if ai_node != null and ai_node.has_method("add_resources"):
					ai_node.call("add_resources", {"food": 260.0, "wood": 140.0})
			_spawn_sky_particles(world_pos, radius, vfx_col, 32)
		"spawn_gold":
			if world != null and world.has_method("spawn_resource_node"):
				world.spawn_resource_node("gold", world_pos, 1000.0)
			_spawn_ring_burst(world_pos, 5.0, vfx_col)
		"spawn_food":
			if world != null and world.has_method("spawn_resource_node"):
				world.spawn_resource_node("food", world_pos + Vector3(-1.8, 0.0, 0.0), 450.0)
				world.spawn_resource_node("food", world_pos + Vector3(1.8, 0.0, 1.4), 450.0)
			_spawn_ring_burst(world_pos, 6.5, vfx_col)
		"heal":
			_heal_allies_in_area(world_pos, radius, 220.0, false, ally_grp)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"restoration":
			_heal_allies_in_area(world_pos, radius, 260.0, true, ally_grp)
			_apply_unit_aura(world_pos, radius, ally_grp, Color("#fde047"))
			_spawn_sky_beam(world_pos, 1.4, Color("#fde047"))
			_spawn_ring_burst(world_pos, radius, Color("#fde047"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#fef08a"), 32)
		"summon_guard":
			_summon_allies(world_pos, "infantry", 3, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, 6.0, vfx_col)
		"summon_myth":
			_summon_allies(world_pos, "myth", 2, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, 7.0, vfx_col)
		"buff_flaming":
			if is_player:
				GameState.activate_flaming_weapons(25.0)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"buff_eclipse":
			if is_player:
				GameState.activate_eclipse(20.0)
			if not GameState.is_night:
				GameState.toggle_day_night()
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"freeze":
			_damage_and_freeze_enemies(world_pos, radius, 85.0, 8.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, vfx_col, 28)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"great_hunt":
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#86efac"), 24)
		"dwarven_mine":
			_spawn_ring_burst(world_pos, radius, Color("#eab308"))
			_spawn_sky_particles(world_pos, radius * 0.5, Color("#facc15"), 28)
		"spy":
			_spawn_sky_beam(world_pos, 1.2, Color("#a855f7"))
			_spawn_ring_burst(world_pos, radius, Color("#c084fc"))
		"fimbulwinter":
			_damage_and_freeze_enemies(world_pos, radius * 1.5, 95.0, 5.0, enemy_grp, caster_faction, acting_pantheon)
			_summon_allies(world_pos, "myth", 4, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius * 1.5, Color("#e0f2fe"), 48)
			_spawn_ring_burst(world_pos, radius * 1.5, Color("#bae6fd"))
		"undermine":
			_damage_enemies_in_area(world_pos, radius, 40.0, 380.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_quake_fissures(world_pos, radius)
			_spawn_ring_burst(world_pos, radius, Color("#78350f"))
		"damage":
			_damage_enemies_in_area(world_pos, radius, 150.0, 100.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"forestfire":
			_damage_enemies_in_area(world_pos, radius, 180.0, 160.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_scorch_decal(world_pos, radius * 0.8)
			_spawn_sky_particles(world_pos, radius, Color("#f97316"), 44)
			_spawn_ring_burst(world_pos, radius, Color("#ea580c"))
		"reverse_time":
			_heal_allies_in_area(world_pos, radius, 200.0, true, ally_grp)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
		"shockwave":
			_damage_and_freeze_enemies(world_pos, radius, 60.0, 3.5, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
		"chaos":
			_damage_enemies_in_area(world_pos, radius, 110.0, 90.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#ef4444"), 32)
			_spawn_ring_burst(world_pos, radius, Color("#dc2626"))
		"deconstruction":
			_damage_enemies_in_area(world_pos, radius, 0.0, 450.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius * 0.6, Color("#a855f7"), 28)
		"gaia_forest":
			_spawn_sky_particles(world_pos, radius, Color("#16a34a"), 36)
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
		"carnivora":
			_summon_allies(world_pos, "myth", 2, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#15803d"))
		"implode":
			_pull_and_damage_enemies(world_pos, radius * 1.4, 320.0, 350.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#9333ea"))
			_spawn_ring_burst(world_pos, radius * 1.4, Color("#c084fc"))
		"citadel":
			for b in get_tree().get_nodes_in_group("buildings"):
				if b is BuildingActor and b.faction == caster_faction and b.building_kind == "town_center" and not b.is_destroyed:
					if b.global_position.distance_to(world_pos) <= radius * 1.5:
						b.max_hp *= 1.5
						b.hp = b.max_hp
						_spawn_ring_burst(b.global_position, 6.0, Color("#f59e0b"))
						break
		"animals_of_set":
			_summon_allies(world_pos, "myth", 3, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#d97706"))
		"vision":
			_spawn_sky_beam(world_pos, 1.8, Color("#38bdf8"))
			_spawn_ring_burst(world_pos, radius * 2.0, Color("#0ea5e9"))
		"shifting_sands":
			_pull_and_damage_enemies(world_pos, radius, 0.0, 10.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#eab308"))
			_spawn_ring_burst(world_pos, radius, Color("#facc15"))
		"locust_swarm":
			_damage_enemies_in_area(world_pos, radius, 160.0, 180.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#65a30d"), 48)
			_spawn_ring_burst(world_pos, radius, Color("#84cc16"))
		"rain":
			_spawn_sky_particles(world_pos, radius, Color("#38bdf8"), 48)
			_spawn_ring_burst(world_pos, radius, Color("#0284c7"))
		"prosperity":
			_apply_unit_aura(world_pos, radius, ally_grp, Color("#fbbf24"))
			_spawn_ring_burst(world_pos, radius, Color("#f59e0b"))
		"ancestors":
			_summon_allies(world_pos, "infantry", 5, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#a855f7"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#c084fc"), 30)
		"eclipse":
			_apply_unit_aura(world_pos, radius * 2.0, ally_grp, Color("#6366f1"))
			_spawn_sky_beam(world_pos, 2.2, Color("#312e81"))
			_spawn_ring_burst(world_pos, radius, Color("#4338ca"))
		"tornado":
			_pull_and_damage_enemies(world_pos, radius, 250.0, 220.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#d6d3d1"))
		"sentinels":
			_summon_sentinel_statues(world_pos, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#60a5fa"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#93c5fd"), 24)
		"plague", "plague_of_serpents":
			_damage_enemies_in_area(world_pos, radius, 140.0, 120.0, enemy_grp, caster_faction, acting_pantheon)
			_summon_allies(world_pos, "myth", 3, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
			_spawn_sky_particles(world_pos, radius * 0.8, Color("#4ade80"), 36)
		"tartarian_gate":
			_summon_allies(world_pos, "myth", 3, caster_faction, acting_pantheon)
			_spawn_scorch_decal(world_pos, 4.5)
			_spawn_ring_burst(world_pos, radius, Color("#dc2626"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#f97316"), 40)
		"lure":
			_attract_fauna_to(world_pos, radius * 1.8)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
			_spawn_sky_particles(world_pos, radius * 0.6, Color("#fde047"), 20)
		"tidal_wave":
			_damage_enemies_in_area(world_pos, radius, 190.0, 220.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#0284c7"))
			_spawn_sky_particles(world_pos, radius, Color("#38bdf8"), 42)
		"bolt":
			_damage_enemies_in_area(world_pos, radius, 170.0, 110.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_zeus_lightning_bolt(world_pos, vfx_col)
			_spawn_scorch_decal(world_pos, 3.2)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"storm_bolt":
			_damage_enemies_in_area(world_pos, radius, 260.0, 160.0, enemy_grp, caster_faction, acting_pantheon)
			for off in [Vector3.ZERO, Vector3(3.2, 0.0, -2.5), Vector3(-3.0, 0.0, 2.8)]:
				_spawn_zeus_lightning_bolt(world_pos + off, vfx_col)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"meteor":
			_damage_enemies_in_area(world_pos, radius, 290.0, 380.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_meteor_impact(world_pos, vfx_col)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"vortex":
			_pull_and_damage_enemies(world_pos, radius, 210.0, 180.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, vfx_col)
		"quake":
			_damage_and_freeze_enemies(world_pos, radius, 120.0, 3.0, enemy_grp, caster_faction, acting_pantheon)
			_damage_enemies_in_area(world_pos, radius, 0.0, 240.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_quake_fissures(world_pos, radius)
			_spawn_ring_burst(world_pos, radius, Color("#92400e"))
			_spawn_sky_particles(world_pos, radius * 0.9, Color("#78350f"), 40)
		"son_of_osiris":
			_summon_allies(world_pos, "myth", 1, caster_faction, acting_pantheon)
			_spawn_sky_beam(world_pos, 2.5, Color("#06b6d4"))
			_spawn_ring_burst(world_pos, radius, vfx_col)
			var msg: String = "O Filho de Osiris ascendeu ao campo de batalha!" if is_player else "⚠️ O Inimigo invocou o Filho de Osiris!"
			GameState.notify(msg, true)
		"buff_bronze":
			_apply_unit_aura(world_pos, radius, ally_grp, Color("#d97706"))
			_spawn_ring_burst(world_pos, radius, Color("#d97706"))
			_spawn_sky_particles(world_pos, radius * 0.8, Color("#f59e0b"), 28)
			var b_msg: String = "Armadura de Bronze ativada (+40% Armadura)!" if is_player else "⚠️ Inimigo ativou Armadura de Bronze!"
			GameState.notify(b_msg, not is_player)
		"cease_fire":
			_spawn_sky_particles(world_pos, radius, Color("#fbbf24"), 40)
			GameState.notify("Cessar-Fogo Divino decretado! Hostilidades suspensas temporariamente.", true)
		"ragnarok":
			_summon_allies(world_pos, "hero", 4, caster_faction, acting_pantheon)
			_spawn_sky_beam(world_pos, 3.0, Color("#dc2626"))
			_spawn_ring_burst(world_pos, radius, vfx_col)
			var r_msg: String = "O Ragnarok comecou! Herois divinos convocados!" if is_player else "⚠️ O Inimigo iniciou o Ragnarok!"
			GameState.notify(r_msg, true)
		"walking_woods":
			_summon_allies(world_pos, "myth", 3, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#16a34a"))
			var w_msg: String = "A floresta ganhou vida como guardioes sagrados!" if is_player else "⚠️ A floresta do Inimigo ganhou vida!"
			GameState.notify(w_msg, not is_player)
		"volcano", "tartarian_gate":
			_damage_enemies_in_area(world_pos, radius, 320.0, 450.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_meteor_impact(world_pos, Color("#b91c1c"))
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"underworld":
			_pull_and_damage_enemies(world_pos, radius, 120.0, 100.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#a855f7"))
		"sandstorm", "curse":
			_damage_and_freeze_enemies(world_pos, radius, 110.0, 5.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#d97706"), 36)
		"titangate":
			if world != null and world.has_method("spawn_building"):
				world.spawn_building("titan_gate", world_pos, false, caster_faction, acting_pantheon, 4)
			_spawn_sky_beam(world_pos, 3.5, Color("#f59e0b"))
			_spawn_ring_burst(world_pos, radius, Color("#f59e0b"))
			var tg_msg: String = "Fundação do Portal do Titã posicionada! Convoque aldeões." if is_player else "⚠️ Inimigo posicionou o Portal do Titã!"
			GameState.notify(tg_msg, true)
		"chinese_dragon":
			_summon_allies(world_pos, "myth", 1, caster_faction, acting_pantheon)
			_spawn_sky_beam(world_pos, 3.5, Color("#10b981"))
			_spawn_ring_burst(world_pos, radius, Color("#10b981"))
			var cd_msg: String = "🐉 O Dragão Celestial de Jade desceu aos campos de batalha!" if is_player else "⚠️ O Inimigo invocou o Dragão Celestial de Jade!"
			GameState.notify(cd_msg, true)
		"alchemy_fire":
			_damage_enemies_in_area(world_pos, radius, 220.0, 260.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_meteor_impact(world_pos, Color("#dc2626"))
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"yin_yang_shield":
			_heal_allies_in_area(world_pos, radius, 220.0, true, ally_grp)
			_spawn_ring_burst(world_pos, radius, Color("#6366f1"))
			_spawn_sky_particles(world_pos, radius, Color("#6366f1"), 32)
			var yy_msg: String = "☯️ Barreira do Yin-Yang ativada! Tropas aliadas revigoradas e protegidas." if is_player else "⚠️ Inimigo ativou a Barreira do Yin-Yang!"
			GameState.notify(yy_msg, not is_player)
		"deluge":
			_pull_and_damage_enemies(world_pos, radius, 200.0, 240.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#0284c7"), 40)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"tsunami":
			_damage_enemies_in_area(world_pos, radius, 280.0, 340.0, enemy_grp, caster_faction, acting_pantheon)
			var wave := OlympusMythicVFX.create_tsunami_wave(world_pos, Color("#22d3ee"))
			add_child(wave)
			var t_msg: String = "🌊 Tsunami de Poseidon! Uma onda gigante varre a area!" if is_player else "⚠️ O Inimigo conjurou o Tsunami de Poseidon!"
			GameState.notify(t_msg, not is_player)
		"pestilence", "plague":
			_damage_and_freeze_enemies(world_pos, radius, 80.0, 6.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#84cc16"), 36)
			var p_msg: String = "A Praga da Corrupção enfraqueceu as linhas inimigas!" if is_player else "⚠️ Suas tropas foram atingidas pela Praga!"
			GameState.notify(p_msg, not is_player)
		"spiders":
			_summon_allies(world_pos, "myth", 2, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#78350f"))
		"heroize":
			_heal_allies_in_area(world_pos, radius, 300.0, false, ally_grp)
			for node in get_tree().get_nodes_in_group(ally_grp):
				if is_instance_valid(node) and node is UnitActor and not node.is_dead():
					if node.global_position.distance_to(world_pos) <= radius and node.has_method("promote_to_hero"):
						node.promote_to_hero()
			_spawn_sky_beam(world_pos, 2.0, Color("#fbbf24"))
			_spawn_ring_burst(world_pos, radius, Color("#fbbf24"))
			var h_msg: String = "Consagração Heroica realizada! Tropas fortalecidas com Oricalco." if is_player else "⚠️ Tropas inimigas consagradas como heróis!"
			GameState.notify(h_msg, not is_player)
		"chaos":
			_convert_nearest_enemy(world_pos, radius, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#a855f7"), 30)
			_spawn_ring_burst(world_pos, radius, vfx_col)
			var c_msg: String = "Sedução das Sombras! Uma unidade inimiga foi convertida." if is_player else "⚠️ Uma de suas unidades foi seduzida pelo Inimigo!"
			GameState.notify(c_msg, not is_player)
		"implode":
			_pull_and_damage_enemies(world_pos, radius, 340.0, 420.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_black_hole_vfx(world_pos, vfx_col)
			_spawn_ring_burst(world_pos, radius, vfx_col)
			var imp_msg: String = "Implosão Gravitacional Cósmica ativada!" if is_player else "⚠️ O Inimigo conjurou Implosão Gravitacional!"
			GameState.notify(imp_msg, not is_player)
		"great_hunt":
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
			_spawn_sky_particles(world_pos, radius * 0.7, Color("#86efac"), 24)
		"dwarven_mine":
			_spawn_ring_burst(world_pos, radius, Color("#eab308"))
			_spawn_sky_particles(world_pos, radius * 0.5, Color("#facc15"), 28)
		"spy":
			_spawn_sky_beam(world_pos, 1.2, Color("#a855f7"))
			_spawn_ring_burst(world_pos, radius, Color("#c084fc"))
		"fimbulwinter":
			_damage_and_freeze_enemies(world_pos, radius * 1.5, 95.0, 5.0, enemy_grp, caster_faction, acting_pantheon)
			_summon_allies(world_pos, "myth", 4, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius * 1.5, Color("#e0f2fe"), 48)
			_spawn_ring_burst(world_pos, radius * 1.5, Color("#bae6fd"))
		"undermine":
			_damage_enemies_in_area(world_pos, radius, 40.0, 380.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_quake_fissures(world_pos, radius)
			_spawn_ring_burst(world_pos, radius, Color("#78350f"))
		"damage":
			_damage_enemies_in_area(world_pos, radius, 150.0, 100.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, vfx_col)
		"forestfire":
			_damage_enemies_in_area(world_pos, radius, 180.0, 160.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_scorch_decal(world_pos, radius * 0.8)
			_spawn_sky_particles(world_pos, radius, Color("#f97316"), 44)
			_spawn_ring_burst(world_pos, radius, Color("#ea580c"))
		"reverse_time":
			_heal_allies_in_area(world_pos, radius, 200.0, true, ally_grp)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
		"shockwave":
			_damage_and_freeze_enemies(world_pos, radius, 60.0, 3.5, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
		"chaos":
			_damage_enemies_in_area(world_pos, radius, 110.0, 90.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius, Color("#ef4444"), 32)
			_spawn_ring_burst(world_pos, radius, Color("#dc2626"))
		"deconstruction":
			_damage_enemies_in_area(world_pos, radius, 0.0, 450.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_sky_particles(world_pos, radius * 0.6, Color("#a855f7"), 28)
		"gaia_forest":
			_spawn_sky_particles(world_pos, radius, Color("#16a34a"), 36)
			_spawn_ring_burst(world_pos, radius, Color("#22c55e"))
		"carnivora":
			_summon_allies(world_pos, "myth", 2, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#15803d"))
		"implode":
			_pull_and_damage_enemies(world_pos, radius * 1.4, 320.0, 350.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_vortex_funnel(world_pos, Color("#9333ea"))
			_spawn_ring_burst(world_pos, radius * 1.4, Color("#c084fc"))
		"citadel":
			for b in get_tree().get_nodes_in_group("buildings"):
				if b is BuildingActor and b.faction == caster_faction and b.building_kind == "town_center" and not b.is_destroyed:
					if b.global_position.distance_to(world_pos) <= radius * 1.5:
						b.max_hp *= 1.5
						b.hp = b.max_hp
						_spawn_ring_burst(b.global_position, 6.0, Color("#f59e0b"))
						break
		"animals_of_set":
			_summon_allies(world_pos, "myth", 3, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, Color("#d97706"))
		"vision":
			_spawn_sky_beam(world_pos, 3.0, Color("#38bdf8"))
			_spawn_ring_burst(world_pos, radius, Color("#38bdf8"))
			var v_msg: String = "Visão Mística revelou a área no mapa!" if is_player else "⚠️ Inimigo obteve visão astral da área!"
			GameState.notify(v_msg, not is_player)
		_:
			_damage_enemies_in_area(world_pos, radius, 150.0, 120.0, enemy_grp, caster_faction, acting_pantheon)
			_spawn_ring_burst(world_pos, radius, vfx_col)

	var eff: String = String(spec.get("effect", ""))
	var sfx_kind: String = eff if eff in ["bolt", "storm_bolt", "restoration", "buff_bronze", "quake", "lure", "tidal_wave", "sentinels", "plague", "eclipse", "tornado", "ragnarok", "frost", "meteor", "vortex", "rain", "prosperity", "ancestors", "vision", "shifting_sands", "locust_swarm", "citadel", "animals_of_set", "shockwave", "chaos", "deconstruction", "gaia_forest", "carnivora", "implode", "great_hunt", "dwarven_mine", "spy", "fimbulwinter", "undermine"] else "divine_power"
	AudioDirector.play_sfx_3d(sfx_kind, world_pos, acting_pantheon)
	if is_player:
		GameState.notify("Poder Divino conjurado: %s!" % spec["name"], false)
	else:
		GameState.notify("⚡ INIMIGO CONJUROU: %s!" % spec["name"], true)
	return true


func _heal_allies_in_area(center: Vector3, radius: float, amount: float, include_buildings: bool, ally_group: String = "faction_player") -> void:
	for node in get_tree().get_nodes_in_group(ally_group):
		if not is_instance_valid(node):
			continue
		if node.global_position.distance_to(center) <= radius:
			if node is UnitActor and not node.is_dead() and node.has_method("heal"):
				node.heal(amount)
			elif include_buildings and node is BuildingActor and not node.is_dead() and node.has_method("heal"):
				node.heal(amount * 1.5)


func _damage_enemies_in_area(center: Vector3, radius: float, unit_dmg: float, building_dmg: float, enemy_group: String = "faction_enemy", attacker_faction: String = "player", attacker_pantheon: String = "") -> void:
	for node in get_tree().get_nodes_in_group(enemy_group):
		if not is_instance_valid(node):
			continue
		if node.global_position.distance_to(center) <= radius:
			if node is UnitActor and not node.is_dead() and unit_dmg > 0.0:
				node.take_damage(unit_dmg, attacker_faction, attacker_pantheon, "divine", _team_for_faction(attacker_faction))
			elif node is BuildingActor and not node.is_dead() and building_dmg > 0.0:
				node.take_damage(building_dmg, attacker_faction, attacker_pantheon, "divine", _team_for_faction(attacker_faction))


func _team_for_faction(attacker_faction: String) -> int:
	var commanded_team: int = int(get_meta("caster_team_id", -1))
	if commanded_team > 0:
		return commanded_team
	if attacker_faction == "player" and GameState != null:
		return GameState.local_team_id
	return 2


func _damage_and_freeze_enemies(center: Vector3, radius: float, dmg: float, freeze_sec: float, enemy_group: String = "faction_enemy", attacker_faction: String = "player", attacker_pantheon: String = "") -> void:
	for node in get_tree().get_nodes_in_group(enemy_group):
		if is_instance_valid(node) and node is UnitActor and not node.is_dead():
			if node.global_position.distance_to(center) <= radius:
				node.take_damage(dmg, attacker_faction, attacker_pantheon, "divine", _team_for_faction(attacker_faction))
				if node.has_method("apply_freeze"):
					node.apply_freeze(freeze_sec)


func _pull_and_damage_enemies(center: Vector3, radius: float, unit_dmg: float, building_dmg: float, enemy_group: String = "faction_enemy", attacker_faction: String = "player", attacker_pantheon: String = "") -> void:
	for node in get_tree().get_nodes_in_group(enemy_group):
		if not is_instance_valid(node):
			continue
		if node.global_position.distance_to(center) <= radius:
			if node is UnitActor and not node.is_dead():
				var pulled: Vector3 = node.global_position.lerp(center, 0.55)
				node.global_position = Vector3(pulled.x, 0.0, pulled.z)
				node.take_damage(unit_dmg, attacker_faction, attacker_pantheon, "divine", _team_for_faction(attacker_faction))
			elif node is BuildingActor and not node.is_dead():
				node.take_damage(building_dmg, attacker_faction, attacker_pantheon, "divine", _team_for_faction(attacker_faction))


func _convert_nearest_enemy(center: Vector3, radius: float, enemy_group: String = "faction_enemy", converter_faction: String = "player", converter_pantheon: String = "") -> void:
	var best: Node = null
	var best_d: float = radius
	for node in get_tree().get_nodes_in_group(enemy_group):
		if is_instance_valid(node) and node is UnitActor and not bool(node.call("is_dead") if node.has_method("is_dead") else false):
			var d: float = node.global_position.distance_to(center)
			if d < best_d:
				best_d = d
				best = node
	if best != null and world != null and world.has_method("spawn_unit"):
		var pos: Vector3 = best.global_position
		var kind: String = (best as UnitActor).unit_kind if best is UnitActor else "hoplite"
		best.call("take_damage", 99999.0, converter_faction, converter_pantheon)
		world.spawn_unit(kind, pos, converter_faction, converter_pantheon)


func _summon_allies(center: Vector3, kind: String, count: int, faction: String = "player", pantheon: String = "") -> void:
	if world == null or not world.has_method("spawn_unit"):
		return
	for i in range(count):
		var ang: float = TAU * float(i) / float(maxi(1, count))
		var off := Vector3(cos(ang) * 2.2, 0.0, sin(ang) * 2.2)
		world.spawn_unit(kind, center + off, faction, pantheon)


# === VFX 3D LEVES PARA ANDROID ===

func _spawn_ring_burst(pos: Vector3, radius: float, col: Color) -> void:
	var torus := TorusMesh.new()
	torus.inner_radius = 0.75
	torus.outer_radius = 1.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var inst := MeshInstance3D.new()
	inst.mesh = torus
	inst.material_override = mat
	inst.position = Vector3(pos.x, 0.22, pos.z)
	add_child(inst)

	var tw := inst.create_tween()
	tw.set_parallel(true)
	tw.tween_property(inst, "scale", Vector3(radius, 1.0, radius), 0.72).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.72)
	tw.chain().tween_callback(inst.queue_free)


func _spawn_sky_beam(pos: Vector3, width: float, col: Color) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = width * 0.55
	cyl.bottom_radius = width
	cyl.height = 24.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 3.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var inst := MeshInstance3D.new()
	inst.mesh = cyl
	inst.material_override = mat
	inst.position = Vector3(pos.x, 12.0, pos.z)
	add_child(inst)

	var tw := inst.create_tween()
	tw.set_parallel(true)
	tw.tween_property(inst, "scale", Vector3(0.12, 1.0, 0.12), 0.55)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.55)
	tw.chain().tween_callback(inst.queue_free)


func _spawn_meteor_impact(pos: Vector3, col: Color) -> void:
	var sph := SphereMesh.new()
	sph.radius = 1.6
	sph.height = 3.2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = Color("#fb923c")
	mat.emission_energy_multiplier = 2.8
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var inst := MeshInstance3D.new()
	inst.mesh = sph
	inst.material_override = mat
	inst.position = Vector3(pos.x + 6.0, 22.0, pos.z - 6.0)
	add_child(inst)

	var tw := inst.create_tween()
	tw.tween_property(inst, "position", Vector3(pos.x, 1.0, pos.z), 0.42).set_ease(Tween.EASE_IN)
	tw.tween_property(inst, "scale", Vector3(3.4, 3.4, 3.4), 0.35)
	tw.tween_callback(inst.queue_free)


func _spawn_vortex_funnel(pos: Vector3, col: Color) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = 3.6
	cyl.bottom_radius = 0.65
	cyl.height = 11.0
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(col.r, col.g, col.b, 0.65)
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.6
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var inst := MeshInstance3D.new()
	inst.mesh = cyl
	inst.material_override = mat
	inst.position = Vector3(pos.x, 5.5, pos.z)
	add_child(inst)

	var tw := inst.create_tween()
	tw.set_parallel(true)
	tw.tween_property(inst, "rotation:y", TAU * 3.0, 1.4)
	tw.tween_property(mat, "albedo_color:a", 0.0, 1.4)
	tw.chain().tween_callback(inst.queue_free)


func _spawn_black_hole_vfx(pos: Vector3, col: Color) -> void:
	var sph := SphereMesh.new()
	sph.radius = 2.4
	sph.height = 4.8
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#0f0720")
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.6
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var inst := MeshInstance3D.new()
	inst.mesh = sph
	inst.material_override = mat
	inst.position = Vector3(pos.x, 2.8, pos.z)
	add_child(inst)

	var tw := inst.create_tween()
	tw.tween_property(inst, "scale", Vector3(2.2, 2.2, 2.2), 0.7)
	tw.tween_property(inst, "scale", Vector3(0.05, 0.05, 0.05), 0.25)
	tw.tween_callback(inst.queue_free)


func _spawn_sky_particles(pos: Vector3, radius: float, col: Color, amount: int) -> void:
	var p := CPUParticles3D.new()
	p.position = Vector3(pos.x, 7.5, pos.z)
	p.amount = amount
	p.lifetime = 1.1
	p.one_shot = true
	p.explosiveness = 0.25
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(radius * 0.55, 0.5, radius * 0.55)
	p.direction = Vector3(0.0, -1.0, 0.0)
	p.initial_velocity_min = 6.0
	p.initial_velocity_max = 10.0
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.18, 0.45, 0.18)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.8
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	p.mesh = mesh
	add_child(p)
	p.emitting = true

	var tw := p.create_tween()
	tw.tween_interval(1.5)
	tw.tween_callback(p.queue_free)


## Raio de Zeus fiel ao AoM original: descarga em zigue-zague do céu, flash de luz e faíscas elétricas.
func _spawn_zeus_lightning_bolt(pos: Vector3, col: Color) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)

	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.96, 1.0)
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 4.5
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var pts: Array[Vector3] = []
	var steps: int = 8
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var y: float = lerpf(28.0, 0.0, t)
		var jitter: float = 0.0 if (i == 0 or i == steps) else 1.8
		pts.append(Vector3(randf_range(-jitter, jitter), y, randf_range(-jitter, jitter)))

	for i in range(steps):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.28
		cyl.height = a.distance_to(b)
		cyl.material = mat
		seg.mesh = cyl
		seg.position = (a + b) * 0.5
		seg.look_at_from_position(seg.position, b, Vector3.FORWARD if absf((b - a).normalized().y) > 0.9 else Vector3.UP)
		seg.rotate_object_local(Vector3.RIGHT, PI * 0.5)
		root.add_child(seg)

	var flash := OmniLight3D.new()
	flash.light_color = Color(0.7, 0.9, 1.0)
	flash.light_energy = 8.0
	flash.omni_range = 18.0
	flash.position = Vector3(0.0, 2.5, 0.0)
	root.add_child(flash)

	var tw := root.create_tween()
	tw.tween_property(flash, "light_energy", 0.0, 0.35)
	tw.parallel().tween_property(root, "scale", Vector3(0.2, 1.0, 0.2), 0.35)
	tw.tween_callback(root.queue_free)


func _spawn_scorch_decal(pos: Vector3, radius: float) -> void:
	var disc := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = 0.05
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.07, 0.06, 0.85)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cyl.material = mat
	disc.mesh = cyl
	disc.position = pos + Vector3(0.0, 0.04, 0.0)
	add_child(disc)
	var tw := disc.create_tween()
	tw.tween_interval(4.0)
	tw.tween_property(mat, "albedo_color:a", 0.0, 1.5)
	tw.tween_callback(disc.queue_free)


func _spawn_quake_fissures(pos: Vector3, radius: float) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.08, 0.05, 0.9)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in range(6):
		var seg := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.45, 0.08, radius * 0.85)
		box.material = mat
		seg.mesh = box
		seg.rotation.y = float(i) * (PI / 3.0) + randf_range(-0.2, 0.2)
		seg.position = Vector3(0.0, 0.05, 0.0)
		root.add_child(seg)
	var tw := root.create_tween()
	tw.tween_interval(3.5)
	tw.tween_property(mat, "albedo_color:a", 0.0, 1.2)
	tw.tween_callback(root.queue_free)


func _apply_unit_aura(pos: Vector3, radius: float, group_name: String, col: Color) -> void:
	for u in get_tree().get_nodes_in_group(group_name):
		if u is Node3D and u.global_position.distance_to(pos) <= radius:
			var ring := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 0.7
			torus.outer_radius = 0.95
			var mat := StandardMaterial3D.new()
			mat.albedo_color = col
			mat.emission_enabled = true
			mat.emission = col
			mat.emission_energy_multiplier = 2.0
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			torus.material = mat
			ring.mesh = torus
			ring.position = Vector3(0.0, 0.15, 0.0)
			u.add_child(ring)
			var tw := ring.create_tween()
			tw.tween_interval(3.0)
			tw.tween_callback(ring.queue_free)


func _attract_fauna_to(pos: Vector3, radius: float) -> void:
	for n in get_tree().get_nodes_in_group("resources"):
		if n is Node3D and n.global_position.distance_to(pos) <= radius:
			var r_kind: String = String(n.get("kind")) if "kind" in n else ""
			if r_kind in ["hunt", "fauna", "deer", "boar", "elk"]:
				var tw := n.create_tween()
				tw.tween_property(n, "global_position", pos + Vector3(randf_range(-3.0, 3.0), 0.0, randf_range(-3.0, 3.0)), 2.5)


func _summon_sentinel_statues(pos: Vector3, caster_faction: String, _pantheon_id: String) -> void:
	for i in range(4):
		var ang: float = float(i) * (PI * 0.5)
		var off := Vector3(cos(ang) * 5.5, 0.0, sin(ang) * 5.5)
		var b := BuildingActor.new()
		b.building_kind = "tower"
		b.faction = caster_faction
		b.position = pos + off
		get_parent().add_child(b)

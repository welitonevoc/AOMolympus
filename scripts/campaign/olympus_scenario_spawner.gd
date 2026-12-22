class_name OlympusScenarioSpawner
extends RefCounted
## Orquestrador de Inicializacao e Spawner de Cenarios do Olympus.
## Converte definicoes de cenarios em configuracoes de partida,
## regras de vitoria, gatilhos de eventos e reforcos no BattleWorld.

static func apply_scenario_to_game_state(scenario_data: Dictionary) -> void:
	if scenario_data.is_empty():
		return
	var scn_id: String = String(scenario_data.get("id", ""))
	GameState.active_campaign_id = scn_id
	GameState.active_pantheon = String(scenario_data.get("pantheon", "greek"))
	GameState.enemy_pantheon = String(scenario_data.get("enemy_pantheon", "greek"))
	GameState.active_biome = String(scenario_data.get("biome", "mediterranean"))
	GameState.ai_difficulty = String(scenario_data.get("difficulty", "normal"))
	GameState.map_seed = int(scenario_data.get("seed", 1101))
	GameState.current_age = int(scenario_data.get("starting_age", 1))
	GameState.age_changed.emit(GameState.current_age)

	# Aplica recursos iniciais customizados do cenario
	var res_dict: Dictionary = scenario_data.get("starting_resources", {})
	if not res_dict.is_empty():
		for k in ["gold", "wood", "food", "favor"]:
			if res_dict.has(k):
				GameState.resources[k] = float(res_dict[k])
		GameState.resources_changed.emit(GameState.resources.duplicate())


static func setup_scenario_in_world(world: Node, scenario_data: Dictionary) -> void:
	if not is_instance_valid(world) or scenario_data.is_empty():
		return

	# 1. Configura Regras de Vitoria
	if world.has_method("get_victory_rules"):
		var vr: OlympusVictoryRules = world.get_victory_rules()
		if is_instance_valid(vr):
			var vrule: String = String(scenario_data.get("victory_rule", "conquest")).to_upper()
			match vrule:
				"WONDER":
					vr.mode = OlympusVictoryRules.VictoryMode.WONDER
					vr.wonder_duration = float(scenario_data.get("wonder_countdown_seconds", 600.0))
				"SUDDEN_DEATH":
					vr.mode = OlympusVictoryRules.VictoryMode.SUDDEN_DEATH
				"REGICIDE":
					vr.mode = OlympusVictoryRules.VictoryMode.REGICIDE
				"LIGHTNING":
					vr.mode = OlympusVictoryRules.VictoryMode.LIGHTNING
				_:
					vr.mode = OlympusVictoryRules.VictoryMode.CONQUEST

	# 2. Configura Gatilhos de Triggers e Dialogos
	if world.has_method("get_trigger_engine"):
		var te: OlympusTriggerEngine = world.get_trigger_engine()
		if is_instance_valid(te):
			var scn_id: String = String(scenario_data.get("id", "mission"))
			# Registra dialogos cronometrados
			var dialogues: Array = scenario_data.get("dialogues", [])
			for i in range(dialogues.size()):
				var d: Dictionary = dialogues[i]
				var t_sec: float = float(d.get("time", 3.0))
				var spk: String = String(d.get("speaker", "Arauto do Olimpo"))
				var txt: String = String(d.get("text", ""))
				var cond_diag: Array[Dictionary] = [{"type": "timer_elapsed", "seconds": t_sec}]
				var act_diag: Array[Dictionary] = [{"type": "show_dialogue", "speaker": spk, "title": String(scenario_data.get("title", "Missão")), "text": txt, "duration": 5.5}]
				te.register_trigger(
					"dialogue_%s_%d" % [scn_id, i],
					cond_diag,
					act_diag
				)

			# As três lições oficiais carregam as instruções originais extraídas de
			# aomsp01/02/03.aomscn (data/aom_official/tutorial_instructions.json).
			if scn_id.begins_with("tutorial_") and dialogues.is_empty():
				var tut_lines: Array[String] = _load_tutorial_instructions(scn_id)
				if not tut_lines.is_empty():
					var step_time: float = 2.0
					var tut_title: String = String(scenario_data.get("title", "Tutorial"))
					for idx: int in range(tut_lines.size()):
						te.register_trigger(
							"tutorial_step_%s_%d" % [scn_id, idx],
							[{"type": "timer_elapsed", "seconds": step_time}],
							[{"type": "show_dialogue", "speaker": "Tutorial AoM", "title": tut_title, "text": tut_lines[idx], "duration": 7.0}]
						)
						step_time += 8.0
					print("[AoM Tutorial] %d instrucoes registradas no TriggerEngine (%s)" % [tut_lines.size(), scn_id])
				else:
					var tutorial_text: String = String(scenario_data.get("briefing", ""))
					if not tutorial_text.is_empty():
						te.register_trigger(
							"tutorial_intro_" + scn_id,
							[{"type": "timer_elapsed", "seconds": 2.0}],
							[{"type": "show_dialogue", "speaker": "Narrador", "title": String(scenario_data.get("title", "Tutorial")), "text": tutorial_text, "duration": 7.0}]
						)
				var official_cuts: Variant = Engine.get_meta("aom_tutorial_camera_cuts", [])
				if official_cuts is Array and not (official_cuts as Array).is_empty():
					var first_cut: Variant = (official_cuts as Array)[0]
					if first_cut is Array and (first_cut as Array).size() >= 2:
						var target: Array = (first_cut as Array)[0]
						if target.size() >= 3:
							te.register_trigger("tutorial_camera_" + scn_id, [{"type": "timer_elapsed", "seconds": 0.5}], [{"type": "camera_pan", "target_position": Vector3(float(target[0]), float(target[1]), float(target[2])), "duration": 2.0}])

			# Registra reforcos
			var reinforcements: Array = scenario_data.get("reinforcements", [])
			for j in range(reinforcements.size()):
				var rf: Dictionary = reinforcements[j]
				var trig_type: String = String(rf.get("trigger", "age_2"))
				var conditions: Array[Dictionary] = []
				if trig_type == "age_2":
					conditions.append({"type": "age_reached", "age": 2})
				elif trig_type == "age_3":
					conditions.append({"type": "age_reached", "age": 3})
				else:
					conditions.append({"type": "timer_elapsed", "seconds": 120.0})

				var actions: Array[Dictionary] = [
					{
						"type": "show_dialogue",
						"speaker": String(scenario_data.get("speaker", "Aliados")),
						"title": "Reforços Chegaram",
						"text": "Batalhões e provisões divinas juntaram-se ao nosso acampamento!",
						"duration": 5.0
					},
					{
						"type": "grant_resources",
						"resources": {
							"gold": float(rf.get("gold", 150.0)),
							"favor": float(rf.get("favor", 20.0))
						}
					}
				]
				# Usa a tropa e a quantidade declaradas pelo cenário.
				var unit_kind: String = String(rf.get("unit_type", ""))
				var unit_count: int = int(rf.get("count", 0))
				if not unit_kind.is_empty() and unit_count > 0:
					var spawn_pos: Vector3 = world.get("player_base_pos")
					actions.append({
						"type": "spawn_reinforcements",
						"faction": "player",
						"pantheon": String(scenario_data.get("pantheon", "greek")),
						"unit_kind": unit_kind,
						"count": unit_count,
						"position": spawn_pos
					})
				te.register_trigger("reinforce_%s_%d" % [scn_id, j], conditions, actions)


static func _load_tutorial_instructions(tutorial_id: String) -> Array[String]:
	var out: Array[String] = []
	const PATH: String = "res://data/aom_official/tutorial_instructions.json"
	if not FileAccess.file_exists(PATH):
		return out
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return out
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return out
	var entry: Variant = (parsed as Dictionary).get(tutorial_id, {})
	if not (entry is Dictionary):
		return out
	var arr: Variant = (entry as Dictionary).get("instructions", [])
	if not (arr is Array):
		return out
	for item: Variant in (arr as Array):
		var s: String = String(item).strip_edges()
		if not s.is_empty():
			out.append(s)
	return out

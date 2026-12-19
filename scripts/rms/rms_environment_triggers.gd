class_name RmsEnvironmentTriggers
extends Node
## Executa os gatilhos ambientais de Nomad e Tundra criados pelo RMS original.

var _triggers: Array[Dictionary] = []
var _activation_times: Dictionary = {}
var _elapsed: float = 0.0
var _terrain_root: Node3D


func configure(definitions: Array, terrain_root: Node3D) -> void:
	_triggers.clear()
	_activation_times.clear()
	_elapsed = 0.0
	_terrain_root = terrain_root
	for definition in definitions:
		var trigger: Dictionary = definition
		_triggers.append(trigger.duplicate(true))
	for idx in range(_triggers.size()):
		_activation_times[idx] = 0.0


func _process(delta: float) -> void:
	if not GameState.match_started or not GameState.match_result.is_empty():
		return
	_elapsed += delta
	for idx in range(_triggers.size()):
		var trigger: Dictionary = _triggers[idx]
		if not bool(trigger.get("active", false)) or not _conditions_met(trigger, idx):
			continue
		if not bool(trigger.get("loop", false)):
			trigger["active"] = false
		else:
			_activation_times[idx] = _elapsed
		for effect in trigger.get("effects", []):
			_apply_effect(effect)


func _conditions_met(trigger: Dictionary, idx: int) -> bool:
	for condition in trigger.get("conditions", []):
		if String(condition.get("type", "")) != "Timer":
			return false
		var params: Dictionary = condition.get("params", {})
		if _elapsed - float(_activation_times.get(idx, 0.0)) < float(params.get("Param1", "0")):
			return false
	return true


func _apply_effect(effect: Dictionary) -> void:
	var params: Dictionary = effect.get("params", {})
	match String(effect.get("type", "")):
		"Fire Event":
			var event_id: int = int(params.get("EventID", "-1"))
			if event_id >= 0 and event_id < _triggers.size():
				_triggers[event_id]["active"] = true
				_activation_times[event_id] = _elapsed
		"Set Lighting":
			OlympusAtmosphereDirector.set_lighting_set(String(params.get("SetName", "Default")), float(params.get("FadeTime", "0")))
		"Set Tech Status":
			# Neste RTS, a árvore pesquisável representa o jogador local (ID RMS 1).
			# O RMS já avaliou cultura/civilização ao criar cada efeito.
			var tech_id: int = int(params.get("TechID", "-1"))
			var tech_status: int = int(params.get("Status", "-1"))
			if int(params.get("PlayerID", "-1")) == 1:
				TechTree.set_map_tech_status(tech_id, tech_status)
			# Nomad ativa o efeito Build TC faster (4x WorkRate no XML de dados local).
			# O efeito RMS é aplicado a todos os jogadores, inclusive a IA.
			if tech_id == 386 and tech_status == 4:
				GameState.nomad_tc_build_work_rate = 4.0
		"Render Snow":
			var snow := _terrain_root.get_node_or_null("TundraSnowParticles") as CPUParticles3D
			if snow != null:
				var percent: float = clampf(float(params.get("Percent", "0")), 0.0, 1.0)
				snow.emitting = percent > 0.0
				if percent > 0.0:
					snow.amount = maxi(1, int(round(160.0 * percent)))
		"Invoke God Power":
			if String(params.get("PowerName", "")).to_lower() == "cease fire nomad":
				GameState.nomad_ceasefire_timer = 60.0
		"Send Chat":
			if String(params.get("Message", "")) == "{22556}":
				GameState.notify("Nômade: cessar-fogo ativo por 60 segundos.", false)

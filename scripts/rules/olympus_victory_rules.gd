class_name OlympusVictoryRules
extends Node
## Motor de Regras e Condicoes de Vitoria do Age of Mythology: Olympus.
## Inspirado nas especificacoes originais de scripts XS do AoM:
## - basicvcnomain.xs (BasicVC1: Conquista Militar; BasicVC2: verifica conquista; checkWonderVictory: 600s)
## - rmsuddendeathvc.xs (lostCitadel: Morte Subita por perda do Centro da Vila)

signal wonder_countdown_started(faction: String, duration_seconds: float)
signal wonder_countdown_updated(faction: String, remaining_seconds: float)
signal wonder_countdown_cancelled(faction: String, reason: String)
signal victory_evaluated(mode: String, winner_faction: String, reason: String)

enum VictoryMode {
	CONQUEST,      ## Aniquilacao total de centros urbanos e forcas militares
	SUDDEN_DEATH,  ## Sem assentamentos por 150 segundos encerra a partida
	WONDER,        ## Construir e defender Maravilha por 600 segundos
	LIGHTNING,     ## Conquista acelerada
	REGICIDE,      ## Perda do heroi/rei encerra a partida
	SUPREMACY      ## Conquista, Maravilha ou controle dos assentamentos
}

const SETTLEMENT_COUNTDOWN: float = 120.0 # extraido/trigger2/basicvcnomain.xs
const WONDER_DEFAULT_COUNTDOWN: float = 600.0  ## 10 minutos classicos do AoM
const GRACE_PERIOD_SECONDS: float = 10.0       ## 10s iniciais de carencia (como no AoM XS)
const SUDDEN_DEATH_RECOVERY_SECONDS: float = 150.0

@export var mode: VictoryMode = VictoryMode.CONQUEST
@export var grace_period: float = GRACE_PERIOD_SECONDS
@export var wonder_duration: float = WONDER_DEFAULT_COUNTDOWN

var _settlement_owner: String = ""
var _settlement_team: int = -1
var _settlement_remaining: float = SETTLEMENT_COUNTDOWN

var _elapsed_match_time: float = 0.0
var _eval_accumulator: float = 0.0
var _wonder_timers: Dictionary = {
	"player": -1.0,
	"enemy": -1.0
}
var _wonder_notified_milestones: Dictionary = {
	"player": {},
	"enemy": {}
}
var _sudden_death_timers: Dictionary = {"player": -1.0, "enemy": -1.0}
var _sudden_death_warned: Dictionary = {"player": false, "enemy": false}


func _ready() -> void:
	_sync_mode_from_gamestate()
	GameState.match_started_signal.connect(_on_match_started)


func _sync_mode_from_gamestate() -> void:
	match GameState.victory_condition.to_lower():
		"supremacy":
			mode = VictoryMode.SUPREMACY
		"sudden_death":
			mode = VictoryMode.SUDDEN_DEATH
		"wonder":
			mode = VictoryMode.WONDER
		"lightning":
			mode = VictoryMode.LIGHTNING
		"regicide":
			mode = VictoryMode.REGICIDE
		_:
			mode = VictoryMode.CONQUEST


func _on_match_started(_p: String, _e: String) -> void:
	_sync_mode_from_gamestate()
	_settlement_owner = ""
	_settlement_team = -1
	_settlement_remaining = SETTLEMENT_COUNTDOWN
	_elapsed_match_time = 0.0
	_eval_accumulator = 0.0
	_wonder_timers["player"] = -1.0
	_wonder_timers["enemy"] = -1.0
	_sudden_death_timers["player"] = -1.0
	_sudden_death_timers["enemy"] = -1.0
	_sudden_death_warned["player"] = false
	_sudden_death_warned["enemy"] = false
	_wonder_notified_milestones["player"].clear()
	_wonder_notified_milestones["enemy"].clear()


func _process(delta: float) -> void:
	if not GameState.match_started or not GameState.match_result.is_empty():
		return

	_elapsed_match_time += delta

	# Processa cronometros regressivos de Maravilha (ativo em qualquer modo que permita Maravilha ou modo WONDER)
	if mode in [VictoryMode.SUPREMACY, VictoryMode.LIGHTNING, VictoryMode.WONDER]:
		_process_wonder_timers(delta)
	if mode == VictoryMode.SUDDEN_DEATH:
		_process_sudden_death_timers(delta)

	# Checagem periodica a cada 2.5s (similar ao timer do AoM XS)
	_eval_accumulator += delta
	if _eval_accumulator >= 2.5:
		_eval_accumulator = 0.0
		if _elapsed_match_time >= grace_period:
			evaluate_victory_conditions()
			if GameState.match_result.is_empty() and mode in [VictoryMode.SUPREMACY, VictoryMode.LIGHTNING]:
				_evaluate_settlement_control()
	if not _settlement_owner.is_empty() and GameState.match_result.is_empty():
		_settlement_remaining = maxf(0.0, _settlement_remaining - delta)
		if _settlement_remaining <= 0.0:
			_evaluate_settlement_control()
			if not _settlement_owner.is_empty():
				victory_evaluated.emit(GameState.victory_condition, _settlement_owner, "Controle dos assentamentos por 120 segundos")
				GameState.finish_match("victory" if _settlement_owner == "player" else "defeat")


## Inicia a contagem de protecao da Maravilha quando concluida
func register_wonder_built(faction: String) -> void:
	if mode not in [VictoryMode.SUPREMACY, VictoryMode.LIGHTNING, VictoryMode.WONDER]:
		return
	_wonder_timers[faction] = wonder_duration
	_wonder_notified_milestones[faction].clear()
	wonder_countdown_started.emit(faction, wonder_duration)

	var msg: String = ""
	if faction == "player":
		msg = "🏛️ MARAVILHA DO OLIMPO ERGUIDA! Defenda-a por %d minutos para alcançar a Vitória Divina!" % int(wonder_duration / 60.0)
	else:
		msg = "⚠️ O INIMIGO ERGUEU UMA MARAVILHA! Destrua-a em menos de %d minutos antes que eles vençam!" % int(wonder_duration / 60.0)

	GameState.notify(msg, faction != "player")


## Cancela a contagem regressiva caso a Maravilha seja derrubada
func register_wonder_destroyed(faction: String) -> void:
	if float(_wonder_timers.get(faction, -1.0)) > 0.0:
		_wonder_timers[faction] = -1.0
		_wonder_notified_milestones[faction].clear()
		wonder_countdown_cancelled.emit(faction, "Maravilha foi destruida")

		if faction == "player":
			GameState.notify("❌ Sua Maravilha foi destruída! A contagem de Vitória Divina foi cancelada.", true)
		else:
			GameState.notify("⚔️ Maravilha inimiga obliterada! A ameaça da Vitória Divina foi frustrada.", false)


## Avalia destruicao de edifícios (em especial Centros Urbanos em Morte Subita)
func register_building_destroyed(building: BuildingActor) -> void:
	if not is_instance_valid(building):
		return

	if building.building_kind == "wonder":
		register_wonder_destroyed(building.faction)
		return

	if building.building_kind == "town_center":
		if mode == VictoryMode.SUDDEN_DEATH:
			_update_sudden_death_faction(building.faction)


func _process_sudden_death_timers(delta: float) -> void:
	for faction in ["player", "enemy"]:
		_update_sudden_death_faction(faction)
		var remaining: float = float(_sudden_death_timers[faction])
		if remaining < 0.0:
			continue
		remaining = maxf(0.0, remaining - delta)
		_sudden_death_timers[faction] = remaining
		if remaining <= 30.0 and not bool(_sudden_death_warned[faction]):
			_sudden_death_warned[faction] = true
			GameState.notify("Morte Súbita: %s tem 30 segundos para recuperar um assentamento." % ("você" if faction == "player" else "o inimigo"), faction == "player")
		if remaining <= 0.0:
			var winner: String = "enemy" if faction == "player" else "player"
			victory_evaluated.emit("sudden_death", winner, "Sem assentamento por 150 segundos")
			GameState.finish_match("defeat" if faction == "player" else "victory")
			return


func _update_sudden_death_faction(faction: String) -> void:
	var group_name: String = "player_town_centers" if faction == "player" else "enemy_town_centers"
	var has_center: bool = false
	for tc in get_tree().get_nodes_in_group(group_name):
		if is_instance_valid(tc) and not tc.is_queued_for_deletion() and tc is BuildingActor and not tc.is_dead():
			has_center = true
			break
	if has_center:
		if float(_sudden_death_timers[faction]) >= 0.0:
			GameState.notify("Assentamento recuperado. Contagem cancelada.", faction == "player")
		_sudden_death_timers[faction] = -1.0
		_sudden_death_warned[faction] = false
	elif float(_sudden_death_timers[faction]) < 0.0:
		_sudden_death_timers[faction] = SUDDEN_DEATH_RECOVERY_SECONDS
		_sudden_death_warned[faction] = false
		GameState.notify("Morte Súbita: %s tem 2min30s para recuperar um assentamento." % ("você" if faction == "player" else "o inimigo"), faction == "player")


func _process_wonder_timers(delta: float) -> void:
	for faction in ["player", "enemy"]:
		var rem: float = float(_wonder_timers.get(faction, -1.0))
		if rem > 0.0:
			rem = maxf(0.0, rem - delta)
			_wonder_timers[faction] = rem
			wonder_countdown_updated.emit(faction, rem)

			_check_wonder_milestones(faction, rem)

			if rem <= 0.0:
				_wonder_timers[faction] = -1.0
				_handle_wonder_victory(faction)


func _check_wonder_milestones(faction: String, remaining: float) -> void:
	var milestones: Array[int] = [300, 120, 60, 30, 10]
	var dict: Dictionary = _wonder_notified_milestones[faction]
	var rem_int: int = int(ceil(remaining))

	for m in milestones:
		# Dispara apenas quando o tempo estiver dentro de uma janela de 3s do marco para evitar cascata em restores
		if rem_int <= m and rem_int >= m - 3 and not dict.has(m):
			dict[m] = true
			var time_str: String = ""
			if m >= 60:
				time_str = "%d minuto%s" % [m / 60, "s" if m > 60 else ""]
			else:
				time_str = "%d segundos" % m

			if faction == "player":
				GameState.notify("⏳ Vitória da Maravilha em %s! Mantenha a defesa!" % time_str, false)
			else:
				GameState.notify("🚨 ATENÇÃO: Maravilha inimiga alcançará a vitória em %s!" % time_str, true)


func _handle_wonder_victory(winner_faction: String) -> void:
	if winner_faction == "player":
		victory_evaluated.emit("wonder", "player", "Maravilha defendida por 600 segundos")
		GameState.notify("🌟 VITÓRIA DIVINA! A Maravilha do Olimpo ascendeu aos céus!", false)
		GameState.finish_match("victory")
	else:
		victory_evaluated.emit("wonder", "enemy", "Maravilha inimiga resistiu por 600 segundos")
		GameState.notify("🌑 DERROTA: A Maravilha inimiga completou seu ritual divino!", true)
		GameState.finish_match("defeat")


## Checagem geral de conquista militar (BasicVC1)
func evaluate_victory_conditions() -> void:
	if not GameState.match_started or not GameState.match_result.is_empty():
		return

	# Checa condicao militar geral
	var player_has_victory_units: bool = _faction_has_vital_entities("player")
	var enemy_has_victory_units: bool = _faction_has_vital_entities("enemy")

	if not enemy_has_victory_units and player_has_victory_units:
		victory_evaluated.emit("conquest", "player", "Inimigo sem forcas militares ou centros urbanos")
		GameState.notify("⚔️ CONQUISTA: Todas as forças inimigas foram aniquiladas!", false)
		GameState.finish_match("victory")
	elif not player_has_victory_units and enemy_has_victory_units:
		victory_evaluated.emit("conquest", "enemy", "Jogador sem forcas militares ou centros urbanos")
		GameState.notify("💀 DERROTA: Todas as suas forças e colônias sucumbiram!", true)
		GameState.finish_match("defeat")


func _faction_has_vital_entities(faction: String) -> bool:
	# No AoM XS: cUnitTypeLogicalTypeNeededForVictory engloba Town Centers, Aldeoes e Militares
	var tc_group: String = "player_town_centers" if faction == "player" else "enemy_town_centers"
	for tc in get_tree().get_nodes_in_group(tc_group):
		if is_instance_valid(tc) and not (tc is BuildingActor and tc.is_queued_for_deletion()):
			return true

	# Checa unidades vivas
	for unit in get_tree().get_nodes_in_group("faction_" + faction):
		if is_instance_valid(unit) and unit is UnitActor and not unit.is_dead():
			return true

	return false


func get_wonder_remaining_time(faction: String) -> float:
	return float(_wonder_timers.get(faction, -1.0))


func _evaluate_settlement_control() -> void:
	var owner: String = ""
	var owner_team: int = -1
	var sites: Array[Node] = get_tree().get_nodes_in_group("victory_settlement_sites")
	for site: Node in sites:
		var center: BuildingActor = site.get_meta("occupying_center", null) as BuildingActor
		if not is_instance_valid(center) or center.is_queued_for_deletion() or center.is_dead() or not center.is_constructed:
			owner = ""
			break
		if owner.is_empty():
			owner = center.faction
			owner_team = int(center.get_meta("team_id", 1 if owner == "player" else 2))
		elif owner != center.faction or owner_team != int(center.get_meta("team_id", owner_team)):
			owner = ""
			owner_team = -1
			break
	if sites.is_empty():
		owner = ""
		owner_team = -1
	if owner != _settlement_owner or owner_team != _settlement_team:
		if not _settlement_owner.is_empty():
			GameState.notify("Controle dos assentamentos perdido. Contagem cancelada.", true)
		_settlement_owner = owner
		_settlement_team = owner_team
		_settlement_remaining = SETTLEMENT_COUNTDOWN
		if not owner.is_empty():
			GameState.notify("%s controla todos os assentamentos. Vitória em 120 segundos." % ("Você" if owner == "player" else "O inimigo"), owner != "player")

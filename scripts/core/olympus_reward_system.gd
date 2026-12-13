class_name OlympusRewardSystem
extends RefCounted
## Catalogo e regras do sistema moderno de recompensas "Favor do Olimpo"
## (Tributo Diario de 7 dias, Oraculos Diarios, Conquistas Miticas,
## Maestria por Panteao e Tesouro de Cosmeticos desbloqueaveis por Ambrosia).

const DAILY_TRIBUTES: Array[Dictionary] = [
	{"day": 1, "name": "Oferenda de Apolo", "ambrosia": 50, "xp": 100, "bonus_item": ""},
	{"day": 2, "name": "Bencao de Hermes", "ambrosia": 75, "xp": 125, "bonus_item": ""},
	{"day": 3, "name": "Forja de Hefesto", "ambrosia": 100, "xp": 150, "bonus_item": ""},
	{"day": 4, "name": "Sabedoria de Atena", "ambrosia": 125, "xp": 200, "bonus_item": ""},
	{"day": 5, "name": "Furia de Ares", "ambrosia": 150, "xp": 250, "bonus_item": ""},
	{"day": 6, "name": "Tempestade de Poseidon", "ambrosia": 200, "xp": 300, "bonus_item": ""},
	{"day": 7, "name": "Coroa do Olimpo", "ambrosia": 350, "xp": 500, "bonus_item": "title_chosen_of_gods"},
]

const DAILY_QUEST_POOL: Array[Dictionary] = [
	{"id": "dq_win_1", "title": "Vitoria Gloriosa", "desc": "Venca 1 batalha em qualquer modo.", "metric": "wins", "target": 1, "ambrosia": 80, "xp": 150},
	{"id": "dq_play_2", "title": "Chamado as Armas", "desc": "Complete 2 partidas (vitoria ou derrota).", "metric": "played", "target": 2, "ambrosia": 70, "xp": 140},
	{"id": "dq_powers_2", "title": "Vontade Divina", "desc": "Invoque 2 Poderes Divinos em batalha.", "metric": "powers", "target": 2, "ambrosia": 90, "xp": 160},
	{"id": "dq_tc_1", "title": "Expansao Territorial", "desc": "Funde 1 Centro Urbano em um Assentamento Neutro.", "metric": "settlements", "target": 1, "ambrosia": 100, "xp": 180},
	{"id": "dq_wonder_or_conq", "title": "Dominio Absoluto", "desc": "Conquiste 1 vitoria por Conquista ou Maravilha.", "metric": "wins", "target": 1, "ambrosia": 85, "xp": 170},
	{"id": "dq_titan", "title": "Sombra do Tita", "desc": "Convoque 1 Tita ou use 3 Poderes Divinos.", "metric": "powers", "target": 3, "ambrosia": 120, "xp": 220},
]

const ACHIEVEMENTS: Array[Dictionary] = [
	{"id": "ach_first_win", "title": "Primeiro Sangue", "desc": "Conquiste sua 1a vitoria.", "metric": "battles_won", "target": 1, "ambrosia": 100, "xp": 200},
	{"id": "ach_conqueror", "title": "Conquistador do Olimpo", "desc": "Venca 5 batalhas por Conquista.", "metric": "conquest_victories", "target": 5, "ambrosia": 250, "xp": 450},
	{"id": "ach_wonder", "title": "Arquiteto da Maravilha", "desc": "Venca 1 partida construindo uma Maravilha.", "metric": "wonder_victories", "target": 1, "ambrosia": 200, "xp": 400},
	{"id": "ach_powers_10", "title": "Ira dos Deuses", "desc": "Invoque 10 Poderes Divinos.", "metric": "god_powers_cast", "target": 10, "ambrosia": 180, "xp": 350},
	{"id": "ach_titan_1", "title": "Despertar do Tita", "desc": "Convoque seu primeiro Tita.", "metric": "titans_summoned", "target": 1, "ambrosia": 250, "xp": 500},
	{"id": "ach_four_pantheons", "title": "Senhor dos Panteoes", "desc": "Venca ao menos 1 partida com 4 panteoes distintos.", "metric": "unique_pantheon_wins", "target": 4, "ambrosia": 350, "xp": 600},
	{"id": "ach_elo_1200", "title": "Lenda Estrategica", "desc": "Atinja 1200 pontos de ELO.", "metric": "elo_rating", "target": 1200, "ambrosia": 300, "xp": 500},
	{"id": "ach_veteran_10", "title": "Veterano de Guerra", "desc": "Jogue 10 batalhas completas.", "metric": "battles_played", "target": 10, "ambrosia": 200, "xp": 400},
	{"id": "ach_imperial_5", "title": "Expansao Imperial", "desc": "Funde 5 Centros Urbanos em Assentamentos Neutros.", "metric": "settlements_founded", "target": 5, "ambrosia": 220, "xp": 420},
	{"id": "ach_streak_7", "title": "Fiel ao Olimpo", "desc": "Complete um ciclo de 7 dias de Tributo Diario.", "metric": "max_streak", "target": 7, "ambrosia": 300, "xp": 500},
]

const COSMETIC_REWARDS: Array[Dictionary] = [
	{"id": "title_chosen_of_gods", "type": "title", "name": "Escolhido dos Deuses", "value": "Escolhido dos Deuses", "cost": 250, "desc": "Titulo mitico dourado para seu perfil."},
	{"id": "title_son_of_zeus", "type": "title", "name": "Filho de Zeus", "value": "Filho de Zeus", "cost": 180, "desc": "Honraria reservada aos estrategistas gregos."},
	{"id": "title_immortal_pharaoh", "type": "title", "name": "Farao Imortal", "value": "Farao Imortal", "cost": 180, "desc": "Titulo real dos senhores do Nilo."},
	{"id": "title_jarl_valhalla", "type": "title", "name": "Jarl de Valhalla", "value": "Jarl de Valhalla", "cost": 180, "desc": "Forjado no gelo da Tundra Nordica."},
	{"id": "title_atlantean_warden", "type": "title", "name": "Guardiao de Atlantida", "value": "Guardiao de Atlantida", "cost": 200, "desc": "Protetor das antigas muralhas atlantes."},
	{"id": "title_titan_slayer", "type": "title", "name": "Matador de Titas", "value": "Matador de Titas", "cost": 320, "desc": "Comandante lendario que domina a Era Mitica."},
	{"id": "banner_olympus_gold", "type": "banner", "name": "Estandarte Ouro do Olimpo", "value": "#f59e0b", "cost": 150, "desc": "Cor dourada imperial para seu perfil."},
	{"id": "banner_styx_crimson", "type": "banner", "name": "Estandarte Rubro do Erebo", "value": "#dc2626", "cost": 200, "desc": "Tonalidade vulcanica das profundezas do Hades."},
]

const MASTERY_RANKS: Array[String] = [
	"Neofito", "Recruta", "Soldado", "Veterano", "Campeao",
	"Estratego", "Arconte", "Heroi Mitico", "Semideus", "Imortal",
]


## Gera 3 Oraculos Diarios deterministicos para a data YYYY-MM-DD.
static func generate_daily_quests_for_date(date_str: String) -> Array[Dictionary]:
	var seed_val: int = date_str.hash()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var indices: Array[int] = []
	for i in range(DAILY_QUEST_POOL.size()):
		indices.append(i)
	# Shuffle deterministico
	for i in range(indices.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: int = indices[i]
		indices[i] = indices[j]
		indices[j] = tmp
	var result: Array[Dictionary] = []
	for k in range(mini(3, indices.size())):
		var base: Dictionary = DAILY_QUEST_POOL[indices[k]].duplicate(true)
		base["progress"] = 0
		base["claimed"] = false
		result.append(base)
	return result


static func get_mastery_info(xp: int) -> Dictionary:
	var lvl: int = clampi(1 + int(xp / 250), 1, MASTERY_RANKS.size())
	var rank_name: String = MASTERY_RANKS[lvl - 1]
	var cur_in_lvl: int = xp % 250 if lvl < MASTERY_RANKS.size() else 250
	return {
		"level": lvl,
		"rank": rank_name,
		"progress": cur_in_lvl,
		"needed": 250,
	}


static func get_cosmetic_by_id(item_id: String) -> Dictionary:
	for item in COSMETIC_REWARDS:
		if String(item.get("id", "")) == item_id:
			return item
	return {}


static func get_achievement_by_id(ach_id: String) -> Dictionary:
	for ach in ACHIEVEMENTS:
		if String(ach.get("id", "")) == ach_id:
			return ach
	return {}

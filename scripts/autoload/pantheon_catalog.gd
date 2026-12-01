extends Node

## Catálogo central de Panteões, Biomas, Dificuldades, Eras, Formações, Posturas,
## Construções e Unidades de Age of Mythology: Olympus.

const PANTHEONS: Dictionary = {
	"greek": {
		"id": "greek",
		"name": "Gregos",
		"deity": "Zeus",
		"deity_slug": "zeus",
		"architecture_label": "Mármore dórico e telhados de terracota",
		"bonus_label": "+100 Ouro inicial, Hoplitas em Falange e Heróis lendários",
		"primary_color": Color("#2563eb"),
		"accent_color": Color("#d4af37"),
		"stone_color": Color("#e5dfd3"),
		"roof_color": Color("#b45334"),
		"starting_bonus": {"food": 0, "wood": 0, "gold": 100, "favor": 15},
		"autonomous_gather": false,
		"can_promote_hero": false,
		"gather_multiplier": 1.0,
	},
	"egyptian": {
		"id": "egyptian",
		"name": "Egípcios",
		"deity": "Ra",
		"deity_slug": "ra",
		"architecture_label": "Pilões de arenito, obeliscos e discos solares",
		"bonus_label": "+120 Alimento inicial, Carros de Guerra e Anubitas",
		"primary_color": Color("#d97706"),
		"accent_color": Color("#1e40af"),
		"stone_color": Color("#d8b982"),
		"roof_color": Color("#c89b3c"),
		"starting_bonus": {"food": 120, "wood": 0, "gold": 0, "favor": 20},
		"autonomous_gather": false,
		"can_promote_hero": false,
		"gather_multiplier": 1.05,
	},
	"norse": {
		"id": "norse",
		"name": "Nórdicos",
		"deity": "Odin",
		"deity_slug": "odin",
		"architecture_label": "Salões de madeira escura, telhados íngremes e runas",
		"bonus_label": "+120 Madeira inicial, Hersirs e Valquírias (Favor em combate)",
		"primary_color": Color("#0d9488"),
		"accent_color": Color("#c0842a"),
		"stone_color": Color("#6d533d"),
		"roof_color": Color("#3b4a54"),
		"starting_bonus": {"food": 0, "wood": 120, "gold": 0, "favor": 15},
		"autonomous_gather": false,
		"can_promote_hero": false,
		"gather_multiplier": 1.0,
	},
	"atlantean": {
		"id": "atlantean",
		"name": "Atlantes",
		"deity": "Cronos",
		"deity_slug": "cronos",
		"architecture_label": "Cúpulas turquesa, mármore marfim e cristais oricalco",
		"bonus_label": "+25 Favor, Cidadãos autônomos e Promoção a Herói em campo",
		"primary_color": Color("#7c3aed"),
		"accent_color": Color("#38bdf8"),
		"stone_color": Color("#e4e7ec"),
		"roof_color": Color("#0ea5a4"),
		"starting_bonus": {"food": 60, "wood": 60, "gold": 0, "favor": 25},
		"autonomous_gather": true,
		"can_promote_hero": true,
		"gather_multiplier": 1.15,
	},
	"chinese": {
		"id": "chinese",
		"name": "Chineses",
		"deity": "Fu Xi",
		"deity_slug": "fu_xi",
		"architecture_label": "Pagodes de jade, pilares carmesim e telhados curvos",
		"bonus_label": "+80 Madeira e +80 Ouro, Chu-Ko-Nu e Imortais",
		"primary_color": Color("#dc2626"),
		"accent_color": Color("#10b981"),
		"stone_color": Color("#dcd5c7"),
		"roof_color": Color("#1d6f5f"),
		"starting_bonus": {"food": 0, "wood": 80, "gold": 80, "favor": 15},
		"autonomous_gather": false,
		"can_promote_hero": false,
		"gather_multiplier": 1.0,
	},
}

const BIOMES: Dictionary = {
	"mediterranean": {
		"id": "mediterranean",
		"name": "Mediterrâneo",
		"meters": 220.0,
		"terrain": "grassland",
		"climate": "temperate",
	},
	"egypt": {
		"id": "egypt",
		"name": "Egito",
		"meters": 200.0,
		"terrain": "desert",
		"climate": "hot",
	},
	"greece": {
		"id": "greece",
		"name": "Grécia",
		"meters": 220.0,
		"terrain": "grassland",
		"climate": "temperate",
	},
	"norse": {
		"id": "norse",
		"name": "Nórdico",
		"meters": 240.0,
		"terrain": "tundra",
		"climate": "cold",
	},
	"atlantis": {
		"id": "atlantis",
		"name": "Atlântida",
		"meters": 260.0,
		"terrain": "island",
		"climate": "temperate",
	},
	"olympus": {
		"id": "olympus",
		"name": "Olimpo",
		"meters": 280.0,
		"terrain": "mountain",
		"climate": "temperate",
	},
	"underworld": {
		"id": "underworld",
		"name": "Submundo",
		"meters": 200.0,
		"terrain": "volcanic",
		"climate": "hot",
	},
}

const MAP_SIZES: Dictionary = {
	"small": {"meters": 160.0, "name": "Pequeno"},
	"standard": {"meters": 220.0, "name": "Padrão"},
	"large": {"meters": 300.0, "name": "Grande"},
}

const AI_DIFFICULTIES: Dictionary = {
	"easy": {"name": "Fácil", "multiplier": 0.8},
	"normal": {"name": "Normal", "multiplier": 1.0},
	"hard": {"name": "Difícil", "multiplier": 1.2},
	"extreme": {"name": "Extremo", "multiplier": 1.5},
}

const FORMATIONS: Dictionary = {
	"box": {"name": "Caixa", "description": "Formação compacta em caixa"},
	"line": {"name": "Linha", "description": "Formação em linha de frente"},
	"column": {"name": "Coluna", "description": "Formação em coluna estreita"},
	"wedge": {"name": "Cuina", "description": "Formação em cuina de ataque"},
	"defensive": {"name": "Defensiva", "description": "Formação defensiva cerrada"},
}

const STANCES: Dictionary = {
	"aggressive": {"name": "Agressiva", "description": "Ataca à vista, persegue inimigos"},
	"defensive": {"name": "Defensiva", "description": "Ataca apenas se atacado"},
	"passive": {"name": "Passiva", "description": "Não ataca, apenas se move"},
}

const DIVINE_MAX_MAJORS_PER_PANTHEON: int = 1
const DIVINE_MAX_MINORS_PER_PANTHEON: int = 2
const DIVINE_MIN_AGE: int = 5

func _ready() -> void:
	print("[PantheonCatalog] Carregado com %d panteões" % PANTHEONS.size())

func get_pantheon(pantheon_id: String) -> Dictionary:
	return PANTHEONS.get(pantheon_id, {})

func get_pantheons() -> Dictionary:
	return PANTHEONS.duplicate()

func get_biome(biome_id: String) -> Dictionary:
	return BIOMES.get(biome_id, {})

func get_map_size(size_id: String) -> Dictionary:
	return MAP_SIZES.get(size_id, MAP_SIZES["standard"])

func get_ai_difficulty(difficulty_id: String) -> Dictionary:
	return AI_DIFFICULTIES.get(difficulty_id, AI_DIFFICULTIES["normal"])

func get_formation(formation_id: String) -> Dictionary:
	return FORMATIONS.get(formation_id, {})

func get_stance(stance_id: String) -> Dictionary:
	return STANCES.get(stance_id, {})

func get_age_name(age: int) -> String:
	match age:
		1: return "Idade Arcaica"
		2: return "Idade Clássica"
		3: return "Idade Heroica"
		4: return "Idade Mítica"
		5: return "Era dos Deuses"
		_: return "Idade Desconhecida"

func get_unit_spec(pantheon: String, unit_kind: String) -> Dictionary:
	var base: Dictionary = {
		"role": "unit",
		"display_name": unit_kind,
		"hp": 100.0,
		"attack": 10.0,
		"armor": 0.1,
		"range": 1.5,
		"cooldown": 1.5,
		"speed": 5.0,
		"ranged": false,
		"projectile": "arrow",
		"pop": 1,
		"vision_radius": 13.0,
	}
	return base

func get_building_spec(building_kind: String) -> Dictionary:
	var base: Dictionary = {
		"build_time": 10.0,
		"footprint": 3.0,
		"vision_radius": 14.0,
	}
	return base

func get_building_max_hp(building_kind: String, age_tier: int) -> int:
	return 1000 * age_tier

func get_age_cost(age: int) -> Dictionary:
	var costs: Dictionary = {
		2: {"food": 500, "wood": 500, "gold": 500, "favor": 0},
		3: {"food": 1000, "wood": 1000, "gold": 1000, "favor": 0},
		4: {"food": 2000, "wood": 2000, "gold": 2000, "favor": 0},
		5: {"food": 4000, "wood": 4000, "gold": 4000, "favor": 1000},
	}
	return costs.get(age, {"food": 0, "wood": 0, "gold": 0, "favor": 0})

func get_age_advance_time(age: int) -> float:
	var times: Dictionary = {
		2: 60.0,
		3: 90.0,
		4: 120.0,
		5: 180.0,
	}
	return times.get(age, 60.0)

func format_cost(cost: Dictionary) -> String:
	var parts: Array = []
	for key in cost.keys():
		var res_name: String = key.upper()
		var amount: int = int(cost[key])
		parts.append("%s %d" % [res_name, amount])
	var result: String = ""
	for i in range(parts.size()):
		if i > 0:
			result += ", "
		result += parts[i]
	return result

func _pick_rival_pantheon(player_pantheon: String) -> String:
	var pantheons: Array = PANTHEONS.keys()
	var available: Array = []
	for p in pantheons:
		if p != player_pantheon:
			available.append(p)
	if available.size() > 0:
		return available[randi() % available.size()]
	return player_pantheon

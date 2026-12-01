class_name GameConfigResource
extends Resource

# Recursos iniciais
@export var starting_wood: int = 300
@export var starting_food: int = 250
@export var starting_gold: int = 100

# Mercado e comércio
@export var market_trade_factor: float = 0.30
@export var market_cost_delta_buy: int = 2
@export var market_cost_delta_sell: int = 2
@export var market_cost_min: int = 26
@export var market_cost_max: int = 200
@export var tribute_penalty: float = 0.10
@export var trade_bonus_ally: float = 1.2
@export var trade_bonus_enemy: float = 2.0
@export var trade_bonus_neutral: float = 2.0
@export var min_trade_distance: float = 30.0

# Construção
@export var build_efficiency: float = 0.30
@export var build_efficiency_egyptian: float = 0.375
@export var foundation_damage_factor: float = 1.8
@export var upgrade_damage_factor: float = 0.18
@export var ship_foundation_damage_factor: float = 0.2
@export var repair_factor: float = 0.5

# Heróis e morte
@export var hero_death_recover_time: float = 10.0
@export var hero_death_search_radius: float = 12.0
@export var healable_death_recover_time: float = 45.0

# Religião / Favor (Gregos)
@export var prayer_efficiency_linear_penalty: float = 0.15
@export var prayer_efficiency_exp_scale: float = 0.005
@export var prayer_efficiency_exp_base: int = 60
@export var prayer_efficiency_exponent: float = 0.01
@export var min_prayer_efficiency: float = 0.30

# Regeneração (Odin / Gaia)
@export var regeneration_rate: float = 0.08
@export var regeneration_rate_gaia: float = 1.0

# God Powers / Deathmatch
@export var deathmatch_base_gp_time: int = 120
@export var deathmatch_age_gp_time: int = 80
@export var gp_shield_radius: float = 50.0
@export var gp_recharge_speed_multiplier: float = 1.0

# Vídeo / Resolução
@export var video_width: int = 1024
@export var video_height: int = 768
@export var limit_pitch: float = 45.0
@export var max_zoom: float = 100.0
@export var min_zoom: float = 50.0

# Som
@export var sound_on: bool = true
@export var music_volume: float = 0.50
@export var music_on: bool = true

# Debug / Interface
@export var developer: bool = false
@export var experimental_ui: bool = false
@export var translucent_ui: bool = false
@export var debug_ui_gadgets: bool = false
@export var show_command_queue: bool = false
@export var validate_checksum: bool = false
@export var debug_random_maps: bool = false

# Métodos
func get_prayer_efficiency(prayers_count: int) -> float:
	var a := prayer_efficiency_linear_penalty
	var b := prayer_efficiency_exp_scale
	var c := prayer_efficiency_exp_base
	var d := prayer_efficiency_exponent
	var n := float(prayers_count)
	var eff := 1.0 - (a * n) - (b * pow(c, 1.0 + (d * n)))
	return clamp(eff, min_prayer_efficiency, 1.0)

func get_build_efficiency(civilization: String) -> float:
	if civilization == "egyptian":
		return build_efficiency_egyptian
	return build_efficiency

func get_trade_bonus(relation: String) -> float:
	match relation:
		"ally": return trade_bonus_ally
		"enemy": return trade_bonus_enemy
		"neutral": return trade_bonus_neutral
		_: return trade_bonus_neutral

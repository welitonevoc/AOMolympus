class_name GameConfigLoader
extends RefCounted

func load_from_file(path: String) -> GameConfigResource:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("[GameConfigLoader] Não foi possível abrir: " + path)
		return GameConfigResource.new()

	var config := GameConfigResource.new()

	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line.is_empty() or line[0] == "/" or line[0] == "#" or line[0] == ";":
			continue

		var parts := line.split("=", true)
		if parts.size() < 2:
			continue

		var key := parts[0].strip_edges()
		var value := parts[1].strip_edges()
		_set_config_field(config, key, value)

	file.close()
	print("[GameConfigLoader] Carregado: " + path)
	return config

func _set_config_field(config: GameConfigResource, key: String, value: String):
	match key:
		# Recursos iniciais
		"wood": config.starting_wood = value.to_int()
		"food": config.starting_food = value.to_int()
		"gold": config.starting_gold = value.to_int()

		# Mercado
		"marketTradeFactor": config.market_trade_factor = value.to_float()
		"marketCostDeltaBuy": config.market_cost_delta_buy = value.to_int()
		"marketCostDeltaSell": config.market_cost_delta_sell = value.to_int()
		"marketCostMin": config.market_cost_min = value.to_int()
		"marketCostMax": config.market_cost_max = value.to_int()
		"tributePenalty": config.tribute_penalty = value.to_float()
		"tradeBonusAlly": config.trade_bonus_ally = value.to_float()
		"tradeBonusEnemy": config.trade_bonus_enemy = value.to_float()
		"tradeBonusNeutral": config.trade_bonus_neutral = value.to_float()
		"minTradeDistance": config.min_trade_distance = value.to_float()

		# Construção
		"buildEfficiency": config.build_efficiency = value.to_float()
		"buildEfficiency-egyptian": config.build_efficiency_egyptian = value.to_float()
		"FoundationDamageFactor": config.foundation_damage_factor = value.to_float()
		"upgradeDamageFactor": config.upgrade_damage_factor = value.to_float()
		"shipFoundationDamageFactor": config.ship_foundation_damage_factor = value.to_float()
		"RepairFactor": config.repair_factor = value.to_float()

		# Heróis
		"HeroDeathRecoverTime": config.hero_death_recover_time = value.to_float()
		"HeroDeathSearchRadius": config.hero_death_search_radius = value.to_float()
		"HealableDeathRecoverTime": config.healable_death_recover_time = value.to_float()

		# Oração / Favor (Gregos)
		"PrayerEfficiencyLinearPenalty": config.prayer_efficiency_linear_penalty = value.to_float()
		"PrayerEfficiencyExpScale": config.prayer_efficiency_exp_scale = value.to_float()
		"PrayerEffeciencyExpBase": config.prayer_efficiency_exp_base = value.to_int()
		"PrayerEfficiencyExponent": config.prayer_efficiency_exponent = value.to_float()
		"minPrayerEfficiency": config.min_prayer_efficiency = value.to_float()

		# Regeneração (Odin / Gaia)
		"RegenerationRate": config.regeneration_rate = value.to_float()
		"RegenerationRateGaia": config.regeneration_rate_gaia = value.to_float()

		# God Powers / Deathmatch
		"DeathmatchBaseGPTime": config.deathmatch_base_gp_time = value.to_int()
		"DeathmatchAgeGPTime": config.deathmatch_age_gp_time = value.to_int()
		"GPShieldRadius": config.gp_shield_radius = value.to_float()
		"GPRechargeSpeedMultiplier": config.gp_recharge_speed_multiplier = value.to_float()

		# Vídeo
		"xres": config.video_width = value.to_int()
		"limitPitch": config.limit_pitch = value.to_float()
		"maxZoom": config.max_zoom = value.to_float()
		"minZoom": config.min_zoom = value.to_float()

		# Som
		"soundOn": config.sound_on = str_to_bool(value)
		"MusicVol": config.music_volume = value.to_float()
		"musicOn": config.music_on = str_to_bool(value)

		# Debug / UI
		"developer": config.developer = str_to_bool(value)
		"experimentalUI": config.experimental_ui = str_to_bool(value)
		"translucentUI": config.translucent_ui = str_to_bool(value)
		"debugUIGadgets": config.debug_ui_gadgets = str_to_bool(value)
		"showCommandQueue": config.show_command_queue = str_to_bool(value)
		"validatechecksum": config.validate_checksum = str_to_bool(value)
		"debugRandomMaps": config.debug_random_maps = str_to_bool(value)

func str_to_bool(s: String) -> bool:
	var l := s
	if l == "true" or l == "True" or l == "TRUE":
		return true
	if l == "1":
		return true
	if l == "yes" or l == "Yes" or l == "YES":
		return true
	if l == "on" or l == "On" or l == "ON":
		return true
	return false

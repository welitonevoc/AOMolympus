extends Node
## Gerenciador de Perfil do Comandante Mítico do Age of Mythology: Olympus.
## Inspirado no sistema PPDATA (Player Profile Data do AoM) + Sistema de Recompensas "Favor do Olimpo".
## Mantém persistência local em user://, estatísticas de batalha, ELO, Ambrósia,
## Tributo Diário (7 dias), Oráculos Diários, Conquistas Míticas, Maestria de Panteão e Cosméticos.

const RewardSys = preload("res://scripts/core/olympus_reward_system.gd")

signal profile_changed()
signal level_up(new_level: int)
signal rewards_updated()
signal reward_claimed(title: String, ambrosia_gain: int, xp_gain: int)

const SAVE_PATH: String = "user://olympus_profile.json"

var player_name: String = "Comandante do Olimpo"
var mythic_title: String = "Arconte de Atenas"
var favorite_pantheon: String = "greek"
var patron_deity: String = "zeus"
var country_code: String = "BR"
var locale_code: String = "pt_BR"
var avatar_id: String = "zeus"

var elo_rating: int = 1000
var level: int = 1
var experience: int = 0
var battles_played: int = 0
var battles_won: int = 0
var conquest_victories: int = 0
var wonder_victories: int = 0
var god_powers_cast: int = 0
var titans_summoned: int = 0

# --- Sistema de Recompensas "Favor do Olimpo" ---
var ambrosia: int = 100
var daily_streak: int = 0
var max_streak: int = 0
var last_tribute_date: String = ""
var daily_quests_date: String = ""
var daily_quests: Array = []
var claimed_achievements: Array = []
var unlocked_cosmetics: Array = []
var equipped_banner: String = "#d4af37"
var pantheon_mastery_xp: Dictionary = {}
var pantheon_wins: Dictionary = {}
var settlements_founded: int = 0
var last_match_rewards: Dictionary = {}
var multiplayer_friends: Array[String] = []
var multiplayer_friends_private: bool = true
var completed_campaign_chapters: Array[String] = []

func add_multiplayer_friend(friend_name: String) -> void:
	var clean_name: String = friend_name.strip_edges()
	if clean_name.is_empty() or multiplayer_friends.has(clean_name):
		return
	multiplayer_friends.append(clean_name)
	multiplayer_friends.sort()
	save_profile()
	profile_changed.emit()

func remove_multiplayer_friend(friend_name: String) -> void:
	multiplayer_friends.erase(friend_name)
	save_profile()
	profile_changed.emit()


func _ready() -> void:
	if not load_profile():
		locale_code = OlympusLocaleCatalog.detect_best_locale()
		country_code = OlympusLocaleCatalog.get_default_country_for_locale(locale_code)
	ensure_daily_quests_current()
	save_profile()


func get_today_date_str() -> String:
	return Time.get_date_string_from_system()


func ensure_daily_quests_current() -> void:
	var today: String = get_today_date_str()
	if daily_quests_date != today or daily_quests.is_empty():
		daily_quests_date = today
		daily_quests = RewardSys.generate_daily_quests_for_date(today)
		save_profile()
		rewards_updated.emit()


func get_profile_summary() -> Dictionary:
	var c_spec: Dictionary = OlympusLocaleCatalog.get_country_spec(country_code)
	var flag: String = String(c_spec.get("flag", "🏛️"))
	var win_rate: float = (float(battles_won) / float(maxi(1, battles_played))) * 100.0
	return {
		"name": player_name,
		"title": mythic_title,
		"pantheon": favorite_pantheon,
		"deity": patron_deity,
		"country": country_code,
		"flag": flag,
		"locale": locale_code,
		"level": level,
		"elo": elo_rating,
		"xp": experience,
		"ambrosia": ambrosia,
		"daily_streak": daily_streak,
		"banner": equipped_banner,
		"played": battles_played,
		"won": battles_won,
		"win_rate": win_rate,
		"conquest_wins": conquest_victories,
		"wonder_wins": wonder_victories,
		"powers_cast": god_powers_cast,
		"titans": titans_summoned,
		"settlements_founded": settlements_founded,
		"completed_campaign_chapters": completed_campaign_chapters,
		"multiplayer_friends": multiplayer_friends,
		"multiplayer_friends_private": multiplayer_friends_private,
		"pending_rewards": get_pending_reward_count(),
	}


func set_commander_info(
	p_name: String,
	p_title: String,
	p_country: String,
	p_pantheon: String = "greek",
	p_locale: String = ""
) -> void:
	if not p_name.strip_edges().is_empty():
		player_name = p_name.strip_edges()
	if not p_title.strip_edges().is_empty():
		mythic_title = p_title.strip_edges()
	if not p_country.is_empty():
		country_code = p_country
	if not p_pantheon.is_empty():
		favorite_pantheon = p_pantheon
	if not p_locale.is_empty():
		locale_code = p_locale
	save_profile()
	profile_changed.emit()


func record_settlement_founded() -> void:
	settlements_founded += 1
	_advance_daily_quests("settlements", 1)
	save_profile()
	rewards_updated.emit()


func record_match_result(
	won: bool,
	victory_type: String = "conquest",
	powers_used: int = 0,
	titan_called: bool = false,
	pantheon_id: String = ""
) -> void:
	ensure_daily_quests_current()
	var used_pan: String = pantheon_id if not pantheon_id.is_empty() else (
		GameState.active_pantheon if GameState != null and not GameState.active_pantheon.is_empty() else favorite_pantheon
	)
	battles_played += 1
	god_powers_cast += maxi(0, powers_used)
	if titan_called:
		titans_summoned += 1

	var xp_gain: int = 80
	var ambrosia_gain: int = 25
	var mastery_gain: int = 60

	if won:
		battles_won += 1
		elo_rating += 25
		pantheon_wins[used_pan] = int(pantheon_wins.get(used_pan, 0)) + 1
		if victory_type == "wonder":
			wonder_victories += 1
			xp_gain = 350
			ambrosia_gain = 90
			mastery_gain = 180
		else:
			conquest_victories += 1
			xp_gain = 250
			ambrosia_gain = 70
			mastery_gain = 140
	else:
		elo_rating = maxi(400, elo_rating - 15)

	if powers_used > 0:
		ambrosia_gain += mini(30, powers_used * 10)
	if titan_called:
		ambrosia_gain += 40
		mastery_gain += 60

	ambrosia += ambrosia_gain
	pantheon_mastery_xp[used_pan] = int(pantheon_mastery_xp.get(used_pan, 0)) + mastery_gain
	add_experience(xp_gain)

	# Atualiza progresso dos Oraculos Diarios
	_advance_daily_quests("played", 1)
	if won:
		_advance_daily_quests("wins", 1)
	if powers_used > 0:
		_advance_daily_quests("powers", powers_used)

	last_match_rewards = {
		"won": won,
		"xp_gain": xp_gain,
		"ambrosia_gain": ambrosia_gain,
		"mastery_gain": mastery_gain,
		"pantheon": used_pan,
		"pending_rewards": get_pending_reward_count(),
	}

	save_profile()
	profile_changed.emit()
	rewards_updated.emit()


func _advance_daily_quests(metric: String, delta_val: int) -> void:
	if delta_val <= 0:
		return
	ensure_daily_quests_current()
	for q in daily_quests:
		if q is Dictionary and String(q.get("metric", "")) == metric and not bool(q.get("claimed", false)):
			var target: int = int(q.get("target", 1))
			q["progress"] = mini(target, int(q.get("progress", 0)) + delta_val)


# --- Tributo Diario (7 dias) ---

func can_claim_daily_tribute() -> bool:
	return last_tribute_date != get_today_date_str()


func get_next_tribute_day() -> int:
	return (daily_streak % 7) + 1


func claim_daily_tribute() -> Dictionary:
	if not can_claim_daily_tribute():
		return {"ok": false, "reason": "Tributo de hoje ja foi resgatado."}
	var day_idx: int = daily_streak % 7
	var spec: Dictionary = RewardSys.DAILY_TRIBUTES[day_idx]
	daily_streak += 1
	max_streak = maxi(max_streak, daily_streak)
	last_tribute_date = get_today_date_str()

	var amb: int = int(spec.get("ambrosia", 50))
	var xp: int = int(spec.get("xp", 100))
	ambrosia += amb
	add_experience(xp)

	var bonus_item: String = String(spec.get("bonus_item", ""))
	if not bonus_item.is_empty() and not unlocked_cosmetics.has(bonus_item):
		unlocked_cosmetics.append(bonus_item)

	save_profile()
	profile_changed.emit()
	rewards_updated.emit()
	reward_claimed.emit(String(spec.get("name", "Tributo Diario")), amb, xp)
	return {"ok": true, "day": day_idx + 1, "name": spec.get("name", ""), "ambrosia": amb, "xp": xp, "bonus_item": bonus_item}


# --- Oraculos Diarios ---

func claim_daily_quest(quest_id: String) -> Dictionary:
	ensure_daily_quests_current()
	for q in daily_quests:
		if q is Dictionary and String(q.get("id", "")) == quest_id:
			if bool(q.get("claimed", false)):
				return {"ok": false, "reason": "Missao ja resgatada."}
			if int(q.get("progress", 0)) < int(q.get("target", 1)):
				return {"ok": false, "reason": "Missao ainda nao concluida."}
			q["claimed"] = true
			var amb: int = int(q.get("ambrosia", 50))
			var xp: int = int(q.get("xp", 100))
			ambrosia += amb
			add_experience(xp)
			save_profile()
			profile_changed.emit()
			rewards_updated.emit()
			reward_claimed.emit(String(q.get("title", "Oraculo")), amb, xp)
			return {"ok": true, "ambrosia": amb, "xp": xp}
	return {"ok": false, "reason": "Missao nao encontrada."}


# --- Conquistas Miticas ---

func get_achievement_progress(ach_id: String) -> int:
	var ach: Dictionary = RewardSys.get_achievement_by_id(ach_id)
	if ach.is_empty():
		return 0
	match String(ach.get("metric", "")):
		"battles_won": return battles_won
		"conquest_victories": return conquest_victories
		"wonder_victories": return wonder_victories
		"god_powers_cast": return god_powers_cast
		"titans_summoned": return titans_summoned
		"unique_pantheon_wins":
			var cnt: int = 0
			for k in pantheon_wins:
				if int(pantheon_wins[k]) > 0:
					cnt += 1
			return cnt
		"elo_rating": return elo_rating
		"battles_played": return battles_played
		"settlements_founded": return settlements_founded
		"max_streak": return max_streak
		_: return 0


func can_claim_achievement(ach_id: String) -> bool:
	if claimed_achievements.has(ach_id):
		return false
	var ach: Dictionary = RewardSys.get_achievement_by_id(ach_id)
	if ach.is_empty():
		return false
	return get_achievement_progress(ach_id) >= int(ach.get("target", 1))


func claim_achievement(ach_id: String) -> Dictionary:
	if not can_claim_achievement(ach_id):
		return {"ok": false, "reason": "Conquista ainda nao disponivel."}
	var ach: Dictionary = RewardSys.get_achievement_by_id(ach_id)
	claimed_achievements.append(ach_id)
	var amb: int = int(ach.get("ambrosia", 100))
	var xp: int = int(ach.get("xp", 200))
	ambrosia += amb
	add_experience(xp)
	save_profile()
	profile_changed.emit()
	rewards_updated.emit()
	reward_claimed.emit(String(ach.get("title", "Conquista")), amb, xp)
	return {"ok": true, "ambrosia": amb, "xp": xp}


# --- Tesouro de Cosmeticos ---

func unlock_or_equip_cosmetic(item_id: String) -> Dictionary:
	var item: Dictionary = RewardSys.get_cosmetic_by_id(item_id)
	if item.is_empty():
		return {"ok": false, "reason": "Item nao encontrado."}
	var unlocked: bool = unlocked_cosmetics.has(item_id)
	if not unlocked:
		var cost: int = int(item.get("cost", 150))
		if ambrosia < cost:
			return {"ok": false, "reason": "Ambrosia insuficiente (%d/%d)." % [ambrosia, cost]}
		ambrosia -= cost
		unlocked_cosmetics.append(item_id)
	match String(item.get("type", "")):
		"title":
			mythic_title = String(item.get("value", mythic_title))
		"banner":
			equipped_banner = String(item.get("value", equipped_banner))
	save_profile()
	profile_changed.emit()
	rewards_updated.emit()
	return {"ok": true, "unlocked_now": not unlocked, "name": item.get("name", "")}


func get_pending_reward_count() -> int:
	var count: int = 0
	if can_claim_daily_tribute():
		count += 1
	for q in daily_quests:
		if q is Dictionary and not bool(q.get("claimed", false)):
			if int(q.get("progress", 0)) >= int(q.get("target", 1)):
				count += 1
	for ach in RewardSys.ACHIEVEMENTS:
		if can_claim_achievement(String(ach.get("id", ""))):
			count += 1
	return count


func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	level = maxi(1, level)
	experience += amount
	var needed_xp: int = level * 500
	while experience >= needed_xp:
		experience -= needed_xp
		level += 1
		needed_xp = level * 500
		level_up.emit(level)
	save_profile()
	profile_changed.emit()


func save_profile() -> bool:
	var data: Dictionary = {
		"player_name": player_name,
		"mythic_title": mythic_title,
		"favorite_pantheon": favorite_pantheon,
		"patron_deity": patron_deity,
		"country_code": country_code,
		"locale_code": locale_code,
		"avatar_id": avatar_id,
		"elo_rating": elo_rating,
		"level": level,
		"experience": experience,
		"battles_played": battles_played,
		"battles_won": battles_won,
		"conquest_victories": conquest_victories,
		"wonder_victories": wonder_victories,
		"god_powers_cast": god_powers_cast,
		"titans_summoned": titans_summoned,
		"ambrosia": ambrosia,
		"daily_streak": daily_streak,
		"max_streak": max_streak,
		"last_tribute_date": last_tribute_date,
		"daily_quests_date": daily_quests_date,
		"daily_quests": daily_quests,
		"claimed_achievements": claimed_achievements,
		"unlocked_cosmetics": unlocked_cosmetics,
		"equipped_banner": equipped_banner,
		"pantheon_mastery_xp": pantheon_mastery_xp,
		"pantheon_wins": pantheon_wins,
		"settlements_founded": settlements_founded,
		"saved_at": Time.get_datetime_string_from_system(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("OlympusProfileManager: Falha ao abrir %s para escrita" % SAVE_PATH)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


func load_profile() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var raw_text: String = file.get_as_text()
	file.close()
	var test_json := JSON.new()
	var err: Error = test_json.parse(raw_text)
	if err != OK or not (test_json.data is Dictionary):
		return false

	var d: Dictionary = test_json.data
	player_name = String(d.get("player_name", player_name))
	mythic_title = String(d.get("mythic_title", mythic_title))
	favorite_pantheon = String(d.get("favorite_pantheon", favorite_pantheon))
	patron_deity = String(d.get("patron_deity", patron_deity))
	country_code = String(d.get("country_code", country_code))
	locale_code = String(d.get("locale_code", locale_code))
	avatar_id = String(d.get("avatar_id", avatar_id))
	elo_rating = maxi(400, int(d.get("elo_rating", elo_rating)))
	level = maxi(1, int(d.get("level", level)))
	experience = maxi(0, int(d.get("experience", experience)))
	battles_played = maxi(0, int(d.get("battles_played", battles_played)))
	battles_won = maxi(0, int(d.get("battles_won", battles_won)))
	conquest_victories = maxi(0, int(d.get("conquest_victories", conquest_victories)))
	wonder_victories = maxi(0, int(d.get("wonder_victories", wonder_victories)))
	god_powers_cast = maxi(0, int(d.get("god_powers_cast", god_powers_cast)))
	titans_summoned = maxi(0, int(d.get("titans_summoned", titans_summoned)))
	ambrosia = maxi(0, int(d.get("ambrosia", ambrosia)))
	daily_streak = maxi(0, int(d.get("daily_streak", daily_streak)))
	max_streak = maxi(daily_streak, int(d.get("max_streak", max_streak)))
	last_tribute_date = String(d.get("last_tribute_date", ""))
	daily_quests_date = String(d.get("daily_quests_date", ""))
	if d.get("daily_quests") is Array:
		daily_quests = d.get("daily_quests")
	if d.get("claimed_achievements") is Array:
		claimed_achievements = d.get("claimed_achievements")
	if d.get("unlocked_cosmetics") is Array:
		unlocked_cosmetics = d.get("unlocked_cosmetics")
	equipped_banner = String(d.get("equipped_banner", equipped_banner))
	if d.get("pantheon_mastery_xp") is Dictionary:
		pantheon_mastery_xp = d.get("pantheon_mastery_xp")
	if d.get("pantheon_wins") is Dictionary:
		pantheon_wins = d.get("pantheon_wins")
	settlements_founded = maxi(0, int(d.get("settlements_founded", 0)))
	if d.get("completed_campaign_chapters") is Array:
		completed_campaign_chapters.clear()
		for chapter_id: Variant in d.get("completed_campaign_chapters"):
			if not completed_campaign_chapters.has(String(chapter_id)):
				completed_campaign_chapters.append(String(chapter_id))
	if d.get("multiplayer_friends") is Array:
		multiplayer_friends.clear()
		for friend_name: Variant in d.get("multiplayer_friends"):
			if String(friend_name).strip_edges() != "":
				multiplayer_friends.append(String(friend_name).strip_edges())
	multiplayer_friends_private = bool(d.get("multiplayer_friends_private", multiplayer_friends_private))
	return true


func reset_profile() -> void:
	player_name = "Comandante do Olimpo"
	mythic_title = "Arconte de Atenas"
	favorite_pantheon = "greek"
	patron_deity = "zeus"
	country_code = "BR"
	locale_code = "pt_BR"
	avatar_id = "zeus"
	elo_rating = 1000
	level = 1
	experience = 0
	battles_played = 0
	battles_won = 0
	conquest_victories = 0
	wonder_victories = 0
	god_powers_cast = 0
	titans_summoned = 0
	ambrosia = 100
	daily_streak = 0
	max_streak = 0
	last_tribute_date = ""
	daily_quests_date = ""
	daily_quests.clear()
	claimed_achievements.clear()
	unlocked_cosmetics.clear()
	equipped_banner = "#d4af37"
	pantheon_mastery_xp.clear()
	pantheon_wins.clear()
	settlements_founded = 0
	completed_campaign_chapters.clear()
	last_match_rewards.clear()
	ensure_daily_quests_current()
	save_profile()
	profile_changed.emit()
	rewards_updated.emit()

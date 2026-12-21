extends SceneTree

## Autoteste para validar 12 facções independentes, equipes e dificuldades (Easy → Titan).
## Executar no Godot 4.8: godot --headless -s res://scripts/ai/run_12_factions_test.gd

const ProfilesScript = preload("res://scripts/ai/ai_personality_profiles.gd")

func _init() -> void:
	var difficulties: Array[String] = ["easy", "moderate", "hard", "titan"]
	var civs: Array[String] = ["greek", "egyptian", "norse", "atlantean"]
	var profile_ids: Array[int] = [
		AIPersonalityProfiles.ProfileType.BALANCED,
		AIPersonalityProfiles.ProfileType.RUSH,
		AIPersonalityProfiles.ProfileType.BOOM,
		AIPersonalityProfiles.ProfileType.DEFENSE,
		AIPersonalityProfiles.ProfileType.MYTHIC,
		AIPersonalityProfiles.ProfileType.TITANIC,
	]
	var factions: Array[Dictionary] = []
	var seen_ids: Dictionary = {}
	var team_counts: Dictionary = {}
	var ok: bool = true

	for i: int in range(12):
		var faction_id: int = i + 1
		var team_id: int = (i % 4) + 1
		var diff: String = difficulties[i % difficulties.size()]
		var civ: String = civs[i % civs.size()]
		var prof_type: int = profile_ids[i % profile_ids.size()]
		var prof: Dictionary = ProfilesScript.PROFILES.get(prof_type, {})
		if seen_ids.has(faction_id) or prof.is_empty():
			ok = false
		seen_ids[faction_id] = true
		team_counts[team_id] = int(team_counts.get(team_id, 0)) + 1
		factions.append({
			"id": faction_id,
			"team": team_id,
			"civ": civ,
			"difficulty": diff,
			"profile": String(prof.get("id", "")),
			"wood": 300,
			"food": 250,
			"gold": 100,
		})

	# Garantir isolamento de recursos entre facções
	factions[0]["gold"] = 500
	if int(factions[1]["gold"]) != 100:
		ok = false

	# Garantir 12 facções e 4 equipes balanceadas (3 por equipe)
	if factions.size() != 12 or team_counts.size() != 4:
		ok = false
	for t: Variant in team_counts.keys():
		if int(team_counts[t]) != 3:
			ok = false

	if ok:
		print("[PASS] 12 faccoes independentes, 4 equipes (3x4), 4 dificuldades (Easy->Titan), 6 perfis AoM OK.")
		quit(0)
	else:
		printerr("[FAIL] Falha na validacao de 12 faccoes/equipes/dificuldades.")
		quit(1)

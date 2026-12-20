class_name LocalPVPService
extends RefCounted

const SAVE_PATH: String = "user://local_pvp_accounts.json"
var _data: Dictionary = {"accounts": {}}
var _active_user: String = ""

func _init() -> void:
	_load()
	if not _data["accounts"].has("admin"):
		_data["accounts"]["admin"] = {"password": "admin", "rating": 1000, "wins": 0, "losses": 0, "friends": [], "history": []}
		_save()

func login(username: String, password: String) -> bool:
	var user: String = username.strip_edges().to_lower()
	if user.is_empty() or not _data["accounts"].has(user):
		return false
	if String(_data["accounts"][user].get("password", "")) != password:
		return false
	_active_user = user
	return true

func create_account(username: String, password: String) -> bool:
	var user: String = username.strip_edges().to_lower()
	if user.length() < 3 or user.length() > 24 or password.length() < 8 or password.length() > 128:
		return false
	for character: String in user:
		if not character in "abcdefghijklmnopqrstuvwxyz0123456789_":
			return false
	if _data["accounts"].has(user):
		return false
	_data["accounts"][user] = {"password": password, "rating": 1000, "wins": 0, "losses": 0, "friends": [], "history": []}
	_save()
	return true

func logout() -> void:
	_active_user = ""

func is_logged_in() -> bool:
	return not _active_user.is_empty()

func get_profile() -> Dictionary:
	if not is_logged_in():
		return {}
	return _data["accounts"].get(_active_user, {}).duplicate(true)

func record_match(won: bool, mode: String, opponent: String) -> void:
	if not is_logged_in():
		return
	var profile: Dictionary = _data["accounts"][_active_user]
	var opponent_key: String = opponent.strip_edges().to_lower()
	var opponent_rating: int = 1000
	if _data["accounts"].has(opponent_key):
		opponent_rating = int(_data["accounts"][opponent_key].get("rating", 1000))
	var own_rating: int = int(profile.get("rating", 1000))
	var expected: float = 1.0 / (1.0 + pow(10.0, float(opponent_rating - own_rating) / 400.0))
	var actual: float = 1.0 if won else 0.0
	var delta: int = int(roundf(32.0 * (actual - expected)))
	if delta == 0:
		delta = 1 if won else -1
	profile["rating"] = maxi(0, int(profile.get("rating", 1000)) + delta)
	profile["wins"] = int(profile.get("wins", 0)) + (1 if won else 0)
	profile["losses"] = int(profile.get("losses", 0)) + (0 if won else 1)
	var history: Array = profile.get("history", [])
	history.push_front({"won": won, "mode": mode, "opponent": opponent, "rating_delta": delta, "time": Time.get_datetime_string_from_system()})
	if history.size() > 50:
		history.resize(50)
	profile["history"] = history
	_save()

func add_friend(username: String) -> bool:
	if not is_logged_in():
		return false
	var friend: String = username.strip_edges().to_lower()
	if friend.is_empty() or friend == _active_user or not _data["accounts"].has(friend):
		return false
	var friends: Array = _data["accounts"][_active_user].get("friends", [])
	if friends.has(friend):
		return false
	friends.append(friend)
	_data["accounts"][_active_user]["friends"] = friends
	_save()
	return true

func _load() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and parsed.has("accounts"):
		_data = parsed

func _save() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(_data, "\t"))

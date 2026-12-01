# Post-Game Menu Script - Age of Mythology: Olympus
# Based on AoM original uipostgamescreen.xMB (16,907 bytes)
# Represents end-of-game screen: results, stats, replay options

# Signals
signal_main_menu()
signal_replay_requested()
signal_campaign_next()

# Game result types
enum ResultType
	VICTORY = 0
	DEFEAT = 1
	DRAW = 2
	CONCEDED = 3
END

# Score categories (from AoM scoring system)
var score_categories = {
	"destroyed": 0,
	"units_created": 0,
	"buildings_constructed": 0,
	"resources_gathered": 0,
	"techs_researched": 0,
	"wonders_built": 0,
}

# Game duration
var match_duration: float = 0.0

# Player result data
var player_results: Array[Dictionary] = []
var my_result: Dictionary = {}

# UI References (set in editor)
export var lbl_result: RichTextLabel
export var lbl_duration: Label
export var lbl_my_score: Label
export var lbl_opponent_score: Label
export var btn_main_menu: Button
export var btn_replay: Button
export var btn_campaign: Button
export var gd_score_details: GridContainer
export var lbl_kills: Label
export var lbl_buildings: Label
export var lbl_resources: Label

func _ready():
	# Initialize post-game state
	hide_result()
	
	# Set up button handlers
	btn_main_menu.pressed.connect(_on_main_menu)
	btn_replay.pressed.connect(_on_replay)
	btn_campaign.pressed.connect(_on_campaign_next)
	
	print("Post-game menu ready")
	
func show_result(result_type: ResultType, duration: float, my_score: Dictionary, opponent_results: Array[Dictionary]):
	match_duration = duration
	player_results = opponent_results
	my_result = my_score
	
	lbl_duration.text = format_duration(duration)
	
	switch result_type:
		ResultType.VICTORY:
			lbl_result.text = "VICTORY"
			lbl_result.add_color_override("font_color", Color.GREEN)
		ResultType.DEFEAT:
			lbl_result.text = "DEFEAT"
			lbl_result.add_color_override("font_color", Color.RED)
		ResultType.DRAW:
			lbl_result.text = "DRAW"
			lbl_result.add_color_override("font_color", Color.YELLOW)
		ResultType.CONCEDED:
			lbl_result.text = "CONCEDED"
			lbl_result.add_color_override("font_color", Color.GRAY)
	END
	
	lbl_result.visible = true
	lbl_my_score.text = calculate_score_summary(my_score)
	
	# Update opponent scores
	update_opponent_scores(opponent_results)
	
	# Update detailed stats
	update_score_details(my_score)
	
	show_all()
	
func hide_result():
	lbl_result.visible = false
	lbl_my_score.visible = false
	# Hide other elements
	
func calculate_score_summary(score_dict: Dictionary) -> String:
	var total = 0
	for key in score_dict:
		if score_dict[key] is int or score_dict[key] is float:
			total += score_dict[key]
	return str(total) + " pts"

func update_opponent_scores(opponent_results: Array[Dictionary]):
	for i, result in enumerate(opponent_results):
		if i < lbl_opponent_score.count():
			var score = calculate_score_summary(result)
			lbl_opponent_score[i].text = score

func update_score_details(score_dict: Dictionary):
	# Update the detailed score grid
	lbl_kills.text = str(score_dict.get("units_killed", 0))
	lbl_buildings.text = str(score_dict.get("buildings_destroyed", 0))
	lbl_resources.text = str(score_dict.get("resources_gathered", 0))
	
	# Techs researched
	var techs = score_dict.get("techs_researched", 0)
	lbl_kills.text = lbl_kills.text + " (techs: " + str(techs) + ")"

func format_duration(seconds: float) -> String:
	var mins = int(seconds) / 60
	var secs = int(seconds) % 60
	return "%d:%02d" % [mins, secs]

func on_result_click():
	# Handle result screen clicks
	pass

func _on_main_menu():
	emit_signal_main_menu()
	hide_result()

func _on_replay():
	print("Replay requested")
	emit_signal_replay_requested()
	hide_result()

func _on_campaign_next():
	print("Campaign next requested")
	emit_signal_campaign_next()
	hide_result()

func set_player_result(result_dict: Dictionary):
	my_result = result_dict
	 lbl_my_score.text = calculate_score_summary(result_dict)

func add_score_category(category: String, value: int):
	if category in score_categories:
		score_categories[category] = value
		update_score_details(score_categories)
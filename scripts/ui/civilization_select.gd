# Civilization Selection Script - Age of Mythology: Olympus
# Based on AoM civilization selection from protox data and uiprofileselect.xMB

extends Control

# Exported variables (exposed to the editor)
@export var civ_buttons: Dictionary = {}   # civ_name -> Button
@export var lbl_description: RichTextLabel
@export var lbl_color_preview: ColorRect

# Signals (no default parameter values)
signal civilization_selected(civilization: String, color: Color)
signal civilization_deselected(civilization: String)

# AoM Civilizations with their properties (from protox / data_sistema.md)
const CIVILIZATION_DATA = {
	"Greek": {
		"color": Color(0.8, 0.4, 0.2),  # Orange/Yellow
		"bonus": "+10% Resource gathering",
		"favored_god": "Zeus",
		"units": ["Hoplite", "Phalanx", "Thorakitai", "Catapult"],
		"god_powers": ["Lightning", "Earthquake", "Flood"]
	},
	"Egyptian": {
		"color": Color(0.3, 0.5, 0.8),  # Blue
		"bonus": "+20% Villager spawn rate",
		"favored_god": "Ra",
		"units": ["War Elephant", "Bowman", "Chariot Archer", "Sphinx"],
		"god_powers": ["Plague", "Sun Beam", "Scarab"]
	},
	"Norse": {
		"color": Color(0.8, 0.6, 0.2),  # Gold/Brown
		"bonus": "+15% Faster military production",
		"favored_god": "Odin",
		"units": ["Berserker", "Thrower", "Longship", "Grave Guard"],
		"god_powers": ["Thor's Hammer", "Berserk", "Ragnarok"]
	},
	"Atlantean": {
		"color": Color(0.3, 0.8, 0.3),  # Green
		"bonus": "+15% Faster construction",
		"favored_god": "Poseidon",
		"units": ["Citizen Soldier", "Hoplite", "Trident Tower", "Favored One"],
		"god_powers": ["Tsunami", "Rage of the Gods", "Recall"]
	},
	"Japanese": {  # The Titans expansion
		"color": Color(0.9, 0.2, 0.5),  # Pink/Magenta
		"bonus": "+10% Faster age up",
		"favored_god": "Amaterasu",
		"units": ["Samurai", "Yumi Bowman", "Ashigaru", "Yabusame"],
		"god_powers": ["Mount Fuji", "Kamikaze", "Divine Retribution"]
	},
	"Korean": {  # The Titans expansion
		"color": Color(0.4, 0.8, 0.9),  # Light blue
		"bonus": "+10% Relic gold generation",
		"favored_god": "Jangjo",
		"units": ["Hwacha", "Kyudo Bowman", "War Wagon", "Yabusame"],
		"god_powers": ["Meteor", "Fire Ship", "Earth Shaker"]
	}
}

# Player slot data
var player_slots: Array[Dictionary] = []
var selected_civilization: String = "Greek"
var selected_color: Color = Color.WHITE



func _ready():
	init_civilization_buttons()
	update_civilization_description("Greek")
	selected_color = Color.WHITE
	if lbl_color_preview:
		lbl_color_preview.color = selected_color
	print("Civilization selection ready - " + str(CIVILIZATION_DATA.size()) + " civilizations")

func init_civilization_buttons():
	for civ_name in CIVILIZATION_DATA:
		var civ_data = CIVILIZATION_DATA[civ_name]
		if has_node(civ_name):
			var btn = get_node(civ_name)
			civ_buttons[civ_name] = btn
			btn.pressed.connect(_on_civilization_selected.bind(civ_name))
			if lbl_color_preview:
				lbl_color_preview.color = civ_data["color"]

func _on_civilization_selected(civilization: String):
	selected_civilization = civilization
	var civ_data = CIVILIZATION_DATA[civilization]
	if civ_data:
		update_civilization_description(civilization)
		if lbl_color_preview:
			lbl_color_preview.color = civ_data["color"]
		civilization_selected.emit(civilization, civ_data["color"])
		print("Civilization selected: " + civilization + " - " + civ_data["bonus"])

func _on_civilization_deselected(civilization: String):
	selected_civilization = "Greek"  # Default fallback
	update_civilization_description("Greek")
	if lbl_color_preview:
		lbl_color_preview.color = CIVILIZATION_DATA["Greek"]["color"]
	civilization_deselected.emit(civilization)

func update_civilization_description(civilization: String):
	if lbl_description and CIVILIZATION_DATA.has(civilization):
		lbl_description.text = generate_description(CIVILIZATION_DATA[civilization])

func generate_description(civ_data: Dictionary) -> String:
	var desc = "[size=large]" + str(civ_data["color"]) + "[/size]\n"
	desc += "Bonus: " + civ_data["bonus"] + "\n"
	desc += "Deidade favorita: " + civ_data["favored_god"] + "\n"
	desc += "Unidades: " + ", ".join(civ_data["units"]) + "\n"
	desc += "Poderes divinos: " + ", ".join(civ_data["god_powers"])
	return desc

func get_selected_civilization() -> String:
	return selected_civilization

func get_selected_color() -> Color:
	return selected_color

func get_civilization_data(civ_name: String) -> Dictionary:
	return CIVILIZATION_DATA[civ_name] if CIVILIZATION_DATA.has(civ_name) else CIVILIZATION_DATA["Greek"]

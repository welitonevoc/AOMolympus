# Tech Tree Menu Script - Age of Mythology: Olympus (simplified)

signal_tech_researched(tech_name: String, civilization: String, age: int)
signal_age_changed(age: int, civilization: String)

enum Age { STONE, CLASSICAL, FIGHTING, MYTHIC }

const CIVILIZATIONS = ["Greek", "Egyptian", "Norse", "Atlantean"]

var current_civilization: String = "Greek"
var current_age: Age = Age.STONE
var researched_techs: Dictionary = {}

func _ready():
	init_civilizations()
	load_tech_tree("Greek")
	print("Tech tree ready")

func init_civilizations():
	for civ in CIVILIZATIONS:
		cmb_civilization.add_item(civ) if has_node("cmb_civilization") else true
	cmb_civilization.select(0)

func load_tech_tree(civ_name: String):
	current_civilization = civ_name
	var lst = lst_techs if has_node("lst_techs") else null
	if lst: lst.clear()
	print("Loaded tech tree for: " + civ_name)
extends Control
# Tech Tree Menu Script - Age of Mythology: Olympus (simplified)

signal tech_researched(tech_name: String, civilization: String, age: int)
signal age_changed(age: int, civilization: String)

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
	var cmb = get_node_or_null("cmb_civilization")
	if cmb:
		for civ in CIVILIZATIONS:
			cmb.add_item(civ)
		cmb.select(0)

func load_tech_tree(civ_name: String):
	current_civilization = civ_name
	var lst = get_node_or_null("lst_techs")
	if lst: lst.clear()
	print("Loaded tech tree for: " + civ_name)
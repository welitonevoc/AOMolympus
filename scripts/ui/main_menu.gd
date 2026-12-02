# Main Menu Script - Age of Mythology: Olympus
# Based on AoM original commandpanel.xmb and ui menus

extends Control

# Signals
signal menu_pressed(menu_type: String)
signal game_started()

# Menu types based on AoM data
enum MenuType {NONE = 0, MAIN_MENU = 1, SINGLE_PLAYER = 2, MULTIPLAYER = 3, OPTIONS = 4, CIVILIZATION_SELECT = 5, LOAD_GAME = 6, SETTINGS = 7, CREDITS = 8}

# Current state
var current_menu: MenuType = MenuType.NONE
var selected_civilization: int = 0

# Civilizations for AoM (from protox data)
const CIVILIZATIONS = [
	"Greek",      # Index 0
	"Egyptian",   # Index 1
	"Norse",      # Index 2
	"Atlantean",  # Index 3
	"Japanese",   # Index 4 (The Titans)
	"Korean",     # Index 5 (The Titans)
	"Babylonian", # Index 6 (expandido/mod)
	"Persian"     # Index 7 (expandido/mod)
]

func _ready():
	hide_all_menus()
	show_menu(MenuType.MAIN_MENU)

func _process(delta):
	# Handle menu navigation
	if Input.is_action_just_pressed("ui_accept"):
		handle_menu_selection()

func hide_all_menus():
	# Hide all menu nodes
	pass

func show_menu(menu_type: MenuType):
	current_menu = menu_type
	match menu_type:
		MenuType.MAIN_MENU:
			$MainMenuContainer.visible = true
			$SinglePlayerButton.pressed = false
			$MultiplayerButton.pressed = false
			$OptionsButton.pressed = false
			$CreditsButton.pressed = false
		MenuType.SINGLE_PLAYER:
			$SinglePlayerMenu.visible = true
			$SelectCivilization.visible = true
		MenuType.MULTIPLAYER:
			$MultiplayerMenu.visible = true
		MenuType.OPTIONS:
			$OptionsMenu.visible = true
		MenuType.CREDITS:
			$CreditsMenu.visible = true
		_:
			pass

func handle_menu_selection():
	match current_menu:
		MenuType.MAIN_MENU:
			# Transition based on button pressed
			var btn = get_selected_button()
			if btn == $SinglePlayerButton:
				show_menu(MenuType.SINGLE_PLAYER)
			elif btn == $MultiplayerButton:
				show_menu(MenuType.MULTIPLAYER)
			elif btn == $OptionsButton:
				show_menu(MenuType.OPTIONS)
			elif btn == $CreditsButton:
				show_menu(MenuType.CREDITS)
		MenuType.SINGLE_PLAYER:
			# Select civilization and start game
			var civ = $CivilizationSelector.get_selected_index()
			if civ >= 0:
				selected_civilization = civ
				start_game_with_civilization(civ)
		MenuType.OPTIONS:
			# Handle settings
			apply_settings()
		MenuType.CREDITS:
			# Just hide
			show_menu(MenuType.MAIN_MENU)
		_:
			pass

func start_game_with_civilization(civ_index: int):
	var civ_name = CIVILIZATIONS[civ_index]
	print("Starting game with civilization: " + civ_name)
	emit_signal("game_started")
	# Transition to the battle world scene
	var err: Error = get_tree().change_scene_to_file("res://scenes/main.tscn")
	if err != OK:
		push_error("Falha ao abrir a cena principal: %d" % err)

func on_civilization_selected(index: int):
	selected_civilization = index
	show_menu(MenuType.MAIN_MENU)

func apply_settings():
	# Apply graphics, audio, control settings
	print("Applying settings...")
	# Would save to project settings and apply changes

func get_selected_button() -> Button:
	# Check which main menu button is pressed
	if $SinglePlayerButton.pressed:
		return $SinglePlayerButton
	elif $MultiplayerButton.pressed:
		return $MultiplayerButton
	elif $OptionsButton.pressed:
		return $OptionsButton
	elif $CreditsButton.pressed:
		return $CreditsButton
	return null

# Main Menu Script - Age of Mythology: Olympus
# Based on AoM original commandpanel.xmb and ui menus

# Signals
signal menu_pressed(menu_type: String)
signal game_started()

# Menu types based on AoM data
enum MenuType
	NONE = 0
	MAIN_MENU = 1
	SINGLE_PLAYER = 2
	MULTIPLAYER = 3
	OPTIONS = 4
	CIVILIZATION_SELECT = 5
	LOAD_GAME = 6
	SETTINGS = 7
	CREDITS = 8
END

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
	" Babylonian",# Index 6 (expandido/mod)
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
	
	switch menu_type:
		MenuType.MAIN_MENU:
			# Main menu based on AoM commandpanel.xmb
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
	END

func handle_menu_selection():
	switch current_menu:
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
	END

func start_game_with_civilization(civ_index: int):
	var civ_name = CIVILIZATIONS[civ_index]
	print("Starting game with civilization: " + civ_name)
.emit(game_started)
	# Here would transition to the battle world scene

func on_civilization_selected(index: int):
	selected_civilization = index
	show_menu(MenuType.MAIN_MENU)

func apply_settings():
	# Apply graphics, audio, control settings
	print("Applying settings...")
	# Would save to project settings and apply changes
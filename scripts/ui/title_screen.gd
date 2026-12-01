class_name TitleScreen
extends Control

signal game_started(config: Dictionary)
signal game_loaded(save_id: String)
signal options_opened()
signal game_quit()

enum MenuState {
	MAIN_MENU,
	CAMPAIGN_SUBMENU,
	SINGLE_PLAYER_SUBMENU,
	MULTIPLAYER_SUBMENU,
	OPTIONS_SUBMENU,
	MORE_SUBMENU
}

@onready var main_vbox: VBoxContainer = _create_main_vbox()
@onready var background: TextureRect = _create_background()

var current_state: MenuState = MenuState.MAIN_MENU
var submenu_stack: Array[MenuState] = []

func _ready() -> void:
	size = Vector2(1280, 720)
	_show_main_menu()
	print("[TitleScreen] Menu inicial carregado com submenus AoM-style")

func _create_background() -> TextureRect:
	var bg = TextureRect.new()
	bg.name = "Background"
	bg.anchors_preset = Control.PRESET_FULL_RECT
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 0
	bg.offset_bottom = 0
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	# Usar textura de fundo se disponível, senão cor sólida
	# bg.texture = preload("res://assets/ui/pregame_background.dds")
	bg.modulate = Color(0.1, 0.1, 0.12, 1.0)  # Cor escura estilo AoM
	add_child(bg)
	bg.move_to_back()
	return bg

func _create_main_vbox() -> VBoxContainer:
	var vbox = VBoxContainer.new()
	vbox.name = "MainVBox"
	vbox.anchors_preset = Control.PRESET_CENTER
	vbox.anchor_left = 0.5
	vbox.anchor_top = 0.5
	vbox.anchor_right = 0.5
	vbox.anchor_bottom = 0.5
	vbox.offset_left = -160
	vbox.offset_top = -100
	vbox.offset_right = 160
	vbox.offset_bottom = 100
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 15)
	add_child(vbox)
	return vbox

func _clear_vbox() -> void:
	for child in main_vbox.get_children():
		child.queue_free()

func _show_main_menu() -> void:
	current_state = MenuState.MAIN_MENU
	submenu_stack.clear()
	_clear_vbox()
	
	_add_title_label("Age of Mythology: Olympus")
	
	# Botões principais (ordem do uipregamenew.json)
	_add_main_button("Campanha", _on_campaign_pressed)
	_add_main_button("Jogador Único", _on_single_player_pressed)
	_add_main_button("Multijogador", _on_multiplayer_pressed)
	_add_main_button("Opções", _on_options_pressed)
	_add_main_button("Mais...", _on_more_pressed)
	_add_main_button("Sair", _on_exit_pressed)
	
	_add_version_label()

func _on_campaign_pressed() -> void:
	_show_submenu(MenuState.CAMPAIGN_SUBMENU, "Campanha", [
		{"text": "Nova Campanha", "callback": _on_new_campaign},
		{"text": "Continuar Campanha", "callback": _on_continue_campaign},
		{"text": "Selecionar Missão", "callback": _on_select_mission},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_single_player_pressed() -> void:
	_show_submenu(MenuState.SINGLE_PLAYER_SUBMENU, "Jogador Único", [
		{"text": "Partida Padrão", "callback": _on_standard_game},
		{"text": "Partida Personalizada", "callback": _on_custom_game},
		{"text": "Cenário", "callback": _on_scenario},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_multiplayer_pressed() -> void:
	_show_submenu(MenuState.MULTIPLAYER_SUBMENU, "Multijogador", [
		{"text": "Criar Partida", "callback": _on_create_multiplayer},
		{"text": "Entrar em Partida", "callback": _on_join_multiplayer},
		{"text": "LAN / Local", "callback": _on_lan_game},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_options_pressed() -> void:
	_show_submenu(MenuState.OPTIONS_SUBMENU, "Opções", [
		{"text": "Gráficos", "callback": _on_graphics_options},
		{"text": "Áudio", "callback": _on_audio_options},
		{"text": "Controles", "callback": _on_controls_options},
		{"text": "Gameplay", "callback": _on_gameplay_options},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _on_more_pressed() -> void:
	_show_submenu(MenuState.MORE_SUBMENU, "Mais", [
		{"text": "Créditos", "callback": _on_credits},
		{"text": "Enciclopédia", "callback": _on_encyclopedia},
		{"text": "Tutoriais", "callback": _on_tutorials},
		{"text": "Mods", "callback": _on_mods},
		{"text": "Voltar", "callback": _show_main_menu}
	])

func _show_submenu(state: MenuState, title: String, items: Array[Dictionary]) -> void:
	submenu_stack.append(current_state)
	current_state = state
	_clear_vbox()
	
	_add_title_label(title)
	
	for item in items:
		_add_main_button(item["text"], item["callback"])
	
	_add_version_label()

func _add_title_label(text: String) -> void:
	var label = Label.new()
	label.name = "TitleLabel"
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(0.96, 0.88, 0.55, 1.0))  # Dourado AoM
	label.custom_minimum_size = Vector2(320, 50)
	main_vbox.add_child(label)

func _add_main_button(text: String, callback: Callable) -> void:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(320, 50)
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", Color(0.9, 0.9, 0.85, 1.0))
	btn.pressed.connect(callback)
	main_vbox.add_child(btn)

func _add_version_label() -> void:
	var version = Label.new()
	version.name = "VersionLabel"
	version.text = "v0.1.0 - Olympus Build"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.add_theme_font_size_override("font_size", 12)
	version.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 1.0))
	version.custom_minimum_size = Vector2(320, 20)
	main_vbox.add_child(version)

# --- Callbacks dos submenus ---

func _on_new_campaign() -> void:
	print("[TitleScreen] Nova Campanha")
	game_started.emit({"mode": "campaign", "type": "new"})

func _on_continue_campaign() -> void:
	print("[TitleScreen] Continuar Campanha")
	game_loaded.emit("campaign_latest")

func _on_select_mission() -> void:
	print("[TitleScreen] Selecionar Missão")
	# TODO: abrir tela de seleção de missão

func _on_standard_game() -> void:
	print("[TitleScreen] Partida Padrão (Skirmish)")
	game_started.emit({"mode": "skirmish", "difficulty": "normal", "map": "random"})

func _on_custom_game() -> void:
	print("[TitleScreen] Partida Personalizada")
	# TODO: abrir tela de configuração avançada (uisingleplayersetup style)

func _on_scenario() -> void:
	print("[TitleScreen] Cenário")
	# TODO: abrir browser de cenários

func _on_create_multiplayer() -> void:
	print("[TitleScreen] Criar Partida Multijogador")
	# TODO: lobby creation

func _on_join_multiplayer() -> void:
	print("[TitleScreen] Entrar em Partida")
	# TODO: lobby browser

func _on_lan_game() -> void:
	print("[TitleScreen] LAN / Local")
	# TODO: LAN discovery

func _on_graphics_options() -> void:
	print("[TitleScreen] Opções de Gráficos")
	options_opened.emit()

func _on_audio_options() -> void:
	print("[TitleScreen] Opções de Áudio")
	options_opened.emit()

func _on_controls_options() -> void:
	print("[TitleScreen] Opções de Controles")
	options_opened.emit()

func _on_gameplay_options() -> void:
	print("[TitleScreen] Opções de Gameplay")
	options_opened.emit()

func _on_credits() -> void:
	print("[TitleScreen] Créditos")

func _on_encyclopedia() -> void:
	print("[TitleScreen] Enciclopédia")

func _on_tutorials() -> void:
	print("[TitleScreen] Tutoriais")

func _on_mods() -> void:
	print("[TitleScreen] Mods")

func _on_exit_pressed() -> void:
	print("[TitleScreen] Sair do jogo")
	game_quit.emit()
	get_tree().quit()

# --- Navegação ---

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if current_state != MenuState.MAIN_MENU:
			_go_back()
		else:
			_on_exit_pressed()

func _go_back() -> void:
	if submenu_stack.size() > 0:
		var prev_state = submenu_stack.pop_back()
		match prev_state:
			MenuState.MAIN_MENU: _show_main_menu()
			MenuState.CAMPAIGN_SUBMENU: _on_campaign_pressed()
			MenuState.SINGLE_PLAYER_SUBMENU: _on_single_player_pressed()
			MenuState.MULTIPLAYER_SUBMENU: _on_multiplayer_pressed()
			MenuState.OPTIONS_SUBMENU: _on_options_pressed()
			MenuState.MORE_SUBMENU: _on_more_pressed()
	else:
		_show_main_menu()

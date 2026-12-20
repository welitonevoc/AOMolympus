extends Control

var _result_label: Label
var _stats_label: Label
var _next_button: Button
var _action_buttons: Array[Button] = []
var _action_taken: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process_unhandled_input(true)
	_build_ui()


func _unhandled_input(event: InputEvent) -> void:
	if _action_taken:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_emit_action(main_menu)

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#08111f")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(520, 360)
	panel.add_theme_constant_override("separation", 14)
	center.add_child(panel)
	_result_label = Label.new()
	_result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_label.add_theme_font_size_override("font_size", 32)
	panel.add_child(_result_label)
	_stats_label = Label.new()
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(_stats_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(buttons)
	_add_button(buttons, "Menu principal", func() -> void: _emit_action(main_menu))
	_add_button(buttons, "Repetir", func() -> void: _emit_action(replay_requested))
	_next_button = _add_button(buttons, "Menu principal", func() -> void: _emit_action(campaign_next))
	if not _action_buttons.is_empty():
		_action_buttons[0].call_deferred("grab_focus")

func set_match_summary(result: String, stats: Dictionary = {}) -> void:
	if _result_label == null:
		return
	var won: bool = result.to_lower() in ["victory", "victória", "win"]
	_result_label.text = "VITÓRIA" if won else "DERROTA"
	_result_label.add_theme_color_override("font_color", Color("#f6d365") if won else Color("#ef6a6a"))
	var lines: Array[String] = ["Partida encerrada"]
	for key: Variant in stats.keys():
		lines.append("%s: %s" % [String(key), _format_stat_value(String(key), stats[key])])
	if stats.is_empty():
		lines.append("Estatísticas detalhadas serão exibidas aqui.")
	_stats_label.text = "\n".join(lines)


func _format_stat_value(key: String, value: Variant) -> String:
	if key == "Dificuldade":
		return {"easy": "Modo História", "normal": "Moderado", "hard": "Heroico", "titan": "Titã"}.get(String(value), String(value))
	if key == "Condição":
		return {"conquest": "Conquista", "supremacy": "Supremacia", "wonder": "Maravilha", "relics": "Relíquias", "sudden_death": "Morte súbita"}.get(String(value), String(value))
	if key == "Deus":
		return {"zeus_major": "Zeus", "poseidon_major": "Poseidon", "hades_major": "Hades", "ra_major": "Rá", "isis_major": "Ísis", "set_major": "Set", "thor_major": "Thor", "odin_major": "Odin", "loki_major": "Loki", "cronus_major": "Cronos", "oranos_major": "Urano", "gaia_major": "Gaia"}.get(String(value), String(value))
	if key == "Mapa":
		return {"mediterranean": "Mediterrâneo", "nile_desert": "Deserto do Nilo", "nordic_tundra": "Tundra Nórdica", "erebus_volcanic": "Érebo Vulcânico"}.get(String(value), String(value).replace("_", " ").capitalize())
	return String(value)


func set_campaign_next_available(available: bool) -> void:
	if _next_button == null:
		return
	_next_button.text = "Próximo capítulo" if available else "Menu principal"


func _add_button(parent: HBoxContainer, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(140, 48)
	button.pressed.connect(action)
	parent.add_child(button)
	_action_buttons.append(button)
	return button


func _emit_action(action: Signal) -> void:
	if _action_taken:
		return
	_action_taken = true
	for button: Button in _action_buttons:
		button.disabled = true
	action.emit()

signal main_menu()
signal replay_requested()
signal campaign_next()

class_name MPGameSettingsDialog
extends PanelContainer

## Diálogo unificado de configurações da partida (equivalente a uigamesettingsdialog.xmb).

signal settings_applied(settings: Dictionary)
signal canceled()

var _visibility_opt: OptionButton
var _victory_opt: OptionButton
var _start_age_opt: OptionButton
var _resources_opt: OptionButton
var _pop_cap_spin: SpinBox
var _lock_teams_check: CheckButton
var _cheats_check: CheckButton

func _ready() -> void:
	custom_minimum_size = Vector2(460.0, 440.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	add_theme_stylebox_override("panel", style)
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var title := Label.new()
	title.text = "CONFIGURAÇÕES DA PARTIDA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	_visibility_opt = _add_option(root, "Visibilidade do mapa", ["Padrão (Névoa)", "Revelado"])
	_victory_opt = _add_option(root, "Condição de vitória", ["Conquista", "Supremacia", "Maravilha", "Relíquias"])
	_start_age_opt = _add_option(root, "Era inicial", ["Arcaica", "Clássica", "Heroica", "Mítica"])
	_resources_opt = _add_option(root, "Recursos iniciais", ["Padrão", "Moderado", "Alto", "Infinito"])

	var pop_row := HBoxContainer.new()
	root.add_child(pop_row)
	var pop_lbl := Label.new()
	pop_lbl.text = "Limite de população"
	pop_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pop_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	pop_row.add_child(pop_lbl)
	_pop_cap_spin = SpinBox.new()
	_pop_cap_spin.min_value = 50
	_pop_cap_spin.max_value = 500
	_pop_cap_spin.step = 25
	_pop_cap_spin.value = 300
	pop_row.add_child(_pop_cap_spin)

	_lock_teams_check = CheckButton.new()
	_lock_teams_check.text = "Travar equipes"
	_lock_teams_check.button_pressed = true
	_lock_teams_check.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_lock_teams_check)

	_cheats_check = CheckButton.new()
	_cheats_check.text = "Permitir trapaças"
	_cheats_check.button_pressed = false
	_cheats_check.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_cheats_check)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var btn_apply := Button.new()
	btn_apply.text = "APLICAR"
	btn_apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_apply.custom_minimum_size.y = 44
	btn_apply.pressed.connect(_on_apply_pressed)
	buttons.add_child(btn_apply)

	var btn_cancel := Button.new()
	btn_cancel.text = "CANCELAR"
	btn_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel.custom_minimum_size.y = 44
	btn_cancel.pressed.connect(func() -> void: canceled.emit())
	buttons.add_child(btn_cancel)

func _add_option(parent: Control, label_text: String, items: Array[String]) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	row.add_child(lbl)
	var opt := OptionButton.new()
	opt.custom_minimum_size.x = 180
	for item: String in items:
		opt.add_item(item)
	row.add_child(opt)
	return opt

func get_settings() -> Dictionary:
	return {
		"visibility": _visibility_opt.selected,
		"victory": _victory_opt.selected,
		"start_age": _start_age_opt.selected,
		"resources": _resources_opt.selected,
		"pop_cap": int(_pop_cap_spin.value),
		"lock_teams": _lock_teams_check.button_pressed,
		"cheats": _cheats_check.button_pressed
	}

func _on_apply_pressed() -> void:
	settings_applied.emit(get_settings())

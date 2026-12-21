class_name MPCustomDialog
extends PanelContainer

## Diálogo de regras customizadas multiplayer (equivalente a uimpcustom.xmb).

signal custom_applied(rules: Dictionary)
signal canceled()

var _handicap_check: CheckButton
var _observer_check: CheckButton
var _pause_limit_spin: SpinBox
var _speed_opt: OptionButton

func _ready() -> void:
	custom_minimum_size = Vector2(420.0, 300.0)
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
	title.text = "REGRAS CUSTOMIZADAS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	_handicap_check = CheckButton.new()
	_handicap_check.text = "Permitir handicap"
	_handicap_check.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_handicap_check)

	_observer_check = CheckButton.new()
	_observer_check.text = "Permitir espectadores"
	_observer_check.button_pressed = true
	_observer_check.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_observer_check)

	var pause_row := HBoxContainer.new()
	root.add_child(pause_row)
	var pause_lbl := Label.new()
	pause_lbl.text = "Limite de pausas"
	pause_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	pause_row.add_child(pause_lbl)
	_pause_limit_spin = SpinBox.new()
	_pause_limit_spin.min_value = 0
	_pause_limit_spin.max_value = 10
	_pause_limit_spin.value = 3
	pause_row.add_child(_pause_limit_spin)

	var speed_row := HBoxContainer.new()
	root.add_child(speed_row)
	var speed_lbl := Label.new()
	speed_lbl.text = "Velocidade"
	speed_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speed_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	speed_row.add_child(speed_lbl)
	_speed_opt = OptionButton.new()
	_speed_opt.add_item("Lenta")
	_speed_opt.add_item("Normal")
	_speed_opt.add_item("Rápida")
	_speed_opt.selected = 1
	speed_row.add_child(_speed_opt)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var btn_ok := Button.new()
	btn_ok.text = "APLICAR"
	btn_ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ok.custom_minimum_size.y = 42
	btn_ok.pressed.connect(func() -> void:
		custom_applied.emit({
			"handicap": _handicap_check.button_pressed,
			"observers": _observer_check.button_pressed,
			"pause_limit": int(_pause_limit_spin.value),
			"speed": _speed_opt.selected
		})
	)
	buttons.add_child(btn_ok)

	var btn_cancel := Button.new()
	btn_cancel.text = "CANCELAR"
	btn_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel.custom_minimum_size.y = 42
	btn_cancel.pressed.connect(func() -> void: canceled.emit())
	buttons.add_child(btn_cancel)

class_name UIGenericEntryDialog
extends PanelContainer

## Diálogo genérico de entrada de texto (equivalente a uigenericentrydialog.xmb).

signal submitted(value: String)
signal canceled()

var _title_label: Label
var _prompt_label: Label
var _input: LineEdit

func _ready() -> void:
	custom_minimum_size = Vector2(380.0, 200.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.13, 0.94)
	style.border_color = Color("#d4a843")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	add_theme_stylebox_override("panel", style)
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	_title_label = Label.new()
	_title_label.text = "ENTRADA"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(_title_label)

	_prompt_label = Label.new()
	_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_prompt_label)

	_input = LineEdit.new()
	_input.custom_minimum_size.y = 40
	root.add_child(_input)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	root.add_child(btns)
	var ok_btn := Button.new()
	ok_btn.text = "OK"
	ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_btn.custom_minimum_size.y = 40
	ok_btn.pressed.connect(func() -> void:
		hide()
		submitted.emit(_input.text.strip_edges())
	)
	btns.add_child(ok_btn)
	var cancel_btn := Button.new()
	cancel_btn.text = "CANCELAR"
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size.y = 40
	cancel_btn.pressed.connect(func() -> void:
		hide()
		canceled.emit()
	)
	btns.add_child(cancel_btn)

func open_prompt(title_text: String, prompt_text: String, default_value: String = "") -> void:
	_title_label.text = title_text
	_prompt_label.text = prompt_text
	_input.text = default_value
	show()
	_input.grab_focus()

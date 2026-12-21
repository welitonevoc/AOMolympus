class_name UIIngameMsgDialog
extends PanelContainer

## Diálogo de mensagem em partida (equivalente a uiingamemsgdialog.xmb).

signal acknowledged()

var _title_label: Label
var _body_label: Label

func _ready() -> void:
	custom_minimum_size = Vector2(400.0, 200.0)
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
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	_title_label = Label.new()
	_title_label.text = "AVISO"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(_title_label)

	_body_label = Label.new()
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_body_label)

	var ok_btn := Button.new()
	ok_btn.text = "OK"
	ok_btn.custom_minimum_size.y = 40
	ok_btn.pressed.connect(func() -> void:
		hide()
		acknowledged.emit()
	)
	root.add_child(ok_btn)

func show_message(title_text: String, body_text: String) -> void:
	_title_label.text = title_text
	_body_label.text = body_text
	show()

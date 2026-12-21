class_name UIStatusMsgDialog
extends PanelContainer

## Diálogo reutilizável de mensagem de status / conexão (equivalente a uistatusmsg.xmb).

signal canceled()

var _title_label: Label
var _message_label: Label
var _cancel_btn: Button

func _ready() -> void:
	custom_minimum_size = Vector2(380.0, 180.0)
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
	_title_label.text = "AGUARDE"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(_title_label)

	_message_label = Label.new()
	_message_label.text = "Conectando..."
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_message_label)

	_cancel_btn = Button.new()
	_cancel_btn.text = "CANCELAR"
	_cancel_btn.custom_minimum_size.y = 40
	_cancel_btn.pressed.connect(func() -> void:
		hide()
		canceled.emit()
	)
	root.add_child(_cancel_btn)

func show_status(title: String, message: String, allow_cancel: bool = true) -> void:
	_title_label.text = title
	_message_label.text = message
	_cancel_btn.visible = allow_cancel
	show()

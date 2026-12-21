class_name UIMotdDialog
extends PanelContainer

## Mensagem do dia / novidades online (equivalente a uimotd.xmb).

signal closed()

var _title_label: Label
var _body_label: RichTextLabel

func _ready() -> void:
	custom_minimum_size = Vector2(460.0, 260.0)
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
	_title_label.text = "MENSAGEM DO DIA"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(_title_label)
	root.add_child(HSeparator.new())

	_body_label = RichTextLabel.new()
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.bbcode_enabled = true
	_body_label.text = "Bem-vindo a Age of Mythology: Olympus!"
	root.add_child(_body_label)

	var btn := Button.new()
	btn.text = "FECHAR"
	btn.custom_minimum_size.y = 40
	btn.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(btn)

func set_message(title_text: String, body_bbcode: String) -> void:
	_title_label.text = title_text
	_body_label.text = body_bbcode

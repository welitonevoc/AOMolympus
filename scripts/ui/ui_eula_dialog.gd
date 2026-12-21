class_name UIEulaDialog
extends PanelContainer

## Diálogo de termos / EULA (equivalente a uieula.xmb).

signal accepted()
signal declined()

var _body: RichTextLabel

func _ready() -> void:
	custom_minimum_size = Vector2(520.0, 340.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.13, 0.96)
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

	var title := Label.new()
	title.text = "TERMOS DE USO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	_body = RichTextLabel.new()
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body.text = "Ao continuar, você concorda em jogar de forma justa e respeitar os termos da comunidade de Age of Mythology: Olympus."
	root.add_child(_body)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	root.add_child(btns)
	var btn_ok := Button.new()
	btn_ok.text = "ACEITAR"
	btn_ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ok.custom_minimum_size.y = 42
	btn_ok.pressed.connect(func() -> void:
		hide()
		accepted.emit()
	)
	btns.add_child(btn_ok)
	var btn_no := Button.new()
	btn_no.text = "RECUSAR"
	btn_no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_no.custom_minimum_size.y = 42
	btn_no.pressed.connect(func() -> void:
		hide()
		declined.emit()
	)
	btns.add_child(btn_no)

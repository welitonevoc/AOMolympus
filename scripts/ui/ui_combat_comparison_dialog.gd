class_name UICombatComparisonDialog
extends PanelContainer

## Comparação de combate lado a lado (equivalente a uicombatcomparison.xmb).

signal closed()

var _left_label: RichTextLabel
var _right_label: RichTextLabel

func _ready() -> void:
	custom_minimum_size = Vector2(520.0, 280.0)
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

	var title := Label.new()
	title.text = "COMPARAÇÃO DE COMBATE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 16)
	root.add_child(cols)

	_left_label = RichTextLabel.new()
	_left_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_label.bbcode_enabled = true
	cols.add_child(_left_label)

	_right_label = RichTextLabel.new()
	_right_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_label.bbcode_enabled = true
	cols.add_child(_right_label)

	var btn := Button.new()
	btn.text = "FECHAR"
	btn.custom_minimum_size.y = 40
	btn.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(btn)

func compare_units(left_stats: Dictionary, right_stats: Dictionary) -> void:
	_left_label.text = _fmt(left_stats)
	_right_label.text = _fmt(right_stats)

func _fmt(s: Dictionary) -> String:
	return "[color=#f0c96d][b]%s[/b][/color]\nHP: %s\nAtaque: %s\nArmadura: %s\nVel.: %s" % [
		String(s.get("name", "Unidade")),
		str(s.get("hp", 0)),
		str(s.get("attack", 0)),
		str(s.get("armor", 0)),
		str(s.get("speed", 0)),
	]

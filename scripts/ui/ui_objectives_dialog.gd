class_name UIObjectivesDialog
extends PanelContainer

## Diálogo de objetivos em partida (equivalente a uiobjectivesdialog.xmb).

signal closed()

var _list: VBoxContainer

func _ready() -> void:
	custom_minimum_size = Vector2(440.0, 320.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	add_theme_stylebox_override("panel", style)
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var title := Label.new()
	title.text = "OBJETIVOS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)

	var btn_close := Button.new()
	btn_close.text = "FECHAR"
	btn_close.custom_minimum_size.y = 42
	btn_close.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(btn_close)

func set_objectives(objectives: Array) -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	for entry: Variant in objectives:
		if not entry is Dictionary:
			continue
		var obj: Dictionary = entry
		var done: bool = bool(obj.get("completed", false))
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = "%s %s" % ["[✓]" if done else "[ ]", String(obj.get("text", ""))]
		lbl.add_theme_color_override("font_color", Color("#4ade80") if done else Color("#f3e5bd"))
		_list.add_child(lbl)

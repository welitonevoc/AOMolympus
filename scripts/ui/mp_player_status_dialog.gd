class_name MPPlayerStatusDialog
extends PanelContainer

## Diálogo de status e latência dos jogadores em partida (uiplayerstatusdialog.xmb).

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
	title.text = "STATUS DOS JOGADORES"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_list)

	var btn_close := Button.new()
	btn_close.text = "FECHAR"
	btn_close.custom_minimum_size.y = 42
	btn_close.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(btn_close)

func set_players(players: Array) -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	for entry: Variant in players:
		if not entry is Dictionary:
			continue
		var p: Dictionary = entry
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var name_lbl := Label.new()
		name_lbl.text = "%s (Eq. %d)" % [String(p.get("name", "Jogador")), int(p.get("team", 1))]
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
		row.add_child(name_lbl)
		var ping_ms: int = int(p.get("ping_ms", 0))
		var ping_lbl := Label.new()
		ping_lbl.text = "%d ms" % ping_ms
		ping_lbl.add_theme_color_override("font_color", Color("#4ade80") if ping_ms < 80 else (Color("#facc15") if ping_ms < 160 else Color("#f87171")))
		row.add_child(ping_lbl)
		var state_lbl := Label.new()
		state_lbl.text = String(p.get("status", "OK"))
		state_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		row.add_child(state_lbl)
		_list.add_child(row)

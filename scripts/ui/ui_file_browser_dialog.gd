class_name UIFileBrowserDialog
extends PanelContainer

## Navegador original de cenários, saves e jogos gravados (equivalente a uifilemanager.xmb).

signal file_selected(mode: String, path: String)
signal canceled()

var _title_label: Label
var _list: ItemList
var _empty_label: Label
var _mode: String = "save"
var _items: Array[String] = []

func _ready() -> void:
	custom_minimum_size = Vector2(460.0, 340.0)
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

	_title_label = Label.new()
	_title_label.text = "CARREGAR"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_title_label)
	root.add_child(HSeparator.new())

	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_list)

	_empty_label = Label.new()
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	_empty_label.visible = false
	root.add_child(_empty_label)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	root.add_child(btns)
	var ok_btn := Button.new()
	ok_btn.text = "ABRIR"
	ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_btn.custom_minimum_size.y = 42
	ok_btn.pressed.connect(_on_open)
	btns.add_child(ok_btn)
	var cancel_btn := Button.new()
	cancel_btn.text = "CANCELAR"
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size.y = 42
	cancel_btn.pressed.connect(func() -> void:
		hide()
		canceled.emit()
	)
	btns.add_child(cancel_btn)

func open_mode(mode: String) -> void:
	_mode = mode
	_items.clear()
	_list.clear()
	if mode == "scenario":
		_title_label.text = "CARREGAR CENÁRIO"
		var f := FileAccess.open("res://data/scenarios_triggers_catalog.json", FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				for s: Variant in parsed.get("scenarios", []):
					if s is Dictionary:
						var path: String = String(s.get("file", ""))
						_items.append(path)
						_list.add_item(String(s.get("id", path)))
	elif mode == "replay":
		_title_label.text = "JOGOS GRAVADOS"
		_scan_dir("user://replays")
	else:
		_title_label.text = "CARREGAR JOGO"
		_scan_dir("user://saves")
	_empty_label.visible = _items.is_empty()
	_empty_label.text = "Nenhum arquivo encontrado." if _items.is_empty() else ""
	show()

func _scan_dir(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir():
			_items.append(dir_path + "/" + fname)
			_list.add_item(fname)
		fname = dir.get_next()
	dir.list_dir_end()

func _on_open() -> void:
	var sel: PackedInt32Array = _list.get_selected_items()
	if sel.is_empty():
		return
	var idx: int = sel[0]
	if idx >= 0 and idx < _items.size():
		hide()
		file_selected.emit(_mode, _items[idx])

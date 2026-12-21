class_name HistoryScreen
extends Control

## Tela de Enciclopédia / Lore do AoM (baseada em extraido/history2/).

signal closed()

const CATALOG_PATH: String = "res://data/history_sounds_catalog.json"

var _entries: Array = []
var _filtered: Array = []
var _search_input: LineEdit
var _list: ItemList
var _detail_title: Label
var _detail_body: RichTextLabel

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_entries()
	_build_ui()
	_apply_filter("")

func _load_entries() -> void:
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_entries = parsed.get("history", [])

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0b2620")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "ENCICLOPÉDIA DO OLIMPO (%d entradas)" % _entries.size()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	header.add_child(title)
	var btn_close := Button.new()
	btn_close.text = "FECHAR"
	btn_close.custom_minimum_size = Vector2(120, 42)
	btn_close.pressed.connect(func() -> void: closed.emit())
	header.add_child(btn_close)

	_search_input = LineEdit.new()
	_search_input.placeholder_text = "Buscar deus, unidade, edifício ou mito..."
	_search_input.custom_minimum_size.y = 40
	_search_input.text_changed.connect(_apply_filter)
	root.add_child(_search_input)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	root.add_child(split)

	_list = ItemList.new()
	_list.custom_minimum_size.x = 300
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.item_selected.connect(_on_item_selected)
	split.add_child(_list)

	var detail_panel := PanelContainer.new()
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	detail_panel.add_theme_stylebox_override("panel", style)
	split.add_child(detail_panel)

	var detail_vbox := VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 8)
	detail_panel.add_child(detail_vbox)
	_detail_title = Label.new()
	_detail_title.text = "Selecione um item"
	_detail_title.add_theme_font_size_override("font_size", 20)
	_detail_title.add_theme_color_override("font_color", Color("#f0c96d"))
	detail_vbox.add_child(_detail_title)
	_detail_body = RichTextLabel.new()
	_detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_body.text = ""
	detail_vbox.add_child(_detail_body)

func _apply_filter(query: String) -> void:
	var q: String = query.strip_edges().to_lower()
	_filtered.clear()
	_list.clear()
	for entry: Variant in _entries:
		if not entry is Dictionary:
			continue
		var d: Dictionary = entry
		var id_str: String = String(d.get("id", ""))
		if q.is_empty() or id_str.contains(q):
			_filtered.append(d)
			_list.add_item(id_str.replace("_", " ").capitalize())
			if _filtered.size() >= 200:
				break

func _on_item_selected(index: int) -> void:
	if index < 0 or index >= _filtered.size():
		return
	var d: Dictionary = _filtered[index]
	_detail_title.text = String(d.get("id", "")).replace("_", " ").capitalize()
	_detail_body.text = "Fonte original: %s\nTamanho: %d bytes" % [String(d.get("file", "")), int(d.get("size_bytes", 0))]

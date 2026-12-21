extends ConfirmationDialog
## Seleção visual baseada em uigodpicker.xmb e uimappicker.xmb.
signal choice_confirmed(index: int)
var _entries: Array[Dictionary] = []
var _selected: int = 0
var _page: int = 0
var _grid: GridContainer
var _caption: Label
var _page_label: Label
var _previous: Button
var _next: Button
var _cards: Array[Button] = []
const PAGE_SIZE: int = 12

func _ready() -> void:
	get_ok_button().text = "OK"
	get_cancel_button().text = "Cancelar"
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	add_child(root)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	root.add_child(_grid)
	_caption = Label.new()
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_caption)
	var pages := HBoxContainer.new()
	pages.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(pages)
	_previous = Button.new()
	_previous.text = "◀"
	_previous.custom_minimum_size = Vector2(56, 48)
	_previous.pressed.connect(func() -> void: _page -= 1; _render())
	pages.add_child(_previous)
	_page_label = Label.new()
	pages.add_child(_page_label)
	_next = Button.new()
	_next.text = "▶"
	_next.custom_minimum_size = Vector2(56, 48)
	_next.pressed.connect(func() -> void: _page += 1; _render())
	pages.add_child(_next)
	confirmed.connect(func() -> void: choice_confirmed.emit(_selected))

func open_picker(heading: String, entries: Array[Dictionary], selected: int) -> void:
	title = heading
	_entries = entries
	if _entries.is_empty():
		_selected = 0
		_caption.text = "Nenhuma opção disponível."
		get_ok_button().disabled = true
		popup_centered_clamped(Vector2i(640, 560), 0.94)
		return
	_selected = clampi(selected, 0, entries.size() - 1)
	get_ok_button().disabled = false
	_page = floori(float(_selected) / PAGE_SIZE)
	_grid.columns = 4 if get_viewport().get_visible_rect().size.x >= 640 else 2
	_render()
	popup_centered_clamped(Vector2i(640, 560), 0.94)

func _render() -> void:
	if _entries.is_empty():
		_caption.text = "Nenhuma opção disponível."
		_previous.disabled = true
		_next.disabled = true
		return
	for card: Button in _cards:
		_grid.remove_child(card)
		card.queue_free()
	_cards.clear()
	for index: int in range(_page * PAGE_SIZE, mini((_page + 1) * PAGE_SIZE, _entries.size())):
		var entry: Dictionary = _entries[index]
		var card := Button.new()
		card.text = String(entry.get("label", ""))
		card.toggle_mode = true
		card.button_pressed = index == _selected
		card.custom_minimum_size = Vector2(128, 112)
		card.expand_icon = true
		card.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		card.add_theme_constant_override("icon_max_width", 80)
		var path: String = String(entry.get("texture", ""))
		if ResourceLoader.exists(path):
			card.icon = load(path) as Texture2D
		card.pressed.connect(_select.bind(index))
		card.focus_mode = Control.FOCUS_ALL
		_grid.add_child(card)
		_cards.append(card)
	_caption.text = String(_entries[_selected].get("label", ""))
	_previous.disabled = _page == 0
	_next.disabled = (_page + 1) * PAGE_SIZE >= _entries.size()
	_page_label.text = "Página %d / %d" % [_page + 1, ceili(float(_entries.size()) / PAGE_SIZE)]

func _select(index: int) -> void:
	_selected = index
	_render()

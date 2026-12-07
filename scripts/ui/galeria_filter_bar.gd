class_name GaleriaFilterBar
extends Control

## ============================================================================
## GaleriaFilterBar — Barra de filtros mobile-first + Lista moderna em Grid
## T2.1: Grid Cards 128px, Preview Hover, Agrupamento Categoria, Favoritos, Recentes
## T2.3: TabBar Swipe, BottomSheet, Autocomplete, Chips Ativos
## ============================================================================

signal filters_changed(filters: Dictionary)
signal item_selected(unit_data: Dictionary, model_path: String)
signal biome_changed(biome_id: String)

# ─── Referências (Autoloads) ─────────────────────────────────────────────────
@onready var pantheon_catalog: PantheonCatalog = PantheonCatalog
@onready var olympus_unit_catalog: OlympusUnitCatalog = OlympusUnitCatalog

# ─── UI Nodes (criados dinamicamente) ────────────────────────────────────────
var _vbox_root: VBoxContainer
var _tab_bar: TabBar
var _filter_stack: VBoxContainer
var _option_pantheon: OptionButton
var _option_god: OptionButton
var _option_type: OptionButton
var _option_era: OptionButton
var _autocomplete: Control
var _search_box: LineEdit
var _btn_clear_search: Button
var _chips_container: HBoxContainer
var _scroll_list: ScrollContainer
var _grid_container: GridContainer
var _lbl_count: Label
var _bottom_sheet: PanelContainer
var _bottom_sheet_content: VBoxContainer
var _is_bottom_sheet_open: bool = false

# Filtros avançados (BottomSheet)
var _adv_option_sort: OptionButton
var _adv_option_era: OptionButton
var _adv_preset_hbox: HBoxContainer

# ─── Estado ──────────────────────────────────────────────────────────────────
var _current_pantheon: String = "greek"
var _current_god: String = "zeus_major"
var _current_type: String = "all"
var _current_era: int = 1
var _search_text: String = ""
var _sort_by: String = "name"
var _sort_reverse: bool = false
var _available_items: Array[Dictionary] = []
var _filtered_items: Array[Dictionary] = []
var _thumbnail_gen: Node = null
var _card_widgets: Dictionary = {}  # item_id -> {card, btn_fav, lbl_name, thumb_64, thumb_256}
var _favorites: Array[String] = []
var _recents: Array[String] = []
var _active_tab: int = 0  # 0=Panteão, 1=Deus, 2=Tipo, 3=Era, 4=Busca

var _unit_type_options: Array[Dictionary] = [
	{"id": "all", "label": "📋 Todos"},
	{"id": "aldeao", "label": "👨‍🌾 Aldeões"},
	{"id": "infantry", "label": "🛡️ Infantaria"},
	{"id": "archer", "label": "🏹 Arqueiros"},
	{"id": "cavalry", "label": "🐎 Cavalaria"},
	{"id": "siege", "label": "🏰 Cerco"},
	{"id": "mythic", "label": "🏛️ Unidades Míticas"},
	{"id": "hero", "label": "⭐ Heróis"},
	{"id": "divine", "label": "⚡ Deuses Maiores (T5)"},
	{"id": "building", "label": "🏗️ Construções"},
	{"id": "ship", "label": "⛵ Navios"},
]

var _tab_labels: Array[String] = ["⚡ Panteão", "⛪ Deus", "🏷️ Tipo", "🏛️ Era", "🔍 Busca"]

# ─── Inicialização ────────────────────────────────────────────────────────────

func _ready() -> void:
	_build_ui()
	_load_persistent_data()
	_populate_pantheons()
	_on_tab_changed(0)
	_setup_thumbnail_gen()
	_apply_theme()

func _setup_thumbnail_gen() -> void:
	_thumbnail_gen = GaleriaThumbnailGenerator.new()
	add_child(_thumbnail_gen)
	if _thumbnail_gen.has_method("thumbnail_ready"):
		_thumbnail_gen.thumbnail_ready.connect(_on_thumbnail_ready)
	if _thumbnail_gen.has_method("thumbnail_ready_dual"):
		_thumbnail_gen.thumbnail_ready_dual.connect(_on_thumbnail_ready_dual)

func _on_thumbnail_ready(item_id: String, texture: Texture2D, p_size: int) -> void:
	if _card_widgets.has(item_id):
		var card_data = _card_widgets[item_id]
		if p_size == 64 and card_data.thumb_64:
			card_data.thumb_64.texture = texture
		elif p_size == 256 and card_data.thumb_256:
			card_data.thumb_256.texture = texture

func _on_thumbnail_ready_dual(item_id: String, texture_64: Texture2D, texture_256: Texture2D) -> void:
	if _card_widgets.has(item_id):
		var card_data = _card_widgets[item_id]
		if card_data.thumb_64:
			card_data.thumb_64.texture = texture_64
		if card_data.thumb_256:
			card_data.thumb_256.texture = texture_256

# ─── UI Construction ──────────────────────────────────────────────────────────

func _build_ui() -> void:
	_vbox_root = VBoxContainer.new()
	add_child(_vbox_root)
	_vbox_root.anchors_preset = Control.PRESET_FULL_RECT
	_vbox_root.add_theme_constant_override("separation", 4)

	# Título + Contador
	var title_hbox: HBoxContainer = HBoxContainer.new()
	_vbox_root.add_child(title_hbox)

	var lbl_title: Label = Label.new()
	lbl_title.text = "🔍 GALERIA 3D"
	lbl_title.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_title.add_theme_font_size_override("font_size", 18)
	title_hbox.add_child(lbl_title)

	# Botão Biomas
	var btn_biomes: Button = Button.new()
	btn_biomes.text = "🌍 Biomas"
	btn_biomes.tooltip_text = "Visualizar biomas, fauna e recursos"
	btn_biomes.custom_minimum_size = Vector2(100, 36)
	btn_biomes.pressed.connect(_open_biome_preview)
	title_hbox.add_child(btn_biomes)

	_lbl_count = Label.new()
	_lbl_count.text = "0 itens"
	_lbl_count.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	_lbl_count.add_theme_font_size_override("font_size", 12)
	_lbl_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_hbox.add_child(_lbl_count)

	# TabBar para filtros (mobile-first: swipe horizontal)
	_tab_bar = TabBar.new()
	_tab_bar.tab_close_display_policy = TabBar.CLOSE_BUTTON_SHOW_NEVER
	_tab_bar.max_tab_width = 140
	for i in range(_tab_labels.size()):
		_tab_bar.add_tab(_tab_labels[i])
	_tab_bar.current_tab = 0
	_tab_bar.tab_changed.connect(_on_tab_changed)
	_vbox_root.add_child(_tab_bar)

	# StackContainer para painéis de filtro por aba
	_filter_stack = VBoxContainer.new()
	_filter_stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vbox_root.add_child(_filter_stack)

	# --- Aba 0: Panteão ---
	var pantheon_panel = _create_pantheon_panel()
	_filter_stack.add_child(pantheon_panel)

	# --- Aba 1: Deus Maior ---
	var god_panel = _create_god_panel()
	_filter_stack.add_child(god_panel)

	# --- Aba 2: Tipo ---
	var type_panel = _create_type_panel()
	_filter_stack.add_child(type_panel)

	# --- Aba 3: Era ---
	var era_panel = _create_era_panel()
	_filter_stack.add_child(era_panel)

	# --- Aba 4: Busca ---
	var search_panel = _create_search_panel()
	_filter_stack.add_child(search_panel)

	# Chips de filtros ativos
	var chips_scroll: ScrollContainer = ScrollContainer.new()
	chips_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	chips_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chips_scroll.custom_minimum_size = Vector2(0, 36)
	_vbox_root.add_child(chips_scroll)

	_chips_container = HBoxContainer.new()
	_chips_container.add_theme_constant_override("separation", 6)
	chips_scroll.add_child(_chips_container)
	_update_chips()

	# Separador
	var sep: HSeparator = HSeparator.new()
	_vbox_root.add_child(sep)

	# Lista de itens (GridContainer dentro de ScrollContainer)
	_scroll_list = ScrollContainer.new()
	_scroll_list.custom_minimum_size = Vector2(0, 300)
	_scroll_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll_list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_vbox_root.add_child(_scroll_list)

	_grid_container = GridContainer.new()
	_grid_container.columns = 1
	_grid_container.add_theme_constant_override("h_separation", 8)
	_grid_container.add_theme_constant_override("v_separation", 8)
	_grid_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_list.add_child(_grid_container)

	# BottomSheet para filtros avançados
	_build_bottom_sheet()

func _create_pantheon_panel() -> Control:
	var panel = MarginContainer.new()
	panel.add_theme_constant_override("margin_left", 16)
	panel.add_theme_constant_override("margin_right", 16)
	panel.add_theme_constant_override("margin_top", 12)
	panel.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = "PANTEÃO"
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl)

	var option: OptionButton = _create_option_button()
	_option_pantheon = option
	option.item_selected.connect(_on_pantheon_changed)
	vbox.add_child(option)

	return panel

func _create_god_panel() -> Control:
	var panel = MarginContainer.new()
	panel.add_theme_constant_override("margin_left", 16)
	panel.add_theme_constant_override("margin_right", 16)
	panel.add_theme_constant_override("margin_top", 12)
	panel.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = "DEUS MAIOR"
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl)

	var option: OptionButton = _create_option_button()
	_option_god = option
	option.item_selected.connect(_on_god_changed)
	vbox.add_child(option)

	return panel

func _create_type_panel() -> Control:
	var panel = MarginContainer.new()
	panel.add_theme_constant_override("margin_left", 16)
	panel.add_theme_constant_override("margin_right", 16)
	panel.add_theme_constant_override("margin_top", 12)
	panel.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = "TIPO DE UNIDADE"
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl)

	var option: OptionButton = _create_option_button()
	_option_type = option
	for opt in _unit_type_options:
		option.add_item(opt["label"])
	option.selected = 0
	option.item_selected.connect(_on_type_changed)
	vbox.add_child(option)

	return panel

func _create_era_panel() -> Control:
	var panel = MarginContainer.new()
	panel.add_theme_constant_override("margin_left", 16)
	panel.add_theme_constant_override("margin_right", 16)
	panel.add_theme_constant_override("margin_top", 12)
	panel.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = "ERA"
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl)

	var option: OptionButton = _create_option_button()
	_option_era = option
	var era_labels: Array[String] = [
		"🏛️ Era 1 (Arcaica)",
		"⚔️ Era 2 (Clássica)",
		"🛡️ Era 3 (Heroica)",
		"👑 Era 4 (Mítica)",
		"⚡ Era 5 (Titãs)"
	]
	for el in era_labels:
		option.add_item(el)
	option.selected = 0
	option.item_selected.connect(_on_era_changed)
	vbox.add_child(option)

	return panel

func _create_search_panel() -> Control:
	var panel = MarginContainer.new()
	panel.add_theme_constant_override("margin_left", 16)
	panel.add_theme_constant_override("margin_right", 16)
	panel.add_theme_constant_override("margin_top", 12)
	panel.add_theme_constant_override("margin_bottom", 12)

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = "BUSCA RÁPIDA"
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl)

	var search_hbox: HBoxContainer = HBoxContainer.new()
	vbox.add_child(search_hbox)

	_search_box = LineEdit.new()
	_search_box.placeholder_text = "Filtrar por nome, tag, categoria..."
	_search_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_box.add_theme_font_size_override("font_size", 14)
	_search_box.text_changed.connect(_on_search_changed)
	search_hbox.add_child(_search_box)

	_btn_clear_search = Button.new()
	_btn_clear_search.text = "✕"
	_btn_clear_search.custom_minimum_size = Vector2(40, 40)
	_btn_clear_search.tooltip_text = "Limpar busca"
	_btn_clear_search.pressed.connect(_on_clear_search)
	search_hbox.add_child(_btn_clear_search)

	# Autocomplete popup (simplificado: usa ItemList como dropdown)
	var _autocomplete_list: ItemList = ItemList.new()
	_autocomplete_list.visible = false
	_autocomplete_list.custom_minimum_size = Vector2(0, 150)
	_autocomplete_list.max_text_lines = 1
	_autocomplete_list.item_selected.connect(_on_autocomplete_selected)
	vbox.add_child(_autocomplete_list)
	_autocomplete = _autocomplete_list

	return panel

func _create_option_button() -> OptionButton:
	var btn: OptionButton = OptionButton.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 44)
	btn.add_theme_font_size_override("font_size", 14)
	return btn

func _build_bottom_sheet() -> void:
	_bottom_sheet = PanelContainer.new()
	_bottom_sheet.theme_type_variation = "panel"
	_bottom_sheet.anchors_preset = Control.PRESET_BOTTOM_WIDE
	_bottom_sheet.anchor_top = 1.0
	_bottom_sheet.offset_top = 0
	_bottom_sheet.offset_bottom = 0
	_bottom_sheet.visible = false
	_bottom_sheet.add_theme_constant_override("margin_top", 0)
	_bottom_sheet.add_theme_constant_override("margin_bottom", 0)
	_bottom_sheet.add_theme_constant_override("margin_left", 0)
	_bottom_sheet.add_theme_constant_override("margin_right", 0)
	add_child(_bottom_sheet)

	_bottom_sheet_content = VBoxContainer.new()
	_bottom_sheet.add_child(_bottom_sheet_content)
	_bottom_sheet_content.add_theme_constant_override("separation", 12)
	_bottom_sheet_content.add_theme_constant_override("margin_top", 16)
	_bottom_sheet_content.add_theme_constant_override("margin_bottom", 16)
	_bottom_sheet_content.add_theme_constant_override("margin_left", 16)
	_bottom_sheet_content.add_theme_constant_override("margin_right", 16)

	# Handle
	var handle: Control = Control.new()
	handle.custom_minimum_size = Vector2(40, 4)
	handle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var handle_sb: StyleBoxFlat = StyleBoxFlat.new()
	handle_sb.bg_color = _theme_color("separator_color")
	handle_sb.corner_radius_top_left = 2
	handle_sb.corner_radius_top_right = 2
	handle_sb.corner_radius_bottom_left = 2
	handle_sb.corner_radius_bottom_right = 2
	handle.add_theme_stylebox_override("panel", handle_sb)
	_bottom_sheet_content.add_child(handle)

	# Título
	var lbl_bs: Label = Label.new()
	lbl_bs.text = "⚙️ FILTROS AVANÇADOS"
	lbl_bs.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_bs.add_theme_font_size_override("font_size", 16)
	lbl_bs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bottom_sheet_content.add_child(lbl_bs)

	var sep_bs: HSeparator = HSeparator.new()
	_bottom_sheet_content.add_child(sep_bs)

	# Ordenação
	var lbl_sort: Label = Label.new()
	lbl_sort.text = "ORDENAR POR"
	lbl_sort.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl_sort.add_theme_font_size_override("font_size", 12)
	_bottom_sheet_content.add_child(lbl_sort)

	_adv_option_sort = _create_option_button()
	var sort_options: Array[Dictionary] = [
		{"id": "name", "label": "📛 Nome"},
		{"id": "era", "label": "🏛️ Era"},
		{"id": "cost", "label": "💰 Custo"},
		{"id": "power", "label": "⚔️ Poder"},
	]
	for opt in sort_options:
		_adv_option_sort.add_item(opt["label"])
	_adv_option_sort.selected = 0
	_adv_option_sort.item_selected.connect(_on_sort_changed)
	_bottom_sheet_content.add_child(_adv_option_sort)

	# Era (filtro universal)
	var lbl_era: Label = Label.new()
	lbl_era.text = "ERA (TODOS TIPOS)"
	lbl_era.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl_era.add_theme_font_size_override("font_size", 12)
	_bottom_sheet_content.add_child(lbl_era)

	_adv_option_era = _create_option_button()
	var era_labels: Array[String] = [
		"📋 Todas",
		"🏛️ Era 1 (Arcaica)",
		"⚔️ Era 2 (Clássica)",
		"🛡️ Era 3 (Heroica)",
		"👑 Era 4 (Mítica)",
		"⚡ Era 5 (Titãs)"
	]
	for el in era_labels:
		_adv_option_era.add_item(el)
	_adv_option_era.selected = 0
	_adv_option_era.item_selected.connect(_on_adv_era_changed)
	_bottom_sheet_content.add_child(_adv_option_era)

	# Presets rápidos
	var lbl_preset: Label = Label.new()
	lbl_preset.text = "PRESETS RÁPIDOS"
	lbl_preset.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl_preset.add_theme_font_size_override("font_size", 12)
	_bottom_sheet_content.add_child(lbl_preset)

	_adv_preset_hbox = HBoxContainer.new()
	_adv_preset_hbox.add_theme_constant_override("separation", 8)
	_adv_preset_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bottom_sheet_content.add_child(_adv_preset_hbox)

	var preset_data: Array[Dictionary] = [
		{"id": "aldeoes", "label": "👨‍🌾 Aldeões", "type": "aldeao"},
		{"id": "t5", "label": "⚡ T5 (Divinos)", "type": "divine"},
		{"id": "miticas", "label": "🏛️ Míticas", "type": "mythic"},
		{"id": "herois", "label": "⭐ Heróis", "type": "hero"},
		{"id": "construcoes", "label": "🏗️ Construções", "type": "building"},
		{"id": "navios", "label": "⛵ Navios", "type": "ship"},
	]
	for preset in preset_data:
		var btn: Button = Button.new()
		btn.text = preset["label"]
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		btn.custom_minimum_size = Vector2(100, 36)
		btn.pressed.connect(_apply_preset.bind(preset))
		_adv_preset_hbox.add_child(btn)

	# Botão fechar
	var btn_close: Button = Button.new()
	btn_close.text = "✕ Fechar"
	btn_close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_close.custom_minimum_size = Vector2(0, 44)
	btn_close.pressed.connect(_toggle_bottom_sheet)
	_bottom_sheet_content.add_child(btn_close)

# ─── Persistência (Favoritos + Recentes) ────────────────────────────────────

func _load_persistent_data() -> void:
	var fav_file = FileAccess.open("user://gallery_favorites.json", FileAccess.READ)
	if fav_file:
		var data = JSON.parse_string(fav_file.get_as_text())
		if data is Array:
			_favorites.clear()
			for item in data:
				_favorites.append(String(item))
		fav_file.close()

	var rec_file = FileAccess.open("user://gallery_recents.json", FileAccess.READ)
	if rec_file:
		var data = JSON.parse_string(rec_file.get_as_text())
		if data is Array:
			_recents.clear()
			for item in data:
				_recents.append(String(item))
		rec_file.close()

func _save_favorites() -> void:
	var fav_file = FileAccess.open("user://gallery_favorites.json", FileAccess.WRITE)
	if fav_file:
		fav_file.store_string(JSON.stringify(_favorites))
		fav_file.close()

func _save_recents() -> void:
	var rec_file = FileAccess.open("user://gallery_recents.json", FileAccess.WRITE)
	if rec_file:
		rec_file.store_string(JSON.stringify(_recents))
		rec_file.close()

func _toggle_favorite(item_id: String) -> void:
	if _favorites.has(item_id):
		_favorites.erase(item_id)
	else:
		_favorites.append(item_id)
	_save_favorites()
	_rebuild_grid()

func _add_recent(item_id: String) -> void:
	_recents.erase(item_id)
	_recents.insert(0, item_id)
	if _recents.size() > 20:
		_recents.resize(20)
	_save_recents()

# ─── Handlers de Abas ────────────────────────────────────────────────────────

func _on_tab_changed(tab: int) -> void:
	_active_tab = tab
	_filter_stack.get_child(tab).visible = true
	for i in range(_filter_stack.get_child_count()):
		if i != tab:
			_filter_stack.get_child(i).visible = false

func _on_tab_scroll(offset: float) -> void:
	# Swipe visual feedback
	pass

# ─── Handlers de Filtros ─────────────────────────────────────────────────────

func _on_pantheon_changed(index: int) -> void:
	var pantheons: Array = pantheon_catalog.PANTHEON_ORDER
	if index >= 0 and index < pantheons.size():
		_current_pantheon = pantheons[index]
		_current_god = pantheon_catalog.PANTHEONS[_current_pantheon].get("deity_slug", "") + "_major"
		_rebuild_god_options()
		_current_era = 1
		if _option_era:
			_option_era.selected = 0
		if _adv_option_era:
			_adv_option_era.selected = 0
		_rebuild_grid()
		_emit_filters_changed()

func _rebuild_god_options() -> void:
	if not _option_god:
		return
	_option_god.clear()
	var gods: Array[String] = _get_major_gods_for_pantheon(_current_pantheon)
	for g in gods:
		var display: String = _get_god_display(g)
		_option_god.add_item(display)

	var idx: int = gods.find(_current_god)
	if idx >= 0:
		_option_god.selected = idx
	elif gods.size() > 0:
		_current_god = gods[0]
		_option_god.selected = 0

func _on_god_changed(index: int) -> void:
	var gods: Array[String] = _get_major_gods_for_pantheon(_current_pantheon)
	if index >= 0 and index < gods.size():
		_current_god = gods[index]
		_rebuild_grid()
		_emit_filters_changed()

func _on_type_changed(index: int) -> void:
	if index >= 0 and index < _unit_type_options.size():
		_current_type = _unit_type_options[index]["id"]
		_current_era = 1
		if _option_era:
			_option_era.selected = 0
		if _adv_option_era:
			_adv_option_era.selected = 0
		_rebuild_grid()
		_emit_filters_changed()

func _on_era_changed(index: int) -> void:
	var eras: Array[int] = [1, 2, 3, 4, 5]
	if index >= 0 and index < eras.size():
		_current_era = eras[index]
		_rebuild_grid()
		_emit_filters_changed()

func _on_adv_era_changed(index: int) -> void:
	var eras: Array[int] = [0, 1, 2, 3, 4, 5]  # 0 = todas
	if index >= 0 and index < eras.size():
		_current_era = eras[index]
		if index == 0:
			_current_era = 0  # especial: todas
		_rebuild_grid()
		_emit_filters_changed()

func _on_search_changed(text: String) -> void:
	_search_text = text.strip_edges().to_lower()
	_update_autocomplete()
	_rebuild_grid()
	_emit_filters_changed()

func _update_autocomplete() -> void:
	if not _autocomplete:
		return
	if _search_text.length() < 2:
		_autocomplete.visible = false
		return

	var suggestions: Array[String] = []
	var all_units = olympus_unit_catalog.get_all_units_by_pantheon(_current_pantheon)
	for unit in all_units:
		var name = unit.get("display_name", unit.get("id", "")).to_lower()
		if name.contains(_search_text) and not suggestions.has(name):
			suggestions.append(unit.get("display_name", unit.get("id", "")))
		var tags = unit.get("tags", [])
		for tag in tags:
			var t = String(tag).to_lower()
			if t.contains(_search_text) and not suggestions.has(t):
				suggestions.append(String(tag))

	suggestions.sort()
	_autocomplete.clear()
	for s in suggestions:
		_autocomplete.add_item(s)
	_autocomplete.visible = suggestions.size() > 0

func _on_autocomplete_selected(index: int) -> void:
	if _autocomplete and index >= 0:
		_search_box.text = _autocomplete.get_item_text(index)
		_on_search_changed(_autocomplete.get_item_text(index))
		_autocomplete.visible = false

func _on_clear_search() -> void:
	_search_box.text = ""
	_search_text = ""
	_rebuild_grid()
	_emit_filters_changed()

func _on_sort_changed(index: int) -> void:
	var sort_options: Array[String] = ["name", "era", "cost", "power"]
	if index >= 0 and index < sort_options.size():
		_sort_by = sort_options[index]
		_rebuild_grid()
		_emit_filters_changed()

func _apply_preset(preset: Dictionary) -> void:
	if preset.has("type"):
		_current_type = preset["type"]
		for i in range(_unit_type_options.size()):
			if _unit_type_options[i]["id"] == _current_type:
				if _option_type:
					_option_type.selected = i
				break
		_rebuild_grid()
		_emit_filters_changed()

# ─── Chips de Filtros Ativos ─────────────────────────────────────────────────

func _update_chips() -> void:
	for child in _chips_container.get_children():
		child.queue_free()

	var chips: Array[Dictionary] = []

	# Panteão
	var pantheon_data = pantheon_catalog.PANTHEONS[_current_pantheon]
	chips.append({
		"label": "%s %s" % [_get_pantheon_icon(_current_pantheon), pantheon_data.get("name", _current_pantheon)],
		"removable": false,
		"color": _theme_color("accent_color")
	})

	# Deus
	chips.append({
		"label": _get_god_display(_current_god),
		"removable": true,
		"action": "god",
		"color": _theme_color("warning_color")
	})

	# Tipo
	if _current_type != "all":
		var type_label = "📋 Todos"
		for opt in _unit_type_options:
			if opt["id"] == _current_type:
				type_label = opt["label"]
				break
		chips.append({
			"label": type_label,
			"removable": true,
			"action": "type",
			"color": _theme_color("success_color")
		})

	# Era
	if _current_era > 0:
		var era_names = ["", "🏛️ Era 1", "⚔️ Era 2", "🛡️ Era 3", "👑 Era 4", "⚡ Era 5"]
		chips.append({
			"label": era_names[_current_era],
			"removable": true,
			"action": "era",
			"color": Color(0.6, 0.4, 0.9)
		})

	# Busca
	if _search_text != "":
		chips.append({
			"label": "🔍 \"%s\"" % _search_text,
			"removable": true,
			"action": "search",
			"color": _theme_color("error_color")
		})

	for chip_data in chips:
		var chip_hbox: HBoxContainer = HBoxContainer.new()
		chip_hbox.add_theme_constant_override("separation", 4)

		var lbl: Label = Label.new()
		lbl.text = chip_data["label"]
		lbl.add_theme_color_override("font_color", Color(1, 1, 1))
		lbl.add_theme_font_size_override("font_size", 11)
		chip_hbox.add_child(lbl)

		if chip_data["removable"]:
			var btn_x: Button = Button.new()
			btn_x.text = "✕"
			btn_x.custom_minimum_size = Vector2(20, 20)
			btn_x.add_theme_font_size_override("font_size", 10)
			btn_x.pressed.connect(_remove_chip.bind(chip_data["action"]))
			chip_hbox.add_child(btn_x)

		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = chip_data["color"]
		sb.corner_radius_top_left = 12
		sb.corner_radius_top_right = 12
		sb.corner_radius_bottom_left = 12
		sb.corner_radius_bottom_right = 12
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		chip_hbox.add_theme_stylebox_override("panel", sb)

		_chips_container.add_child(chip_hbox)

func _remove_chip(action: String) -> void:
	match action:
		"god":
			_current_god = _get_major_gods_for_pantheon(_current_pantheon)[0]
			if _option_god:
				_option_god.selected = 0
		"type":
			_current_type = "all"
			if _option_type:
				_option_type.selected = 0
		"era":
			_current_era = 1
			if _option_era:
				_option_era.selected = 0
			if _adv_option_era:
				_adv_option_era.selected = 0
		"search":
			_search_box.text = ""
			_search_text = ""
	_rebuild_grid()
	_emit_filters_changed()

# ─── BottomSheet ─────────────────────────────────────────────────────────────

func _toggle_bottom_sheet() -> void:
	_is_bottom_sheet_open = not _is_bottom_sheet_open
	_bottom_sheet.visible = _is_bottom_sheet_open
	if _is_bottom_sheet_open:
		_bottom_sheet.global_position = Vector2(0, get_viewport_rect().size.y)
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(_bottom_sheet, "global_position:y", get_viewport_rect().size.y - _bottom_sheet.get_rect().size.y, 0.3)
	else:
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_IN)
		tween.tween_property(_bottom_sheet, "global_position:y", get_viewport_rect().size.y, 0.2)

# ─── Grid de Cards (T2.1) ────────────────────────────────────────────────────

func _rebuild_grid() -> void:
	# Limpar grid
	for child in _grid_container.get_children():
		child.queue_free()
	_card_widgets.clear()

	_available_items = _fetch_filtered_items()
	_sort_available_items()

	if _available_items.is_empty():
		_lbl_count.text = "0 itens"
		var lbl_empty: Label = Label.new()
		lbl_empty.text = "Nenhuma unidade encontrada\nTente ajustar os filtros"
		lbl_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl_empty.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		lbl_empty.add_theme_font_size_override("font_size", 14)
		lbl_empty.custom_minimum_size = Vector2(0, 200)
		lbl_empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_empty.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_grid_container.add_child(lbl_empty)
		return

	_lbl_count.text = "%d itens" % _available_items.size()

	# Seções: Favoritos, Recentes, Categorias
	var sections: Array[Dictionary] = []

	# Favoritos
	var fav_items: Array[Dictionary] = []
	for item in _available_items:
		var item_id = String(item.unit_data.get("id", "unknown"))
		if _favorites.has(item_id):
			fav_items.append(item)
	if fav_items.size() > 0:
		sections.append({"title": "⭐ Favoritos", "items": fav_items, "collapsible": true, "expanded": true})

	# Recentes
	var recent_items: Array[Dictionary] = []
	for item_id in _recents:
		for item in _available_items:
			if String(item.unit_data.get("id", "unknown")) == item_id:
				recent_items.append(item)
				break
	if recent_items.size() > 0:
		sections.append({"title": "🕒 Recentes (%d)" % recent_items.size(), "items": recent_items, "collapsible": true, "expanded": true})

	# Por categoria
	var by_category: Dictionary = {}
	for item in _available_items:
		var cat = _get_item_category(item.unit_data)
		if not by_category.has(cat):
			by_category[cat] = []
		by_category[cat].append(item)

	var cat_order = ["aldeao", "infantry", "archer", "cavalry", "siege", "mythic", "hero", "divine", "building", "ship"]
	for cat in cat_order:
		if by_category.has(cat) and by_category[cat].size() > 0:
			sections.append({"title": _get_category_section_title(cat), "items": by_category[cat], "collapsible": true, "expanded": false})

	# Renderizar seções
	for section in sections:
		_render_section(section)

func _render_section(section: Dictionary) -> void:
	var title = section["title"]
	var items = section["items"]
	var collapsible = section["collapsible"]
	var expanded = section["expanded"]

	# Header da seção
	var header_hbox: HBoxContainer = HBoxContainer.new()
	header_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_container.add_child(header_hbox)

	var lbl: Label = Label.new()
	lbl.text = title
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 13)
	header_hbox.add_child(lbl)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(spacer)

	var is_open: bool = true
	if collapsible:
		var btn_toggle: Button = Button.new()
		btn_toggle.text = "▲" if is_open else "▼"
		btn_toggle.custom_minimum_size = Vector2(24, 24)
		btn_toggle.add_theme_font_size_override("font_size", 10)
		btn_toggle.pressed.connect(_toggle_section.bind(section, header_hbox))
		header_hbox.add_child(btn_toggle)
		section["header"] = header_hbox
		section["expanded"] = is_open

	# Container dos cards (expandido por padrão)
	var cards_vbox: VBoxContainer = VBoxContainer.new()
	cards_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_vbox.visible = is_open
	_grid_container.add_child(cards_vbox)
	section["cards_container"] = cards_vbox

	# Grid interno para cards (1 coluna para celular)
	var inner_grid: GridContainer = GridContainer.new()
	inner_grid.columns = 1
	inner_grid.add_theme_constant_override("h_separation", 8)
	inner_grid.add_theme_constant_override("v_separation", 8)
	inner_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_vbox.add_child(inner_grid)

	for item in items:
		_render_card(inner_grid, item)

func _toggle_section(section: Dictionary, header: HBoxContainer) -> void:
	section["expanded"] = not section["expanded"]
	section["cards_container"].visible = section["expanded"]
	if header.get_child_count() >= 3:
		var btn = header.get_child(2)
		if btn is Button:
			btn.text = "▲" if section["expanded"] else "▼"

func _render_card(parent: GridContainer, item: Dictionary) -> void:
	var unit: Dictionary = item.unit_data
	var item_id: String = String(unit.get("id", "unknown"))
	var name: String = unit.get("display_name", item_id)
	var age: int = unit.get("age", 0)
	var cost: Dictionary = unit.get("cost", {})

	# Card principal (compacto mobile 48px + MOUSE_FILTER_PASS para rolar com o dedo)
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = "panel"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(128, 48)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	parent.add_child(card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_child(vbox)
	vbox.add_theme_constant_override("separation", 2)
	vbox.add_theme_constant_override("margin_top", 4)
	vbox.add_theme_constant_override("margin_bottom", 4)
	vbox.add_theme_constant_override("margin_left", 6)
	vbox.add_theme_constant_override("margin_right", 6)

	# Thumbnail container oculto no modo compacto mobile
	var thumb_container: Control = Control.new()
	thumb_container.visible = false
	thumb_container.custom_minimum_size = Vector2(0, 0)
	thumb_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(thumb_container)

	# Thumbnail 64px (carrega primeiro - progressive)
	var thumb_64: TextureRect = TextureRect.new()
	thumb_64.custom_minimum_size = Vector2(128, 128)
	thumb_64.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb_container.add_child(thumb_64)

	# Thumbnail 256px (overlay, visível no hover/long-press)
	var thumb_256: TextureRect = TextureRect.new()
	thumb_256.custom_minimum_size = Vector2(256, 256)
	thumb_256.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumb_256.anchors_preset = Control.PRESET_FULL_RECT
	thumb_256.offset_left = -64
	thumb_256.offset_top = -64
	thumb_256.offset_right = 64
	thumb_256.offset_bottom = 64
	thumb_256.visible = false
	thumb_256.z_index = 10
	thumb_256.modulate = Color(1, 1, 1, 0.95)
	var preview_bg: StyleBoxFlat = StyleBoxFlat.new()
	preview_bg.bg_color = Color(0, 0, 0, 0.8)
	preview_bg.corner_radius_top_left = 8
	preview_bg.corner_radius_top_right = 8
	preview_bg.corner_radius_bottom_left = 8
	preview_bg.corner_radius_bottom_right = 8
	preview_bg.shadow_color = Color(0, 0, 0, 0.5)
	preview_bg.shadow_offset = Vector2(0, 4)
	preview_bg.shadow_size = 12
	thumb_256.add_theme_stylebox_override("normal", preview_bg)
	thumb_container.add_child(thumb_256)

	# Botão favorito
	var btn_fav: Button = Button.new()
	btn_fav.text = "⭐" if _favorites.has(item_id) else "☆"
	btn_fav.custom_minimum_size = Vector2(28, 28)
	btn_fav.anchors_preset = Control.PRESET_TOP_RIGHT
	btn_fav.offset_right = -4
	btn_fav.offset_top = 4
	btn_fav.tooltip_text = "Remover dos favoritos" if _favorites.has(item_id) else "Adicionar aos favoritos"
	btn_fav.pressed.connect(_toggle_favorite.bind(item_id))
	thumb_container.add_child(btn_fav)

	# Nome
	var lbl_name: Label = Label.new()
	lbl_name.text = name
	lbl_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_name.add_theme_font_size_override("font_size", 12)
	lbl_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_name.custom_minimum_size = Vector2(112, 0)
	vbox.add_child(lbl_name)

	# Era + Custo resumido
	var info_hbox: HBoxContainer = HBoxContainer.new()
	info_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	info_hbox.add_theme_constant_override("separation", 8)
	vbox.add_child(info_hbox)

	if age > 0:
		var lbl_age: Label = Label.new()
		lbl_age.text = "Era %d" % age
		lbl_age.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		lbl_age.add_theme_font_size_override("font_size", 10)
		info_hbox.add_child(lbl_age)

	var cost_str: String = ""
	if cost.get("food", 0) > 0: cost_str += "🌾%d " % cost.food
	if cost.get("wood", 0) > 0: cost_str += "🪵%d " % cost.wood
	if cost.get("gold", 0) > 0: cost_str += "🪙%d " % cost.gold
	if cost.get("favor", 0) > 0: cost_str += "✨%d " % cost.favor

	if cost_str != "":
		var lbl_cost: Label = Label.new()
		lbl_cost.text = cost_str.strip_edges()
		lbl_cost.add_theme_color_override("font_color", _theme_color("accent_color"))
		lbl_cost.add_theme_font_size_override("font_size", 10)
		info_hbox.add_child(lbl_cost)

	# Guardar referências para thumbnail updates
	_card_widgets[item_id] = {
		"card": card,
		"thumb_64": thumb_64,
		"thumb_256": thumb_256,
		"btn_fav": btn_fav,
		"lbl_name": lbl_name,
		"item": item
	}

	# Geração em massa de thumbnails 3D desativada no mobile para evitar travamento ao abrir a Galeria 3D.

	# Hover/long-press para preview 256px
	card.mouse_entered.connect(_show_preview.bind(item_id))
	card.mouse_exited.connect(_hide_preview.bind(item_id))

	# Click para selecionar
	card.gui_input.connect(_make_card_gui_input(item_id, item))

func _make_card_gui_input(item_id: String, item: Dictionary) -> Callable:
	return func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_select_item(item_id, item)
		elif event is InputEventScreenTouch and event.pressed:
			_select_item(item_id, item)

func _select_item(item_id: String, item: Dictionary) -> void:
	_add_recent(item_id)
	item_selected.emit(item.unit_data, item.model_path)
	# Visual feedback
	if _card_widgets.has(item_id):
		var card = _card_widgets[item_id].card
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_QUAD)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "modulate", Color(1, 0.9, 0.7), 0.05)
		tween.tween_property(card, "modulate", Color(1, 1, 1), 0.15)

func _show_preview(item_id: String) -> void:
	if _card_widgets.has(item_id):
		var thumb_256 = _card_widgets[item_id].thumb_256
		if thumb_256:
			thumb_256.visible = true
			thumb_256.move_to_front()

func _hide_preview(item_id: String) -> void:
	if _card_widgets.has(item_id):
		var thumb_256 = _card_widgets[item_id].thumb_256
		if thumb_256:
			thumb_256.visible = false

# ─── Dados e Filtros ─────────────────────────────────────────────────────────

func _fetch_filtered_items() -> Array[Dictionary]:
	var result: Array[Dictionary] = []

	var all_units: Array[Dictionary] = olympus_unit_catalog.get_all_units_by_pantheon(_current_pantheon)
	if pantheon_catalog != null and "DIVINE_AVATARS_ROSTER" in pantheon_catalog:
		for av_id in pantheon_catalog.DIVINE_AVATARS_ROSTER.keys():
			var av: Dictionary = pantheon_catalog.DIVINE_AVATARS_ROSTER[av_id]
			if String(av.get("civ", "")) == _current_pantheon:
				all_units.append({
					"id": String(av.get("id", av_id)),
					"display_name": String(av.get("name", av_id)),
					"pantheon": _current_pantheon,
					"major_god": String(av.get("major_god", "")),
					"category": "god",
					"role": "god",
					"age": int(av.get("min_age", 5)),
					"hp": float(av.get("hp", 12000)),
					"attack": float(av.get("attack", 220)),
					"cost": av.get("cost", {}),
				})
	if _current_pantheon == "greek":
		all_units.append({
			"id": "colossus_zeus",
			"display_name": "Colosso de Zeus",
			"pantheon": "greek",
			"major_god": "zeus_major",
			"category": "myth",
			"role": "myth",
			"age": 4,
			"hp": 1100,
			"attack": 65,
			"cost": {"food": 300, "gold": 250, "favor": 30},
		})

	for unit in all_units:
		if _matches_filters(unit):
			result.append({
				"unit_data": unit,
				"model_path": _resolve_model_path(unit),
				"model_name": String(unit.get("id", "unknown")) + ".glb"
			})

	return result

func _matches_filters(unit: Dictionary) -> bool:
	var category: String = unit.get("category", "")
	var role: String = unit.get("role", unit.get("unittype", ""))
	var age: int = int(unit.get("age", 1))
	var name: String = unit.get("display_name", unit.get("id", "")).to_lower()

	# Filtro de tipo
	if _current_type != "all":
		var type_match: bool = false
		if _current_type == "aldeao":
			type_match = (category in ["aldeao", "support", "worker"] or role == "worker" or "villager" in name or "citizen" in name)
		elif _current_type == "infantry":
			type_match = (category in ["infantry", "unidade_militar"] or role == "infantry")
		elif _current_type == "archer":
			type_match = (category in ["archer", "arqueiro"] or role == "archer")
		elif _current_type == "cavalry":
			type_match = (category in ["cavalry", "cavalaria"] or role == "cavalry")
		elif _current_type == "siege":
			type_match = (category in ["siege", "cerco"] or role == "siege")
		elif _current_type == "mythic":
			type_match = (category in ["unidade_mitica", "mythic", "myth"] or role == "mythic")
		elif _current_type == "hero":
			type_match = (category in ["heroi", "hero"] or role == "hero" or role == "divine")
		elif _current_type == "divine":
			type_match = (category in ["deus_maior", "divine"] or role == "divine")
		elif _current_type == "building":
			type_match = (category in ["construcao", "building", "cidade"])
		elif _current_type == "ship":
			type_match = (role == "ship" or "ship" in name or "trireme" in name or "boat" in name)
		if not type_match:
			return false

	# Filtro de era (0 = todas)
	if _current_era > 0 and age != _current_era:
		return false

	# Filtro de busca
	if _search_text != "":
		var search_lower: String = _search_text.to_lower()
		var role_lower: String = role.to_lower()
		var category_lower: String = category.to_lower()

		var matches: bool = name.contains(search_lower) or role_lower.contains(search_lower) or category_lower.contains(search_lower)

		if not matches:
			var tags: Array = unit.get("tags", [])
			for tag in tags:
				if String(tag).to_lower().contains(search_lower):
					matches = true
					break

		if not matches:
			return false

	return true

func _sort_available_items() -> void:
	var cost_keys: Array[String] = ["food", "wood", "gold", "favor"]

	_available_items.sort_custom(func(a: Dictionary, b: Dictionary) -> int:
		var va: Variant
		var vb: Variant

		match _sort_by:
			"name":
				va = String(a.unit_data.get("display_name", a.unit_data.get("id", ""))).to_lower()
				vb = String(b.unit_data.get("display_name", b.unit_data.get("id", ""))).to_lower()
			"era":
				va = int(a.unit_data.get("age", 1))
				vb = int(b.unit_data.get("age", 1))
			"cost":
				var ca: Dictionary = a.unit_data.get("cost", {})
				var cb: Dictionary = b.unit_data.get("cost", {})
				va = ca.get("food", 0) + ca.get("wood", 0) + ca.get("gold", 0) + ca.get("favor", 0)
				vb = cb.get("food", 0) + cb.get("wood", 0) + cb.get("gold", 0) + cb.get("favor", 0)
			"power":
				var pa: Dictionary = a.unit_data.get("combat", {})
				var pb: Dictionary = b.unit_data.get("combat", {})
				va = pa.get("hp", 0) + pa.get("attack", 0)
				vb = pb.get("hp", 0) + pb.get("attack", 0)
			_:
				va = String(a.unit_data.get("display_name", a.unit_data.get("id", ""))).to_lower()
				vb = String(b.unit_data.get("display_name", b.unit_data.get("id", ""))).to_lower()

		var cmp: int = 0
		if va > vb:
			cmp = 1
		elif va < vb:
			cmp = -1

		return (cmp > 0) if _sort_reverse else (cmp < 0)
	)

func _resolve_model_path(unit: Dictionary) -> String:
	var raw_id: String = String(unit.get("id", ""))
	var clean_id: String = raw_id.trim_prefix("olympus_")
	var pantheon: String = String(unit.get("pantheon", _current_pantheon))

	if raw_id == "" and clean_id == "":
		return ""

	var candidates: Array[String] = [
		"res://models/civilizations/%s/%s/%s_base.glb" % [pantheon, clean_id, clean_id],
		"res://models/civilizations/%s/cidade/%s/%s_base.glb" % [pantheon, clean_id, clean_id],
		"res://models/civilizations/shared/%s/%s_base.glb" % [clean_id, clean_id],
		"res://models/civilizations/shared/cidade/%s/%s_base.glb" % [clean_id, clean_id],
		"res://models/civilizations/%s/%s/%s.glb" % [pantheon, clean_id, clean_id],
		"res://models/units/%s.glb" % clean_id,
		"res://models/buildings/%s.glb" % clean_id,
	]

	for path in candidates:
		if FileAccess.file_exists(path):
			return path

	return ""

func _get_item_category(unit: Dictionary) -> String:
	var category: String = unit.get("category", "")
	var role: String = unit.get("role", unit.get("unittype", ""))

	if category in ["aldeao", "support", "worker"] or role == "worker":
		return "aldeao"
	if category in ["infantry", "unidade_militar"] or role == "infantry":
		return "infantry"
	if category in ["archer", "arqueiro"] or role == "archer":
		return "archer"
	if category in ["cavalry", "cavalaria"] or role == "cavalry":
		return "cavalry"
	if category in ["siege", "cerco"] or role == "siege":
		return "siege"
	if category in ["unidade_mitica", "mythic", "myth"] or role == "mythic":
		return "mythic"
	if category in ["heroi", "hero"] or role == "hero":
		return "hero"
	if category in ["deus_maior", "divine"] or role == "divine":
		return "divine"
	if category in ["construcao", "building", "cidade"]:
		return "building"
	if role == "ship":
		return "ship"
	return "other"

func _get_category_section_title(cat: String) -> String:
	var icons: Dictionary = {
		"aldeao": "👨‍🌾 Aldeões",
		"infantry": "🛡️ Infantaria",
		"archer": "🏹 Arqueiros",
		"cavalry": "🐎 Cavalaria",
		"siege": "🏰 Cerco",
		"mythic": "🏛️ Unidades Míticas",
		"hero": "⭐ Heróis",
		"divine": "⚡ Deuses Maiores (T5)",
		"building": "🏗️ Construções",
		"ship": "⛵ Navios",
		"other": "📦 Outros"
	}
	return icons.get(cat, cat.capitalize())

# ─── Helpers de Dados ────────────────────────────────────────────────────────

func _get_major_gods_for_pantheon(pantheon: String) -> Array[String]:
	if pantheon == "greek":
		return ["zeus_major", "poseidon_major", "hades_major"]
	elif pantheon == "egyptian":
		return ["ra_major", "isis_major", "set_major"]
	elif pantheon == "norse":
		return ["thor_major", "odin_major", "loki_major", "freyr_major"]
	elif pantheon == "atlantean":
		return ["kronos_major", "oranos_major", "gaia_major"]
	elif pantheon == "chinese":
		return ["fuxi_major", "nuwa_major", "shennong_major"]
	return []

func _get_pantheon_icon(pantheon: String) -> String:
	if pantheon == "greek": return "⚡"
	elif pantheon == "egyptian": return "☀️"
	elif pantheon == "norse": return "❄️"
	elif pantheon == "atlantean": return "🌊"
	elif pantheon == "chinese": return "🐉"
	return "⚪"

func _get_god_display(god_id: String) -> String:
	var map: Dictionary = {
		"zeus_major": "⚡ Zeus",
		"poseidon_major": "🔱 Poseidon",
		"hades_major": "💀 Hades",
		"ra_major": "☀️ Rá",
		"isis_major": "🪽 Ísis",
		"set_major": "🌪️ Set",
		"thor_major": "⚡ Thor",
		"odin_major": "👁️ Odin",
		"loki_major": "🔥 Loki",
		"freyr_major": "🌾 Freyr",
		"kronos_major": "⏳ Cronos",
		"oranos_major": "🌌 Urano",
		"gaia_major": "🌿 Gaia",
		"fuxi_major": "☯️ Fu Xi",
		"nuwa_major": "🏺 Nü Wa",
		"shennong_major": "🌱 Shennong",
	}
	return map.get(god_id, god_id.replace("_major", "").capitalize())

# ─── Sinais ──────────────────────────────────────────────────────────────────

func _emit_filters_changed() -> void:
	var filters: Dictionary = {
		"pantheon": _current_pantheon,
		"god": _current_god,
		"type": _current_type,
		"era": _current_era,
		"search": _search_text,
		"sort_by": _sort_by,
		"sort_reverse": _sort_reverse
	}
	filters_changed.emit(filters)

# ─── API Pública ─────────────────────────────────────────────────────────────

func get_current_filters() -> Dictionary:
	return {
		"pantheon": _current_pantheon,
		"god": _current_god,
		"type": _current_type,
		"era": _current_era,
		"search": _search_text
	}

func set_filters(filters: Dictionary) -> void:
	if filters.has("pantheon"):
		var idx: int = pantheon_catalog.PANTHEON_ORDER.find(filters["pantheon"])
		if idx >= 0:
			_option_pantheon.selected = idx
			_on_pantheon_changed(idx)

	if filters.has("god") and _option_god.get_item_count() > 0:
		var gods: Array[String] = _get_major_gods_for_pantheon(_current_pantheon)
		var idx: int = gods.find(filters["god"])
		if idx >= 0:
			_option_god.selected = idx
			_on_god_changed(idx)

	if filters.has("type"):
		for i in range(_unit_type_options.size()):
			var opt: Dictionary = _unit_type_options[i]
			if opt["id"] == filters["type"]:
				_option_type.selected = i
				_on_type_changed(i)
				break

	if filters.has("era"):
		var eras: Array[int] = [1, 2, 3, 4, 5]
		var idx: int = eras.find(filters["era"])
		if idx >= 0:
			_option_era.selected = idx
			_on_era_changed(idx)

	if filters.has("search"):
		_search_box.text = filters["search"]
		_on_search_changed(filters["search"])

	if filters.has("sort_by"):
		_sort_by = filters["sort_by"]
	if filters.has("sort_reverse"):
		_sort_reverse = filters["sort_reverse"]

	_rebuild_grid()

# ─── Theme Helper ────────────────────────────────────────────────────────────

func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
	if has_theme_color(p_name):
		return get_theme_color(p_name)
	return p_fallback

func _apply_theme() -> void:
	var theme = load("res://themes/gallery_theme.tres")
	if theme:
		self.theme = theme
		for child in get_children():
			_apply_theme_recursive(child, theme)

func _apply_theme_recursive(node: Node, theme: Theme) -> void:
	if node is CanvasItem:
		node.theme = theme
	for child in node.get_children():
		_apply_theme_recursive(child, theme)

# ─── Mobile/Responsive (T5.3) ────────────────────────────────────────────────

var _mobile_mode: bool = false

func set_mobile_mode(p_mobile: bool) -> void:
	_mobile_mode = p_mobile
	
	if _mobile_mode:
		# Phone: TabBar vira hamburger menu, chips ocultos, busca simplificada
		if _tab_bar:
			_tab_bar.tab_close_display_policy = TabBar.CLOSE_BUTTON_SHOW_NEVER
			_tab_bar.max_tab_width = 100
		# Chips container mais compacto
		if _chips_container:
			_chips_container.add_theme_constant_override("separation", 4)
	else:
		# Tablet/Desktop: TabBar normal
		if _tab_bar:
			_tab_bar.max_tab_width = 140
		if _chips_container:
			_chips_container.add_theme_constant_override("separation", 6)

# ─── Biome Preview Modal ─────────────────────────────────────────────────────

func _open_biome_preview() -> void:
	var biome_preview = GaleriaBiomePreview.new()
	var modal = AcceptDialog.new()
	modal.title = "🌍 Bioma Preview"
	modal.add_child(biome_preview)
	biome_preview.anchors_preset = Control.PRESET_FULL_RECT
	biome_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	biome_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	modal.custom_minimum_size = Vector2(800, 600)
	
	biome_preview.biome_changed.connect(func(biome_id: String) -> void:
		modal.hide()
		biome_changed.emit(biome_id)
	)
	
	modal.popup_centered()
func _populate_pantheons() -> void:
	pass

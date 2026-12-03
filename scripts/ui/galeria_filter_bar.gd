class_name GaleriaFilterBar
extends Control

## ============================================================================
## GaleriaFilterBar — Barra de filtros hierárquica para a Galeria 3D
## Panteão → Deus Maior → Tipo → Era → Busca
## ============================================================================

signal filters_changed(filters: Dictionary)
signal item_selected(unit_data: Dictionary, model_path: String)

# ─── Referências (Autoloads) ─────────────────────────────────────────────────
@onready var pantheon_catalog: PantheonCatalog = PantheonCatalog
@onready var olympus_unit_catalog: OlympusUnitCatalog = OlympusUnitCatalog

# ─── Gerador de thumbnails ───────────────────────────────────────────────────

# ─── UI Nodes (criados dinamicamente) ────────────────────────────────────────
var _vbox_root: VBoxContainer
var _option_pantheon: OptionButton
var _option_god: OptionButton
var _option_type: OptionButton
var _option_era: OptionButton
var _search_box: LineEdit
var _item_list: ItemList
var _option_sort: OptionButton
var _lbl_count: Label

# ─── Estado ──────────────────────────────────────────────────────────────────
var _current_pantheon: String = "greek"
var _current_god: String = "zeus_major"
var _current_type: String = "all"
var _current_era: int = 1
var _search_text: String = ""
var _sort_by: String = "name"
var _sort_reverse: bool = false
var _available_items: Array[Dictionary] = []
var _thumbnail_gen: Node = null
var _thumbnail_pending: Dictionary = {}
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

# ─── Inicialização ────────────────────────────────────────────────────────────

func _ready() -> void:
	_build_ui()
	_populate_pantheons()
	_on_pantheon_changed(0)
	_setup_thumbnail_gen()

func _setup_thumbnail_gen() -> void:
	_thumbnail_gen = GaleriaThumbnailGenerator.new()
	add_child(_thumbnail_gen)
	if _thumbnail_gen.has_method("thumbnail_ready"):
		_thumbnail_gen.thumbnail_ready.connect(_on_thumbnail_ready)

func _on_thumbnail_ready(item_id: String, texture: Texture2D) -> void:
	var idx: int = _thumbnail_pending.get(item_id, -1)
	if idx >= 0 and _item_list.get_item_count() > idx:
		_item_list.set_item_icon(idx, texture)
	_thumbnail_pending.erase(item_id)
	_setup_thumbnail_gen()

func _build_ui() -> void:
	_vbox_root = VBoxContainer.new()
	add_child(_vbox_root)
	_vbox_root.anchors_preset = Control.PRESET_FULL_RECT
	_vbox_root.add_theme_constant_override("separation", 8)
	
	# Estilo do painel
	var style_bg: StyleBoxFlat = StyleBoxFlat.new()
	style_bg.bg_color = _theme_color("panel_bg_color")
	style_bg.corner_radius_top_left = 8
	style_bg.corner_radius_top_right = 8
	style_bg.corner_radius_bottom_left = 8
	style_bg.corner_radius_bottom_right = 8
	_vbox_root.add_theme_stylebox_override("panel", style_bg)
	
	# Título
	var title_hbox: HBoxContainer = HBoxContainer.new()
	_vbox_root.add_child(title_hbox)
	
	var lbl_title: Label = Label.new()
	lbl_title.text = "🔍 FILTROS DA GALERIA"
	lbl_title.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_title.add_theme_font_size_override("font_size", 16)
	title_hbox.add_child(lbl_title)
	
	# Contador
	_lbl_count = Label.new()
	_lbl_count.text = "0 itens"
	_lbl_count.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	_lbl_count.add_theme_font_size_override("font_size", 12)
	_lbl_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_hbox.add_child(_lbl_count)
	
	# Separador
	var sep1: HSeparator = HSeparator.new()
	_vbox_root.add_child(sep1)
	
	# Grid de filtros (2 colunas)
	var filter_grid: GridContainer = GridContainer.new()
	filter_grid.columns = 2
	filter_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vbox_root.add_child(filter_grid)
	
	# Linha 1: Panteão
	_add_filter_label(filter_grid, "PANTEÃO")
	_option_pantheon = _create_option_button()
	filter_grid.add_child(_option_pantheon)
	_option_pantheon.item_selected.connect(_on_pantheon_changed)
	
	# Linha 2: Deus Maior
	_add_filter_label(filter_grid, "DEUS MAIOR")
	_option_god = _create_option_button()
	filter_grid.add_child(_option_god)
	_option_god.item_selected.connect(_on_god_changed)
	
	# Linha 3: Tipo de Unidade
	_add_filter_label(filter_grid, "TIPO")
	_option_type = _create_option_button()
	for opt in _unit_type_options:
		_option_type.add_item(opt["label"])
	_option_type.selected = 0
	filter_grid.add_child(_option_type)
	_option_type.item_selected.connect(_on_type_changed)
	
	# Linha 4: Era (só para construções)
	_add_filter_label(filter_grid, "ERA")
	_option_era = _create_option_button()
	var era_labels: Array[String] = [
		"🏛️ Era 1 (Arcaica)",
		"⚔️ Era 2 (Clássica)",
		"🛡️ Era 3 (Heroica)",
		"👑 Era 4 (Mítica)",
		"⚡ Era 5 (Titãs)"
	]
	for el in era_labels:
		_option_era.add_item(el)
	_option_era.selected = 0
	filter_grid.add_child(_option_era)
	_option_era.item_selected.connect(_on_era_changed)
	_update_era_visibility()
	
	# Ordenação
	_add_filter_label(filter_grid, "ORDENAR")
	_option_sort = _create_option_button()
	var sort_options: Array[Dictionary] = [
		{"id": "name", "label": "📛 Nome"},
		{"id": "era", "label": "🏛️ Era"},
		{"id": "cost", "label": "💰 Custo"},
		{"id": "power", "label": "⚔️ Poder"},
	]
	for opt in sort_options:
		_option_sort.add_item(opt["label"])
	_option_sort.selected = 0
	filter_grid.add_child(_option_sort)
	_option_sort.item_selected.connect(_on_sort_changed)
	
	# Busca
	_add_filter_label(filter_grid, "BUSCA")
	var search_hbox: HBoxContainer = HBoxContainer.new()
	filter_grid.add_child(search_hbox)
	_search_box = LineEdit.new()
	_search_box.placeholder_text = "Filtrar por nome..."
	_search_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_box.add_theme_font_size_override("font_size", 13)
	_search_box.text_changed.connect(_on_search_changed)
	search_hbox.add_child(_search_box)
	
	var btn_clear: Button = Button.new()
	btn_clear.text = "✕"
	btn_clear.custom_minimum_size = Vector2(32, 32)
	btn_clear.tooltip_text = "Limpar busca"
	btn_clear.pressed.connect(_on_clear_search)
	search_hbox.add_child(btn_clear)
	
	# Separador
		var sep2: HSeparator = HSeparator.new()
		_vbox_root.add_child(sep2)
		
		# Presets de filtro rápido
		var preset_hbox: HBoxContainer = HBoxContainer.new()
		preset_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var preset_data: Array[Dictionary] = [
			{"id": "aldeoes", "label": "👨‍🌾 Aldeões", "type": "aldeao"},
			{"id": "t5", "label": "⚡ T5 (Divinos)", "type": "divine"},
			{"id": "miticas", "label": "🏛️ Míticas", "type": "mythic"},
		]
		for preset in preset_data:
			var btn: Button = Button.new()
			btn.text = preset["label"]
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.pressed.connect(bind(self._apply_preset, preset))
			preset_hbox.add_child(btn)
		_vbox_root.add_child(preset_hbox)
		
		# Lista de itens
	var lbl_items: Label = Label.new()
	lbl_items.text = "UNIDADES DISPONÍVEIS"
	lbl_items.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_items.add_theme_font_size_override("font_size", 14)
	_vbox_root.add_child(lbl_items)
	
	_item_list = ItemList.new()
	_item_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_list.custom_minimum_size = Vector2(0, 300)
	_item_list.add_theme_font_size_override("font_size", 13)
	_item_list.item_activated.connect(_on_item_selected)
	_vbox_root.add_child(_item_list)

func _create_option_button() -> OptionButton:
	var btn: OptionButton = OptionButton.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 36)
	btn.add_theme_font_size_override("font_size", 13)
	return btn

func _add_filter_label(parent: GridContainer, text: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(lbl)

# ─── População de Dados ──────────────────────────────────────────────────────

func _populate_pantheons() -> void:
	_option_pantheon.clear()
	var pantheons: Array[String] = pantheon_catalog.PANTHEON_ORDER
	for p in pantheons:
		var data: Dictionary = pantheon_catalog.PANTHEONS[p]
		var display: String = "%s %s" % [data.get("name", p), _get_pantheon_icon(p)]
		_option_pantheon.add_item(display)
	
	# Selecionar grego por padrão
	var idx: int = pantheons.find(_current_pantheon)
	if idx >= 0:
		_option_pantheon.selected = idx

func _on_pantheon_changed(index: int) -> void:
	var pantheons: Array[String] = pantheon_catalog.PANTHEON_ORDER
	if index >= 0 and index < pantheons.size():
		_current_pantheon = pantheons[index]
		_current_god = pantheon_catalog.PANTHEONS[_current_pantheon].get("deity_slug", "") + "_major"
		_rebuild_god_options()
		_current_era = 1
		_option_era.selected = 0
		_rebuild_item_list()
		_emit_filters_changed()

func _rebuild_god_options() -> void:
	_option_god.clear()
	# Obter deuses maiores do panteão atual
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
		_rebuild_item_list()
		_emit_filters_changed()

func _on_type_changed(index: int) -> void:
	if index >= 0 and index < _unit_type_options.size():
		_current_type = _unit_type_options[index]["id"]
		_current_era = 1
		_option_era.selected = 0
		_update_era_visibility()
		_rebuild_item_list()
		_emit_filters_changed()

func _on_era_changed(index: int) -> void:
	var eras: Array[int] = [1, 2, 3, 4, 5]
	if index >= 0 and index < eras.size():
		_current_era = eras[index]
		_rebuild_item_list()
		_emit_filters_changed()

func _on_search_changed(text: String) -> void:
	_search_text = text.strip_edges().to_lower()
	_rebuild_item_list()
	_emit_filters_changed()

func _on_clear_search() -> void:
	_search_box.text = ""
	_search_text = ""
	_rebuild_item_list()
	_emit_filters_changed()

func _update_era_visibility() -> void:
	var show_era: bool = (_current_type == "building" or _current_type == "all")
	_option_era.visible = show_era
	# O label da era está na grid, precisamos esconder ambos
	# Por simplicidade, só escondemos o OptionButton
	pass

func _get_major_gods_for_pantheon(pantheon: String) -> Array[String]:
	# Mapeamento baseado no PantheonCatalog e estrutura de modelos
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
	if pantheon == "greek":
		return "⚡"
	elif pantheon == "egyptian":
		return "☀️"
	elif pantheon == "norse":
		return "❄️"
	elif pantheon == "atlantean":
		return "🌊"
	elif pantheon == "chinese":
		return "🐉"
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

# ─── Lista de Itens ──────────────────────────────────────────────────────────

func _rebuild_item_list() -> void:
	_item_list.clear()
	_thumbnail_pending.clear()
	_available_items = _fetch_filtered_items()
	
	# Ordenar
	_sort_available_items()
	
	if _available_items.is_empty():
		_item_list.add_item("Nenhuma unidade encontrada")
		_item_list.disabled = true
		_lbl_count.text = "0 itens"
		return
	
	_item_list.disabled = false
	_lbl_count.text = "%d itens" % _available_items.size()
	
	var placeholder: Texture2D = get_theme_icon("placeholder", "EditorIcons")
	
	for i in range(_available_items.size()):
		var item: Dictionary = _available_items[i]
		var display: String = _format_item_display(item)
		var item_id: String = String(item.unit_data.get("id", "unknown_%d" % i))
		_item_list.add_item(display, placeholder)
		_thumbnail_pending[item_id] = i
		
		# Solicitar thumbnail se não estiver em cache
		if _thumbnail_gen != null and _thumbnail_gen.has_method("has_thumbnail"):
			if not _thumbnail_gen.has_thumbnail(item_id):
				var model_path: String = item.model_path
				if not model_path.empty() and _thumbnail_gen.has_method("generate_thumbnail"):
					_thumbnail_gen.generate_thumbnail(item_id, model_path)
	
	_item_list.select(0)
	_on_item_selected(0)

func _fetch_filtered_items() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	
	# Obter todas as unidades do panteão atual
	var all_units: Array[Dictionary] = olympus_unit_catalog.get_all_units_by_pantheon(_current_pantheon)
	
	for unit in all_units:
		if _matches_filters(unit):
			# O caminho do .glb é só informativo: o ModelLibrary resolve o pacote
			# (ou gera a malha procedural), então um item nunca some da lista.
			result.append({
				"unit_data": unit,
				"model_path": _resolve_model_path(unit),
				"model_name": String(unit.get("id", "unknown")) + ".glb"
			})
	
	return result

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
		
		return cmp * (if _sort_reverse then -1 else 1)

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
	
	# Filtro de era (aplica a todos os tipos, não apenas construções)
	if age != _current_era:
		return false
	
	# Filtro de busca por nome, role, categoria e tags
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

func _map_category_to_folder(category: String) -> String:
	if category == "aldeao":
		return "aldeao"
	elif category == "unidade_militar":
		return "unidade_militar"
	elif category == "unidade_mitica":
		return "unidade_mitica"
	elif category == "heroi":
		return "heroi"
	elif category == "deus_maior":
		return "deuses"
	elif category == "construcao":
		return "construcoes"
	elif category == "building":
		return "construcoes"
	elif category == "support":
		return "aldeao"
	return ""

func _format_item_display(item: Dictionary) -> String:
	var unit: Dictionary = item.unit_data
	var name: String = unit.get("display_name", unit.get("id", "Desconhecido"))
	var age: int = unit.get("age", 0)
	var cost: Dictionary = unit.get("cost", {})
	var cost_str: String = ""
	if cost.get("food", 0) > 0: cost_str += "🌾%d " % cost.food
	if cost.get("wood", 0) > 0: cost_str += "🪵%d " % cost.wood
	if cost.get("gold", 0) > 0: cost_str += "🪙%d " % cost.gold
	if cost.get("favor", 0) > 0: cost_str += "✨%d " % cost.favor
	
	var era_str: String = ""
	if age > 0:
		era_str = " [Era %d]" % age
	
	return "%s%s  %s" % [name, era_str, cost_str.strip_edges()]

func _on_item_selected(index: int) -> void:
	if _item_list.disabled or index < 0 or index >= _available_items.size():
		return
	
	var item: Dictionary = _available_items[index]
	item_selected.emit(item.unit_data, item.model_path)

func _on_sort_changed(index: int) -> void:
	var sort_options: Array[String] = ["name", "era", "cost", "power"]
	if index >= 0 and index < sort_options.size():
		_sort_by = sort_options[index]
		_rebuild_item_list()
		_emit_filters_changed()

func _apply_preset(preset: Dictionary) -> void:
	if preset.has("type"):
		_current_type = preset["type"]
		# Atualizar OptionButton de tipo
		for i in range(_unit_type_options.size()):
			if _unit_type_options[i]["id"] == _current_type:
				_option_type.selected = i
				break
		_rebuild_item_list()
		_emit_filters_changed()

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

	_rebuild_item_list()
	}

	# ─── Helpers de theme ──────────────────────────────────────────────────────

	func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
		if has_theme_color(p_name):
			return get_theme_color(p_name)
		return p_fallback

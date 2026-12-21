class_name UISingleplayerSetup
extends PanelContainer

## Tela cheia de configuração de Mapa Aleatório / Um Jogador (equivalente a uisprmsetup.xmb).

signal start_requested(config: Dictionary)
signal canceled()

const GODS: Array[String] = ["Aleatório", "Zeus", "Poseidon", "Hades", "Rá", "Ísis", "Set", "Odin", "Thor", "Loki", "Oranos", "Cronos", "Gaia"]
const DIFFS: Array[String] = ["Fácil", "Moderada", "Difícil", "Titã"]

var _map_opt: OptionButton
var _map_preview: TextureRect
var _map_ids: Array[String] = []
var _slots_box: VBoxContainer
var _slot_count: int = 2
var _slots: Array[Dictionary] = []
var _visibility_opt: OptionButton
var _victory_opt: OptionButton
var _age_opt: OptionButton
var _resources_opt: OptionButton

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color("#0b2620")
	bg_style.set_content_margin_all(18)
	add_theme_stylebox_override("panel", bg_style)
	_build_ui()
	_rebuild_slots()

func _panel_style() -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color("12283ce6")
	st.border_color = Color("b69a61")
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(12)
	return st

func _load_official_maps() -> Array[String]:
	_map_ids = ["random"]
	var names: Array[String] = ["Aleatório"]
	var file := FileAccess.open("res://data/random_maps_catalog.json", FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			for m: Variant in parsed.get("maps", []):
				if m is Dictionary:
					_map_ids.append(String(m.get("id", "")))
					names.append(String(m.get("name", "")))
	return names

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header := Label.new()
	header.text = "MAPA ALEATÓRIO — UM JOGADOR"
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 22)
	header.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(header)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	root.add_child(split)

	# Esquerda: Slots de jogadores (Você + IAs 1..11)
	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_theme_stylebox_override("panel", _panel_style())
	split.add_child(left_panel)

	var left_vbox := VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_vbox)

	var slot_hdr := HBoxContainer.new()
	left_vbox.add_child(slot_hdr)
	var slot_title := Label.new()
	slot_title.text = "JOGADORES (2–12)"
	slot_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot_title.add_theme_color_override("font_color", Color("#f0c96d"))
	slot_hdr.add_child(slot_title)
	var btn_add := Button.new()
	btn_add.text = "+ IA"
	btn_add.pressed.connect(func() -> void:
		if _slot_count < 12:
			_slot_count += 1
			_rebuild_slots()
	)
	slot_hdr.add_child(btn_add)
	var btn_rem := Button.new()
	btn_rem.text = "- IA"
	btn_rem.pressed.connect(func() -> void:
		if _slot_count > 2:
			_slot_count -= 1
			_rebuild_slots()
	)
	slot_hdr.add_child(btn_rem)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_vbox.add_child(scroll)

	_slots_box = VBoxContainer.new()
	_slots_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slots_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_slots_box)

	# Direita: Preview do Mapa + Regras
	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size.x = 310.0
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _panel_style())
	split.add_child(right_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 8)
	right_panel.add_child(right_vbox)

	_map_preview = TextureRect.new()
	_map_preview.custom_minimum_size = Vector2(220.0, 140.0)
	_map_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	right_vbox.add_child(_map_preview)

	_map_opt = _add_opt(right_vbox, "Mapa", _load_official_maps())
	_map_opt.item_selected.connect(func(_i: int) -> void: _update_map_preview())
	_visibility_opt = _add_opt(right_vbox, "Visibilidade", ["Normal", "Revelado"])
	_victory_opt = _add_opt(right_vbox, "Vitória", ["Supremacia", "Conquista", "Maravilha"])
	_age_opt = _add_opt(right_vbox, "Era inicial", ["Arcaica", "Clássica", "Heroica", "Mítica"])
	_resources_opt = _add_opt(right_vbox, "Recursos", ["Padrão", "Moderado", "Alto"])
	_update_map_preview()

	# Rodapé: JOGAR / VOLTAR
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 18)
	root.add_child(footer)
	var btn_play := Button.new()
	btn_play.text = "JOGAR"
	btn_play.custom_minimum_size = Vector2(180.0, 46.0)
	btn_play.pressed.connect(_on_play)
	footer.add_child(btn_play)
	var btn_back := Button.new()
	btn_back.text = "VOLTAR"
	btn_back.custom_minimum_size = Vector2(180.0, 46.0)
	btn_back.pressed.connect(func() -> void: canceled.emit())
	footer.add_child(btn_back)

func _rebuild_slots() -> void:
	for c: Node in _slots_box.get_children():
		c.queue_free()
	_slots.clear()
	for i: int in range(_slot_count):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var lbl := Label.new()
		lbl.text = "Você" if i == 0 else "IA %d" % i
		lbl.custom_minimum_size.x = 58.0
		lbl.add_theme_color_override("font_color", Color("#f0c96d") if i == 0 else Color("#f3e5bd"))
		row.add_child(lbl)

		var god_opt := OptionButton.new()
		god_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for g: String in GODS:
			god_opt.add_item(g)
		row.add_child(god_opt)

		var team_opt := OptionButton.new()
		team_opt.custom_minimum_size.x = 68.0
		for t: int in range(1, 5):
			team_opt.add_item("Eq.%d" % t)
		team_opt.selected = i % 2
		row.add_child(team_opt)

		var diff_opt := OptionButton.new()
		diff_opt.custom_minimum_size.x = 96.0
		for d: String in DIFFS:
			diff_opt.add_item(d)
		diff_opt.selected = 1
		diff_opt.disabled = (i == 0)
		row.add_child(diff_opt)

		_slots_box.add_child(row)
		_slots.append({"god": god_opt, "team": team_opt, "diff": diff_opt, "is_ai": i > 0})

func _update_map_preview() -> void:
	if _map_opt.selected < 0 or _map_opt.selected >= _map_ids.size():
		return
	var map_id: String = _map_ids[_map_opt.selected].replace(" ", "_")
	if map_id == "alfheim":
		map_id = "altheim"
	elif map_id == "megaopolis":
		map_id = "megalopolis"
	var path: String = "res://assets/textures/ui/aom_original/ui_map_%s_128x128.png" % map_id
	_map_preview.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null

func _add_opt(parent: Control, label_text: String, items: Array[String]) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	row.add_child(lbl)
	var opt := OptionButton.new()
	opt.custom_minimum_size.x = 150.0
	for it: String in items:
		opt.add_item(it)
	row.add_child(opt)
	return opt

func _on_play() -> void:
	var players_cfg: Array[Dictionary] = []
	for s: Dictionary in _slots:
		players_cfg.append({
			"is_ai": bool(s["is_ai"]),
			"god": (s["god"] as OptionButton).get_item_text((s["god"] as OptionButton).selected),
			"team": (s["team"] as OptionButton).selected + 1,
			"difficulty": (s["diff"] as OptionButton).selected,
		})
	start_requested.emit({
		"map": _map_opt.get_item_text(_map_opt.selected),
		"visibility": _visibility_opt.selected,
		"victory": _victory_opt.selected,
		"start_age": _age_opt.selected,
		"resources": _resources_opt.selected,
		"players": players_cfg,
	})

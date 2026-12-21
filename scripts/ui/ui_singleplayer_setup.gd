class_name UISingleplayerSetup
extends "res://scripts/ui/aom_xmb_canvas.gd"

## Tela original de Mapa Aleatório / Um Jogador (coordenadas exatas de extraido/data2/uisprmsetup.xmb).

signal start_requested(config: Dictionary)
signal canceled()

const GODS: Array[String] = ["Aleatório", "Zeus", "Poseidon", "Hades", "Rá", "Ísis", "Set", "Odin", "Thor", "Loki", "Oranos", "Cronos", "Gaia"]
const GAME_TYPES: Array[String] = ["Supremacy", "Conquest", "Deathmatch", "Lightning"]
const VISIBILITIES: Array[String] = ["Normal", "Revealed"]
const DIFFS: Array[String] = ["Easy", "Moderate", "Hard", "Titan"]

var _players_opt: OptionButton
var _game_type_opt: OptionButton
var _visibility_opt: OptionButton
var _god_index: int = 0
var _map_index: int = 0
var _god_name_label: Label
var _god_preview: TextureRect
var _map_name_label: Label
var _map_preview: TextureRect
var _map_ids: Array[String] = []
var _map_names: Array[String] = []
var _diff_group: ButtonGroup
var _large_map: bool = false
var _rollover_label: Label

func _montar() -> void:
	_load_official_maps()
	moldura_padrao("ui_background_opaque_1")
	rotulo("Single Player Setup", r(52, 22, 390, 47), 22)
	imagem("ui_line_yellow", r(34, 52, 990, 54), true)

	# Topo: Players, Opponents, Game Type, Visibility
	rotulo("Players:", r(52, 78, 165, 102), 17)
	var player_counts: Array[String] = []
	for n: int in range(2, 13):
		player_counts.append(str(n))
	_players_opt = lista_rolagem(player_counts, r(168, 74, 248, 106), 0, 15)
	botao("Opponents", r(369, 76, 593, 106), func() -> void:
		_rollover_label.text = "Oponentes controlados pela IA conforme a dificuldade e o número de jogadores."
	)
	rotulo("Game Type:", r(664, 78, 796, 102), 17)
	_game_type_opt = lista_rolagem(GAME_TYPES, r(800, 74, 946, 106), 0, 14)
	rotulo("Visibility:", r(664, 156, 796, 180), 17)
	_visibility_opt = lista_rolagem(VISIBILITIES, r(800, 152, 946, 184), 0, 14)

	# Centro esquerdo: Civilização / Deus (49..305, 189..445)
	botao("Select Civ", r(66, 154, 290, 184), _open_god_picker)
	_god_preview = TextureRect.new()
	_god_preview.position = r(49, 189, 305, 445).position
	_god_preview.size = r(49, 189, 305, 445).size
	_god_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_god_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	canvas.add_child(_god_preview)
	var god_ring_path := "res://assets/textures/ui/aom_original/ui_map_boarder_template_256x256.png"
	if ResourceLoader.exists(god_ring_path):
		var god_ring := TextureRect.new()
		god_ring.texture = load(god_ring_path) as Texture2D
		god_ring.position = r(49, 189, 305, 445).position
		god_ring.size = r(49, 189, 305, 445).size
		god_ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		god_ring.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		god_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(god_ring)
	botao("▲", r(306, 267, 332, 315), func() -> void: _cycle_god(-1))
	botao("▼", r(306, 316, 332, 364), func() -> void: _cycle_god(1))
	_god_name_label = rotulo("", r(37, 450, 317, 482), 20, COR_LABEL, HORIZONTAL_ALIGNMENT_CENTER)

	# Centro direito: Mapa (351..607, 189..445)
	botao("Select Map", r(368, 154, 592, 184), _open_map_picker)
	_map_preview = TextureRect.new()
	_map_preview.position = r(351, 189, 607, 445).position
	_map_preview.size = r(351, 189, 607, 445).size
	_map_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	canvas.add_child(_map_preview)
	var main_ring_path := "res://assets/textures/ui/aom_original/ui_map_boarder_template_256x256.png"
	if ResourceLoader.exists(main_ring_path):
		var main_ring := TextureRect.new()
		main_ring.texture = load(main_ring_path) as Texture2D
		main_ring.position = r(351, 189, 607, 445).position
		main_ring.size = r(351, 189, 607, 445).size
		main_ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		main_ring.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		main_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas.add_child(main_ring)
	botao("▲", r(608, 267, 634, 315), func() -> void: _cycle_map(-1))
	botao("▼", r(608, 316, 634, 364), func() -> void: _cycle_map(1))
	_map_name_label = rotulo("", r(328, 450, 638, 482), 20, COR_LABEL, HORIZONTAL_ALIGNMENT_CENTER)

	# Rodapé esquerdo: Dificuldade
	rotulo("Difficulty", r(52, 508, 289, 528), 18)
	_diff_group = grupo_radio(DIFFS, Vector2(86, 534), 36.0, 1)

	# Rodapé centro: World Size (texturas originais isometricas)
	rotulo("World Size", r(375, 508, 600, 528), 18)
	var n_btn := TextureButton.new()
	n_btn.position = r(379, 556, 471, 640).position
	n_btn.size = r(379, 556, 471, 640).size
	n_btn.ignore_texture_size = true
	n_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var l_btn := TextureButton.new()
	l_btn.position = r(487, 534, 612, 640).position
	l_btn.size = r(487, 534, 612, 640).size
	l_btn.ignore_texture_size = true
	l_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var tex_n := load("res://assets/textures/ui/aom_original/ui_map_size_select_normal.png") as Texture2D
	var tex_nc := load("res://assets/textures/ui/aom_original/ui_map_size_select_normal_clicked.png") as Texture2D
	var tex_l := load("res://assets/textures/ui/aom_original/ui_map_size_select_large.png") as Texture2D
	var tex_lc := load("res://assets/textures/ui/aom_original/ui_map_size_select_large_clicked.png") as Texture2D
	n_btn.texture_normal = tex_nc
	l_btn.texture_normal = tex_l
	n_btn.pressed.connect(func() -> void:
		_large_map = false
		n_btn.texture_normal = tex_nc
		l_btn.texture_normal = tex_l
		_rollover_label.text = "Tamanho de mapa: Normal."
	)
	l_btn.pressed.connect(func() -> void:
		_large_map = true
		n_btn.texture_normal = tex_n
		l_btn.texture_normal = tex_lc
		_rollover_label.text = "Tamanho de mapa: Grande."
	)
	canvas.add_child(n_btn)
	canvas.add_child(l_btn)
	rotulo("Normal", r(375, 647, 476, 667), 14, COR_LABEL, HORIZONTAL_ALIGNMENT_CENTER)
	rotulo("Large", r(499, 647, 600, 667), 14, COR_LABEL, HORIZONTAL_ALIGNMENT_CENTER)

	# Rodapé direito: Rollover Section
	_rollover_label = rotulo("Use as setas ▲/▼ para escolher o Deus Maior e o Mapa Aleatório.", r(668, 522, 940, 691), 15)
	_rollover_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Botões inferiores: Start / Quit
	botao("Start", r(315, 709, 475, 741), _on_start)
	botao("Quit", r(483, 709, 643, 741), func() -> void: canceled.emit())

	_refresh_god()
	_refresh_map()

func _load_official_maps() -> void:
	_map_ids = ["random"]
	_map_names = ["Random"]
	var file := FileAccess.open("res://data/random_maps_catalog.json", FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			for m: Variant in parsed.get("maps", []):
				if m is Dictionary:
					_map_ids.append(String(m.get("id", "")))
					_map_names.append(String(m.get("name", "")))

func _open_map_picker() -> void:
	const PER_PAGE: int = 28
	var entries: Array[Dictionary] = []
	for i: int in range(_map_ids.size()):
		var mid: String = _map_ids[i].replace(" ", "_")
		if mid == "alfheim":
			mid = "altheim"
		elif mid == "megaopolis":
			mid = "megalopolis"
		entries.append({
			"label": _map_names[i],
			"texture": "res://assets/textures/ui/aom_original/ui_map_%s_128x128.png" % mid,
		})
	var total_pages: int = maxi(1, int(ceil(float(entries.size()) / float(PER_PAGE))))
	var page_state: Array[int] = [0, _map_index]

	var backdrop := TextureRect.new()
	var bg_path := "res://assets/textures/ui/aom_original/ui_background_opaque_1.png"
	if ResourceLoader.exists(bg_path):
		backdrop.texture = load(bg_path) as Texture2D
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	backdrop.add_child(margin)

	# Moldura original de pedra/tijolos (8 pecas de uimappicker.xmb)
	var bbase := "res://assets/textures/ui/aom_original/"
	var bpieces: Array[Dictionary] = [
		{"f": "ui_border_top_left_corner.png", "al": 0.0, "at": 0.0, "ar": 0.0, "ab": 0.0, "ol": 0.0, "ot": 0.0, "or": 32.0, "ob": 32.0},
		{"f": "ui_border_top_right_corner.png", "al": 1.0, "at": 0.0, "ar": 1.0, "ab": 0.0, "ol": -32.0, "ot": 0.0, "or": 0.0, "ob": 32.0},
		{"f": "ui_border_bottom_left_corner.png", "al": 0.0, "at": 1.0, "ar": 0.0, "ab": 1.0, "ol": 0.0, "ot": -32.0, "or": 32.0, "ob": 0.0},
		{"f": "ui_border_bottom_right_corner.png", "al": 1.0, "at": 1.0, "ar": 1.0, "ab": 1.0, "ol": -32.0, "ot": -32.0, "or": 0.0, "ob": 0.0},
		{"f": "ui_border_top_middle.png", "al": 0.0, "at": 0.0, "ar": 1.0, "ab": 0.0, "ol": 32.0, "ot": 0.0, "or": -32.0, "ob": 32.0},
		{"f": "ui_border_bottom_middle.png", "al": 0.0, "at": 1.0, "ar": 1.0, "ab": 1.0, "ol": 32.0, "ot": -32.0, "or": -32.0, "ob": 0.0},
		{"f": "ui_border_left_middle.png", "al": 0.0, "at": 0.0, "ar": 0.0, "ab": 1.0, "ol": 0.0, "ot": 32.0, "or": 32.0, "ob": -32.0},
		{"f": "ui_border_right_middle.png", "al": 1.0, "at": 0.0, "ar": 1.0, "ab": 1.0, "ol": -32.0, "ot": 32.0, "or": 0.0, "ob": -32.0},
	]
	for bp: Dictionary in bpieces:
		var bp_path: String = bbase + String(bp["f"])
		if not ResourceLoader.exists(bp_path):
			continue
		var tr := TextureRect.new()
		tr.texture = load(bp_path) as Texture2D
		tr.anchor_left = float(bp["al"])
		tr.anchor_top = float(bp["at"])
		tr.anchor_right = float(bp["ar"])
		tr.anchor_bottom = float(bp["ab"])
		tr.offset_left = float(bp["ol"])
		tr.offset_top = float(bp["ot"])
		tr.offset_right = float(bp["or"])
		tr.offset_bottom = float(bp["ob"])
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.z_index = 5
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		backdrop.add_child(tr)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var hdr := HBoxContainer.new()
	root.add_child(hdr)
	var title := Label.new()
	title.text = "Seleção de mapa"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	hdr.add_child(title)
	var btn_tex_path := "res://assets/textures/ui/aom_original/ui_pregame_button.png"
	var aom_btn_style: StyleBoxTexture = null
	if ResourceLoader.exists(btn_tex_path):
		var atlas := AtlasTexture.new()
		var bt := load(btn_tex_path) as Texture2D
		atlas.atlas = bt
		atlas.region = Rect2(0.0, 0.0, bt.get_width() * 0.68, bt.get_height() * 0.5)
		aom_btn_style = StyleBoxTexture.new()
		aom_btn_style.texture = atlas
		aom_btn_style.texture_margin_left = 10.0
		aom_btn_style.texture_margin_right = 10.0
		aom_btn_style.texture_margin_top = 4.0
		aom_btn_style.texture_margin_bottom = 4.0
	var style_aom_btn := func(b: Button) -> void:
		if aom_btn_style != null:
			b.add_theme_stylebox_override("normal", aom_btn_style)
			b.add_theme_stylebox_override("hover", aom_btn_style)
			b.add_theme_stylebox_override("pressed", aom_btn_style)
			b.add_theme_stylebox_override("focus", aom_btn_style)
			b.add_theme_color_override("font_color", Color8(18, 44, 66))

	var prev_btn := Button.new()
	prev_btn.custom_minimum_size = Vector2(64.0, 32.0)
	var prev_tex := "res://assets/textures/ui/aom_original/ui_button_arrow_left_64x32.png"
	if ResourceLoader.exists(prev_tex):
		var ps := StyleBoxTexture.new()
		ps.texture = load(prev_tex) as Texture2D
		prev_btn.add_theme_stylebox_override("normal", ps)
		prev_btn.add_theme_stylebox_override("hover", ps)
		prev_btn.add_theme_stylebox_override("pressed", ps)
		prev_btn.add_theme_stylebox_override("focus", ps)
	else:
		prev_btn.text = "←"
		style_aom_btn.call(prev_btn)
	hdr.add_child(prev_btn)
	var page_lbl := Label.new()
	page_lbl.custom_minimum_size.x = 84.0
	page_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	hdr.add_child(page_lbl)
	var next_btn := Button.new()
	next_btn.custom_minimum_size = Vector2(64.0, 32.0)
	var next_tex := "res://assets/textures/ui/aom_original/ui_button_arrow_right_64x32.png"
	if ResourceLoader.exists(next_tex):
		var ns := StyleBoxTexture.new()
		ns.texture = load(next_tex) as Texture2D
		next_btn.add_theme_stylebox_override("normal", ns)
		next_btn.add_theme_stylebox_override("hover", ns)
		next_btn.add_theme_stylebox_override("pressed", ns)
		next_btn.add_theme_stylebox_override("focus", ns)
	else:
		next_btn.text = "→"
		style_aom_btn.call(next_btn)
	hdr.add_child(next_btn)
	root.add_child(HSeparator.new())

	var grid := GridContainer.new()
	grid.columns = 7
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	root.add_child(grid)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	root.add_child(footer)
	var desc_frame := PanelContainer.new()
	desc_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var df_style := StyleBoxFlat.new()
	df_style.bg_color = Color(0.0, 0.0, 0.0, 0.18)
	df_style.border_color = Color("b69a61")
	df_style.set_border_width_all(1)
	df_style.content_margin_left = 10.0
	df_style.content_margin_right = 10.0
	df_style.content_margin_top = 4.0
	df_style.content_margin_bottom = 4.0
	desc_frame.add_theme_stylebox_override("panel", df_style)
	footer.add_child(desc_frame)
	var desc_box := Label.new()
	desc_box.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	desc_box.add_theme_color_override("font_color", Color("#f3e5bd"))
	desc_box.text = "Selecione um mapa e clique em Aceitar."
	desc_frame.add_child(desc_box)
	var ok_btn := Button.new()
	ok_btn.text = "Aceitar"
	ok_btn.custom_minimum_size = Vector2(140.0, 38.0)
	style_aom_btn.call(ok_btn)
	footer.add_child(ok_btn)
	var cancel_btn := Button.new()
	cancel_btn.text = "Cancelar"
	cancel_btn.custom_minimum_size = Vector2(140.0, 38.0)
	style_aom_btn.call(cancel_btn)
	footer.add_child(cancel_btn)

	var render_page := func() -> void:
		for c: Node in grid.get_children():
			c.queue_free()
		page_lbl.text = "Página %d" % (page_state[0] + 1)
		var start_i: int = page_state[0] * PER_PAGE
		var end_i: int = mini(entries.size(), start_i + PER_PAGE)
		for i: int in range(start_i, end_i):
			var entry: Dictionary = entries[i]
			var btn := Button.new()
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			btn.text = String(entry.get("label", ""))
			var tpath: String = String(entry.get("texture", ""))
			if not tpath.is_empty() and ResourceLoader.exists(tpath):
				btn.icon = load(tpath) as Texture2D
				btn.expand_icon = true
				btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
				btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var ring_path := "res://assets/textures/ui/aom_original/ui_map_boarder_template_128x128.png"
			if ResourceLoader.exists(ring_path):
				var ring := TextureRect.new()
				ring.texture = load(ring_path) as Texture2D
				ring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ring.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				ring.offset_bottom = -20.0
				ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(ring)
			var empty_sb := StyleBoxEmpty.new()
			btn.add_theme_stylebox_override("normal", empty_sb)
			btn.add_theme_stylebox_override("hover", empty_sb)
			btn.add_theme_stylebox_override("pressed", empty_sb)
			btn.add_theme_stylebox_override("focus", empty_sb)
			btn.add_theme_color_override("font_color", Color("#f3e5bd"))
			var idx: int = i
			btn.pressed.connect(func() -> void:
				page_state[1] = idx
				desc_box.text = "Mapa selecionado: %s" % String(entry.get("label", ""))
			)
			grid.add_child(btn)

	prev_btn.pressed.connect(func() -> void:
		page_state[0] = (page_state[0] - 1 + total_pages) % total_pages
		render_page.call()
	)
	next_btn.pressed.connect(func() -> void:
		page_state[0] = (page_state[0] + 1) % total_pages
		render_page.call()
	)
	ok_btn.pressed.connect(func() -> void:
		_map_index = page_state[1]
		_refresh_map()
		backdrop.queue_free()
	)
	cancel_btn.pressed.connect(backdrop.queue_free)
	render_page.call()

func _god_icon_path(god_name: String) -> String:
	var key: String = god_name.to_lower()
	var map_names: Dictionary = {
		"aleatório": "all_random", "random": "all_random",
		"zeus": "zeus", "poseidon": "poseidon", "hades": "hades",
		"rá": "ra", "ra": "ra", "ísis": "isis", "isis": "isis", "set": "set",
		"odin": "odin", "thor": "thor", "loki": "loki",
		"oranos": "oranos", "cronos": "kronos", "kronos": "kronos", "gaia": "gaia",
	}
	if map_names.has(key):
		return "res://assets/textures/ui/aom_original/ui_god_%s_128x128.png" % String(map_names[key])
	return ""

func _open_god_picker() -> void:
	var civ_rows: Array[Dictionary] = [
		{"civ": "Greek", "gods": ["Zeus", "Hades", "Poseidon"]},
		{"civ": "Egyptian", "gods": ["Rá", "Ísis", "Set"]},
		{"civ": "Norse", "gods": ["Thor", "Odin", "Loki"]},
		{"civ": "Atlantean", "gods": ["Cronos", "Oranos", "Gaia"]},
	]
	var minor_gods: Dictionary = {
		"Zeus": ["Atena / Hermes", "Apolo / Dionísio", "Hefesto / Hera"],
		"Hades": ["Atena / Ares", "Apolo / Afrodite", "Hefesto / Ártemis"],
		"Poseidon": ["Ares / Hermes", "Afrodite / Dionísio", "Ártemis / Hefesto"],
		"Rá": ["Bast / Ptah", "Hathor / Sekhmet", "Hórus / Osíris"],
		"Ísis": ["Anúbis / Bast", "Hathor / Néftis", "Osíris / Thoth"],
		"Set": ["Anúbis / Ptah", "Néftis / Sekhmet", "Hórus / Thoth"],
		"Thor": ["Forseti / Freyja", "Bragi / Skadi", "Baldr / Tyr"],
		"Odin": ["Freyja / Heimdall", "Njord / Skadi", "Baldr / Tyr"],
		"Loki": ["Forseti / Heimdall", "Bragi / Njord", "Hel / Tyr"],
		"Cronos": ["Leto / Prometeu", "Hipérion / Reia", "Hélio / Hécate"],
		"Oranos": ["Oceano / Prometeu", "Hipérion / Teia", "Hécate / Hélio"],
		"Gaia": ["Leto / Oceano", "Reia / Teia", "Atlas / Hécate"],
	}
	var backdrop := TextureRect.new()
	var bg_path := "res://assets/textures/ui/aom_original/ui_background_opaque_1.png"
	if ResourceLoader.exists(bg_path):
		backdrop.texture = load(bg_path) as Texture2D
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	backdrop.add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var title := Label.new()
	title.text = "Major God Selection"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	root.add_child(split)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 10)
	split.add_child(left_col)

	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size.x = 280.0
	var rp_style := StyleBoxFlat.new()
	rp_style.bg_color = Color("12283ce6")
	rp_style.border_color = Color("b69a61")
	rp_style.set_border_width_all(2)
	rp_style.set_content_margin_all(12)
	right_panel.add_theme_stylebox_override("panel", rp_style)
	split.add_child(right_panel)

	var r_vbox := VBoxContainer.new()
	r_vbox.add_theme_constant_override("separation", 8)
	right_panel.add_child(r_vbox)
	var r_name := Label.new()
	r_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_name.add_theme_font_size_override("font_size", 20)
	r_name.add_theme_color_override("font_color", Color("#f0c96d"))
	r_vbox.add_child(r_name)
	var r_sub := Label.new()
	r_sub.text = "Minor Gods and God Powers"
	r_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r_sub.add_theme_font_size_override("font_size", 12)
	r_sub.add_theme_color_override("font_color", Color("#cbd5e1"))
	r_vbox.add_child(r_sub)
	var r_ages := Label.new()
	r_ages.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r_ages.add_theme_color_override("font_color", Color("#f3e5bd"))
	r_vbox.add_child(r_ages)

	var minor_portraits: Dictionary = {
		"Zeus": [["greek athena", "greek hermes"], ["greek apollo", "greek dionysus"], ["greek hephaestus", "greek hera"]],
		"Hades": [["greek athena", "greek ares"], ["greek apollo", "greek aphrodite"], ["greek hephaestus", "greek artemis"]],
		"Poseidon": [["greek ares", "greek hermes"], ["greek aphrodite", "greek dionysus"], ["greek artemis", "greek hephaestus"]],
		"Rá": [["egypt bast", "egypt ptah"], ["egypt hathor", "egypt sekhmet"], ["egypt horus", "egypt osiris"]],
		"Ísis": [["egypt anubis", "egypt bast"], ["egypt hathor", "egypt nephthys"], ["egypt osiris", "egypt thoth"]],
		"Set": [["egypt anubis", "egypt ptah"], ["egypt nephthys", "egypt sekhmet"], ["egypt horus", "egypt thoth"]],
		"Thor": [["norse forseti", "norse freyja"], ["norse bragi", "norse skadi"], ["norse baldr", "norse tyr"]],
		"Odin": [["norse freyja", "norse heimdall"], ["norse njord", "norse skadi"], ["norse baldr", "norse tyr"]],
		"Loki": [["norse forseti", "norse heimdall"], ["norse bragi", "norse njord"], ["norse hel", "norse tyr"]],
		"Cronos": [["atlantis leto", "atlantis prometheus"], ["atlantis hyperion", "atlantis rheia"], ["atlantis helios", "atlantis hekate"]],
		"Oranos": [["atlantis okeanus", "atlantis prometheus"], ["atlantis hyperion", "atlantis theia"], ["atlantis hekate", "atlantis helios"]],
		"Gaia": [["atlantis leto", "atlantis okeanus"], ["atlantis rheia", "atlantis theia"], ["atlantis atlas", "atlantis hekate"]],
	}
	var age_titles: Array[String] = ["Classical Age", "Heroic Age", "Mythic Age"]
	var r_portraits_box := VBoxContainer.new()
	r_portraits_box.add_theme_constant_override("separation", 8)
	r_vbox.add_child(r_portraits_box)
	r_ages.visible = false

	var god_bonuses: Dictionary = {
		"Zeus": "Worship ZEUS:\n+10 Favor inicial, limite 200\nHoplitas +12% vel.\nInfantaria +25% dano vs edifícios",
		"Hades": "Worship HADES:\nUnidades humanas mortas têm 25% chance de virar Sombra\nArqueiros +10% dano, edifícios +25% HP",
		"Poseidon": "Worship POSEIDON:\nMilícia surge ao destruir edifícios\nCavalaria mais barata, barcos mais rápidos",
		"Rá": "Worship RA:\nMonumentos empoderam ao redor\nSacerdotes podem empoderar edifícios\nCarruagens/Elefantes +10% HP",
		"Ísis": "Worship ISIS:\nMonumentos bloqueiam poderes divinos\nTecnologias 10% mais baratas\n+3 pop por Centro da Cidade",
		"Set": "Worship SET:\nFaraó invoca animais selvagens\nSacerdotes convertem animais\nBarracas/Fortalezas mais baratas",
		"Thor": "Worship THOR:\nAnões mais baratos e coletam ouro mais rápido\nAcesso imediato à Arsenal Anão",
		"Odin": "Worship ODIN:\nHumanos regeneram HP lentamente\nCorvos batedores automáticos\nCaça 10% mais rápida",
		"Loki": "Worship LOKI:\nHersir invocam unidades míticas em combate\nUnidades míticas 10% mais baratas\nHersir mais rápidos",
		"Cronos": "Worship KRONOS:\nTime Shift em edifícios\nUnidades míticas/cerco mais baratas\n2 Oráculos iniciais",
		"Oranos": "Worship ORANOS:\nSky Passage teletransporta tropas\nVisão ampliada nos edifícios\n+4% vel. de movimento",
		"Gaia": "Worship GAIA:\nVegetação regenera HP e protege construção\nEconomia acelerada\nNavios de pesca/comércio mais baratos",
	}
	var r_bonus := Label.new()
	r_bonus.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r_bonus.add_theme_font_size_override("font_size", 12)
	r_bonus.add_theme_color_override("font_color", Color("#f0c96d"))
	r_vbox.add_child(r_bonus)

	var chosen_name: Array[String] = [GODS[_god_index]]
	var update_info := func(gname: String) -> void:
		chosen_name[0] = gname
		r_name.text = gname
		r_bonus.text = String(god_bonuses.get(gname, ""))
		for c: Node in r_portraits_box.get_children():
			c.queue_free()
		if minor_portraits.has(gname):
			var age_lists: Array = minor_portraits[gname]
			for ai: int in range(3):
				var albl := Label.new()
				albl.text = age_titles[ai]
				albl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				albl.add_theme_font_size_override("font_size", 13)
				albl.add_theme_color_override("font_color", Color("#f3e5bd"))
				r_portraits_box.add_child(albl)
				var prow := HBoxContainer.new()
				prow.alignment = BoxContainer.ALIGNMENT_CENTER
				prow.add_theme_constant_override("separation", 12)
				r_portraits_box.add_child(prow)
				for pkey_v: Variant in age_lists[ai]:
					var pkey: String = String(pkey_v)
					var ppath: String = "res://assets/textures/misc/god minor portrait %s.png" % pkey
					var ptex := TextureRect.new()
					ptex.custom_minimum_size = Vector2(72.0, 72.0)
					ptex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					ptex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					if ResourceLoader.exists(ppath):
						ptex.texture = load(ppath) as Texture2D
					prow.add_child(ptex)
		else:
			var rand_lbl := Label.new()
			rand_lbl.text = "Escolhe um Deus Maior aleatoriamente ao iniciar."
			rand_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rand_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rand_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
			r_portraits_box.add_child(rand_lbl)

	for row_data: Dictionary in civ_rows:
		var hbox := HBoxContainer.new()
		hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 12)
		left_col.add_child(hbox)
		var civ_lbl := Label.new()
		civ_lbl.text = String(row_data["civ"])
		civ_lbl.custom_minimum_size.x = 96.0
		civ_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		civ_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
		hbox.add_child(civ_lbl)
		for gname_v: Variant in row_data["gods"]:
			var gname: String = String(gname_v)
			var btn := Button.new()
			btn.text = gname
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			var empty_sb := StyleBoxEmpty.new()
			btn.add_theme_stylebox_override("normal", empty_sb)
			btn.add_theme_stylebox_override("hover", empty_sb)
			btn.add_theme_stylebox_override("pressed", empty_sb)
			btn.add_theme_stylebox_override("focus", empty_sb)
			btn.add_theme_color_override("font_color", Color("#f3e5bd"))
			var ipath: String = _god_icon_path(gname)
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				btn.icon = load(ipath) as Texture2D
				btn.expand_icon = true
				btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
				btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var gring_path := "res://assets/textures/ui/aom_original/ui_map_boarder_template_128x128.png"
			if ResourceLoader.exists(gring_path):
				var gring := TextureRect.new()
				gring.texture = load(gring_path) as Texture2D
				gring.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				gring.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				gring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				gring.offset_bottom = -20.0
				gring.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(gring)
			btn.pressed.connect(func() -> void: update_info.call(gname))
			hbox.add_child(btn)

	update_info.call(chosen_name[0])

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 14)
	root.add_child(footer)
	var btn_tex_p := "res://assets/textures/ui/aom_original/ui_pregame_button.png"
	var gb_style: StyleBoxTexture = null
	if ResourceLoader.exists(btn_tex_p):
		var at := AtlasTexture.new()
		var bt := load(btn_tex_p) as Texture2D
		at.atlas = bt
		at.region = Rect2(0.0, 0.0, bt.get_width() * 0.68, bt.get_height() * 0.5)
		gb_style = StyleBoxTexture.new()
		gb_style.texture = at
		gb_style.texture_margin_left = 10.0
		gb_style.texture_margin_right = 10.0
		gb_style.texture_margin_top = 4.0
		gb_style.texture_margin_bottom = 4.0
	var apply_gb := func(b: Button) -> void:
		if gb_style != null:
			b.add_theme_stylebox_override("normal", gb_style)
			b.add_theme_stylebox_override("hover", gb_style)
			b.add_theme_stylebox_override("pressed", gb_style)
			b.add_theme_stylebox_override("focus", gb_style)
			b.add_theme_color_override("font_color", Color8(18, 44, 66))

	var btn_rand := Button.new()
	btn_rand.text = "Random"
	btn_rand.custom_minimum_size = Vector2(120.0, 38.0)
	apply_gb.call(btn_rand)
	btn_rand.pressed.connect(func() -> void: update_info.call("Aleatório"))
	footer.add_child(btn_rand)
	var btn_ok := Button.new()
	btn_ok.text = "OK"
	btn_ok.custom_minimum_size = Vector2(120.0, 38.0)
	apply_gb.call(btn_ok)
	btn_ok.pressed.connect(func() -> void:
		var found: int = GODS.find(chosen_name[0])
		if found >= 0:
			_god_index = found
		_refresh_god()
		backdrop.queue_free()
	)
	footer.add_child(btn_ok)
	var btn_cancel := Button.new()
	btn_cancel.text = "Cancel"
	btn_cancel.custom_minimum_size = Vector2(120.0, 38.0)
	apply_gb.call(btn_cancel)
	btn_cancel.pressed.connect(backdrop.queue_free)
	footer.add_child(btn_cancel)

func _show_grid_picker(title_text: String, entries: Array[Dictionary], columns: int, on_pick: Callable) -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.05, 0.07, 0.72)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
	backdrop.add_child(margin)

	var panel := PanelContainer.new()
	var p_style := StyleBoxFlat.new()
	p_style.bg_color = Color("12283ce6")
	p_style.border_color = Color("b69a61")
	p_style.set_border_width_all(2)
	p_style.set_corner_radius_all(6)
	p_style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", p_style)
	margin.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	vbox.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)

	for i: int in range(entries.size()):
		var entry: Dictionary = entries[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0.0, 96.0)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.text = String(entry.get("label", ""))
		var tex_path: String = String(entry.get("texture", ""))
		if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
			btn.icon = load(tex_path) as Texture2D
			btn.expand_icon = true
			btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var idx: int = i
		btn.pressed.connect(func() -> void:
			on_pick.call(idx)
			backdrop.queue_free()
		)
		grid.add_child(btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "CANCELAR"
	cancel_btn.custom_minimum_size.y = 40.0
	cancel_btn.pressed.connect(backdrop.queue_free)
	vbox.add_child(cancel_btn)

func _cycle_god(delta: int) -> void:
	_god_index = (_god_index + delta + GODS.size()) % GODS.size()
	_refresh_god()

func _refresh_god() -> void:
	var g: String = GODS[_god_index]
	_god_name_label.text = g
	if _god_preview != null:
		var ipath: String = _god_icon_path(g)
		_god_preview.texture = load(ipath) as Texture2D if not ipath.is_empty() and ResourceLoader.exists(ipath) else null

func _cycle_map(delta: int) -> void:
	if _map_ids.is_empty():
		return
	_map_index = (_map_index + delta + _map_ids.size()) % _map_ids.size()
	_refresh_map()

func _refresh_map() -> void:
	if _map_ids.is_empty():
		return
	_map_name_label.text = _map_names[_map_index]
	var map_id: String = _map_ids[_map_index].replace(" ", "_")
	if map_id == "alfheim":
		map_id = "altheim"
	elif map_id == "megaopolis":
		map_id = "megalopolis"
	var path: String = "res://assets/textures/ui/aom_original/ui_map_%s_128x128.png" % map_id
	_map_preview.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null

func _on_start() -> void:
	var diff_idx: int = 1
	var buttons: Array[BaseButton] = _diff_group.get_buttons()
	for i: int in range(buttons.size()):
		if buttons[i].button_pressed:
			diff_idx = i
			break
	start_requested.emit({
		"players_count": _players_opt.selected + 2,
		"god": GODS[_god_index],
		"map": _map_ids[_map_index] if not _map_ids.is_empty() else "random",
		"game_type": GAME_TYPES[_game_type_opt.selected],
		"visibility": VISIBILITIES[_visibility_opt.selected],
		"difficulty": diff_idx,
		"large_map": _large_map,
	})

class_name UISingleplayerSetup
extends PanelContainer

## Tela de configuração de escaramuça / single player (equivalente a uisingleplayersetup.xmb).

signal start_requested(config: Dictionary)
signal canceled()

var _map_opt: OptionButton
var _god_opt: OptionButton
var _diff_opt: OptionButton
var _opponents_spin: SpinBox

func _ready() -> void:
	custom_minimum_size = Vector2(460.0, 360.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	add_theme_stylebox_override("panel", style)
	_build_ui()

func _load_official_maps() -> Array[String]:
	var names: Array[String] = ["Aleatório"]
	var file := FileAccess.open("res://data/random_maps_catalog.json", FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			for m: Variant in parsed.get("maps", []):
				if m is Dictionary:
					names.append(String(m.get("name", "")))
	if names.size() == 1:
		names.append_array(["Acropolis", "Oasis", "Alfheim", "Mediterranean", "Tundra"])
	return names

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var title := Label.new()
	title.text = "MAPA ALEATÓRIO (UM JOGADOR)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	_map_opt = _add_opt(root, "Mapa", _load_official_maps())
	_god_opt = _add_opt(root, "Seu Deus", ["Aleatório", "Zeus", "Poseidon", "Hades", "Rá", "Ísis", "Set", "Odin", "Thor", "Loki", "Oranos", "Cronos", "Gaia"])
	_diff_opt = _add_opt(root, "Dificuldade IA", ["Fácil", "Moderada", "Difícil", "Titã"])

	var opp_row := HBoxContainer.new()
	root.add_child(opp_row)
	var opp_lbl := Label.new()
	opp_lbl.text = "Oponentes IA (1–11)"
	opp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opp_lbl.add_theme_color_override("font_color", Color("#f5ebd1"))
	opp_row.add_child(opp_lbl)
	_opponents_spin = SpinBox.new()
	_opponents_spin.min_value = 1
	_opponents_spin.max_value = 11
	_opponents_spin.value = 1
	opp_row.add_child(_opponents_spin)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	root.add_child(btns)
	var start_btn := Button.new()
	start_btn.text = "INICIAR PARTIDA"
	start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_btn.custom_minimum_size.y = 44
	start_btn.pressed.connect(func() -> void:
		start_requested.emit({
			"map": _map_opt.get_item_text(_map_opt.selected),
			"god": _god_opt.get_item_text(_god_opt.selected),
			"difficulty": _diff_opt.selected,
			"opponents": int(_opponents_spin.value)
		})
	)
	btns.add_child(start_btn)
	var cancel_btn := Button.new()
	cancel_btn.text = "VOLTAR"
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size.y = 44
	cancel_btn.pressed.connect(func() -> void: canceled.emit())
	btns.add_child(cancel_btn)

func _add_opt(parent: Control, label_text: String, items: Array[String]) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", Color("#f5ebd1"))
	row.add_child(lbl)
	var opt := OptionButton.new()
	opt.custom_minimum_size.x = 180
	for it: String in items:
		opt.add_item(it)
	row.add_child(opt)
	return opt

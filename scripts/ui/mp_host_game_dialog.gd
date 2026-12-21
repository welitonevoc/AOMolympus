class_name MPHostGameDialog
extends PanelContainer

## Diálogo dedicado para hospedar partida (equivalente a uihostgamedialog.xmb).

signal host_requested(config: Dictionary)
signal canceled()

var _name_input: LineEdit
var _password_input: LineEdit
var _port_input: SpinBox
var _players_input: SpinBox
var _private_check: CheckButton

func _ready() -> void:
	custom_minimum_size = Vector2(440.0, 360.0)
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

	var title := Label.new()
	title.text = "HOSPEDAR PARTIDA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)

	root.add_child(HSeparator.new())

	_name_input = _add_line(root, "Nome da sala", "Arena do Olimpo")
	_password_input = _add_line(root, "Senha (opcional)", "")
	_password_input.secret = true

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	root.add_child(row)

	var p_box := VBoxContainer.new()
	p_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(p_box)
	var p_lbl := Label.new()
	p_lbl.text = "Jogadores (2–12)"
	p_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	p_box.add_child(p_lbl)
	_players_input = SpinBox.new()
	_players_input.min_value = 2
	_players_input.max_value = 12
	_players_input.value = 2
	p_box.add_child(_players_input)

	var port_box := VBoxContainer.new()
	port_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(port_box)
	var port_lbl := Label.new()
	port_lbl.text = "Porta"
	port_lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	port_box.add_child(port_lbl)
	_port_input = SpinBox.new()
	_port_input.min_value = 1024
	_port_input.max_value = 65535
	_port_input.value = 55000
	port_box.add_child(_port_input)

	_private_check = CheckButton.new()
	_private_check.text = "Sala privada (somente convite/IP)"
	_private_check.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_private_check)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var btn_host := Button.new()
	btn_host.text = "CRIAR SALA"
	btn_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_host.custom_minimum_size.y = 44
	btn_host.pressed.connect(_on_host_pressed)
	buttons.add_child(btn_host)

	var btn_cancel := Button.new()
	btn_cancel.text = "CANCELAR"
	btn_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel.custom_minimum_size.y = 44
	btn_cancel.pressed.connect(func() -> void: canceled.emit())
	buttons.add_child(btn_cancel)

func _add_line(parent: Control, label_text: String, placeholder: String) -> LineEdit:
	var lbl := Label.new()
	lbl.text = label_text
	lbl.add_theme_color_override("font_color", Color("#f3e5bd"))
	parent.add_child(lbl)
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.custom_minimum_size.y = 38
	parent.add_child(edit)
	return edit

func _on_host_pressed() -> void:
	var room_name: String = _name_input.text.strip_edges()
	if room_name.is_empty():
		room_name = "Arena do Olimpo"
	host_requested.emit({
		"name": room_name,
		"password": _password_input.text,
		"max_players": int(_players_input.value),
		"port": int(_port_input.value),
		"private": _private_check.button_pressed
	})

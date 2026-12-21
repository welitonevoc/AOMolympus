class_name MPFriendsDialogs
extends PanelContainer

## Diálogos de amigos (adicionar, convidar e remover — equivalente a uifriendsdialogs.xmb).

signal friend_action_requested(action: String, username: String)
signal canceled()

var _title_label: Label
var _desc_label: Label
var _input: LineEdit
var _action: String = "add"
var _target: String = ""

func _ready() -> void:
	custom_minimum_size = Vector2(380.0, 220.0)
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
	_title_label.text = "ADICIONAR AMIGO"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_title_label)

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_desc_label)

	_input = LineEdit.new()
	_input.placeholder_text = "Nome de usuário"
	_input.custom_minimum_size.y = 40
	root.add_child(_input)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var btn_ok := Button.new()
	btn_ok.text = "CONFIRMAR"
	btn_ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_ok.custom_minimum_size.y = 42
	btn_ok.pressed.connect(_on_confirm)
	buttons.add_child(btn_ok)

	var btn_cancel := Button.new()
	btn_cancel.text = "CANCELAR"
	btn_cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_cancel.custom_minimum_size.y = 42
	btn_cancel.pressed.connect(func() -> void:
		hide()
		canceled.emit()
	)
	buttons.add_child(btn_cancel)

func open_add() -> void:
	_action = "add"
	_target = ""
	_title_label.text = "ADICIONAR AMIGO"
	_desc_label.text = "Digite o nome de usuário do jogador:"
	_input.text = ""
	_input.show()
	show()

func open_confirm(action: String, username: String, title: String, message: String) -> void:
	_action = action
	_target = username
	_title_label.text = title
	_desc_label.text = message
	_input.hide()
	show()

func _on_confirm() -> void:
	var user: String = _input.text.strip_edges() if _action == "add" else _target
	if user.is_empty():
		return
	hide()
	friend_action_requested.emit(_action, user)

class_name MPLoginESOScreen
extends Control

const LocalService = preload("res://scripts/pvp/local_pvp_service.gd")
var _pvp_service: LocalPVPService = LocalService.new()

## Acesso de demonstração local; não autentica contas em servidor.
signal login_solicitado(usuario: String)
signal cancelar_solicitado()

var _usuario_input: LineEdit
var _senha_input: LineEdit
var _status_label: Label
var _form: VBoxContainer
var _profile: VBoxContainer
var _margin: MarginContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	get_viewport().size_changed.connect(_update_safe_area)
	visibility_changed.connect(_on_visibility_changed)
	_update_safe_area()
	_load_demo_session()

func _style(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(14)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style

func _build_ui() -> void:
	var palette := Theme.new()
	palette.default_font_size = 18
	palette.set_color("font_color", "Label", Color("e6eaf2"))
	palette.set_color("font_color", "Button", Color("f3d69b"))
	palette.set_stylebox("normal", "Button", _style(Color("192d47"), Color("546582")))
	palette.set_stylebox("hover", "Button", _style(Color("294462"), Color("dfbd79")))
	palette.set_stylebox("pressed", "Button", _style(Color("354961"), Color("dfbd79")))
	palette.set_stylebox("focus", "Button", _style(Color("294462"), Color("f9d18c")))
	palette.set_stylebox("normal", "LineEdit", _style(Color("0b1424"), Color("354860")))
	palette.set_stylebox("focus", "LineEdit", _style(Color("111e30"), Color("dfbd79")))
	theme = palette
	var background := ColorRect.new()
	background.color = Color("080f1d")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	add_child(_margin)
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_margin.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("101e32"), Color("44516b")))
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 16)
	panel.add_child(content)
	_label(content, "O L Y M P U S", 30)
	_label(content, "PVP  /  ARENA DOS DEUSES", 16)
	_form = VBoxContainer.new()
	_form.add_theme_constant_override("separation", 12)
	content.add_child(_form)
	_label(_form, "Sua próxima conquista começa aqui.", 16)
	_label(_form, "Usuário", 16)
	_usuario_input = LineEdit.new()
	_usuario_input.placeholder_text = "Nome de usuário"
	_usuario_input.custom_minimum_size.y = 56
	_form.add_child(_usuario_input)
	_label(_form, "Senha", 16)
	_senha_input = LineEdit.new()
	_senha_input.placeholder_text = "Sua senha"
	_senha_input.secret = true
	_senha_input.custom_minimum_size.y = 56
	_form.add_child(_senha_input)
	_usuario_input.text_submitted.connect(func(_text: String) -> void: _senha_input.grab_focus())
	_senha_input.text_submitted.connect(func(_text: String) -> void: _request_login())
	var reveal := CheckButton.new()
	reveal.text = "Mostrar senha"
	reveal.custom_minimum_size.y = 48
	reveal.toggled.connect(func(enabled: bool) -> void: _senha_input.secret = not enabled)
	_form.add_child(reveal)
	_button(_form, "ENTRAR NA ARENA", _request_login)
	_label(_form, "Acesso local de teste: admin / admin", 14)
	_profile = VBoxContainer.new()
	_profile.add_theme_constant_override("separation", 16)
	_profile.visible = false
	content.add_child(_profile)
	_label(_profile, "Bem-vindo, admin", 24)
	_label(_profile, "PERFIL DE DEMONSTRAÇÃO", 14)
	_label(_profile, "Rating: —    Vitórias: —    Partidas: —", 15)
	var service_status := Label.new()
	service_status.text = "● MODO LOCAL  ·  SERVIÇO PVP OFFLINE"
	service_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	service_status.add_theme_color_override("font_color", Color("#e9a45b"))
	service_status.add_theme_font_size_override("font_size", 14)
	_profile.add_child(service_status)
	_label(_profile, "Partidas online e ranqueadas\nem desenvolvimento.", 16)
	var pvp_actions := HBoxContainer.new()
	pvp_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	pvp_actions.add_theme_constant_override("separation", 8)
	_profile.add_child(pvp_actions)
	for action_name: String in ["PARTIDA RÁPIDA", "RANQUEADA", "AMIGOS"]:
		var action_button := Button.new()
		action_button.text = action_name
		action_button.disabled = true
		action_button.custom_minimum_size = Vector2(130, 52)
		action_button.tooltip_text = "Disponível quando o serviço PVP estiver conectado."
		pvp_actions.add_child(action_button)
	var account_button := Button.new()
	account_button.text = "CONFIGURAÇÕES DA CONTA"
	account_button.disabled = true
	account_button.custom_minimum_size.y = 52
	account_button.tooltip_text = "Disponível quando o serviço de contas estiver conectado."
	_profile.add_child(account_button)
	_button(_profile, "SAIR DA CONTA", _logout)
	_status_label = _label(content, "", 16)
	_button(content, "VOLTAR", _back)

func _label(parent: Control, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 56
	button.pressed.connect(callback)
	parent.add_child(button)

func _request_login() -> void:
	if not _pvp_service.login(_usuario_input.text, _senha_input.text):
		_status_label.text = "Usuário ou senha incorretos."
		_senha_input.clear()
		_senha_input.grab_focus()
		return
	_senha_input.clear()
	_save_demo_session()
	_form.hide()
	_profile.show()
	_status_label.text = "Sessão local iniciada."
	login_solicitado.emit("admin")

func _logout() -> void:
	_pvp_service.logout()
	_remove_demo_session()
	_profile.hide()
	_form.show()
	_senha_input.clear()
	_status_label.text = ""
	_usuario_input.grab_focus()

func _back() -> void:
	_logout()
	cancelar_solicitado.emit()

func _on_visibility_changed() -> void:
	if is_visible_in_tree() and is_instance_valid(_usuario_input):
		_usuario_input.grab_focus()

func _update_safe_area() -> void:
	var inset := Vector4(20, 20, 20, 20)
	if OS.get_name() == "Android":
		var safe: Rect2i = DisplayServer.get_display_safe_area()
		var screen: Vector2i = DisplayServer.screen_get_size()
		var viewport_size: Vector2 = get_viewport_rect().size
		if screen.x > 0 and screen.y > 0 and safe.size.x > 0:
			var ratio: Vector2 = viewport_size / Vector2(screen)
			inset.x += safe.position.x * ratio.x
			inset.y += safe.position.y * ratio.y
			inset.z += maxf(0, screen.x - safe.end.x) * ratio.x
			inset.w += maxf(0, screen.y - safe.end.y) * ratio.y
	_margin.add_theme_constant_override("margin_left", int(inset.x))
	_margin.add_theme_constant_override("margin_top", int(inset.y))
	_margin.add_theme_constant_override("margin_right", int(inset.z))
	_margin.add_theme_constant_override("margin_bottom", int(inset.w))

func show_status(message: String) -> void:
	_status_label.text = message

func _save_demo_session() -> void:
	var session := ConfigFile.new()
	session.set_value("pvp_demo", "username", "admin")
	session.save("user://pvp_demo_session.cfg")

func _load_demo_session() -> void:
	var session := ConfigFile.new()
	if session.load("user://pvp_demo_session.cfg") != OK:
		return
	if String(session.get_value("pvp_demo", "username", "")) != "admin":
		return
	if _form != null and _profile != null:
		_form.hide()
		_profile.show()
		_status_label.text = "Sessão local restaurada."

func _remove_demo_session() -> void:
	DirAccess.remove_absolute("user://pvp_demo_session.cfg")

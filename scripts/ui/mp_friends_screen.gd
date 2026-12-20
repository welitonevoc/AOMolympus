class_name MPFriendsScreen
extends Control

## Tela original de Lista de Amigos ESO (extraido/data2/uimpfriendslist.xmb).

signal adicionar_amigo_solicitado(nome: String)
signal remover_amigo_solicitado(nome: String)
signal convidar_amigo_solicitado(nome: String)
signal mensagem_amigo_solicitada(nome: String)
signal fechar_solicitado()

var _lista: ItemList
var _nome_input: LineEdit
var _convidar_btn: Button
var _mensagem_btn: Button
var _status_label: Label
var _remove_dialog: ConfirmationDialog
var _pending_remove_name: String = ""
var _message_dialog: ConfirmationDialog
var _message_input: LineEdit
var _invite_dialog: ConfirmationDialog
var _page_label: Label
var _privacy_check: CheckBox

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_montar_ui()
	if OlympusProfileManager != null:
		for friend_name: String in OlympusProfileManager.multiplayer_friends:
			_add_friend_row(friend_name)

func _montar_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg_tex := load("res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png") as Texture2D
	if bg_tex != null:
		bg.texture = bg_tex
	add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.custom_minimum_size = Vector2(400.0, 340.0)
	root.offset_left = -200.0
	root.offset_top = -170.0
	root.offset_right = 200.0
	root.offset_bottom = 170.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var titulo := Label.new()
	titulo.text = "LISTA DE AMIGOS"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 18)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	var friends_tab := Button.new()
	friends_tab.text = "Friends List"
	friends_tab.disabled = true
	tabs.add_child(friends_tab)
	var pest_tab := Button.new()
	pest_tab.text = "Pest List"
	pest_tab.pressed.connect(func() -> void: _page_label.text = "Pest List ainda não está disponível nesta versão.")
	tabs.add_child(pest_tab)
	root.add_child(tabs)

	_lista = ItemList.new()
	_lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista.select_mode = ItemList.SELECT_SINGLE
	_lista.item_selected.connect(_on_friend_selected)
	root.add_child(_lista)
	_status_label = Label.new()
	_status_label.text = "Nenhum amigo selecionado."
	_status_label.add_theme_color_override("font_color", Color("#cbbf9f"))
	root.add_child(_status_label)
	_page_label = Label.new()
	_page_label.text = "Friends List"
	_page_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_page_label)

	_nome_input = LineEdit.new()
	_nome_input.placeholder_text = "Nome do jogador..."
	_nome_input.text_submitted.connect(func(_text: String) -> void: _on_adicionar())
	root.add_child(_nome_input)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 8)
	root.add_child(botoes)

	_add_btn(botoes, "ADICIONAR", _on_adicionar)
	_add_btn(botoes, "REMOVER", _on_remover)
	_convidar_btn = _add_btn(botoes, "CONVIDAR", _on_convidar)
	_mensagem_btn = _add_btn(botoes, "MENSAGEM", _on_mensagem)
	_add_btn(botoes, "FECHAR", func() -> void: fechar_solicitado.emit())
	_privacy_check = CheckBox.new()
	_privacy_check.text = "Privacidade"
	_privacy_check.button_pressed = true
	if OlympusProfileManager != null:
		_privacy_check.button_pressed = OlympusProfileManager.multiplayer_friends_private
	_privacy_check.toggled.connect(func(enabled: bool) -> void:
		if OlympusProfileManager != null:
			OlympusProfileManager.multiplayer_friends_private = enabled
			OlympusProfileManager.save_profile()
	)
	root.add_child(_privacy_check)
	_convidar_btn.disabled = true
	_mensagem_btn.disabled = true
	_remove_dialog = ConfirmationDialog.new()
	_remove_dialog.title = "REMOVER AMIGO"
	_remove_dialog.dialog_text = "Tem certeza de que deseja remover este amigo?"
	_remove_dialog.confirmed.connect(_confirm_remove_friend)
	add_child(_remove_dialog)
	_message_dialog = ConfirmationDialog.new()
	_message_dialog.title = "MENSAGEM AO AMIGO"
	_message_dialog.dialog_text = "Digite a mensagem:"
	_message_input = LineEdit.new()
	_message_input.custom_minimum_size.x = 280.0
	_message_input.placeholder_text = "Mensagem..."
	_message_dialog.add_child(_message_input)
	_message_dialog.confirmed.connect(_confirm_message)
	add_child(_message_dialog)
	_invite_dialog = ConfirmationDialog.new()
	_invite_dialog.title = "CONVIDAR AMIGO"
	_invite_dialog.confirmed.connect(_confirm_invite)
	add_child(_invite_dialog)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		fechar_solicitado.emit()

func _on_friend_selected(_index: int) -> void:
	_convidar_btn.disabled = false
	_mensagem_btn.disabled = false
	_status_label.text = "Amigo selecionado. Convites e mensagens serão ativados no PVP."

func _on_adicionar() -> void:
	var nome := _nome_input.text.strip_edges()
	if nome.is_empty():
		_status_label.text = "Digite o nome do jogador."
		return
	var own_name: String = String(OlympusProfileManager.player_name) if OlympusProfileManager != null else ""
	if not own_name.is_empty() and nome.to_lower() == own_name.to_lower():
		_status_label.text = "Você não pode adicionar a si mesmo."
		return
	for index in _lista.item_count:
		if _lista.get_item_text(index).to_lower() == nome.to_lower():
			_status_label.text = "%s já está na sua lista de amigos." % nome
			return
	_add_friend_row(nome)
	_nome_input.text = ""
	if OlympusProfileManager != null:
		OlympusProfileManager.add_multiplayer_friend(nome)
	adicionar_amigo_solicitado.emit(nome)
	_status_label.text = "%s foi adicionado à sua lista de amigos." % nome

func _add_friend_row(friend_name: String) -> void:
	var row_index: int = _lista.add_item(friend_name)
	var offline_icon := load("res://assets/textures/ui/aom_original/ui_eso_friends_unknown_16x16.png") as Texture2D
	if offline_icon != null:
		_lista.set_item_icon(row_index, offline_icon)
	_lista.set_item_tooltip(row_index, "Offline — serviço PVP ainda não conectado")

func _on_remover() -> void:
	var sel := _lista.get_selected_items()
	if sel.size() == 0:
		return
	var idx: int = int(sel[0])
	var nome := _lista.get_item_text(idx)
	_pending_remove_name = nome
	_remove_dialog.dialog_text = "Tem certeza de que deseja remover %s?" % nome
	_remove_dialog.popup_centered(Vector2i(360, 150))

func _confirm_remove_friend() -> void:
	if _pending_remove_name.is_empty():
		return
	var nome: String = _pending_remove_name
	_pending_remove_name = ""
	for index in _lista.item_count:
		if _lista.get_item_text(index) == nome:
			_lista.remove_item(index)
			break
	if OlympusProfileManager != null:
		OlympusProfileManager.remove_multiplayer_friend(nome)
	remover_amigo_solicitado.emit(nome)
	_convidar_btn.disabled = true
	_mensagem_btn.disabled = true
	_status_label.text = "%s foi removido da lista." % nome

func _selected_friend_name() -> String:
	var sel := _lista.get_selected_items()
	return _lista.get_item_text(int(sel[0])) if sel.size() > 0 else ""

func _on_convidar() -> void:
	var nome: String = _selected_friend_name()
	if not nome.is_empty():
		_invite_dialog.set_meta("friend_name", nome)
		_invite_dialog.dialog_text = "Convidar %s para a partida?" % nome
		_invite_dialog.popup_centered(Vector2i(380, 150))

func _confirm_invite() -> void:
	var nome: String = String(_invite_dialog.get_meta("friend_name", ""))
	if nome.is_empty():
		return
	convidar_amigo_solicitado.emit(nome)
	_status_label.text = "Convite para %s preparado. Serviço PVP ainda não conectado." % nome

func _on_mensagem() -> void:
	var nome: String = _selected_friend_name()
	if not nome.is_empty():
		_message_dialog.set_meta("friend_name", nome)
		_message_input.clear()
		_message_dialog.popup_centered(Vector2i(420, 180))

func _confirm_message() -> void:
	var nome: String = String(_message_dialog.get_meta("friend_name", ""))
	var message: String = _message_input.text.strip_edges()
	if nome.is_empty() or message.is_empty():
		_status_label.text = "Digite uma mensagem antes de confirmar."
		return
	mensagem_amigo_solicitada.emit(nome)
	_status_label.text = "Mensagem para %s preparada. Serviço PVP ainda não conectado." % nome

func _add_btn(parent: HBoxContainer, texto: String, acao: Callable) -> Button:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(116.0, 36.0)
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", Color8(18, 44, 66))
	btn.add_theme_constant_override("outline_size", 0)
	btn.focus_mode = Control.FOCUS_NONE
	var tex := load("res://assets/textures/ui/aom_original/ui_pregame_button.png") as Texture2D
	if tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(0.0, 0.0, tex.get_width() * 0.68, tex.get_height() * 0.5)
		var style := StyleBoxTexture.new()
		style.texture = atlas
		style.texture_margin_left = 10.0
		style.texture_margin_right = 10.0
		style.texture_margin_top = 4.0
		style.texture_margin_bottom = 4.0
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("focus", style)
	btn.pressed.connect(acao)
	parent.add_child(btn)
	return btn

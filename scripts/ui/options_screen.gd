class_name TitansOptionsScreen
extends "res://scripts/ui/aom_xmb_canvas.gd"

## Tela original de Opcoes de Age of Mythology (coordenadas exatas de extraido/data2/uioptions.xmb).

signal confirmado(config: Dictionary)
signal cancelado()

const SETTINGS_PATH: String = "user://aom_options.json"
const DEFAULTS: Dictionary = {
	"screen_size": "1024 x 768",
	"sound_on": true,
	"music_on": true,
	"sound_volume": 85.0,
	"music_volume": 70.0,
	"scroll_speed": 50.0,
	"brightness": 50.0,
	"hw_audio": false,
	"detail_high": true,
	"sound_quality_high": true,
	"low_units": false,
	"low_textures": false,
	"hotkeys": {"idle_villager": "TAB", "town_center": "H", "quick_save": "F8", "quick_load": "F9"},
}

var _res_opt: OptionButton
var _detail_group: ButtonGroup
var _sound_qual_group: ButtonGroup
var _hw_audio_cb: CheckBox
var _low_units_cb: CheckBox
var _low_tex_cb: CheckBox
var _sound_on_cb: CheckBox
var _music_on_cb: CheckBox
var _vol_slider: HSlider
var _music_slider: HSlider
var _scroll_slider: HSlider
var _bright_slider: HSlider
var _checks: Dictionary = {}
var _profile_opt: OptionButton
var _profiles: Dictionary = {"Padrão": {}}
var _hotkeys: Dictionary = DEFAULTS["hotkeys"].duplicate(true)
var _hotkey_dialog: AcceptDialog
var _active_profile_name: String = "Padrão"
var _hotkey_capture_action: String = ""
var _help_text_label: Label


func _ready() -> void:
	super._ready()
	_load_settings()


func _montar() -> void:
	# Moldura padrao e divisores dourados originais
	moldura_padrao("ui_background_opaque_1")
	rotulo("Options", r(52, 22, 355, 47), 22)
	imagem("ui_line_yellow", r(32, 52, 992, 54), true)
	imagem("ui_line_yellow_vertical", r(511, 74, 513, 690), true)
	imagem("ui_ornate_gold_swirl_64x128", r(447, 320, 510, 448))
	var swirl2 := imagem("ui_ornate_gold_swirl_64x128", r(514, 320, 578, 448))
	swirl2.flip_h = true

	# --- COLUNA ESQUERDA: Perfis, Graficos, Audio ---
	rotulo("Perfis:", r(36, 91, 167, 110), 18)
	_profile_opt = lista_rolagem(["Padrão"], r(178, 73, 425, 127), 0, 16)
	_profile_opt.item_selected.connect(_on_profile_selected)
	botao("Add", r(64, 136, 192, 168), _add_profile)
	botao("Delete", r(200, 136, 328, 168), _delete_profile)
	botao("Rename", r(339, 136, 467, 168), _rename_profile)

	rotulo("Opções Gráficas", r(164, 193, 364, 213), 18, COR_LABEL, HORIZONTAL_ALIGNMENT_CENTER)
	rotulo("Tamanho da Tela:", r(61, 238, 197, 258), 18)
	_res_opt = lista_rolagem(["640 x 480", "800 x 600", "1024 x 768", "1280 x 1024"], r(208, 220, 320, 274), 2, 15)

	rotulo("Detalhe Gráfico:", r(34, 297, 197, 317), 18)
	_detail_group = grupo_radio(["Alto", "Baixo"], Vector2(196, 281), 36.0, 0)

	rotulo("Qualidade Som:", r(34, 397, 197, 417), 18)
	_sound_qual_group = grupo_radio(["Alto", "Baixo"], Vector2(196, 380), 36.0, 0)

	_low_units_cb = caixa_check("Unidades Baixo Detalhe", r(227, 405, 465, 427), false, 14)
	_low_tex_cb = caixa_check("Texturas Baixo Detalhe", r(227, 443, 465, 465), false, 14)
	_hw_audio_cb = caixa_check("Aceleração de Som por Hardware", r(88, 494, 438, 516), false, 14)

	rotulo("Volume Som:", r(45, 551, 199, 571), 16)
	_sound_on_cb = caixa_check("", r(198, 550, 222, 572), true, 12)
	_vol_slider = barra_deslizante(r(229, 550, 500, 572), 85.0)

	rotulo("Música:", r(45, 589, 199, 609), 16)
	_music_on_cb = caixa_check("", r(198, 588, 222, 610), true, 12)
	_music_slider = barra_deslizante(r(229, 588, 500, 610), 70.0)

	rotulo("Rolagem:", r(46, 633, 199, 653), 16)
	_scroll_slider = barra_deslizante(r(229, 632, 500, 654), 50.0)

	rotulo("Brilho:", r(46, 668, 199, 688), 16)
	_bright_slider = barra_deslizante(r(229, 667, 500, 689), 50.0)

	# --- COLUNA DIREITA: Checkboxes e Dropdowns ---
	var itens_check: Array[Array] = [
		["Cores Amigo / Inimigo", 64, false],
		["Guarnição com 1 Clique", 94, false],
		["Bandeira Unidades Ociosas", 124, true],
		["Mensagens de Construção", 154, true],
		["Ajuda Detalhada", 184, true],
		["Mostrar Pegadas", 214, true],
		["Permitir Rotação Câmera", 244, true],
		["Mensagens de Áudio", 274, true],
		["Jogar em Janela", 304, false],
		["Ativar IME", 334, false],
		["Filtro de Idioma", 364, false],
		["Gravar Jogo", 394, false],
		["Seleção Militar Fácil", 424, false],
	]
	for item in itens_check:
		var y: float = float(item[1])
		_checks[String(item[0])] = caixa_check(String(item[0]), r(616, y, 966, y + 22), bool(item[2]), 14)

	botao("Edit Hotkeys", r(616, 568, 776, 600), _open_hotkey_dialog, "ui_button_long_160x32", 0.625, 14)

	# Caixa de ajuda inferior direita
	imagem("ui_background_opaque_2", r(662, 605, 985, 741), true)
	rotulo("Help", r(678, 615, 950, 638), 16)
	_help_text_label = rotulo("Select an option to change its value.\n\nPress OK to save changes or Cancel to discard them.", r(678, 641, 965, 727), 12, Color8(230, 220, 185))
	_help_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for control in [_profile_opt, _res_opt, _low_units_cb, _low_tex_cb, _hw_audio_cb, _sound_on_cb, _vol_slider, _music_on_cb, _music_slider, _scroll_slider, _bright_slider]:
		control.focus_entered.connect(func() -> void: _show_control_help(control))
		control.mouse_entered.connect(func() -> void: _show_control_help(control))

	# --- BOTOES INFERIORES ---
	botao("Reset", r(45, 709, 173, 741), _on_reset, "ui_button_long_128x32", 1.0, 14)
	botao("Reset to Default", r(180, 709, 350, 741), _on_reset_to_default, "ui_button_long_160x32", 0.75, 13)
	botao("OK", r(380, 709, 508, 741), _on_ok)
	botao("Cancel", r(516, 709, 644, 741), func() -> void: cancelado.emit())


func _on_ok() -> void:
	var config: Dictionary = {
		"screen_size": _res_opt.get_item_text(_res_opt.selected),
		"sound_on": _sound_on_cb.button_pressed,
		"music_on": _music_on_cb.button_pressed,
		"sound_volume": _vol_slider.value,
		"music_volume": _music_slider.value,
		"scroll_speed": _scroll_slider.value,
		"brightness": _bright_slider.value,
		"hw_audio": _hw_audio_cb.button_pressed,
		"detail_high": _detail_group.get_pressed_button() != null,
		"sound_quality_high": _sound_qual_group.get_pressed_button() != null,
		"low_units": _low_units_cb.button_pressed,
		"low_textures": _low_tex_cb.button_pressed,
		"checks": _read_checks(),
		"hotkeys": _hotkeys.duplicate(true),
	}
	if _profile_opt != null and _profile_opt.item_count > 0:
		_active_profile_name = _profile_opt.get_item_text(_profile_opt.selected)
		_profiles[_active_profile_name] = config.duplicate(true)
	var root_config := {"active_profile": _active_profile_name, "profiles": _profiles.duplicate(true)}
	_save_settings(root_config)
	confirmado.emit(config)


func _on_reset() -> void:
	_res_opt.selected = 2
	_vol_slider.value = 85.0
	_music_slider.value = 70.0
	_scroll_slider.value = 50.0
	_bright_slider.value = 50.0
	_sound_on_cb.button_pressed = true
	_music_on_cb.button_pressed = true
	_hw_audio_cb.button_pressed = false
	_low_units_cb.button_pressed = false
	_low_tex_cb.button_pressed = false
	for check in _checks.values():
		(check as CheckBox).button_pressed = false
	_set_first_radio(_detail_group)
	_set_first_radio(_sound_qual_group)
	for check in _checks.values():
		(check as CheckBox).button_pressed = false
	_hotkeys = DEFAULTS["hotkeys"].duplicate(true)


func _on_reset_to_default() -> void:
	_profiles = {"Padrão": {}}
	_on_reset()
	_active_profile_name = "Padrão"
	_refresh_profiles()
	_profiles["Padrão"] = _current_config()
	_save_settings({"active_profile": "Padrão", "profiles": _profiles.duplicate(true)})


func _read_checks() -> Dictionary:
	var result: Dictionary = {}
	for key in _checks:
		result[String(key)] = (_checks[key] as CheckBox).button_pressed
	return result


func _set_first_radio(group: ButtonGroup) -> void:
	var buttons: Array[BaseButton] = group.get_buttons()
	for index in buttons.size():
		buttons[index].button_pressed = index == 0


func _load_settings() -> void:
	var root_config: Dictionary = {"active_profile": "Padrão", "profiles": {"Padrão": DEFAULTS.duplicate(true)}}
	if FileAccess.file_exists(SETTINGS_PATH):
		var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				if parsed.has("profiles"):
					root_config.merge(parsed, true)
				else:
					root_config["profiles"]["Padrão"] = parsed
	_profiles = root_config.get("profiles", {"Padrão": DEFAULTS.duplicate(true)}).duplicate(true)
	_active_profile_name = String(root_config.get("active_profile", "Padrão"))
	if not _profiles.has(_active_profile_name):
		_active_profile_name = "Padrão"
	_refresh_profiles()
	var selected_config: Dictionary = DEFAULTS.duplicate(true)
	selected_config.merge(_profiles.get(_active_profile_name, {}), true)
	_apply_config(selected_config)
	_hotkeys = selected_config.get("hotkeys", DEFAULTS["hotkeys"]).duplicate(true)


func _save_settings(config: Dictionary) -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(config))


func _apply_config(config: Dictionary) -> void:
	var screen_size: String = String(config.get("screen_size", DEFAULTS["screen_size"]))
	for index in _res_opt.item_count:
		if _res_opt.get_item_text(index) == screen_size:
			_res_opt.selected = index
	_vol_slider.value = float(config.get("sound_volume", DEFAULTS["sound_volume"]))
	_music_slider.value = float(config.get("music_volume", DEFAULTS["music_volume"]))
	_scroll_slider.value = float(config.get("scroll_speed", DEFAULTS["scroll_speed"]))
	_bright_slider.value = float(config.get("brightness", DEFAULTS["brightness"]))
	_sound_on_cb.button_pressed = bool(config.get("sound_on", DEFAULTS["sound_on"]))
	_music_on_cb.button_pressed = bool(config.get("music_on", DEFAULTS["music_on"]))
	_hw_audio_cb.button_pressed = bool(config.get("hw_audio", DEFAULTS["hw_audio"]))
	_low_units_cb.button_pressed = bool(config.get("low_units", DEFAULTS["low_units"]))
	_low_tex_cb.button_pressed = bool(config.get("low_textures", DEFAULTS["low_textures"]))
	_set_radio_value(_detail_group, bool(config.get("detail_high", true)))
	_set_radio_value(_sound_qual_group, bool(config.get("sound_quality_high", true)))
	_apply_check_states(config.get("checks", {}))


func _set_radio_value(group: ButtonGroup, high: bool) -> void:
	var buttons: Array[BaseButton] = group.get_buttons()
	for index in buttons.size():
		buttons[index].button_pressed = index == (0 if high else 1)


func _open_hotkey_dialog() -> void:
	if _hotkey_dialog != null:
		_hotkey_dialog.popup_centered()
		return
	_hotkey_dialog = ConfirmationDialog.new()
	_hotkey_dialog.title = "Editar Atalhos"
	_hotkey_dialog.min_size = Vector2(360, 260)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_hotkey_dialog.add_child(box)
	var labels: Dictionary = {
		"idle_villager": "Aldeão ocioso",
		"town_center": "Centro Urbano",
		"quick_save": "Salvar rapidamente",
		"quick_load": "Carregar rapidamente",
	}
	for action in labels:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = labels[action]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var capture_button := Button.new()
		capture_button.text = String(_hotkeys.get(action, "TAB"))
		capture_button.pressed.connect(func() -> void:
			_hotkey_capture_action = String(action)
			capture_button.text = "Pressione uma tecla…"
		)
		set_meta("hotkey_button_%s" % String(action), capture_button)
		row.add_child(capture_button)
		box.add_child(row)
	_hotkey_dialog.confirmed.connect(func() -> void:
		_save_active_profile()
		_hotkey_dialog.queue_free()
		_hotkey_dialog = null
		)
	_hotkey_dialog.canceled.connect(func() -> void:
		_hotkey_dialog.queue_free()
		_hotkey_dialog = null
	)
	add_child(_hotkey_dialog)
	_hotkey_dialog.popup_centered()


func _input(event: InputEvent) -> void:
	if _hotkey_capture_action.is_empty() or not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo or key_event.keycode == KEY_ESCAPE:
		return
	var key_name: String = OS.get_keycode_string(key_event.keycode)
	for action in _hotkeys:
		if String(action) != _hotkey_capture_action and String(_hotkeys[action]) == key_name:
			GameState.notify("Essa tecla já está atribuída a outro comando.", true)
			return
	_hotkeys[_hotkey_capture_action] = key_name
	var capture_button: Button = get_meta("hotkey_button_%s" % _hotkey_capture_action, null) as Button
	if capture_button != null:
		capture_button.text = key_name
	_hotkey_capture_action = ""


func _save_active_profile() -> void:
	if _active_profile_name.is_empty():
		return
	_profiles[_active_profile_name] = _current_config()
	_save_settings({"active_profile": _active_profile_name, "profiles": _profiles.duplicate(true)})


func _refresh_profiles() -> void:
	if _profile_opt == null:
		return
	_profile_opt.clear()
	var names: Array[String] = []
	for profile_name in _profiles:
		names.append(String(profile_name))
	if names.is_empty():
		names.append("Padrão")
	for profile_name in names:
		_profile_opt.add_item(profile_name)
	var selected_index: int = 0
	for index in _profile_opt.item_count:
		if _profile_opt.get_item_text(index) == _active_profile_name:
			selected_index = index
	_profile_opt.select(selected_index)


func _profile_dialog(title_text: String, default_text: String, callback: Callable) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = title_text
	var field := LineEdit.new()
	field.text = default_text
	field.placeholder_text = "Nome do perfil"
	dialog.add_child(field)
	dialog.confirmed.connect(func() -> void:
		var name: String = field.text.strip_edges()
		if not name.is_empty():
			callback.call(name)
		dialog.queue_free()
	)
	dialog.canceled.connect(func() -> void: dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered()


func _add_profile() -> void:
	_profile_dialog("Adicionar perfil", "Novo perfil", func(name: String) -> void:
		if not _profiles.has(name):
			_profiles[_active_profile_name] = _current_config()
			_profiles[name] = _current_config()
			_active_profile_name = name
			_refresh_profiles()
			_save_active_profile()
	)


func _rename_profile() -> void:
	if _profile_opt == null or _profile_opt.item_count == 0:
		return
	var old_name: String = _profile_opt.get_item_text(_profile_opt.selected)
	_profile_dialog("Renomear perfil", old_name, func(name: String) -> void:
		if name != old_name and not _profiles.has(name):
			_profiles[name] = _profiles[old_name]
			_profiles.erase(old_name)
			_active_profile_name = name
			_refresh_profiles()
			_save_active_profile()
	)


func _delete_profile() -> void:
	if _profile_opt == null or _profile_opt.item_count <= 1:
		return
	var name: String = _profile_opt.get_item_text(_profile_opt.selected)
	_profiles.erase(name)
	if name == _active_profile_name:
		_active_profile_name = String(_profiles.keys()[0])
	_refresh_profiles()
	_on_profile_selected(_profile_opt.selected)
	_save_active_profile()


func _on_profile_selected(index: int) -> void:
	if _profile_opt == null or index < 0 or index >= _profile_opt.item_count:
		return
	var name: String = _profile_opt.get_item_text(index)
	if not _active_profile_name.is_empty():
		_profiles[_active_profile_name] = _current_config()
	_active_profile_name = name
	var config: Variant = _profiles.get(name, {})
	var resolved: Dictionary = DEFAULTS.duplicate(true)
	if config is Dictionary:
		resolved.merge(config, true)
	_apply_config(resolved)
	_hotkeys = resolved.get("hotkeys", DEFAULTS["hotkeys"]).duplicate(true)
	_apply_check_states(resolved.get("checks", {}))
	_save_settings({"active_profile": _active_profile_name, "profiles": _profiles.duplicate(true)})


func _current_config() -> Dictionary:
	return {
		"screen_size": _res_opt.get_item_text(_res_opt.selected),
		"sound_on": _sound_on_cb.button_pressed,
		"music_on": _music_on_cb.button_pressed,
		"sound_volume": _vol_slider.value,
		"music_volume": _music_slider.value,
		"scroll_speed": _scroll_slider.value,
		"brightness": _bright_slider.value,
		"hw_audio": _hw_audio_cb.button_pressed,
		"detail_high": _detail_group.get_pressed_button() == _detail_group.get_buttons()[0],
		"sound_quality_high": _sound_qual_group.get_pressed_button() == _sound_qual_group.get_buttons()[0],
		"low_units": _low_units_cb.button_pressed,
		"low_textures": _low_tex_cb.button_pressed,
		"checks": _read_checks(),
		"hotkeys": _hotkeys.duplicate(true),
	}


func _apply_check_states(states: Variant) -> void:
	if not states is Dictionary:
		return
	for key in _checks:
		(_checks[key] as CheckBox).button_pressed = bool(states.get(String(key), false))
		(_checks[key] as CheckBox).mouse_entered.connect(func() -> void: _show_control_help(_checks[key]))
		(_checks[key] as CheckBox).focus_entered.connect(func() -> void: _show_control_help(_checks[key]))


func _show_control_help(control: Control) -> void:
	if _help_text_label == null or control == null:
		return
	var help: Dictionary = {
		"OptionButton": "Choose a display mode or player profile.",
		"CheckBox": "Toggle this option. The setting is saved with the active profile.",
		"HSlider": "Drag to adjust the value. The setting is saved with the active profile.",
	}
	_help_text_label.text = String(help.get(control.get_class(), "Select this option to change its value."))

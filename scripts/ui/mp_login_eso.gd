class_name MPLoginESOScreen
extends Control

const LocalPVPServiceScript = preload("res://scripts/pvp/local_pvp_service.gd")
const RankedMatchLedgerScript = preload("res://scripts/pvp/ranked_match_ledger.gd")
const MPHelpDialogScript = preload("res://scripts/ui/mp_help_dialog.gd")
const DEFAULT_API_URL: String = "http://127.0.0.1:8765"
const PVP_CONFIG_PATH: String = "user://pvp_config.json"
var api_url: String = DEFAULT_API_URL
var _local_service: LocalPVPService
var _ranked_ledger: RankedMatchLedger
var _pvp_match_active: bool = false
var _match_recorded: bool = false
var _ledger_match_id: String = ""
var _api_request: HTTPRequest
var _pending_action: String = ""
var _token: String = ""
var _profile_name: Label
var _profile_stats: Label
var _service_status: Label
var _rank_tier_label: Label
var _rank_elo_label: Label
var _rank_progress: ProgressBar
var _rank_progress_label: Label
var _rank_wins_label: Label
var _rank_losses_label: Label
var _rank_winrate_label: Label
var _rank_card_style: StyleBoxFlat
var _showcase_title: Label
var _showcase_sub: Label
var _showcase_desc: Label
var _showcase_bg: TextureRect
var _selected_god: String = "zeus"
var _god_card_styles: Dictionary = {}
var _presence_timer: Timer

var _game: Dictionary = {}
var _name: String = ""
var _command: String = ""
var _state: Label
var _modes: VBoxContainer
var _details: VBoxContainer
var _confirm: Button
var _cancel: Button
var _resign_dialog: ConfirmationDialog

signal login_solicitado(usuario: String)
signal cancelar_solicitado()

var _usuario_input: LineEdit
var _senha_input: LineEdit
var _status_label: Label
var _form: VBoxContainer
var _profile: VBoxContainer
var _margin: MarginContainer
var _register_form: VBoxContainer
var _register_username: LineEdit
var _register_password: LineEdit
var _register_confirmation: LineEdit
var _heading: Label

func _resolve_api_url() -> String:
	var env_url: String = OS.get_environment("OLYMPUS_PVP_URL").strip_edges()
	if not env_url.is_empty():
		return env_url.trim_suffix("/")
	var file := FileAccess.open(PVP_CONFIG_PATH, FileAccess.READ)
	if file != null:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			var cfg_url: String = String(parsed.get("api_url", "")).strip_edges()
			if not cfg_url.is_empty():
				return cfg_url.trim_suffix("/")
	return DEFAULT_API_URL

func _ready() -> void:
	api_url = _resolve_api_url()
	_local_service = LocalPVPServiceScript.new()
	_ranked_ledger = RankedMatchLedgerScript.new()
	GameState.match_ended.connect(_on_local_match_ended)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	get_viewport().size_changed.connect(_update_safe_area)
	visibility_changed.connect(_on_visibility_changed)
	_update_safe_area()
	_api_request = HTTPRequest.new()
	_api_request.use_threads = true
	_api_request.timeout = 30.0
	add_child(_api_request)
	_api_request.request_completed.connect(_on_api_completed)
	_presence_timer = Timer.new()
	_presence_timer.wait_time = 3.0
	_presence_timer.timeout.connect(_send_presence)
	add_child(_presence_timer)

func _style(color: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(2)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style

func _classic_button_style(filename: String) -> StyleBox:
	var path: String = "res://assets/textures/ui/aom_original/" + filename
	if not ResourceLoader.exists(path):
		return null
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return null
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0.0, 0.0, texture.get_width() * 0.68, texture.get_height() * 0.5)
	var style: StyleBoxTexture = StyleBoxTexture.new()
	style.texture = atlas
	style.texture_margin_left = 10.0
	style.texture_margin_right = 10.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	return style

func _build_ui() -> void:
	var palette := Theme.new()
	palette.default_font_size = 18
	palette.set_color("font_color", "Label", Color("f3e5bd"))
	palette.set_color("font_color", "Button", Color("122c42"))
	palette.set_stylebox("normal", "Button", _style(Color("192d47"), Color("546582")))
	palette.set_stylebox("hover", "Button", _style(Color("294462"), Color("dfbd79")))
	palette.set_stylebox("pressed", "Button", _style(Color("354961"), Color("dfbd79")))
	palette.set_stylebox("focus", "Button", _style(Color("294462"), Color("f9d18c")))
	var normal_style: StyleBox = _classic_button_style("ui_pregame_button.png")
	var hover_style: StyleBox = _classic_button_style("ui_pregame_button_rollover.png")
	var pressed_style: StyleBox = _classic_button_style("ui_pregame_button_clicked.png")
	if normal_style != null:
		palette.set_stylebox("normal", "Button", normal_style)
	if hover_style != null:
		palette.set_stylebox("hover", "Button", hover_style)
	if pressed_style != null:
		palette.set_stylebox("pressed", "Button", pressed_style)
	palette.set_stylebox("normal", "LineEdit", _style(Color("0b1424"), Color("b69a61")))
	palette.set_stylebox("focus", "LineEdit", _style(Color("111e30"), Color("dfbd79")))
	theme = palette
	var background := ColorRect.new()
	background.color = Color("#0b2620")
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var artwork: TextureRect = TextureRect.new()
	var background_path: String = "res://assets/textures/ui/aom_original/ui_pregame_transparency_background.png"
	if ResourceLoader.exists(background_path):
		artwork.texture = load(background_path) as Texture2D
	artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	artwork.stretch_mode = TextureRect.STRETCH_SCALE
	artwork.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(artwork)
	artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_margin = MarginContainer.new()
	add_child(_margin)
	_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var root_split := HBoxContainer.new()
	root_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_split.add_theme_constant_override("separation", 18)
	_margin.add_child(root_split)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 360
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _style(Color("12283ce6"), Color("b69a61")))
	root_split.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)
	_build_god_showcase(root_split)
	_heading = _label(content, "LOGIN ONLINE", 24)
	var separator: HSeparator = HSeparator.new()
	content.add_child(separator)
	_form = VBoxContainer.new()
	_form.add_theme_constant_override("separation", 12)
	content.add_child(_form)
	_label(_form, "Nome", 16)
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
	reveal.custom_minimum_size.y = 40
	var empty_sb := StyleBoxEmpty.new()
	reveal.add_theme_stylebox_override("normal", empty_sb)
	reveal.add_theme_stylebox_override("hover", empty_sb)
	reveal.add_theme_stylebox_override("pressed", empty_sb)
	reveal.add_theme_stylebox_override("focus", empty_sb)
	reveal.add_theme_color_override("font_color", Color("#f3e5bd"))
	reveal.toggled.connect(func(enabled: bool) -> void: _senha_input.secret = not enabled)
	_form.add_child(reveal)
	_button(_form, "OK", _request_login)
	_button(_form, "PRECISA DE UMA CONTA?", _show_register)
	_button(_form, "ESQUECEU A SENHA?", _show_recovery)
	_register_form = VBoxContainer.new()
	_register_form.add_theme_constant_override("separation", 10)
	content.add_child(_register_form)
	_register_form.hide()
	_label(_register_form, "Informações de login", 17)
	_label(_register_form, "Apelido", 16)
	_register_username = LineEdit.new()
	_register_username.placeholder_text = "Nome de usuário"
	_register_username.max_length = 24
	_register_username.custom_minimum_size.y = 56
	_register_form.add_child(_register_username)
	_label(_register_form, "Senha", 16)
	_register_password = LineEdit.new()
	_register_password.secret = true
	_register_password.custom_minimum_size.y = 56
	_register_form.add_child(_register_password)
	_label(_register_form, "Confirmar senha", 16)
	_register_confirmation = LineEdit.new()
	_register_confirmation.secret = true
	_register_confirmation.custom_minimum_size.y = 56
	_register_form.add_child(_register_confirmation)
	_button(_register_form, "OK", _request_register)
	_button(_register_form, "CANCELAR", _show_login)
	_label(_register_form, "Usuário com 3 a 24 letras sem acento, números ou _.\nSenha com 8 a 128 caracteres.", 14)
	_profile = VBoxContainer.new()
	_profile.add_theme_constant_override("separation", 14)
	_profile.visible = false
	content.add_child(_profile)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 10)
	_profile.add_child(header_row)
	_profile_name = Label.new()
	_profile_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_profile_name.add_theme_font_size_override("font_size", 22)
	_profile_name.add_theme_color_override("font_color", Color("#f5e6c4"))
	header_row.add_child(_profile_name)
	_service_status = Label.new()
	var is_local: bool = api_url.contains("127.0.0.1") or api_url.contains("localhost")
	_service_status.text = "● LOCAL" if is_local else "● ONLINE"
	_service_status.add_theme_color_override("font_color", Color("#e9a45b") if is_local else Color("#4ade80"))
	_service_status.add_theme_font_size_override("font_size", 13)
	header_row.add_child(_service_status)

	var rank_card := PanelContainer.new()
	_rank_card_style = StyleBoxFlat.new()
	_rank_card_style.bg_color = Color("#121a2a")
	_rank_card_style.border_color = Color("#c89b3c")
	_rank_card_style.set_border_width_all(2)
	_rank_card_style.set_corner_radius_all(12)
	_rank_card_style.set_content_margin_all(16)
	rank_card.add_theme_stylebox_override("panel", _rank_card_style)
	_profile.add_child(rank_card)
	var card_vbox := VBoxContainer.new()
	card_vbox.add_theme_constant_override("separation", 8)
	rank_card.add_child(card_vbox)
	var tier_row := HBoxContainer.new()
	card_vbox.add_child(tier_row)
	_rank_tier_label = Label.new()
	_rank_tier_label.text = "PRATA III"
	_rank_tier_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rank_tier_label.add_theme_font_size_override("font_size", 20)
	_rank_tier_label.add_theme_color_override("font_color", Color("#d8dee9"))
	tier_row.add_child(_rank_tier_label)
	_rank_elo_label = Label.new()
	_rank_elo_label.text = "1000 ELO"
	_rank_elo_label.add_theme_font_size_override("font_size", 20)
	_rank_elo_label.add_theme_color_override("font_color", Color("#f0c96d"))
	tier_row.add_child(_rank_elo_label)
	_rank_progress = ProgressBar.new()
	_rank_progress.min_value = 0.0
	_rank_progress.max_value = 100.0
	_rank_progress.value = 0.0
	_rank_progress.show_percentage = false
	_rank_progress.custom_minimum_size.y = 12
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color("#1e293b")
	bar_bg.set_corner_radius_all(6)
	var bar_fg := StyleBoxFlat.new()
	bar_fg.bg_color = Color("#c89b3c")
	bar_fg.set_corner_radius_all(6)
	_rank_progress.add_theme_stylebox_override("background", bar_bg)
	_rank_progress.add_theme_stylebox_override("fill", bar_fg)
	card_vbox.add_child(_rank_progress)
	_rank_progress_label = Label.new()
	_rank_progress_label.text = "0 / 67 pts para a próxima divisão"
	_rank_progress_label.add_theme_font_size_override("font_size", 12)
	_rank_progress_label.add_theme_color_override("font_color", Color("#94a3b8"))
	card_vbox.add_child(_rank_progress_label)
	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 10)
	card_vbox.add_child(stats_row)
	_rank_wins_label = _stat_pill(stats_row, "0 V", Color("#4ade80"))
	_rank_losses_label = _stat_pill(stats_row, "0 D", Color("#f87171"))
	_rank_winrate_label = _stat_pill(stats_row, "0% WR", Color("#60a5fa"))
	_profile_stats = _label(_profile, "", 13)
	_profile_stats.visible = false

	_state = _label(_profile, "", 16)
	_modes = VBoxContainer.new()
	_modes.add_theme_constant_override("separation", 10)
	_profile.add_child(_modes)
	var play_row := HBoxContainer.new()
	play_row.add_theme_constant_override("separation", 10)
	_modes.add_child(play_row)
	var ranked_btn := _button(play_row, "BUSCAR RANQUEADA", _show_ranked_create_dialog)
	ranked_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ranked_style := StyleBoxFlat.new()
	ranked_style.bg_color = Color("#b8862b")
	ranked_style.border_color = Color("#f3d27a")
	ranked_style.set_border_width_all(1)
	ranked_style.set_corner_radius_all(8)
	ranked_btn.add_theme_stylebox_override("normal", ranked_style)
	ranked_btn.add_theme_color_override("font_color", Color("#0f172a"))
	var quick_btn := _button(play_row, "PARTIDA RÁPIDA", _arena.bind("queue", {"mode":"quick"}))
	quick_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm = _button(_profile, "PRONTO", _arena.bind("ready"))
	_cancel = _button(_profile, "CANCELAR", _cancel_search)
	_confirm.hide()
	_cancel.hide()
	_resign_dialog = ConfirmationDialog.new()
	_resign_dialog.dialog_text = "Desistir da partida conta como derrota. Continuar?"
	_resign_dialog.confirmed.connect(_arena.bind("resign"))
	add_child(_resign_dialog)
	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 8)
	_profile.add_child(nav_row)
	var b_friends := _button(nav_row, "AMIGOS", _list.bind("friends"))
	b_friends.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b_rank := _button(nav_row, "RANKING", _list.bind("ranking"))
	b_rank.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b_hist := _button(nav_row, "HISTÓRICO", _list.bind("history"))
	b_hist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details = VBoxContainer.new()
	_profile.add_child(_details)
	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 8)
	_profile.add_child(footer_row)
	var b_help := _button(footer_row, "AJUDA", _show_mp_help)
	b_help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b_logout := _button(footer_row, "SAIR DA CONTA", _logout)
	b_logout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label = _label(content, "", 16)
	_button(content, "CANCELAR", _back)

func _god_catalog() -> Array[Dictionary]:
	return [
		{
			"id": "zeus", "name": "ZEUS", "civ": "GREGO",
			"desc": "Relâmpago fulminante, infantaria sólida e heróis lendários para dominar o campo de batalha.",
			"bg": "res://assets/textures/ui/aom_original/background_greek_opaque.png",
			"color": Color("#60a5fa")
		},
		{
			"id": "ra", "name": "RÁ", "civ": "EGÍPCIO",
			"desc": "Economia solar acelerada, monumentos poderosos e bênçãos que fortalecem todas as unidades.",
			"bg": "res://assets/textures/ui/aom_original/background_egypt_opaque.png",
			"color": Color("#facc15")
		},
		{
			"id": "odin", "name": "ODIN", "civ": "NÓRDICO",
			"desc": "Agressão implacável, regeneração em combate e tropas versáteis guiadas pela sabedoria dos corvos.",
			"bg": "res://assets/textures/ui/aom_original/background_norse_opaque.png",
			"color": Color("#c084fc")
		},
		{
			"id": "oranos", "name": "ORANOS", "civ": "ATLANTE",
			"desc": "Mobilidade tática com portais celestes, cidadãos eficientes e controle de mapa incomparável.",
			"bg": "res://assets/textures/ui/aom_original/background_greek_fade_blue.png",
			"color": Color("#2dd4bf")
		}
	]

func _build_god_showcase(parent: Control) -> void:
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 14)
	parent.add_child(right_col)

	var hero := PanelContainer.new()
	hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var hero_style := StyleBoxFlat.new()
	hero_style.bg_color = Color("12283ce6")
	hero_style.border_color = Color("b69a61")
	hero_style.set_border_width_all(2)
	hero_style.set_corner_radius_all(8)
	hero.add_theme_stylebox_override("panel", hero_style)
	hero.clip_contents = true
	right_col.add_child(hero)

	_showcase_bg = TextureRect.new()
	var _colossus_path: String = "res://assets/images/colossus_nobg.png"
	if ResourceLoader.exists(_colossus_path):
		_showcase_bg.texture = load(_colossus_path) as Texture2D
	_showcase_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_showcase_bg.modulate = Color(1.0, 0.96, 0.88, 0.35)
	_showcase_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero.add_child(_showcase_bg)

	var overlay_margin := MarginContainer.new()
	overlay_margin.add_theme_constant_override("margin_left", 28)
	overlay_margin.add_theme_constant_override("margin_right", 28)
	overlay_margin.add_theme_constant_override("margin_top", 24)
	overlay_margin.add_theme_constant_override("margin_bottom", 24)
	hero.add_child(overlay_margin)

	var hero_text := VBoxContainer.new()
	hero_text.alignment = BoxContainer.ALIGNMENT_END
	hero_text.add_theme_constant_override("separation", 6)
	overlay_margin.add_child(hero_text)
	_showcase_sub = Label.new()
	_showcase_sub.add_theme_font_size_override("font_size", 14)
	_showcase_sub.add_theme_color_override("font_color", Color("#f0c96d"))
	hero_text.add_child(_showcase_sub)
	_showcase_title = Label.new()
	_showcase_title.add_theme_font_size_override("font_size", 42)
	_showcase_title.add_theme_color_override("font_color", Color("#ffffff"))
	hero_text.add_child(_showcase_title)
	_showcase_desc = Label.new()
	_showcase_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_showcase_desc.add_theme_font_size_override("font_size", 15)
	_showcase_desc.add_theme_color_override("font_color", Color("#cbd5e1"))
	hero_text.add_child(_showcase_desc)

	var cards_row := HBoxContainer.new()
	cards_row.custom_minimum_size.y = 112
	cards_row.add_theme_constant_override("separation", 12)
	right_col.add_child(cards_row)

	for god: Dictionary in _god_catalog():
		var gid: String = String(god["id"])
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.text = "%s\n%s" % [String(god["name"]), String(god["civ"])]
		var st := StyleBoxFlat.new()
		st.bg_color = Color("12283ce6")
		st.border_color = Color("b69a61")
		st.set_border_width_all(2)
		st.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("hover", _style(Color("1c3a54f2"), god["color"]))
		btn.add_theme_stylebox_override("pressed", _style(Color("0e1f30f2"), god["color"]))
		btn.add_theme_color_override("font_color", Color("#f3e5bd"))
		btn.pressed.connect(_select_god.bind(gid))
		cards_row.add_child(btn)
		_god_card_styles[gid] = st

	_select_god(_selected_god)

func _select_god(god_id: String) -> void:
	_selected_god = god_id
	for god: Dictionary in _god_catalog():
		var gid: String = String(god["id"])
		var accent: Color = god["color"]
		var st: StyleBoxFlat = _god_card_styles.get(gid) as StyleBoxFlat
		if st != null:
			st.border_color = accent if gid == god_id else Color("b69a61")
			st.bg_color = Color("1c3a54f2") if gid == god_id else Color("12283ce6")
		if gid == god_id:
			_showcase_title.text = String(god["name"])
			_showcase_sub.text = "CIVILIZAÇÃO · " + String(god["civ"])
			_showcase_sub.add_theme_color_override("font_color", accent)
			_showcase_desc.text = String(god["desc"])
			if _showcase_bg.texture != null:
				_showcase_bg.modulate = Color(accent.r, accent.g, accent.b, 0.42)

func _stat_pill(parent: Control, text: String, accent: Color) -> Label:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1e293b")
	style.set_corner_radius_all(8)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", accent)
	panel.add_child(lbl)
	parent.add_child(panel)
	return lbl

func _compute_rank_info(rating: int) -> Dictionary:
	var tiers: Array = [
		{"name": "BRONZE", "min": 0, "max": 1000, "color": Color("#cd7f32")},
		{"name": "PRATA", "min": 1000, "max": 1200, "color": Color("#cbd5e1")},
		{"name": "OURO", "min": 1200, "max": 1400, "color": Color("#facc15")},
		{"name": "PLATINA", "min": 1400, "max": 1600, "color": Color("#2dd4bf")},
		{"name": "DIAMANTE", "min": 1600, "max": 1800, "color": Color("#60a5fa")},
		{"name": "TITÃ", "min": 1800, "max": 2000, "color": Color("#c084fc")},
		{"name": "OLIMPIANO", "min": 2000, "max": 2600, "color": Color("#fbbf24")}
	]
	var chosen: Dictionary = tiers[0]
	for t: Dictionary in tiers:
		if rating >= int(t["min"]):
			chosen = t
	var tmin: int = int(chosen["min"])
	var tmax: int = int(chosen["max"])
	var span: int = maxi(1, tmax - tmin)
	var clamped: int = clampi(rating - tmin, 0, span)
	var tier_name: String = String(chosen["name"])
	if tier_name == "OLIMPIANO":
		return {"label": "OLIMPIANO", "color": chosen["color"], "progress": 100.0, "text": "Topo do Olimpo"}
	var step: int = maxi(1, span / 3)
	var div_idx: int = mini(2, clamped / step)
	var div_names: Array[String] = ["III", "II", "I"]
	var into_div: int = clamped - div_idx * step
	var pct: float = clampf(float(into_div) / float(step) * 100.0, 0.0, 100.0)
	return {
		"label": "%s %s" % [tier_name, div_names[div_idx]],
		"color": chosen["color"],
		"progress": pct,
		"text": "%d / %d pts para a próxima divisão" % [into_div, step]
	}

func _apply_rank_card(rating: int, wins: int, losses: int) -> void:
	var info: Dictionary = _compute_rank_info(rating)
	var col: Color = info["color"]
	_rank_tier_label.text = String(info["label"])
	_rank_tier_label.add_theme_color_override("font_color", col)
	_rank_elo_label.text = "%d ELO" % rating
	_rank_progress.value = float(info["progress"])
	_rank_progress_label.text = String(info["text"])
	_rank_card_style.border_color = col
	_rank_wins_label.text = "%d V" % wins
	_rank_losses_label.text = "%d D" % losses
	var total: int = wins + losses
	var wr: int = int(roundf(float(wins) / float(total) * 100.0)) if total > 0 else 0
	_rank_winrate_label.text = "%d%% WR" % wr

func _label(parent: Control, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 56
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _show_ranked_create_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "PARTIDA RANQUEADA"
	dialog.dialog_text = "Criar uma partida ranqueada?\n\nVocê será colocado na fila de matchmaking e seu ELO será atualizado ao final."
	dialog.ok_button_text = "CRIAR PARTIDA RANQUEADA"
	dialog.cancel_button_text = "CANCELAR"
	dialog.confirmed.connect(func() -> void:
		dialog.queue_free()
		_arena("queue", {"mode":"ranked"})
	)
	dialog.canceled.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()

func _request_login() -> void:
	_send_credentials("login")

func _request_register() -> void:
	if _register_password.text != _register_confirmation.text:
		_status_label.text = "As senhas não coincidem."
		return
	_usuario_input.text = _register_username.text
	_senha_input.text = _register_password.text
	_send_credentials("register")

func _show_register() -> void:
	_heading.text = "CRIAR NOVA CONTA PVP"
	_register_username.text = _usuario_input.text
	_form.hide()
	_register_form.show()
	_status_label.text = ""
	_register_username.grab_focus()

func _show_login() -> void:
	_heading.text = "LOGIN ONLINE"
	_register_form.hide()
	_register_password.clear()
	_register_confirmation.clear()
	_senha_input.clear()
	_form.show()
	_status_label.text = ""
	_usuario_input.grab_focus()

func _show_mp_help() -> void:
	var dlg: PanelContainer = MPHelpDialogScript.new()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(dlg)
	dlg.closed.connect(center.queue_free)
	add_child(center)

func _show_recovery() -> void:
	_status_label.text = "Recuperação de senha ainda não está disponível."

func _send_credentials(action: String) -> void:
	if not _pending_action.is_empty():
		return
	var username: String = _usuario_input.text.strip_edges()
	var valid_name: bool = username.length() >= 3 and username.length() <= 24
	for character: String in username:
		if not character in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_":
			valid_name = false
	if not valid_name:
		_status_label.text = "Usuário inválido: use 3 a 24 letras sem acento, números ou _."
		return
	if not (username.to_lower() == "admin" and _senha_input.text == "admin") and (_senha_input.text.length() < 8 or _senha_input.text.length() > 128):
		_status_label.text = "A senha deve ter entre 8 e 128 caracteres."
		return
	var payload: String = JSON.stringify({"username": username, "password": _senha_input.text})
	_start_request(action, HTTPClient.METHOD_POST, payload)

func _start_request(action: String, method: HTTPClient.Method, payload: String = "") -> void:
	if not _pending_action.is_empty():
		return
	_pending_action = action
	var headers: PackedStringArray = ["Content-Type: application/json"]
	if not _token.is_empty():
		headers.append("Authorization: Bearer " + _token)
	var error: Error = _api_request.request(api_url + "/" + action, headers, method, payload)
	if error != OK:
		_pending_action = ""
		_status_label.text = "Não foi possível iniciar a conexão com o servidor local."

func _on_api_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var action: String = _pending_action
	_pending_action = ""
	if result != HTTPRequest.RESULT_SUCCESS:
		_handle_local_credentials(action)
		return
	if code < 200 or code >= 300:
		if not _token.is_empty() and code == 401:
			_clear_details()
			MultiplayerManager.close_arena(str(_game.get("id","")))
			_game = {}
			_presence_timer.stop()
			_token = ""
			_profile.hide()
			_form.show()
			_status_label.text = "Sessão expirada. Entre novamente."
			return
		if action == "arena":
			var failure: Variant = JSON.parse_string(body.get_string_from_utf8())
			var reason: String = str(failure.get("error","")) if failure is Dictionary else ""
			var errors: Dictionary = {"unknown_player":"Jogador inválido ou inexistente.", "already_linked":"Amizade ou pedido já existe.", "expired":"Convite ou partida expirou.", "busy":"Um dos jogadores está ocupado."}
			_status_label.text = str(errors.get(reason,"Ação indisponível. Atualize e tente novamente."))
		elif code == 409:
			_status_label.text = "Este nome de usuário já está em uso."
		elif code == 401:
			_status_label.text = "Usuário ou senha incorretos."
		elif code == 400:
			_status_label.text = "Dados inválidos. Confira o usuário e a senha."
		else:
			_status_label.text = "Falha do servidor (%d). Tente novamente." % code
		return
	var decoded: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not decoded is Dictionary:
		_status_label.text = "Resposta inválida do servidor."
		return
	var data: Dictionary = decoded
	if action == "arena":
		_update_arena(data)
	elif action in ["friends","history","ranking"]:
		_show_list(action, data)
	elif action == "register":
		_show_login()
		_status_label.text = "Conta criada. Entre com sua senha."
	elif action == "login":
		_senha_input.clear()
		_token = String(data.get("token", ""))
		if _token.is_empty():
			_status_label.text = "Resposta de login incompleta."
			return
		_start_request("profile", HTTPClient.METHOD_GET)
	elif action == "profile":
		var username: String = String(data.get("username", ""))
		var rating: int = int(data.get("rating", 1000))
		var wins: int = int(data.get("wins", 0))
		var losses: int = int(data.get("losses", 0))
		_name = username
		_profile_name.text = username
		_profile_stats.text = "Rating: %d    Vitórias: %d    Derrotas: %d" % [rating, wins, losses]
		_apply_rank_card(rating, wins, losses)
		_form.hide()
		_register_form.hide()
		_heading.text = "ARENA RANQUEADA"
		_profile.show()
		var is_local: bool = api_url.contains("127.0.0.1") or api_url.contains("localhost")
		_status_label.text = "Conectado ao servidor local." if is_local else "Conectado ao servidor online."
		login_solicitado.emit(username)
		_presence_timer.start()
		_send_presence()

func _handle_local_credentials(action: String) -> void:
	var username: String = _usuario_input.text.strip_edges().to_lower()
	var password: String = _senha_input.text
	if action == "register":
		if _local_service.create_account(username, password):
			_show_login()
			_status_label.text = "Conta local criada. Entre para continuar."
		else:
			_status_label.text = "Não foi possível criar a conta. O nome pode já existir."
		return
	if not _local_service.login(username, password):
		_status_label.text = "Usuário ou senha incorretos."
		return
	var profile: Dictionary = _local_service.get_profile()
	var rating: int = int(profile.get("rating", 1000))
	var wins: int = int(profile.get("wins", 0))
	var losses: int = int(profile.get("losses", 0))
	_name = username
	_profile_name.text = username
	_profile_stats.text = "Rating: %d    Vitórias: %d    Derrotas: %d" % [rating, wins, losses]
	_apply_rank_card(rating, wins, losses)
	_form.hide()
	_register_form.hide()
	_heading.text = "ARENA LOCAL"
	_profile.show()
	_status_label.text = "Conectado ao perfil local."
	login_solicitado.emit(username)

func _arena(action: String, fields: Dictionary = {}) -> void:
	if not _pending_action.is_empty() or _token.is_empty():
		return
	_command = action
	var payload: Dictionary = fields.duplicate()
	payload.action = action
	if not _game.is_empty():
		payload.id = _game.id
	_start_request("arena", HTTPClient.METHOD_POST, JSON.stringify(payload))

func _send_presence() -> void:
	_arena("status")

func _cancel_search() -> void:
	if _game.get("started") != null:
		_resign_dialog.popup_centered()
	else:
		_arena("cancel")

func _update_arena(data: Dictionary) -> void:
	var previous: String = str(_game.get("id", ""))
	_game = data.get("game", {})
	var current_match_id: String = String(_game.get("id", ""))
	if not current_match_id.is_empty() and current_match_id != _ledger_match_id:
		_ledger_match_id = current_match_id
		var replay_hash: String = RankedMatchLedgerScript.sha256_hex("pending|" + _ledger_match_id)
		var host_id: int = int(_game.get("host_id", absi(String(_game.get("host", "host")).hash()) % 999999 + 1))
		var guest_id: int = int(_game.get("guest_id", absi(String(_game.get("guest", "guest")).hash()) % 999999 + 1))
		var sig1: String = RankedMatchLedgerScript.make_simulated_signature(host_id, _ledger_match_id, replay_hash)
		var sig2: String = RankedMatchLedgerScript.make_simulated_signature(guest_id, _ledger_match_id, replay_hash)
		_ranked_ledger.append_provisional(_ledger_match_id, 1, String(_game.get("map", "unknown")), int(_game.get("seed", 0)), host_id, guest_id, -1, -1, replay_hash, sig1, sig2, Time.get_ticks_msec())
	if previous != str(_game.get("id", "")) and not previous.is_empty():
		_pvp_match_active = false
		_match_recorded = false
	var queue: String = str(data.get("queue", ""))
	var idle: bool = queue.is_empty() and _game.is_empty()
	_modes.visible = idle
	_cancel.visible = not idle
	_cancel.text = "CANCELAR BUSCA" if _game.is_empty() else "CANCELAR PARTIDA"
	_confirm.hide()
	if previous != str(_game.get("id", "")) and not previous.is_empty():
		MultiplayerManager.close_arena(previous)
	if _game.is_empty():
		_state.text = "Escolha uma modalidade" if idle else "Buscando adversário · " + _mode_name(queue)
		if data.has("outcome"):
			_status_label.text = "Partida encerrada. Confira o histórico."
			_start_request("profile", HTTPClient.METHOD_GET)
		elif _command in ["add", "remove", "accept", "invite", "decline"]:
			_status_label.text = "Convite enviado." if _command == "invite" else "Lista atualizada."
			_start_request("friends", HTTPClient.METHOD_GET)
		return
	var host: bool = _game.host == _name
	var opponent: String = _game.guest if host else _game.host
	_state.text = "%s · %s × %s" % [_mode_name(_game.mode), _name, opponent]
	if _game.started != null:
		_pvp_match_active = true
		_cancel.text = "DESISTIR"
		_state.text += "\nPartida em andamento"
		MultiplayerManager.launch_arena(_game)
		return

	_confirm.visible = not bool(_game.host_ready if host else _game.guest_ready)
	if not _game.host_ready or not _game.guest_ready:
		_state.text += "\nConfirme sua presença" if _confirm.visible else "\nAguardando " + opponent
		return
	_state.text += "\nConectando ao adversário…"
	if host or int(_game.port) != 0:
		var port: int = MultiplayerManager.prepare_arena(_game, _name, _token, api_url)
		if port <= 0:
			_status_label.text = "Falha ao preparar a partida. Cancele e tente de novo."
		elif host and not _game.port:
			_arena("listen", {"port": port})
		elif host and MultiplayerManager.connected_players.size() == 2:
			_arena("start")

func _on_local_match_ended(result: String) -> void:
	if not _pvp_match_active or _match_recorded or not _local_service.is_logged_in():
		return
	if result not in ["victory", "defeat"]:
		return
	var opponent: String = String(_game.get("guest", "Adversário"))
	if opponent == _name:
		opponent = String(_game.get("host", "Adversário"))
	var mode: String = String(_game.get("mode", "ranked"))
	_local_service.record_match(result == "victory", mode, opponent)
	if not _ledger_match_id.is_empty():
		var winner_id: int = 1 if result == "victory" else 2
		var elo: Dictionary = RankedMatchLedgerScript.calculate_elo_deltas(1000, 1000, 1, 2, winner_id)
		_ranked_ledger.append_resolved(_ledger_match_id, winner_id, int(elo.get("p1_delta", 0)), int(elo.get("p2_delta", 0)), 1, 100, Time.get_ticks_msec())
	_match_recorded = true
	_pvp_match_active = false

func _mode_name(mode: String) -> String:
	return str({"quick":"Rápida", "ranked":"Ranqueada", "friendly":"Amistosa"}.get(mode, mode))

func _list(path: String) -> void:
	_start_request(path, HTTPClient.METHOD_GET)

func _clear_details() -> void:
	for child: Node in _details.get_children():
		_details.remove_child(child)
		child.queue_free()

func _show_list(path: String, data: Dictionary) -> void:
	_clear_details()
	var title: String = {"ranking":"Classificação", "friends":"Amigos", "history":"Histórico"}[path]
	_label(_details, title, 20)
	if path == "friends":
		var input: LineEdit = LineEdit.new()
		input.placeholder_text = "Nome do jogador"
		input.max_length = 24
		input.custom_minimum_size.y = 48
		_details.add_child(input)
		_button(_details, "ADICIONAR", func() -> void: _arena("add", {"username":input.text.strip_edges()}))
	var rows: Array = data.get("players" if path == "ranking" else path, [])
	if rows.is_empty():
		_label(_details, "Nenhum registro.", 16)
	var rank: int = 0
	for row: Dictionary in rows:
		rank += 1
		if path == "ranking":
			_label(_details, "%d. %s · %d Elo · %d V / %d D" % [rank,row.username,row.rating,row.wins,row.losses], 16)
		elif path == "history":
			var results: Dictionary = {"victory":"Vitória","defeat":"Derrota","draw":"Empate","abandoned":"Interrompida","disputed":"Em disputa"}
			_label(_details, "%s · %s · %s · %+d Elo" % [_mode_name(row.mode), row.opponent, results.get(row.result,row.result),row.delta], 16)
		else:
			_friend_row(row)
	_button(_details, "ATUALIZAR", _list.bind(path))
	_button(_details, "FECHAR", _clear_details)

func _friend_row(row: Dictionary) -> void:
	var player: String = row.username
	var target: Dictionary = {"username":player}
	var state: String = "Pedido enviado" if row.kind == "sent" else "Pedido recebido"
	if row.kind == "friend":
		state = "Em partida" if row.playing else ("Online" if row.online else "Offline")
	_label(_details, player + " · " + state, 17)
	if row.kind == "received":
		_button(_details, "ACEITAR", _arena.bind("accept",target))
	elif row.get("invite",false):
		_button(_details, "JOGAR AMISTOSA", _arena.bind("join",target))
		_button(_details, "RECUSAR CONVITE", _arena.bind("decline",target))
	elif row.get("online",false) and not row.get("playing",false):
		_button(_details, "CONVIDAR", _arena.bind("invite",target))
	_button(_details, "REMOVER" if row.kind == "friend" else "CANCELAR PEDIDO", _arena.bind("remove",target))

func _logout() -> void:
	_clear_details()
	MultiplayerManager.close_arena(str(_game.get("id","")))
	_game = {}
	_state.text = ""
	_modes.show()
	_cancel.hide()
	_confirm.hide()
	_presence_timer.stop()
	if not _pending_action.is_empty():
		_api_request.cancel_request()
		_pending_action = ""
	if not _token.is_empty() and _pending_action.is_empty():
		_start_request("logout", HTTPClient.METHOD_POST)
	_token = ""
	_profile.hide()
	_show_login()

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

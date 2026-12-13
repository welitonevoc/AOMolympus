extends CanvasLayer
## Painel moderno "Favor do Olimpo" — Sistema de Recompensas do Age of Mythology: Olympus.
## 4 abas: Tributo Diario (7 dias), Oraculos Diarios, Conquistas Miticas e Tesouro & Maestria.

const RewardSys = preload("res://scripts/core/olympus_reward_system.gd")

signal closed

var _active_tab: int = 0
var _header_summary_lbl: Label
var _ambrosia_lbl: Label
var _xp_bar: ProgressBar
var _toast_lbl: Label
var _tab_buttons: Array[Button] = []
var _content_box: VBoxContainer


func _ready() -> void:
	layer = 40
	visible = false
	_build_ui()
	if OlympusProfileManager != null:
		OlympusProfileManager.rewards_updated.connect(_refresh)
		OlympusProfileManager.profile_changed.connect(_refresh)


func open_modal() -> void:
	if OlympusProfileManager != null:
		OlympusProfileManager.ensure_daily_quests_current()
	visible = true
	_toast_lbl.text = ""
	_refresh()


func close_modal() -> void:
	visible = false
	closed.emit()


func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.03, 0.04, 0.07, 0.86)
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	backdrop.add_child(margin)

	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.08, 0.10, 0.14, 0.97), Color("#d4af37"), 2, 14))
	margin.add_child(panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	panel.add_child(root_vbox)

	# --- Cabecalho ---
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 14)
	root_vbox.add_child(top_bar)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(title_col)

	var title_lbl := Label.new()
	title_lbl.text = "🏆 FAVOR DO OLIMPO — RECOMPENSAS & MAESTRIA"
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
	title_col.add_child(title_lbl)

	_header_summary_lbl = Label.new()
	_header_summary_lbl.add_theme_font_size_override("font_size", 14)
	_header_summary_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
	title_col.add_child(_header_summary_lbl)

	_xp_bar = ProgressBar.new()
	_xp_bar.custom_minimum_size = Vector2(260, 14)
	_xp_bar.show_percentage = false
	title_col.add_child(_xp_bar)

	var amb_panel := PanelContainer.new()
	amb_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.18, 0.13, 0.04, 0.95), Color("#f59e0b"), 2, 10))
	top_bar.add_child(amb_panel)

	_ambrosia_lbl = Label.new()
	_ambrosia_lbl.text = "🍯 100 Ambrosia"
	_ambrosia_lbl.add_theme_font_size_override("font_size", 18)
	_ambrosia_lbl.add_theme_color_override("font_color", Color("#fde68a"))
	amb_panel.add_child(_ambrosia_lbl)

	var close_btn := _make_action_button("✖ FECHAR", Color("#7f1d1d"), Color("#fca5a5"))
	close_btn.custom_minimum_size = Vector2(120, 46)
	close_btn.pressed.connect(close_modal)
	top_bar.add_child(close_btn)

	# --- Barra de Abas ---
	var tabs_bar := HBoxContainer.new()
	tabs_bar.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tabs_bar)

	var tab_names: Array[String] = [
		"🌅 Tributo Diario",
		"📜 Oraculos Diarios",
		"🏆 Conquistas",
		"👑 Tesouro & Maestria",
	]
	for idx in range(tab_names.size()):
		var btn := _make_action_button(tab_names[idx], Color(0.14, 0.17, 0.24), Color("#e2e8f0"))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 44)
		btn.pressed.connect(_select_tab.bind(idx))
		tabs_bar.add_child(btn)
		_tab_buttons.append(btn)

	# --- Conteudo rolavel ---
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_content_box)

	# --- Rodape Toast ---
	_toast_lbl = Label.new()
	_toast_lbl.add_theme_font_size_override("font_size", 15)
	_toast_lbl.add_theme_color_override("font_color", Color("#86efac"))
	_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root_vbox.add_child(_toast_lbl)


func _select_tab(idx: int) -> void:
	_active_tab = idx
	_refresh()


func _refresh() -> void:
	if not is_inside_tree() or OlympusProfileManager == null:
		return

	var prof: Dictionary = OlympusProfileManager.get_profile_summary()
	var lvl: int = int(prof.get("level", 1))
	var xp: int = int(prof.get("xp", 0))
	var needed: int = lvl * 500
	_header_summary_lbl.text = "%s • %s  |  Nivel %d (%d/%d XP)  |  ELO %d  |  Sequencia: %d dia(s)" % [
		String(prof.get("name", "Comandante")),
		String(prof.get("title", "")),
		lvl, xp, needed,
		int(prof.get("elo", 1000)),
		int(prof.get("daily_streak", 0)),
	]
	_xp_bar.max_value = float(needed)
	_xp_bar.value = float(xp)
	_ambrosia_lbl.text = "🍯 %d Ambrosia" % int(prof.get("ambrosia", 0))

	for i in range(_tab_buttons.size()):
		var active: bool = (i == _active_tab)
		_tab_buttons[i].add_theme_stylebox_override(
			"normal",
			_make_box_style(
				Color(0.26, 0.20, 0.08, 0.98) if active else Color(0.12, 0.15, 0.21, 0.95),
				Color("#f59e0b") if active else Color(0.32, 0.38, 0.48),
				2 if active else 1,
				8
			)
		)

	for child in _content_box.get_children():
		child.queue_free()

	match _active_tab:
		0: _render_daily_tribute_tab()
		1: _render_daily_quests_tab()
		2: _render_achievements_tab()
		3: _render_treasury_tab()


func _render_daily_tribute_tab() -> void:
	var can_claim: bool = OlympusProfileManager.can_claim_daily_tribute()
	var next_day: int = OlympusProfileManager.get_next_tribute_day()

	var banner := _make_card(Color(0.13, 0.16, 0.22, 0.95), Color("#d4af37"))
	var b_hbox := HBoxContainer.new()
	b_hbox.add_theme_constant_override("separation", 12)
	banner.add_child(b_hbox)

	var info := Label.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.text = "Entre todos os dias para receber oferendas dos deuses do Olimpo. No Dia 7, desbloqueie o titulo exclusivo 'Escolhido dos Deuses'!"
	info.add_theme_font_size_override("font_size", 14)
	info.add_theme_color_override("font_color", Color("#e2e8f0"))
	b_hbox.add_child(info)

	var claim_btn := _make_action_button(
		"✨ RESGATAR DIA %d" % next_day if can_claim else "✅ RESGATADO HOJE",
		Color("#15803d") if can_claim else Color("#334155"),
		Color("#ffffff")
	)
	claim_btn.custom_minimum_size = Vector2(210, 48)
	claim_btn.disabled = not can_claim
	claim_btn.pressed.connect(_on_claim_tribute)
	b_hbox.add_child(claim_btn)
	_content_box.add_child(banner)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_content_box.add_child(grid)

	var completed_in_cycle: int = OlympusProfileManager.daily_streak % 7
	if completed_in_cycle == 0 and not can_claim and OlympusProfileManager.daily_streak > 0:
		completed_in_cycle = 7

	for spec in RewardSys.DAILY_TRIBUTES:
		var day_num: int = int(spec["day"])
		var is_done: bool = day_num <= completed_in_cycle
		var is_today: bool = can_claim and day_num == next_day
		var border_col: Color = Color("#f59e0b") if is_today else (Color("#22c55e") if is_done else Color("#475569"))
		var bg_col: Color = Color(0.22, 0.17, 0.06, 0.96) if is_today else Color(0.10, 0.13, 0.18, 0.95)
		var card := _make_card(bg_col, border_col)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var d_lbl := Label.new()
		d_lbl.text = "DIA %d %s" % [day_num, "✅" if is_done else ("⭐" if is_today else "")]
		d_lbl.add_theme_font_size_override("font_size", 16)
		d_lbl.add_theme_color_override("font_color", Color("#fde68a") if is_today else Color("#f8fafc"))
		cv.add_child(d_lbl)

		var n_lbl := Label.new()
		n_lbl.text = String(spec["name"])
		n_lbl.add_theme_font_size_override("font_size", 13)
		n_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		cv.add_child(n_lbl)

		var r_lbl := Label.new()
		var bonus_txt: String = "\n👑 +Titulo Exclusivo" if not String(spec["bonus_item"]).is_empty() else ""
		r_lbl.text = "🍯 +%d Ambrosia\n⚡ +%d XP%s" % [int(spec["ambrosia"]), int(spec["xp"]), bonus_txt]
		r_lbl.add_theme_font_size_override("font_size", 13)
		r_lbl.add_theme_color_override("font_color", Color("#86efac"))
		cv.add_child(r_lbl)

		grid.add_child(card)


func _render_daily_quests_tab() -> void:
	for q in OlympusProfileManager.daily_quests:
		if not (q is Dictionary):
			continue
		var qid: String = String(q.get("id", ""))
		var prog: int = int(q.get("progress", 0))
		var target: int = maxi(1, int(q.get("target", 1)))
		var claimed: bool = bool(q.get("claimed", false))
		var ready: bool = (not claimed) and prog >= target

		var card := _make_card(Color(0.11, 0.14, 0.20, 0.96), Color("#22c55e") if ready else Color("#475569"))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var left := VBoxContainer.new()
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(left)

		var t_lbl := Label.new()
		t_lbl.text = "📜 %s  (%d / %d)" % [String(q.get("title", "")), prog, target]
		t_lbl.add_theme_font_size_override("font_size", 16)
		t_lbl.add_theme_color_override("font_color", Color("#f6e08b"))
		left.add_child(t_lbl)

		var d_lbl := Label.new()
		d_lbl.text = "%s  —  Recompensa: 🍯 +%d Ambrosia | ⚡ +%d XP" % [
			String(q.get("desc", "")), int(q.get("ambrosia", 0)), int(q.get("xp", 0))
		]
		d_lbl.add_theme_font_size_override("font_size", 13)
		d_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		left.add_child(d_lbl)

		var pb := ProgressBar.new()
		pb.max_value = float(target)
		pb.value = float(prog)
		pb.custom_minimum_size = Vector2(0, 12)
		pb.show_percentage = false
		left.add_child(pb)

		var btn_txt: String = "✅ RESGATADO" if claimed else ("✨ RESGATAR" if ready else "EM PROGRESSO")
		var btn := _make_action_button(btn_txt, Color("#15803d") if ready else Color("#334155"), Color("#ffffff"))
		btn.custom_minimum_size = Vector2(150, 44)
		btn.disabled = not ready
		btn.pressed.connect(_on_claim_quest.bind(qid))
		row.add_child(btn)
		_content_box.add_child(card)


func _render_achievements_tab() -> void:
	for ach in RewardSys.ACHIEVEMENTS:
		var aid: String = String(ach.get("id", ""))
		var target: int = maxi(1, int(ach.get("target", 1)))
		var prog: int = mini(target, OlympusProfileManager.get_achievement_progress(aid))
		var claimed: bool = OlympusProfileManager.claimed_achievements.has(aid)
		var ready: bool = OlympusProfileManager.can_claim_achievement(aid)

		var card := _make_card(Color(0.11, 0.14, 0.20, 0.96), Color("#f59e0b") if ready else (Color("#22c55e") if claimed else Color("#334155")))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var left := VBoxContainer.new()
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(left)

		var t_lbl := Label.new()
		t_lbl.text = "🏆 %s  (%d / %d)" % [String(ach.get("title", "")), prog, target]
		t_lbl.add_theme_font_size_override("font_size", 15)
		t_lbl.add_theme_color_override("font_color", Color("#fde68a") if ready else Color("#f8fafc"))
		left.add_child(t_lbl)

		var d_lbl := Label.new()
		d_lbl.text = "%s  —  🍯 +%d | ⚡ +%d XP" % [String(ach.get("desc", "")), int(ach.get("ambrosia", 0)), int(ach.get("xp", 0))]
		d_lbl.add_theme_font_size_override("font_size", 13)
		d_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		left.add_child(d_lbl)

		var btn_txt: String = "✅ CONCLUIDA" if claimed else ("✨ RESGATAR" if ready else "BLOQUEADA")
		var btn := _make_action_button(btn_txt, Color("#b45309") if ready else Color("#334155"), Color("#ffffff"))
		btn.custom_minimum_size = Vector2(150, 42)
		btn.disabled = not ready
		btn.pressed.connect(_on_claim_achievement.bind(aid))
		row.add_child(btn)
		_content_box.add_child(card)


func _render_treasury_tab() -> void:
	# Secao 1: Maestria por Panteao
	var m_title := Label.new()
	m_title.text = "⚔️ MAESTRIA DOS PANTEOES (ganhe XP jogando com cada civilizacao)"
	m_title.add_theme_font_size_override("font_size", 15)
	m_title.add_theme_color_override("font_color", Color("#f6e08b"))
	_content_box.add_child(m_title)

	var m_grid := GridContainer.new()
	m_grid.columns = 4
	m_grid.add_theme_constant_override("h_separation", 8)
	m_grid.add_theme_constant_override("v_separation", 8)
	_content_box.add_child(m_grid)

	var pantheons: Array[Array] = [
		["greek", "⚡ Grego"], ["egyptian", "☀️ Egipcio"], ["norse", "❄️ Nordico"], ["atlantean", "🔱 Atlante"],
		["chinese", "🐉 Chines"], ["aztec", "🦅 Asteca"], ["roman", "🏛️ Romano"],
	]
	for p_pair in pantheons:
		var pid: String = String(p_pair[0])
		var xp: int = int(OlympusProfileManager.pantheon_mastery_xp.get(pid, 0))
		var wins: int = int(OlympusProfileManager.pantheon_wins.get(pid, 0))
		var minfo: Dictionary = RewardSys.get_mastery_info(xp)
		var card := _make_card(Color(0.10, 0.13, 0.19, 0.95), Color("#475569"))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lbl := Label.new()
		lbl.text = "%s\nNv.%d %s\nVitorias: %d" % [String(p_pair[1]), int(minfo["level"]), String(minfo["rank"]), wins]
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color("#e2e8f0"))
		card.add_child(lbl)
		m_grid.add_child(card)

	# Secao 2: Loja de Cosmeticos por Ambrosia
	var s_title := Label.new()
	s_title.text = "👑 TESOURO DO OLIMPO (desbloqueie Titulos e Estandartes com Ambrosia)"
	s_title.add_theme_font_size_override("font_size", 15)
	s_title.add_theme_color_override("font_color", Color("#f6e08b"))
	_content_box.add_child(s_title)

	for item in RewardSys.COSMETIC_REWARDS:
		var iid: String = String(item.get("id", ""))
		var unlocked: bool = OlympusProfileManager.unlocked_cosmetics.has(iid)
		var equipped: bool = (
			(String(item.get("type", "")) == "title" and OlympusProfileManager.mythic_title == String(item.get("value", "")))
			or (String(item.get("type", "")) == "banner" and OlympusProfileManager.equipped_banner == String(item.get("value", "")))
		)
		var cost: int = int(item.get("cost", 150))
		var card := _make_card(Color(0.11, 0.14, 0.20, 0.96), Color("#22c55e") if equipped else (Color("#d4af37") if unlocked else Color("#475569")))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var left := VBoxContainer.new()
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(left)

		var n_lbl := Label.new()
		n_lbl.text = "%s %s" % ["👑" if String(item.get("type", "")) == "title" else "🚩", String(item.get("name", ""))]
		n_lbl.add_theme_font_size_override("font_size", 15)
		n_lbl.add_theme_color_override("font_color", Color("#fde68a"))
		left.add_child(n_lbl)

		var d_lbl := Label.new()
		d_lbl.text = String(item.get("desc", ""))
		d_lbl.add_theme_font_size_override("font_size", 13)
		d_lbl.add_theme_color_override("font_color", Color("#cbd5e1"))
		left.add_child(d_lbl)

		var btn_txt: String = "✅ EQUIPADO" if equipped else ("EQUIPAR" if unlocked else "🍯 %d" % cost)
		var can_buy: bool = unlocked or OlympusProfileManager.ambrosia >= cost
		var btn := _make_action_button(
			btn_txt,
			Color("#1e40af") if unlocked else (Color("#b45309") if can_buy else Color("#334155")),
			Color("#ffffff")
		)
		btn.custom_minimum_size = Vector2(140, 42)
		btn.disabled = equipped or not can_buy
		btn.pressed.connect(_on_unlock_or_equip.bind(iid))
		row.add_child(btn)
		_content_box.add_child(card)


func _on_claim_tribute() -> void:
	var res: Dictionary = OlympusProfileManager.claim_daily_tribute()
	if bool(res.get("ok", false)):
		_toast_lbl.text = "✨ %s resgatado! +%d Ambrosia e +%d XP!" % [String(res["name"]), int(res["ambrosia"]), int(res["xp"])]
		_refresh()


func _on_claim_quest(qid: String) -> void:
	var res: Dictionary = OlympusProfileManager.claim_daily_quest(qid)
	if bool(res.get("ok", false)):
		_toast_lbl.text = "✨ Oraculo concluido! +%d Ambrosia e +%d XP!" % [int(res["ambrosia"]), int(res["xp"])]
		_refresh()


func _on_claim_achievement(aid: String) -> void:
	var res: Dictionary = OlympusProfileManager.claim_achievement(aid)
	if bool(res.get("ok", false)):
		_toast_lbl.text = "🏆 Conquista resgatada! +%d Ambrosia e +%d XP!" % [int(res["ambrosia"]), int(res["xp"])]
		_refresh()


func _on_unlock_or_equip(iid: String) -> void:
	var res: Dictionary = OlympusProfileManager.unlock_or_equip_cosmetic(iid)
	if bool(res.get("ok", false)):
		var verb: String = "Desbloqueado e equipado" if bool(res.get("unlocked_now", false)) else "Equipado"
		_toast_lbl.text = "👑 %s: %s!" % [verb, String(res.get("name", ""))]
		_refresh()
	else:
		_toast_lbl.text = String(res.get("reason", ""))


func _make_card(bg: Color, border: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _make_box_style(bg, border, 2, 10))
	return p


func _make_box_style(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_w
	sb.border_width_right = border_w
	sb.border_width_top = border_w
	sb.border_width_bottom = border_w
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _make_action_button(label_text: String, bg: Color, fg: Color) -> Button:
	var b := Button.new()
	b.text = label_text
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_stylebox_override("normal", _make_box_style(bg, bg.lightened(0.25), 1, 8))
	b.add_theme_stylebox_override("hover", _make_box_style(bg.lightened(0.12), Color("#f6e08b"), 2, 8))
	b.add_theme_stylebox_override("disabled", _make_box_style(Color(0.15, 0.18, 0.23, 0.8), Color(0.25, 0.28, 0.34), 1, 8))
	return b

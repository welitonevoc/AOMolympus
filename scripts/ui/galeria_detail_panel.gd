class_name GaleriaDetailPanel
extends Control

## ============================================================================
## GaleriaDetailPanel — Painel de detalhes premium com abas, triângulo animado,
## timeline de animações, modo comparação, stats técnicos, poder, voz.
## FASE 3: T3.1 Abas, T3.2 Triângulo Visual, T3.3 Animation Timeline, T3.4 Comparação
## ============================================================================

signal animation_play_requested(anim_name: String)
signal animation_stop_requested
signal voice_play_requested(unit_type: String, pantheon: String)
signal export_glb_requested(model_path: String, model_name: String)
signal comparison_requested(unit_a_id: String, unit_b_id: String)
signal comparison_cleared

# ─── Referências de nós ──────────────────────────────────────────────────────
@onready var vbox_main: VBoxContainer = get_node_or_null("VBoxMain")
@onready var divine_power_system = get_node_or_null("/root/DivinePowerSystem")
@onready var olympus_unit_catalog = get_node_or_null("/root/OlympusUnitCatalog")

# ─── Estado ──────────────────────────────────────────────────────────────────
var _current_unit_data: Dictionary = {}
var _current_model_path: String = ""
var _current_model_name: String = ""
var _model_stats: Dictionary = {}

# Comparação (T3.4)
var _comparison_mode: bool = false
var _unit_b_data: Dictionary = {}
var _unit_b_model_path: String = ""
var _unit_b_model_name: String = ""
var _unit_b_model_stats: Dictionary = {}
var _comparison_panel: Control = null

# Animação (T3.3)
var _anim_buttons: Array[Button] = []
var _anim_playing_index: int = -1
var _anim_speed: float = 1.0
var _anim_loop: bool = false

# UI Components
var _tab_container: TabContainer = null
var _tab_scrolls: Array[ScrollContainer] = []
var _tab_contents: Array[VBoxContainer] = []

# ─── Helpers de theme ────────────────────────────────────────────────────────

func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
	if has_theme_color(p_name):
		return get_theme_color(p_name)
	return p_fallback

# ─── Inicialização ───────────────────────────────────────────────────────────

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	if vbox_main == null:
		vbox_main = get_node_or_null("VBoxMain")
	if vbox_main == null and has_node("%VBoxMain"):
		vbox_main = get_node("%VBoxMain") as VBoxContainer
	if vbox_main == null:
		vbox_main = VBoxContainer.new()
		vbox_main.name = "VBoxMain"
		add_child(vbox_main)
		vbox_main.anchors_preset = Control.PRESET_FULL_RECT

# ─── API Pública ─────────────────────────────────────────────────────────────

func set_unit_data(unit_data: Dictionary, model_path: String, model_name: String, model_stats: Dictionary) -> void:
	_current_unit_data = unit_data
	_current_model_path = model_path
	_current_model_name = model_name
	_model_stats = model_stats
	_rebuild_panel()

func set_comparison_unit(unit_data: Dictionary, model_path: String, model_name: String, model_stats: Dictionary) -> void:
	_unit_b_data = unit_data
	_unit_b_model_path = model_path
	_unit_b_model_name = model_name
	_unit_b_model_stats = model_stats
	_comparison_mode = true
	_rebuild_panel()

func clear_comparison() -> void:
	_comparison_mode = false
	_unit_b_data = {}
	_unit_b_model_path = ""
	_unit_b_model_name = ""
	_unit_b_model_stats = {}
	if _comparison_panel:
		_comparison_panel.queue_free()
		_comparison_panel = null
	_rebuild_panel()
	comparison_cleared.emit()

func clear() -> void:
	_current_unit_data = {}
	_current_model_path = ""
	_current_model_name = ""
	_model_stats = {}
	clear_comparison()
	if vbox_main != null:
		for child in vbox_main.get_children():
			child.queue_free()
	_clear_anim_buttons()

# ─── Reconstrução do Painel ──────────────────────────────────────────────────

func _rebuild_panel() -> void:
	_build_ui()
	if vbox_main == null:
		push_error("[GaleriaDetailPanel] Container principal não inicializado")
		return

	# Limpar tudo
	for child in vbox_main.get_children():
		child.queue_free()
	_clear_anim_buttons()
	_tab_scrolls.clear()
	_tab_contents.clear()

	if _current_unit_data.is_empty():
		_show_placeholder()
		return

	# Header com botão comparação
	_build_header()

	# TabContainer principal
	_tab_container = TabContainer.new()
	_tab_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tab_container.tab_alignment = TabBar.ALIGNMENT_LEFT
	_tab_container.add_theme_constant_override("tab_max_width", 160)
	_tab_container.add_theme_constant_override("tab_min_width", 100)
	vbox_main.add_child(_tab_container)

	# 6 Abas: Identidade | Combate | Modelo 3D | Animações | Poder | Voz
	var tab_titles = [
		"📋 Identidade",
		"⚔️ Combate",
		"🔧 Modelo 3D",
		"🎬 Animações",
		"⚡ Poder",
		"🗣️ Voz"
	]

	for i in range(tab_titles.size()):
		var scroll = ScrollContainer.new()
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_tab_scrolls.append(scroll)

		var content = VBoxContainer.new()
		content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.add_theme_constant_override("separation", 12)
		content.add_theme_constant_override("margin_top", 12)
		content.add_theme_constant_override("margin_bottom", 12)
		content.add_theme_constant_override("margin_left", 12)
		content.add_theme_constant_override("margin_right", 12)
		scroll.add_child(content)
		_tab_contents.append(content)

		_tab_container.add_child(scroll)
		_tab_container.set_tab_title(i, tab_titles[i])

	_tab_container.tab_changed.connect(_on_tab_changed)

	# Popular abas
	_build_tab_identity(_tab_contents[0])
	_build_tab_combat(_tab_contents[1])
	_build_tab_model3d(_tab_contents[2])
	_build_tab_animations(_tab_contents[3])
	_build_tab_power(_tab_contents[4])
	_build_tab_voice(_tab_contents[5])

	# Painel de comparação (T3.4) - renderiza à direita se ativo
	if _comparison_mode:
		_build_comparison_panel()

func _build_header() -> void:
	var header_hbox: HBoxContainer = HBoxContainer.new()
	header_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_theme_constant_override("separation", 12)
	vbox_main.add_child(header_hbox)

	# Título da unidade
	var title_vbox: VBoxContainer = VBoxContainer.new()
	header_hbox.add_child(title_vbox)

	var name_lbl: Label = Label.new()
	name_lbl.text = _current_unit_data.get("display_name", _current_unit_data.get("id", "Desconhecido"))
	name_lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	name_lbl.add_theme_font_size_override("font_size", 20)
	title_vbox.add_child(name_lbl)

	var subtitle_lbl: Label = Label.new()
	var pantheon = _current_unit_data.get("pantheon", "neutral")
	var category = _get_category_display(_current_unit_data.get("category", ""))
	var role = _get_role_display(_current_unit_data.get("role", _current_unit_data.get("unittype", "")))
	subtitle_lbl.text = "%s • %s • %s" % [_get_pantheon_display(pantheon), category, role]
	subtitle_lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	subtitle_lbl.add_theme_font_size_override("font_size", 12)
	title_vbox.add_child(subtitle_lbl)

	# Spacer
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(spacer)

	# Botão comparação
	if not _comparison_mode:
		var btn_compare: Button = Button.new()
		btn_compare.text = "⚖️ Comparar"
		btn_compare.tooltip_text = "Selecione outra unidade para comparar lado a lado"
		btn_compare.custom_minimum_size = Vector2(120, 40)
		btn_compare.pressed.connect(_on_compare_pressed)
		header_hbox.add_child(btn_compare)
	else:
		var btn_clear: Button = Button.new()
		btn_clear.text = "✕ Sair Comparação"
		btn_clear.custom_minimum_size = Vector2(140, 40)
		btn_clear.add_theme_color_override("font_color", _theme_color("error_color"))
		btn_clear.pressed.connect(clear_comparison)
		header_hbox.add_child(btn_clear)

func _on_compare_pressed() -> void:
	var unit_id = _current_unit_data.get("id", "")
	comparison_requested.emit(unit_id, "")

func _on_tab_changed(tab: int) -> void:
	# Salvar posição de scroll da aba anterior se necessário
	pass

# ─── Aba 1: Identidade ──────────────────────────────────────────────────────

func _build_tab_identity(parent: VBoxContainer) -> void:
	var data: Dictionary = _current_unit_data

	_add_section_header(parent, "📋 INFORMAÇÕES BÁSICAS")
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(grid)

	_add_kv_row(grid, "Nome", data.get("display_name", data.get("id", "Desconhecido")))
	_add_kv_row(grid, "ID Interno", data.get("id", "—"))
	_add_kv_row(grid, "Panteão", _get_pantheon_display(data.get("pantheon", "neutral")))
	_add_kv_row(grid, "Categoria", _get_category_display(data.get("category", "—")))
	_add_kv_row(grid, "Papel (Role)", _get_role_display(data.get("role", data.get("unittype", "—"))))
	_add_kv_row(grid, "Era", "Era %d" % data.get("age", 1))

	# Tags
	var tags: Array = data.get("tags", [])
	if tags.size() > 0:
		_add_kv_row(grid, "Tags", ", ".join(tags))

	_add_section_header(parent, "📊 ATRIBUTOS GERAIS")
	var grid2: GridContainer = GridContainer.new()
	grid2.columns = 2
	grid2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(grid2)

	_add_kv_row(grid2, "População", "%d" % data.get("population", 0))
	_add_kv_row(grid2, "Tempo Treino", "%.1fs" % data.get("train_time", 0))
	_add_kv_row(grid2, "Velocidade", "%.1f" % data.get("speed", 0))
	_add_kv_row(grid2, "LOS (Visão)", "%.1f" % data.get("los", 0))

	# Unittypes
	var unittypes: Array = data.get("unittypes", [])
	if unittypes.size() > 0:
		_add_kv_row(grid2, "Unit Types", ", ".join(unittypes))

# ─── Aba 2: Combate ─────────────────────────────────────────────────────────

func _build_tab_combat(parent: VBoxContainer) -> void:
	var data: Dictionary = _current_unit_data

	# HP e Ataques
	_add_section_header(parent, "⚔️ ESTATÍSTICAS DE COMBATE")
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(grid)

	# HP com barra visual se em comparação
	if _comparison_mode and not _unit_b_data.is_empty():
		_add_hp_comparison(grid, data, _unit_b_data)
	else:
		_add_kv_row(grid, "HP Máximo", "%.0f" % data.get("max_hp", 0))

	var attacks: Array = data.get("attacks", [])
	if attacks.size() > 0:
		for i in range(attacks.size()):
			var atk: Dictionary = attacks[i]
			var dmg_type: String = atk.get("damage_type", "hack").capitalize()
			var dmg: float = atk.get("damage", 0)
			var range: float = atk.get("range", 0)
			var bonus: Dictionary = atk.get("bonuses", {})
			var bonus_str: String = ""
			if not bonus.is_empty():
				var bonuses: Array[String] = []
				for k in bonus:
					bonuses.append("×%.1f vs %s" % [bonus[k], k])
				bonus_str = "  [" + ", ".join(bonuses) + "]"
			var range_str: String = ""
			if range > 0:
				range_str = " (alcance %.1f)" % range
			_add_kv_row(grid, "Ataque %d (%s)" % [i + 1, dmg_type], "%.1f%s%s" % [dmg, range_str, bonus_str])
	else:
		_add_kv_row(grid, "Ataque", "Nenhum (unidade passiva)")

	# Armadura H/P/C (T3.2 - cards visuais)
	_add_section_header(parent, "🛡️ ARMADURA (Redução %)")
	var armor: Dictionary = data.get("armor", {})
	var hack: float = armor.get("hack", 0.0) * 100
	var pierce: float = armor.get("pierce", 0.0) * 100
	var crush: float = armor.get("crush", 0.0) * 100

	var armor_hbox: HBoxContainer = HBoxContainer.new()
	armor_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	armor_hbox.add_theme_constant_override("separation", 12)
	armor_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(armor_hbox)

	_add_armor_card(armor_hbox, "⚔️ Hack (Corte)", hack, (_unit_b_data.get("armor", {}).get("hack", 0.0) * 100) if _comparison_mode else null)
	_add_armor_card(armor_hbox, "🏹 Pierce (Perf.)", pierce, (_unit_b_data.get("armor", {}).get("pierce", 0.0) * 100) if _comparison_mode else null)
	_add_armor_card(armor_hbox, "💥 Crush (Esmag.)", crush, (_unit_b_data.get("armor", {}).get("crush", 0.0) * 100) if _comparison_mode else null)

	# Média
	var avg: float = (hack + pierce + crush) / 3.0
	var avg_lbl: Label = Label.new()
	avg_lbl.text = "Média: %.0f%%" % avg
	avg_lbl.add_theme_color_override("font_color", _get_armor_color(avg))
	avg_lbl.add_theme_font_size_override("font_size", 14)
	parent.add_child(avg_lbl)

	# Triângulo Visual Interativo (T3.2)
	_add_section_header(parent, "🔺 TRIÂNGULO DE COMBATE")
	var triangle_diagram = TriangleDiagram.new()
	triangle_diagram.set_combat_class(_get_combat_class(data.get("unittypes", []), data.get("role", data.get("category", ""))))
	triangle_diagram.custom_minimum_size = Vector2(0, 200)
	triangle_diagram.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(triangle_diagram)

	# Custo
	_add_section_header(parent, "💰 CUSTO & TREINO")
	var cost_grid: GridContainer = GridContainer.new()
	cost_grid.columns = 5
	cost_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(cost_grid)

	var cost: Dictionary = data.get("cost", {})
	_add_cost_cell(cost_grid, "🌾", "Food", cost.get("food", 0), _unit_b_data.get("cost", {}).get("food", 0) if _comparison_mode else null)
	_add_cost_cell(cost_grid, "🪵", "Wood", cost.get("wood", 0), _unit_b_data.get("cost", {}).get("wood", 0) if _comparison_mode else null)
	_add_cost_cell(cost_grid, "🪙", "Gold", cost.get("gold", 0), _unit_b_data.get("cost", {}).get("gold", 0) if _comparison_mode else null)
	_add_cost_cell(cost_grid, "✨", "Favor", cost.get("favor", 0), _unit_b_data.get("cost", {}).get("favor", 0) if _comparison_mode else null)
	_add_cost_cell(cost_grid, "👥", "Pop", data.get("population", 0), _unit_b_data.get("population", 0) if _comparison_mode else null)

# ─── Aba 3: Modelo 3D ───────────────────────────────────────────────────────

func _build_tab_model3d(parent: VBoxContainer) -> void:
	_add_section_header(parent, "🔧 DETALHES TÉCNICOS DO MODELO")
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(grid)

	_add_kv_row(grid, "Arquivo", _current_model_name)
	_add_kv_row(grid, "Caminho", _current_model_path)

	# Comparação de stats técnicos
	if _comparison_mode and not _unit_b_model_stats.is_empty():
		_add_kv_row(grid, "Malhas (A / B)", "%d / %d" % [_model_stats.get("mesh_count", 0), _unit_b_model_stats.get("mesh_count", 0)])
		_add_kv_row(grid, "Superfícies (A / B)", "%d / %d" % [_model_stats.get("surface_count", 0), _unit_b_model_stats.get("surface_count", 0)])
		_add_kv_row(grid, "Triângulos (A / B)", "%d / %d" % [_model_stats.get("triangle_count", 0), _unit_b_model_stats.get("triangle_count", 0)])
		_add_kv_row(grid, "Ossos (A / B)", "%d / %d" % [_model_stats.get("bone_count", 0), _unit_b_model_stats.get("bone_count", 0)])
		_add_kv_row(grid, "Sockets (A / B)", "%d / %d" % [_model_stats.get("socket_count", 0), _unit_b_model_stats.get("socket_count", 0)])
		_add_kv_row(grid, "Animações (A / B)", "%d / %d" % [_model_stats.get("animation_count", 0), _unit_b_model_stats.get("animation_count", 0)])
	else:
		_add_kv_row(grid, "Malhas (MeshInstance3D)", "%d" % _model_stats.get("mesh_count", 0))
		_add_kv_row(grid, "Superfícies", "%d" % _model_stats.get("surface_count", 0))
		_add_kv_row(grid, "Triângulos (estimado)", "%d" % _model_stats.get("triangle_count", 0))
		_add_kv_row(grid, "Ossos (Skeleton3D)", "%d" % _model_stats.get("bone_count", 0))
		_add_kv_row(grid, "Sockets/Acessórios", "%d" % _model_stats.get("socket_count", 0))
		_add_kv_row(grid, "Animações", "%d" % _model_stats.get("animation_count", 0))

	# Exportação
	if OS.is_debug_build():
		_add_section_header(parent, "💾 EXPORTAÇÃO (.glb)")
		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 10)
		parent.add_child(hbox)

		var btn_export: Button = Button.new()
		btn_export.text = "💾 Exportar .glb"
		btn_export.custom_minimum_size = Vector2(150, 40)
		btn_export.add_theme_font_size_override("font_size", 13)
		btn_export.pressed.connect(_on_export_glb.bind(_current_model_path, _current_model_name))
		hbox.add_child(btn_export)

		var lbl: Label = Label.new()
		lbl.text = "Exporta para res://models/units/ para uso no jogo"
		lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(lbl)
	else:
		_add_section_header(parent, "💾 EXPORTAÇÃO (.glb)")
		var lbl: Label = Label.new()
		lbl.text = "Opções de exportação disponíveis apenas em builds de desenvolvimento."
		lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		lbl.add_theme_font_size_override("font_size", 11)
		parent.add_child(lbl)

	# Hoplite Armor Tiers T1-T4 (T4.2) - apenas para unidades com tiers
	if _has_armor_tiers(_current_unit_data):
		_build_armor_tiers_section(parent)

# ─── Aba 4: Animações (T3.3 - Timeline) ─────────────────────────────────────

func _build_tab_animations(parent: VBoxContainer) -> void:
	var animations: Array = _model_stats.get("animations", [])

	if animations.size() == 0:
		var lbl: Label = Label.new()
		lbl.text = "Nenhuma animação disponível"
		lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		parent.add_child(lbl)
		return

	# AnimationTimeline custom control (T3.3)
	var timeline = AnimationTimeline.new()
	timeline.set_animations(animations)
	timeline.animation_play_requested.connect(animation_play_requested)
	timeline.animation_stop_requested.connect(animation_stop_requested)
	timeline.speed_changed.connect(_on_anim_speed_changed)
	timeline.loop_changed.connect(_on_anim_loop_toggled)
	timeline.custom_minimum_size = Vector2(0, 280)
	timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(timeline)

	# Guardar referência para comparação
	if _comparison_mode:
		timeline.set_comparison_animations(_unit_b_model_stats.get("animations", []))

# ─── Aba 5: Poder ───────────────────────────────────────────────────────────

func _build_tab_power(parent: VBoxContainer) -> void:
	var data: Dictionary = _current_unit_data
	var unit_kind: String = data.get("id", "")
	var role: String = data.get("role", data.get("category", ""))
	var pantheon: String = data.get("pantheon", "neutral")

	var power_name: String = "--"
	var power_desc: String = ""
	var power_cost: int = 0
	var power_cd: float = 0.0

	# 1. DivinePowerSystem
	if divine_power_system != null and divine_power_system.has_method("get_power_for_god"):
		var dp: Dictionary = divine_power_system.get_power_for_god(unit_kind)
		if not dp.is_empty():
			power_name = dp.get("name", dp.get("power_name", "Poder Divino"))
			power_desc = dp.get("desc", dp.get("power_desc", ""))
			power_cost = int(dp.get("cost", dp.get("favor_cost", 0)))
			power_cd = float(dp.get("cooldown", 0.0))

	# 2. OlympusUnitCatalog
	if power_name == "--" and olympus_unit_catalog != null and olympus_unit_catalog.has_method("get_unit_data"):
		var udata: Dictionary = olympus_unit_catalog.get_unit_data(unit_kind)
		if not udata.is_empty():
			var power: Dictionary = udata.get("divine_power", udata.get("power", {}))
			if not power.is_empty():
				power_name = power.get("name", "Poder Especial")
				power_desc = power.get("desc", "")
				power_cost = int(power.get("cost", 0))
				power_cd = float(power.get("cooldown", 0.0))

	# 3. Fallbacks por role
	if power_name == "--":
		if role == "divine":
			power_name = "Fúria Divina"
			power_desc = "Poder divino especial desta divindade da Era T5."
		elif role == "worker":
			power_name = "Trabalho Incansável"
			power_desc = "Coleta recursos e constrói edifícios."
		elif role in ["infantry", "archer", "cavalry"]:
			power_name = "Formação de Combate"
			power_desc = "Pode alternar entre formações (linha, caixa, dispersa) e posturas."

	var vbox: VBoxContainer = VBoxContainer.new()
	parent.add_child(vbox)

	var name_lbl: Label = Label.new()
	name_lbl.text = power_name
	name_lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	name_lbl.add_theme_font_size_override("font_size", 18)
	vbox.add_child(name_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = power_desc
	desc_lbl.add_theme_color_override("font_color", _theme_color("font_color"))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_lbl)

	if power_cost > 0:
		var cost_lbl: Label = Label.new()
		cost_lbl.text = "Custo: %d Favor | Cooldown: %.0fs" % [power_cost, power_cd]
		cost_lbl.add_theme_color_override("font_color", _theme_color("warning_color"))
		vbox.add_child(cost_lbl)

	# Comparação de poder
	if _comparison_mode and not _unit_b_data.is_empty():
		_add_section_header(parent, "⚖️ COMPARAÇÃO DE PODER")
		# TODO: buscar poder da unidade B e comparar

# ─── Aba 6: Voz ─────────────────────────────────────────────────────────────

func _build_tab_voice(parent: VBoxContainer) -> void:
	var data: Dictionary = _current_unit_data
	var role: String = data.get("role", data.get("category", ""))
	var pantheon: String = data.get("pantheon", "neutral")
	var unit_kind: String = data.get("id", "")

	var voice_text: String = _get_unidade_fala(unit_kind, role, pantheon)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)
	parent.add_child(hbox)

	var lbl: Label = Label.new()
	lbl.text = "“%s”" % voice_text
	lbl.add_theme_color_override("font_color", _theme_color("font_color"))
	lbl.add_theme_font_size_override("font_size", 16)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(lbl)

	var btn_play: Button = Button.new()
	btn_play.text = "🔊 Ouvir"
	btn_play.custom_minimum_size = Vector2(100, 40)
	btn_play.pressed.connect(_on_play_voice.bind(role, pantheon))
	hbox.add_child(btn_play)

	# Comparação de voz
	if _comparison_mode and not _unit_b_data.is_empty():
		var voice_b: String = _get_unidade_fala(_unit_b_data.get("id", ""), _unit_b_data.get("role", _unit_b_data.get("category", "")), _unit_b_data.get("pantheon", "neutral"))
		
		var sep: HSeparator = HSeparator.new()
		parent.add_child(sep)

		var comp_hbox: HBoxContainer = HBoxContainer.new()
		comp_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		comp_hbox.add_theme_constant_override("separation", 10)
		parent.add_child(comp_hbox)

		var lbl_a: Label = Label.new()
		lbl_a.text = "A: “%s”" % voice_text
		lbl_a.add_theme_color_override("font_color", _theme_color("font_color"))
		lbl_a.add_theme_font_size_override("font_size", 13)
		lbl_a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		comp_hbox.add_child(lbl_a)

		var lbl_b: Label = Label.new()
		lbl_b.text = "B: “%s”" % voice_b
		lbl_b.add_theme_color_override("font_color", _theme_color("font_color"))
		lbl_b.add_theme_font_size_override("font_size", 13)
		lbl_b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		comp_hbox.add_child(lbl_b)

# ─── Painel de Comparação (T3.4) ────────────────────────────────────────────

func _build_comparison_panel() -> void:
	if _unit_b_data.is_empty():
		return

	_comparison_panel = PanelContainer.new()
	_comparison_panel.theme_type_variation = "panel"
	_comparison_panel.anchors_preset = Control.PRESET_RIGHT_WIDE
	_comparison_panel.anchor_left = 1.0
	_comparison_panel.offset_left = -370
	_comparison_panel.offset_right = -10
	_comparison_panel.offset_top = 60
	_comparison_panel.offset_bottom = -10
	_comparison_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_comparison_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_main.add_child(_comparison_panel)

	var comp_vbox: VBoxContainer = VBoxContainer.new()
	_comparison_panel.add_child(comp_vbox)
	comp_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comp_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	comp_vbox.add_theme_constant_override("separation", 8)
	comp_vbox.add_theme_constant_override("margin_top", 12)
	comp_vbox.add_theme_constant_override("margin_bottom", 12)
	comp_vbox.add_theme_constant_override("margin_left", 12)
	comp_vbox.add_theme_constant_override("margin_right", 12)

	# Header comparação
	var header_hbox: HBoxContainer = HBoxContainer.new()
	comp_vbox.add_child(header_hbox)

	var lbl_comp: Label = Label.new()
	lbl_comp.text = "⚖️ COMPARAÇÃO: UNIDADE B"
	lbl_comp.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl_comp.add_theme_font_size_override("font_size", 16)
	header_hbox.add_child(lbl_comp)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hbox.add_child(spacer)

	var btn_close: Button = Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(32, 32)
	btn_close.pressed.connect(clear_comparison)
	header_hbox.add_child(btn_close)

	# Scroll para conteúdo
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	comp_vbox.add_child(scroll)

	var content: VBoxContainer = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	# Identidade B
	_add_section_header(content, "📋 IDENTIDADE B")
	var grid_b: GridContainer = GridContainer.new()
	grid_b.columns = 2
	grid_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(grid_b)

	_add_kv_row(grid_b, "Nome", _unit_b_data.get("display_name", _unit_b_data.get("id", "Desconhecido")))
	_add_kv_row(grid_b, "Panteão", _get_pantheon_display(_unit_b_data.get("pantheon", "neutral")))
	_add_kv_row(grid_b, "Categoria", _get_category_display(_unit_b_data.get("category", "—")))
	_add_kv_row(grid_b, "Papel", _get_role_display(_unit_b_data.get("role", _unit_b_data.get("unittype", "—"))))
	_add_kv_row(grid_b, "Era", "Era %d" % _unit_b_data.get("age", 1))

	# Diff Stats (T3.4)
	_add_section_header(content, "📊 DIFF DE STATS (A → B)")
	_build_diff_grid(content, _current_unit_data, _unit_b_data)

# ─── Diff Grid Helper ────────────────────────────────────────────────────────

func _build_diff_grid(parent: VBoxContainer, data_a: Dictionary, data_b: Dictionary) -> void:
	var diff_grid: GridContainer = GridContainer.new()
	diff_grid.columns = 4
	diff_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(diff_grid)

	# Headers
	var headers = ["Stat", "Unidade A", "Unidade B", "Diff"]
	for h in headers:
		var lbl: Label = Label.new()
		lbl.text = h
		lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		diff_grid.add_child(lbl)

	_diff_row(diff_grid, "HP Máximo", data_a.get("max_hp", 0), data_b.get("max_hp", 0))
	_diff_row(diff_grid, "População", data_a.get("population", 0), data_b.get("population", 0))
	_diff_row(diff_grid, "Velocidade", data_a.get("speed", 0), data_b.get("speed", 0))
	_diff_row(diff_grid, "LOS", data_a.get("los", 0), data_b.get("los", 0))
	_diff_row(diff_grid, "Tempo Treino", data_a.get("train_time", 0), data_b.get("train_time", 0))

	# Custos
	var cost_a = data_a.get("cost", {})
	var cost_b = data_b.get("cost", {})
	for res in ["food", "wood", "gold", "favor"]:
		_diff_row(diff_grid, res.capitalize(), cost_a.get(res, 0), cost_b.get(res, 0))

	# Armadura
	var armor_a = data_a.get("armor", {})
	var armor_b = data_b.get("armor", {})
	for arm in ["hack", "pierce", "crush"]:
		var va = armor_a.get(arm, 0.0) * 100
		var vb = armor_b.get(arm, 0.0) * 100
		_diff_row(diff_grid, "Armadura %s" % arm.capitalize(), va, vb, true)

func _diff_row(grid: GridContainer, label: String, val_a: float, val_b: float, p_is_percent: bool = false) -> void:
	var lbl: Label = Label.new()
	lbl.text = label
	lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grid.add_child(lbl)

	var lbl_a: Label = Label.new()
	lbl_a.text = ("%.0f%%" % val_a) if p_is_percent else ("%.1f" % val_a)
	lbl_a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_a.add_theme_font_size_override("font_size", 11)
	grid.add_child(lbl_a)

	var lbl_b: Label = Label.new()
	lbl_b.text = ("%.0f%%" % val_b) if p_is_percent else ("%.1f" % val_b)
	lbl_b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_b.add_theme_font_size_override("font_size", 11)
	grid.add_child(lbl_b)

	var diff = val_b - val_a
	var diff_pct = (diff / abs(val_a) * 100) if val_a != 0 else 0
	var diff_lbl: Label = Label.new()
	var prefix = "+" if diff > 0 else ""
	diff_lbl.text = "%s%.1f%s" % [prefix, diff, "%" if p_is_percent else ""]
	diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diff_lbl.add_theme_font_size_override("font_size", 11)
	if diff > 0:
		diff_lbl.add_theme_color_override("font_color", _theme_color("success_color"))
	elif diff < 0:
		diff_lbl.add_theme_color_override("font_color", _theme_color("error_color"))
	else:
		diff_lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	grid.add_child(diff_lbl)

# ─── Helpers UI ──────────────────────────────────────────────────────────────

func _add_section_header(parent: VBoxContainer, title: String) -> void:
	var hbox: HBoxContainer = HBoxContainer.new()
	parent.add_child(hbox)

	var line_left: Control = Control.new()
	line_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_left.custom_minimum_size = Vector2(0, 2)
	line_left.add_theme_stylebox_override("bg", _make_color_stylebox(_theme_color("accent_color")))
	hbox.add_child(line_left)

	var lbl: Label = Label.new()
	lbl.text = title
	lbl.add_theme_color_override("font_color", _theme_color("accent_color"))
	lbl.add_theme_font_size_override("font_size", 14)
	hbox.add_child(lbl)

	var line_right: Control = Control.new()
	line_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line_right.custom_minimum_size = Vector2(0, 2)
	line_right.add_theme_stylebox_override("bg", _make_color_stylebox(_theme_color("accent_color")))
	hbox.add_child(line_right)

func _make_color_stylebox(color: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = color
	sb.corner_radius_top_left = 1
	sb.corner_radius_top_right = 1
	sb.corner_radius_bottom_left = 1
	sb.corner_radius_bottom_right = 1
	return sb

func _add_kv_row(grid: GridContainer, key: String, value: String) -> void:
	var k: Label = Label.new()
	k.text = key
	k.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	k.add_theme_font_size_override("font_size", 11)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grid.add_child(k)

	var v: Label = Label.new()
	v.text = value
	v.add_theme_color_override("font_color", _theme_color("font_color"))
	v.add_theme_font_size_override("font_size", 11)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	grid.add_child(v)

func _add_hp_comparison(grid: GridContainer, data_a: Dictionary, data_b: Dictionary) -> void:
	var hp_a = data_a.get("max_hp", 0)
	var hp_b = data_b.get("max_hp", 0)
	var diff = hp_b - hp_a

	var k: Label = Label.new()
	k.text = "HP Máximo"
	k.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	k.add_theme_font_size_override("font_size", 11)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grid.add_child(k)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	grid.add_child(hbox)

	var lbl_a: Label = Label.new()
	lbl_a.text = "A: %.0f" % hp_a
	lbl_a.add_theme_color_override("font_color", _theme_color("font_color"))
	lbl_a.add_theme_font_size_override("font_size", 11)
	hbox.add_child(lbl_a)

	var lbl_b: Label = Label.new()
	lbl_b.text = "B: %.0f" % hp_b
	lbl_b.add_theme_color_override("font_color", _theme_color("font_color"))
	lbl_b.add_theme_font_size_override("font_size", 11)
	hbox.add_child(lbl_b)

	var diff_lbl: Label = Label.new()
	var prefix = "" if diff <= 0 else "+"
	diff_lbl.text = "%s%.0f" % [prefix, diff]
	diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diff_lbl.add_theme_font_size_override("font_size", 11)
	if diff > 0:
		diff_lbl.add_theme_color_override("font_color", _theme_color("success_color"))
	elif diff < 0:
		diff_lbl.add_theme_color_override("font_color", _theme_color("error_color"))
	else:
		diff_lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	hbox.add_child(diff_lbl)

func _add_armor_card(parent: HBoxContainer, label: String, value: float, p_compare_val: Variant = null) -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = label
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl.add_theme_font_size_override("font_size", 11)
	vbox.add_child(lbl)

	var val: Label = Label.new()
	val.text = "%.0f%%" % value
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.add_theme_font_size_override("font_size", 20)
	val.add_theme_color_override("font_color", _get_armor_color(value))
	vbox.add_child(val)

	if p_compare_val != null:
		var diff = p_compare_val - value
		var diff_lbl: Label = Label.new()
		var prefix = "" if diff <= 0 else "+"
		diff_lbl.text = "%s%.0f%%" % [prefix, diff]
		diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		diff_lbl.add_theme_font_size_override("font_size", 10)
		if diff > 0:
			diff_lbl.add_theme_color_override("font_color", _theme_color("success_color"))
		elif diff < 0:
			diff_lbl.add_theme_color_override("font_color", _theme_color("error_color"))
		else:
			diff_lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		vbox.add_child(diff_lbl)

func _get_armor_color(value: float) -> Color:
	if value >= 70:
		return _theme_color("error_color")
	elif value >= 40:
		return _theme_color("warning_color")
	else:
		return _theme_color("success_color")

func _add_cost_cell(parent: GridContainer, icon: String, label: String, value: float, p_compare_val: Variant = null) -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	parent.add_child(vbox)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	var ico: Label = Label.new()
	ico.text = icon
	ico.add_theme_font_size_override("font_size", 16)
	hbox.add_child(ico)

	var lbl: Label = Label.new()
	lbl.text = label
	lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	lbl.add_theme_font_size_override("font_size", 10)
	hbox.add_child(lbl)

	var val: Label = Label.new()
	val.text = "%d" % value
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.add_theme_font_size_override("font_size", 16)
	val.add_theme_color_override("font_color", _theme_color("accent_color"))
	vbox.add_child(val)

	if p_compare_val != null:
		var diff = p_compare_val - value
		var diff_lbl: Label = Label.new()
		var prefix = "" if diff <= 0 else "+"
		diff_lbl.text = "%s%d" % [prefix, diff]
		diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		diff_lbl.add_theme_font_size_override("font_size", 10)
		if diff > 0:
			diff_lbl.add_theme_color_override("font_color", _theme_color("success_color"))
		elif diff < 0:
			diff_lbl.add_theme_color_override("font_color", _theme_color("error_color"))
		else:
			diff_lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
		vbox.add_child(diff_lbl)

func _show_placeholder() -> void:
	if vbox_main == null:
		return
	var lbl: Label = Label.new()
	lbl.text = "Selecione uma unidade na lista para ver detalhes"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.custom_minimum_size = Vector2(0, 200)
	lbl.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	vbox_main.add_child(lbl)

# ─── Callbacks ───────────────────────────────────────────────────────────────

func _on_anim_button_pressed(anim_name: String) -> void:
	animation_play_requested.emit(anim_name)

func _on_play_voice(role: String, pantheon: String) -> void:
	voice_play_requested.emit(role, pantheon)

func _on_export_glb(model_path: String, model_name: String) -> void:
	export_glb_requested.emit(model_path, model_name)

func _clear_anim_buttons() -> void:
	for btn in _anim_buttons:
		if is_instance_valid(btn):
			btn.queue_free()
	_anim_buttons.clear()
	_anim_playing_index = -1

func _on_anim_speed_changed(speed: float) -> void:
	_anim_speed = speed

func _on_anim_loop_toggled(toggled: bool) -> void:
	_anim_loop = toggled

# ─── Helpers de Dados ────────────────────────────────────────────────────────

func _get_pantheon_display(pantheon: String) -> String:
	var map: Dictionary = {
		"greek": "⚡ Gregos",
		"egyptian": "☀️ Egípcios",
		"norse": "❄️ Nórdicos",
		"atlantean": "🌊 Atlantes",
		"chinese": "🐉 Chineses",
		"neutral": "⚪ Neutro"
	}
	return map.get(pantheon, pantheon.capitalize())

func _get_category_display(cat: String) -> String:
	var map: Dictionary = {
		"aldeao": "👨‍🌾 Aldeão",
		"unidade_militar": "🗡️ Militar",
		"unidade_mitica": "🏛️ Mítica",
		"heroi": "⭐ Herói",
		"deus_maior": "⚡ Deus Maior (T5)",
		"construcao": "🏗️ Construção",
		"support": "🔧 Suporte",
		"building": "🏗️ Construção"
	}
	return map.get(cat, cat.replace("_", " ").capitalize())

func _get_role_display(role: String) -> String:
	var map: Dictionary = {
		"worker": "👷 Trabalhador",
		"infantry": "🛡️ Infantaria",
		"archer": "🏹 Arqueiro",
		"cavalry": "🐎 Cavalaria",
		"siege": "🏰 Cerco",
		"mythic": "🏛️ Mítica",
		"hero": "⭐ Herói",
		"divine": "⚡ Divindade",
		"building": "🏗️ Construção",
		"ship": "⛵ Navio"
	}
	return map.get(role, role.capitalize())

func _get_combat_class(unittypes: Array, role: String) -> String:
	for ut in unittypes:
		if ut in ["AbstractInfantry", "Infantry"]:
			return "infantry"
		if ut in ["AbstractArcher", "Archer", "Ranged"]:
			return "archer"
		if ut in ["AbstractCavalry", "Cavalry", "Mounted"]:
			return "cavalry"
		if ut in ["Hero", "AbstractHero"]:
			return "hero"
		if ut in ["MythUnit", "AbstractMythUnit"]:
			return "mythic"
		if ut in ["AbstractSiegeWeapon", "SiegeWeapon"]:
			return "siege"
		if ut in ["Building", "AbstractBuilding"]:
			return "building"
		if ut in ["AbstractVillager", "Villager", "Worker"]:
			return "worker"

	if role == "worker" or role == "aldeao":
		return "worker"
	elif role == "infantry":
		return "infantry"
	elif role == "archer":
		return "archer"
	elif role == "cavalry":
		return "cavalry"
	elif role == "siege":
		return "siege"
	elif role == "mythic":
		return "mythic"
	elif role == "hero" or role == "divine":
		return "hero"
	elif role == "building":
		return "building"
	return "infantry"

func _get_class_display(p_class_name: String) -> String:
	var map: Dictionary = {
		"infantry": "🛡️ Infantaria",
		"archer": "🏹 Arqueiros",
		"cavalry": "🐎 Cavalaria",
		"hero": "⭐ Heróis",
		"mythic": "🏛️ Unidades Míticas",
		"siege": "🏰 Cerco",
		"building": "🏗️ Construções",
		"worker": "👷 Aldeões"
	}
	return map.get(p_class_name, p_class_name.capitalize())

func _get_unidade_fala(unit_kind: String, role: String, pantheon_id: String) -> String:
	var falas: Dictionary = {
		"greek": {
			"worker": "Por ordem do Olimpo!",
			"infantry": "Pela Grécia!",
			"archer": "Apolo guia minha flecha!",
			"cavalry": "Cavalaria, avançar!",
			"mythic": "Pelo poder dos deuses!",
			"hero": "Pela glória de Zeus!",
			"divine": "O Olimpo está com vocês!",
			"building": "Erguendo monumentos à glória de Zeus.",
		},
		"egyptian": {
			"worker": "Pela fértil terra do Nilo!",
			"infantry": "Pelo faraó e por Rá!",
			"archer": "Set guia meu arco!",
			"cavalry": "Pelos deuses do Egito!",
			"mythic": "Pelo submundo e pela magia!",
			"hero": "A luz do sol nos guia!",
			"divine": "Rá ilumina nosso caminho!",
			"building": "Erguendo monumentos eternos ao deus sol.",
		},
		"norse": {
			"worker": "Por Asgard!",
			"infantry": "Pelo martelo de Thor!",
			"archer": "O alvo não escapa!",
			"cavalry": "Cavalguem para Valhalla!",
			"mythic": "Pelo destino dos Nibelungos!",
			"hero": "Os deuses nos observam!",
			"divine": "Odin nos abençoa!",
			"building": "Erguer salões dignos de Valhalla.",
		},
		"atlantean": {
			"worker": "Pelo tempo e pela maré!",
			"infantry": "Por Atlântida!",
			"archer": "A precisão dos atlantes!",
			"cavalry": "Cavalgamos as ondas!",
			"mythic": "Pelo poder dos titãs!",
			"hero": "O tempo está do nosso lado!",
			"divine": "Cronos nos guia!",
			"building": "Erguendo estruturas de cristal oricalco.",
		},
		"chinese": {
			"worker": "Pelo império do meio!",
			"infantry": "Pelo imperador celeste!",
			"archer": "A flecha encontra o caminho!",
			"cavalry": "Cavalaria celestial, avançar!",
			"mythic": "Pela harmonia dos trigramas!",
			"hero": "O dragão nos abençoa!",
			"divine": "O Tao flui através de nós!",
			"building": "Erguendo pagodes de jade e carmesim.",
		},
	}
	var p_falas: Dictionary = falas.get(pantheon_id, falas["greek"])
	return p_falas.get(role, "Pelo Olimpo!")

# ─── Hoplite Armor Tiers (T4.2) ──────────────────────────────────────────────

func _has_armor_tiers(unit_data: Dictionary) -> bool:
	var unit_id: String = unit_data.get("id", "")
	# Hoplite e outras unidades com upgrades visuais
	var tier_units: Array = ["hoplite", "murmillo", "fanatic", "musketeer"]
	return tier_units.has(unit_id)

func _build_armor_tiers_section(parent: VBoxContainer) -> void:
	_add_section_header(parent, "⚔️ HOPOLITE ARMOR TIERS (T1→T4)")
	
	var unit_id: String = _current_unit_data.get("id", "")
	var tiers: Dictionary = _get_armor_tier_data(unit_id)
	
	if tiers.is_empty():
		return
	
	var tier_order: Array = ["T1", "T2", "T3", "T4"]
	var tier_names: Dictionary = {
		"T1": "T1 - Base (Bronze)",
		"T2": "T2 - Bronze Reforçado", 
		"T3": "T3 - Ferro",
		"T4": "T4 - Aço/Mítico"
	}
	var tier_colors: Dictionary = {
		"T1": Color(0.8, 0.5, 0.2),   # Bronze
		"T2": Color(0.85, 0.65, 0.15), # Bronze brilhante
		"T3": Color(0.6, 0.6, 0.65),   # Ferro
		"T4": Color(0.7, 0.85, 1.0)    # Aço/Mítico
	}
	
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(grid)
	
	for tier in tier_order:
		if tiers.has(tier):
			_build_tier_card(grid, tier, tier_names[tier], tiers[tier], tier_colors[tier])

func _get_armor_tier_data(unit_id: String) -> Dictionary:
	# Dados baseados no AoM original para Hoplite
	if unit_id == "hoplite":
		return {
			"T1": {
				"hp": 115,
				"hack_armor": 0.15,
				"pierce_armor": 0.10,
				"crush_armor": 0.05,
				"speed": 3.5,
				"cost": {"food": 50, "wood": 25, "gold": 0, "favor": 0},
				"upgrade_cost": {"food": 0, "wood": 0, "gold": 0, "favor": 0},
				"description": "Hoplite básico com armadura de bronze."
			},
			"T2": {
				"hp": 140,
				"hack_armor": 0.25,
				"pierce_armor": 0.15,
				"crush_armor": 0.10,
				"speed": 3.5,
				"cost": {"food": 60, "wood": 30, "gold": 10, "favor": 0},
				"upgrade_cost": {"food": 100, "wood": 50, "gold": 0, "favor": 0},
				"description": "Armadura de bronze reforçada, melhor proteção contra corte."
			},
			"T3": {
				"hp": 170,
				"hack_armor": 0.35,
				"pierce_armor": 0.20,
				"crush_armor": 0.15,
				"speed": 3.5,
				"cost": {"food": 70, "wood": 35, "gold": 20, "favor": 0},
				"upgrade_cost": {"food": 200, "wood": 100, "gold": 50, "favor": 0},
				"description": "Armadura de ferro, resistência significativamente maior."
			},
			"T4": {
				"hp": 210,
				"hack_armor": 0.50,
				"pierce_armor": 0.30,
				"crush_armor": 0.25,
				"speed": 3.5,
				"cost": {"food": 80, "wood": 40, "gold": 40, "favor": 10},
				"upgrade_cost": {"food": 400, "wood": 200, "gold": 100, "favor": 50},
				"description": "Armadura de aço/mítica com runas brilhantes, proteção máxima."
			}
		}
	elif unit_id == "murmillo":
		return {
			"T1": {"hp": 130, "hack_armor": 0.20, "pierce_armor": 0.15, "crush_armor": 0.10, "speed": 3.5, "cost": {"food": 55, "wood": 20, "gold": 10, "favor": 0}, "description": "Murmillo base."},
			"T2": {"hp": 160, "hack_armor": 0.30, "pierce_armor": 0.20, "crush_armor": 0.15, "speed": 3.5, "cost": {"food": 65, "wood": 25, "gold": 15, "favor": 0}, "description": "Armadura aprimorada."},
			"T3": {"hp": 195, "hack_armor": 0.40, "pierce_armor": 0.25, "crush_armor": 0.20, "speed": 3.5, "cost": {"food": 75, "wood": 30, "gold": 25, "favor": 0}, "description": "Armadura de ferro."},
			"T4": {"hp": 235, "hack_armor": 0.55, "pierce_armor": 0.35, "crush_armor": 0.30, "speed": 3.5, "cost": {"food": 85, "wood": 35, "gold": 45, "favor": 15}, "description": "Armadura mítica atlante."}
		}
	return {}

func _build_tier_card(parent: GridContainer, tier_id: String, tier_name: String, tier_data: Dictionary, tier_color: Color) -> void:
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(vbox)
	
	# Header do tier
	var header: HBoxContainer = HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(header)
	
	var lbl_tier: Label = Label.new()
	lbl_tier.text = tier_name
	lbl_tier.add_theme_color_override("font_color", tier_color)
	lbl_tier.add_theme_font_size_override("font_size", 12)
	header.add_child(lbl_tier)
	
	# Separador colorido
	var sep: HSeparator = HSeparator.new()
	sep.add_theme_color_override("separator_color", tier_color)
	vbox.add_child(sep)
	
	# Stats grid
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(grid)
	
	_add_kv_row(grid, "HP", "%.0f" % tier_data.get("hp", 0))
	_add_kv_row(grid, "Hack Armor", "%.0f%%" % (tier_data.get("hack_armor", 0.0) * 100))
	_add_kv_row(grid, "Pierce Armor", "%.0f%%" % (tier_data.get("pierce_armor", 0.0) * 100))
	_add_kv_row(grid, "Crush Armor", "%.0f%%" % (tier_data.get("crush_armor", 0.0) * 100))
	_add_kv_row(grid, "Velocidade", "%.1f" % tier_data.get("speed", 0))
	
	# Custo
	var cost = tier_data.get("cost", {})
	var cost_str: String = ""
	if cost.get("food", 0) > 0: cost_str += "🌾%d " % cost.food
	if cost.get("wood", 0) > 0: cost_str += "🪵%d " % cost.wood
	if cost.get("gold", 0) > 0: cost_str += "🪙%d " % cost.gold
	if cost.get("favor", 0) > 0: cost_str += "✨%d " % cost.favor
	_add_kv_row(grid, "Custo", cost_str.strip_edges())
	
	# Custo de upgrade
	var upgrade_cost = tier_data.get("upgrade_cost", {})
	if not upgrade_cost.is_empty():
		var up_str: String = ""
		if upgrade_cost.get("food", 0) > 0: up_str += "🌾%d " % upgrade_cost.food
		if upgrade_cost.get("wood", 0) > 0: up_str += "🪵%d " % upgrade_cost.wood
		if upgrade_cost.get("gold", 0) > 0: up_str += "🪙%d " % upgrade_cost.gold
		if upgrade_cost.get("favor", 0) > 0: up_str += "✨%d " % upgrade_cost.favor
		_add_kv_row(grid, "Upgrade", up_str.strip_edges())
	
	# Descrição
	var desc: Label = Label.new()
	desc.text = tier_data.get("description", "")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", _theme_color("font_disabled_color"))
	desc.add_theme_font_size_override("font_size", 10)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.custom_minimum_size = Vector2(120, 0)
	vbox.add_child(desc)
	
	# Botão aplicar tier (visual no stage3d)
	var btn_apply: Button = Button.new()
	btn_apply.text = "👁️ Visualizar"
	btn_apply.custom_minimum_size = Vector2(100, 32)
	btn_apply.pressed.connect(_apply_armor_tier.bind(tier_id))
	vbox.add_child(btn_apply)

func _apply_armor_tier(tier_id: String) -> void:
	# Solicitar ao Stage3D para trocar material/mesh do modelo atual
	var vp := get_viewport()
	if vp != null and "canvas_layer" in vp and vp.get("canvas_layer"):
		var stage = vp.get("canvas_layer").get_node_or_null("Stage3D")
		if stage and stage.has_method("set_armor_tier"):
			stage.call("set_armor_tier", tier_id)

# ─── Custom Controls Internos ────────────────────────────────────────────────

class TriangleDiagram extends Control:
	func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
		if has_theme_color(p_name):
			return get_theme_color(p_name)
		return p_fallback

	## Triângulo visual animado: Infantaria → Arqueiro → Cavalaria → Infantaria
	## Vértice da classe atual pulsa com glow dourado
	
	var _combat_class: String = "infantry"
	var _rotation: float = 0.0
	var _pulse_phase: float = 0.0
	var _hover_vertex: int = -1
	
	var _triangle_data: Dictionary = {
		"infantry": {"counters": ["cavalry"], "vulnerable": ["archer"], "pos": 0, "color": Color(0.3, 0.7, 1.0), "icon": "🛡️"},
		"archer": {"counters": ["infantry"], "vulnerable": ["cavalry"], "pos": 1, "color": Color(1.0, 0.7, 0.3), "icon": "🏹"},
		"cavalry": {"counters": ["archer"], "vulnerable": ["infantry"], "pos": 2, "color": Color(0.7, 1.0, 0.3), "icon": "🐎"},
	}
	
	# Multiplicadores reais do AoM
	var _multipliers: Dictionary = {
		"infantry": {"cavalry": 2.0, "archer": 0.5},
		"archer": {"infantry": 1.5, "cavalry": 0.5},
		"cavalry": {"archer": 2.0, "infantry": 0.5},
	}
	
	func set_combat_class(p_class: String) -> void:
		_combat_class = p_class
		queue_redraw()
	
	func _ready() -> void:
		set_process(true)
		set_process_input(true)
		custom_minimum_size = Vector2(200, 200)
	
	func _process(delta: float) -> void:
		_rotation += delta * 0.3  # Rotação lenta idle
		_pulse_phase += delta * 3.0
		queue_redraw()
	
	func _draw() -> void:
		var size = get_rect().size
		var center = size * 0.5
		var radius = min(size.x, size.y) * 0.35
		
		# Triângulo base rotacionado
		var vertices: Array[Vector2] = []
		for i in range(3):
			var angle = _rotation + i * (TAU / 3.0) - PI / 2.0
			vertices.append(center + Vector2(cos(angle), sin(angle)) * radius)
		
		# Desenhar setas de contador (counter-clockwise: Inf → Cav → Arq → Inf)
		var arrow_color = _theme_color("accent_color", Color(0.83, 0.69, 0.22))
		for i in range(3):
			var next_i = (i + 1) % 3
			var mid = (vertices[i] + vertices[next_i]) * 0.5
			var dir = (vertices[next_i] - vertices[i]).normalized()
			var perp = Vector2(-dir.y, dir.x) * 15
			draw_line(vertices[i] + perp, vertices[next_i] + perp, arrow_color, 2.0, true)
			# Cabeça da seta
			var arrow_head = vertices[next_i] + perp - dir * 10 + perp * 0.5
			draw_line(arrow_head, vertices[next_i] + perp, arrow_color, 2.0, true)
			draw_line(arrow_head, vertices[next_i] + perp - perp, arrow_color, 2.0, true)
		
		# Vértices
		for i in range(3):
			var vertex_class = _get_class_from_pos(i)
			var data = _triangle_data[vertex_class]
			var pos = vertices[i]
			var is_current = (vertex_class == _combat_class)
			var is_hover = (i == _hover_vertex)
			
			# Pulso para classe atual
			var scale = 1.0
			if is_current:
				scale = 1.0 + sin(_pulse_phase) * 0.15
			elif is_hover:
				scale = 1.2
			
			var r = radius * 0.28 * scale
			
			# Glow para classe atual
			if is_current:
				var glow_r = r * 1.8
				var glow_col = data.color
				glow_col.a = 0.3
				draw_circle(pos, glow_r, glow_col)
			
			# Círculo principal
			var bg_color = data.color
			if is_hover:
				bg_color = bg_color.lerp(Color(1, 1, 1), 0.3)
			draw_circle(pos, r, bg_color)
			
			# Borda
			var border_col = _theme_color("accent_color", Color(0.83, 0.69, 0.22))
			if is_current:
				border_col = Color(1, 0.95, 0.5)
			draw_circle(pos, r, border_col, false, 3.0)
			
			# Ícone/label
			var font = get_theme_font("font") if has_theme_font("font") else null
			var icon_text = data.icon
			if font:
				draw_string(font, pos - Vector2(8, 8), icon_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1))
		
		# Label da classe atual no centro
		var center_font = get_theme_font("font") if has_theme_font("font") else null
		if center_font:
			var display_class_name = _get_class_display(_combat_class)
			draw_string(center_font, center - Vector2(60, -4), display_class_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, _theme_color("accent_color"))
	
	func _get_class_from_pos(pos: int) -> String:
		match pos:
			0: return "infantry"
			1: return "archer"
			2: return "cavalry"
		return "infantry"
	
	func _get_class_display(p_class_name: String) -> String:
		var map: Dictionary = {
			"infantry": "🛡️ Infantaria",
			"archer": "🏹 Arqueiros",
			"cavalry": "🐎 Cavalaria",
		}
		return map.get(p_class_name, p_class_name.capitalize())
	
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mouse_pos = event.position
			var size = get_rect().size
			var center = size * 0.5
			var radius = min(size.x, size.y) * 0.35
			
			var found = -1
			for i in range(3):
				var angle = _rotation + i * (TAU / 3.0) - PI / 2.0
				var vertex_pos = center + Vector2(cos(angle), sin(angle)) * radius
				if mouse_pos.distance_to(vertex_pos) < radius * 0.5:
					found = i
					break
			
			if found != _hover_vertex:
				_hover_vertex = found
				queue_redraw()
				
				# Tooltip
				if found >= 0:
					var vertex_class = _get_class_from_pos(found)
					var data = _triangle_data[vertex_class]
					var mult = _multipliers[vertex_class]
					var tooltip = "%s:\n" % _get_class_display(vertex_class)
					for target in mult:
						var mult_val = mult[target]
						tooltip += "  ×%.1f vs %s\n" % [mult_val, _get_class_display(target)]
					set_tooltip_text(tooltip)
				else:
					set_tooltip_text("")

class AnimationTimeline extends Control:
	func _theme_color(p_name: String, p_fallback: Color = Color(1, 1, 1)) -> Color:
		if has_theme_color(p_name):
			return get_theme_color(p_name)
		return p_fallback

	## Timeline de animação com scrubber, marcadores, loop region, blending
	
	signal animation_play_requested(anim_name: String)
	signal animation_stop_requested
	signal speed_changed(speed: float)
	signal loop_changed(enabled: bool)
	
	var _animations: Array = []
	var _comparison_animations: Array = []
	var _current_anim: String = ""
	var _playing: bool = false
	var _progress: float = 0.0
	var _speed: float = 1.0
	var _loop: bool = false
	var _loop_start: float = 0.0
	var _loop_end: float = 1.0
	var _dragging_scrubber: bool = false
	var _dragging_loop_start: bool = false
	var _dragging_loop_end: bool = false
	var _markers: Array[Dictionary] = []  # {time, type, color, label}
	
	func set_animations(p_animations: Array) -> void:
		_animations = p_animations
		if _animations.size() > 0 and _current_anim == "":
			_current_anim = _animations[0]
		queue_redraw()
	
	func set_comparison_animations(p_animations: Array) -> void:
		_comparison_animations = p_animations
		queue_redraw()
	
	func _ready() -> void:
		set_process(true)
		set_process_input(true)
		custom_minimum_size = Vector2(300, 280)
	
	func _process(delta: float) -> void:
		if _playing:
			_progress += delta * _speed
			if _progress >= _loop_end:
				if _loop:
					_progress = _loop_start
				else:
					_progress = _loop_end
					_playing = false
			queue_redraw()
	
	func _draw() -> void:
		var size = get_rect().size
		var padding = 20
		var track_y = size.y * 0.3
		var track_h = 6
		var track_w = size.x - padding * 2
		var track_x = padding
		
		# Background track
		var bg_color = _theme_color("panel_bg_color", Color(0.1, 0.1, 0.15))
		draw_rect(Rect2(track_x, track_y - track_h/2, track_w, track_h), bg_color)
		
		# Loop region highlight
		if _loop:
			var loop_x = track_x + _loop_start * track_w
			var loop_w = (_loop_end - _loop_start) * track_w
			var loop_color = _theme_color("accent_color", Color(0.83, 0.69, 0.22))
			loop_color.a = 0.2
			draw_rect(Rect2(loop_x, track_y - 20, loop_w, 40), loop_color)
		
		# Comparison track (ghost)
		if _comparison_animations.size() > 0:
			var comp_color = _theme_color("font_disabled_color", Color(0.5, 0.5, 0.6))
			comp_color.a = 0.3
			draw_rect(Rect2(track_x, track_y - track_h/2, track_w, track_h), comp_color)
		
		# Main track fill (progress)
		var prog_color = _theme_color("accent_color", Color(0.83, 0.69, 0.22))
		var prog_x = track_x + clamp(_progress, 0.0, 1.0) * track_w
		draw_rect(Rect2(track_x, track_y - track_h/2, prog_x - track_x, track_h), prog_color)
		
		# Markers
		var font = get_theme_font("font") if has_theme_font("font") else null
		for marker in _markers:
			var mx = track_x + marker.time * track_w
			draw_line(Vector2(mx, track_y - 15), Vector2(mx, track_y + 15), marker.color, 2.0)
			if font and marker.label != "":
				draw_string(font, Vector2(mx + 2, track_y - 20), marker.label, marker.color, 10)
		
		# Scrubber handle
		var scrub_x = track_x + clamp(_progress, 0.0, 1.0) * track_w
		var handle_r = 10
		if _dragging_scrubber:
			handle_r = 14
		draw_circle(Vector2(scrub_x, track_y), handle_r, prog_color)
		draw_circle(Vector2(scrub_x, track_y), handle_r, Color(1, 1, 1), false, 2.0)
		
		# Loop handles
		if _loop:
			var ls_x = track_x + _loop_start * track_w
			var le_x = track_x + _loop_end * track_w
			draw_circle(Vector2(ls_x, track_y), 8, _theme_color("success_color", Color(0.34, 0.77, 0.36)))
			draw_circle(Vector2(le_x, track_y), 8, _theme_color("error_color", Color(0.94, 0.27, 0.27)))
		
		# Current animation name
		if font and _current_anim != "":
			draw_string(font, Vector2(padding, track_y - 40), "▶ %s" % _current_anim, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, _theme_color("font_color"))
		
		# Speed & Loop indicators
		if font:
			draw_string(font, Vector2(size.x - 150, track_y - 40), "Speed: %.1fx" % _speed, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, _theme_color("font_disabled_color"))
			draw_string(font, Vector2(size.x - 150, track_y - 25), "Loop: %s" % ("ON" if _loop else "OFF"), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, _theme_color("font_disabled_color"))
	
	func _gui_input(event: InputEvent) -> void:
		var size = get_rect().size
		var padding = 20
		var track_y = size.y * 0.3
		var track_w = size.x - padding * 2
		var track_x = padding
		
		if event is InputEventMouseButton:
			var mp = event.position
			var scrub_x = track_x + clamp(_progress, 0.0, 1.0) * track_w
			
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				# Scrubber
				if abs(mp.x - scrub_x) < 20 and abs(mp.y - track_y) < 20:
					_dragging_scrubber = true
					_progress = clamp((mp.x - track_x) / track_w, 0.0, 1.0)
					queue_redraw()
					return
				
				# Loop handles
				if _loop:
					var ls_x = track_x + _loop_start * track_w
					var le_x = track_x + _loop_end * track_w
					if abs(mp.x - ls_x) < 15 and abs(mp.y - track_y) < 20:
						_dragging_loop_start = true
						return
					if abs(mp.x - le_x) < 15 and abs(mp.y - track_y) < 20:
						_dragging_loop_end = true
						return
			
			elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
				_dragging_scrubber = false
				_dragging_loop_start = false
				_dragging_loop_end = false
				
				# Click on track to play/pause
				if mp.y > track_y - 30 and mp.y < track_y + 30 and mp.x > track_x and mp.x < track_x + track_w:
					if _current_anim != "":
						if _playing and _current_anim == _animations[0]:  # Simplified
							_playing = false
							animation_stop_requested.emit()
						else:
							_playing = true
							animation_play_requested.emit(_current_anim)
		
		elif event is InputEventMouseMotion:
			if _dragging_scrubber:
				_progress = clamp((event.position.x - track_x) / track_w, 0.0, 1.0)
				queue_redraw()
			elif _dragging_loop_start:
				_loop_start = clamp((event.position.x - track_x) / track_w, 0.0, _loop_end - 0.05)
				queue_redraw()
			elif _dragging_loop_end:
				_loop_end = clamp((event.position.x - track_x) / track_w, _loop_start + 0.05, 1.0)
				queue_redraw()
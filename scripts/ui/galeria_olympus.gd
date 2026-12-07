class_name GaleriaOlympus
extends CanvasLayer

## ============================================================================
## Galeria Olympus — Galeria 3D nativa (REFACTORADA - componentes modulares)
## Fase 1&2: Theme responsivo, SubViewport adaptativo, controles de câmera,
## bússola, gamepad, auto-orbit inteligente.
## Fase 3: Abas, Triângulo Visual, Animation Timeline, Modo Comparação
## ============================================================================

signal gallery_closed
signal model_loaded(model_path: String, model_name: String)
signal biome_changed(biome_id: String)

# ─── Referências aos Componentes (nós da cena, tipados como Node genérico) ───
@onready var stage_3d: SubViewportContainer = %Stage3D
@onready var model_loader_node: Node = %ModelLoader
@onready var filter_bar: Node = %FilterBar
@onready var detail_panel: Node = %DetailPanel

# ─── Referências UI ──────────────────────────────────────────────────────────
@onready var _panel_overlay: Control = %PanelOverlay
@onready var _lbl_loading: Label = %LblLoading
@onready var _panel_sem_modelo: Control = %PanelSemModelo
@onready var _lbl_sem_modelo: Label = %LblSemModelo
@onready var _btn_voltar: Button = %BtnVoltar

# ─── Estado ──────────────────────────────────────────────────────────────────
var _current_unit_data: Dictionary = {}
var _current_model_path: String = ""
var _current_model_name: String = ""
var _is_loading: bool = false

# Comparação (T3.4)
var _comparison_mode: bool = false
var _unit_b_data: Dictionary = {}
var _unit_b_model_path: String = ""
var _unit_b_model_name: String = ""
var _unit_b_loading: bool = false

# Cache do ModelLoader (objeto genérico, verifica métodos dinamicamentamente)
var _model_loader: Object = null

# ─── Helpers de acesso a métodos dinâmicos ───────────────────────────────────

func _call_method(obj: Object, method: String, args: Array = []) -> Variant:
	if obj == null:
		return null
	if obj.has_method(method):
		return obj.call(method, args)
	push_warning("[GaleriaOlympus] Objeto não tem método: %s" % method)
	return null

func _get_model_loader() -> Object:
	if model_loader_node != null and model_loader_node.has_method("load_model_async"):
		return model_loader_node
	# Fallback: instanciar via script
	var script: Script = load("res://scripts/ui/galeria_model_loader.gd")
	if script != null:
		var inst: Object = script.new()
		if inst.has_method("load_model_async"):
			return inst
	push_error("[GaleriaOlympus] Falha ao obter GaleriaModelLoader")
	return null

# ─── Inicialização ───────────────────────────────────────────────────────────

func _ready() -> void:
	_apply_gallery_theme()
	_model_loader = _get_model_loader()
	_connect_signals()
	if _btn_voltar != null:
		_btn_voltar.pressed.connect(_on_voltar)
	_build_battle_sim_bar()
	if detail_panel != null:
		detail_panel.call("clear")
		detail_panel.visible = false
	if stage_3d != null and stage_3d.has_signal("details_toggled"):
		stage_3d.connect("details_toggled", func() -> void:
			if detail_panel != null:
				detail_panel.visible = not detail_panel.visible
		)
	if _panel_overlay != null:
		_panel_overlay.visible = false
	if _panel_sem_modelo != null:
		_panel_sem_modelo.visible = false
	if stage_3d != null:
		stage_3d.call("set_camera_focus_mode", false)
	
	# Layout Responsivo (T5.3)
	_update_responsive_layout()
	get_viewport().size_changed.connect(_update_responsive_layout)

# ─── Layout Responsivo (T5.3) ────────────────────────────────────────────────

var _current_layout: String = "tablet"  # phone, tablet, landscape

func _update_responsive_layout() -> void:
	var vp = get_viewport()
	var vp_size = vp.get_visible_rect().size if vp else Vector2(1280, 720)
	var width = vp_size.x
	var height = vp_size.y
	var is_landscape = width > height
	
	var new_layout: String
	if is_landscape:
		new_layout = "landscape"
	elif width < 600:
		new_layout = "phone"
	else:
		new_layout = "tablet"
	
	if new_layout != _current_layout:
		_current_layout = new_layout
		_apply_layout(new_layout, vp_size)

func _apply_layout(p_layout: String, p_size: Vector2) -> void:
	var safe_area = Rect2(0, 0, p_size.x, p_size.y)
	# Safe area fallback - use viewport rect as fallback, safe area not critical for layout
	# DisplayServer.window_get_safe_area() not available as static in GDScript 4.8
	# safe_area = DisplayServer.window_get_safe_area(0) if available
	
	match p_layout:
		"phone":
			# Phone portrait: FilterBar vira BottomSheet, DetailPanel vira drawer lateral
			_apply_phone_layout(p_size, safe_area)
		"tablet":
			# Tablet: layout padrão (FilterBar esquerda, DetailPanel direita)
			_apply_tablet_layout(p_size, safe_area)
		"landscape":
			# Landscape: FilterBar topo, DetailPanel direita, 3D central
			_apply_landscape_layout(p_size, safe_area)

func _apply_phone_layout(p_size: Vector2, p_safe_area: Rect2) -> void:
	# FilterBar: converter para ModalBottomSheet (botão hambúrguer)
	if filter_bar and filter_bar.has_method("set_mobile_mode"):
		filter_bar.call("set_mobile_mode", true)
	
	# Stage3D: controles compactos
	if stage_3d:
		stage_3d.call("set_compact_controls", true)
	
	# DetailPanel: drawer lateral direito (swipe)
	# Ajustar anchors para overlay
	if detail_panel:
		detail_panel.anchors_preset = Control.PRESET_RIGHT_WIDE
		detail_panel.anchor_left = 1.0
		detail_panel.offset_left = -p_size.x * 0.85
		detail_panel.offset_right = -10
		detail_panel.offset_top = 60
		detail_panel.offset_bottom = -10

func _apply_tablet_layout(p_size: Vector2, p_safe_area: Rect2) -> void:
	# Layout padrão atual
	if filter_bar and filter_bar.has_method("set_mobile_mode"):
		filter_bar.call("set_mobile_mode", false)
	
	if stage_3d:
		stage_3d.call("set_compact_controls", false)
	
	# FilterBar: esquerda (largura fixa compacta 190px para celular)
	if filter_bar:
		filter_bar.custom_minimum_size = Vector2(190, 0)
		filter_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		filter_bar.anchors_preset = Control.PRESET_LEFT_WIDE
		filter_bar.anchor_left = 0.0
		filter_bar.anchor_right = 0.0
		filter_bar.anchor_top = 0.0
		filter_bar.anchor_bottom = 1.0
		filter_bar.offset_left = 8
		filter_bar.offset_right = 198
		filter_bar.offset_top = 8
		filter_bar.offset_bottom = -8
	
	# DetailPanel: direita (compacto 240px para celular)
	if detail_panel:
		detail_panel.custom_minimum_size = Vector2(240, 0)
		detail_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
		detail_panel.anchors_preset = Control.PRESET_RIGHT_WIDE
		detail_panel.anchor_left = 1.0
		detail_panel.anchor_right = 1.0
		detail_panel.anchor_top = 0.0
		detail_panel.anchor_bottom = 1.0
		detail_panel.offset_left = -248
		detail_panel.offset_right = -8
		detail_panel.offset_top = 8
		detail_panel.offset_bottom = -56

func _apply_landscape_layout(p_size: Vector2, p_safe_area: Rect2) -> void:
	# Landscape: 3 colunas compactas (FilterBar 190px, Stage3D centro livre, DetailPanel 240px)
	_apply_tablet_layout(p_size, p_safe_area)
	if stage_3d:
		stage_3d.anchors_preset = Control.PRESET_FULL_RECT
		stage_3d.anchor_left = 0.0
		stage_3d.anchor_right = 1.0
		stage_3d.offset_left = 204
		stage_3d.offset_right = -254
		stage_3d.anchor_top = 0.0
		stage_3d.anchor_right = 1.0
		stage_3d.anchor_bottom = 1.0
		stage_3d.offset_left = 0
		stage_3d.offset_right = 0
		stage_3d.offset_top = 0
		stage_3d.offset_bottom = 0

func _on_viewport_resized() -> void:
	_update_responsive_layout()

func _apply_gallery_theme() -> void:
	var loaded_theme = load("res://themes/gallery_theme.tres")
	if loaded_theme:
		for child in get_children():
			_apply_theme_recursive(child, loaded_theme)

func _apply_theme_recursive(node: Node, theme: Theme) -> void:
	if node is CanvasItem:
		node.theme = theme
	for child in node.get_children():
		_apply_theme_recursive(child, theme)

func _connect_signals() -> void:
	# FilterBar -> item_selected
	if filter_bar != null and filter_bar.has_method("connect"):
		filter_bar.connect("item_selected", _on_filter_item_selected)
		filter_bar.connect("biome_changed", _on_biome_changed)
	
	# ModelLoader sinais
	if _model_loader != null:
		_model_loader.connect("model_loaded", _on_model_loaded)
		_model_loader.connect("load_failed", _on_load_failed)
		_model_loader.connect("load_progress", _on_load_progress)

	# DetailPanel sinais
	if detail_panel != null:
		detail_panel.connect("animation_play_requested", _on_animation_play)
		detail_panel.connect("animation_stop_requested", _on_animation_stop)
		detail_panel.connect("voice_play_requested", _on_voice_play)
		detail_panel.connect("export_glb_requested", _on_export_glb)
		# Comparação (T3.4)
		detail_panel.connect("comparison_requested", _on_comparison_requested)
		detail_panel.connect("comparison_cleared", _on_comparison_cleared)
	
	# Stage3D sinais
	if stage_3d != null:
		stage_3d.connect("camera_changed", _on_camera_changed)

# ─── Handlers de Filtros ─────────────────────────────────────────────────────

# Sobrescrever _on_filter_item_selected para detectar modo comparação
func _on_filter_item_selected(unit_data: Dictionary, model_path: String) -> void:
	if _comparison_mode and not _unit_b_data.is_empty() and unit_data.get("id") != _current_unit_data.get("id"):
		# Carregar unidade B para comparação
		_unit_b_data = unit_data
		_unit_b_model_path = model_path
		_unit_b_model_name = unit_data.get("id", "unknown") + ".glb"
		_unit_b_loading = true
		
		_panel_overlay.visible = true
		_lbl_loading.text = "Carregando %s (Comparação)..." % unit_data.get("display_name", unit_data.get("id", "unidade"))
		_panel_sem_modelo.visible = false
		
		if _model_loader != null:
			_model_loader.call("load_model_async", model_path, unit_data)
	else:
		# Carregamento normal da unidade principal
		_current_unit_data = unit_data
		_current_model_path = model_path
		_current_model_name = unit_data.get("id", "unknown") + ".glb"
		
		_panel_overlay.visible = true
		_lbl_loading.text = "Carregando %s..." % unit_data.get("display_name", unit_data.get("id", "unidade"))
		_panel_sem_modelo.visible = false
		
		if _model_loader != null:
			_model_loader.call("load_model_async", model_path, unit_data)

# ─── Handlers de Carregamento ────────────────────────────────────────────────

func _on_model_loaded(model: Node3D, skeleton: Skeleton3D, anim_player: AnimationPlayer, animations: Array[String]) -> void:
	if _unit_b_loading:
		# Carregou unidade B (comparação)
		_unit_b_loading = false
		_panel_overlay.visible = false
		
		stage_3d.call("set_comparison_model", model)
		
		var model_stats: Dictionary = {}
		if _model_loader != null:
			model_stats = _model_loader.call("get_model_stats", _unit_b_model_path)
		
		detail_panel.call("set_comparison_unit", _unit_b_data, _unit_b_model_path, _unit_b_model_name, model_stats)
		
		model_loaded.emit(_unit_b_model_path, _unit_b_model_name)
	else:
		# Carregou unidade A (principal)
		_is_loading = false
		_panel_overlay.visible = false
		
		stage_3d.call("load_model", model)
		
		var model_stats: Dictionary = {}
		if _model_loader != null:
			model_stats = _model_loader.call("get_model_stats", _current_model_path)
		
		detail_panel.call("set_unit_data", _current_unit_data, _current_model_path, _current_model_name, model_stats)
		
		model_loaded.emit(_current_model_path, _current_model_name)

func _on_load_failed(reason: String) -> void:
	_is_loading = false
	_panel_overlay.visible = false
	_panel_sem_modelo.visible = true
	_lbl_sem_modelo.text = "Falha ao carregar modelo:\n%s" % reason

func _on_load_progress(progress: float, status: String) -> void:
	_lbl_loading.text = "%s (%.0f%%)" % [status, progress * 100]

# ─── Handlers de Animação ────────────────────────────────────────────────────

func _on_animation_play(anim_name: String) -> void:
	var success: bool = stage_3d.call("play_animation", anim_name, true, 1.0)
	if success:
		_lbl_loading.text = "Reproduzindo: %s" % anim_name
		_panel_overlay.visible = true
		await get_tree().create_timer(1.5).timeout
		_panel_overlay.visible = false

func _on_animation_stop() -> void:
	stage_3d.call("stop_animation")

# ─── Handlers de Voz ─────────────────────────────────────────────────────────

func _on_voice_play(role: String, pantheon: String) -> void:
	if AudioDirector != null and AudioDirector.has_method("play_voice"):
		AudioDirector.play_voice(pantheon, role, "voice", Vector3.ZERO)
	else:
		push_warning("[GaleriaOlympus] AudioDirector não disponível")

# ─── Handler de Exportação ───────────────────────────────────────────────────

func _on_export_glb(model_path: String, model_name: String) -> void:
	var dest_path: String = "res://models/units/" + model_name
	var da: DirAccess = DirAccess.open("res://")
	var ok: Error = da.copy(model_path, dest_path)
	if ok == OK:
		_lbl_sem_modelo.text = "✅ Modelo exportado para: %s" % dest_path
		_panel_sem_modelo.visible = true
		await get_tree().create_timer(3.0).timeout
		_panel_sem_modelo.visible = false
	else:
		_lbl_sem_modelo.text = "❌ Falha ao exportar: %d" % ok
		_panel_sem_modelo.visible = true
		await get_tree().create_timer(3.0).timeout
		_panel_sem_modelo.visible = false

# ─── Handler de Câmera ───────────────────────────────────────────────────────

func _on_camera_changed(position: Vector3, target: Vector3) -> void:
	pass

# ─── Controles de Câmera ─────────────────────────────────────────────────────

func set_auto_orbit(enabled: bool) -> void:
	stage_3d.call("set_auto_orbit", enabled)

func set_camera_focus_mode(enabled: bool) -> void:
	stage_3d.call("set_camera_focus_mode", enabled)

func adjust_camera_distance(delta: float) -> void:
	stage_3d.call("adjust_camera_distance", delta)

func rotate_camera(delta_y: float, delta_x: float) -> void:
	stage_3d.call("rotate_camera", delta_y, delta_x)

func reset_camera() -> void:
	stage_3d.call("reset_camera")

# ─── Voltar / Fechar ─────────────────────────────────────────────────────────

func _on_voltar() -> void:
	stage_3d.call("clear_model")
	if _model_loader != null:
		_model_loader.call("clear_cache")
	detail_panel.call("clear")
	_current_unit_data = {}
	_current_model_path = ""
	_current_model_name = ""
	visible = false
	gallery_closed.emit()

# ─── Handlers de Comparação (T3.4) ───────────────────────────────────────────

func _on_comparison_requested(unit_a_id: String, unit_b_id: String) -> void:
	# unit_a_id é a unidade atual, unit_b_id vem vazio (usuário seleciona na lista)
	# O fluxo: botão "Comparar" no painel -> emite comparison_requested
	# A FilterBar já permite selecionar outra unidade
	# Aqui apenas preparamos o modo comparação no Stage3D
	_comparison_mode = true
	stage_3d.call("set_comparison_mode", true)
	
	# A unidade B será carregada quando o usuário clicar em outro item na lista
	# O signal item_selected da FilterBar já trata isso via _on_filter_item_selected
	# Precisamos detectar se estamos em modo comparação
	
	# Atualizar painel de detalhes para mostrar botão "Sair Comparação"
	detail_panel.call("_rebuild_panel")

func _on_comparison_cleared() -> void:
	_comparison_mode = false
	_unit_b_data = {}
	_unit_b_model_path = ""
	_unit_b_model_name = ""
	stage_3d.call("set_comparison_mode", false)
	stage_3d.call("clear_comparison_model")
	detail_panel.call("_rebuild_panel")

func _on_biome_changed(biome_id: String) -> void:
	biome_changed.emit(biome_id)
	# Aqui poderia carregar o bioma completo no jogo principal
	# Por enquanto apenas emite o signal

# ─── API Pública ─────────────────────────────────────────────────────────────

func open_gallery() -> void:
	visible = true
	filter_bar.call("set_filters", {"pantheon": "greek", "type": "all", "era": 1, "search": ""})
	stage_3d.call("reset_camera")

func close_gallery() -> void:
	_on_voltar()

func get_current_unit() -> Dictionary:
	return _current_unit_data

func get_current_model_path() -> String:
	return _current_model_path

# ─── Simulador de Batalha (UI Compacta Mobile) ───────────────────────────────

var _sim_team_a: Array = []
var _sim_team_b: Array = []
var _sim_qty: int = 1
var _sim_lbl_qty: Label = null
var _sim_lbl_status: Label = null
var _sim_btn_start: Button = null

func _build_battle_sim_bar() -> void:
	var bar := PanelContainer.new()
	bar.name = "BattleSimBar"
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.anchor_left = 0.0
	bar.anchor_right = 1.0
	bar.offset_left = 204
	bar.offset_right = -254
	bar.offset_top = -52
	bar.offset_bottom = -8

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	bar.add_child(hbox)

	var btn_minus := Button.new()
	btn_minus.text = "-"
	btn_minus.custom_minimum_size = Vector2(28, 32)
	btn_minus.pressed.connect(func() -> void:
		_sim_qty = maxi(1, _sim_qty - 1)
		_update_sim_labels()
	)
	hbox.add_child(btn_minus)

	_sim_lbl_qty = Label.new()
	_sim_lbl_qty.text = "1x"
	hbox.add_child(_sim_lbl_qty)

	var btn_plus := Button.new()
	btn_plus.text = "+"
	btn_plus.custom_minimum_size = Vector2(28, 32)
	btn_plus.pressed.connect(func() -> void:
		_sim_qty = mini(10, _sim_qty + 1)
		_update_sim_labels()
	)
	hbox.add_child(btn_plus)

	var btn_a := Button.new()
	btn_a.text = "+ Time A"
	btn_a.pressed.connect(func() -> void:
		if not _current_unit_data.is_empty():
			_sim_team_a.append({"unit_data": _current_unit_data.duplicate(), "qty": _sim_qty})
			_update_sim_labels()
	)
	hbox.add_child(btn_a)

	var btn_b := Button.new()
	btn_b.text = "+ Time B"
	btn_b.pressed.connect(func() -> void:
		if not _current_unit_data.is_empty():
			_sim_team_b.append({"unit_data": _current_unit_data.duplicate(), "qty": _sim_qty})
			_update_sim_labels()
	)
	hbox.add_child(btn_b)

	_sim_lbl_status = Label.new()
	_sim_lbl_status.text = "A:0 vs B:0"
	hbox.add_child(_sim_lbl_status)

	_sim_btn_start = Button.new()
	_sim_btn_start.text = "⚔️ Batalhar"
	_sim_btn_start.pressed.connect(_on_sim_toggle_battle)
	hbox.add_child(_sim_btn_start)

	var btn_arena := Button.new()
	btn_arena.text = "🎯 Arena"
	btn_arena.pressed.connect(_on_toggle_training_arena)
	hbox.add_child(btn_arena)

	var btn_clear := Button.new()
	btn_clear.text = "🗑"
	btn_clear.pressed.connect(func() -> void:
		_sim_team_a.clear()
		_sim_team_b.clear()
		if stage_3d != null and stage_3d.has_method("stop_battle_simulation"):
			stage_3d.call("stop_battle_simulation")
		_sim_btn_start.text = "⚔️ Batalhar"
		_update_sim_labels()
	)
	hbox.add_child(btn_clear)

	add_child(bar)
	_build_arena_action_bar()
	if stage_3d != null and stage_3d.has_signal("battle_status_changed"):
		stage_3d.connect("battle_status_changed", _on_battle_status_changed)

var _arena_bar: PanelContainer = null

func _build_arena_action_bar() -> void:
	_arena_bar = PanelContainer.new()
	_arena_bar.name = "ArenaActionBar"
	_arena_bar.visible = false
	_arena_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_arena_bar.anchor_left = 0.0
	_arena_bar.anchor_right = 1.0
	_arena_bar.offset_left = 204
	_arena_bar.offset_right = -254
	_arena_bar.offset_top = -102
	_arena_bar.offset_bottom = -58

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	_arena_bar.add_child(hbox)

	var actions: Array = [
		["🚶 Andar", "walk"],
		["⚔️ Atacar", "attack"],
		["⚡ Poder", "pray"],
		["⛏️ Colher", "gather_wood"],
		["💀 Morrer", "death"],
		["🧍 Idle", "idle"],
	]
	for pair in actions:
		var b := Button.new()
		b.text = String(pair[0])
		var act_id: String = String(pair[1])
		b.pressed.connect(func() -> void:
			if stage_3d != null and stage_3d.has_method("trigger_arena_action"):
				stage_3d.call("trigger_arena_action", act_id)
		)
		hbox.add_child(b)

	add_child(_arena_bar)

func _on_toggle_training_arena() -> void:
	Engine.set_meta("arena_test_mode", true)
	Engine.set_meta("arena_unit_data", _current_unit_data.duplicate())
	var pantheon: String = String(_current_unit_data.get("pantheon", "greek"))
	if not pantheon.is_empty():
		GameState.active_pantheon = pantheon
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_sim_toggle_battle() -> void:
	if stage_3d == null:
		return
	if _sim_btn_start.text == "⏹ Parar":
		stage_3d.call("stop_battle_simulation")
		_sim_btn_start.text = "⚔️ Batalhar"
		_update_sim_labels()
	else:
		if _sim_team_a.is_empty() and not _current_unit_data.is_empty():
			_sim_team_a.append({"unit_data": _current_unit_data.duplicate(), "qty": _sim_qty})
		if _sim_team_b.is_empty() and not _current_unit_data.is_empty():
			_sim_team_b.append({"unit_data": _current_unit_data.duplicate(), "qty": _sim_qty})
		stage_3d.call("start_battle_simulation", _sim_team_a, _sim_team_b)
		_sim_btn_start.text = "⏹ Parar"

func _on_battle_status_changed(alive_a: int, alive_b: int, active: bool) -> void:
	if _sim_lbl_status != null:
		_sim_lbl_status.text = "A:%d vs B:%d" % [alive_a, alive_b]
	if not active and _sim_btn_start != null:
		_sim_btn_start.text = "⚔️ Batalhar"

func _update_sim_labels() -> void:
	if _sim_lbl_qty != null:
		_sim_lbl_qty.text = "%dx" % _sim_qty
	var ca: int = 0
	for e in _sim_team_a:
		ca += int(e.get("qty", 1))
	var cb: int = 0
	for e in _sim_team_b:
		cb += int(e.get("qty", 1))
	if _sim_lbl_status != null:
		_sim_lbl_status.text = "A:%d vs B:%d" % [ca, cb]

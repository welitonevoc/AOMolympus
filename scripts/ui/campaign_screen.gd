class_name CampaignScreen
extends Control

## Tela original de selecao de campanha (baseada em extraido/data2/uicampaign.xmb).

signal missao_selecionada(campanha: String, missao_idx: int)
signal voltar_solicitado()

var _lista_missoes: ItemList
var _campanha_atual: String = "aom"
var _mission_ids: Array[String] = []

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_montar_ui()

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
	root.custom_minimum_size = Vector2(520.0, 380.0)
	root.offset_left = -260.0
	root.offset_top = -190.0
	root.offset_right = 260.0
	root.offset_bottom = 190.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var titulo := Label.new()
	titulo.text = "CAMPANHA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 20)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)

	_lista_missoes = ItemList.new()
	_lista_missoes.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var missions: Array = OlympusCampaignSystem.MISSIONS if OlympusCampaignSystem != null else []
	for mission: Dictionary in missions:
		_mission_ids.append(String(mission.get("id", "")))
	var mission_names: Array[String] = []
	for mission: Dictionary in missions:
		mission_names.append(String(mission.get("title", mission.get("name", mission.get("id", "Missão")))))
	for index: int in range(_mission_ids.size()):
		var mission_id: String = _mission_ids[index]
		var unlocked: bool = OlympusCampaignSystem.instance == null or OlympusCampaignSystem.instance.is_mission_unlocked(mission_id)
		var completed: bool = OlympusCampaignSystem.instance != null and OlympusCampaignSystem.instance.is_mission_completed(mission_id)
		var stars: int = OlympusCampaignSystem.instance.get_mission_stars(mission_id) if completed else 0
		var suffix: String = " — CONCLUÍDA %s (rejogar)" % ("★".repeat(stars)) if completed else (" — BLOQUEADA" if not unlocked else "")
		_lista_missoes.add_item("%d. %s%s" % [index + 1, mission_names[index], suffix])
		if completed:
			_lista_missoes.set_item_custom_fg_color(index, Color("#55d98a"))
		if not unlocked:
			_lista_missoes.set_item_disabled(index, true)
	_lista_missoes.select(0)
	root.add_child(_lista_missoes)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 12)
	root.add_child(botoes)

	_add_btn(botoes, "JOGAR", _on_jogar)
	_add_btn(botoes, "MENU PRINCIPAL", func() -> void: voltar_solicitado.emit())

func _on_jogar() -> void:
	var sel := _lista_missoes.get_selected_items()
	var idx: int = int(sel[0]) if sel.size() > 0 else 0
	if idx < 0 or idx >= _mission_ids.size() or _lista_missoes.is_item_disabled(idx):
		return
	missao_selecionada.emit(_campanha_atual, idx)

func _add_btn(parent: HBoxContainer, texto: String, acao: Callable) -> void:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(160.0, 38.0)
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", Color8(18, 44, 66))
	btn.add_theme_color_override("font_hover_color", Color8(10, 28, 48))
	btn.add_theme_constant_override("outline_size", 0)
	btn.focus_mode = Control.FOCUS_NONE
	var n := _estilo_botao("ui_pregame_button.png")
	var h := _estilo_botao("ui_pregame_button_rollover.png")
	var p := _estilo_botao("ui_pregame_button_clicked.png")
	if n != null:
		btn.add_theme_stylebox_override("normal", n)
		btn.add_theme_stylebox_override("focus", n)
	if h != null:
		btn.add_theme_stylebox_override("hover", h)
	if p != null:
		btn.add_theme_stylebox_override("pressed", p)
	btn.pressed.connect(acao)
	parent.add_child(btn)

func _estilo_botao(arquivo: String) -> StyleBox:
	var path := "res://assets/textures/ui/aom_original/" + arquivo
	if not ResourceLoader.exists(path):
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(0.0, 0.0, tex.get_width() * 0.68, tex.get_height() * 0.5)
	var style := StyleBoxTexture.new()
	style.texture = atlas
	style.texture_margin_left = 10.0
	style.texture_margin_right = 10.0
	style.texture_margin_top = 4.0
	style.texture_margin_bottom = 4.0
	return style

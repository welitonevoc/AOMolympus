class_name MPOtherSettingsScreen
extends Control

## Tela original de Outras Configuracoes MP (extraido/data2/uimpothersettings.xmb).

signal confirmado(config: Dictionary)
signal cancelado()

var _permitir_cheats: CheckBox
var _revelar_mapa: CheckBox
var _equipes_travadas: CheckBox

func load_config(config: Dictionary) -> void:
	if _permitir_cheats == null:
		return
	_permitir_cheats.button_pressed = bool(config.get("cheats", false))
	_revelar_mapa.button_pressed = bool(config.get("revealed_map", false)) or String(config.get("visibility", "normal")) == "revealed"
	_equipes_travadas.button_pressed = bool(config.get("locked_teams", true))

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
	root.custom_minimum_size = Vector2(360.0, 220.0)
	root.offset_left = -180.0
	root.offset_top = -110.0
	root.offset_right = 180.0
	root.offset_bottom = 110.0
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var titulo := Label.new()
	titulo.text = "OUTRAS CONFIGURAÇÕES"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 18)
	titulo.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(titulo)

	_permitir_cheats = CheckBox.new()
	_permitir_cheats.text = "Permitir códigos (cheats)"
	root.add_child(_permitir_cheats)

	_revelar_mapa = CheckBox.new()
	_revelar_mapa.text = "Revelar mapa"
	root.add_child(_revelar_mapa)

	_equipes_travadas = CheckBox.new()
	_equipes_travadas.text = "Travar equipes"
	_equipes_travadas.button_pressed = true
	root.add_child(_equipes_travadas)

	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 12)
	root.add_child(botoes)

	_add_btn(botoes, "OK", _on_ok)
	_add_btn(botoes, "CANCELAR", func() -> void: cancelado.emit())

func _on_ok() -> void:
	confirmado.emit({
		"cheats": _permitir_cheats.button_pressed,
		"revelar_mapa": _revelar_mapa.button_pressed,
		"equipes_travadas": _equipes_travadas.button_pressed,
	})

func _add_btn(parent: HBoxContainer, texto: String, acao: Callable) -> void:
	var btn := Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(140.0, 36.0)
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

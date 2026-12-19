extends Control

## Base para telas reconstruidas a partir dos layouts .xmb originais do AoM.
## Todas as coordenadas sao as do arquivo original (canvas 1024x768, campo size1024),
## e o canvas e escalado uniformemente para caber na tela (retrato ou paisagem).

const XMB_W: float = 1024.0
const XMB_H: float = 768.0
const TEX_DIR: String = "res://assets/textures/ui/aom_original/"
const COR_LABEL: Color = Color8(255, 208, 0)
const COR_BOTAO: Color = Color8(18, 44, 66)

var canvas: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fundo := ColorRect.new()
	fundo.color = Color(0.0, 0.0, 0.0, 0.55)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	canvas = Control.new()
	canvas.name = "XmbCanvas"
	canvas.size = Vector2(XMB_W, XMB_H)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	resized.connect(_reescalar)
	_montar()
	_reescalar()


## Sobrescrever nas telas filhas.
func _montar() -> void:
	pass


func _reescalar() -> void:
	if canvas == null or size.x <= 0.0 or size.y <= 0.0:
		return
	var escala: float = min(size.x / XMB_W, size.y / XMB_H)
	canvas.scale = Vector2(escala, escala)
	canvas.position = (size - Vector2(XMB_W, XMB_H) * escala) * 0.5


static func tex(nome: String) -> Texture2D:
	var caminho := TEX_DIR + nome + ".png"
	if ResourceLoader.exists(caminho):
		return load(caminho) as Texture2D
	return null


## Converte "x1 y1 x2 y2" do xmb em Rect2.
static func r(x1: float, y1: float, x2: float, y2: float) -> Rect2:
	return Rect2(x1, y1, x2 - x1, y2 - y1)


func imagem(nome: String, rect: Rect2, ladrilhar: bool = false) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex(nome)
	t.position = rect.position
	t.size = rect.size
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_TILE if ladrilhar else TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(t)
	return t


## Moldura padrao "ui border *" + fundo "ui background opaque 1" usada nas telas de pre-jogo.
func moldura_padrao(fundo: String = "ui_background_opaque_1") -> void:
	imagem(fundo, r(25, 15, 1000, 756), true)
	imagem("ui_border_top_middle", r(30, 10, 987, 26), true)
	imagem("ui_border_bottom_middle", r(30, 747, 987, 763), true)
	imagem("ui_border_left_middle", r(15, 40, 47, 696), true)
	imagem("ui_border_right_middle", r(991, 40, 1023, 696), true)
	imagem("ui_border_top_left_corner", r(0, 8, 64, 136))
	imagem("ui_border_bottom_left_corner", r(0, 632, 64, 760))
	imagem("ui_border_bottom_right_corner", r(960, 632, 1024, 760))
	imagem("ui_border_top_right_corner", r(976, 8, 1040, 136))


func rotulo(texto: String, rect: Rect2, tamanho: int = 18, cor: Color = COR_LABEL,
		alinhamento: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = rect.position
	l.size = rect.size
	l.horizontal_alignment = alinhamento
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(l)
	return l


static func _estilo(t: Texture2D, u2: float = 1.0) -> StyleBox:
	if t == null:
		return StyleBoxEmpty.new()
	var s := StyleBoxTexture.new()
	if u2 < 1.0:
		var a := AtlasTexture.new()
		a.atlas = t
		a.region = Rect2(0, 0, t.get_width() * u2, t.get_height())
		s.texture = a
	else:
		s.texture = t
	return s


## Botao "ui button long WxH" com estados normal/rollover/clicked.
func botao(texto: String, rect: Rect2, acao: Callable, arte: String = "ui_button_long_128x32",
		u2: float = 1.0, tamanho: int = 16) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_ALL
	b.clip_text = true
	b.add_theme_font_size_override("font_size", tamanho)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(estado, COR_BOTAO)
	b.add_theme_constant_override("outline_size", 0)
	var n := _estilo(tex(arte), u2)
	b.add_theme_stylebox_override("normal", n)
	var focus_style := StyleBoxFlat.new()
	focus_style.bg_color = Color(0.88, 0.68, 0.22, 0.22)
	focus_style.border_color = Color8(255, 208, 0)
	focus_style.set_border_width_all(2)
	focus_style.set_corner_radius_all(2)
	b.add_theme_stylebox_override("focus", focus_style)
	b.add_theme_stylebox_override("disabled", n)
	b.add_theme_stylebox_override("hover", _estilo(tex(arte + "_rollover"), u2))
	b.add_theme_stylebox_override("pressed", _estilo(tex(arte + "_clicked"), u2))
	b.pressed.connect(acao)
	canvas.add_child(b)
	return b


func _icones_check(c: Button, marcado: String, desmarcado: String) -> void:
	var on := tex(marcado)
	var off := tex(desmarcado)
	for nome in ["checked", "radio_checked"]:
		if on != null:
			c.add_theme_icon_override(nome, _icone_22(on))
	for nome in ["unchecked", "radio_unchecked"]:
		if off != null:
			c.add_theme_icon_override(nome, _icone_22(off))
	var vazio := StyleBoxEmpty.new()
	for estado in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
		c.add_theme_stylebox_override(estado, vazio)


## texturecoords "0 0 .69 .69": so os 22x22 px de cima/esquerda da arte 32x32 sao usados.
static func _icone_22(t: Texture2D) -> Texture2D:
	var a := AtlasTexture.new()
	a.atlas = t
	a.region = Rect2(0, 0, t.get_width() * 0.69, t.get_height() * 0.69)
	return a


func caixa_check(texto: String, rect: Rect2, marcado: bool = false, tamanho: int = 14) -> CheckBox:
	var c := CheckBox.new()
	c.text = texto
	c.position = rect.position
	c.size = rect.size
	c.button_pressed = marcado
	c.focus_mode = Control.FOCUS_NONE
	c.add_theme_font_size_override("font_size", tamanho)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		c.add_theme_color_override(estado, COR_LABEL)
	c.add_theme_constant_override("h_separation", 6)
	_icones_check(c, "ui_button_check_box_32x32_clicked", "ui_button_check_box_32x32")
	canvas.add_child(c)
	return c


## Grupo de radio "ui button radial 32x32" (radioset) com itens empilhados.
func grupo_radio(itens: Array[String], origem: Vector2, altura_item: float, padrao: int) -> ButtonGroup:
	var grupo := ButtonGroup.new()
	for i in itens.size():
		var c := CheckBox.new()
		c.text = itens[i]
		c.button_group = grupo
		c.position = origem + Vector2(0, altura_item * i)
		c.size = Vector2(165, altura_item)
		c.button_pressed = i == padrao
		c.focus_mode = Control.FOCUS_NONE
		c.add_theme_font_size_override("font_size", 18)
		for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			c.add_theme_color_override(estado, COR_LABEL)
		var on := tex("ui_button_radial_32x32_clicked")
		var off := tex("ui_button_radial_32x32")
		if on != null:
			c.add_theme_icon_override("radio_checked", on)
			c.add_theme_icon_override("checked", on)
		if off != null:
			c.add_theme_icon_override("radio_unchecked", off)
			c.add_theme_icon_override("unchecked", off)
		var vazio := StyleBoxEmpty.new()
		for estado in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			c.add_theme_stylebox_override(estado, vazio)
		canvas.add_child(c)
	return grupo


## Slider original: area "ui background opaque 2" + preenchimento amarelo + pip horizontal.
func barra_deslizante(rect: Rect2, valor: float) -> HSlider:
	var s := HSlider.new()
	s.position = rect.position
	s.size = rect.size
	s.min_value = 0
	s.max_value = 100
	s.value = valor
	s.focus_mode = Control.FOCUS_NONE
	var area := _estilo(tex("ui_background_opaque_2"))
	if area is StyleBoxTexture:
		(area as StyleBoxTexture).axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	var borda := StyleBoxFlat.new()
	borda.bg_color = Color(0, 0, 0, 0)
	borda.border_color = Color8(180, 150, 60)
	borda.set_border_width_all(1)
	borda.content_margin_top = rect.size.y * 0.5
	borda.content_margin_bottom = rect.size.y * 0.5
	s.add_theme_stylebox_override("slider", area if area is StyleBoxTexture else borda)
	var pip := tex("ui_slider_pip_horizontal")
	if pip != null:
		s.add_theme_icon_override("grabber", pip)
		s.add_theme_icon_override("grabber_highlight", pip)
	canvas.add_child(s)
	return s


## Lista de rolagem original (scrollList usada como seletor de um item) -> OptionButton com arte de pergaminho.
func lista_rolagem(itens: Array[String], rect: Rect2, padrao: int, tamanho: int = 16) -> OptionButton:
	var o := OptionButton.new()
	for it in itens:
		o.add_item(it)
	o.selected = padrao
	o.position = rect.position
	o.size = rect.size
	o.focus_mode = Control.FOCUS_NONE
	o.add_theme_font_size_override("font_size", tamanho)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		o.add_theme_color_override(estado, Color.BLACK)
	var fundo := _estilo(tex("ui_scroll_middle_tile"))
	if fundo is StyleBoxTexture:
		var st := fundo as StyleBoxTexture
		st.texture_margin_left = 0
		st.content_margin_left = 10
		st.content_margin_right = 10
	for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
		o.add_theme_stylebox_override(estado, fundo)
	canvas.add_child(o)
	imagem("ui_scroll_cap_left", Rect2(rect.position.x - 6, rect.position.y, 12, rect.size.y))
	imagem("ui_scroll_cap_right", Rect2(rect.end.x - 6, rect.position.y, 12, rect.size.y))
	return o

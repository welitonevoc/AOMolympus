class_name TitansOptionsScreen
extends "res://scripts/ui/aom_xmb_canvas.gd"

## Tela original de Opcoes de Age of Mythology (coordenadas exatas de extraido/data2/uioptions.xmb).

signal confirmado(config: Dictionary)
signal cancelado()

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
var _stance_opt: OptionButton
var _mp_search_opt: OptionButton


func _montar() -> void:
	# Moldura padrao e divisores dourados originais
	moldura_padrao("ui_background_opaque_1")
	rotulo("OPÇÕES", r(52, 22, 355, 47), 22)
	imagem("ui_line_yellow", r(32, 52, 992, 54), true)
	imagem("ui_line_yellow_vertical", r(511, 74, 513, 690), true)
	imagem("ui_ornate_gold_swirl_64x128", r(447, 320, 510, 448))
	var swirl2 := imagem("ui_ornate_gold_swirl_64x128", r(514, 320, 578, 448))
	swirl2.flip_h = true

	# --- COLUNA ESQUERDA: Perfis, Graficos, Audio ---
	rotulo("Perfis:", r(36, 91, 167, 110), 18)
	lista_rolagem(["Padrão"], r(178, 73, 425, 127), 0, 16)
	botao("Adicionar", r(64, 136, 192, 168), func() -> void: pass)
	botao("Excluir", r(200, 136, 328, 168), func() -> void: pass)
	botao("Renomear", r(339, 136, 467, 168), func() -> void: pass)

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

	rotulo("Postura Padrão:", r(560, 467, 762, 487), 16)
	_stance_opt = lista_rolagem(["Agressiva", "Defensiva", "Manter Posição"], r(766, 447, 928, 502), 0, 14)

	rotulo("Busca Multiplayer:", r(560, 524, 762, 547), 16)
	_mp_search_opt = lista_rolagem(["Rápida", "Lenta", "Nunca"], r(766, 508, 928, 563), 0, 14)

	botao("Editar Atalhos", r(616, 568, 776, 600), func() -> void: pass, "ui_button_long_160x32", 0.625, 14)

	# Caixa de ajuda inferior direita
	imagem("ui_background_opaque_2", r(662, 605, 985, 741), true)

	# --- BOTOES INFERIORES ---
	botao("Restaurar Padrão", r(64, 709, 256, 741), _on_reset, "ui_button_long_192x32", 0.75, 14)
	botao("OK", r(380, 709, 508, 741), _on_ok)
	botao("Cancelar", r(516, 709, 644, 741), func() -> void: cancelado.emit())


func _on_ok() -> void:
	confirmado.emit({
		"screen_size": _res_opt.get_item_text(_res_opt.selected),
		"sound_on": _sound_on_cb.button_pressed,
		"music_on": _music_on_cb.button_pressed,
		"sound_volume": _vol_slider.value,
		"music_volume": _music_slider.value,
		"scroll_speed": _scroll_slider.value,
		"brightness": _bright_slider.value,
		"hw_audio": _hw_audio_cb.button_pressed,
		"stance": _stance_opt.get_item_text(_stance_opt.selected),
		"mp_search": _mp_search_opt.get_item_text(_mp_search_opt.selected),
	})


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
	_stance_opt.selected = 0
	_mp_search_opt.selected = 0

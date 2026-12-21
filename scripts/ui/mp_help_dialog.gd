class_name MPHelpDialog
extends PanelContainer

## Diálogo de ajuda do multiplayer (equivalente a uimphelp.xmb).

signal closed()

func _ready() -> void:
	custom_minimum_size = Vector2(460.0, 340.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	add_theme_stylebox_override("panel", style)
	_build_ui()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var title := Label.new()
	title.text = "AJUDA DO MULTIJOGADOR"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	var body := RichTextLabel.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.bbcode_enabled = true
	body.text = (
		"[color=#f0c96d][b]Ranqueada / PVP Online[/b][/color]\n"
		+ "• Crie uma conta e entre pela Arena Ranqueada.\n"
		+ "• O ELO e o histórico são confirmados pelo servidor e gravados no ledger.\n\n"
		+ "[color=#f0c96d][b]LAN / IP Direto[/b][/color]\n"
		+ "• Na mesma rede Wi-Fi, o host abre a porta padrão e o convidado entra pelo IP local.\n\n"
		+ "[color=#f0c96d][b]Problemas de Conexão[/b][/color]\n"
		+ "• Em redes 4G/5G restritivas (CGNAT), use WebRTC com servidor TURN configurado."
	)
	root.add_child(body)

	var btn_close := Button.new()
	btn_close.text = "FECHAR"
	btn_close.custom_minimum_size.y = 42
	btn_close.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(btn_close)

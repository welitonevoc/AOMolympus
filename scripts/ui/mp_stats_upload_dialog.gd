class_name MPStatsUploadDialog
extends PanelContainer

## Diálogo de envio de estatísticas e sincronização do ledger (equivalente a uistatsupload.xmb).

signal closed()

var _status_label: Label
var _progress_bar: ProgressBar
var _btn_close: Button

func _ready() -> void:
	custom_minimum_size = Vector2(400.0, 200.0)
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
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var title := Label.new()
	title.text = "SINCRONIZANDO RESULTADO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(title)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.custom_minimum_size.y = 14
	root.add_child(_progress_bar)

	_status_label = Label.new()
	_status_label.text = "Enviando resultado ao servidor..."
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_status_label)

	_btn_close = Button.new()
	_btn_close.text = "FECHAR"
	_btn_close.custom_minimum_size.y = 42
	_btn_close.disabled = true
	_btn_close.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	root.add_child(_btn_close)

func set_upload_state(progress_pct: float, message: String, finished: bool = false, ok: bool = true) -> void:
	_progress_bar.value = clampf(progress_pct, 0.0, 100.0)
	_status_label.text = message
	_btn_close.disabled = not finished
	if finished:
		_status_label.add_theme_color_override("font_color", Color("#4ade80") if ok else Color("#f87171"))
	else:
		_status_label.add_theme_color_override("font_color", Color("#cbd5e1"))

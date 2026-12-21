class_name UITributeDialog
extends PanelContainer

## Diálogo de tributo entre aliados (equivalente a uitributedlg.xmb).

signal tribute_sent(target_player: String, resource_type: String, amount: int)
signal canceled()

var _target_opt: OptionButton
var _resource_opt: OptionButton
var _amount_spin: SpinBox
var _fee_label: Label

func _ready() -> void:
	custom_minimum_size = Vector2(400.0, 290.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.13, 0.92)
	style.border_color = Color("#d4a843")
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
	title.text = "ENVIAR TRIBUTO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("#f5ebd1"))
	root.add_child(title)
	root.add_child(HSeparator.new())

	_target_opt = _add_opt(root, "Aliado", ["Aliado 1"])
	_resource_opt = _add_opt(root, "Recurso", ["Comida", "Madeira", "Ouro"])

	var amt_row := HBoxContainer.new()
	root.add_child(amt_row)
	var amt_lbl := Label.new()
	amt_lbl.text = "Quantidade"
	amt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amt_lbl.add_theme_color_override("font_color", Color("#f5ebd1"))
	amt_row.add_child(amt_lbl)
	_amount_spin = SpinBox.new()
	_amount_spin.min_value = 50
	_amount_spin.max_value = 5000
	_amount_spin.step = 50
	_amount_spin.value = 100
	_amount_spin.value_changed.connect(func(_v: float) -> void: _update_fee())
	amt_row.add_child(_amount_spin)

	_fee_label = Label.new()
	_fee_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fee_label.add_theme_font_size_override("font_size", 13)
	_fee_label.add_theme_color_override("font_color", Color("#d4a843"))
	root.add_child(_fee_label)
	_update_fee()

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	root.add_child(btns)
	var ok_btn := Button.new()
	ok_btn.text = "ENVIAR"
	ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_btn.custom_minimum_size.y = 42
	ok_btn.pressed.connect(_on_send)
	btns.add_child(ok_btn)
	var cancel_btn := Button.new()
	cancel_btn.text = "CANCELAR"
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size.y = 42
	cancel_btn.pressed.connect(func() -> void: canceled.emit())
	btns.add_child(cancel_btn)

func _add_opt(parent: Control, label_text: String, items: Array[String]) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", Color("#f5ebd1"))
	row.add_child(lbl)
	var opt := OptionButton.new()
	opt.custom_minimum_size.x = 160
	for it: String in items:
		opt.add_item(it)
	row.add_child(opt)
	return opt

func set_allies(allies: Array[String]) -> void:
	_target_opt.clear()
	for a: String in allies:
		_target_opt.add_item(a)

func _update_fee() -> void:
	var amt: int = int(_amount_spin.value)
	var fee: int = int(roundf(float(amt) * 0.10))
	_fee_label.text = "Taxa de tributo (10%%): %d | Total recebido: %d" % [fee, amt - fee]

func _on_send() -> void:
	if _target_opt.item_count == 0:
		return
	var target: String = _target_opt.get_item_text(_target_opt.selected)
	var res_keys: Array[String] = ["food", "wood", "gold"]
	tribute_sent.emit(target, res_keys[_resource_opt.selected], int(_amount_spin.value))

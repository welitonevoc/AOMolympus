class_name MPVoteDialog
extends PanelContainer

## Diálogo dedicado de votação multiplayer (equivalente a uimpvotedialog.xmb).

signal vote_cast(accept: bool)
signal vote_closed(accepted: bool)

var _title_label: Label
var _desc_label: Label
var _tally_label: Label
var _timer_bar: ProgressBar
var _yes_count: int = 0
var _no_count: int = 0
var _required_votes: int = 2
var _remaining: float = 30.0
var _duration: float = 30.0
var _active: bool = false

func _ready() -> void:
	custom_minimum_size = Vector2(380.0, 220.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12283ce6")
	style.border_color = Color("b69a61")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	add_theme_stylebox_override("panel", style)
	_build_ui()
	set_process(false)

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	_title_label = Label.new()
	_title_label.text = "VOTAÇÃO"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", Color("#f3e5bd"))
	root.add_child(_title_label)

	_desc_label = Label.new()
	_desc_label.text = ""
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.add_theme_color_override("font_color", Color("#cbd5e1"))
	root.add_child(_desc_label)

	_timer_bar = ProgressBar.new()
	_timer_bar.min_value = 0.0
	_timer_bar.max_value = 100.0
	_timer_bar.value = 100.0
	_timer_bar.show_percentage = false
	_timer_bar.custom_minimum_size.y = 10
	root.add_child(_timer_bar)

	_tally_label = Label.new()
	_tally_label.text = "Sim: 0  |  Não: 0"
	_tally_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tally_label.add_theme_color_override("font_color", Color("#f0c96d"))
	root.add_child(_tally_label)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var btn_yes := Button.new()
	btn_yes.text = "SIM"
	btn_yes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_yes.custom_minimum_size.y = 42
	btn_yes.pressed.connect(func() -> void: register_vote(true, true))
	buttons.add_child(btn_yes)

	var btn_no := Button.new()
	btn_no.text = "NÃO"
	btn_no.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_no.custom_minimum_size.y = 42
	btn_no.pressed.connect(func() -> void: register_vote(false, true))
	buttons.add_child(btn_no)

func open_vote(title: String, description: String, required_votes: int, duration_seconds: float = 30.0) -> void:
	_title_label.text = title
	_desc_label.text = description
	_required_votes = maxi(1, required_votes)
	_yes_count = 0
	_no_count = 0
	_duration = maxf(5.0, duration_seconds)
	_remaining = _duration
	_active = true
	_timer_bar.value = 100.0
	_update_tally()
	show()
	set_process(true)

func register_vote(accept: bool, emit_local: bool = false) -> void:
	if not _active:
		return
	if accept:
		_yes_count += 1
	else:
		_no_count += 1
	if emit_local:
		vote_cast.emit(accept)
	_update_tally()
	if _yes_count >= _required_votes:
		_finish(true)
	elif _no_count >= _required_votes:
		_finish(false)

func _process(delta: float) -> void:
	if not _active:
		return
	_remaining = maxf(0.0, _remaining - delta)
	_timer_bar.value = (_remaining / _duration) * 100.0
	if _remaining <= 0.0:
		_finish(false)

func _update_tally() -> void:
	_tally_label.text = "Sim: %d / %d  |  Não: %d" % [_yes_count, _required_votes, _no_count]

func _finish(accepted: bool) -> void:
	_active = false
	set_process(false)
	hide()
	vote_closed.emit(accepted)

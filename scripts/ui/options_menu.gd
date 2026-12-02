# Options Menu Script - Age of Mythology: Olympus
# Based on AoM game.cfg and .xMB options data (uigenericoptionsdialog etc.)

extends Control

# Signals
signal settings_applied(settings: Dictionary)
signal language_changed(language: String)
signal graphics_quality_changed(quality: int)

# Audio settings
var master_volume: float = 0.7
var sfx_volume: float = 0.7
var music_volume: float = 0.7

# Graphics settings
var graphics_quality: int = 3
var resolution_index: int = 2
var vsync: bool = true

# Control settings
var key_bindings: Dictionary = {
	"move_forward": "W",
	"move_backward": "S",
	"move_left": "A",
	"move_right": "D",
	"attack": "Mouse Left",
	"select_all": "Ctrl+A",
	"build_panel": "Q",
	"smart_select": "Shift+S",
}

# Language settings (AoM: 30 languages from ppdata.xMB)
var supported_languages = [
	"English", "Spanish", "French", "German", "Italian",
	"Portuguese", "Russian", "Chinese", "Japanese", "Korean",
	"Arabic", "Persian", "Turkish", "Polish", "Dutch",
	"Swedish", "Danish", "Norwegian", "Finnish", "Greek",
	"Hebrew", "Ukrainian", "Czech", "Hungarian", "Romanian",
	"Bulgarian", "Croatian", "Slovak", "Slovenian", "Basque"
]

var selected_language: String = "English"

# UI References (exported for editor)
@export var sl_master_volume: Slider
@export var sl_sfx_volume: Slider
@export var sl_music_volume: Slider
@export var cmb_graphics_quality: OptionButton
@export var cmb_resolution: OptionButton
@export var chk_vsync: CheckButton
@export var cmb_language: OptionButton
@export var btn_apply: Button
@export var btn_reset: Button

func _ready():
	init_graphics_qualities()
	init_languages()
	init_resolutions()
	set_current_values()
	sl_master_volume.value_changed.connect(_on_volume_changed)
	sl_sfx_volume.value_changed.connect(_on_volume_changed)
	sl_music_volume.value_changed.connect(_on_volume_changed)
	cmb_graphics_quality.item_selected.connect(_on_graphics_quality_changed)
	cmb_language.item_selected.connect(_on_language_changed)
	chk_vsync.pressed.connect(_on_vsync_toggled)
	btn_apply.pressed.connect(_on_apply)
	btn_reset.pressed.connect(_on_reset)

func init_graphics_qualities():
	cmb_graphics_quality.clear()
	cmb_graphics_quality.add_item("Low")
	cmb_graphics_quality.add_item("Medium")
	cmb_graphics_quality.add_item("High")
	cmb_graphics_quality.add_item("Very High")
	cmb_graphics_quality.select(graphics_quality - 1)

func init_languages():
	cmb_language.clear()
	for lang in supported_languages:
		cmb_language.add_item(lang)
	cmb_language.select(supported_languages.find_index(selected_language) if selected_language in supported_languages else 0)

func init_resolutions():
	cmb_resolution.clear()
	var resolutions = [
		"640x480",
		"800x600",
		"1024x768",
		"1280x720",
		"1366x768",
		"1440x900",
		"1600x900",
		"1920x1080",
		"2560x1440",
		"3840x2160"
	]
	for res in resolutions:
		cmb_resolution.add_item(res)
	var default_res = "1920x1080"
	if resolutions.has(default_res):
		cmb_resolution.select(resolutions.find_index(default_res))
	else:
		cmb_resolution.select(7)

func set_current_values():
	sl_master_volume.value = master_volume
	sl_sfx_volume.value = sfx_volume
	sl_music_volume.value = music_volume
	if cmb_graphics_quality:
		cmb_graphics_quality.select(graphics_quality - 1)
	if cmb_language:
		selected_language = "English"  # fallback
		init_languages()

func _on_volume_changed(value: float):
	print("Volume changed to: " + str(value))

func _on_graphics_quality_changed(index: int):
	graphics_quality = index + 1
	print("Graphics quality set to: " + get_quality_name(graphics_quality))

func get_quality_name(quality: int) -> String:
	match quality:
		1: return "Low"
		2: return "Medium"
		3: return "High"
		4: return "Very High"
		_: return "Unknown"

func _on_language_changed(index: int):
	selected_language = cmb_language.get_item_text(index)
	print("Language changed to: " + selected_language)
	language_changed.emit(selected_language)

func _on_vsync_toggled(pressed: bool):
	vsync = pressed
	var vsync_str = "enabled" if pressed else "disabled"
	print("VSync " + vsync_str)

func _on_apply():
	var new_settings = {
		"master_volume": sl_master_volume.value,
		"sfx_volume": sl_sfx_volume.value,
		"music_volume": sl_music_volume.value,
		"graphics_quality": graphics_quality,
		"resolution": cmb_resolution.get_item_text(cmb_resolution.get_selected_index()),
		"vsync": vsync,
		"language": selected_language,
		"key_bindings": key_bindings,
	}
	settings_applied.emit(new_settings)
	print("Settings applied: " + str(new_settings))

func _on_reset():
	master_volume = 0.7
	sfx_volume = 0.7
	music_volume = 0.7
	graphics_quality = 3
	resolution_index = 2
	vsync = true
	selected_language = "English"
	set_current_values()

func apply_settings_to_engine(settings: Dictionary):
	print("Applying settings to engine...")
	settings_applied.emit(settings)

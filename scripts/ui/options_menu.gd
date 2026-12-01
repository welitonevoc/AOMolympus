# Options Menu Script - Age of Mythology: Olympus
# Based on AoM game.cfg and .xMB options data (uigenericoptionsdialog etc.)

# Signals
signal_settings_applied(settings: Dictionary)
signal_language_changed(language: String)
signal_graphics_quality_changed(quality: int)

# Audio settings from AoM
var master_volume: float = 0.7
var sfx_volume: float = 0.7
var music_volume: float = 0.7

# Graphics settings from AoM game.cfg
var graphics_quality: int = 3  # 1=Low, 2=Medium, 3=High, 4=Very High
var resolution_index: int = 2  # Default resolution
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
	"Bulgarian", "Croatian", " Slovak", " Slovenian", "Basque"
]

var selected_language: String = "English"

# UI References (set in editor)
export var sl_master_volume: Slider
export var sl_sfx_volume: Slider
export var sl_music_volume: Slider
export var cmb_graphics_quality: OptionButton
export var cmb_resolution: OptionButton
export var chk_vsync: CheckButton
export var cmb_language: OptionButton
export var btn_apply: Button
export var btn_reset: Button

func _ready():
	# Initialize graphics quality dropdown
	init_graphics_qualities()
	
	# Initialize language dropdown
	init_languages()
	
	# Initialize resolution dropdown
	init_resolutions()
	
	# Set current values from project settings
	set_current_values()
	
	# Connect signals
	sl_master_volume.value_changed.connect(_on_volume_changed)
	sl_sfx_volume.value_changed.connect(_on_volume_changed)
	sl_music_volume.value_changed.connect(_on_volume_changed)
	
	cmb_graphics_quality.selected.connect(_on_graphics_quality_changed)
	
	cmb_language.selected.connect(_on_language_changed)
	
	chk_vsync.pressed.connect(_on_vsync_toggled)
	
	btn_apply.pressed.connect(_on_apply)
	btn_reset.pressed.connect(_on_reset)
	
	print("Options menu ready")

func init_graphics_qualities():
	cmb_graphics_quality.clear()
	cmb_graphics_quality.add_item("Low")
	cmb_graphics_quality.add_item("Medium")
	cmb_graphics_quality.add_item("High")
	cmb_graphics_quality.add_item("Very High")
	cmb_graphics_quality.select(graphics_quality - 1)  # Adjust for 0-index

func init_languages():
	cmb_language.clear()
	for lang in supported_languages:
		cmb_language.add_item(lang)
	cmb_language.select(supported_languages.index_of(selected_language) if supported_languages.has(selected_language) else 0)

func init_resolutions():
	cmb_resolution.clear()
	# Common resolutions + AoM style
	var resolutions = [
		"640x480",
		"800x600",
		"1024x768",
		"1280x720",    # HD
		"1366x768",
		"1440x900",
		"1600x900",
		"1920x1080",   # Full HD
		"2560x1440",   # QHD
		"3840x2160"    # 4K
	]
	
	for res in resolutions:
		cmb_resolution.add_item(res)
	
	# Set default
	var default_res = "1920x1080"
	if resolutions.has(default_res):
		cmb_resolution.select(resolutions.index_of(default_res))
	else:
		cmb_resolution.select(7)  # Full HD index

func set_current_values():
	# Apply current project settings
	sl_master_volume.value = master_volume
	sl_sfx_volume.value = sfx_volume
	sl_music_volume.value = music_volume
	
	if cmb_graphics_quality:
		cmb_graphics_quality.select(graphics_quality - 1)
	
	if cmb_language:
		selected_language = settings.get("language", "English")
		init_languages()  # Re-initialize with correct selection
	
	if chk_vsync:
		chk_vsync.pressed = vsync

func _on_volume_changed(value: float):
	# Apply volume immediately
	var which = Input.get_current_action_map_name()
	# In Godot 4, we'd set the actual audio server here
	print("Volume changed to: " + str(value))

func _on_graphics_quality_changed(index: int):
	graphics_quality = index + 1  # Convert to 1-4 range
	print("Graphics quality set to: " + get_quality_name(graphics_quality))
	# Would apply graphics settings here

func get_quality_name(quality: int) -> String:
	switch quality:
		return "Low"
	"Medium"
	"High"
	"Very High"
	END

func _on_language_changed(index: int):
	selected_language = cmb_language.get_item_text(index)
	print("Language changed to: " + selected_language)
	emit_signal_language_changed(selected_language)

func _on_vsync_toggled(pressed: bool):
	vsync = pressed
	print("VSync " + (pressed ? "enabled" : "disabled"))
	# Would apply VSync setting here

func _on_apply():
	# Gather all settings and emit signal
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
	
	# Apply settings to game engine
	apply_settings_to_engine(new_settings)
	
	# Emit signal for other components to react
	signal_settings_applied.emit(new_settings)
	
	print("Settings applied: " + str(new_settings))

func _on_reset():
	# Reset to default AoM settings
	master_volume = 0.7
	sfx_volume = 0.7
	music_volume = 0.7
	graphics_quality = 3
	resolution_index = 2
	vsync = True
	selected_language = "English"
	
	# Re-initialize all UI elements
	set_current_values()

func apply_settings_to_engine(settings: Dictionary):
	# This would interface with Godot's ProjectSettings and AudioServer
	# For now, just print and emit
	print("Applying settings to engine...")
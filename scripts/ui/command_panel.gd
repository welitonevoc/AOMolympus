# Command Panel Script - Age of Mythology: Olympus
# Based on AoM original commandpanel.xMB (1,674 bytes)
# Represents the bottom control panel with unit commands

# Signals
signal command_selected(command: String, target: Optional[Node3D] = null)
signal_queue_updated()

# Available commands based on AoM gameplay data
enum CommandType
	MOVE = 0
	ATTACK = 1
	STOP = 2
	PATROL = 3
	GATHER = 4
	RETURN_TO_VILLAGE = 5
	SPawn = 6
	USE_SPELL = 7
	RELIGIOUS = 8  # Convert, Relic capture
END

# Default key bindings (AoM style)
var key_bindings = {
	"move": "W",
	"attack": "A", 
	"stop": "S",
	"patrol": "P",
	"gather": "G",
}

# Current selection
var selected_unit: Node3D = null
var current_command: CommandType = CommandType.MOVE
var queued_commands: Array[CommandType] = []

# UI References (set in editor)
export var cmd_move: Button
export var cmd_attack: Button
export var cmd_stop: Button
export var cmd_patrol: Button
export var cmd_gather: Button
export var cmd_patrol_area: Button
export var cmd_spawn: Button
export var cmd_spell: Button

# AoM command icons/textures (paths)
const CMD_ICONS = {
	CommandType.MOVE: "res://ui/icons/move.png",
	CommandType.ATTACK: "res://ui/icons/attack.png",
	CommandType.STOP: "res://ui/icons/stop.png",
	CommandType.PATROL: "res://ui/icons/patrol.png",
	CommandType.GATHER: "res://ui/icons/gather.png",
	CommandType.RETURN_TO_VILLAGE: "res://ui/icons/rrv.png",
	CommandType.SPAWN: "res://ui/icons/spawn.png",
	CommandType.USE_SPELL: "res://ui/icons/spell.png",
}

func _ready():
	# Set up button press handlers
	setup_command_buttons()
	
	# Initialize command panel state
	hide_all_commands()
	
	print("Command panel initialized - " + str(CommandType.values().size()) + " commands available")
	
	# Update queue display
	update_queue_display()

func setup_command_buttons():
	# Connect all command buttons to their handlers
	var buttons = [
		cmd_move, 
		cmd_attack, 
		cmd_stop, 
		cmd_patrol, 
		cmd_gather,
		cmd_patrol_area,
		cmd_spawn,
		cmd_spell
	]
	
	var indices = [CommandType.MOVE, CommandType.ATTACK, CommandType.STOP, 
		CommandType.PATROL, CommandType.GATHER, CommandType.RETURN_TO_VILLAGE,
		CommandType.SPAWN, CommandType.USE_SPELL]
	
	for i in range(buttons.size()):
		if buttons[i]:
			buttons[i].pressed.connect(indices[i], _on_command_pressed)

func hide_all_commands():
	cmd_move.pressed = false
	cmd_attack.pressed = false
	cmd_stop.pressed = false
	cmd_patrol.pressed = false
	cmd_gather.pressed = false
	cmd_patrol_area.pressed = false
	cmd_spawn.pressed = false
	cmd_spell.pressed = false

func update_queue_display():
	# Update the queued commands display
	# Based on AoM queue system (max 50 commands typically)
	var queue_size = queued_commands.size()
	print("Command queue: " + str(queue_size) + "/50 commands")
	
	# Could update a visual queue indicator here

func _on_command_pressed(command_type: CommandType):
	current_command = command_type
	
	# Visual feedback - highlight selected command
	hide_all_commands()
	
	switch command_type:
		CommandType.MOVE:
			cmd_move.pressed = true
		CommandType.ATTACK:
			cmd_attack.pressed = true
		CommandType.STOP:
			cmd_stop.pressed = true
		CommandType.PATROL:
			cmd_patrol.pressed = true
		CommandType.GATHER:
			cmd_gather.pressed = true
		CommandType.RETURN_TO_VILLAGE:
			# Not a button, handled separately
		pass
		CommandType.SPAWN:
			cmd_spawn.pressed = true
		CommandType.USE_SPELL:
			cmd_spell.pressed = true
	END
	
	emit_signal_command_selected(command_type_to_string(command_type))

func command_type_to_string(ct: CommandType) -> String:
	switch ct:
		return "MOVE"
	"ATTACK"
	"STOP"
	"PATROL"
	"GATHER"
	"RETURN_TO_VILLAGE"
	"SPAWN"
	"USE_SPELL"
	END

func queue_command(command_type: CommandType):
	# Add command to queue (AoM supports queued commands)
	if queued_commands.size() < 50:  # AoM max queue length
		queued_commands.append(command_type)
		update_queue_display()
	else:
	print("Command queue full!")

func clear_command_queue():
	queued_commands.clear()
	update_queue_display()

func set_selected_unit(unit: Node3D):
	selected_unit = unit
	# Update command panel availability based on unit type
	update_command_availability(unit)

func update_command_availability(unit: Node3D):
	# Enable/disable commands based on unit type and status
	# Garrisonable units, military units, workers, etc.
	var is_military = unit and unit.has_method("is_military") and unit.is_military()
	var is_worker = unit and unit.has_method("is_worker") and unit.is_worker()
	
	# Enable/disable buttons based on unit capabilities
	cmd_move.disabled = not is_military and not is_worker
	cmd_attack.disabled = not is_military
	cmd_gather.disabled = not is_worker
	
	print("Command availability updated for unit: " + (unit.name if unit else "none"))
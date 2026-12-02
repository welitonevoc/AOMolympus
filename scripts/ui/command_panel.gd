# Command Panel Script - Age of Mythology: Olympus
# Represents the bottom control panel with unit commands

extends Control

# Exported UI references (set in editor)
@export var cmd_move: Button
@export var cmd_attack: Button
@export var cmd_stop: Button
@export var cmd_patrol: Button
@export var cmd_gather: Button
@export var cmd_patrol_area: Button
@export var cmd_spawn: Button
@export var cmd_spell: Button

# Signals
signal command_selected(command: String, target: Node3D)
signal queue_updated()

# Available commands based on AoM gameplay data
enum CommandType {MOVE = 0, ATTACK = 1, STOP = 2, PATROL = 3, GATHER = 4, RETURN_TO_VILLAGE = 5, SPAWN = 6, USE_SPELL = 7, RELIGIOUS = 8}

# Current selection
var selected_unit: Node3D = null
var current_command: CommandType = CommandType.MOVE
var queued_commands: Array[CommandType] = []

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
	setup_command_buttons()
	hide_all_commands()
	update_queue_display()
	print("Command panel initialized - " + str(CommandType.values().size()) + " commands available")

func setup_command_buttons():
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
	var indices = [
		CommandType.MOVE,
		CommandType.ATTACK,
		CommandType.STOP,
		CommandType.PATROL,
		CommandType.GATHER,
		CommandType.RETURN_TO_VILLAGE,
		CommandType.SPAWN,
		CommandType.USE_SPELL
	]
	for i in range(buttons.size()):
		if buttons[i]:
			buttons[i].pressed.connect(indices[i], _on_command_pressed)

func hide_all_commands():
	cmd_move.button_pressed = false
	cmd_attack.button_pressed = false
	cmd_stop.button_pressed = false
	cmd_patrol.button_pressed = false
	cmd_gather.button_pressed = false
	cmd_patrol_area.button_pressed = false
	cmd_spawn.button_pressed = false
	cmd_spell.button_pressed = false

func update_queue_display():
	var size = queued_commands.size()
	print("Command queue: " + str(size) + "/50 commands")

func _on_command_pressed(command_type: CommandType):
	current_command = command_type
	hide_all_commands()
	match command_type:
		CommandType.MOVE:
			cmd_move.button_pressed = true
		CommandType.ATTACK:
			cmd_attack.button_pressed = true
		CommandType.STOP:
			cmd_stop.button_pressed = true
		CommandType.PATROL:
			cmd_patrol.button_pressed = true
		CommandType.GATHER:
			cmd_gather.button_pressed = true
		CommandType.RETURN_TO_VILLAGE:
			pass
		CommandType.SPAWN:
			cmd_spawn.button_pressed = true
		CommandType.USE_SPELL:
			cmd_spell.button_pressed = true
		_:
			pass
	command_selected.emit(command_type_to_string(command_type), null)

func command_type_to_string(ct: CommandType) -> String:
	match ct:
		CommandType.MOVE:
			return "MOVE"
		CommandType.ATTACK:
			return "ATTACK"
		CommandType.STOP:
			return "STOP"
		CommandType.PATROL:
			return "PATROL"
		CommandType.GATHER:
			return "GATHER"
		CommandType.RETURN_TO_VILLAGE:
			return "RETURN_TO_VILLAGE"
		CommandType.SPAWN:
			return "SPAWN"
		CommandType.USE_SPELL:
			return "USE_SPELL"
		CommandType.RELIGIOUS:
			return "RELIGIOUS"
		_:
			return "UNKNOWN"

func queue_command(command_type: CommandType):
	if queued_commands.size() < 50:
		queued_commands.append(command_type)
		update_queue_display()
	else:
		print("Command queue full!")

func clear_command_queue():
	queued_commands.clear()
	update_queue_display()

func set_selected_unit(unit: Node3D):
	selected_unit = unit
	update_command_availability(unit)

func update_command_availability(unit: Node3D):
	var is_military = unit and unit.has_method("is_military") and unit.is_military()
	var is_worker = unit and unit.has_method("is_worker") and unit.is_worker()
	cmd_move.disabled = not is_military and not is_worker
	cmd_attack.disabled = not is_military
	cmd_gather.disabled = not is_worker
	print("Command availability updated for unit: " + (unit.name if unit else "none"))

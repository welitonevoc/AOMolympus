class_name CombatSystem
extends Node

signal unit_attacked(attacker: Node, target: Node, damage: float)
signal unit_died(unit: Node)

var min_damage: float = 1.0

func calculate_damage(attacker: Node, target: Node) -> float:
	var attack_val = attacker.get("attack")
	if attack_val == null: attack_val = 0.0
	var armor_val = target.get("armor")
	if armor_val == null: armor_val = 0.0
	var damage = float(attack_val) - float(armor_val)
	if damage < min_damage:
		damage = min_damage
	return damage

func apply_damage(target: Node, damage: float) -> void:
	var current_hp = target.get("hp")
	if current_hp == null: current_hp = 0.0
	current_hp = float(current_hp) - damage
	target.set("hp", current_hp)
	if current_hp <= 0:
		unit_died.emit(target)

func attack(attacker: Node, target: Node) -> void:
	var damage = calculate_damage(attacker, target)
	apply_damage(target, damage)
	unit_attacked.emit(attacker, target, damage)

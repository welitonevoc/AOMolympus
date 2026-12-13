extends Node3D
## Predador neutro (lobo, leao, hiena, urso, crocodilo) como nos mapas do AoM:
## fica perto do covil e ataca unidades que chegarem perto; persegue com limite (leash).

const STATS: Dictionary = {
	"wolf": {"hp": 90.0, "dmg": 7.0, "speed": 4.6, "aggro": 9.0, "color": "#6b7280", "scale": 0.9},
	"lion": {"hp": 140.0, "dmg": 12.0, "speed": 5.2, "aggro": 10.0, "color": "#d4a24c", "scale": 1.1},
	"hyena": {"hp": 100.0, "dmg": 8.0, "speed": 4.8, "aggro": 9.0, "color": "#a8845a", "scale": 0.9},
	"bear": {"hp": 220.0, "dmg": 16.0, "speed": 3.8, "aggro": 8.0, "color": "#4a3427", "scale": 1.4},
	"crocodile": {"hp": 200.0, "dmg": 14.0, "speed": 3.2, "aggro": 7.0, "color": "#3f6b3a", "scale": 1.3},
	"hippo": {"hp": 240.0, "dmg": 14.0, "speed": 4.0, "aggro": 6.5, "color": "#6b5f66", "scale": 1.35},
}
const LEASH: float = 28.0
const ATTACK_RANGE: float = 1.6

var species: String = "wolf"
var faction: String = "wild"
var hp: float = 100.0
var _stats: Dictionary = {}
var _lair: Vector3 = Vector3.ZERO
var _wander_target: Vector3 = Vector3.ZERO
var _wander_timer: float = 0.0
var _walk_phase: float = 0.0
var _visual_root: Node3D = null
var _anim_player: AnimationPlayer = null
var _scan_timer: float = 0.0
var _attack_cd: float = 0.0
var _target: Node3D = null


func setup(p_species: String) -> void:
	species = p_species
	_stats = STATS.get(species, STATS["wolf"])
	hp = float(_stats["hp"])


func _ready() -> void:
	add_to_group("predators")
	add_to_group("attackable")
	_lair = global_position
	_wander_target = _lair
	var sc: float = float(_stats.get("scale", 1.0))

	_visual_root = ModelLibrary.create_fauna_placeholder(species)
	_visual_root.scale = Vector3.ONE * sc
	add_child(_visual_root)
	_anim_player = _find_anim_player(_visual_root)
	_play_anim("idle")

	# Colisão clicável para seleção e ataque
	var col_body := StaticBody3D.new()
	col_body.collision_layer = 1
	col_body.collision_mask = 0
	var col_shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.6 * sc, 1.2 * sc, 0.9 * sc)
	col_shape.shape = box
	col_shape.position = Vector3(0.0, 0.6 * sc, 0.0)
	col_body.add_child(col_shape)
	add_child(col_body)


func is_dead() -> bool:
	return hp <= 0.0


func take_damage(amount: float, _attacker_faction: String = "", _attacker_pantheon: String = "", _damage_type: String = "hack") -> void:
	hp -= amount
	if hp <= 0.0:
		queue_free()


func _physics_process(delta: float) -> void:
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = 0.5
		_target = _find_target()
	var dest: Vector3 = _wander_target
	var move_speed: float = float(_stats["speed"]) * 0.45
	if is_instance_valid(_target) and not _target.is_dead():
		dest = _target.global_position
		move_speed = float(_stats["speed"])
		if global_position.distance_to(_lair) > LEASH:
			_target = null
			dest = _lair
	else:
		_wander_timer -= delta
		if _wander_timer <= 0.0:
			_wander_timer = randf_range(2.5, 5.5)
			var ang := randf() * TAU
			var rad := randf_range(2.0, 7.0)
			_wander_target = _lair + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
	var to: Vector3 = dest - global_position
	to.y = 0.0
	var dist: float = to.length()
	if is_instance_valid(_target) and dist <= ATTACK_RANGE:
		if dist > 0.05:
			rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 0.2)
		_play_anim("attack")
		if _attack_cd <= 0.0:
			_attack_cd = 1.2
			_target.take_damage(float(_stats["dmg"]), "wild")
		global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)
		return
	if dist > 0.6:
		var step: Vector3 = to.normalized() * move_speed * delta
		global_position.x += step.x
		global_position.z += step.z
		rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 0.14)
		_play_anim("walk")
	else:
		_play_anim("idle")
	global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)


func _find_target() -> Node3D:
	var best: Node3D = null
	var best_d: float = float(_stats["aggro"])
	for u in get_tree().get_nodes_in_group("units"):
		if not is_instance_valid(u) or not (u is UnitActor) or u.is_dead():
			continue
		var d: float = global_position.distance_to(u.global_position)
		if d < best_d:
			best_d = d
			best = u
	return best

func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_anim_player(child)
		if found:
			return found
	return null

func _play_anim(anim_key: String) -> void:
	if _anim_player == null:
		return
	for a in _anim_player.get_animation_list():
		if a.to_lower().contains(anim_key):
			if _anim_player.current_animation != a:
				_anim_player.play(a)
			return

func _apply_fauna_texture(root: Node) -> void:
	var tex_dir := "res://models/fauna/%s/textures" % species
	var dir := DirAccess.open(tex_dir)
	if dir == null:
		return
	var tex: Texture2D = null
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.to_lower().ends_with(".png"):
			tex = load(tex_dir + "/" + fname) as Texture2D
			if tex:
				break
		fname = dir.get_next()
	dir.list_dir_end()
	if tex == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.roughness = 0.85
	_set_mesh_material(root, mat)

func _set_mesh_material(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_set_mesh_material(child, mat)

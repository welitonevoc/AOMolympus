extends Node3D
## Predador neutro (lobo, leao, hiena, urso, crocodilo, etc.) como nos mapas do AoM:
## fica perto do covil e ataca unidades que chegarem perto; persegue com limite (leash).
## Usa os modelos 3D oficiais do AoM extraidos de /sdcard/aom/models/models.bar.
## Toca animacoes do GLB (idle, walk, attack) e deixa carcaça ao morrer.

const STATS: Dictionary = {
	"wolf": {"hp": 90.0, "dmg": 7.0, "speed": 4.6, "aggro": 9.0, "color": "#6b7280", "scale": 0.9},
	"lion": {"hp": 140.0, "dmg": 12.0, "speed": 5.2, "aggro": 10.0, "color": "#d4a24c", "scale": 1.1},
	"hyena": {"hp": 100.0, "dmg": 8.0, "speed": 4.8, "aggro": 9.0, "color": "#a8845a", "scale": 0.9},
	"bear": {"hp": 220.0, "dmg": 16.0, "speed": 3.8, "aggro": 8.0, "color": "#4a3427", "scale": 1.4},
	"crocodile": {"hp": 200.0, "dmg": 14.0, "speed": 3.2, "aggro": 7.0, "color": "#3f6b3a", "scale": 1.3},
	"polar_bear": {"hp": 260.0, "dmg": 18.0, "speed": 3.6, "aggro": 8.0, "color": "#dfe6e9", "scale": 1.45},
}
const LEASH: float = 28.0
const ATTACK_RANGE: float = 1.6

enum AnimState { IDLE, WALK, ATTACK }

var species: String = "wolf"
var hp: float = 100.0
var _stats: Dictionary = {}
var _lair: Vector3 = Vector3.ZERO
var _scan_timer: float = 0.0
var _attack_cd: float = 0.0
var _target: Node3D = null
var _visual_holder: Node3D = null
var _anim_player: AnimationPlayer = null
var _anim_state: AnimState = AnimState.IDLE
var _model_root: Node3D = null
var _is_dying: bool = false


func setup(p_species: String) -> void:
	species = p_species
	_stats = STATS.get(species, STATS["wolf"])
	hp = float(_stats["hp"])


func _ready() -> void:
	add_to_group("predators")
	_lair = global_position
	_visual_holder = Node3D.new()
	_visual_holder.name = "VisualHolder"
	add_child(_visual_holder)
	# Tenta usar o modelo 3D oficial do AoM; se nao houver, usa a silhueta procedural.
	var official: Node3D = _create_official_model()
	if official != null:
		_visual_holder.add_child(official)
		_model_root = official
		# Configura AnimationPlayer do modelo oficial
		_anim_player = _model_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if _anim_player != null:
			_setup_animations()
	else:
		_create_fallback_model()


func _create_official_model() -> Node3D:
	var candidates: Array[String] = [
		"res://models/fauna/%s/%s_base.glb" % [species, species],
	]
	var aliases: Dictionary = {
		"hyena": "wolf",
		"polar_bear": "bear",
	}
	var alias_id: String = String(aliases.get(species, ""))
	if not alias_id.is_empty():
		candidates.append("res://models/fauna/%s/%s_base.glb" % [alias_id, alias_id])
	for path in candidates:
		if not ResourceLoader.exists(path):
			continue
		var packed: PackedScene = ResourceLoader.load(path) as PackedScene
		if packed == null:
			continue
		var inst: Node3D = packed.instantiate() as Node3D
		if inst == null:
			continue
		# GLB models from AoM extractor are already oriented with -Z forward (Godot convention)
		# via GLTFDocument runtime load or editor import. No extra rotation needed.
		return inst
	return null


func _setup_animations() -> void:
	if _anim_player == null:
		return
	var anims: PackedStringArray = _anim_player.get_animation_list()
	# Animacoes tipicas do AoM: "idle", "walk", "run", "attack", "death"
	# Toca idle em loop como padrao
	if anims.has("idle"):
		_anim_player.play("idle")
		_anim_state = AnimState.IDLE
	elif anims.size() > 0:
		# Fallback: toca a primeira animacao disponivel
		_anim_player.play(anims[0])
		_anim_state = AnimState.IDLE


func _play_anim(state: AnimState) -> void:
	if _anim_player == null or _anim_state == state:
		return
	var anims: PackedStringArray = _anim_player.get_animation_list()
	match state:
		AnimState.WALK:
			if anims.has("walk"):
				_anim_player.play("walk")
				_anim_state = AnimState.WALK
			elif anims.has("run"):
				_anim_player.play("run")
				_anim_state = AnimState.WALK
		AnimState.ATTACK:
			if anims.has("attack"):
				_anim_player.play("attack")
				_anim_state = AnimState.ATTACK
		AnimState.IDLE:
			if anims.has("idle"):
				_anim_player.play("idle")
				_anim_state = AnimState.IDLE


func _create_fallback_model() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(String(_stats.get("color", "#6b7280")))
	mat.roughness = 0.9
	var sc: float = float(_stats.get("scale", 1.0))
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.3 * sc
	cap.height = 1.2 * sc
	body.mesh = cap
	body.material_override = mat
	# Orientado ao longo do eixo Z (frente do animal em -Z para coincidir com Godot)
	body.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	body.position = Vector3(0.0, 0.55 * sc, 0.0)
	_visual_holder.add_child(body)
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.22 * sc
	hs.height = 0.44 * sc
	head.mesh = hs
	head.material_override = mat
	head.position = Vector3(0.0, 0.7 * sc, -0.65 * sc)
	_visual_holder.add_child(head)


func is_dead() -> bool:
	return hp <= 0.0


func take_damage(amount: float, _attacker_faction: String = "", _attacker_pantheon: String = "", _damage_type: String = "hack") -> void:
	hp -= amount
	if hp <= 0.0 and not _is_dying:
		_die()


func _die() -> void:
	_is_dying = true
	# Toca animacao de morte se disponivel
	if _anim_player != null:
		var anims: PackedStringArray = _anim_player.get_animation_list()
		if anims.has("death"):
			_anim_player.play("death")
		elif anims.has("die"):
			_anim_player.play("die")
	# Deixa carcaça como recurso de comida (pode ser coletado por aldeoes)
	_spawn_carcass()
	# Remove o predador apos um curto delay para a animacao de morte tocar
	call_deferred("queue_free")


func _spawn_carcass() -> void:
	# Cria um ResourceNode do tipo "food" com a variante do predador
	# Usa a mesma logica de ResourceNode para carcaças
	var carcass_script = preload("res://scripts/entities/resource_node.gd")
	var carcass := carcass_script.new()
	# Quantidade de comida baseada no HP maximo do predador
	var food_amount: float = float(_stats["hp"]) * 0.8  # 80% do HP maximo como comida
	carcass.setup("food", food_amount, species)
	carcass.global_position = global_position
	carcass.add_to_group("resources")
	# Adiciona ao mesmo pai do predador (_entities_root)
	if get_parent() != null:
		get_parent().add_child(carcass)
	else:
		get_tree().current_scene.add_child(carcass)


func _physics_process(delta: float) -> void:
	if _is_dying:
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = 0.5
		_target = _find_target()
	var dest: Vector3 = _lair
	var moving: bool = false
	if is_instance_valid(_target) and not _target.is_dead():
		dest = _target.global_position
		if global_position.distance_to(_lair) > LEASH:
			_target = null
			dest = _lair
		else:
			moving = true
	var to: Vector3 = dest - global_position
	to.y = 0.0
	var dist: float = to.length()
	if is_instance_valid(_target) and dist <= ATTACK_RANGE:
		if _attack_cd <= 0.0:
			_attack_cd = 1.2
			_play_anim(AnimState.ATTACK)
			_target.take_damage(float(_stats["dmg"]), "wild")
		else:
			_play_anim(AnimState.IDLE)
		return
	if dist > 0.6 and moving:
		var step: Vector3 = to.normalized() * float(_stats["speed"]) * delta
		global_position.x += step.x
		global_position.z += step.z
		rotation.y = lerp_angle(rotation.y, atan2(-to.z, to.x), 0.2)
		_play_anim(AnimState.WALK)
	else:
		_play_anim(AnimState.IDLE)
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

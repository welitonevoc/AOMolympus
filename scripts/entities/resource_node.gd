extends StaticBody3D
## Deposito de recurso coletavel no mapa (food, wood ou gold).
## Para animais de caça (hunt): tem HP, deve ser morto antes de virar carcaça coletável.

signal depleted(node: Node)

const MapEcology = preload("res://scripts/world/olympus_map_ecology.gd")

@export var resource_kind: String = "wood"
@export var max_amount: float = 450.0

var remaining: float = 450.0
var variant: String = ""
var _tree_felled: bool = false
var _visual_root: Node3D
var _highlight_ring: MeshInstance3D

# HP system for huntable animals (kind="hunt" in MapEcology.SPECIES)
var _hp: float = 0.0
var _max_hp: float = 0.0
var _is_huntable: bool = false
var _dead: bool = false


func setup(kind: String, amount: float, p_variant: String = "") -> void:
	variant = p_variant
	resource_kind = kind
	max_amount = amount
	remaining = amount

	# Inicializa HP para animais de caça (hunt)
	_is_huntable = (kind == "food" and not variant.is_empty() and is_fauna_animal())
	if _is_huntable:
		var sp_info: Dictionary = MapEcology.SPECIES.get(variant, {})
		_max_hp = float(sp_info.get("food", 300.0))  # HP baseado na quantidade de comida
		_hp = _max_hp
		_dead = false


func _ready() -> void:
	add_to_group("resources")
	if variant in ["fish", "whale", "orca", "shark", "seal", "sea_turtle"]:
		position.y = -0.35
	else:
		# Encaixa a base do recurso perfeitamente na superficie do relevo
		position.y = BiomeMapGenerator.get_height(position.x, position.z)

	# Camada 2: Recursos coletaveis (colide com CharacterBody3D das unidades e raios do mouse)
	collision_layer = 2
	collision_mask = 0

	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	var is_animal: bool = is_fauna_animal()
	if resource_kind == "gold":
		# Minas de ouro tem pegada de 2.2m com altura de 2.0m para permitir passagem fluida de aldeões
		cyl.radius = 1.6
		cyl.height = 2.2
	elif resource_kind == "wood":
		# Arvores tem tronco solido de 0.65m para evitar que unidades atravessem o tronco
		cyl.radius = 0.65
		cyl.height = 4.2
	elif is_animal:
		cyl.radius = 0.55
		cyl.height = 1.4
	else:
		cyl.radius = 0.95
		cyl.height = 1.8

	shape.shape = cyl
	shape.position = Vector3(0.0, cyl.height * 0.5, 0.0)
	add_child(shape)

	_visual_root = ModelLibrary.create_resource_visual(resource_kind, variant)
	add_child(_visual_root)

	# Configura AnimationPlayer para animais com modelos GLB oficiais (idle/walk)
	if is_fauna_animal():
		_anim_player = _visual_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if _anim_player != null:
			var anims: PackedStringArray = _anim_player.get_animation_list()
			if anims.has("idle"):
				_anim_player.play("idle")
				_anim_player.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
				_has_real_animations = true
			elif anims.size() > 0:
				_anim_player.play(anims[0])
				_anim_player.get_animation(anims[0]).loop_mode = Animation.LOOP_LINEAR
				_has_real_animations = true

	_highlight_ring = _create_ring(cyl.radius * 1.35, _color_for_kind())
	_highlight_ring.visible = false
	add_child(_highlight_ring)


var _flee_timer: float = 0.0
var _flee_direction: Vector3 = Vector3.ZERO
var _is_carcass: bool = false
var _death_tween: Tween = null
var _graze_timer: float = 0.0
var _graze_direction: Vector3 = Vector3.ZERO
var _anim_player: AnimationPlayer = null
var _has_real_animations: bool = false


func is_fauna_animal() -> bool:
	if resource_kind != "food":
		return false
	if variant in ["", "berry", "berries", "fish", "whale", "orca", "shark", "seal", "sea_turtle"]:
		return false
	var sp_info: Dictionary = MapEcology.SPECIES.get(variant, {})
	var k: String = String(sp_info.get("kind", ""))
	return k in ["herd", "hunt"]


func is_dead() -> bool:
	return _dead


func take_damage(amount: float, _attacker_faction: String = "", _attacker_pantheon: String = "", _damage_type: String = "hack") -> void:
	if not _is_huntable or _dead:
		return
	_hp -= amount
	if _hp <= 0.0:
		_die()


func _die() -> void:
	_dead = true
	_is_carcass = true
	# Animal de caça tomba em carcaça ao ser abatido
	if _visual_root != null and is_instance_valid(_visual_root):
		if _death_tween != null and _death_tween.is_valid():
			_death_tween.kill()
		_death_tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		_death_tween.parallel().tween_property(_visual_root, "rotation_degrees:z", 90.0, 0.45)
		_death_tween.parallel().tween_property(_visual_root, "position:y", 0.12, 0.45)
	# Toca animação de morte se disponível
	if _has_real_animations and _anim_player != null:
		var anims: PackedStringArray = _anim_player.get_animation_list()
		if anims.has("death"):
			_anim_player.play("death")
		elif anims.has("die"):
			_anim_player.play("die")


func _process(delta: float) -> void:
	if not is_fauna_animal() or _is_carcass:
		return

	var moving: bool = false

	if _flee_timer > 0.0:
		_flee_timer -= delta
		var next_pos := global_position + _flee_direction * (4.2 * delta)
		if not MapEcology.is_water(next_pos.x, next_pos.z):
			global_position = next_pos
			global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)
			moving = true
		else:
			_flee_direction = -_flee_direction
			if _visual_root != null and _flee_direction.length_squared() > 0.001:
				_visual_root.look_at(global_position + _flee_direction, Vector3.UP)
	else:
		# Comportamento natural de pastoreio calmo (move-se devagar aleatoriamente)
		_graze_timer -= delta
		if _graze_timer <= 0.0:
			_graze_timer = randf_range(4.0, 9.0)
			if randf() < 0.45:
				var ang: float = randf_range(0.0, TAU)
				_graze_direction = Vector3(cos(ang), 0.0, sin(ang))
				if _visual_root != null and _graze_direction.length_squared() > 0.001:
					_visual_root.look_at(global_position + _graze_direction, Vector3.UP)
			else:
				_graze_direction = Vector3.ZERO
		if _graze_direction.length_squared() > 0.01:
			var next_pos := global_position + _graze_direction * (0.85 * delta)
			if not MapEcology.is_water(next_pos.x, next_pos.z):
				global_position = next_pos
				global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)
				moving = true
			else:
				_graze_direction = Vector3.ZERO

	# Toca animacoes reais do GLB se disponiveis, caso contrario usa bobbing procedural
	if _has_real_animations and _anim_player != null:
		if moving:
			var anims: PackedStringArray = _anim_player.get_animation_list()
			if anims.has("walk"):
				_anim_player.play("walk")
				_anim_player.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
			elif anims.has("run"):
				_anim_player.play("run")
				_anim_player.get_animation("run").loop_mode = Animation.LOOP_LINEAR
		else:
			if _anim_player.get_animation("idle") != null:
				_anim_player.play("idle")
				_anim_player.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
	else:
		# Bobbing procedural como fallback
		if moving:
			var t_walk: float = Time.get_ticks_msec() * 0.007
			_visual_root.position.y = absf(sin(t_walk)) * 0.06
			_visual_root.rotation.x = sin(t_walk) * 0.05
			_visual_root.rotation.z = cos(t_walk * 0.5) * 0.04
		else:
			_visual_root.position.y = 0.0
			_visual_root.rotation.x = 0.0
			_visual_root.rotation.z = 0.0


func harvest(requested: float) -> float:
	if remaining <= 0.0:
		return 0.0

	var is_animal: bool = is_fauna_animal()

	# Animais de caça (hunt) só podem ser coletados APÓS serem mortos (virar carcaça)
	if _is_huntable and not _is_carcass:
		return 0.0  # Animal vivo: não pode ser coletado, deve ser atacado primeiro

	if resource_kind == "wood" and not _tree_felled:
		_tree_felled = true
		var stump: Node3D = ModelLibrary.create_stump_visual()
		add_child(stump)
		if _visual_root != null and is_instance_valid(_visual_root):
			var fall_tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			fall_tw.parallel().tween_property(_visual_root, "rotation_degrees:z", 82.0, 0.85)
			fall_tw.parallel().tween_property(_visual_root, "position:y", 0.25, 0.85)

	# Mecânica Canônica AoM: Rebanho (herd) vira carcaça na primeira coleta
	# Animais de caça (hunt) já viraram carcaça ao morrer (via take_damage)
	if is_animal and not _is_carcass and not _is_huntable:
		_is_carcass = true
		# Animal de rebanho tomba em carcaça ao ser abatido
		if _visual_root != null and is_instance_valid(_visual_root):
			if _death_tween != null and _death_tween.is_valid():
				_death_tween.kill()
			_death_tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			_death_tween.parallel().tween_property(_visual_root, "rotation_degrees:z", 90.0, 0.45)
			_death_tween.parallel().tween_property(_visual_root, "position:y", 0.12, 0.45)

	var taken: float = minf(requested, remaining)
	remaining -= taken
	if resource_kind != "wood" and not is_animal:
		var ratio: float = clampf(remaining / maxf(1.0, max_amount), 0.35, 1.0)
		if _visual_root != null:
			_visual_root.scale = Vector3.ONE * ratio
	elif is_animal and _is_carcass:
		var ratio: float = clampf(remaining / maxf(1.0, max_amount), 0.4, 1.0)
		if _visual_root != null:
			_visual_root.scale = Vector3(ratio, 1.0, ratio)

	if remaining <= 0.01:
		depleted.emit(self)
		queue_free()
	return taken


func is_depleted() -> bool:
	return remaining <= 0.01 or is_queued_for_deletion()


func flash_target() -> void:
	if _highlight_ring == null:
		return
	_highlight_ring.visible = true
	var tw := create_tween()
	tw.tween_interval(0.55)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_highlight_ring):
			_highlight_ring.visible = false
	)


func trigger_panic_flee(threat_pos: Vector3) -> void:
	if not is_fauna_animal() or _is_carcass:
		return
	var away := global_position - threat_pos
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
	_flee_direction = away.normalized()
	_flee_timer = randf_range(1.2, 2.0)
	if _visual_root != null:
		_visual_root.look_at(global_position + _flee_direction, Vector3.UP)


func get_display_name() -> String:
	match resource_kind:
		"food":
			if variant == "berry":
				return "Arbusto de Frutas"
			elif variant in ["fish", "whale"]:
				return "Cardume de Peixes" if variant == "fish" else "Baleia Gigante"
			elif variant != "":
				var suffix := " (Carcaça)" if _is_carcass else ""
				return "%s%s" % [variant.capitalize(), suffix]
			return "Alimento Natural"
		"gold":
			return "Mina de Ouro"
		_:
			return "Bosque de Madeira"


func _color_for_kind() -> Color:
	match resource_kind:
		"food":
			return Color("#ef4444")
		"gold":
			return Color("#facc15")
		_:
			return Color("#22c55e")


func _create_ring(radius: float, col: Color) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius = radius - 0.1
	torus.outer_radius = radius
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.2
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var inst := MeshInstance3D.new()
	inst.mesh = torus
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.08, 0.0)
	return inst

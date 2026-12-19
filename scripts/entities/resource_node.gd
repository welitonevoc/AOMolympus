class_name ResourceNode
extends StaticBody3D
## Deposito de recurso coletavel no mapa (food, wood ou gold).

signal depleted(node: Node)

# Textura original do AoM: shadow select circle (decal projetado no chao sob recursos selecionados)
var _sel_circle_tex: Texture2D = load("res://assets/textures/misc/shadow select circle 128x128.png")

const MapEcology = preload("res://scripts/world/olympus_map_ecology.gd")

@export var resource_kind: String = "wood"
@export var max_amount: float = 450.0

var remaining: float = 450.0
var variant: String = ""
var fatten_capacity: float = 0.0
var fatten_rate: float = 0.55
var auto_gather_rate: float = 0.0
var _tree_felled: bool = false
var _visual_root: Node3D
var _highlight_ring: MeshInstance3D


func setup(kind: String, amount: float, p_variant: String = "") -> void:
	variant = p_variant
	resource_kind = kind
	max_amount = amount
	remaining = amount
	if variant == "goat":
		fatten_capacity = 300.0
		fatten_rate = 0.25
		auto_gather_rate = 0.25
	else:
		fatten_capacity = amount * 1.5
		fatten_rate = 0.55


func _ready() -> void:
	add_to_group("resources")
	if variant in ["fish", "whale"]:
		position.y = AomOfficialTables.get_active_sea_level()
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
	if resource_kind == "wood":
		_apply_mobile_tree_lod(_visual_root)
	_base_visual_y = _visual_root.position.y
	if is_animal:
		_anim_player = _find_anim_player(_visual_root)
		_play_animal_anim("idle")

	_highlight_ring = _create_ring(cyl.radius * 1.35, _color_for_kind())
	_highlight_ring.visible = false
	add_child(_highlight_ring)


var _base_visual_y: float = 0.0
var _flee_timer: float = 0.0
var _flee_direction: Vector3 = Vector3.ZERO
var _is_carcass: bool = false
var _death_tween: Tween = null
var _graze_timer: float = 0.0
var _graze_direction: Vector3 = Vector3.ZERO

# Mecânica oficial AoM de Herdables (cabras, ovelhas, porcos, vacas): conversão, engorda e movimento controlado
var owner_faction: String = "gaia"
var _move_target: Vector3 = Vector3.ZERO
var _has_move_target: bool = false
var _convert_check_timer: float = 0.5
var _anim_player: AnimationPlayer = null
var _current_anim_state: String = ""


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node == null:
		return null
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found: AnimationPlayer = _find_anim_player(child)
		if found != null:
			return found
	return null


func _play_animal_anim(state: String) -> void:
	if _current_anim_state == state:
		return
	_current_anim_state = state
	if _anim_player == null or not is_instance_valid(_anim_player):
		return
	for anim_name in _anim_player.get_animation_list():
		if String(anim_name).to_lower().contains(state):
			_anim_player.play(anim_name)
			return


func is_herdable() -> bool:
	if resource_kind != "food":
		return false
	var sp_info: Dictionary = MapEcology.SPECIES.get(variant, {})
	return String(sp_info.get("kind", "")) == "herd"


func set_selected(selected: bool) -> void:
	if _highlight_ring != null:
		_highlight_ring.visible = selected


func command_move(target_pos: Vector3) -> void:
	if not is_herdable() or _is_carcass:
		return
	_move_target = target_pos
	_has_move_target = true
	_graze_direction = Vector3.ZERO
	_flee_timer = 0.0


func is_fauna_animal() -> bool:
	if resource_kind != "food":
		return false
	if variant in ["", "berry", "berries", "fish", "whale"]:
		return false
	var sp_info: Dictionary = MapEcology.SPECIES.get(variant, {})
	var k: String = String(sp_info.get("kind", ""))
	return k in ["herd", "hunt"]


func _process(delta: float) -> void:
	if not is_fauna_animal() or _is_carcass:
		return

	# 1. Conversão automática (Gaia -> Jogador) e engorda (Fatten) de Herdables (AoM original)
	if is_herdable():
		if owner_faction == "gaia":
			_convert_check_timer -= delta
			if _convert_check_timer <= 0.0:
				_convert_check_timer = 0.65
				var tree: SceneTree = get_tree()
				if tree != null:
					for u in tree.get_nodes_in_group("faction_player"):
						if is_instance_valid(u) and u is Node3D:
							if (u as Node3D).global_position.distance_squared_to(global_position) <= 144.0:
								owner_faction = "player"
								flash_target()
								GameState.notify("%s convertido! Selecione para guiar até a base." % get_display_name(), false)
								break
		else:
			if remaining > 0.0 and remaining < fatten_capacity:
				remaining = minf(fatten_capacity, remaining + fatten_rate * delta)
			if auto_gather_rate > 0.0:
				_auto_gather_nearby_villagers(delta)

	# 2. Movimento comandado pelo jogador (Herdables convertidos)
	if _has_move_target and is_herdable():
		var to_target := Vector3(_move_target.x - global_position.x, 0.0, _move_target.z - global_position.z)
		var dist: float = to_target.length()
		if dist <= 0.85:
			_has_move_target = false
			_play_animal_anim("idle")
			if _visual_root != null:
				_visual_root.position.y = _base_visual_y
				_visual_root.rotation.x = 0.0
				_visual_root.rotation.z = 0.0
			return
		_play_animal_anim("walk")
		var dir: Vector3 = to_target / dist
		var next_pos: Vector3 = global_position + dir * (3.4 * delta)
		if not MapEcology.is_water(next_pos.x, next_pos.z):
			global_position = next_pos
			global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)
		else:
			_has_move_target = false
		if _visual_root != null:
			_visual_root.look_at(global_position - dir, Vector3.UP)
			var t_walk: float = Time.get_ticks_msec() * 0.012
			_visual_root.position.y = _base_visual_y + absf(sin(t_walk)) * 0.08
			_visual_root.rotation.x = sin(t_walk) * 0.06
		return

	if _flee_timer > 0.0:
		_flee_timer -= delta
		var next_pos := global_position + _flee_direction * (4.2 * delta)
		if not MapEcology.is_water(next_pos.x, next_pos.z):
			global_position = next_pos
			global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)
		else:
			_flee_direction = -_flee_direction
			if _visual_root != null and _flee_direction.length_squared() > 0.001:
				_visual_root.look_at(global_position - _flee_direction, Vector3.UP)
		if _visual_root != null and _flee_direction.length_squared() > 0.001:
			_visual_root.look_at(global_position - _flee_direction, Vector3.UP)
	else:
		# Comportamento natural de pastoreio calmo (move-se devagar aleatoriamente)
		_graze_timer -= delta
		if _graze_timer <= 0.0:
			_graze_timer = randf_range(4.0, 9.0)
			if randf() < 0.45:
				var ang: float = randf_range(0.0, TAU)
				_graze_direction = Vector3(cos(ang), 0.0, sin(ang))
				if _visual_root != null and _graze_direction.length_squared() > 0.001:
					_visual_root.look_at(global_position - _graze_direction, Vector3.UP)
			else:
				_graze_direction = Vector3.ZERO
				if _visual_root != null:
					_visual_root.position.y = _base_visual_y
					_visual_root.rotation.x = 0.0
					_visual_root.rotation.z = 0.0
		if _graze_direction.length_squared() > 0.01:
			var next_pos := global_position + _graze_direction * (0.85 * delta)
			if not MapEcology.is_water(next_pos.x, next_pos.z):
				global_position = next_pos
				global_position.y = BiomeMapGenerator.get_height(global_position.x, global_position.z)
			else:
				_graze_direction = Vector3.ZERO
			if _visual_root != null:
				var t_walk: float = Time.get_ticks_msec() * 0.007
				_visual_root.position.y = _base_visual_y + absf(sin(t_walk)) * 0.06
				_visual_root.rotation.x = sin(t_walk) * 0.05
				_visual_root.rotation.z = cos(t_walk * 0.5) * 0.04


func harvest(requested: float) -> float:
	if remaining <= 0.0:
		return 0.0

	var is_animal: bool = is_fauna_animal()
	var is_herdable_food: bool = is_herdable()

	if resource_kind == "wood" and not _tree_felled:
		_tree_felled = true
		var stump: Node3D = ModelLibrary.create_stump_visual()
		add_child(stump)
		if _visual_root != null and is_instance_valid(_visual_root):
			var fall_tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			fall_tw.parallel().tween_property(_visual_root, "rotation_degrees:z", 82.0, 0.85)
			fall_tw.parallel().tween_property(_visual_root, "position:y", 0.25, 0.85)

	# Mecânica Canônica AoM: Caça viva vs Carcaça de Alimento
	if is_animal and not is_herdable_food and not _is_carcass:
		_is_carcass = true
		set_physics_process(false)
		# Animal de caça tomba em carcaça ao ser abatido pelos caçadores
		if _visual_root != null and is_instance_valid(_visual_root):
			var anim_p := _visual_root.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if anim_p != null:
				anim_p.stop()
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
	elif is_animal and not is_herdable_food and _is_carcass:
		var ratio: float = clampf(remaining / maxf(1.0, max_amount), 0.4, 1.0)
		if _visual_root != null:
			_visual_root.scale = Vector3(ratio, 1.0, ratio)

	if remaining <= 0.01:
		depleted.emit(self)
		queue_free()
	return taken


func _auto_gather_nearby_villagers(delta: float) -> void:
	var scene_tree: SceneTree = get_tree()
	if scene_tree == null:
		return
	for node in scene_tree.get_nodes_in_group("faction_player"):
		if not is_instance_valid(node) or not node is UnitActor:
			continue
		var villager := node as UnitActor
		if villager.unit_kind != "villager" or villager.faction != "player":
			continue
		if villager.global_position.distance_squared_to(global_position) > 144.0:
			continue
		var gathered: float = minf(auto_gather_rate * delta, remaining)
		if gathered <= 0.0:
			return
		remaining -= gathered
		GameState.add_resource("food", gathered)
		if remaining <= 0.01:
			depleted.emit(self)
			queue_free()
			return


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
	if not bool(MapEcology.SPECIES.get(variant, {}).get("flees", true)):
		return
	var away := global_position - threat_pos
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
	_flee_direction = away.normalized()
	_flee_timer = randf_range(1.2, 2.0)
	if _visual_root != null:
		_visual_root.look_at(global_position - _flee_direction, Vector3.UP)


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
	var plane := PlaneMesh.new()
	plane.size = Vector2(radius * 2.0, radius * 2.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _sel_circle_tex
	mat.albedo_color = col
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_alpha = 1.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var inst := MeshInstance3D.new()
	inst.mesh = plane
	inst.material_override = mat
	inst.position = Vector3(0.0, 0.05, 0.0)
	return inst


func _apply_mobile_tree_lod(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		mi.visibility_range_end = 135.0
		mi.visibility_range_end_margin = 12.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for child in node.get_children():
		_apply_mobile_tree_lod(child)

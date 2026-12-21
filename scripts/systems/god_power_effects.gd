class_name GodPowerEffects
extends Node3D

## Efeitos de combate, VFX e SFX conectados aos sinais de GodPowerSystem.

signal area_effect_applied(power_id: String, target_pos: Vector3, radius: float, player_id: int)
signal sfx_requested(sound_name: String, target_pos: Vector3)
signal camera_shake_requested(intensity: float, duration: float)

const GodPowerCatalogScript = preload("res://scripts/systems/god_power_catalog.gd")

var _catalog: GodPowerCatalog

func _ready() -> void:
	_catalog = GodPowerCatalogScript.new()
	_catalog.load_catalog()

func bind_to_system(gp_system: Node) -> void:
	if gp_system == null:
		return
	if gp_system.has_signal("power_cast"):
		gp_system.connect("power_cast", _on_power_cast)
	if gp_system.has_signal("power_expired"):
		gp_system.connect("power_expired", _on_power_expired)

func _on_power_cast(power_id: String, target_pos: Vector3, player_id: int) -> void:
	var data: Dictionary = _catalog.get_power(power_id) if _catalog != null else {}
	var fields: Dictionary = data.get("fields", {}) if data is Dictionary else {}
	var radius: float = clampf(float(str(fields.get("radius", "12.0"))), 4.0, 60.0)
	var active_time: float = clampf(float(str(fields.get("activetime", "1.5"))), 0.4, 8.0)

	# VFX: anel/onda de choque escalada pelo raio real extraído de godpowers2/
	_spawn_ring_vfx(target_pos, radius, _accent_color(power_id), minf(active_time, 2.0), power_id)

	# SFX: usa o primeiro som real do soundset do .xmb quando presente
	var soundset: Variant = fields.get("soundset", null)
	if soundset is Array and not soundset.is_empty():
		sfx_requested.emit(String(soundset[0]), target_pos)
	elif soundset is String and not soundset.is_empty():
		sfx_requested.emit(soundset, target_pos)

	# Tremor de câmera para poderes sísmicos / meteoros
	if fields.has("rumbleheight"):
		var intensity: float = clampf(float(str(fields.get("rumbleheight", "0.25"))), 0.05, 1.5)
		camera_shake_requested.emit(intensity, minf(active_time, 4.0))

	# Hook de combate em área (dano/cura/buff conforme o poder)
	area_effect_applied.emit(power_id, target_pos, radius, player_id)

func _on_power_expired(_power_id: String, _player_id: int) -> void:
	pass

func _accent_color(power_id: String) -> Color:
	var pid: String = power_id.to_lower()
	if "bolt" in pid or "lightning" in pid or "frost" in pid:
		return Color("#60a5fa")
	if "heal" in pid or "restor" in pid or "gaia" in pid or "forest" in pid:
		return Color("#4ade80")
	if "meteor" in pid or "fire" in pid or "flaming" in pid or "earthquake" in pid:
		return Color("#f97316")
	return Color("#facc15")

func _vfx_texture_path(power_id: String) -> String:
	var pid: String = power_id.to_lower()
	if "bolt" in pid or "lightning" in pid or "storm" in pid:
		return "res://assets/textures/vfx/vfx_lightning.png"
	if "meteor" in pid or "earthquake" in pid:
		return "res://assets/textures/vfx/vfx_crater.png"
	if "heal" in pid or "eclipse" in pid or "restor" in pid:
		return "res://assets/textures/vfx/vfx_light_ray.png"
	return "res://assets/textures/vfx/vfx_ring.png"

func _spawn_ring_vfx(pos: Vector3, radius: float, color: Color, duration: float, power_id: String = "") -> void:
	var mesh_inst := MeshInstance3D.new()
	var tex_path: String = _vfx_texture_path(power_id)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(color.r, color.g, color.b, 0.9)
	if ResourceLoader.exists(tex_path):
		var plane := PlaneMesh.new()
		plane.size = Vector2(2.0, 2.0)
		mesh_inst.mesh = plane
		mat.albedo_texture = load(tex_path) as Texture2D
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	else:
		var torus := TorusMesh.new()
		torus.inner_radius = 0.72
		torus.outer_radius = 1.0
		mesh_inst.mesh = torus
	mesh_inst.material_override = mat
	mesh_inst.position = pos + Vector3(0.0, 0.25, 0.0)
	mesh_inst.scale = Vector3(0.5, 1.0, 0.5)
	add_child(mesh_inst)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(mesh_inst, "scale", Vector3(radius, 1.0, radius), duration)
	tween.tween_property(mat, "albedo_color:a", 0.0, duration)
	tween.chain().tween_callback(mesh_inst.queue_free)

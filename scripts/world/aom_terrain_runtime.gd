class_name AomTerrainRuntime
extends RefCounted
## Runtime compartilhado de terreno e materiais para os mapas RMS originais do AoM (res://data/rm/*.xs).
## Substitui o antigo gerador procedural BiomeMapGenerator sem inventar relevo ou geometria falsa.
## - Armazena o heightmap real gerado pelo RmsRuntime (interpolação triangular 1:1 com a malha).
## - Lê cores de água diretamente de res://data/aom_official/waterbodies.json (extraído de waterbodies.xmb).

const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")
const WATERBODIES_PATH: String = "res://data/aom_official/waterbodies.json"

static var _height_grid: int = 0
static var _height_half: float = 0.0
static var _height_step: float = 1.0
static var _height_data: PackedFloat32Array = PackedFloat32Array()
static var _water_colors_loaded: bool = false
static var _water_colors: Dictionary = {}


static func set_heightmap(grid_w: int, half: float, step: float, heights: PackedFloat32Array) -> void:
	_height_grid = grid_w
	_height_half = half
	_height_step = step
	_height_data = heights


static func clear_heightmap() -> void:
	_height_grid = 0
	_height_half = 0.0
	_height_step = 1.0
	_height_data = PackedFloat32Array()


## Altura Y do relevo em (x, z) no mundo; 0.0 se o terreno ainda não foi gerado.
static func get_height(x: float, z: float) -> float:
	if _height_grid <= 0 or _height_data.is_empty():
		return 0.0
	var fx: float = clampf((x + _height_half) / _height_step, 0.0, float(_height_grid) - 0.001)
	var fz: float = clampf((z + _height_half) / _height_step, 0.0, float(_height_grid) - 0.001)
	var gx: int = int(fx)
	var gz: int = int(fz)
	var tx: float = fx - float(gx)
	var tz: float = fz - float(gz)
	var w: int = _height_grid + 1
	var max_idx: int = _height_data.size() - 1
	var h00: float = _height_data[clampi(gz * w + gx, 0, max_idx)]
	var h10: float = _height_data[clampi(gz * w + gx + 1, 0, max_idx)]
	var h01: float = _height_data[clampi((gz + 1) * w + gx, 0, max_idx)]
	var h11: float = _height_data[clampi((gz + 1) * w + gx + 1, 0, max_idx)]
	# Mesma diagonal da malha: triângulos (00,10,11) e (00,11,01)
	if tx >= tz:
		return h00 + (h10 - h00) * tx + (h11 - h10) * tz
	return h00 + (h11 - h01) * tx + (h01 - h00) * tz


## Modificador de velocidade de terreno do AoM (1.0 = plano/normal, 0.68 = depressão alagada rasa, 0.85 = colina acentuada).
static func get_terrain_speed_modifier(x: float, z: float) -> float:
	var h: float = get_height(x, z)
	if h < -0.1:
		return 0.68
	elif h > 2.8:
		return 0.85
	return 1.0


static func make_terrain_material(biome: Dictionary, biome_id: String, map_seed: int) -> StandardMaterial3D:
	var g_col: Color = biome.get("ground_color", Color("#5d7d47")) as Color
	var earth_col: Color = (biome.get("plaza_player", Color("#8a795d")) as Color).darkened(0.25)
	if biome_id == "nordic_tundra":
		earth_col = Color("#7d8b96")
	elif biome_id == "erebus_volcanic":
		earth_col = Color("#2a2224")

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.72, 1.0])
	grad.colors = PackedColorArray([
		g_col.darkened(0.22),
		g_col,
		g_col.lightened(0.12),
		earth_col,
	])

	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = 4
	noise.frequency = 0.025
	noise.seed = map_seed

	var albedo_tex := NoiseTexture2D.new()
	albedo_tex.width = 512
	albedo_tex.height = 512
	albedo_tex.seamless = true
	albedo_tex.noise = noise
	albedo_tex.color_ramp = grad

	var norm_tex := NoiseTexture2D.new()
	norm_tex.width = 512
	norm_tex.height = 512
	norm_tex.seamless = true
	norm_tex.as_normal_map = true
	norm_tex.bump_strength = 5.0
	norm_tex.noise = noise

	var mat := StandardMaterial3D.new()
	mat.albedo_texture = albedo_tex
	mat.albedo_color = Color(1.0, 1.0, 1.0).lerp(g_col, 0.15)
	mat.normal_enabled = true
	mat.normal_texture = norm_tex
	mat.normal_scale = 0.85
	mat.uv1_scale = Vector3(24.0, 24.0, 24.0)
	mat.roughness = 0.92
	mat.metallic = 0.0
	return mat


static func _ensure_water_colors_loaded() -> void:
	if _water_colors_loaded:
		return
	_water_colors_loaded = true
	if not FileAccess.file_exists(WATERBODIES_PATH):
		return
	var f := FileAccess.open(WATERBODIES_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return
	var tokens: Variant = (parsed as Dictionary).get("strings_found", [])
	if not (tokens is Array):
		return
	var arr: Array = tokens as Array
	var current_name: String = ""
	for i: int in range(arr.size()):
		var t: String = String(arr[i]).strip_edges()
		if t.begins_with("ui\\"):
			if i > 0:
				current_name = String(arr[i - 1]).strip_edges().to_lower()
			continue
		if not current_name.is_empty():
			var parts: PackedStringArray = t.split(" ")
			if parts.size() == 3 and parts[0].is_valid_int() and parts[1].is_valid_int() and parts[2].is_valid_int():
				var r: float = clampf(float(parts[0].to_int()) / 255.0, 0.0, 1.0)
				var g: float = clampf(float(parts[1].to_int()) / 255.0, 0.0, 1.0)
				var b: float = clampf(float(parts[2].to_int()) / 255.0, 0.0, 1.0)
				_water_colors[current_name] = Color(r, g, b, 0.88)
				current_name = ""


static func waterbody_color(sea_type: String, fallback: Color) -> Color:
	_ensure_water_colors_loaded()
	var k: String = sea_type.strip_edges().to_lower()
	if _water_colors.has(k):
		return _water_colors[k] as Color
	# Fallback para nomes oficiais conhecidos caso waterbodies.json não contenha o token
	if k in ["mediterranean sea", "greek river", "norse river", "aegean sea", "tundra pool", "norwegian sea", "north atlantic ocean"]:
		return Color(0.0 / 255.0, 50.0 / 255.0, 170.0 / 255.0, 0.88)
	if k in ["egyptian nile", "savannah water hole", "red sea"]:
		return Color(0.0 / 255.0, 175.0 / 255.0, 235.0 / 255.0, 0.88)
	if k in ["egyptian nile shallow", "marsh pool"]:
		return Color(117.0 / 255.0, 168.0 / 255.0, 130.0 / 255.0, 0.86)
	if k == "styx river":
		return Color(2.0 / 255.0, 2.0 / 255.0, 2.0 / 255.0, 0.94)
	return fallback


static func make_water_material(biome: Dictionary, map_seed: int, sea_type: String = "") -> Material:
	var w_noise := FastNoiseLite.new()
	w_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	w_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	w_noise.fractal_octaves = 3
	w_noise.frequency = 0.045
	w_noise.seed = map_seed + 99

	var w_norm := NoiseTexture2D.new()
	w_norm.width = 256
	w_norm.height = 256
	w_norm.seamless = true
	w_norm.as_normal_map = true
	w_norm.bump_strength = 4.0
	w_norm.noise = w_noise

	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, specular_schlick_ggx;

uniform vec4 water_color : source_color = vec4(0.08, 0.34, 0.56, 0.92);
uniform vec4 deep_color : source_color = vec4(0.03, 0.16, 0.32, 0.96);
uniform sampler2D normal_tex : hint_normal, repeat_enable;
uniform float uv_scale = 22.0;
uniform float wave_speed = 0.035;
uniform float emissive_strength = 0.0;

uniform sampler2D crest_tex : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2DArray water_frames : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_water_frames = false;
uniform float water_frame_count = 30.0;
uniform float water_fps = 12.0;
uniform vec4 shallow_color : source_color = vec4(0.25, 0.65, 0.75, 1.0);
uniform vec4 foam_color : source_color = vec4(0.94, 0.97, 1.0, 1.0);
uniform float lake_radius = 0.0;

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	vec2 uv1 = UV * uv_scale + vec2(TIME * wave_speed, TIME * wave_speed * 0.6);
	vec2 uv2 = UV * (uv_scale * 1.45) - vec2(TIME * wave_speed * 0.75, -TIME * wave_speed * 0.45);
	vec3 n1 = texture(normal_tex, uv1).rgb * 2.0 - 1.0;
	vec3 n2 = texture(normal_tex, uv2).rgb * 2.0 - 1.0;
	vec3 n = normalize(vec3(n1.xy + n2.xy, 1.0));
	NORMAL_MAP = n * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.35;

	float d = texture(depth_tex, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, d);
	vec4 vp = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vp.xyz /= vp.w;
	float depth = clamp(-vp.z - (-VERTEX.z), 0.0, 20.0);

	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 col = mix(shallow_color.rgb, water_color.rgb, smoothstep(0.0, 1.6, depth));
	col = mix(col, deep_color.rgb, smoothstep(1.6, 6.0, depth) * 0.6);
	if (has_water_frames && water_frame_count > 1.0) {
		float f_raw = mod(TIME * water_fps, water_frame_count);
		float f0 = floor(f_raw);
		float f1 = mod(f0 + 1.0, water_frame_count);
		float frac = fract(f_raw);
		vec2 wuv = UV * uv_scale * 0.85 + vec2(TIME * 0.012, TIME * 0.008);
		vec3 wf0 = texture(water_frames, vec3(wuv, f0)).rgb;
		vec3 wf1 = texture(water_frames, vec3(wuv, f1)).rgb;
		vec3 aom_tex = mix(wf0, wf1, frac);
		col = mix(col, col * mix(vec3(0.65), aom_tex * 1.45, 0.72), 0.75);
	}
	col += vec3(0.06, 0.12, 0.16) * fresnel;

	float edge_dist = depth;
	if (lake_radius > 0.0) {
		edge_dist = max(0.0, lake_radius - length(local_pos.xz));
	}
	float crest = texture(crest_tex, UV * uv_scale * 0.9 + vec2(TIME * 0.015, TIME * 0.01)).a;
	float crest2 = texture(crest_tex, UV * uv_scale * 1.3 - vec2(TIME * 0.012, 0.0)).a;
	float breakup = max(crest, crest2 * 0.8);
	float wave_phase = 0.5 + 0.5 * sin(TIME * 1.1 + edge_dist * 3.0);
	float edge = 0.35 + 0.35 * wave_phase;
	float foam = (1.0 - smoothstep(edge * 0.45, edge + 0.25, edge_dist)) * smoothstep(0.10, 0.55, breakup + 0.25);
	float foam_line = (1.0 - smoothstep(0.0, 0.16, edge_dist));
	foam = clamp(foam * 0.9 + foam_line, 0.0, 1.0);
	col = mix(col, foam_color.rgb, foam);

	ALBEDO = col;
	ALPHA = mix(0.88, 1.0, foam) * smoothstep(0.02, 0.22, depth);
	ROUGHNESS = mix(0.22, 0.9, foam);
	METALLIC = 0.0;
	SPECULAR = 0.18;
	if (emissive_strength > 0.0) {
		EMISSION = water_color.rgb * emissive_strength;
	}
}
"""
	var sea_mat := ShaderMaterial.new()
	sea_mat.shader = shader
	var w_col: Color = waterbody_color(sea_type, biome.get("water_color", Color(0.0, 50.0 / 255.0, 170.0 / 255.0, 0.88)) as Color)
	sea_mat.set_shader_parameter("water_color", Color(w_col.r, w_col.g, w_col.b, 0.92))
	sea_mat.set_shader_parameter("deep_color", w_col.darkened(0.45))
	sea_mat.set_shader_parameter("shallow_color", w_col.lerp(Color(0.55, 0.85, 0.80), 0.55))
	sea_mat.set_shader_parameter("normal_tex", w_norm)
	var water_arr: Texture2DArray = AomTerrain.load_water_sequence_array(sea_type, String(biome.get("id", "")))
	if water_arr != null:
		sea_mat.set_shader_parameter("water_frames", water_arr)
		sea_mat.set_shader_parameter("has_water_frames", true)
		sea_mat.set_shader_parameter("water_frame_count", float(water_arr.get_layers()))
	var crest_res := "res://assets/textures/water/wave_crest.png"
	if ResourceLoader.exists(crest_res):
		sea_mat.set_shader_parameter("crest_tex", load(crest_res))
	if bool(biome.get("water_emissive", false)):
		sea_mat.set_shader_parameter("emissive_strength", 1.35)
	return sea_mat

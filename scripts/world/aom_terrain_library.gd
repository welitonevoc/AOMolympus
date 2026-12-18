class_name AomTerrainLibrary
extends RefCounted
## Texturas de terreno originais do AoM (extraidas por
## scripts/pipeline/extract_aom_terrain_textures.py para assets/textures/terrain/aom/).
## Cada bioma usa 4 camadas (R,G,B,A da cor do vertice = pesos), cada camada com
## 2 variantes AoM misturadas por ruido de baixa frequencia, + penhasco por inclinacao.
## Camada A e sempre a costa/praia (ShorelineXxx do mar do bioma).

const TEX_DIR: String = "res://assets/textures/terrain/aom/"

## bioma -> [[R_a,R_b],[G_a,G_b],[B_a,B_b],[A_a,A_b], cliff]
## Camada R (slot 0): grama ou rocha (tundra usa rocha nativamente)
## Camada G (slot 1): terra
## Camada B (slot 2): floresta
## Camada A (slot 3): areia/água/costa
## Tipo "rock" no TYPE_SLOT mapeia para slot 0 (mesmo que grama); a diferenca visual
## vem das malhas 3D de pedra (_build_rocks) e da textura de penhasco em inclinacoes.
const BIOME_LAYERS: Dictionary = {
	"mediterranean": [["grassa", "grassb"], ["grassdirt50", "grassdirt75"], ["forestflooroak", "forestfloorpine"], ["shorelinemediterraneanb", "sanda"], "cliffgreeka"],
	"alfheim": [["grassa", "grassb"], ["grassdirt25", "grassdirt50"], ["forestfloorpine", "forestflooroak"], ["greekroada", "grassdirt25"], "cliffgreeka"],
	"savannah": [["savannaha", "savannahb"], ["savannahc", "sanda"], ["forestfloorsavannah", "forestfloorpalm"], ["shorelineredseab", "sanda"], "cliffegyptiana"],
	"nile_desert": [["sanda", "sandb"], ["sanddirt50", "sandc"], ["forestfloorpalm", "savannaha"], ["shorelineredseab", "sandd"], "cliffegyptiana"],
	"nordic_tundra": [["tundrarocka", "snowb"], ["tundragrassa", "snowgrass50"], ["tundragrassb", "forestfloortundra"], ["shorelinetundraa", "icea"], "cliffnorsea"],
	"erebus_volcanic": [["hades4", "hades5"], ["hades3", "hades7"], ["hadesbuildable1", "hadesbuildable2"], ["hades1", "hades2"], "hadescliff"],
	"rainforest": [["marsha", "grassb"], ["marshc", "rivermarsha"], ["forestfloormarsh", "forestfloorgaia"], ["shorelineatlantica", "marshe"], "cliffnorseb"],
}

## Tipo de rocha por bioma para objetos 3D espalhados no mapa
const ROCK_TYPE_BY_BIOME: Dictionary = {
	"mediterranean": "rock_limestone_sprite",
	"alfheim": "rock_norse_sprite",
	"savannah": "rock_sandstone_sprite",
	"nile_desert": "rock_sandstone_sprite",
	"nordic_tundra": "rock_snow_sprite",
	"erebus_volcanic": "rock_hades_sprite",
	"rainforest": "rock_limestone_sprite",
}

## Contagem de objetos de rocha por jogador por biome
const ROCK_COUNT_PER_PLAYER: Dictionary = {
	"mediterranean": 12,
	"alfheim": 10,
	"savannah": 15,
	"nile_desert": 20,
	"nordic_tundra": 8,
	"erebus_volcanic": 25,
	"rainforest": 10,
}

## tipo de tile do gerador -> camada (0=R,1=G,2=B,3=A)
const TYPE_SLOT: Dictionary = {
	"grass": 0, "rock": 0, "dirt": 1, "grass_a": 1, "forest": 2, "grass_b": 2, "sand": 3, "water": 3,
}

static var _cache: Dictionary = {}


static func load_texture(stem: String) -> Texture2D:
	if _cache.has(stem):
		return _cache[stem]
	var path: String = TEX_DIR + stem + ".png"
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	else:
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)
	_cache[stem] = tex
	return tex


static func has_biome_textures(biome_id: String) -> bool:
	var layers: Array = BIOME_LAYERS.get(biome_id, BIOME_LAYERS["mediterranean"])
	return load_texture(String(layers[0][0])) != null


## Peso de splat (Color RGBA) para um vertice; costa entra pela altura.
static func vertex_weights(ttype: String, h: float, water_level: float) -> Color:
	var w := Color(0, 0, 0, 0)
	match int(TYPE_SLOT.get(ttype, 0)):
		0: w.r = 1.0
		1: w.g = 1.0
		2: w.b = 1.0
		_: w.a = 1.0
	var shore: float = 1.0 - smoothstep(water_level + 0.3, water_level + 1.5, h)
	return w.lerp(Color(0, 0, 0, 1), shore)


## Peso de splat (Color RGBA) para nomes oficiais de terreno AoM (vindos dos 27 scripts `.xs`).
static func vertex_weights_for_aom_terrain(terrain_name: String, h: float, water_level: float, pass_code: int = 0) -> Color:
	var t: String = terrain_name.to_lower()
	var w := Color(0, 0, 0, 0)
	if pass_code == 4 or t.contains("icea") or t.contains("iceb") or t.contains("icec"):
		# Gelo de Ghost Lake -> camada A (icea)
		return Color(0, 0, 0, 1)
	if t.contains("greekroad"):
		w.a = 1.0
	elif t.contains("forest") or t.contains("tundragrassb") or t.contains("hadesbuildable") or t.contains("marshb"):
		w.b = 1.0
	elif t.contains("dirt") or t.contains("road") or t.contains("hades3") or t.contains("hades7") or t.contains("savannahb") or t.contains("savannahc") or t.contains("tundragrassa") or t.contains("snowgrass") or t.contains("marshc"):
		w.g = 1.0
	elif t.contains("shore") or t.contains("river") or t.contains("coral") or t.contains("beach") or t.contains("water") or t.contains("hades1") or t.contains("hades2"):
		w.a = 1.0
	else:
		w.r = 1.0
	if water_level > -50.0:
		var shore: float = 1.0 - smoothstep(water_level + 0.05, water_level + 0.72, h)
		w = w.lerp(Color(0, 0, 0, 1), shore)
	return w


static func make_splat_material(biome_id: String, map_seed: int, tile_meters: float = 6.0, cliff_override_stem: String = "") -> ShaderMaterial:
	var layers: Array = BIOME_LAYERS.get(biome_id, BIOME_LAYERS["mediterranean"])
	var mat := ShaderMaterial.new()
	mat.shader = _shader()
	var names := ["r", "g", "b", "a"]
	for i in range(4):
		mat.set_shader_parameter("tex_%s1" % names[i], load_texture(String(layers[i][0])))
		mat.set_shader_parameter("tex_%s2" % names[i], load_texture(String(layers[i][1])))
	var cliff_stem: String = cliff_override_stem if (cliff_override_stem != "" and load_texture(cliff_override_stem) != null) else String(layers[4])
	mat.set_shader_parameter("tex_cliff", load_texture(cliff_stem))
	var blend_tex: Texture2D = load_texture("blendedgebh")
	if blend_tex != null:
		mat.set_shader_parameter("tex_blend", blend_tex)
		mat.set_shader_parameter("has_blend_mask", true)
	mat.set_shader_parameter("tile_meters", tile_meters)
	mat.set_shader_parameter("seed_offset", Vector2(float(map_seed % 997), float(map_seed % 389)))
	return mat


static var _water_array_cache: Dictionary = {}


## Carrega sequencia de agua animada do AoM como Texture2DArray (blackwater0001..0008 ou water0000..0029).
static func load_water_sequence_array(sea_type: String = "", biome_id: String = "") -> Texture2DArray:
	var k: String = sea_type.strip_edges().to_lower()
	var is_black: bool = (k == "styx river" or biome_id == "erebus_volcanic")
	var cache_key: String = "blackwater" if is_black else "water"
	if _water_array_cache.has(cache_key):
		return _water_array_cache[cache_key]

	var images: Array[Image] = []
	var start_idx: int = 1 if is_black else 0
	var count: int = 8 if is_black else 30
	var prefix: String = "blackwater" if is_black else "water"
	for i in range(start_idx, start_idx + count):
		var stem: String = "%s%04d" % [prefix, i]
		var path: String = TEX_DIR + stem + ".png"
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(path))
		if img == null or img.is_empty():
			continue
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		img.generate_mipmaps()
		images.append(img)

	var arr: Texture2DArray = null
	if not images.is_empty():
		arr = Texture2DArray.new()
		arr.create_from_images(images)
	_water_array_cache[cache_key] = arr
	return arr


static var _shader_cache: Shader = null


static func _shader() -> Shader:
	if _shader_cache != null:
		return _shader_cache
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D tex_r1 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_r2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_g1 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_g2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_b1 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_b2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_a1 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_a2 : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_cliff : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D tex_blend : filter_linear_mipmap, repeat_enable;
uniform bool has_blend_mask = false;
uniform float tile_meters = 6.0;
uniform vec2 seed_offset = vec2(0.0);
varying vec3 v_pos;
varying vec3 v_nrm;

float hash21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1, 0)), f.x), mix(hash21(i + vec2(0, 1)), hash21(i + vec2(1, 1)), f.x), f.y);
}
vec3 layer(sampler2D a, sampler2D b, vec2 uv, float m) { return mix(texture(a, uv).rgb, texture(b, uv * 0.73).rgb, m); }

void vertex() {
	v_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec2 uv = v_pos.xz / tile_meters;
	vec2 q = v_pos.xz * 0.035 + seed_offset;
	float m = smoothstep(0.32, 0.68, noise2(q) * 0.65 + noise2(q * 2.7 + 11.3) * 0.25 + noise2(q * 6.1 + 23.7) * 0.10);
	vec4 w = COLOR;
	// Perturbação orgânica nas bordas entre biomas/camadas (sem repetir máscara de borda única como listras)
	vec4 edge_noise = vec4(
		noise2(q * 4.5 + vec2(1.7, 3.1)),
		noise2(q * 4.5 + vec2(7.3, 2.9)),
		noise2(q * 4.5 + vec2(13.1, 5.7)),
		noise2(q * 4.5 + vec2(19.3, 11.1))
	);
	w = max(w + (edge_noise - 0.5) * 0.35 * step(0.02, w) * step(w, vec4(0.98)), vec4(0.0));
	w /= max(w.r + w.g + w.b + w.a, 0.001);
	vec3 col = layer(tex_r1, tex_r2, uv, m) * w.r + layer(tex_g1, tex_g2, uv, m) * w.g
		+ layer(tex_b1, tex_b2, uv, m) * w.b + layer(tex_a1, tex_a2, uv, m) * 0.85 * w.a;
	vec3 cliff = texture(tex_cliff, vec2(v_pos.x + v_pos.z, v_pos.y * 1.6) / tile_meters).rgb;
	float slope = 1.0 - clamp(v_nrm.y, 0.0, 1.0);
	float cm = smoothstep(0.18, 0.40, slope + (m - 0.5) * 0.08);
	ALBEDO = mix(col, cliff, cm);
	ROUGHNESS = 0.92;
}
"""
	_shader_cache = sh
	return sh

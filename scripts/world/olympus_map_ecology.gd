extends RefCounted
## Ecologia dos 18 mapas do Olympus (flora, fauna, pesca e aneis de recurso).
## Derivada dos scripts oficiais do AoM (/sdcard/aom/rm2/*.xs): cada categoria de
## objeto tem faixa de distancia ao Centro da Cidade (anel), quantidade sorteada e
## "constraints" (animais terrestres evitam agua; peixes exigem agua).
##
## Aneis AoM (metros ao redor do TC):  PERTO 20-30 | MEDIO 40-80 | LONGE 80-150.

## Especies: food = alimento total do no; hunt = caca; herd = rebanho domesticavel.
const SPECIES: Dictionary = {
		# ── HERBÍVOROS DOMESTICÁVEIS (herd) ──
		"berry": {"food": 200.0, "kind": "berry", "color": "#b91c5c", "scale": 0.8},
		"chicken": {"food": 50.0, "kind": "herd", "color": "#f1f5f9", "scale": 0.45},
		"goat": {"food": 100.0, "kind": "herd", "color": "#d6c7a1", "scale": 0.7},
		"pig": {"food": 150.0, "kind": "herd", "color": "#f0a6a6", "scale": 0.75},
		"cow": {"food": 300.0, "kind": "herd", "color": "#8b5e3c", "scale": 1.0},
		# ── CAÇA SELVAGEM (hunt) ──
		"deer": {"food": 300.0, "kind": "hunt", "color": "#a16c3a", "scale": 0.95},
		"boar": {"food": 340.0, "kind": "hunt", "color": "#4b3426", "scale": 0.85},
		"aurochs": {"food": 700.0, "kind": "hunt", "color": "#3b2a20", "scale": 1.25},
		"gazelle": {"food": 100.0, "kind": "hunt", "color": "#d9a15a", "scale": 0.8},
		"zebra": {"food": 130.0, "kind": "hunt", "color": "#e5e7eb", "scale": 1.0},
		"giraffe": {"food": 350.0, "kind": "hunt", "color": "#e0b24d", "scale": 1.7},
		"rhino": {"food": 500.0, "kind": "hunt", "color": "#78716c", "scale": 1.3},
		"elephant": {"food": 800.0, "kind": "hunt", "color": "#6b7280", "scale": 1.9},
		"caribou": {"food": 300.0, "kind": "hunt", "color": "#8a7a68", "scale": 1.0},
		"walrus": {"food": 400.0, "kind": "hunt", "color": "#7c6a5a", "scale": 1.2},
		# ── PREDADORES (hunt, perigo maior) ──
		"lion": {"food": 400.0, "kind": "hunt", "color": "#e5b84d", "scale": 1.1},
		"hyena": {"food": 250.0, "kind": "hunt", "color": "#5d4037", "scale": 0.75},
		"crocodile": {"food": 450.0, "kind": "hunt", "color": "#556b2f", "scale": 1.4},
		"bear": {"food": 600.0, "kind": "hunt", "color": "#4b3621", "scale": 1.3},
		"wolf": {"food": 300.0, "kind": "hunt", "color": "#3e2723", "scale": 0.9},
		"hippo": {"food": 700.0, "kind": "hunt", "color": "#4a5d4a", "scale": 1.8},
		"baboon": {"food": 150.0, "kind": "herd", "color": "#8d6e63", "scale": 0.6},
		"polar_bear": {"food": 650.0, "kind": "hunt", "color": "#dfe6e9", "scale": 1.35},
		# ── FAUNA VARIADA (herbivoros e aves do AoM) ──
		"elk": {"food": 320.0, "kind": "hunt", "color": "#7d5a3c", "scale": 1.1},
		"musk_ox": {"food": 550.0, "kind": "hunt", "color": "#4d4033", "scale": 1.25},
		"water_buffalo": {"food": 450.0, "kind": "herd", "color": "#3f3a35", "scale": 1.4},
		"vulture": {"food": 60.0, "kind": "hunt", "color": "#5d4037", "scale": 0.5},
		"hawk": {"food": 50.0, "kind": "hunt", "color": "#8d6e63", "scale": 0.45},
		"crowned_crane": {"food": 70.0, "kind": "hunt", "color": "#e8e8e8", "scale": 0.5},
		"camel": {"food": 280.0, "kind": "herd", "color": "#c19a6b", "scale": 1.2},
		# ── FAUNA MARINHA (fish) ──
		"fish": {"food": 250.0, "kind": "fish", "color": "#38bdf8", "scale": 0.7},
		"whale": {"food": 1400.0, "kind": "fish", "color": "#1e3a8a", "scale": 2.6},
		"orca": {"food": 900.0, "kind": "fish", "color": "#1a1a1a", "scale": 1.9},
		"shark": {"food": 600.0, "kind": "fish", "color": "#2c3e50", "scale": 1.5},
		"seal": {"food": 400.0, "kind": "fish", "color": "#7f8c8d", "scale": 0.9},
		"sea_turtle": {"food": 300.0, "kind": "fish", "color": "#2e7d32", "scale": 0.8},
	}

## Perfil por topography_type: arvores, rebanho inicial, caca por anel, peixes, relevo de recursos.
## near/mid/far = [{"s": especie, "n": [min,max], "g": tamanho_do_grupo}]
## Fonte: fauna/flora extraida dos scripts .xs oficiais do AoM em /sdcard/aom/rm2/*.xs
## (ver mapeamento por mapa no comentario de cada perfil).
const PROFILES: Dictionary = {
	# Base: acropolis.xs (berry bush, chicken, deer, fish-mahi, flowers, goat, oak tree)
	"plateau": {
		"tree_clusters": 18, "tree_style": "oak",
		"herd": "goat", "berry": true,
		"near": [{"s": "deer", "n": [2, 4], "g": 3}, {"s": "chicken", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [1, 3], "g": 2}, {"s": "deer", "n": [3, 6], "g": 4}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 0,
	},
	# Base: mediterranean.xs (aurochs, baboon, bear, berry, boar, chicken, deer,
	# fish-mahi/perch, hawk, lion, oak tree, palm, pig, seaweed, shark, whale)
	"central_sea": {
		"tree_clusters": 16, "tree_style": "oak",
		"herd": "goat", "berry": true,
		"near": [{"s": "deer", "n": [2, 3], "g": 3}, {"s": "pig", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "baboon", "n": [1, 2], "g": 2}],
		"far": [{"s": "deer", "n": [4, 7], "g": 4}, {"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 14,
	},
	# Base: erebus.xs (boar, pine dead, stalagmite, skeleton, lava bubbling)
	"magma_rift": {
		"tree_clusters": 10, "tree_style": "dead",
		"herd": "goat", "berry": false,
		"near": [{"s": "boar", "n": [1, 2], "g": 2}],
		"mid": [{"s": "boar", "n": [2, 4], "g": 3}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 0,
	},
	# Base: anatolia.xs (berry, boar, chicken, deer, fish-mahi, goat, pine, seaweed, wolf)
	"dual_coast": {
		"tree_clusters": 16, "tree_style": "oak",
		"herd": "pig", "berry": true,
		"near": [{"s": "deer", "n": [2, 4], "g": 3}, {"s": "chicken", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}],
		"far": [{"s": "deer", "n": [4, 8], "g": 4}],
		"fish": 18,
	},
	# Base: oasis.xs (baboon, berry, chicken, gazelle, giraffe, goat, hyena, lion,
	# monkey, palm, savannah tree, vulture, zebra)
	"oasis": {
		"tree_clusters": 12, "tree_style": "palm",
		"herd": "goat", "berry": true,
		"near": [{"s": "gazelle", "n": [3, 5], "g": 3}, {"s": "chicken", "n": [2, 4], "g": 3}],
		"mid": [{"s": "zebra", "n": [3, 5], "g": 3}, {"s": "baboon", "n": [1, 2], "g": 2}],
		"far": [{"s": "giraffe", "n": [3, 6], "g": 3}],
		"fish": 10,
	},
	# Base: river nile.xs (berry, chicken, crocodile, elephant, fish-perch, gazelle,
	# giraffe, goat, hippo, palm, papyrus, rhino, vulture, water buffalo, zebra)
	"river_divide": {
		"tree_clusters": 14, "tree_style": "palm",
		"herd": "chicken", "berry": true,
		"near": [{"s": "gazelle", "n": [3, 5], "g": 3}, {"s": "chicken", "n": [2, 4], "g": 3}],
		"mid": [{"s": "zebra", "n": [2, 4], "g": 3}, {"s": "hippo", "n": [1, 2], "g": 2}],
		"far": [{"s": "elephant", "n": [1, 2], "g": 1}],
		"fish": 16,
	},
	# Base: savannah.xs (baboon, berry, chicken, elephant, gazelle, giraffe, goat,
	# hyena, lion, rhino, savannah tree, vulture, zebra)
	"savannah_hunt": {
		"tree_clusters": 8, "tree_style": "savannah",
		"herd": "goat", "berry": false,
		"near": [{"s": "zebra", "n": [2, 5], "g": 3}, {"s": "rhino", "n": [1, 2], "g": 1}],
		"mid": [{"s": "gazelle", "n": [3, 9], "g": 4}, {"s": "giraffe", "n": [3, 9], "g": 4}],
		"far": [{"s": "elephant", "n": [1, 3], "g": 1}, {"s": "rhino", "n": [2, 4], "g": 2}],
		"fish": 0,
	},
	# Base: valley of kings.xs (baboon, chicken, crocodile, elephant, giraffe, goat,
	# hippo, hyena, lion, palm, papyrus, rhino, skeleton, vulture, zebra)
	"valley_gold": {
		"tree_clusters": 8, "tree_style": "savannah",
		"herd": "goat", "berry": false,
		"near": [{"s": "gazelle", "n": [2, 4], "g": 3}, {"s": "chicken", "n": [2, 3], "g": 2}],
		"mid": [{"s": "zebra", "n": [2, 4], "g": 3}, {"s": "hippo", "n": [1, 2], "g": 2}],
		"far": [{"s": "rhino", "n": [1, 2], "g": 1}, {"s": "elephant", "n": [1, 2], "g": 1}],
		"fish": 0,
	},
	# Base: alfheim.xs / jotunheim.xs (aurochs, bear, berry, caribou, chicken, cow,
	# deer, elk, hawk, pine, wolf)
	"dense_forest": {
		"tree_clusters": 28, "tree_style": "pine",
		"herd": "pig", "berry": true,
		"near": [{"s": "deer", "n": [3, 5], "g": 3}, {"s": "cow", "n": [1, 2], "g": 2}],
		"mid": [{"s": "boar", "n": [2, 4], "g": 3}, {"s": "caribou", "n": [3, 6], "g": 4}],
		"far": [{"s": "aurochs", "n": [1, 3], "g": 2}],
		"fish": 0,
	},
	# Base: highland.xs (bear, boar, cow, crowned crane, deer, fish-salmon, hawk, oak, water buffalo)
	"canyon_divide": {
		"tree_clusters": 12, "tree_style": "pine",
		"herd": "goat", "berry": true,
		"near": [{"s": "caribou", "n": [2, 4], "g": 3}, {"s": "cow", "n": [1, 2], "g": 2}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "bear", "n": [1, 2], "g": 2}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 8,
	},
	# Base: ghost lake.xs (aurochs, berry, boar, caribou, goat, hawk, pine snow, polar bear, runestone)
	"frozen_lake": {
		"tree_clusters": 12, "tree_style": "pine_snow",
		"herd": "pig", "berry": false,
		"near": [{"s": "caribou", "n": [2, 4], "g": 3}, {"s": "goat", "n": [2, 3], "g": 2}],
		"mid": [{"s": "walrus", "n": [1, 3], "g": 2}, {"s": "caribou", "n": [3, 6], "g": 4}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 10,
	},
	# Base: midgard.xs (bear, berry, boar, caribou, cow, deer, elk, fish-perch/salmon,
	# hawk, orca, pine snow, seaweed, walrus, wolf)
	"midgard_ring": {
		"tree_clusters": 14, "tree_style": "pine_snow",
		"herd": "pig", "berry": true,
		"near": [{"s": "caribou", "n": [2, 4], "g": 3}, {"s": "cow", "n": [1, 2], "g": 2}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "deer", "n": [2, 4], "g": 3}],
		"far": [{"s": "walrus", "n": [1, 3], "g": 2}],
		"fish": 16,
	},
	# Base: marsh.xs (boar, crocodile, crowned crane, deer, gazelle, hawk, hippo,
	# marsh tree, oak tree, pig, water buffalo, water lilly, water reeds)
	"marshland": {
		"tree_clusters": 18, "tree_style": "marsh",
		"herd": "pig", "berry": true,
		"near": [{"s": "pig", "n": [2, 4], "g": 3}, {"s": "deer", "n": [2, 3], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "gazelle", "n": [2, 4], "g": 3}],
		"far": [{"s": "hippo", "n": [1, 2], "g": 2}],
		"fish": 12,
	},
	# Base: sea of worms.xs (bear, berry, boar, chicken, elk, fish-perch/salmon,
	# hawk, orca, pine, polar bear, whale)
	"worm_sea": {
		"tree_clusters": 14, "tree_style": "pine",
		"herd": "chicken", "berry": true,
		"near": [{"s": "chicken", "n": [2, 4], "g": 3}, {"s": "deer", "n": [2, 3], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "bear", "n": [1, 2], "g": 2}],
		"far": [{"s": "caribou", "n": [2, 4], "g": 3}],
		"fish": 20,
	},
	# Base: megaopolis.xs (baboon, berry, chicken, elephant, gazelle, giraffe, goat,
	# hippo, hyena, lion, palm, rhino, savannah tree, vulture, water lilly, zebra)
	"mega_plains": {
		"tree_clusters": 24, "tree_style": "oak",
		"herd": "cow", "berry": true,
		"near": [{"s": "deer", "n": [3, 5], "g": 3}, {"s": "chicken", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 4], "g": 3}, {"s": "deer", "n": [4, 8], "g": 4}],
		"far": [{"s": "aurochs", "n": [2, 3], "g": 2}, {"s": "elephant", "n": [1, 2], "g": 1}],
		"fish": 0,
	},
	# Base: king of the hill.xs (bear, berry, boar, caribou, chicken, deer, fish-mahi/perch,
	# hawk, lion, oak tree, palm, pig, pine, rhino, shark, zebra)
	"altar_hill": {
		"tree_clusters": 16, "tree_style": "oak",
		"herd": "goat", "berry": true,
		"near": [{"s": "deer", "n": [2, 4], "g": 3}, {"s": "chicken", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "pig", "n": [2, 3], "g": 2}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 10,
	},
	# Base: nomad.xs (baboon, berry, elephant, fish-mahi, giraffe, goat, oak tree,
	# orca, palm, rhino, vulture, whale, zebra)
	"nomad_plains": {
		"tree_clusters": 16, "tree_style": "oak",
		"herd": "goat", "berry": true,
		"near": [{"s": "deer", "n": [2, 4], "g": 3}, {"s": "goat", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 4], "g": 3}, {"s": "baboon", "n": [1, 2], "g": 2}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 8,
	},
	# Perfil de selva (pre-reservado para o pantao Asteca / expansoes futuras)
	"rainforest_jungle": {
		"tree_clusters": 26, "tree_style": "jungle",
		"herd": "pig", "berry": true,
		"near": [{"s": "deer", "n": [2, 4], "g": 3}, {"s": "baboon", "n": [1, 2], "g": 2}],
		"mid": [{"s": "boar", "n": [2, 4], "g": 2}, {"s": "gazelle", "n": [3, 6], "g": 3}],
		"far": [{"s": "aurochs", "n": [1, 3], "g": 2}],
		"fish": 12,
	},
	"unknown_random": {
		"tree_clusters": 18, "tree_style": "oak",
		"herd": "goat", "berry": true,
		"near": [{"s": "deer", "n": [2, 4], "g": 3}],
		"mid": [{"s": "boar", "n": [2, 3], "g": 2}, {"s": "gazelle", "n": [3, 5], "g": 3}],
		"far": [{"s": "aurochs", "n": [1, 2], "g": 2}],
		"fish": 8,
	},
}

const DEFAULT_PROFILE: String = "unknown_random"
const WATER_LEVEL: float = -0.3

## Cache de corpos d'água explícitos registrados durante geração de terreno
## Formato: {topography: {type: "circle"/"rect"/"river", center: Vector2, radius/w/h: float, ...}}
static var _water_bodies: Dictionary = {}

## Registra um corpo d'água explícito para detecção precisa (chamado durante geração de terreno)
static func register_water_body(topography: String, water_data: Dictionary) -> void:
	if not _water_bodies.has(topography):
		_water_bodies[topography] = []
	_water_bodies[topography].append(water_data)

## Limpa cache de corpos d'água (chamado no início de nova geração)
static func clear_water_bodies() -> void:
	_water_bodies.clear()

static func is_water(x: float, z: float) -> bool:
	# 1. Verifica heightmap (fallback geral)
	var h: float = BiomeMapGenerator.get_height(x, z)
	if h < WATER_LEVEL:
		return true
	
	# 2. Verifica corpos d'água explícitos registrados (mais preciso para topografias complexas)
	# Nota: a topografia atual precisa ser passada ou inferida; por simplicidade verificamos todas
	for topo_bodies in _water_bodies.values():
		for body in topo_bodies:
			var btype: String = String(body.get("type", "circle"))
			if btype == "circle":
				var center: Vector2 = Vector2(body.get("center", Vector2.ZERO))
				var radius: float = float(body.get("radius", 0.0))
				if Vector2(x, z).distance_to(center) < radius:
					return true
			elif btype == "rect":
				var center: Vector2 = Vector2(body.get("center", Vector2.ZERO))
				var w: float = float(body.get("width", 0.0))
				var h_rect: float = float(body.get("height", 0.0))
				if absf(x - center.x) < w * 0.5 and absf(z - center.y) < h_rect * 0.5:
					return true
			elif btype == "river":
				# Rio vertical centrado em x=0
				var river_w: float = float(body.get("width", 20.0))
				if absf(x) < river_w * 0.5:
					return true
			elif btype == "dual_coast":
				# Dois círculos laterais
				var left_c: Vector2 = Vector2(body.get("left_center", Vector2.ZERO))
				var right_c: Vector2 = Vector2(body.get("right_center", Vector2.ZERO))
				var r: float = float(body.get("radius", 0.0))
				if Vector2(x, z).distance_to(left_c) < r or Vector2(x, z).distance_to(right_c) < r:
					return true
			elif btype == "ring":
				# Anel externo (midgard_ring) - água fora do raio interno
				var inner_r: float = float(body.get("inner_radius", 0.0))
				if Vector2(x, z).length() > inner_r:
					return true
	return false

## Predadores por estilo de flora (como lion/hyena na savana, wolf/bear nos mapas norse).
## Derivado da fauna de predadores dos .xs do AoM por bioma:
##  - mediterraneo/savannah: lion, hyena, bear
##  - egyptian/oasis/nile: lion, hyena, crocodile, hippo
##  - nordic: wolf, bear, polar_bear
##  - marsh: crocodile, hippo
const PREDATORS: Dictionary = {
	"savannah": ["lion", "hyena"],
	"palm": ["crocodile", "lion"],
	"jungle": ["crocodile", "lion"],
	"pine": ["wolf", "bear"],
	"pine_snow": ["wolf", "bear", "polar_bear"],
	"tundra": ["wolf", "polar_bear"],
	"dead": ["wolf"],
	"oak": ["wolf", "bear"],
	"marsh": ["crocodile", "hippo"],
}

## Faixas de distancia (metros) por anel, como nos .xs do AoM.
const RINGS: Dictionary = {
	"near": Vector2(18.0, 30.0),
	"mid": Vector2(40.0, 80.0),
	"far": Vector2(80.0, 150.0),
}


static func get_profile(topography: String) -> Dictionary:
	return PROFILES.get(topography, PROFILES[DEFAULT_PROFILE])


## Gera entradas {kind, variant, pos, amount} de fauna, rebanhos e peixes.
## Requer o terreno ja gerado (get_height valido) para evitar agua.
static func build_fauna_plan(
	topography: String,
	player_base: Vector3,
	enemy_base: Vector3,
	arena_size: float,
	rng: RandomNumberGenerator,
	food_mult: float
) -> Array[Dictionary]:
	var plan: Array[Dictionary] = []
	var prof: Dictionary = get_profile(topography)
	var limit: float = arena_size * 0.46

	# Aplica multiplicador de alimento às contagens base do perfil
	# Reduzido para evitar excesso de animais no mapa (era count_mult direto)
	var count_mult: float = maxf(0.35, food_mult * 0.5)  # ~35-50% do original

	# Rebanho domestico + frutas iniciais (anel PERTO) para cada base, espelhados.
	for base in [player_base, enemy_base]:
		var herd_id: String = String(prof.get("herd", "goat"))
		var herd_count: int = int(rng.randi_range(1, 2) * count_mult)  # era 2-4, agora 1-2 grupos
		_scatter(plan, herd_id, max(1, herd_count), 2.0, base, RINGS["near"], rng, limit, food_mult)
		if bool(prof.get("berry", false)):
			var berry_count: int = int(rng.randi_range(2, 3) * count_mult)  # era 5-8, agora 2-3 arbustos
			_scatter(plan, "berry", max(1, berry_count), 3.0, base, RINGS["near"], rng, limit, food_mult)
		for ring_id in ["near", "mid", "far"]:
			for entry in prof.get(ring_id, []):
				var n_rng: Array = entry["n"]
				# Reduz contagem de grupos por entrada (era n_rng[0]*count_mult a n_rng[1]*count_mult)
				var base_min: int = max(1, int(n_rng[0] * count_mult * 0.6))
				var base_max: int = max(1, int(n_rng[1] * count_mult * 0.6))
				var count: int = rng.randi_range(base_min, base_max)
				_scatter(plan, String(entry["s"]), count, float(entry.get("g", 2)), base, RINGS[ring_id], rng, limit, food_mult)

	# Fauna neutra espalhada pelo centro do mapa (reduzida).
	for entry in prof.get("far", []):
		var c: int = int(rng.randi_range(1, 2) * count_mult)  # era 2-4, agora 1-2 grupos
		_scatter(plan, String(entry["s"]), max(1, c), float(entry.get("g", 2)), Vector3.ZERO, Vector2(0.0, arena_size * 0.30), rng, limit, food_mult)

	# Predadores neutros: apenas 1 por base (era 1-2) e nenhum no centro para reduzir quantidade.
	var pred_list: Array = PREDATORS.get(String(prof.get("tree_style", "oak")), ["wolf"])
	for base in [player_base, enemy_base]:
		var ring: Vector2 = RINGS["far"]
		# Apenas 1 predador por base (era rng.randi_range(1, 2))
		var pa: float = rng.randf_range(0.0, TAU)
		var pd: float = rng.randf_range(ring.x, ring.y)
		var pp := Vector3(base.x + cos(pa) * pd, 0.0, base.z + sin(pa) * pd)
		if absf(pp.x) > limit or absf(pp.z) > limit or is_water(pp.x, pp.z):
			continue
		plan.append({"kind": "predator", "variant": String(pred_list[rng.randi_range(0, pred_list.size() - 1)]), "pos": pp, "amount": 0.0})

	# Cardumes, tubarões, orcas e baleias: exigem agua.
	# No AoM original: fish-mahi/perch/salmon (cardumes), shark (predador),
	# orca e whale (grandes mamiferos marinhos).
	var fish_base: int = int(prof.get("fish", 0))
	var fish_total: int = max(0, int(fish_base * count_mult))
	var placed: int = 0
	var attempts: int = 0
	while placed < fish_total and attempts < fish_total * 25:
		attempts += 1
		var fx: float = rng.randf_range(-limit, limit)
		var fz: float = rng.randf_range(-limit, limit)
		if not is_water(fx, fz):
			continue
		# Distribuicao: 70% cardume (fish), 15% tubarao, 10% orca, 5% baleia
		var sid: String = "fish"
		var roll: int = placed % 20
		if roll == 18:
			sid = "shark"
		elif roll == 19:
			sid = "orca"
		elif placed % 40 == 39:
			sid = "whale"
		plan.append(_make_entry(sid, Vector3(fx, 0.0, fz), food_mult))
		placed += 1
	return plan


static func _scatter(
	plan: Array[Dictionary],
	species_id: String,
	count: int,
	group_radius: float,
	center: Vector3,
	ring: Vector2,
	rng: RandomNumberGenerator,
	limit: float,
	food_mult: float
) -> void:
	if count <= 0:
		return
	# Escolhe 1 ancora valida (em terra) e agrupa os animais ao redor, como rmAddObjectDefItem(..., spacing).
	var anchor := Vector3.ZERO
	var ok: bool = false
	for _try in range(20):
		var ang: float = rng.randf_range(0.0, TAU)
		var dist: float = rng.randf_range(ring.x, ring.y)
		var p := Vector3(center.x + cos(ang) * dist, 0.0, center.z + sin(ang) * dist)
		if absf(p.x) > limit or absf(p.z) > limit:
			continue
		if is_water(p.x, p.z):
			continue
		anchor = p
		ok = true
		break
	if not ok:
		return
	for _i in range(count):
		var off := Vector3(rng.randf_range(-group_radius, group_radius), 0.0, rng.randf_range(-group_radius, group_radius))
		var q: Vector3 = anchor + off
		if is_water(q.x, q.z):
			continue
		plan.append(_make_entry(species_id, q, food_mult))


static func _make_entry(species_id: String, pos: Vector3, food_mult: float) -> Dictionary:
	var sp: Dictionary = SPECIES.get(species_id, SPECIES["deer"])
	return {
		"kind": "food",
		"variant": species_id,
		"pos": pos,
		"amount": float(sp["food"]) * food_mult,
	}

class_name OlympusProceduralMapGen
extends RefCounted

## OlympusProceduralMapGen — Gerador Procedural de Mapas RTS para Age of Mythology: Olympus
## Inspirado nas 643 funções e diretrizes da API RMS (Random Map Scripting) do AoM clássico:
## - Posicionamento simétrico e equilibrado de Centros da Vila (Settlements)
## - Restrições de distância (rmCreateDistanceConstraint) para jazidas de ouro e bosques
## - Distribuição tática de relíquias neutras disputadas, florestas perimétricas e manadas de caça

class MapGenConfig extends RefCounted:
	var map_size_x: float = 120.0
	var map_size_z: float = 120.0
	var seed_val: int = 12345
	var biome_name: String = "greek"
	var player_count: int = 2
	var relic_count: int = 4
	var gold_mine_count: int = 6
	var forest_cluster_count: int = 8

## Gera um layout procedural balanceado e retorna a estrutura de dados com entidades e nós
static func generate_map_layout(
	seed_val: int = 0,
	map_width: float = 120.0,
	map_depth: float = 120.0,
	relic_count: int = 4,
	topography_type: String = "open_plains",
	biome_name: String = "greek",
	preset_flags: Dictionary = {}
) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	if seed_val != 0:
		rng.seed = seed_val
	else:
		rng.randomize()

	var half_w := map_width * 0.5
	var half_d := map_depth * 0.5

	# Aplica topografia (inspirado em rmSetMapType / rmSetTerrainType do AoM RMS)
	var terrain_scale: float = 1.0
	var terrain_height: float = 0.0
	match topography_type:
		"open_plains":
			terrain_scale = 1.0
			terrain_height = 0.0
		"rolling_hills":
			terrain_scale = 1.5
			terrain_height = 3.0
		"dense_forest":
			terrain_scale = 1.2
			terrain_height = 1.0
		"coastal":
			terrain_scale = 0.8
			terrain_height = 0.0
		"mountain_pass":
			terrain_scale = 2.0
			terrain_height = 8.0
		"desert":
			terrain_scale = 1.0
			terrain_height = 0.0
		"tundra":
			terrain_scale = 1.0
			terrain_height = 0.0
		"islands":
			terrain_scale = 0.5
			terrain_height = 0.0
		# ── Topografias dos 18 presets (alinhadas ao RMS do AoM) ──
		"plateau":
			terrain_scale = 1.2
			terrain_height = 5.5
		"central_sea":
			terrain_scale = 0.8
			terrain_height = 0.0
		"magma_rift":
			terrain_scale = 1.5
			terrain_height = 4.0
		"dual_coast":
			terrain_scale = 0.9
			terrain_height = 0.0
		"oasis":
			terrain_scale = 0.7
			terrain_height = 0.0
		"river_divide":
			terrain_scale = 1.0
			terrain_height = 0.0
		"savannah_hunt":
			terrain_scale = 1.0
			terrain_height = 0.0
		"valley_gold":
			terrain_scale = 1.8
			terrain_height = 6.0
		"canyon_divide":
			terrain_scale = 2.0
			terrain_height = 8.0
		"frozen_lake":
			terrain_scale = 0.8
			terrain_height = 0.0
		"midgard_ring":
			terrain_scale = 1.1
			terrain_height = 0.0
		"marshland":
			terrain_scale = 0.6
			terrain_height = 0.0
		"worm_sea":
			terrain_scale = 0.9
			terrain_height = 0.0
		"mega_plains":
			terrain_scale = 1.0
			terrain_height = 0.0
		"altar_hill":
			terrain_scale = 1.3
			terrain_height = 4.5
		"nomad_plains":
			terrain_scale = 1.0
			terrain_height = 0.0
		"unknown_random":
			terrain_scale = rng.randf_range(0.5, 2.0)
			terrain_height = rng.randf_range(0.0, 6.0)
		_:
			terrain_scale = 1.0
			terrain_height = 0.0

	# Aplica bioma (inspirado em rmSetBiome / rmSetSky do AoM RMS)
	var biome_material: String = "stone_greek"
	var biome_sky: String = "sky_greek"
	var biome_water: String = "water_greek"
	var biome_tree: String = "tree_olive"
	match biome_name:
		"greek":
			biome_material = "stone_greek"
			biome_sky = "sky_greek"
			biome_water = "water_greek"
			biome_tree = "tree_olive"
		"egyptian":
			biome_material = "stone_desert"
			biome_sky = "sky_egyptian"
			biome_water = "water_nile"
			biome_tree = "tree_palm"
		"norse":
			biome_material = "stone_snow"
			biome_sky = "sky_norse"
			biome_water = "water_fjord"
			biome_tree = "tree_pine"
		"atlantean":
			biome_material = "stone_atlantean"
			biome_sky = "sky_atlantean"
			biome_water = "water_atlantean"
			biome_tree = "tree_crystal"
		"aztec":
			biome_material = "stone_jungle"
			biome_sky = "sky_aztec"
			biome_water = "water_aztec"
			biome_tree = "tree_ceiba"
		"erebus_volcanic":
			biome_material = "stone_volcanic"
			biome_sky = "sky_erebus"
			biome_water = "water_lava"
			biome_tree = "tree_dead"
		"marsh":
			biome_material = "stone_marsh"
			biome_sky = "sky_marsh"
			biome_water = "water_marsh"
			biome_tree = "tree_marsh"
		_:
			biome_material = "stone_greek"
			biome_sky = "sky_greek"
			biome_water = "water_greek"
			biome_tree = "tree_olive"

	# 1. Posicionamento simétrico dos Centros da Vila (Bases dos Jogadores)
	# Jogador 1 (Sudoeste) e Jogador 2 / IA (Nordeste) com margem de segurança da borda
	var p1_pos := Vector3(-half_w * 0.65, 0.0, half_d * 0.65)
	var p2_pos := Vector3(half_w * 0.65, 0.0, -half_d * 0.65)

	# 2. Centros de Vila Neutros / Expansões (Settlements) em quadrantes laterais
	var settlements: Array[Vector3] = [
		Vector3(-half_w * 0.55, 0.0, -half_d * 0.25),
		Vector3(half_w * 0.55, 0.0, half_d * 0.25),
		Vector3(0.0, 0.0, 0.0) # Centro neutro disputado
	]

	# Centros da Vila extras (ex: Coliseu dos Titãs com múltiplos TCs)
	var extra_town_centers: int = int(preset_flags.get("extra_town_centers", 0))
	if extra_town_centers > 0:
		for i in range(extra_town_centers):
			var angle := rng.randf_range(0.0, TAU)
			var dist := rng.randf_range(half_w * 0.35, half_w * 0.55)
			settlements.append(Vector3(cos(angle) * dist, 0.0, sin(angle) * dist))

	# 3. Jazidas de Ouro (Gold Mines) — 1 segura perto de cada base + 4 disputadas
	var gold_mines: Array[Dictionary] = []
	# Multiplicadores do preset (padrão 1.0 se não informado)
	var gold_mult: float = float(preset_flags.get("gold_multiplier", 1.0))
	var wood_mult: float = float(preset_flags.get("wood_multiplier", 1.0))
	var food_mult: float = float(preset_flags.get("food_multiplier", 1.0))

	# Flags de topografia/bioma do preset (consumidas do AoM RMS)
	var water_type: String = String(preset_flags.get("water_type", "perimeter"))
	var water_radius_ratio: float = float(preset_flags.get("water_radius_ratio", 0.0))
	var no_build_center_ratio: float = float(preset_flags.get("no_build_center_ratio", 0.0))
	var plateau_height: float = float(preset_flags.get("plateau_height", 0.0))
	var hill_height: float = float(preset_flags.get("hill_height", 0.0))
	var has_koth_vault: bool = bool(preset_flags.get("has_koth_vault", false))
	var is_nomad: bool = bool(preset_flags.get("is_nomad", false))

	# Ouro inicial seguro P1 (distância de 12 a 16 metros)
	var p1_gold_offset := _random_circle_offset(rng, 12.0, 16.0)
	gold_mines.append({"pos": p1_pos + p1_gold_offset, "amount": 1500 * gold_mult, "kind": "gold", "tier": "starting"})

	# Ouro inicial seguro P2 (simétrico)
	var p2_gold_offset := -p1_gold_offset
	gold_mines.append({"pos": p2_pos + p2_gold_offset, "amount": 1500 * gold_mult, "kind": "gold", "tier": "starting"})

	# Jazidas neutras intermediárias
	gold_mines.append({"pos": Vector3(-half_w * 0.25, 0.0, 0.0), "amount": 2500 * gold_mult, "kind": "gold", "tier": "contested"})
	gold_mines.append({"pos": Vector3(half_w * 0.25, 0.0, 0.0), "amount": 2500 * gold_mult, "kind": "gold", "tier": "contested"})
	gold_mines.append({"pos": Vector3(0.0, 0.0, -half_d * 0.35), "amount": 3000 * gold_mult, "kind": "gold", "tier": "rich"})
	gold_mines.append({"pos": Vector3(0.0, 0.0, half_d * 0.35), "amount": 3000 * gold_mult, "kind": "gold", "tier": "rich"})

	# 4. Bosques / Florestas (Clusters de Árvores)
	var wood_nodes: Array[Vector3] = []
	# Bosques iniciais perto das bases (multiplicador de madeira aplicado na contagem)
	var wood_start_count: int = max(1, int(4 * wood_mult))
	for i in range(wood_start_count):
		wood_nodes.append(p1_pos + _random_circle_offset(rng, 8.0, 14.0))
		wood_nodes.append(p2_pos + _random_circle_offset(rng, 8.0, 14.0))

	# Bosques perimétricos e centrais (clusters densos)
	var wood_cluster_count: int = max(1, int(12 * wood_mult))
	for i in range(wood_cluster_count):
		var cluster_center := Vector3(
			rng.randf_range(-half_w * 0.8, half_w * 0.8),
			0.0,
			rng.randf_range(-half_d * 0.8, half_d * 0.8)
		)
		# Evita spawn em cima das bases
		if cluster_center.distance_to(p1_pos) > 18.0 and cluster_center.distance_to(p2_pos) > 18.0:
			for j in range(rng.randi_range(3, 5)):
				wood_nodes.append(cluster_center + _random_circle_offset(rng, 1.5, 5.0))

	# 5. Fontes de Comida (Arbustos de Bagas & Manadas de Caça)
	var food_nodes: Array[Dictionary] = []
	# Bagas iniciais perto de P1 e P2 (multiplicador de comida)
	var food_start_amount: int = int(800 * food_mult)
	food_nodes.append({"pos": p1_pos + _random_circle_offset(rng, 10.0, 15.0), "amount": food_start_amount, "kind": "food", "type": "berries"})
	food_nodes.append({"pos": p2_pos + _random_circle_offset(rng, 10.0, 15.0), "amount": food_start_amount, "kind": "food", "type": "berries"})

	# Manadas de caça (cervos/gazelas)
	var hunt_count: int = max(1, int(4 * food_mult))
	for i in range(hunt_count):
		var herd_pos := Vector3(
			rng.randf_range(-half_w * 0.5, half_w * 0.5),
			0.0,
			rng.randf_range(-half_d * 0.5, half_d * 0.5)
		)
		if herd_pos.distance_to(p1_pos) > 15.0 and herd_pos.distance_to(p2_pos) > 15.0:
			for j in range(3):
				food_nodes.append({"pos": herd_pos + _random_circle_offset(rng, 2.0, 6.0), "amount": int(350 * food_mult), "kind": "food", "type": "hunt"})

	# 6. Relíquias Míticas Disputadas
	var relics: Array[Dictionary] = []
	var selected_relics := OlympusRelicCatalog.get_random_relics_for_map(relic_count, rng)
	for r_data in selected_relics:
		# Posiciona em locais neutros equidistantes
		var r_pos := Vector3(
			rng.randf_range(-half_w * 0.45, half_w * 0.45),
			0.0,
			rng.randf_range(-half_d * 0.45, half_d * 0.45)
		)
		if r_pos.distance_to(p1_pos) > 20.0 and r_pos.distance_to(p2_pos) > 20.0:
			var item: Dictionary = r_data.duplicate()
			item["pos"] = r_pos
			relics.append(item)

	# ── Aplicar flags de topografia do preset (AoM RMS) ──
	var water_zones: Array[Dictionary] = []
	var no_build_zones: Array[Dictionary] = []
	var koth_zone: Dictionary = {}
	var nomad_start: bool = is_nomad

	match water_type:
		"central_ocean", "central_pond", "ice_lake":
			if water_radius_ratio > 0.0:
				var water_r: float = min(half_w, half_d) * water_radius_ratio
				water_zones.append({
					"center": Vector3.ZERO,
					"radius": water_r,
					"type": water_type
				})
		"perimeter":
			# Água nas bordas do mapa (não precisa de zona central)
			pass
		"lava_perimeter":
			pass
		_:
			pass

	if no_build_center_ratio > 0.0:
		var nb_r: float = min(half_w, half_d) * no_build_center_ratio
		no_build_zones.append({
			"center": Vector3.ZERO,
			"radius": nb_r,
			"type": "no_build_center"
		})

	if has_koth_vault and hill_height > 0.0:
		koth_zone = {
			"center": Vector3.ZERO,
			"height": hill_height,
			"type": "koth_altar"
		}

	# Ajustar altura do platô se especificado
	if plateau_height > 0.0 and topography_type == "plateau":
		terrain_height = plateau_height

	return {
		"p1_base": p1_pos,
		"p2_base": p2_pos,
		"settlements": settlements,
		"gold_mines": gold_mines,
		"wood_nodes": wood_nodes,
		"food_nodes": food_nodes,
		"relics": relics,
		"map_bounds": Rect2(-half_w, -half_d, map_width, map_depth),
		"topography_type": topography_type,
		"biome_name": biome_name,
		"biome_material": biome_material,
		"biome_sky": biome_sky,
		"biome_water": biome_water,
		"biome_tree": biome_tree,
		"terrain_scale": terrain_scale,
		"terrain_height": terrain_height,
		"water_zones": water_zones,
		"no_build_zones": no_build_zones,
		"koth_zone": koth_zone,
		"nomad_start": nomad_start,
		"water_type": water_type,
		"water_radius_ratio": water_radius_ratio,
		"no_build_center_ratio": no_build_center_ratio,
		"plateau_height": plateau_height,
		"hill_height": hill_height,
		"has_koth_vault": has_koth_vault,
		"is_nomad": is_nomad
	}


## Helper para calcular deslocamento radial aleatório
static func _random_circle_offset(rng: RandomNumberGenerator, min_dist: float, max_dist: float) -> Vector3:
	var angle := rng.randf_range(0.0, TAU)
	var dist := rng.randf_range(min_dist, max_dist)
	return Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)

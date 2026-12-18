class_name OlympusTerrainDirector
extends RefCounted
## IA / Diretor Geografico de Terreno do Age of Mythology: Olympus.
## Gera relevos epicos em tempo real combinando:
##  1. Tectonica (cordilheiras perimetrais, vales, platos com rampas)
##  2. Hidrologia (rios meandrantes com vau, bacias de lagos/oasis/pantano, fenda de magma)
##  3. Erosao termica leve (suavizacao de taludes naturais sem perder penhascos)
##  4. Pintura geografica automatica (altitude + umidade + distancia de rota -> splat AoM 4 camadas)
##  5. Validacao competitiva (bases planas e corredor navegavel garantido)

const AomTerrain = preload("res://scripts/world/aom_terrain_library.gd")

const DEFAULT_GRID: int = 128
static var WATER_LEVEL: float = AomOfficialTables.get_active_sea_level()


## Gera malha 3D, heightmap e metadados geograficos para o BiomeMapGenerator.
static func build_geographic_terrain(
	arena_size: float,
	player_base: Vector3,
	enemy_base: Vector3,
	preset: Dictionary,
	biome_id: String,
	map_seed: int,
	use_aom_tex: bool
) -> Dictionary:
	var grid: int = DEFAULT_GRID
	var row: int = grid + 1
	var half: float = arena_size * 0.5
	var step: float = arena_size / float(grid)
	var topo: String = String(preset.get("topography_type", "open_plains"))
	var water_ratio: float = float(preset.get("water_radius_ratio", 0.0))

	# Ruido multi-escala (macro relevo + detalhe + umidade)
	var macro_noise := _make_noise(map_seed + 11, 0.014, 4)
	var ridge_noise := _make_noise(map_seed + 37, 0.028, 3)
	var humid_noise := _make_noise(map_seed + 73, 0.022, 3)

	var heights := PackedFloat32Array()
	heights.resize(row * row)
	var water_mask := PackedFloat32Array()
	water_mask.resize(row * row)

	var p1 := Vector2(player_base.x, player_base.z)
	var p2 := Vector2(enemy_base.x, enemy_base.z)
	var ab := p2 - p1
	var ab_len_sq: float = maxf(1.0, ab.length_squared())

	# --- FASE 1: TECTONICA & HIDROLOGIA ---
	# Pontos de montanha dispersa (seedados deterministamente)
	var mtn_rng := RandomNumberGenerator.new()
	mtn_rng.seed = map_seed + 555
	var mountain_peaks: Array[Vector2] = []
	var mtn_count: int = 6
	for _ in range(mtn_count):
		mountain_peaks.append(Vector2(mtn_rng.randi_range(int(-half * 0.85), int(half * 0.85)), mtn_rng.randi_range(int(-half * 0.85), int(half * 0.85))))

	# Pontos de abismo (casmo profundo) para mapas adequados
	var abyss_rng := RandomNumberGenerator.new()
	abyss_rng.seed = map_seed + 777
	var abyss_peaks: Array[Vector2] = []
	var abyss_count: int = topo in ["canyon_divide", "valley_gold", "erebus_volcanic"] and 2 or 0
	for _ in range(abyss_count):
		abyss_peaks.append(Vector2(abyss_rng.randi_range(int(-half * 0.6), int(half * 0.6)), abyss_rng.randi_range(int(-half * 0.6), int(half * 0.6))))

	# Pontos de dunas de areia para biomas de deserto
	var dune_rng := RandomNumberGenerator.new()
	dune_rng.seed = map_seed + 999
	var dune_peaks: Array[Vector2] = []
	var is_desert: bool = biome_id in ["nile_desert", "anatolia", "savannah"]
	var dune_count: int = is_desert and 8 or 0
	for _ in range(dune_count):
		dune_peaks.append(Vector2(dune_rng.randi_range(int(-half * 0.8), int(half * 0.8)), dune_rng.randi_range(int(-half * 0.8), int(half * 0.8))))

	# Pontos de fluxo de lava para erebus
	var lava_rng := RandomNumberGenerator.new()
	lava_rng.seed = map_seed + 333
	var lava_flows: Array[Vector2] = []
	var is_lava: bool = biome_id == "erebus_volcanic"
	var lava_count: int = is_lava and 4 or 0
	for _ in range(lava_count):
		lava_flows.append(Vector2(lava_rng.randi_range(int(-half * 0.7), int(half * 0.7)), lava_rng.randi_range(int(-half * 0.7), int(half * 0.7))))

	for gz in range(row):
		for gx in range(row):
			var wx: float = -half + float(gx) * step
			var wz: float = -half + float(gz) * step
			var p := Vector2(wx, wz)
			var idx: int = gz * row + gx

			# Relevo organico base (colinas suaves + cristas)
			var base_h: float = macro_noise.get_noise_2d(wx, wz) * 2.6 + 0.45
			var ridge: float = 1.0 - absf(ridge_noise.get_noise_2d(wx, wz))
			base_h += pow(clampf(ridge, 0.0, 1.0), 3.0) * 1.4

			# Montanhas dispersas (nao apenas perimetral) - estilo montanhas do AoM
			for mp in mountain_peaks:
				var md: float = p.distance_to(mp)
				if md < 12.0:
					var mh: float = 1.0 - md / 12.0
					var m_peak: float = pow(mh, 2.0) * 6.0 * (0.8 + 0.4 * ridge_noise.get_noise_2d(wx * 2.0, wz * 2.0))
					base_h += m_peak

			# Cordilheira perimetral (estilo Jotunheim / Valley of Kings)
			var edge_d: float = maxf(absf(wx), absf(wz)) / half
			if edge_d > 0.76:
				var rim: float = clampf((edge_d - 0.76) / 0.24, 0.0, 1.0)
				var peak_var: float = 0.75 + 0.5 * absf(ridge_noise.get_noise_2d(wx * 1.3, wz * 1.3))
				base_h += rim * rim * 8.2 * peak_var

			# Abismo / casmo profundo (areas intransitaveis)
			for ap in abyss_peaks:
				var ad: float = p.distance_to(ap)
				if ad < 9.0:
					var ah: float = 1.0 - ad / 9.0
					base_h = lerpf(base_h, -6.0, pow(ah, 2.0))  # casmo profundo

			# Dunas de areia para biomas de deserto
			if is_desert:
				for dp in dune_peaks:
					var dd: float = p.distance_to(dp)
					if dd < 10.0:
						var dh: float = 1.0 - dd / 10.0
						base_h += pow(dh, 1.5) * 1.8 * (0.7 + 0.3 * humid_noise.get_noise_2d(wx * 1.5, wz * 1.5))

			# Fluxos de lava para erebus_volcanic
			if is_lava:
				for lf in lava_flows:
					var ld: float = p.distance_to(lf)
					if ld < 11.0:
						var lh: float = 1.0 - ld / 11.0
						base_h = lerpf(base_h, 0.2, pow(lh, 2.0) * 0.9)  # plataforma de lava baixa

			var is_water: float = 0.0

			# Dinamica hidrologica e topografica por preset
			match topo:
				"central_sea", "worm_sea", "midgard_ring", "oasis", "watering_hole":
					var wr: float = arena_size * maxf(water_ratio, 0.16)
					var wobble: float = macro_noise.get_noise_2d(wx * 1.8, wz * 1.8) * (wr * 0.18)
					var d_center: float = p.length() + wobble
					if d_center < wr:
						var t_basin: float = clampf((wr - d_center) / maxf(4.0, wr * 0.35), 0.0, 1.0)
						base_h = lerpf(base_h, -2.1, smoothstep(0.0, 1.0, t_basin))
						is_water = t_basin
				"river_divide", "highlands":
					# Rio meandrante com vau central navegavel
					var meander: float = sin(wz * 0.065 + float(map_seed % 17)) * 6.5
					var river_d: float = absf(wx - meander)
					if river_d < 6.5:
						var bank: float = 1.0 - smoothstep(3.0, 6.5, river_d)
						if absf(wz) > 12.0:
							base_h = lerpf(base_h, -1.9, bank)
							is_water = bank
						else:
							# Vau raso navegavel
							base_h = lerpf(base_h, 0.05, bank)
				"dual_coast", "archipelago", "islands", "team_migration_sea":
					var coast_z: float = arena_size * 0.33 + macro_noise.get_noise_2d(wx * 1.2, 0.0) * 5.0
					if absf(wz) > coast_z:
						var t_c: float = clampf((absf(wz) - coast_z) / 8.0, 0.0, 1.0)
						base_h = lerpf(base_h, -2.0, smoothstep(0.0, 1.0, t_c))
						is_water = t_c
				"marshland":
					if p.length() > 13.0:
						var m_val: float = humid_noise.get_noise_2d(wx * 2.1, wz * 2.1)
						if m_val > 0.32:
							var t_m: float = clampf((m_val - 0.32) / 0.25, 0.0, 1.0)
							base_h = lerpf(base_h, -1.4, t_m)
							is_water = t_m
				"magma_rift":
					var rift_x: float = sin(wz * 0.05) * 5.0
					var rift_d: float = absf(wx - rift_x)
					if rift_d < 7.0 and absf(wz) > 11.0:
						var t_r: float = 1.0 - smoothstep(2.5, 7.0, rift_d)
						base_h = lerpf(base_h, -2.2, t_r)
						is_water = t_r
				"altar_hill":
					var hr: float = 22.0
					if p.length() < hr:
						var ht: float = 1.0 - (p.length() / hr)
						base_h = maxf(base_h, smoothstep(0.0, 1.0, ht) * 3.8)
				"canyon_divide", "valley_gold":
					var canyon_x: float = sin(wz * 0.045) * 4.5
					var cd: float = absf(wx - canyon_x)
					if cd < 14.0 and absf(wz) > 14.0:
						var wall: float = 1.0 - smoothstep(5.0, 14.0, cd)
						base_h += wall * 5.5
				"frozen_lake", "vinland_ice":
					var fr: float = arena_size * maxf(water_ratio, 0.20)
					if p.length() < fr:
						var t_f: float = 1.0 - smoothstep(fr * 0.65, fr, p.length())
						base_h = lerpf(base_h, -0.35, t_f) # gelo raso navegavel (estilo Ghost Lake)

			# --- FASE 2: VALIDACAO COMPETITIVA (bases planas + rota) ---
			var d_p1: float = p.distance_to(p1)
			var d_p2: float = p.distance_to(p2)
			var base_flat: float = clampf((minf(d_p1, d_p2) - 18.0) / 14.0, 0.0, 1.0)

			var t_proj: float = clampf((p - p1).dot(ab) / ab_len_sq, 0.0, 1.0)
			var road_d: float = (p1 + ab * t_proj).distance_to(p)
			var road_flat: float = clampf((road_d - 5.5) / 11.0, 0.0, 1.0)

			var final_h: float = base_h * minf(base_flat, road_flat)
			# Preserva depressao de agua fora das bases
			if is_water > 0.1 and base_flat > 0.5:
				final_h = minf(final_h, base_h)

			heights[idx] = final_h
			water_mask[idx] = is_water

	# --- FASE 3: EROSAO TERMICA LEVE (2 passagens para taludes naturais) ---
	_apply_thermal_erosion(heights, row, 2, 0.42, 0.28)

	# --- FASE 4: PINTURA GEOGRAFICA AUTOMATICA (4 camadas AoM) ---
	var v_colors := PackedColorArray()
	if use_aom_tex:
		v_colors.resize(row * row)
		for gz in range(row):
			for gx in range(row):
				var idx: int = gz * row + gx
				var wx: float = -half + float(gx) * step
				var wz: float = -half + float(gz) * step
				var p := Vector2(wx, wz)
				var h: float = heights[idx]
				var edge_d: float = maxf(absf(wx), absf(wz)) / half
				var d_base: float = minf(p.distance_to(p1), p.distance_to(p2))
				var t_proj: float = clampf((p - p1).dot(ab) / ab_len_sq, 0.0, 1.0)
				var road_d: float = (p1 + ab * t_proj).distance_to(p)
				var humid: float = humid_noise.get_noise_2d(wx * 1.4, wz * 1.4)

				var ttype: String = "grass"
				if topo in ["frozen_lake", "vinland_ice"] and p.length() < arena_size * maxf(water_ratio, 0.20):
					ttype = "sand" # camada A = gelo/costa na tundra
				elif d_base < 14.0 + humid * 3.0:
					ttype = "dirt"
				elif edge_d > 0.66 or humid > 0.18 or (biome_id == "erebus_volcanic" and h > 1.8):
					ttype = "forest"
				v_colors[idx] = AomTerrain.vertex_weights(ttype, h, WATER_LEVEL)

	# --- FASE 5: CONSTRUCAO DA MALHA 3D ---
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz in range(grid):
		for gx in range(grid):
			var i00: int = gz * row + gx
			var i10: int = i00 + 1
			var i01: int = (gz + 1) * row + gx
			var i11: int = i01 + 1

			var v00 := Vector3(-half + float(gx) * step, heights[i00], -half + float(gz) * step)
			var v10 := Vector3(-half + float(gx + 1) * step, heights[i10], -half + float(gz) * step)
			var v01 := Vector3(-half + float(gx) * step, heights[i01], -half + float(gz + 1) * step)
			var v11 := Vector3(-half + float(gx + 1) * step, heights[i11], -half + float(gz + 1) * step)

			var uv00 := Vector2(float(gx) / float(grid), float(gz) / float(grid))
			var uv10 := Vector2(float(gx + 1) / float(grid), float(gz) / float(grid))
			var uv01 := Vector2(float(gx) / float(grid), float(gz + 1) / float(grid))
			var uv11 := Vector2(float(gx + 1) / float(grid), float(gz + 1) / float(grid))

			if use_aom_tex:
				st.set_color(v_colors[i00]); st.set_uv(uv00); st.add_vertex(v00)
				st.set_color(v_colors[i10]); st.set_uv(uv10); st.add_vertex(v10)
				st.set_color(v_colors[i11]); st.set_uv(uv11); st.add_vertex(v11)

				st.set_color(v_colors[i00]); st.set_uv(uv00); st.add_vertex(v00)
				st.set_color(v_colors[i11]); st.set_uv(uv11); st.add_vertex(v11)
				st.set_color(v_colors[i01]); st.set_uv(uv01); st.add_vertex(v01)
			else:
				st.set_uv(uv00); st.add_vertex(v00)
				st.set_uv(uv10); st.add_vertex(v10)
				st.set_uv(uv11); st.add_vertex(v11)

				st.set_uv(uv00); st.add_vertex(v00)
				st.set_uv(uv11); st.add_vertex(v11)
				st.set_uv(uv01); st.add_vertex(v01)

	st.generate_normals()
	st.generate_tangents()
	return {
		"mesh": st.commit(),
		"heights": heights,
		"grid": grid,
		"half": half,
		"step": step,
	}


static func _make_noise(seed_val: int, freq: float, octaves: int) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.fractal_type = FastNoiseLite.FRACTAL_FBM
	n.fractal_octaves = octaves
	n.frequency = freq
	n.seed = seed_val
	return n


## Erosao termica: transfere parte do excesso de altura acima do talude para vizinhos mais baixos.
static func _apply_thermal_erosion(heights: PackedFloat32Array, row: int, iterations: int, talus: float, strength: float) -> void:
	var buf := PackedFloat32Array()
	buf.resize(heights.size())
	for _it in range(iterations):
		for i in range(heights.size()):
			buf[i] = heights[i]
		for gz in range(1, row - 1):
			for gx in range(1, row - 1):
				var idx: int = gz * row + gx
				var h: float = buf[idx]
				var max_diff: float = 0.0
				var total_diff: float = 0.0
				var n_ids: Array[int] = [idx - 1, idx + 1, idx - row, idx + row]
				for nid in n_ids:
					var d: float = h - buf[nid]
					if d > talus:
						total_diff += d
						max_diff = maxf(max_diff, d)
				if total_diff > 0.0:
					var move: float = strength * (max_diff - talus)
					heights[idx] -= move
					for nid in n_ids:
						var d: float = h - buf[nid]
						if d > talus:
							heights[nid] += move * (d / total_diff)

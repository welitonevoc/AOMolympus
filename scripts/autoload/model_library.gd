extends Node
## Biblioteca Hibrida de Modelos 3D (Autoload ModelLibrary — Fases 1, 2 e 3).
## 1) Procura primeiro por arquivos .glb exportados da Galeria 3D (res://models/buildings e /units)
## 2) Caso ainda nao exportado, gera malha procedural PBR detalhada para todas as 8 construcoes (T1-T5)
##    e 7 classes de unidades em todos os 5 panteoes, com tintura de faccao inimiga e aura Heroi Atlante.

static var _scene_cache: Dictionary = {}
static var _manifest_cache: Dictionary = {}

## Mapeamento oficial (panteao -> classe -> pasta autocontida AoM: The Titans)
const AOM_UNIT_BUNDLES: Dictionary = {
	"greek": {
		"villager": ["villager_greek", "villager_greek_zeus", "villager_greek_hades", "villager_greek_poseidon"],
		"master_villager": ["master_villager_greek"],
		"infantry": ["hoplite", "swordman", "spartan_hoplite", "theban_sacred_band"],
		"archer": ["toxotes", "agrianian"],
		"cavalry": ["hippikon", "amazon_horse_archer"],
		"hero": [
			"hero_greek_ajax", "hero_greek_achilles", "hero_greek_heracles", "hero_greek_jason",
			"hero_greek_theseus", "hero_greek_odysseus", "hero_greek_perseus", "arkantos",
			"hero_leonidas", "hero_alexander", "hero_amazon_queen", "hero_achilles_em",
			"ajax", "hector", "kos", "phocus", "pollux", "teleon", "idas", "tarkus",
			"helle", "acheus", "libon", "philon", "zethos", "charon", "hero_physician"
		],
		"myth": ["minotaur", "colossus", "colossus_zeus", "centaur", "cyclops", "chimera", "hippocampus"],
		"scout": ["scout", "flying_scout"],
		"caravan": ["caravan_greek"],
		"caravan_greek": ["caravan_greek"],
		"trireme": ["trireme", "ramming_ship_greek", "siege_ship_greek"],
		"transport_ship": ["transport_ship_greek"],
		"fishing_ship": ["egyptian/fishing_ship_egyptian", "atlantean/fishing_ship_atlantean"],
		"god": ["avatar_zeus", "avatar_poseidon", "avatar_hades"],
	},
	"egyptian": {
		"villager": ["villager_egyptian"],
		"infantry": ["spearman", "axeman", "infantry_khopesh", "nubian_warrior"],
		"archer": ["chariot_archer", "slinger", "nubian_archer"],
		"cavalry": ["camelry", "mercenary_cavalry", "dwarf_elephant"],
		"hero": [
			"pharaoh", "priest", "hero_amanra_queen", "hero_osiris_falcon",
			"general_imothep", "ahhotep", "neheb", "amnu", "sethos", "tiye",
			"djoser", "amnus_guard", "corrupted_son_of_osiris"
		],
		"priest": ["priest"],
		"scout": ["priest", "greek/scout"],
		"trireme": ["kebenit", "ramming_ship_egyptian", "siege_ship_egyptian"],
		"transport_ship": ["transport_ship_egyptian"],
		"fishing_ship": ["fishing_ship_egyptian"],
		"myth": ["apep_colossal", "petsuchos", "avenger", "sphinx", "armored_elephant"],
		"god": ["avatar_ra", "avatar_isis", "avatar_set"],
	},
	"norse": {
		"villager": ["villager_norse", "dwarf"],
		"ox_cart": ["ox_cart"],
		"scout": ["ulfsark"],
		"infantry": ["ulfsark", "huskarl", "akimbo_warrior"],
		"archer": ["archer_bogsveigir", "throwing_axeman", "alfar"],
		"cavalry": ["raiding_cavalry", "jarl"],
		"trireme": ["longboat", "ramming_ship_norse", "siege_ship_norse"],
		"transport_ship": ["transport_ship_norse"],
		"fishing_ship": ["atlantean/fishing_ship_atlantean", "egyptian/fishing_ship_egyptian"],
		"hero": [
			"hero_valkyrie_em", "hero_brun",
			"hero_norse",
			"vibald", "angrim", "niordsir", "ulf", "harald", "skarde", "bjorn"
		],
		"myth": [
			"valkyrie", "frost_giant", "troll",
			"battle_boar_frost", "fire_giant_frost", "mountain_giant_snow",
			"kraken_ice", "jormund_frost", "nidhogg_frost", "troll_frost"
		],
		"god": ["avatar_thor", "avatar_odin", "avatar_loki"],
	},
	"atlantean": {
		"villager": ["villager_atlantean"],
		"scout": ["oracle_scout", "oracle_hero"],
		"infantry": ["murmillo", "fanatic"],
		"archer": ["archer_atlantean"],
		"cavalry": ["javelin_cavalry", "contarius"],
		"siege": ["siege_onager"],
		"trireme": ["bireme", "fire_ship_atlantean", "siege_ship_atlantean"],
		"transport_ship": ["transport_ship_atlantean"],
		"fishing_ship": ["fishing_ship_atlantean"],
		"hero": [
			"villager_atlantean_hero", "archer_atlantean_hero", "ajax_frost",
			"tambal", "fendrel", "fendrel_call_army"
		],
		"myth": ["automaton", "argus", "promethean"],
		"god": ["avatar_kronos", "avatar_ouranos", "avatar_gaia"],
	},
	"chinese": {
		"villager": ["greek/villager_greek"],
		"infantry": ["hou_jin", "general_zheng"],
		"archer": ["huang"],
		"cavalry": ["general_han", "tang"],
		"hero": [
			"general_han", "general_zheng", "general_wang", "huang",
			"jian_chen", "lao_ming", "hou_jin", "tang"
		],
		"myth": ["greek/colossus"],
	},
	"aztec": {
		"villager": ["villager_aztec", "villager_female_aztec"],
		"scout": ["papalotl_runner"],
		"fishing_ship": ["fishing_canoe"],
		"trireme": ["hammer_canoe"],
		"transport_ship": ["greek/transport_ship_greek"],
		"infantry": ["cuextecatl", "papalotl_runner", "cuachicqueh", "otomitl", "skull_knight", "shadow_warrior"],
		"archer": ["tequihuah", "feathered_warrior", "quicklime_slinger"],
		"cavalry": ["papalotl_runner", "eagle_knight", "jaguar_knight"],
		"hero": [
			"tlatoani", "warrior_priest", "celestial_priest",
			"coyote_priest", "xoloitzcuintle"
		],
		"myth": [
			"jaguar_knight", "eagle_knight", "ahuitzotl", "amoxoaque",
			"axolotl", "centzon_huitznahua", "giant_aztec", "itzapapalotl",
			"maquizcoatl", "tlaloque", "tzitzimime", "xiuhcoatl",
			"xochitonal", "yahui", "acihuatl", "quetzal_bird", "titan_aztec"
		],
	},
	"roman": {
		"villager": ["greek/villager_greek"],
		"infantry": ["roman/roman_legionary", "roman/roman_praetorian", "roman/roman_triarii"],
		"archer": ["greek/toxotes"],
		"cavalry": ["roman/roman_praetorian_cavalry"],
		"hero": [
			"roman/hero_roman_centurion", "roman/hero_roman_aquilifer", "roman/hero_principes"
		],
		"myth": ["greek/colossus"],
	},
}

## Mapeamento oficial de construcoes (panteao -> building_kind -> "<civ>/<slug>" em cidade/)
const AOM_BUILDING_BUNDLES: Dictionary = {
	"greek": {
		"town_center": ["greek/town_center"],
		"house": ["greek/house", "egyptian/house"],
		"storehouse": ["greek/storehouse"],
		"granary": ["greek/granary", "greek/storehouse"],
		"farm": ["greek/farm", "greek/granary"],
		"market": ["greek/market", "egyptian/market"],
		"armory": ["greek/armory", "egyptian/armory"],
		"dock": ["greek/dock", "egyptian/dock"],
		"temple": ["greek/temple", "greek/temple_underworld", "egyptian/temple"],
		"monument": ["greek/santuario_grego", "egyptian/monument"],
		"barracks": ["greek/academy"],
		"archery": ["greek/archery_range"],
		"stable": ["greek/stable"],
		"tower": ["greek/tower", "shared/tower", "egyptian/starting_tower"],
		"wall": ["greek/wall", "shared/tower", "egyptian/outpost"],
		"mirror_tower": ["atlantean/tower_mirror", "shared/tower"],
		"sky_passage": ["atlantean/sky_passage", "shared/tower"],
		"fortress": ["greek/fortress"],
		"divine_altar": ["greek/santuario_grego", "egyptian/monument", "greek/temple_underworld"],
		"shrine": ["greek/santuario_grego"],
		"wonder": ["greek/wonder", "egyptian/wonder"],
		"titan_gate": ["egyptian/titan_gate"],
	},
	"egyptian": {
		"town_center": ["egyptian/settlement_level_1", "greek/town_center"],
		"house": ["egyptian/house"],
		"storehouse": ["egyptian/lumber_camp", "egyptian/mining_camp"],
		"granary": ["egyptian/granary"],
		"market": ["egyptian/market"],
		"armory": ["greek/armory", "egyptian/armory"],
		"dock": ["greek/dock", "egyptian/dock"],
		"temple": ["egyptian/temple"],
		"monument": ["egyptian/monument", "egyptian/monument_2", "egyptian/monument_3", "egyptian/monument_4", "egyptian/monument_5"],
		"barracks": ["egyptian/barracks"],
		"archery": ["egyptian/siege_camp", "egyptian/barracks"],
		"stable": ["egyptian/migdol_stronghold", "greek/stable"],
		"tower": ["egyptian/starting_tower", "egyptian/outpost", "shared/tower"],
		"wall": ["egyptian/outpost", "shared/tower"],
		"mirror_tower": ["atlantean/tower_mirror", "egyptian/ballista_tower"],
		"sky_passage": ["atlantean/sky_passage", "egyptian/obelisk"],
		"fortress": ["egyptian/migdol_stronghold"],
		"divine_altar": ["egyptian/santuario_egipcio", "egyptian/monument", "egyptian/shrine"],
		"shrine": ["egyptian/santuario_egipcio"],
		"wonder": ["egyptian/wonder", "egyptian/pyramid_large"],
		"titan_gate": ["egyptian/titan_gate"],
	},
	"norse": {
		"town_center": ["greek/town_center", "egyptian/settlement_level_1"],
		"house": ["norse/longhouse", "egyptian/house"],
		"storehouse": ["greek/storehouse", "egyptian/lumber_camp"],
		"granary": ["greek/granary", "egyptian/granary"],
		"market": ["egyptian/market"],
		"armory": ["norse/dwarf_foundry", "egyptian/armory"],
		"dock": ["egyptian/dock"],
		"temple": ["egyptian/temple", "greek/temple_underworld"],
		"monument": ["norse/santuario_nordico", "egyptian/monument"],
		"barracks": ["norse/longhouse"],
		"archery": ["norse/hill_fort", "greek/archery_range"],
		"stable": ["norse/hill_fort", "greek/stable"],
		"tower": ["norse/odins_tower", "shared/tower"],
		"wall": ["norse/odins_tower", "shared/tower"],
		"mirror_tower": ["atlantean/tower_mirror", "norse/odins_tower"],
		"sky_passage": ["atlantean/sky_passage", "norse/odins_tower"],
		"fortress": ["norse/hill_fort", "norse/hill_fort_snow"],
		"divine_altar": ["norse/santuario_nordico", "norse/odins_tower", "egyptian/monument"],
		"shrine": ["norse/santuario_nordico"],
		"wonder": ["greek/wonder", "egyptian/wonder"],
		"titan_gate": ["egyptian/titan_gate"],
	},
	"atlantean": {
		"town_center": ["greek/town_center", "egyptian/settlement_level_1"],
		"house": ["atlantean/manor"],
		"storehouse": ["atlantean/guild", "greek/storehouse"],
		"granary": ["atlantean/guild", "greek/granary"],
		"market": ["atlantean/guild", "egyptian/market"],
		"armory": ["greek/armory", "egyptian/armory"],
		"dock": ["greek/dock", "egyptian/dock"],
		"temple": ["atlantean/temple_overgrown", "egyptian/temple"],
		"monument": ["atlantean/santuario_atlante", "egyptian/monument"],
		"barracks": ["atlantean/counter_building"],
		"archery": ["atlantean/counter_building", "greek/archery_range"],
		"stable": ["atlantean/palace", "greek/stable"],
		"tower": ["atlantean/tower_mirror", "shared/tower"],
		"wall": ["atlantean/tower_mirror", "shared/tower"],
		"mirror_tower": ["atlantean/tower_mirror"],
		"sky_passage": ["atlantean/sky_passage"],
		"fortress": ["atlantean/palace"],
		"divine_altar": ["atlantean/santuario_atlante", "atlantean/sky_passage", "atlantean/temple_overgrown"],
		"shrine": ["atlantean/santuario_atlante"],
		"wonder": ["greek/wonder", "egyptian/wonder"],
		"titan_gate": ["egyptian/titan_gate"],
	},
	"aztec": {
			"town_center": ["aztec/town_center"],
			"house": ["aztec/house"],
			"temple": ["aztec/temple", "aztec/tzompantli"],
			"barracks": ["aztec/barracks"],
			"archery": ["aztec/calmecac"],
			"stable": ["aztec/calmecac"],
			"tower": ["aztec/tower"],
			"fortress": ["aztec/calmecac"],
			"divine_altar": ["aztec/tzompantli", "aztec/temple"],
			"wonder": ["aztec/wonder_quetzalcoatl", "aztec/wonder_huitzilopochtli", "aztec/wonder_tezcatlipoca"],
			"titan_gate": ["aztec/titan_gate"],
		},
		"chinese": {
			"town_center": ["greek/town_center", "egyptian/settlement_level_1"],
			"house": ["greek/storehouse", "egyptian/house"],
			"temple": ["greek/temple_underworld", "egyptian/temple"],
		"monument": ["greek/santuario_grego", "egyptian/monument"],
			"barracks": ["greek/academy"],
			"archery": ["greek/archery_range"],
			"stable": ["greek/stable"],
			"tower": ["greek/tower", "shared/tower", "egyptian/starting_tower"],
		"wall": ["greek/wall", "shared/tower", "egyptian/outpost"],
		"mirror_tower": ["atlantean/tower_mirror", "shared/tower"],
		"sky_passage": ["atlantean/sky_passage", "shared/tower"],
			"fortress": ["greek/fortress"],
			"divine_altar": ["greek/santuario_grego", "egyptian/monument", "greek/temple_underworld"],
			"shrine": ["greek/santuario_grego"],
			"wonder": ["greek/wonder", "egyptian/wonder"],
			"titan_gate": ["egyptian/titan_gate"],
		},
		"roman": {
		"town_center": ["greek/town_center"],
		"house": ["greek/storehouse"],
		"temple": ["roman/temple_of_jupiter", "greek/temple_underworld"],
		"barracks": ["greek/academy"],
		"archery": ["greek/archery_range"],
		"stable": ["greek/stable"],
		"tower": ["shared/tower"],
		"fortress": ["greek/fortress"],
		"divine_altar": ["roman/temple_of_jupiter"],
		"shrine": ["greek/santuario_grego", "egyptian/santuario_egipcio"],
		"wonder": ["roman/temple_of_jupiter"],
		"titan_gate": ["egyptian/titan_gate"],
	},
}

## Fallbacks INTENCIONAIS (design/histórico) — NÃO corrigir, não alertar no validador.
## Chave = "panteao/building_kind" que aponta propositalmente para outro panteao.
## Valor = slug(s) de destino (string ou array).
const INTENTIONAL_FALLBACKS: Dictionary = {
	"aztec/stable": "greek/stable",                               # Astecas não tinham cavalaria no AoM original
	"greek/house": ["atlantean/manor", "egyptian/house"],         # Casa mediterrânea (mármore/terracota), separada do Storehouse de madeira/ouro
	"egyptian/stable": "greek/stable",                            # Egípcios: cavalaria só via Migdol Stronghold (fortress)
	"norse/tower": "shared/tower",                                # Torre genérica de upgrade compartilhado (Watch Tower)
	"atlantean/tower": "shared/tower",                            # Idem: torre de upgrade genérica além da Tower Mirror própria
	"greek/tower": "shared/tower",                                # Grego usa shared/tower como fallback de torre genérica
	"greek/wonder": "egyptian/wonder",                            # Wonder grego não modelado ainda; usa egípcio temporariamente
	"greek/titan_gate": "egyptian/titan_gate",                    # Titan gate grego não modelado ainda
	"norse/wonder": "egyptian/wonder",                            # Wonder nórdico só tem destruição; vivo usa egípcio
	"norse/titan_gate": "egyptian/titan_gate",                    # Titan gate nórdico não modelado
	"atlantean/wonder": "egyptian/wonder",                        # Wonder atlanteano só tem destruição; vivo usa egípcio
	"atlantean/titan_gate": "egyptian/titan_gate",                # Titan gate atlanteano não modelado (exceto sky_passage)
	"chinese/*": "greek/*",                                       # Chinês: pasta cidade/ inexistente; todo fallback para grego/egípcio
	"roman/*": "greek/*",                                         # Romano: quase vazio; fallback majoritário grego
}

## Fallbacks por FALTA DE MODELO (precisam criar) — validador deve avisar (WARN/ERROR).
## Chave = "panteao/building_kind" que cai em fallback por ausência de manifest.json próprio.
## Valor = null (indica que modelo próprio deveria existir).
const MISSING_MODELS: Dictionary = {
	"egyptian/town_center": null,                                 # Settlement próprio não extraído
	"egyptian/granary": null,                                     # Granary egípcio não existe
	"norse/town_center": null,                                    # Longhouse TC próprio não extraído
	"norse/temple": null,                                         # Temple nórdico não extraído
	"norse/barracks": null,                                       # Barracks nórdico não extraído
	"norse/archery": null,                                        # Archery nórdico não extraído
	"norse/stable": null,                                         # Stable nórdico não extraído
	"norse/titan_gate": null,                                     # Titan gate nórdico não extraído
	"atlantean/town_center": null,                                # Settlement/TC atlanteano não extraído
	"atlantean/barracks": null,                                   # Barracks atlanteano não extraído
	"atlantean/archery": null,                                    # Archery atlanteano não extraído
	"atlantean/stable": null,                                     # Stable atlanteano não extraído
	"aztec/fortress": null,                                       # Fortress asteca não extraído
	"chinese/town_center": null, "chinese/house": null,
	"chinese/temple": null, "chinese/barracks": null,
	"chinese/archery": null, "chinese/stable": null,
	"chinese/tower": null, "chinese/fortress": null,
	"chinese/divine_altar": null, "chinese/shrine": null,
	"chinese/wonder": null, "chinese/titan_gate": null,
	"roman/town_center": null, "roman/house": null,
	"roman/barracks": null, "roman/archery": null,
	"roman/stable": null, "roman/tower": null,
	"roman/fortress": null, "roman/shrine": null,
	"roman/wonder": null, "roman/titan_gate": null,
}

## Mapeamento oficial de pacotes de colapso de edifícios (Magnified Destruction)
const AOM_DESTRUCTION_BUNDLES: Dictionary = {
	"greek": {
		"fortress": "greek/destruicao_fortaleza",
		"tower": "greek/destruicao_torre",
		"wonder": "greek/destruicao_maravilha",
	},
	"egyptian": {
		"fortress": "egyptian/destruicao_fortaleza",
		"tower": "egyptian/destruicao_torre",
		"wonder": "egyptian/destruicao_maravilha",
	},
	"norse": {
		"fortress": "norse/destruicao_fortaleza",
		"tower": "norse/destruicao_torre",
		"wonder": "norse/destruicao_maravilha",
	},
	"atlantean": {
		"fortress": "atlantean/destruicao_palacio",
		"tower": "atlantean/destruicao_torre",
		"wonder": "atlantean/destruicao_maravilha",
	},
}


## Instancia o visual 3D animado de colapso de um edifício destruído (Magnified Destruction)
static func create_building_collapse_visual(
	pantheon_id: String,
	building_kind: String,
	global_pos: Vector3,
	parent_node: Node
) -> Node3D:
	var civ_map: Dictionary = AOM_DESTRUCTION_BUNDLES.get(pantheon_id, AOM_DESTRUCTION_BUNDLES["greek"])
	var rel_bundle: String = String(civ_map.get(building_kind, ""))
	if rel_bundle == "":
		if building_kind in ["fortress", "migdol_stronghold", "hill_fort", "palace"]:
			rel_bundle = String(civ_map.get("fortress", ""))
		elif building_kind in ["tower", "watchtower", "guardtower", "outpost"]:
			rel_bundle = String(civ_map.get("tower", ""))
		elif building_kind in ["wonder", "titan_gate", "divine_altar", "temple"]:
			rel_bundle = String(civ_map.get("wonder", ""))
	if rel_bundle == "":
		return null
	var bundle_path: String = "res://models/civilizations/%s/cidade/%s" % [rel_bundle.get_slice("/", 0), rel_bundle.get_slice("/", 1)]
	var slug: String = rel_bundle.get_slice("/", 1)
	var inst: Node3D = _instantiate_aom_bundle(bundle_path, slug, "idle")
	if inst == null:
		return null
	_force_opaque_materials(inst)
	parent_node.add_child(inst)
	inst.global_position = global_pos
	var anim_player: AnimationPlayer = _find_animation_player(inst)
	if anim_player != null and anim_player.has_animation("idle"):
		anim_player.play("idle")
	var tween := inst.create_tween()
	tween.tween_interval(2.5)
	tween.tween_property(inst, "position:y", inst.position.y - 1.8, 2.0)
	tween.tween_callback(inst.queue_free)
	return inst


static func create_building_visual(
	pantheon_id: String,
	building_kind: String,
	age_tier: int,
	_faction: String = "player"
) -> Node3D:
	var tier: int = clampi(age_tier, 1, 5)
	var age_model_tier: int = clampi(tier, 1, 4)

	var civ_key: String = pantheon_id if AOM_BUILDING_BUNDLES.has(pantheon_id) else "greek"
	var civ_map: Dictionary = AOM_BUILDING_BUNDLES.get(civ_key, {})
	var bundle_refs: Array = []
	if civ_map.has(building_kind):
		bundle_refs.append_array(civ_map[building_kind])
	if civ_key != "greek" and AOM_BUILDING_BUNDLES["greek"].has(building_kind):
		for g_ref in AOM_BUILDING_BUNDLES["greek"][building_kind]:
			if not bundle_refs.has(g_ref):
				bundle_refs.append(g_ref)

	for ref in bundle_refs:
		var parts: PackedStringArray = String(ref).split("/")
		if parts.size() != 2:
			continue
		var civ: String = parts[0]
		var slug: String = parts[1]
		var bundle_dir: String = "res://models/civilizations/%s/cidade/%s" % [civ, slug]
		var candidates: Array[String] = [
			"%s/%s_age%d.glb" % [bundle_dir, slug, age_model_tier],
			"%s/%s_base.glb" % [bundle_dir, slug],
		]
		for path in candidates:
			var loaded: Node3D = _try_instantiate_glb(path)
			if loaded != null:
				var is_farm: bool = building_kind == "farm"
				_force_opaque_materials(loaded, is_farm, is_farm)
				# Edifícios AoM (.grn -> .glb) já têm o piso no Y=0.0 com fundação/estacas abaixo de 0;
				# não erguer pelo min_y negativo (evita Centro Urbano e Doca flutuando!).
				loaded.position.y = 0.0
				_log_model_diag("BUILDING:" + building_kind, path, loaded)
				return loaded

	push_error("ModelLibrary: modelo AoM nao encontrado para construcao '%s' (%s)." % [building_kind, pantheon_id])
	return Node3D.new()


static func create_neutral_settlement_visual() -> Node3D:
	var glb_path: String = "res://models/neutral/empty_settlement.glb"
	var loaded: Node3D = _try_instantiate_glb(glb_path)
	if loaded == null:
		push_error("ModelLibrary: nao foi possivel carregar o assentamento neutro: %s" % glb_path)
		return Node3D.new()
	# settlement_anim.txt conecta seis instâncias Grass aos hotspots do Settlement.
	# Os BRGs originais têm origem no hotspot e foram convertidos para estes GLBs;
	# o anel usa o raio da malha neutra (aprox. 5,3 m) para manter as folhas fora das paredes.
	var grass_variants: Array[String] = ["a", "c", "e", "g", "b", "h"]
	var grass_angles: Array[float] = [0.0, 1.0472, 2.0944, 3.1416, 4.1888, 5.2360]
	for grass_idx in range(grass_variants.size()):
		var grass_path: String = "res://models/neutral/grass/grass_%s.glb" % grass_variants[grass_idx]
		var grass: Node3D = _try_instantiate_glb(grass_path)
		if grass == null:
			continue
		var angle: float = grass_angles[grass_idx]
		grass.name = "SettlementGrass_%s" % grass_variants[grass_idx].to_upper()
		grass.position = Vector3(cos(angle) * 4.25, 0.0, sin(angle) * 4.25)
		grass.rotation.y = -angle + PI * 0.5
		loaded.add_child(grass)
	return loaded


static func create_farm_stage_visual(stage: int) -> Node3D:
	## Estágios oficiais da Fazenda AoM (farm_anim.txt: ConstructionLogic 0 33 66 -> Cabbage01..04).
	var bundle_dir: String = "res://models/civilizations/greek/cidade/farm"
	var clamped: int = clampi(stage, 1, 4)
	var glb_path: String = "%s/farm_stage%d.glb" % [bundle_dir, clamped] if clamped < 4 else "%s/farm_age1.glb" % bundle_dir
	var loaded: Node3D = _try_instantiate_glb(glb_path)
	if loaded == null:
		loaded = _try_instantiate_glb("%s/farm_base.glb" % bundle_dir)
	if loaded != null:
		_force_opaque_materials(loaded, true, true)
		loaded.position.y = 0.0
		return loaded
	return Node3D.new()


static func create_unit_visual(
	pantheon_id: String,
	unit_kind: String,
	faction: String = "player",
	is_promoted_hero: bool = false,
	major_god_id: String = ""
) -> Node3D:
	var p: Dictionary = PantheonCatalog.get_pantheon(pantheon_id)
	var civ_key: String = pantheon_id if AOM_UNIT_BUNDLES.has(pantheon_id) else "greek"
	var civ_map: Dictionary = AOM_UNIT_BUNDLES.get(civ_key, {})

	var slug_candidates: Array[String] = []
	var god_clean: String = major_god_id.to_lower().replace("_major", "").strip_edges()
	if civ_key == "greek" and unit_kind == "villager" and god_clean in ["hades", "poseidon"]:
		slug_candidates.append("villager_greek_%s" % god_clean)
	slug_candidates.append(unit_kind)
	if civ_map.has(unit_kind):
		for s in civ_map[unit_kind]:
			slug_candidates.append(String(s))
	# Fallback para grego caso a classe nao exista no panteao
	if civ_key != "greek" and AOM_UNIT_BUNDLES["greek"].has(unit_kind):
		for s in AOM_UNIT_BUNDLES["greek"][unit_kind]:
			slug_candidates.append(String(s))

	var civ_search: Array[String] = [civ_key]
	if civ_key != "greek":
		civ_search.append("greek")

	for c_dir in civ_search:
		for slug in slug_candidates:
			var bundle_dir: String = "res://models/civilizations/%s" % slug if "/" in slug else "res://models/civilizations/%s/%s" % [c_dir, slug]
			var actual_slug: String = slug.get_slice("/", 1) if "/" in slug else slug
			var assembled: Node3D = _instantiate_aom_bundle(bundle_dir, actual_slug, "idle")
			if assembled != null:
				# Modelos AoM usam morph targets (blend shapes) separados por GLB;
				# consolidar em um unico AnimationPlayer descartaria os morph targets de walk/gather/attack/death.
				# A troca de acao + acessorios e feita por ModelLibrary.switch_aom_action().
				if is_promoted_hero:
					_attach_hero_aura(assembled, Color("#38bdf8"))
				return assembled

	return _build_procedural_unit(p, unit_kind, faction, is_promoted_hero, major_god_id)


static func _load_aom_manifest(bundle_dir: String) -> Dictionary:
	if _manifest_cache.has(bundle_dir):
		return _manifest_cache[bundle_dir]
	var mpath: String = "%s/manifest.json" % bundle_dir
	var data: Dictionary = {}
	if FileAccess.file_exists(mpath):
		var fa := FileAccess.open(mpath, FileAccess.READ)
		if fa != null:
			var parsed: Variant = JSON.parse_string(fa.get_as_text())
			fa.close()
			if parsed is Dictionary:
				data = parsed
	_manifest_cache[bundle_dir] = data
	return data


static func _instantiate_aom_bundle(bundle_dir: String, slug: String, initial_action: String = "idle"):
	var manifest: Dictionary = _load_aom_manifest(bundle_dir)
	var glb_path: String = ""
	var anims: Dictionary = manifest.get("animations", {})
	var base_action: String = initial_action
	if not anims.has(base_action) and initial_action.begins_with("gather_"):
		base_action = "gather"
	elif base_action == "build" and String(anims.get("build", "")) == "animations/idle.glb" and anims.has("gather"):
		base_action = "gather"
	if anims.has(base_action):
		glb_path = "%s/%s" % [bundle_dir, String(anims[base_action])]
	elif manifest.has("base"):
		glb_path = "%s/%s" % [bundle_dir, String(manifest["base"])]
	else:
		glb_path = "%s/%s_base.glb" % [bundle_dir, slug]

	var loaded: Node3D = _try_instantiate_glb(glb_path)
	if loaded == null:
		# Tenta fallback para o base.glb caso o clipe animado nao exista
		var base_fallback: String = "%s/%s_base.glb" % [bundle_dir, slug]
		if base_fallback != glb_path:
			loaded = _try_instantiate_glb(base_fallback)
	if loaded == null:
		return null

	_force_opaque_materials(loaded)
	_apply_external_manifest_texture(loaded, bundle_dir, manifest)
	_align_model_to_ground(loaded)
	if slug == "nemean_lion":
		loaded.rotation.y = PI
	elif slug == "master_villager_greek":
		loaded.scale = Vector3.ONE * 1.12
		_attach_hero_aura(loaded, Color("#fbbf24"))
	_attach_aom_accessories(loaded, bundle_dir, manifest, slug, initial_action)
	_log_model_diag("UNIT:" + slug + ":" + initial_action, glb_path, loaded)

	# Inicia o AnimationPlayer do clipe automaticamente em loop (autoplay garante reprodução no Godot 4.8 ao entrar na árvore!)
	var anim_player: AnimationPlayer = _find_animation_player(loaded)
	if anim_player != null:
		var list: PackedStringArray = anim_player.get_animation_list()
		if list.size() > 0:
			var chosen: String = _pick_anim_name_for_action(list, initial_action)
			var anim_res: Animation = anim_player.get_animation(chosen)
			if anim_res != null:
				anim_res.loop_mode = Animation.LOOP_NONE if initial_action == "death" else Animation.LOOP_LINEAR
			anim_player.autoplay = chosen
			anim_player.play(chosen)

	loaded.set_meta("aom_bundle_dir", bundle_dir)
	loaded.set_meta("aom_slug", slug)
	loaded.set_meta("aom_action", initial_action)
	return loaded


## Consolida todas as animacoes dos GLBs separados em um unico AnimationPlayer no modelo base
## Isso permite ter um unico modelo com varias animacoes (idle, walk, gather, attack, death, pray, build, etc.)
static func consolidate_unit_animations(base_node: Node3D, bundle_dir: String, slug: String) -> bool:
	var manifest: Dictionary = _load_aom_manifest(bundle_dir)
	var anims: Dictionary = manifest.get("animations", {})
	if anims.is_empty():
		return false

	var anim_player: AnimationPlayer = _find_animation_player(base_node)
	if anim_player == null:
		# Cria um AnimationPlayer se nao houver
		anim_player = AnimationPlayer.new()
		anim_player.name = "AnimationPlayer"
		base_node.add_child(anim_player)

	var anim_lib: AnimationLibrary = null
	if anim_player.has_animation_library(""):
		anim_lib = anim_player.get_animation_library("")
	else:
		anim_lib = AnimationLibrary.new()
		anim_player.add_animation_library("", anim_lib)

	var added_any: bool = false
	for action_name in anims.keys():
		var glb_rel: String = String(anims[action_name])
		var glb_path: String = "%s/%s" % [bundle_dir, glb_rel]
		if not FileAccess.file_exists(glb_path):
			continue

		var glb_instance: Node3D = _try_instantiate_glb(glb_path)
		if glb_instance == null:
			continue

		var source_player: AnimationPlayer = _find_animation_player(glb_instance)
		if source_player == null:
			glb_instance.queue_free()
			continue

		# Copia cada animacao do GLB separado para o AnimationPlayer do modelo base
		for anim_name in source_player.get_animation_list():
			var anim_res: Animation = source_player.get_animation(anim_name)
			if anim_res == null:
				continue
			# Renomeia para o nome da acao (ex: "gather_bush" -> "gather_bush")
			var new_anim: Animation = anim_res.duplicate()
			# Remove tracks de blend_shape que nao existem no modelo base para evitar erros no AnimationMixer
			for t_idx in range(new_anim.get_track_count() - 1, -1, -1):
				if new_anim.track_get_type(t_idx) == Animation.TYPE_BLEND_SHAPE:
					var t_path: NodePath = new_anim.track_get_path(t_idx)
					var bs_name: StringName = t_path.get_subname(0) if t_path.get_subname_count() > 0 else &""
					var target_node: Node = base_node.get_node_or_null(NodePath(t_path.get_concatenated_names()))
					if not (target_node is MeshInstance3D) or (target_node as MeshInstance3D).find_blend_shape_by_name(bs_name) == -1:
						new_anim.remove_track(t_idx)
			new_anim.resource_name = action_name
			new_anim.loop_mode = Animation.LOOP_LINEAR
			if anim_lib.has_animation(action_name):
				anim_lib.remove_animation(action_name)
			anim_lib.add_animation(action_name, new_anim)
			added_any = true

		glb_instance.queue_free()

	return added_any


static var _external_tex_cache: Dictionary = {}

static func _load_cached_tex(path: String) -> ImageTexture:
	if not FileAccess.file_exists(path):
		return null
	var tex: ImageTexture = _external_tex_cache.get(path, null) as ImageTexture
	if tex == null:
		var img := Image.load_from_file(path)
		if img == null or img.is_empty():
			return null
		tex = ImageTexture.create_from_image(img)
		_external_tex_cache[path] = tex
	return tex

static func _apply_external_manifest_texture(node: Node, bundle_dir: String, manifest: Dictionary) -> void:
	var textures: Array = manifest.get("textures", [])
	# Modelos multi-superficie (ex: construcoes com walls, roof e attachments) ja trazem
	# suas texturas mapeadas por superficie no .glb; nunca sobrescrever todas com textures[0].
	if textures.is_empty() or textures.size() > 1:
		return
	var tex_name: String = String(textures[0])
	if tex_name == "":
		return
	var tex_path: String = "%s/textures/%s" % [bundle_dir, tex_name]
	var tex: ImageTexture = _load_cached_tex(tex_path)
	if tex == null:
		return
	var base_path: String = tex_path.get_basename()
	var norm_tex: ImageTexture = _load_cached_tex("%s_normal.png" % base_path)
	var em_tex: ImageTexture = _load_cached_tex("%s_emissive.png" % base_path)
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			if mi.mesh != null:
				for i in range(mi.mesh.get_surface_count()):
					var mat: Material = mi.get_surface_override_material(i)
					if mat == null:
						mat = mi.mesh.surface_get_material(i)
					if mat is StandardMaterial3D:
						var std := mat.duplicate() as StandardMaterial3D
						std.albedo_texture = tex
						if norm_tex != null:
							std.normal_enabled = true
							std.normal_scale = 1.15
							std.normal_texture = norm_tex
							std.metallic = 0.88
							std.roughness = 0.30
						if em_tex != null:
							std.emission_enabled = true
							std.emission = Color(0.0, 0.0, 0.0)
							std.emission_operator = BaseMaterial3D.EMISSION_OP_ADD
							std.emission_energy_multiplier = 2.5
							std.emission_texture = em_tex
						mi.set_surface_override_material(i, std)
		for child in cur.get_children():
			stack.append(child)


static func _attach_aom_accessories(root: Node3D, bundle_dir: String, manifest: Dictionary, slug: String = "", action: String = "idle") -> void:
	var raw_accs = manifest.get("accessories", {})
	if not (raw_accs is Dictionary) or raw_accs.is_empty():
		return
	var accs: Dictionary = raw_accs
	var is_villager: bool = ("villager" in slug.to_lower()) or ("citizen" in slug.to_lower()) or ("dwarf" in slug.to_lower())
	var act_low: String = action.to_lower()
	for sock_raw in accs.keys():
		var sock_str: String = String(sock_raw)
		var sock_up: String = sock_str.to_upper()
		var acc_rel: String = String(accs[sock_raw])
		if is_villager and sock_up != "TOPOFHEAD":
			# No AoM original (villager greek_anim.txt):
			# - idle / walk / death: maos vazias (sem arco/lanca/cesta)
			# - attack: faquinha/adaga (attachments_a_knife.glb) na RightHand
			# - gather_bush: cesto na LeftHand (sem machado na RightHand)
			# - gather / build: ferramenta na RightHand (sem arco na LeftHand)
			if act_low in ["idle", "walk", "death", "bored", "gather_food", "pray"]:
				continue
			if act_low == "gather_bush":
				# Cesto na LeftHand, nada na RightHand
				if sock_up != "LEFTHAND":
					continue
				var basket_rel: String = "accessories/attachments_a_basket.glb"
				if FileAccess.file_exists("%s/%s" % [bundle_dir, basket_rel]):
					acc_rel = basket_rel
				else:
					continue
			elif sock_up != "RIGHTHAND":
				continue
			if act_low in ["attack", "gather_hunt"]:
				if FileAccess.file_exists("%s/accessories/tool_knife.glb" % bundle_dir):
					acc_rel = "accessories/tool_knife.glb"
				elif FileAccess.file_exists("%s/accessories/attachments_a_knife.glb" % bundle_dir):
					acc_rel = "accessories/attachments_a_knife.glb"
			elif act_low == "build":
				if FileAccess.file_exists("%s/accessories/tool_hammer.glb" % bundle_dir):
					acc_rel = "accessories/tool_hammer.glb"
			elif act_low == "gather_farm":
				if FileAccess.file_exists("%s/accessories/tool_hoe.glb" % bundle_dir):
					acc_rel = "accessories/tool_hoe.glb"
			elif act_low == "gather_gold":
				if FileAccess.file_exists("%s/accessories/tool_pickaxe_stone.glb" % bundle_dir):
					acc_rel = "accessories/tool_pickaxe_stone.glb"
		var socket_node: Node3D = _find_socket_node(root, sock_str)
		if socket_node == null:
			continue
		var acc_inst: Node3D = null
		if is_villager and sock_up == "RIGHTHAND":
			acc_inst = _build_epic_villager_tool(act_low)
		if acc_inst == null:
			var acc_path: String = "%s/%s" % [bundle_dir, acc_rel]
			acc_inst = _try_instantiate_glb(acc_path)
		if acc_inst != null:
			_force_opaque_materials(acc_inst)
			if sock_up == "TOPOFHEAD" and ("head" in acc_rel.to_lower()):
				acc_inst.rotation_degrees.y = -90.0 if ("centaur" in slug.to_lower()) else 90.0
			if "hoplite" in slug.to_lower():
				if sock_up == "LEFTFOREARM":
					acc_inst.rotation_degrees.y = 165.0
				elif sock_up == "RIGHTHAND":
					acc_inst.scale = Vector3(0.55, 1.0, 0.55)
			socket_node.add_child(acc_inst)


static func _build_epic_villager_tool(act_low: String) -> Node3D:
	var root := Node3D.new()
	root.name = "EpicTool_" + act_low

	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color("#5c3a21")
	wood_mat.roughness = 0.78

	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color("#cbd5e1")
	steel_mat.metallic = 0.90
	steel_mat.roughness = 0.20

	var bronze_mat := StandardMaterial3D.new()
	bronze_mat.albedo_color = Color("#d49b42")
	bronze_mat.metallic = 0.86
	bronze_mat.roughness = 0.26

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color("#f5c542")
	gold_mat.metallic = 0.92
	gold_mat.roughness = 0.18

	if act_low == "gather_gold":
		# Picareta olímpica de aço forjado com anéis de bronze
		var handle := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.024; hm.bottom_radius = 0.028; hm.height = 0.78
		handle.mesh = hm; handle.material_override = wood_mat
		handle.position = Vector3(0.0, 0.30, 0.0)
		root.add_child(handle)

		var collar := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.042; cm.bottom_radius = 0.042; cm.height = 0.09
		collar.mesh = cm; collar.material_override = bronze_mat
		collar.position = Vector3(0.0, 0.65, 0.0)
		root.add_child(collar)

		for side in [-1.0, 1.0]:
			var spike := MeshInstance3D.new()
			var sm := PrismMesh.new()
			sm.size = Vector3(0.055, 0.24, 0.045)
			spike.mesh = sm; spike.material_override = steel_mat
			spike.position = Vector3(0.0, 0.65, side * 0.14)
			spike.rotation_degrees = Vector3(side * 96.0, 0.0, 0.0)
			root.add_child(spike)
		return root

	elif act_low == "build":
		# Malho grego de construção em bronze e ouro
		var handle := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.024; hm.bottom_radius = 0.028; hm.height = 0.56
		handle.mesh = hm; handle.material_override = wood_mat
		handle.position = Vector3(0.0, 0.22, 0.0)
		root.add_child(handle)

		var head := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.11, 0.11, 0.24)
		head.mesh = bm; head.material_override = bronze_mat
		head.position = Vector3(0.0, 0.48, 0.0)
		root.add_child(head)

		var band := MeshInstance3D.new()
		var bnd := BoxMesh.new()
		bnd.size = Vector3(0.125, 0.125, 0.05)
		band.mesh = bnd; band.material_override = gold_mat
		band.position = Vector3(0.0, 0.48, 0.0)
		root.add_child(band)
		return root

	elif act_low == "gather_farm":
		# Enxada de bronze curvada
		var handle := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.022; hm.bottom_radius = 0.025; hm.height = 0.85
		handle.mesh = hm; handle.material_override = wood_mat
		handle.position = Vector3(0.0, 0.34, 0.0)
		root.add_child(handle)

		var blade := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.16, 0.025, 0.18)
		blade.mesh = bm; blade.material_override = bronze_mat
		blade.position = Vector3(0.0, 0.72, 0.09)
		blade.rotation_degrees = Vector3(24.0, 0.0, 0.0)
		root.add_child(blade)
		return root

	elif act_low in ["attack", "gather_hunt"]:
		# Adaga grega (Xiphos curta) com guarda dourada e lâmina de aço
		var grip := MeshInstance3D.new()
		var gm := CylinderMesh.new()
		gm.top_radius = 0.020; gm.bottom_radius = 0.022; gm.height = 0.16
		grip.mesh = gm; grip.material_override = wood_mat
		grip.position = Vector3(0.0, 0.06, 0.0)
		root.add_child(grip)

		var guard := MeshInstance3D.new()
		var gdm := BoxMesh.new()
		gdm.size = Vector3(0.12, 0.026, 0.04)
		guard.mesh = gdm; guard.material_override = gold_mat
		guard.position = Vector3(0.0, 0.14, 0.0)
		root.add_child(guard)

		var blade := MeshInstance3D.new()
		var bld := PrismMesh.new()
		bld.size = Vector3(0.055, 0.34, 0.018)
		blade.mesh = bld; blade.material_override = steel_mat
		blade.position = Vector3(0.0, 0.31, 0.0)
		root.add_child(blade)
		return root

	else:
		# Machado épico de lenhador (aço + detalhes em bronze/ouro)
		var handle := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.024; hm.bottom_radius = 0.028; hm.height = 0.72
		handle.mesh = hm; handle.material_override = wood_mat
		handle.position = Vector3(0.0, 0.28, 0.0)
		root.add_child(handle)

		var collar := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.036; cm.bottom_radius = 0.036; cm.height = 0.08
		collar.mesh = cm; collar.material_override = gold_mat
		collar.position = Vector3(0.0, 0.58, 0.0)
		root.add_child(collar)

		var blade := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.028, 0.16, 0.18)
		blade.mesh = bm; blade.material_override = steel_mat
		blade.position = Vector3(0.0, 0.58, 0.09)
		root.add_child(blade)

		var edge := MeshInstance3D.new()
		var em := PrismMesh.new()
		em.size = Vector3(0.024, 0.17, 0.05)
		edge.mesh = em; edge.material_override = bronze_mat
		edge.position = Vector3(0.0, 0.58, 0.18)
		edge.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		root.add_child(edge)
		return root


static func _build_pickaxe_prop() -> Node3D:
	var root := Node3D.new()
	root.name = "PickaxeProp"
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color("#6b4423")
	wood_mat.roughness = 0.85
	var steel_mat := StandardMaterial3D.new()
	steel_mat.albedo_color = Color("#94a3b8")
	steel_mat.metallic = 0.82
	steel_mat.roughness = 0.28

	var handle := MeshInstance3D.new()
	var h_mesh := CylinderMesh.new()
	h_mesh.top_radius = 0.025
	h_mesh.bottom_radius = 0.028
	h_mesh.height = 0.65
	handle.mesh = h_mesh
	handle.material_override = wood_mat
	handle.position = Vector3(0.0, 0.25, 0.0)
	root.add_child(handle)

	var head := MeshInstance3D.new()
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.36, 0.055, 0.045)
	head.mesh = head_mesh
	head.material_override = steel_mat
	head.position = Vector3(0.0, 0.54, 0.0)
	root.add_child(head)
	return root


static func _find_socket_node(node: Node, socket_name: String) -> Node3D:
	var target_upper: String = socket_name.to_upper()
	var queue: Array[Node] = [node]
	while not queue.is_empty():
		var cur: Node = queue.pop_front()
		if cur is Skeleton3D:
			var skel := cur as Skeleton3D
			for b_idx in range(skel.get_bone_count()):
				if String(skel.get_bone_name(b_idx)).to_upper() == target_upper:
					var att_name: String = "BoneAttach_%s" % target_upper
					var existing := skel.get_node_or_null(att_name)
					if existing is BoneAttachment3D:
						return existing as Node3D
					var att := BoneAttachment3D.new()
					att.name = att_name
					att.bone_name = skel.get_bone_name(b_idx)
					skel.add_child(att)
					return att
		if cur is Node3D:
			var cname: String = String(cur.name).to_upper()
			if cname == target_upper + "_SOCKET" or cname == target_upper:
				return cur as Node3D
		for child in cur.get_children():
			queue.append(child)
	return null


static func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found: AnimationPlayer = _find_animation_player(child)
		if found != null:
			return found
	return null


static func _pick_anim_name_for_action(alist: PackedStringArray, action: String) -> String:
	if alist.size() <= 1:
		return alist[0] if alist.size() == 1 else ""
	var candidates: Array[String] = []
	match action:
		"idle":
			candidates = ["Idle", "idle"]
		"walk", "carry":
			candidates = ["Walk", "walk", "Run", "run"]
		"attack", "ranged_attack":
			candidates = ["Attack", "attack"]
		"death":
			candidates = ["Death_01", "Death", "death"]
		"gather_bush":
			candidates = ["Gather_Berries", "Gather_Tool", "Work"]
		"gather_farm":
			candidates = ["Gather_Farm", "Gather_Tool", "Work"]
		"build":
			candidates = ["Work", "Gather_Tool", "Build"]
		"pray":
			candidates = ["Pray_Temple", "Pray", "pray"]
		_:
			if action.begins_with("gather"):
				candidates = ["Gather_Tool", "Work", "Gather"]
			else:
				candidates = [action]
	for cand in candidates:
		for anim_name in alist:
			if anim_name == cand or anim_name.to_lower() == cand.to_lower():
				return anim_name
	return alist[0]


static func switch_aom_action(visual_holder: Node3D, action: String) -> bool:
	if visual_holder == null or visual_holder.get_child_count() == 0:
		return false
	var current: Node = visual_holder.get_child(0)
	if not current.has_meta("aom_bundle_dir"):
		return false
	var cur_action: String = String(current.get_meta("aom_action", ""))
	if cur_action == action:
		return true
	var cur_ap: AnimationPlayer = _find_animation_player(current)
	if cur_ap != null:
		var cur_alist: PackedStringArray = cur_ap.get_animation_list()
		if cur_alist.size() > 1:
			var chosen_cur: String = _pick_anim_name_for_action(cur_alist, action)
			var cur_ares: Animation = cur_ap.get_animation(chosen_cur)
			if cur_ares != null:
				cur_ares.loop_mode = Animation.LOOP_NONE if action == "death" else Animation.LOOP_LINEAR
			cur_ap.play(chosen_cur)
			current.set_meta("aom_action", action)
			var cur_bundle_dir: String = String(current.get_meta("aom_bundle_dir", ""))
			var cur_slug: String = String(current.get_meta("aom_slug", ""))
			_attach_aom_accessories(current as Node3D, cur_bundle_dir, _load_aom_manifest(cur_bundle_dir), cur_slug, action)
			return true
	var bundle_dir: String = String(current.get_meta("aom_bundle_dir", ""))
	var slug: String = String(current.get_meta("aom_slug", ""))
	var manifest: Dictionary = _load_aom_manifest(bundle_dir)
	var anims: Dictionary = manifest.get("animations", {})
	var base_action: String = action
	if not anims.has(base_action) and action.begins_with("gather_"):
		base_action = "gather"
	elif base_action == "build" and String(anims.get("build", "")) == "animations/idle.glb" and anims.has("gather"):
		base_action = "gather"
	if not anims.has(base_action):
		return false
	var next_visual: Node3D = _instantiate_aom_bundle(bundle_dir, slug, action)
	if next_visual == null:
		return false
	visual_holder.remove_child(current)
	current.queue_free()
	visual_holder.add_child(next_visual)
	# No Godot 4.8, garante play() depois de entrar na SceneTree para animações morph-target nunca travarem no frame 0
	var ap: AnimationPlayer = _find_animation_player(next_visual)
	if ap != null:
		var alist: PackedStringArray = ap.get_animation_list()
		if alist.size() > 0:
			var chosen: String = _pick_anim_name_for_action(alist, action)
			var ares: Animation = ap.get_animation(chosen)
			if ares != null:
				ares.loop_mode = Animation.LOOP_NONE if action == "death" else Animation.LOOP_LINEAR
			ap.play(chosen)
	return true


## Anexa o machado heróico calibrado ao osso da mão direita do aldeão no Godot
static func attach_villager_tools(model_node: Node3D, _tool_kind: String = "axe") -> void:
	var skeleton: Skeleton3D = null
	var queue: Array[Node] = [model_node]
	while not queue.is_empty():
		var cur: Node = queue.pop_front()
		if cur is Skeleton3D:
			skeleton = cur
			break
		for child in cur.get_children():
			queue.append(child)

	if skeleton == null:
		return

	var bone_idx: int = -1
	for i in range(skeleton.get_bone_count()):
		var bname: String = skeleton.get_bone_name(i).to_lower()
		if "righthand" in bname and not "end" in bname:
			bone_idx = i
			break

	if bone_idx == -1:
		return

	var socket := BoneAttachment3D.new()
	socket.name = "RightHand_Socket"
	skeleton.add_child(socket)
	socket.bone_name = skeleton.get_bone_name(bone_idx)
	socket.bone_idx = bone_idx

	var axe_root := Node3D.new()
	axe_root.name = "Tool_Axe"
	axe_root.position = Vector3(0.016, 0.088, 0.035)
	axe_root.scale = Vector3.ONE * 1.50

	var wood_mat := _make_mat(Color("#78350f"), 0.75, 0.0)
	var leather_mat := _make_mat(Color("#3e2723"), 0.7, 0.0)
	var bronze_mat := _make_mat(Color("#d4af37"), 0.3, 0.85)
	var iron_mat := _make_mat(Color("#475569"), 0.35, 0.85)
	var steel_mat := _make_mat(Color("#e2e8f0"), 0.2, 0.9)

	# Cabo de freixo robusto
	_add_cylinder(axe_root, 0.018, 0.022, 0.74, Vector3(0.0, 0.23, 0.0), wood_mat)
	# Empunhadura de couro
	_add_cylinder(axe_root, 0.023, 0.023, 0.16, Vector3(0.0, 0.04, 0.0), leather_mat)
	# Pomo de bronze protetor na extremidade inferior
	_add_sphere(axe_root, 0.026, Vector3(0.0, -0.14, 0.0), bronze_mat)
	# Colar de reforço de bronze
	_add_cylinder(axe_root, 0.025, 0.023, 0.05, Vector3(0.0, 0.56, 0.0), bronze_mat)

	# Cabeça do machado no topo (y = 0.60)
	_add_box(axe_root, Vector3(0.052, 0.07, 0.058), Vector3(0.0, 0.60, 0.0), iron_mat)
	# Martelo / Contra-peso traseiro
	_add_box(axe_root, Vector3(0.055, 0.05, 0.048), Vector3(-0.045, 0.60, 0.0), iron_mat)
	# Lâmina de corte em meia-lua imponente
	_add_box(axe_root, Vector3(0.18, 0.20, 0.018), Vector3(0.09, 0.60, 0.0), steel_mat)

	socket.add_child(axe_root)


## Cria visual de um deus da Era T5, buscando GLB na pasta da civilização.
## god_kind deve ser uma chave de DIVINE_PROFILES (ex: "zeus_major", "athena_minor").
static func create_divine_unit_visual(
	god_kind: String,
	faction: String = "player"
) -> Node3D:
	var profile: Dictionary = get_divine_profile(god_kind)
	var pantheon_id: String = String(profile.get("pantheon", "greek"))
	var p: Dictionary = PantheonCatalog.get_pantheon(pantheon_id)
	var deity_slug: String = String(p.get("deity_slug", "zeus"))

	# Extrair o nome base do deus sem o sufixo _major / _minor
	var god_base: String = god_kind
	if god_base.ends_with("_major"):
		god_base = god_base.left(-6)
	elif god_base.ends_with("_minor"):
		god_base = god_base.left(-6)
	if god_base != "":
		deity_slug = god_base

	# Prioridade 1: Pacote modular oficial AoM Titans (avatar_<god>)
	var norm_god: String = god_base
	if norm_god == "oranos":
		norm_god = "ouranos"
	var avatar_bundle: String = "res://models/civilizations/%s/avatar_%s" % [pantheon_id, norm_god]
	if FileAccess.file_exists("%s/manifest.json" % avatar_bundle):
		var b_inst: Node3D = _instantiate_aom_bundle(avatar_bundle, "avatar_%s" % norm_god, "idle")
		if b_inst != null:
			_force_opaque_materials(b_inst)
			var scale: float = profile.get("scale", 2.2)
			b_inst.scale = Vector3.ONE * scale
			var aura_col: Color = profile.get("aura_color", Color("#fbbf24"))
			_attach_hero_aura(b_inst, aura_col.lerp(Color.WHITE, 0.5))
			return b_inst

	var candidates: Array[String] = [
		"res://models/civilizations/%s/%s_major/deuses/%s.glb" % [pantheon_id, deity_slug, god_base],
		"res://models/civilizations/%s/%s_major/deuses/%s.glb" % [pantheon_id, deity_slug, god_kind],
		"res://models/civilizations/%s/%s/deuses/%s.glb" % [pantheon_id, deity_slug, god_base],
		"res://models/civilizations/%s/%s/deuses/%s.glb" % [pantheon_id, deity_slug, god_kind],
		"res://models/civilizations/%s/%s_major/unidade_mitica/%s.glb" % [pantheon_id, deity_slug, god_base],
		"res://models/civilizations/%s/%s/unidade_mitica/%s.glb" % [pantheon_id, deity_slug, god_base],
		"res://models/civilizations/%s/%s_major/deuses/deus.glb" % [pantheon_id, deity_slug],
		"res://models/civilizations/%s/%s/deuses/deus.glb" % [pantheon_id, deity_slug],
	]
	for path in candidates:
		var loaded: Node3D = _try_instantiate_model(path)
		if loaded != null:
			# Força materiais opacos nos modelos importados (GLB/FBX) para evitar
			# bonecos transparentes quando a fonte traz alpha/transparência nos materiais
			_force_opaque_materials(loaded)
			# Aplica escala divina
			var scale: float = profile.get("scale", 2.0)
			loaded.scale = Vector3.ONE * scale
			# Aura divina
			var aura_col: Color = profile.get("aura_color", Color("#fbbf24"))
			_attach_hero_aura(loaded, aura_col.lerp(Color.WHITE, 0.5))
			return loaded
	return _build_procedural_divine_unit(p, god_kind, faction)


static func _set_owner_recursive(node: Node, owner_node: Node) -> void:
	for child in node.get_children():
		child.owner = owner_node
		_set_owner_recursive(child, owner_node)


static func _try_instantiate_glb(res_path: String) -> Node3D:
	if _scene_cache.has(res_path):
		var cached: PackedScene = _scene_cache[res_path]
		var c_inst: Node = cached.instantiate()
		if c_inst is Node3D:
			return c_inst
		if c_inst != null:
			c_inst.queue_free()
		return null

	# 1. Carregamento runtime nativo via GLTFDocument (dispensa .import e evita crash OOM no Godot Android)
	if res_path.ends_with(".glb") and FileAccess.file_exists(res_path):
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(res_path)
		if bytes.size() < 512:
			return null
		var gltf := GLTFDocument.new()
		var state := GLTFState.new()
		var err: Error = gltf.append_from_buffer(bytes, "", state)
		if err == OK:
			var root_node: Node = gltf.generate_scene(state)
			if root_node is Node3D:
				var packed_rt := PackedScene.new()
				_set_owner_recursive(root_node, root_node)
				if packed_rt.pack(root_node) == OK:
					_scene_cache[res_path] = packed_rt
				return root_node as Node3D
			if root_node != null:
				root_node.queue_free()

	# 2. Fallback para ResourceLoader (.tscn / .fbx / .glb importados fora de civilizations/)
	if not ResourceLoader.exists(res_path):
		return null
	var loaded: Resource = load(res_path)
	if loaded is PackedScene:
		var packed: PackedScene = loaded
		_scene_cache[res_path] = packed
		var inst: Node = packed.instantiate()
		if inst is Node3D:
			return inst
		if inst != null:
			inst.queue_free()
	return null


static func _try_instantiate_model(res_path: String) -> Node3D:
	# Tenta o caminho exato (pode ser .glb ou .fbx)
	var result: Node3D = _try_instantiate_glb(res_path)
	if result != null:
		return result
	# Se o caminho termina em .glb e nao existe, tenta substituir por .fbx (Fase 2 - Synty FBX)
	if res_path.ends_with(".glb") and not ResourceLoader.exists(res_path):
		var fbx_path: String = res_path.get_basename() + ".fbx"
		return _try_instantiate_glb(fbx_path)
	return null


const AOM_RESOURCE_BUNDLES: Dictionary = {
	"gold": [
		"res://models/civilizations/norse/gold_mine_dwarven/gold_mine_dwarven_base.glb",
		"res://models/civilizations/norse/mine/mine_base.glb",
	],
	"food": [
		"res://models/civilizations/egyptian/cidade/temple/accessories/world_a_bush_short_f.glb",
	],
	"wood_mediterranean": [
		"res://models/civilizations/greek/oak_tree/oak_tree_base.glb",
		"res://models/civilizations/greek/aspen_tree/aspen_tree_base.glb",
	],
	"wood_nile_desert": [
		"res://models/civilizations/egyptian/palm/palm_base.glb",
		"res://models/civilizations/egyptian/savannah_tree/savannah_tree_base.glb",
	],
	"wood_nordic_tundra": [
		"res://models/civilizations/norse/pine_snow/pine_snow_base.glb",
		"res://models/civilizations/norse/pine/pine_base.glb",
	],
	"wood_erebus_volcanic": [
		"res://models/civilizations/norse/pine_dead/pine_dead_base.glb",
		"res://models/civilizations/greek/oak_autumn/oak_autumn_base.glb",
	],
}


const MapEcology = preload("res://scripts/world/olympus_map_ecology.gd")

const TREE_STYLE_BUNDLES: Dictionary = {
	"oak": ["res://models/civilizations/greek/oak_tree/oak_tree_base.glb", "res://models/civilizations/greek/aspen_tree/aspen_tree_base.glb"],
	"palm": ["res://models/civilizations/egyptian/palm/palm_base.glb"],
	"savannah": ["res://models/civilizations/egyptian/savannah_tree/savannah_tree_base.glb"],
	"pine": ["res://models/civilizations/norse/pine/pine_base.glb"],
	"pine_snow": ["res://models/civilizations/norse/pine_snow/pine_snow_base.glb", "res://models/civilizations/norse/pine/pine_base.glb"],
	"dead": ["res://models/civilizations/norse/pine_dead/pine_dead_base.glb", "res://models/civilizations/greek/oak_autumn/oak_autumn_base.glb"],
}


## Fauna oficial AoM extraída de /sdcard/aom/models/models.bar
static func create_fauna_placeholder(species_id: String) -> Node3D:
	var glb_path := "res://models/fauna/%s/%s_base.glb" % [species_id, species_id]
	if ResourceLoader.exists(glb_path):
		var inst: Node3D = _try_instantiate_glb(glb_path)
		if inst != null:
			if species_id == "berry":
				_apply_alpha_scissor_foliage(inst)
			else:
				_force_opaque_materials(inst)
			if species_id not in ["fish", "whale"]:
				_align_model_to_ground(inst)
				# Modelos originais AoM (.brg) tem a frente em +Z.
				# No Godot a frente canonica e -Z (para look_at). Rotacionamos em 180 deg Y:
				inst.rotate_y(PI)
			else:
				inst.position.y = -0.15
				inst.rotate_y(PI)
			# Reproduz a animacao original do GLB AoM (morph/vertex animation)
			var anim_p: AnimationPlayer = inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
			if anim_p != null:
				var anims: PackedStringArray = anim_p.get_animation_list()
				if anims.size() > 0:
					var anim_name: String = anims[0]
					var anim_res: Animation = anim_p.get_animation(anim_name)
					if anim_res != null:
						anim_res.loop_mode = Animation.LOOP_LINEAR
					anim_p.play(anim_name)
			return inst

	# Fallback com silhueta dimensional caso a espécie ainda não tenha modelo
	var sp: Dictionary = MapEcology.SPECIES.get(species_id, MapEcology.SPECIES["deer"])
	var col := Color(String(sp.get("color", "#a16c3a")))
	var sc: float = float(sp.get("scale", 1.0))
	var root := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.9
	if species_id == "berry":
		var leaf_mat := StandardMaterial3D.new()
		leaf_mat.albedo_color = Color("#2d5a27")
		leaf_mat.roughness = 0.88
		var berry_mat := StandardMaterial3D.new()
		berry_mat.albedo_color = Color("#dc2626")
		berry_mat.roughness = 0.35
		for off in [Vector3(0.0, 0.35, 0.0), Vector3(0.28, 0.25, 0.18), Vector3(-0.26, 0.25, -0.15), Vector3(0.12, 0.28, -0.28)]:
			var bush := MeshInstance3D.new()
			var sph := SphereMesh.new()
			sph.radius = 0.38 * sc
			sph.height = 0.62 * sc
			bush.mesh = sph
			bush.material_override = leaf_mat
			bush.position = off * sc
			root.add_child(bush)
		for b_off in [Vector3(0.18, 0.56, 0.14), Vector3(-0.18, 0.50, 0.10), Vector3(0.05, 0.58, -0.18), Vector3(-0.10, 0.44, -0.22), Vector3(0.28, 0.40, -0.05)]:
			var b := MeshInstance3D.new()
			var bsph := SphereMesh.new()
			bsph.radius = 0.09 * sc
			bsph.height = 0.18 * sc
			b.mesh = bsph
			b.material_override = berry_mat
			b.position = b_off * sc
			root.add_child(b)
		return root
	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.32 * sc
	cap.height = 1.1 * sc
	body.mesh = cap
	body.material_override = mat
	# Orientado ao longo do eixo Z (frente do animal em -Z para coincidir com Godot)
	body.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	body.position = Vector3(0.0, 0.62 * sc, 0.0)
	root.add_child(body)
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.2 * sc
	hs.height = 0.4 * sc
	head.mesh = hs
	head.material_override = mat
	head.position = Vector3(0.0, 0.8 * sc, -0.62 * sc)
	root.add_child(head)
	for lx in [-0.15, 0.15]:
		for lz in [-0.3, 0.3]:
			var leg := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.06 * sc
			cyl.bottom_radius = 0.05 * sc
			cyl.height = 0.5 * sc
			leg.mesh = cyl
			leg.material_override = mat
			leg.position = Vector3(float(lx) * sc, 0.25 * sc, float(lz) * sc)
			root.add_child(leg)
	if species_id in ["fish", "whale"]:
		root.position.y = 0.0
	return root


static func _apply_alpha_scissor_foliage(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_active_material(s)
				if mat is StandardMaterial3D:
					var sm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					sm.alpha_scissor_threshold = 0.45
					sm.cull_mode = BaseMaterial3D.CULL_DISABLED
					mi.set_surface_override_material(s, sm)
	for child in node.get_children():
		_apply_alpha_scissor_foliage(child)


static func _create_organic_tree_visual(style: String) -> Node3D:
	var root := Node3D.new()
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color("#5c3a21")
	trunk_mat.roughness = 0.92

	var tex_path := "res://assets/textures/terrain/world g oak sprite map.png"
	if style in ["pine", "pine_snow"]:
		tex_path = "res://assets/textures/terrain/world t tundra tree.png" if style == "pine_snow" else "res://assets/textures/terrain/world n tree all map.png"
	elif style == "palm":
		tex_path = "res://assets/textures/terrain/world e palm sprite map.png"

	var trunk := MeshInstance3D.new()
	var tmesh := CylinderMesh.new()
	tmesh.top_radius = 0.14; tmesh.bottom_radius = 0.24
	tmesh.height = 3.0 if style == "palm" else 2.0
	trunk.mesh = tmesh; trunk.material_override = trunk_mat
	trunk.position = Vector3(0.0, tmesh.height * 0.5, 0.0)
	root.add_child(trunk)

	var leaf_mat := StandardMaterial3D.new()
	if ResourceLoader.exists(tex_path):
		leaf_mat.albedo_texture = load(tex_path) as Texture2D
	else:
		leaf_mat.albedo_color = Color("#3d6b2c")
	leaf_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	leaf_mat.alpha_scissor_threshold = 0.40
	leaf_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	leaf_mat.roughness = 0.85
	var cols := 4
	var rows := 3
	var pick_col := randi() % cols
	var pick_row := randi() % rows
	leaf_mat.uv1_scale = Vector3(1.0 / float(cols), 1.0 / float(rows), 1.0)
	leaf_mat.uv1_offset = Vector3(float(pick_col) / float(cols), float(pick_row) / float(rows), 0.0)

	var card_y := 3.1 if style == "palm" else 2.35
	var card_size := Vector2(3.0, 3.0) if style in ["pine", "pine_snow"] else Vector2(2.8, 2.6)
	for i in range(3):
		var card := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = card_size
		card.mesh = qm
		card.material_override = leaf_mat
		card.position = Vector3(0.0, card_y, 0.0)
		card.rotation.y = float(i) * (PI / 3.0)
		root.add_child(card)
	return root


static func create_resource_visual(resource_kind: String, variant: String = "") -> Node3D:
	if resource_kind == "food" and not variant.is_empty():
		return create_fauna_placeholder(variant)
	if resource_kind == "wood" and TREE_STYLE_BUNDLES.has(variant):
		var style_paths: Array = TREE_STYLE_BUNDLES[variant].duplicate()
		style_paths.shuffle()
		for tpath in style_paths:
			var tree: Node3D = _try_instantiate_glb(String(tpath))
			if tree != null:
				_apply_alpha_scissor_foliage(tree)
				_align_model_to_ground(tree)
				tree.rotation.y = randf_range(0.0, TAU)
				return tree
	var key: String = resource_kind
	if resource_kind == "wood":
		var biome_key: String = "wood_%s" % GameState.active_biome
		key = biome_key if AOM_RESOURCE_BUNDLES.has(biome_key) else "wood_mediterranean"
	var candidates: Array = AOM_RESOURCE_BUNDLES.get(key, []).duplicate()
	if resource_kind == "wood":
		candidates.shuffle()
	for path in candidates:
		var loaded: Node3D = _try_instantiate_glb(String(path))
		if loaded != null:
			if resource_kind == "wood":
				_apply_alpha_scissor_foliage(loaded)
			else:
				_force_opaque_materials(loaded)
			_align_model_to_ground(loaded)
			_log_model_diag("RESOURCE:" + resource_kind, String(path), loaded)
			return loaded
	push_error("ModelLibrary: modelo AoM nao encontrado para recurso '%s'." % resource_kind)
	return Node3D.new()


static func create_stump_visual() -> Node3D:
	var path: String = "res://models/civilizations/greek/oak_stump/oak_stump_base.glb"
	if GameState.active_biome == "nile_desert":
		path = "res://models/civilizations/egyptian/palm_stump/palm_stump_base.glb"
	elif GameState.active_biome in ["nordic_tundra", "erebus_volcanic"]:
		path = "res://models/civilizations/norse/pine_stump/pine_stump_base.glb"
	var loaded: Node3D = _try_instantiate_glb(path)
	if loaded != null:
		_force_opaque_materials(loaded)
		_align_model_to_ground(loaded)
		return loaded
	return Node3D.new()


static var UNIT_PROFILES = {
	"villager": {
		"scale": 0.95,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": true,
		"weapon_type": "tool",
	},
	"infantry": {
		"scale": 1.0,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": true,
		"weapon_type": "spear",
	},
	"archer": {
		"scale": 1.0,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": true,
		"weapon_type": "bow",
	},
	"cavalry": {
		"scale": 1.1,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": true,
		"weapon_type": "lance",
	},
	"hero": {
		"scale": 1.15,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": true,
		"weapon_type": "sword",
		"aura_color": Color("#38bdf8"),
	},
	"myth": {
		"scale": 1.3,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": true,
		"weapon_type": "claws",
		"aura_color": Color("#38bdf8"),
	},
	"siege": {
		"scale": 1.4,
		"skin_color": Color("#e6bc98"),
		"armor_color": Color("#94a3b8"),
		"wood_color": Color("#6b4423"),
		"has_weapon": false,
		"weapon_type": "none",
	},
}

static func _unit_profile(p: Dictionary, kind: String) -> Dictionary:
	var base: Dictionary = UNIT_PROFILES.get(kind, UNIT_PROFILES["villager"])
	# Cores do panteão têm prioridade sobre cores padrão
	var profile: Dictionary = base.duplicate(true)
	profile["tunic_color"] = p.get("primary_color", Color("#2563eb"))
	profile["accent_color"] = p.get("accent_color", Color("#d4af37"))
	profile["stone_color"] = p.get("stone_color", Color("#e5dfd3"))
	profile["roof_color"] = p.get("roof_color", Color("#b45334"))
	return profile


# Perfis de deuses para a Era T5 (Era dos Deuses / Era Divina)
# Cada deus é uma unidade épica invocável com poder divino ativo e passiva.
static var DIVINE_PROFILES = {
	# --- Deuses Maiores (Tier major) ---
	"zeus_major": {
		"tier": "major",
		"pantheon": "greek",
		"scale": 2.5,
		"pop_cost": 10,
		"base_hp": 8000,
		"base_attack": 200.0,
		"armor_h": 0.70,
		"armor_p": 0.70,
		"armor_c": 0.90,
		"range": 6.0,
		"speed": 4.5,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#fbbf24"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 360.0,
		"power_name": "Raio Divino",
		"power_type": "damage_area",
		"power_damage": 500.0,
		"power_radius": 8.0,
	},
	"poseidon_major": {
		"tier": "major",
		"pantheon": "greek",
		"scale": 2.4,
		"pop_cost": 10,
		"base_hp": 7500,
		"base_attack": 180.0,
		"armor_h": 0.65,
		"armor_p": 0.65,
		"armor_c": 0.85,
		"range": 5.0,
		"speed": 4.0,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#3b82f6"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Maremoto",
		"power_type": "damage_area",
		"power_damage": 300.0,
		"power_radius": 10.0,
	},
	"hades_major": {
		"tier": "major",
		"pantheon": "greek",
		"scale": 2.3,
		"pop_cost": 10,
		"base_hp": 7000,
		"base_attack": 160.0,
		"armor_h": 0.60,
		"armor_p": 0.60,
		"armor_c": 0.80,
		"range": 4.0,
		"speed": 3.8,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#6b7280"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 420.0,
		"power_name": "Exército dos Mortos",
		"power_type": "summon",
		"power_radius": 6.0,
	},
	"ra_major": {
		"tier": "major",
		"pantheon": "egyptian",
		"scale": 2.4,
		"pop_cost": 10,
		"base_hp": 7800,
		"base_attack": 190.0,
		"armor_h": 0.68,
		"armor_p": 0.68,
		"armor_c": 0.88,
		"range": 6.0,
		"speed": 4.2,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#f59e0b"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Raio Solar",
		"power_type": "damage_area",
		"power_damage": 400.0,
		"power_radius": 8.0,
	},
	"isis_major": {
		"tier": "major",
		"pantheon": "egyptian",
		"scale": 2.3,
		"pop_cost": 10,
		"base_hp": 7200,
		"base_attack": 150.0,
		"armor_h": 0.62,
		"armor_p": 0.62,
		"armor_c": 0.82,
		"range": 5.0,
		"speed": 4.0,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#a855f7"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 360.0,
		"power_name": "Restauração Divina",
		"power_type": "heal_area",
		"power_radius": 10.0,
	},
	"set_major": {
		"tier": "major",
		"pantheon": "egyptian",
		"scale": 2.35,
		"pop_cost": 10,
		"base_hp": 7600,
		"base_attack": 175.0,
		"armor_h": 0.66,
		"armor_p": 0.66,
		"armor_c": 0.86,
		"range": 5.5,
		"speed": 4.3,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#ef4444"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Invoca Animais",
		"power_type": "summon",
		"power_radius": 6.0,
	},
	"thor_major": {
		"tier": "major",
		"pantheon": "norse",
		"scale": 2.5,
		"pop_cost": 10,
		"base_hp": 8200,
		"base_attack": 210.0,
		"armor_h": 0.72,
		"armor_p": 0.72,
		"armor_c": 0.92,
		"range": 5.0,
		"speed": 4.0,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#f59e0b"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Trovão de Mjolnir",
		"power_type": "chain_lightning",
		"power_damage": 350.0,
		"power_radius": 6.0,
	},
	"odin_major": {
		"tier": "major",
		"pantheon": "norse",
		"scale": 2.4,
		"pop_cost": 10,
		"base_hp": 7900,
		"base_attack": 195.0,
		"armor_h": 0.70,
		"armor_p": 0.70,
		"armor_c": 0.90,
		"range": 6.0,
		"speed": 3.5,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#1e293b"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 420.0,
		"power_name": "Olho de Odin",
		"power_type": "reveal_all",
		"power_radius": 0.0,
	},
	"loki_major": {
		"tier": "major",
		"pantheon": "norse",
		"scale": 2.2,
		"pop_cost": 10,
		"base_hp": 7400,
		"base_attack": 170.0,
		"armor_h": 0.64,
		"armor_p": 0.64,
		"armor_c": 0.84,
		"range": 4.5,
		"speed": 4.2,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#7c3aed"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 360.0,
		"power_name": "Engano de Loki",
		"power_type": "polymorph_area",
		"power_radius": 7.0,
	},
	"freyr_major": {
		"tier": "major",
		"pantheon": "norse",
		"scale": 2.3,
		"pop_cost": 10,
		"base_hp": 7700,
		"base_attack": 185.0,
		"armor_h": 0.68,
		"armor_p": 0.68,
		"armor_c": 0.88,
		"range": 5.0,
		"speed": 4.1,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#22c55e"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Chuva de Fertilidade",
		"power_type": "resource_boost",
		"power_radius": 12.0,
	},
	"kronos_major": {
		"tier": "major",
		"pantheon": "atlantean",
		"scale": 2.6,
		"pop_cost": 10,
		"base_hp": 8500,
		"base_attack": 190.0,
		"armor_h": 0.75,
		"armor_p": 0.75,
		"armor_c": 0.95,
		"range": 5.0,
		"speed": 3.8,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#6366f1"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 480.0,
		"power_name": "Reversão do Tempo",
		"power_type": "time_rewind",
		"power_radius": 8.0,
	},
	"oranos_major": {
		"tier": "major",
		"pantheon": "atlantean",
		"scale": 2.4,
		"pop_cost": 10,
		"base_hp": 8000,
		"base_attack": 175.0,
		"armor_h": 0.70,
		"armor_p": 0.70,
		"armor_c": 0.90,
		"range": 7.0,
		"speed": 4.5,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#06b6d4"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Tempestade Celestial",
		"power_type": "damage_area",
		"power_damage": 250.0,
		"power_radius": 9.0,
	},
	"gaia_major": {
		"tier": "major",
		"pantheon": "atlantean",
		"scale": 2.7,
		"pop_cost": 10,
		"base_hp": 8800,
		"base_attack": 160.0,
		"armor_h": 0.78,
		"armor_p": 0.78,
		"armor_c": 0.98,
		"range": 4.0,
		"speed": 3.6,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#10b981"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 360.0,
		"power_name": "Despertar da Terra",
		"power_type": "terrain_control",
		"power_radius": 10.0,
	},
	"fuxi_major": {
		"tier": "major",
		"pantheon": "chinese",
		"scale": 2.35,
		"pop_cost": 10,
		"base_hp": 8100,
		"base_attack": 185.0,
		"armor_h": 0.70,
		"armor_p": 0.70,
		"armor_c": 0.90,
		"range": 5.5,
		"speed": 4.0,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#8b5cf6"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Criação do Mundo",
		"power_type": "summon_mythic",
		"power_radius": 0.0,
	},
	"nuwa_major": {
		"tier": "major",
		"pantheon": "chinese",
		"scale": 2.45,
		"pop_cost": 10,
		"base_hp": 8300,
		"base_attack": 170.0,
		"armor_h": 0.72,
		"armor_p": 0.72,
		"armor_c": 0.92,
		"range": 5.0,
		"speed": 3.9,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#ec4899"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 420.0,
		"power_name": "Reparação dos Céus",
		"power_type": "shield_area",
		"power_radius": 10.0,
	},
	"shennong_major": {
		"tier": "major",
		"pantheon": "chinese",
		"scale": 2.3,
		"pop_cost": 10,
		"base_hp": 7900,
		"base_attack": 160.0,
		"armor_h": 0.68,
		"armor_p": 0.68,
		"armor_c": 0.88,
		"range": 4.5,
		"speed": 3.7,
		"favor_cost": 250,
		"resource_cost": {"food": 1000, "wood": 1000, "gold": 1000},
		"train_time": 25.0,
		"aura_color": Color("#16a34a"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 300.0,
		"power_name": "Agricultura Divina",
		"power_type": "resource_boost",
		"power_radius": 12.0,
	},

	# --- Deuses Menores (Tier minor) ---
	"athena_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.8,
		"pop_cost": 6,
		"base_hp": 3500,
		"base_attack": 90.0,
		"armor_h": 0.55,
		"armor_p": 0.55,
		"armor_c": 0.80,
		"range": 4.0,
		"speed": 4.2,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#a855f7"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Escudo de Ágide",
		"power_type": "buff_armor",
		"power_radius": 10.0,
	},
	"hermes_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2800,
		"base_attack": 70.0,
		"armor_h": 0.45,
		"armor_p": 0.45,
		"armor_c": 0.70,
		"range": 3.0,
		"speed": 5.5,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#6366f1"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Mensageiro Veloz",
		"power_type": "buff_speed",
		"power_radius": 12.0,
	},
	"apollo_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.7,
		"pop_cost": 6,
		"base_hp": 3200,
		"base_attack": 85.0,
		"armor_h": 0.50,
		"armor_p": 0.50,
		"armor_c": 0.75,
		"range": 5.0,
		"speed": 4.3,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#fbbf24"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Luz Solar",
		"power_type": "reveal_area",
		"power_radius": 15.0,
	},
	"dionysus_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3000,
		"base_attack": 80.0,
		"armor_h": 0.48,
		"armor_p": 0.48,
		"armor_c": 0.72,
		"range": 3.5,
		"speed": 4.4,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#be185d"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Frenesia de Baco",
		"power_type": "buff_attack",
		"power_radius": 10.0,
	},
	"hephaestus_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.75,
		"pop_cost": 6,
		"base_hp": 3800,
		"base_attack": 95.0,
		"armor_h": 0.60,
		"armor_p": 0.60,
		"armor_c": 0.85,
		"range": 4.0,
		"speed": 3.9,
		"favor_cost": 160,
		"resource_cost": {"food": 650, "wood": 650, "gold": 650},
		"train_time": 15.0,
		"aura_color": Color("#92400e"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 200.0,
		"power_name": "Forja Divina",
		"power_type": "buff_buildings",
		"power_radius": 10.0,
	},
	"hera_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.7,
		"pop_cost": 6,
		"base_hp": 3400,
		"base_attack": 88.0,
		"armor_h": 0.52,
		"armor_p": 0.52,
		"armor_c": 0.78,
		"range": 3.5,
		"speed": 4.1,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#db2777"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Proteção Real",
		"power_type": "immunity",
		"power_radius": 10.0,
	},
	"ares_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.8,
		"pop_cost": 6,
		"base_hp": 4000,
		"base_attack": 100.0,
		"armor_h": 0.58,
		"armor_p": 0.58,
		"armor_c": 0.82,
		"range": 3.0,
		"speed": 4.6,
		"favor_cost": 160,
		"resource_cost": {"food": 650, "wood": 650, "gold": 650},
		"train_time": 15.0,
		"aura_color": Color("#dc2626"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 200.0,
		"power_name": "Ira de Ares",
		"power_type": "berserk_area",
		"power_radius": 8.0,
	},
	"aphrodite_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.5,
		"pop_cost": 5,
		"base_hp": 2600,
		"base_attack": 60.0,
		"armor_h": 0.40,
		"armor_p": 0.40,
		"armor_c": 0.65,
		"range": 2.5,
		"speed": 4.8,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#f472b6"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 140.0,
		"power_name": "Encanto Divino",
		"power_type": "confuse_area",
		"power_radius": 7.0,
	},
	"artemis_minor": {
		"tier": "minor",
		"pantheon": "greek",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2900,
		"base_attack": 82.0,
		"armor_h": 0.47,
		"armor_p": 0.47,
		"armor_c": 0.71,
		"range": 5.5,
		"speed": 4.5,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#10b981"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Caçada Eterna",
		"power_type": "buff_ranged",
		"power_radius": 12.0,
	},

	# Egípcios menores
	"bast_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2800,
		"base_attack": 75.0,
		"armor_h": 0.48,
		"armor_p": 0.48,
		"armor_c": 0.72,
		"range": 3.0,
		"speed": 4.6,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#d97706"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Gatos Sagrados",
		"power_type": "summon",
		"power_radius": 0.0,
	},
	"ptah_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.7,
		"pop_cost": 6,
		"base_hp": 3200,
		"base_attack": 80.0,
		"armor_h": 0.52,
		"armor_p": 0.52,
		"armor_c": 0.78,
		"range": 3.5,
		"speed": 3.8,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#6b7280"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Construtor Divino",
		"power_type": "buff_buildings",
		"power_radius": 12.0,
	},
	"hathor_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3000,
		"base_attack": 70.0,
		"armor_h": 0.46,
		"armor_p": 0.46,
		"armor_c": 0.70,
		"range": 3.0,
		"speed": 4.3,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#f472b6"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Música Divina",
		"power_type": "heal_area",
		"power_radius": 10.0,
	},
	"sekhmet_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.75,
		"pop_cost": 6,
		"base_hp": 3600,
		"base_attack": 95.0,
		"armor_h": 0.58,
		"armor_p": 0.58,
		"armor_c": 0.82,
		"range": 4.0,
		"speed": 4.0,
		"favor_cost": 160,
		"resource_cost": {"food": 650, "wood": 650, "gold": 650},
		"train_time": 15.0,
		"aura_color": Color("#dc2626"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 200.0,
		"power_name": "Ira da Leoa",
		"power_type": "damage_area",
		"power_damage": 300.0,
		"power_radius": 8.0,
	},
	"nephthys_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2700,
		"base_attack": 65.0,
		"armor_h": 0.44,
		"armor_p": 0.44,
		"armor_c": 0.68,
		"range": 3.0,
		"speed": 4.2,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#6366f1"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Lamento dos Mortos",
		"power_type": "heal_area",
		"power_radius": 8.0,
	},
	"osiris_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.7,
		"pop_cost": 6,
		"base_hp": 3400,
		"base_attack": 85.0,
		"armor_h": 0.54,
		"armor_p": 0.54,
		"armor_c": 0.80,
		"range": 3.5,
		"speed": 4.0,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#374151"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 240.0,
		"power_name": "Juízo Final",
		"power_type": "execute",
		"power_radius": 6.0,
	},
	"anubis_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2900,
		"base_attack": 72.0,
		"armor_h": 0.47,
		"armor_p": 0.47,
		"armor_c": 0.71,
		"range": 3.0,
		"speed": 4.4,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#1f2937"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Pragas do Submundo",
		"power_type": "damage_over_time",
		"power_radius": 8.0,
	},
	"thoth_minor": {
		"tier": "minor",
		"pantheon": "egyptian",
		"scale": 1.5,
		"pop_cost": 5,
		"base_hp": 2600,
		"base_attack": 60.0,
		"armor_h": 0.40,
		"armor_p": 0.40,
		"armor_c": 0.65,
		"range": 2.5,
		"speed": 4.0,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#06b6d4"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 140.0,
		"power_name": "Sabedoria Oculta",
		"power_type": "instant_tech",
		"power_radius": 0.0,
	},

	# Nórdicos menores
	"freyja_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3000,
		"base_attack": 80.0,
		"armor_h": 0.48,
		"armor_p": 0.48,
		"armor_c": 0.72,
		"range": 3.0,
		"speed": 4.4,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#ec4899"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Valquírias Celestes",
		"power_type": "summon",
		"power_radius": 0.0,
	},
	"heimdall_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2800,
		"base_attack": 70.0,
		"armor_h": 0.46,
		"armor_p": 0.46,
		"armor_c": 0.70,
		"range": 3.0,
		"speed": 4.2,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#06b6d4"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Olho Sentinela",
		"power_type": "reveal_all",
		"power_radius": 0.0,
	},
	"forseti_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.45,
		"pop_cost": 4,
		"base_hp": 2400,
		"base_attack": 60.0,
		"armor_h": 0.42,
		"armor_p": 0.42,
		"armor_c": 0.66,
		"range": 2.5,
		"speed": 3.8,
		"favor_cost": 100,
		"resource_cost": {"food": 450, "wood": 450, "gold": 450},
		"train_time": 15.0,
		"aura_color": Color("#eab308"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 120.0,
		"power_name": "Julgamento Justo",
		"power_type": "stun_area",
		"power_radius": 6.0,
	},
	"njord_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2900,
		"base_attack": 75.0,
		"armor_h": 0.47,
		"armor_p": 0.47,
		"armor_c": 0.71,
		"range": 3.0,
		"speed": 4.3,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#0891b2"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Vento Favorável",
		"power_type": "buff_ships",
		"power_radius": 0.0,
	},
	"skadi_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3100,
		"base_attack": 85.0,
		"armor_h": 0.49,
		"armor_p": 0.49,
		"armor_c": 0.73,
		"range": 3.5,
		"speed": 4.1,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#3b82f6"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Inverno Eterno",
		"power_type": "slow_area",
		"power_radius": 9.0,
	},
	"baldr_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2700,
		"base_attack": 68.0,
		"armor_h": 0.45,
		"armor_p": 0.45,
		"armor_c": 0.69,
		"range": 3.0,
		"speed": 4.3,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#fbbf24"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Luz de Baldr",
		"power_type": "blind_area",
		"power_radius": 8.0,
	},
	"bragi_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.4,
		"pop_cost": 4,
		"base_hp": 2300,
		"base_attack": 55.0,
		"armor_h": 0.38,
		"armor_p": 0.38,
		"armor_c": 0.62,
		"range": 2.0,
		"speed": 3.6,
		"favor_cost": 100,
		"resource_cost": {"food": 450, "wood": 450, "gold": 450},
		"train_time": 15.0,
		"aura_color": Color("#84cc16"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 120.0,
		"power_name": "Poesia Épica",
		"power_type": "favor_gen",
		"power_radius": 10.0,
	},
	"tyr_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.75,
		"pop_cost": 6,
		"base_hp": 3500,
		"base_attack": 95.0,
		"armor_h": 0.56,
		"armor_p": 0.56,
		"armor_c": 0.80,
		"range": 3.5,
		"speed": 4.0,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#b91c1c"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Mão de Tyr",
		"power_type": "execute_single",
		"power_radius": 0.0,
	},
	"hel_minor": {
		"tier": "minor",
		"pantheon": "norse",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2900,
		"base_attack": 78.0,
		"armor_h": 0.47,
		"armor_p": 0.47,
		"armor_c": 0.71,
		"range": 3.0,
		"speed": 4.2,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#4b5563"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Reino dos Mortos",
		"power_type": "summon_zombies",
		"power_radius": 6.0,
	},

	# Atlantes menores
	"prometheus_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3000,
		"base_attack": 80.0,
		"armor_h": 0.48,
		"armor_p": 0.48,
		"armor_c": 0.72,
		"range": 3.0,
		"speed": 4.4,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#f59e0b"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Fogo de Prometheus",
		"power_type": "damage_over_time",
		"power_radius": 8.0,
	},
	"leto_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.45,
		"pop_cost": 4,
		"base_hp": 2400,
		"base_attack": 60.0,
		"armor_h": 0.40,
		"armor_p": 0.40,
		"armor_c": 0.64,
		"range": 2.5,
		"speed": 3.9,
		"favor_cost": 100,
		"resource_cost": {"food": 450, "wood": 450, "gold": 450},
		"train_time": 15.0,
		"aura_color": Color("#f472b6"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 120.0,
		"power_name": "Maternidade Divina",
		"power_type": "summon_support",
		"power_radius": 0.0,
	},
	"hyperion_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2700,
		"base_attack": 70.0,
		"armor_h": 0.44,
		"armor_p": 0.44,
		"armor_c": 0.68,
		"range": 3.0,
		"speed": 4.2,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#fbbf24"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Luz Titânica",
		"power_type": "damage_area",
		"power_damage": 200.0,
		"power_radius": 10.0,
	},
	"helios_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.5,
		"pop_cost": 5,
		"base_hp": 2600,
		"base_attack": 65.0,
		"armor_h": 0.42,
		"armor_p": 0.42,
		"armor_c": 0.66,
		"range": 2.5,
		"speed": 4.0,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#f59e0b"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 140.0,
		"power_name": "Carro do Sol",
		"power_type": "damage_line",
		"power_damage": 300.0,
		"power_radius": 0.0,
	},
	"atlas_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.85,
		"pop_cost": 6,
		"base_hp": 3800,
		"base_attack": 100.0,
		"armor_h": 0.62,
		"armor_p": 0.62,
		"armor_c": 0.88,
		"range": 4.0,
		"speed": 3.6,
		"favor_cost": 160,
		"resource_cost": {"food": 650, "wood": 650, "gold": 650},
		"train_time": 15.0,
		"aura_color": Color("#92400e"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 200.0,
		"power_name": "Sustento do Céu",
		"power_type": "buff_armor",
		"power_radius": 10.0,
	},
	"hekate_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3100,
		"base_attack": 85.0,
		"armor_h": 0.49,
		"armor_p": 0.49,
		"armor_c": 0.73,
		"range": 3.5,
		"speed": 4.3,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#7c3aed"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Magia das Encruzilhadas",
		"power_type": "polymorph_area",
		"power_radius": 7.0,
	},
	"oceanus_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.6,
		"pop_cost": 5,
		"base_hp": 2800,
		"base_attack": 72.0,
		"armor_h": 0.46,
		"armor_p": 0.46,
		"armor_c": 0.70,
		"range": 3.0,
		"speed": 4.2,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#0891b2"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Maré Titânica",
		"power_type": "knockback_area",
		"power_radius": 8.0,
	},
	"theia_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.4,
		"pop_cost": 4,
		"base_hp": 2300,
		"base_attack": 58.0,
		"armor_h": 0.38,
		"armor_p": 0.38,
		"armor_c": 0.62,
		"range": 2.0,
		"speed": 3.8,
		"favor_cost": 100,
		"resource_cost": {"food": 450, "wood": 450, "gold": 450},
		"train_time": 15.0,
		"aura_color": Color("#06b6d4"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 120.0,
		"power_name": "Visão Profética",
		"power_type": "reveal_all",
		"power_radius": 0.0,
	},
	"rheia_minor": {
		"tier": "minor",
		"pantheon": "atlantean",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2900,
		"base_attack": 75.0,
		"armor_h": 0.47,
		"armor_p": 0.47,
		"armor_c": 0.71,
		"range": 3.0,
		"speed": 4.1,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#10b981"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Fluxo de Vida",
		"power_type": "heal_over_time",
		"power_radius": 10.0,
	},

	# Chineses menores
	"chiyou_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.7,
		"pop_cost": 6,
		"base_hp": 3400,
		"base_attack": 90.0,
		"armor_h": 0.54,
		"armor_p": 0.54,
		"armor_c": 0.80,
		"range": 3.5,
		"speed": 4.0,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#dc2626"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Demônio da Guerra",
		"power_type": "berserk_area",
		"power_radius": 8.0,
	},
	"gonggong_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.65,
		"pop_cost": 5,
		"base_hp": 3100,
		"base_attack": 85.0,
		"armor_h": 0.49,
		"armor_p": 0.49,
		"armor_c": 0.73,
		"range": 3.5,
		"speed": 4.1,
		"favor_cost": 130,
		"resource_cost": {"food": 550, "wood": 550, "gold": 550},
		"train_time": 15.0,
		"aura_color": Color("#0891b2"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 160.0,
		"power_name": "Inundação",
		"power_type": "slow_area",
		"power_radius": 10.0,
	},
	"goumang_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2800,
		"base_attack": 70.0,
		"armor_h": 0.46,
		"armor_p": 0.46,
		"armor_c": 0.70,
		"range": 3.0,
		"speed": 4.3,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#22c55e"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Primavera Eterna",
		"power_type": "resource_boost",
		"power_radius": 12.0,
	},
	"houtu_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2900,
		"base_attack": 72.0,
		"armor_h": 0.47,
		"armor_p": 0.47,
		"armor_c": 0.71,
		"range": 3.0,
		"speed": 4.0,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#92400e"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Deusa da Terra",
		"power_type": "buff_buildings",
		"power_radius": 12.0,
	},
	"huangdi_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.75,
		"pop_cost": 6,
		"base_hp": 3500,
		"base_attack": 92.0,
		"armor_h": 0.55,
		"armor_p": 0.55,
		"armor_c": 0.82,
		"range": 4.0,
		"speed": 4.1,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#fbbf24"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Imperador Amarelo",
		"power_type": "buff_global",
		"power_radius": 0.0,
	},
	"nuba_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.5,
		"pop_cost": 5,
		"base_hp": 2700,
		"base_attack": 68.0,
		"armor_h": 0.44,
		"armor_p": 0.44,
		"armor_c": 0.68,
		"range": 2.5,
		"speed": 4.2,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#ef4444"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 140.0,
		"power_name": "Deusa da Seca",
		"power_type": "damage_over_time",
		"power_radius": 9.0,
	},
	"rushou_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.4,
		"pop_cost": 4,
		"base_hp": 2400,
		"base_attack": 62.0,
		"armor_h": 0.39,
		"armor_p": 0.39,
		"armor_c": 0.63,
		"range": 2.0,
		"speed": 3.9,
		"favor_cost": 100,
		"resource_cost": {"food": 450, "wood": 450, "gold": 450},
		"train_time": 15.0,
		"aura_color": Color("#06b6d4"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 120.0,
		"power_name": "Deus do Oeste",
		"power_type": "damage_line",
		"power_damage": 180.0,
		"power_radius": 0.0,
	},
	"xuannu_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.55,
		"pop_cost": 5,
		"base_hp": 2800,
		"base_attack": 70.0,
		"armor_h": 0.46,
		"armor_p": 0.46,
		"armor_c": 0.70,
		"range": 3.0,
		"speed": 4.2,
		"favor_cost": 120,
		"resource_cost": {"food": 500, "wood": 500, "gold": 500},
		"train_time": 15.0,
		"aura_color": Color("#7c3aed"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 150.0,
		"power_name": "Deusa da Guerra",
		"power_type": "summon_spectral",
		"power_radius": 0.0,
	},
	"zhurong_minor": {
		"tier": "minor",
		"pantheon": "chinese",
		"scale": 1.7,
		"pop_cost": 6,
		"base_hp": 3600,
		"base_attack": 95.0,
		"armor_h": 0.56,
		"armor_p": 0.56,
		"armor_c": 0.84,
		"range": 4.5,
		"speed": 3.9,
		"favor_cost": 150,
		"resource_cost": {"food": 600, "wood": 600, "gold": 600},
		"train_time": 15.0,
		"aura_color": Color("#f59e0b"),
		"has_passive": true,
		"has_active_power": true,
		"power_cooldown": 180.0,
		"power_name": "Deus do Fogo",
		"power_type": "damage_area",
		"power_damage": 400.0,
		"power_radius": 10.0,
	},
}


static func _divine_profile(p: Dictionary, god_kind: String) -> Dictionary:
	var base: Dictionary = DIVINE_PROFILES.get(god_kind, DIVINE_PROFILES["athena_minor"])
	var profile: Dictionary = base.duplicate(true)
	# Cores do panteão têm prioridade sobre cores padrão
	profile["tunic_color"] = p.get("primary_color", Color("#2563eb"))
	profile["accent_color"] = p.get("accent_color", Color("#d4af37"))
	profile["stone_color"] = p.get("stone_color", Color("#e5dfd3"))
	profile["roof_color"] = p.get("roof_color", Color("#b45334"))
	profile["divine_glow"] = true  # ativa brilho procedural divino
	return profile


# Getter publico para consultar o perfil de um deus sem precisar do dicionario do panteao.
# Usado pelo game_state.gd para validar invocacoes na Era T5.
static func get_divine_profile(god_kind: String) -> Dictionary:
	var empty_pantheon: Dictionary = {}
	return _divine_profile(empty_pantheon, god_kind)


static func _build_procedural_divine_unit(p: Dictionary, god_kind: String, faction: String) -> Node3D:
	var root := Node3D.new()
	var profile: Dictionary = _divine_profile(p, god_kind)

	var scale: float = profile["scale"]
	root.scale = Vector3.ONE * scale

	var tunic_col: Color = Color("#b91c1c") if faction == "enemy" else profile["tunic_color"]
	var accent_col: Color = profile["accent_color"]
	var skin_col: Color = profile.get("skin_color", Color("#e6bc98"))
	var armor_col: Color = profile.get("armor_color", Color("#94a3b8"))

	var skin_mat := _make_mat(skin_col, 0.75, 0.0)
	var tunic_mat := _make_mat(tunic_col, 0.65, 0.1)
	var armor_mat := _make_mat(armor_col, 0.32, 0.72)
	var gold_mat := _make_mat(accent_col, 0.25, 0.82)

	# Aura divina grande ao redor do deus (emissivo)
	var aura_col: Color = profile.get("aura_color", Color("#fbbf24"))
	_attach_hero_aura(root, aura_col.lerp(Color.WHITE, 0.5))

	# Corpo base do deus (maior que unidade normal)
	_add_box(root, Vector3(0.7, 1.4, 0.7) * scale, Vector3(0.0, 1.2, 0.0), tunic_mat)
	_add_sphere(root, 0.3 * scale, Vector3(0.0, 2.2, 0.0), skin_mat)
	_add_box(root, Vector3(0.5, 0.8, 0.3) * scale, Vector3(0.0, 2.6, 0.0), armor_mat)

	# Glow divino adicional nas bordas
	var glow_mat := _make_mat(aura_col, 0.1, 0.8, true, aura_col, 2.5)
	_add_torus(root, 0.9 * scale, 1.0 * scale, Vector3(0.0, 0.2, 0.0), glow_mat)

	return root


static func sc(v: Vector3) -> Vector3:
	return v


static func sf(f: float) -> float:
	return f


# Perfis Visuais e Culturais dos Aldeões para todos os 16 Deuses Maiores e 5 Panteões
static var VILLAGER_DEITY_PROFILES: Dictionary = {
	# --- GREGOS (Chíton, sandálias de couro, ouro e bronze dórico) ---
	"zeus_major": {
		"pantheon": "greek",
		"god_name": "Zeus",
		"name": "Aldeão de Zeus",
		"title": "Servo Olímpico",
		"tunic_color": Color("#1d4ed8"),
		"sash_color": Color("#f59e0b"),
		"accent_color": Color("#fef08a"),
		"skin_color": Color("#f2cca0"),
		"hair_color": Color("#475569"),
		"headwear": "laurel",
		"tool_metal": Color("#fbbf24"),
		"shoulder_prop": "lightning_clasp",
	},
	"poseidon_major": {
		"pantheon": "greek",
		"god_name": "Poseidon",
		"name": "Aldeão de Poseidon",
		"title": "Pescador do Egeu",
		"tunic_color": Color("#0284c7"),
		"sash_color": Color("#0d9488"),
		"accent_color": Color("#38bdf8"),
		"skin_color": Color("#d89b6b"),
		"hair_color": Color("#1e293b"),
		"headwear": "nautical_band",
		"tool_metal": Color("#0f766e"),
		"shoulder_prop": "fish_rope",
	},
	"hades_major": {
		"pantheon": "greek",
		"god_name": "Hades",
		"name": "Aldeão de Hades",
		"title": "Mineiro do Tártaro",
		"tunic_color": Color("#1f2937"),
		"sash_color": Color("#7c3aed"),
		"accent_color": Color("#9ca3af"),
		"skin_color": Color("#e2d4c0"),
		"hair_color": Color("#0f172a"),
		"headwear": "shadow_cowl",
		"tool_metal": Color("#374151"),
		"shoulder_prop": "gem_pouch",
	},

	# --- EGÍPCIOS (Linho fino, peitoral usekh, ouro e turquesa do Nilo) ---
	"ra_major": {
		"pantheon": "egyptian",
		"god_name": "Ra",
		"name": "Aldeão de Ra",
		"title": "Cultivador Solar",
		"tunic_color": Color("#fef3c7"),
		"sash_color": Color("#d97706"),
		"accent_color": Color("#ef4444"),
		"skin_color": Color("#b46b38"),
		"hair_color": Color("#18181b"),
		"headwear": "solar_band",
		"tool_metal": Color("#d4af37"),
		"shoulder_prop": "usekh_collar",
	},
	"isis_major": {
		"pantheon": "egyptian",
		"god_name": "Isis",
		"name": "Aldeão de Isis",
		"title": "Servo Místico do Nilo",
		"tunic_color": Color("#e0f2fe"),
		"sash_color": Color("#0284c7"),
		"accent_color": Color("#38bdf8"),
		"skin_color": Color("#bd7b4d"),
		"hair_color": Color("#18181b"),
		"headwear": "isis_veil",
		"tool_metal": Color("#0ea5e9"),
		"shoulder_prop": "ankh_amulet",
	},
	"set_major": {
		"pantheon": "egyptian",
		"god_name": "Set",
		"name": "Aldeão de Set",
		"title": "Nômade das Tempestades",
		"tunic_color": Color("#78350f"),
		"sash_color": Color("#dc2626"),
		"accent_color": Color("#171717"),
		"skin_color": Color("#a0522d"),
		"hair_color": Color("#18181b"),
		"headwear": "sand_wrap",
		"tool_metal": Color("#525252"),
		"shoulder_prop": "chacal_band",
	},

	# --- NÓRDICOS (Lã grossa, pele de animais, aço rúnico e fivelas pesadas) ---
	"thor_major": {
		"pantheon": "norse",
		"god_name": "Thor",
		"name": "Aldeão de Thor",
		"title": "Lenhador do Trovão",
		"tunic_color": Color("#991b1b"),
		"sash_color": Color("#b45309"),
		"accent_color": Color("#38bdf8"),
		"skin_color": Color("#fed7aa"),
		"hair_color": Color("#ea580c"),
		"headwear": "fur_mantle",
		"tool_metal": Color("#475569"),
		"shoulder_prop": "bear_pelt",
	},
	"odin_major": {
		"pantheon": "norse",
		"god_name": "Odin",
		"name": "Aldeão de Odin",
		"title": "Andarilho de Midgard",
		"tunic_color": Color("#0f766e"),
		"sash_color": Color("#334155"),
		"accent_color": Color("#fbbf24"),
		"skin_color": Color("#fed7aa"),
		"hair_color": Color("#94a3b8"),
		"headwear": "wanderer_hat",
		"tool_metal": Color("#334155"),
		"shoulder_prop": "raven_brooch",
	},
	"loki_major": {
		"pantheon": "norse",
		"god_name": "Loki",
		"name": "Aldeão de Loki",
		"title": "Artífice da Trapaça",
		"tunic_color": Color("#14532d"),
		"sash_color": Color("#1c1917"),
		"accent_color": Color("#a3e635"),
		"skin_color": Color("#fce7f3"),
		"hair_color": Color("#1c1917"),
		"headwear": "serpent_circlet",
		"tool_metal": Color("#15803d"),
		"shoulder_prop": "serpent_buckle",
	},
	"freyr_major": {
		"pantheon": "norse",
		"god_name": "Freyr",
		"name": "Aldeão de Freyr",
		"title": "Ceifador da Fertilidade",
		"tunic_color": Color("#65a30d"),
		"sash_color": Color("#ca8a04"),
		"accent_color": Color("#fef08a"),
		"skin_color": Color("#ffedd5"),
		"hair_color": Color("#facc15"),
		"headwear": "grain_wreath",
		"tool_metal": Color("#ca8a04"),
		"shoulder_prop": "grain_sheaf",
	},

	# --- ATLANTES (Veste cristalina, oricalco místico e mochila autônoma) ---
	"kronos_major": {
		"pantheon": "atlantean",
		"god_name": "Cronos",
		"name": "Cidadão de Cronos",
		"title": "Artífice do Tempo",
		"tunic_color": Color("#581c87"),
		"sash_color": Color("#18181b"),
		"accent_color": Color("#c084fc"),
		"skin_color": Color("#e0e7ff"),
		"hair_color": Color("#312e81"),
		"headwear": "time_crystal",
		"tool_metal": Color("#a855f7"),
		"shoulder_prop": "crystal_pack",
	},
	"oranos_major": {
		"pantheon": "atlantean",
		"god_name": "Urano",
		"name": "Cidadão de Urano",
		"title": "Tecelão Celeste",
		"tunic_color": Color("#0284c7"),
		"sash_color": Color("#e0f2fe"),
		"accent_color": Color("#38bdf8"),
		"skin_color": Color("#e0f2fe"),
		"hair_color": Color("#67e8f9"),
		"headwear": "sky_crown",
		"tool_metal": Color("#38bdf8"),
		"shoulder_prop": "crystal_pack",
	},
	"gaia_major": {
		"pantheon": "atlantean",
		"god_name": "Gaia",
		"name": "Cidadão de Gaia",
		"title": "Guardião da Terra",
		"tunic_color": Color("#047857"),
		"sash_color": Color("#10b981"),
		"accent_color": Color("#86efac"),
		"skin_color": Color("#fef3c7"),
		"hair_color": Color("#14532d"),
		"headwear": "flora_circlet",
		"tool_metal": Color("#059669"),
		"shoulder_prop": "crystal_pack",
	},

	# --- CHINESES (Hanfu de seda, chapéu douli, jade e bronze imperial) ---
	"fuxi_major": {
		"pantheon": "chinese",
		"god_name": "Fu Xi",
		"name": "Aldeão de Fu Xi",
		"title": "Mestre dos Trigramas",
		"tunic_color": Color("#b91c1c"),
		"sash_color": Color("#eab308"),
		"accent_color": Color("#fef08a"),
		"skin_color": Color("#fed7aa"),
		"hair_color": Color("#09090b"),
		"headwear": "douli_bagua",
		"tool_metal": Color("#d97706"),
		"shoulder_prop": "scroll_pouch",
	},
	"nuwa_major": {
		"pantheon": "chinese",
		"god_name": "Nu Wa",
		"name": "Aldeão de Nu Wa",
		"title": "Artesão da Argila Divina",
		"tunic_color": Color("#0d9488"),
		"sash_color": Color("#fb923c"),
		"accent_color": Color("#5eead4"),
		"skin_color": Color("#fed7aa"),
		"hair_color": Color("#09090b"),
		"headwear": "silk_ribbon",
		"tool_metal": Color("#0f766e"),
		"shoulder_prop": "clay_pot",
	},
	"shennong_major": {
		"pantheon": "chinese",
		"god_name": "Shennong",
		"name": "Aldeão de Shennong",
		"title": "Herbalista Sagrado",
		"tunic_color": Color("#854d0e"),
		"sash_color": Color("#15803d"),
		"accent_color": Color("#fde047"),
		"skin_color": Color("#fed7aa"),
		"hair_color": Color("#27272a"),
		"headwear": "straw_hat_basket",
		"tool_metal": Color("#a16207"),
		"shoulder_prop": "herb_basket",
	},
}


static func get_villager_profiles() -> Dictionary:
	return VILLAGER_DEITY_PROFILES


static func get_villager_profile(god_key: String) -> Dictionary:
	if VILLAGER_DEITY_PROFILES.has(god_key):
		return VILLAGER_DEITY_PROFILES[god_key]
	var fallback_key: String = "%s_major" % god_key
	if VILLAGER_DEITY_PROFILES.has(fallback_key):
		return VILLAGER_DEITY_PROFILES[fallback_key]
	return VILLAGER_DEITY_PROFILES["zeus_major"]


static func _build_procedural_villager(
	p: Dictionary,
	major_god_id: String,
	faction: String,
	is_promoted_hero: bool = false
) -> Node3D:
	var root := Node3D.new()
	var g_key: String = major_god_id
	if g_key != "" and not VILLAGER_DEITY_PROFILES.has(g_key):
		if VILLAGER_DEITY_PROFILES.has(g_key + "_major"):
			g_key = g_key + "_major"
	if g_key == "" or not VILLAGER_DEITY_PROFILES.has(g_key):
		var p_id: String = String(p.get("id", "greek"))
		match p_id:
			"greek": g_key = "zeus_major"
			"egyptian": g_key = "ra_major"
			"norse": g_key = "thor_major"
			"atlantean": g_key = "kronos_major"
			"chinese": g_key = "fuxi_major"
			_: g_key = "zeus_major"

	var prof: Dictionary = get_villager_profile(g_key)
	root.scale = Vector3.ONE * 1.45

	var tunic_col: Color = Color("#b91c1c") if faction == "enemy" else prof["tunic_color"]
	var sash_col: Color = Color("#450a0a") if faction == "enemy" else prof["sash_color"]
	var accent_col: Color = prof["accent_color"]
	var skin_col: Color = prof["skin_color"]
	var hair_col: Color = prof["hair_color"]
	var tool_metal: Color = prof["tool_metal"]

	var skin_mat := _make_mat(skin_col, 0.75, 0.0)
	var tunic_mat := _make_mat(tunic_col, 0.65, 0.1)
	var sash_mat := _make_mat(sash_col, 0.60, 0.15)
	var accent_mat := _make_mat(accent_col, 0.25, 0.82)
	var hair_mat := _make_mat(hair_col, 0.85, 0.0)
	var leather_mat := _make_mat(Color("#3e2723"), 0.70, 0.05)
	var metal_mat := _make_mat(tool_metal, 0.30, 0.85)
	var wood_mat := _make_mat(Color("#78350f"), 0.80, 0.0)
	var dark_shoes_mat := _make_mat(Color("#18181b"), 0.80, 0.0)

	# 1. Pernas e Calçados Culturais
	var p_cult: String = String(prof.get("pantheon", "greek"))
	match p_cult:
		"norse":
			_add_box(root, Vector3(0.18, 0.42, 0.24), Vector3(-0.16, 0.21, 0.02), leather_mat)
			_add_box(root, Vector3(0.18, 0.42, 0.24), Vector3(0.16, 0.21, 0.02), leather_mat)
			_add_box(root, Vector3(0.19, 0.35, 0.21), Vector3(-0.16, 0.52, 0.0), sash_mat)
			_add_box(root, Vector3(0.19, 0.35, 0.21), Vector3(0.16, 0.52, 0.0), sash_mat)
		"chinese":
			_add_box(root, Vector3(0.16, 0.18, 0.26), Vector3(-0.15, 0.09, 0.04), dark_shoes_mat)
			_add_box(root, Vector3(0.16, 0.18, 0.26), Vector3(0.15, 0.09, 0.04), dark_shoes_mat)
			_add_box(root, Vector3(0.17, 0.52, 0.20), Vector3(-0.15, 0.42, 0.0), sash_mat)
			_add_box(root, Vector3(0.17, 0.52, 0.20), Vector3(0.15, 0.42, 0.0), sash_mat)
		"atlantean":
			_add_box(root, Vector3(0.17, 0.22, 0.24), Vector3(-0.15, 0.11, 0.02), metal_mat)
			_add_box(root, Vector3(0.17, 0.22, 0.24), Vector3(0.15, 0.11, 0.02), metal_mat)
			_add_box(root, Vector3(0.16, 0.48, 0.18), Vector3(-0.15, 0.45, 0.0), tunic_mat)
			_add_box(root, Vector3(0.16, 0.48, 0.18), Vector3(0.15, 0.45, 0.0), tunic_mat)
		_:
			_add_box(root, Vector3(0.16, 0.10, 0.26), Vector3(-0.15, 0.05, 0.03), leather_mat)
			_add_box(root, Vector3(0.16, 0.10, 0.26), Vector3(0.15, 0.05, 0.03), leather_mat)
			_add_cylinder(root, 0.07, 0.08, 0.58, Vector3(-0.15, 0.38, 0.0), skin_mat)
			_add_cylinder(root, 0.07, 0.08, 0.58, Vector3(0.15, 0.38, 0.0), skin_mat)

	# 2. Tronco, Túnica e Cinto
	_add_cylinder(root, 0.21, 0.29, 0.85, Vector3(0.0, 0.95, 0.0), tunic_mat)
	_add_box(root, Vector3(0.48, 0.08, 0.38), Vector3(0.0, 0.82, 0.0), sash_mat)
	_add_box(root, Vector3(0.12, 0.10, 0.08), Vector3(0.0, 0.82, 0.18), accent_mat)

	# 3. Braços e Braçadeiras
	_add_cylinder(root, 0.07, 0.08, 0.62, Vector3(-0.28, 0.92, 0.0), skin_mat, Vector3(0.0, 0.0, 0.25))
	_add_cylinder(root, 0.07, 0.08, 0.62, Vector3(0.28, 0.92, 0.08), skin_mat, Vector3(-0.35, 0.0, -0.25))
	_add_cylinder(root, 0.08, 0.08, 0.14, Vector3(-0.32, 0.78, 0.0), metal_mat, Vector3(0.0, 0.0, 0.25))
	_add_cylinder(root, 0.08, 0.08, 0.14, Vector3(0.32, 0.78, 0.08), metal_mat, Vector3(-0.35, 0.0, -0.25))

	# 4. Cabeça e Cabelo
	var head_pos := Vector3(0.0, 1.54, 0.0)
	_add_sphere(root, 0.21, head_pos, skin_mat)
	_add_sphere(root, 0.22, head_pos + Vector3(0.0, 0.04, -0.05), hair_mat)

	# 5. Adornos de Cabeça dos Deuses
	var headwear: String = String(prof.get("headwear", "none"))
	match headwear:
		"laurel":
			_add_torus(root, 0.18, 0.24, head_pos + Vector3(0.0, 0.08, 0.0), accent_mat, Vector3(0.2, 0.0, 0.0))
		"nautical_band":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.05, 0.0), sash_mat)
			_add_sphere(root, 0.06, head_pos + Vector3(0.0, 0.08, 0.21), accent_mat)
		"shadow_cowl":
			_add_sphere(root, 0.25, head_pos + Vector3(0.0, 0.05, -0.04), tunic_mat)
			_add_box(root, Vector3(0.42, 0.12, 0.36), head_pos + Vector3(0.0, 0.22, 0.0), sash_mat)
		"solar_band":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.06, 0.0), metal_mat)
			_add_cylinder(root, 0.09, 0.09, 0.04, head_pos + Vector3(0.0, 0.28, 0.15), accent_mat, Vector3(PI * 0.5, 0.0, 0.0))
		"isis_veil":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.06, 0.0), accent_mat)
			_add_box(root, Vector3(0.38, 0.45, 0.04), head_pos + Vector3(0.0, -0.15, -0.22), tunic_mat)
		"sand_wrap":
			_add_torus(root, 0.21, 0.27, head_pos + Vector3(0.0, 0.06, 0.0), tunic_mat)
			_add_torus(root, 0.19, 0.24, head_pos + Vector3(0.0, 0.14, 0.0), sash_mat)
		"fur_mantle":
			_add_box(root, Vector3(0.58, 0.22, 0.42), Vector3(0.0, 1.34, 0.0), leather_mat)
			_add_cylinder(root, 0.06, 0.06, 0.06, Vector3(0.0, 1.35, 0.22), accent_mat, Vector3(PI * 0.5, 0.0, 0.0))
		"wanderer_hat":
			_add_cylinder(root, 0.36, 0.38, 0.06, head_pos + Vector3(0.0, 0.12, 0.0), sash_mat)
			_add_cylinder(root, 0.12, 0.22, 0.28, head_pos + Vector3(0.0, 0.26, -0.03), sash_mat)
		"serpent_circlet":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.08, 0.0), metal_mat)
			_add_cylinder(root, 0.03, 0.06, 0.22, head_pos + Vector3(-0.16, 0.25, 0.10), accent_mat, Vector3(0.0, 0.0, 0.35))
			_add_cylinder(root, 0.03, 0.06, 0.22, head_pos + Vector3(0.16, 0.25, 0.10), accent_mat, Vector3(0.0, 0.0, -0.35))
		"grain_wreath":
			_add_torus(root, 0.19, 0.24, head_pos + Vector3(0.0, 0.08, 0.0), accent_mat)
			_add_cylinder(root, 0.02, 0.04, 0.18, head_pos + Vector3(0.0, 0.24, 0.18), sash_mat, Vector3(0.2, 0.0, 0.0))
		"time_crystal":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.08, 0.0), metal_mat)
			_add_cylinder(root, 0.02, 0.07, 0.25, head_pos + Vector3(0.0, 0.32, 0.15), accent_mat)
		"sky_crown":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.08, 0.0), accent_mat)
			_add_sphere(root, 0.07, head_pos + Vector3(0.0, 0.34, 0.12), accent_mat)
		"flora_circlet":
			_add_torus(root, 0.19, 0.24, head_pos + Vector3(0.0, 0.08, 0.0), tunic_mat)
			_add_sphere(root, 0.05, head_pos + Vector3(-0.12, 0.12, 0.18), accent_mat)
			_add_sphere(root, 0.05, head_pos + Vector3(0.12, 0.12, 0.18), sash_mat)
		"douli_bagua":
			_add_cylinder(root, 0.03, 0.48, 0.18, head_pos + Vector3(0.0, 0.22, 0.0), wood_mat)
			_add_sphere(root, 0.06, head_pos + Vector3(0.0, 0.33, 0.0), tunic_mat)
		"silk_ribbon":
			_add_torus(root, 0.19, 0.23, head_pos + Vector3(0.0, 0.06, 0.0), sash_mat)
			_add_box(root, Vector3(0.08, 0.42, 0.04), head_pos + Vector3(0.0, -0.15, -0.22), tunic_mat)
			_add_sphere(root, 0.06, head_pos + Vector3(0.0, 0.08, 0.20), accent_mat)
		"straw_hat_basket":
			_add_cylinder(root, 0.18, 0.46, 0.12, head_pos + Vector3(0.0, 0.20, 0.0), wood_mat)
			_add_box(root, Vector3(0.38, 0.06, 0.38), head_pos + Vector3(0.0, 0.14, 0.0), sash_mat)

	# 6. Acessório Dorsal Especial
	var shoulder_prop: String = String(prof.get("shoulder_prop", "none"))
	match shoulder_prop:
		"crystal_pack":
			_add_box(root, Vector3(0.34, 0.44, 0.22), Vector3(0.0, 1.05, -0.25), metal_mat)
			_add_sphere(root, 0.14, Vector3(0.0, 1.25, -0.25), accent_mat)
		"herb_basket":
			_add_cylinder(root, 0.22, 0.18, 0.52, Vector3(0.0, 1.05, -0.26), wood_mat)
			_add_sphere(root, 0.16, Vector3(0.0, 1.34, -0.26), sash_mat)
		"usekh_collar":
			_add_cylinder(root, 0.26, 0.32, 0.12, Vector3(0.0, 1.32, 0.02), accent_mat)
		"bear_pelt", "wolf_pelt":
			_add_box(root, Vector3(0.42, 0.52, 0.14), Vector3(0.0, 1.10, -0.22), leather_mat)
			_add_cylinder(root, 0.12, 0.14, 0.35, Vector3(0.0, 1.22, -0.22), leather_mat)
		"fish_rope", "harvest_rope":
			_add_torus(root, 0.22, 0.26, Vector3(0.0, 1.02, -0.15), leather_mat, Vector3(0.3, 0.0, 0.0))
		"lightning_clasp", "gem_pouch", "orichalcum_band":
			_add_sphere(root, 0.12, Vector3(0.0, 1.12, -0.20), accent_mat)

	# 7. Ferramenta de Trabalho Adaptada ao Deus (Mão Direita)
	var tool_root := Node3D.new()
	tool_root.name = "VillagerTool"
	tool_root.position = Vector3(0.34, 0.82, 0.15)
	_add_cylinder(tool_root, 0.022, 0.026, 0.88, Vector3(0.0, 0.12, 0.0), wood_mat, Vector3(0.35, 0.0, 0.0))
	_add_box(tool_root, Vector3(0.18, 0.22, 0.05), Vector3(0.0, 0.52, 0.14), metal_mat)
	_add_cylinder(tool_root, 0.04, 0.04, 0.08, Vector3(0.0, 0.48, 0.12), accent_mat)
	root.add_child(tool_root)

	if is_promoted_hero:
		_attach_hero_aura(root, Color("#38bdf8"))

	return root


static func _build_procedural_unit(
	p: Dictionary,
	kind: String,
	faction: String,
	is_promoted_hero: bool = false,
	major_god_id: String = ""
) -> Node3D:
	if kind in ["villager", "aldeao", "worker"]:
		return _build_procedural_villager(p, major_god_id, faction, is_promoted_hero)

	var root := Node3D.new()
	var profile: Dictionary = _unit_profile(p, kind)
	
	var scale: float = float(profile.get("scale", 1.0))
	root.scale = Vector3(scale, scale, scale)
	
	var tunic_col: Color = Color("#b91c1c") if faction == "enemy" else profile["tunic_color"]
	var accent_col: Color = profile["accent_color"]
	var skin_col: Color = profile["skin_color"]
	var armor_col: Color = profile["armor_color"]
	var wood_col: Color = profile["wood_color"]
	
	var skin_mat := _make_mat(skin_col, 0.75, 0.0)
	var tunic_mat := _make_mat(tunic_col, 0.65, 0.1)
	var armor_mat := _make_mat(armor_col, 0.32, 0.72)
	var gold_mat := _make_mat(accent_col, 0.25, 0.82)
	var wood_mat := _make_mat(wood_col, 0.85, 0.0)
	var aura_col: Color = profile.get("aura_color", Color("#38bdf8"))
	
	var has_weapon: bool = profile["has_weapon"]
	var weapon_type: String = profile["weapon_type"]

	match kind:
		"cavalry":
			# Montaria (cavalo / carro estilizado)
			var horse_mat := _make_mat(Color("#6d4628"), 0.8, 0.0)
			_add_box(root, sc(Vector3(0.58, 0.62, 1.38)), sc(Vector3(0.0, 0.78, 0.0)), horse_mat)
			_add_box(root, sc(Vector3(0.32, 0.56, 0.36)), sc(Vector3(0.0, 1.22, 0.58)), horse_mat)
			for lx in [-0.2, 0.2]:
				for lz in [-0.46, 0.46]:
					_add_box(root, sc(Vector3(0.14, 0.55, 0.14)), sc(Vector3(lx, 0.28, lz)), horse_mat)
			# Cavaleiro + lança
			_add_cylinder(root, sf(0.22), sf(0.28), sf(0.72), sc(Vector3(0.0, 1.42, -0.05)), tunic_mat)
			_add_sphere(root, sf(0.2), sc(Vector3(0.0, 1.92, -0.05)), skin_mat)
			if has_weapon:
				_add_cylinder(root, sf(0.04), sf(0.04), sf(1.85), sc(Vector3(0.36, 1.45, 0.35)), wood_mat, Vector3(PI * 0.35, 0.0, 0.0))
		"myth":
			# Criatura mitica imponente com chifres/asas e brilho divino
			var myth_mat := _make_mat(tunic_col.darkened(0.2), 0.55, 0.25)
			var glow_mat := _make_mat(accent_col, 0.2, 0.7, true, accent_col, 1.6)
			_add_box(root, sc(Vector3(0.95, 1.25, 0.72)), sc(Vector3(0.0, 1.2, 0.0)), myth_mat)
			_add_sphere(root, sf(0.38), sc(Vector3(0.0, 2.05, 0.08)), myth_mat)
			_add_cylinder(root, sf(0.05), sf(0.12), sf(0.65), sc(Vector3(-0.34, 2.38, 0.05)), gold_mat, Vector3(0.0, 0.0, 0.45))
			_add_cylinder(root, sf(0.05), sf(0.12), sf(0.65), sc(Vector3(0.34, 2.38, 0.05)), gold_mat, Vector3(0.0, 0.0, -0.45))
			_add_box(root, sc(Vector3(0.28, 0.75, 0.28)), sc(Vector3(-0.28, 0.38, 0.0)), myth_mat)
			_add_box(root, sc(Vector3(0.28, 0.75, 0.28)), sc(Vector3(0.28, 0.38, 0.0)), myth_mat)
			_add_sphere(root, sf(0.22), sc(Vector3(0.0, 1.48, 0.42)), glow_mat)
		"siege":
			# Ariete / Torre de Cerco blindada sobre rodas
			_add_box(root, sc(Vector3(1.15, 0.95, 1.65)), sc(Vector3(0.0, 0.72, 0.0)), wood_mat)
			_add_prism_roof(root, sf(1.28), sf(0.52), sf(1.72), sc(Vector3(0.0, 1.42, 0.0)), armor_mat)
			_add_cylinder(root, sf(0.16), sf(0.2), sf(1.45), sc(Vector3(0.0, 0.65, 0.75)), gold_mat, Vector3(PI * 0.5, 0.0, 0.0))
			for wx in [-0.62, 0.62]:
				for wz in [-0.52, 0.52]:
					_add_cylinder(root, sf(0.26), sf(0.26), sf(0.14), sc(Vector3(wx, 0.26, wz)), armor_mat, Vector3(0.0, 0.0, PI * 0.5))
		"hero":
			_add_cylinder(root, sf(0.26), sf(0.34), sf(1.05), sc(Vector3(0.0, 0.85, 0.0)), gold_mat)
			_add_sphere(root, sf(0.23), sc(Vector3(0.0, 1.56, 0.0)), skin_mat)
			_add_box(root, sc(Vector3(0.14, 0.45, 0.35)), sc(Vector3(0.0, 1.85, -0.02)), tunic_mat)
			_add_cylinder(root, sf(0.34), sf(0.34), sf(0.09), sc(Vector3(-0.38, 0.98, 0.2)), gold_mat, Vector3(PI * 0.5, 0.0, 0.0))
			_add_box(root, sc(Vector3(0.09, 1.05, 0.12)), sc(Vector3(0.42, 1.1, 0.24)), armor_mat)
			_attach_hero_aura(root, aura_col)
		"archer":
			_add_cylinder(root, sf(0.2), sf(0.27), sf(0.9), sc(Vector3(0.0, 0.72, 0.0)), tunic_mat)
			_add_sphere(root, sf(0.2), sc(Vector3(0.0, 1.35, 0.0)), skin_mat)
			if has_weapon:
				_add_torus(root, sf(0.36), sf(0.41), sc(Vector3(0.28, 0.98, 0.32)), wood_mat, Vector3(0.0, 0.0, PI * 0.5))
		"infantry":
			_add_cylinder(root, sf(0.23), sf(0.3), sf(0.95), sc(Vector3(0.0, 0.78, 0.0)), tunic_mat)
			_add_sphere(root, sf(0.21), sc(Vector3(0.0, 1.44, 0.0)), skin_mat)
			_add_sphere(root, sf(0.23), sc(Vector3(0.0, 1.52, 0.0)), armor_mat)
			if has_weapon:
				_add_cylinder(root, sf(0.34), sf(0.34), sf(0.08), sc(Vector3(-0.34, 0.88, 0.22)), gold_mat, Vector3(PI * 0.5, 0.0, 0.0))
				_add_cylinder(root, sf(0.035), sf(0.035), sf(1.75), sc(Vector3(0.34, 1.05, 0.14)), wood_mat)
		_:
			_add_cylinder(root, sf(0.2), sf(0.28), sf(0.88), sc(Vector3(0.0, 0.68, 0.0)), tunic_mat)
			_add_sphere(root, sf(0.21), sc(Vector3(0.0, 1.32, 0.0)), skin_mat)
			if has_weapon:
				_add_cylinder(root, sf(0.035), sf(0.035), sf(0.95), sc(Vector3(0.32, 0.82, 0.15)), wood_mat, Vector3(0.35, 0.0, 0.0))

	if is_promoted_hero:
		_attach_hero_aura(root, aura_col)
	return root


static func _attach_hero_aura(target: Node3D, col: Color) -> void:
	var aura_mat := _make_mat(col, 0.15, 0.8, true, col, 2.0)
	_add_torus(target, 0.65, 0.74, Vector3(0.0, 0.14, 0.0), aura_mat)


static func _make_mat(
	col: Color,
	roughness: float,
	metallic: float,
	emissive: bool = false,
	emit_col: Color = Color.BLACK,
	emit_energy: float = 1.0
) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = roughness
	m.metallic = metallic
	if emissive:
		m.emission_enabled = true
		m.emission = emit_col
		m.emission_energy_multiplier = emit_energy
	return m


static var _diag_logged_count: int = 0

static func _log_model_diag(tag: String, path: String, root: Node3D) -> void:
	if _diag_logged_count >= 8:
		return
	_diag_logged_count += 1
	var lines: PackedStringArray = []
	lines.append("=== [%d] %s | path=%s | root=%s pos=%s scale=%s vis=%s ===" % [
		_diag_logged_count, tag, path, str(root.get_class()), str(root.position), str(root.scale), str(root.visible)
	])
	var queue: Array[Node] = [root]
	var mi_count: int = 0
	while not queue.is_empty():
		var cur: Node = queue.pop_front()
		if cur is MeshInstance3D:
			mi_count += 1
			var mi: MeshInstance3D = cur as MeshInstance3D
			var sc: int = mi.mesh.get_surface_count() if mi.mesh != null else 0
			var aabb_str: String = str(mi.mesh.get_aabb()) if mi.mesh != null else "null"
			var mat0: Material = mi.get_surface_override_material(0) if sc > 0 else null
			if mat0 == null and sc > 0 and mi.mesh != null:
				mat0 = mi.mesh.surface_get_material(0)
			var mat_info: String = "null"
			if mat0 is BaseMaterial3D:
				var bm0: BaseMaterial3D = mat0 as BaseMaterial3D
				mat_info = "%s(tex=%s,col=%s,tr=%d,cull=%d)" % [
					bm0.get_class(), str(bm0.albedo_texture != null), str(bm0.albedo_color), bm0.transparency, bm0.cull_mode
				]
			elif mat0 != null:
				mat_info = mat0.get_class()
			lines.append("  MI: %s vis=%s layers=%d sc=%d aabb=%s mat0=%s" % [
				String(mi.name), str(mi.visible), mi.layers, sc, aabb_str, mat_info
			])
		for child in cur.get_children():
			queue.append(child)
	lines.append("  total_mesh_instances=%d" % mi_count)
	var mode: FileAccess.ModeFlags = FileAccess.WRITE if _diag_logged_count == 1 else FileAccess.READ_WRITE
	var fa: FileAccess = FileAccess.open("res://debug_model_diag.txt", mode)
	if fa != null:
		if _diag_logged_count > 1:
			fa.seek_end()
		for l in lines:
			fa.store_line(l)
		fa.close()


static func _force_opaque_materials(node: Node, preserve_alpha_blend: bool = false, disable_shadow: bool = false) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.visible = true
		mi.layers = 1
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if disable_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var mesh: Mesh = mi.mesh
		if mesh != null:
			for i in range(mesh.get_surface_count()):
				var mat: Material = mi.get_surface_override_material(i)
				if mat == null:
					mat = mesh.surface_get_material(i)
				var fresh_mat := StandardMaterial3D.new()
				fresh_mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				fresh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
				fresh_mat.cull_mode = BaseMaterial3D.CULL_BACK if preserve_alpha_blend else BaseMaterial3D.CULL_DISABLED
				fresh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
				fresh_mat.metallic = 0.0
				fresh_mat.roughness = 0.88 if preserve_alpha_blend else 0.85
				if mat is BaseMaterial3D:
					var bm: BaseMaterial3D = mat as BaseMaterial3D
					fresh_mat.albedo_texture = bm.albedo_texture
					if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
						fresh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
						fresh_mat.alpha_scissor_threshold = bm.alpha_scissor_threshold
						fresh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
					elif preserve_alpha_blend and bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
						fresh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						fresh_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
					var col: Color = bm.albedo_color
					col.a = 1.0
					if col.r < 0.05 and col.g < 0.05 and col.b < 0.05 and fresh_mat.albedo_texture == null:
						col = Color(0.82, 0.78, 0.72, 1.0)
					fresh_mat.albedo_color = col
				else:
					fresh_mat.albedo_color = Color(0.85, 0.82, 0.78, 1.0)
				mi.set_surface_override_material(i, fresh_mat)
		if mi.material_override != null and mi.material_override is BaseMaterial3D:
			var mo: BaseMaterial3D = mi.material_override as BaseMaterial3D
			if not preserve_alpha_blend:
				mo.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
				mo.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
				mo.cull_mode = BaseMaterial3D.CULL_DISABLED
			mo.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			mo.albedo_color.a = 1.0
	for child in node.get_children():
		_force_opaque_materials(child, preserve_alpha_blend, disable_shadow)


static func _enhance_human_skin_and_cloth(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		var mesh: Mesh = mi.mesh
		if mesh != null:
			for i in range(mesh.get_surface_count()):
				var mat: Material = mi.get_surface_override_material(i)
				if mat is StandardMaterial3D:
					var sm: StandardMaterial3D = mat as StandardMaterial3D
					sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					sm.diffuse_mode = BaseMaterial3D.DIFFUSE_BURLEY
					sm.roughness = 0.64
					sm.metallic = 0.03
					sm.rim_enabled = true
					sm.rim = 0.32
					sm.rim_tint = 0.45
					sm.subsurf_scatter_enabled = true
					sm.subsurf_scatter_strength = 0.28
					sm.subsurf_scatter_skin_mode = true
					sm.albedo_color = Color(1.06, 1.02, 0.98, 1.0)
	for child in node.get_children():
		_enhance_human_skin_and_cloth(child)


static func _align_model_to_ground(root: Node3D) -> void:
	var min_y: float = INF
	var queue: Array[Node] = [root]
	while not queue.is_empty():
		var cur: Node = queue.pop_front()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			if mi.mesh != null:
				var aabb: AABB = mi.mesh.get_aabb()
				min_y = minf(min_y, aabb.position.y)
		for child in cur.get_children():
			queue.append(child)
	if min_y < INF and min_y < -0.02:
		root.position.y = -min_y


static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	parent.add_child(inst)


static func _add_cylinder(
	parent: Node3D,
	top_r: float,
	bot_r: float,
	height: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO
) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bot_r
	mesh.height = height
	mesh.radial_segments = 12
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	inst.rotation = rot
	parent.add_child(inst)


static func _add_sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 8
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	parent.add_child(inst)


static func _add_torus(
	parent: Node3D,
	inner_r: float,
	outer_r: float,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO
) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner_r
	mesh.outer_radius = outer_r
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	inst.rotation = rot
	parent.add_child(inst)


static func _add_prism_roof(parent: Node3D, w: float, h: float, d: float, pos: Vector3, mat: Material) -> void:
	var mesh := PrismMesh.new()
	mesh.size = Vector3(w, h, d)
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = mat
	inst.position = pos
	parent.add_child(inst)


## Obtém ou instancia malha de flora (árvores, arbustos, palmeiras, etc.)
static func get_nature_flora_mesh(flora_kind: String = "tree", biome: String = "mediterranean") -> Node3D:
	var candidates: Array[String] = [
		"res://models/natureza/flora/%s.glb" % flora_kind,
		"res://models/natureza/flora/%s_%s.glb" % [biome, flora_kind],
	]
	if flora_kind in ["forest_pack", "floresta_pack"]:
		candidates.append("res://models/natureza/flora/low_poly_forest_tree_pack.glb")
	for path in candidates:
		var loaded: Node3D = _try_instantiate_glb(path)
		if loaded != null:
			return loaded
	return _build_procedural_flora(flora_kind, biome)


## Obtém ou instancia malha de fauna (cervo, javali, lobo, etc.)
static func get_nature_fauna_mesh(fauna_kind: String = "deer", _biome: String = "mediterranean") -> Node3D:
	var candidates: Array[String] = [
		"res://models/natureza/fauna/%s.glb" % fauna_kind,
	]
	for path in candidates:
		var loaded: Node3D = _try_instantiate_glb(path)
		if loaded != null:
			return loaded
	return _build_procedural_fauna(fauna_kind)


static func _build_procedural_flora(kind: String, biome: String) -> Node3D:
	var root := Node3D.new()
	var wood_mat := _make_mat(Color("#5c3a21"), 0.85, 0.0)
	var leaf_col: Color
	match biome:
		"nile_desert":
			leaf_col = Color("#4d7c0f")
		"nordic_tundra":
			leaf_col = Color("#1e3a1e")
		"erebus_volcanic":
			leaf_col = Color("#065f46")
		"rainforest":
			leaf_col = Color("#047857")
		_:
			leaf_col = Color("#15803d")
	var leaf_mat := _make_mat(leaf_col, 0.6, 0.0)

	match kind:
		"bush":
			_add_sphere(root, 0.8, Vector3(0.0, 0.6, 0.0), leaf_mat)
			_add_sphere(root, 0.6, Vector3(0.4, 0.5, 0.2), leaf_mat)
			_add_sphere(root, 0.55, Vector3(-0.35, 0.45, -0.2), leaf_mat)
		_:
			# Tronco
			_add_cylinder(root, 0.25, 0.45, 3.2, Vector3(0.0, 1.6, 0.0), wood_mat)
			# Copa volumétrica
			_add_sphere(root, 1.4, Vector3(0.0, 3.8, 0.0), leaf_mat)
			_add_sphere(root, 1.1, Vector3(0.6, 4.2, 0.4), leaf_mat)
			_add_sphere(root, 1.1, Vector3(-0.5, 4.3, -0.3), leaf_mat)
			_add_sphere(root, 0.9, Vector3(0.1, 4.9, 0.1), leaf_mat)
	return root


static func _build_procedural_fauna(kind: String) -> Node3D:
	var root := Node3D.new()
	var body_col := Color("#78350f")
	if kind in ["wolf", "lobo"]:
		body_col = Color("#4b5563")
	elif kind in ["bear", "urso"]:
		body_col = Color("#292524")
	elif kind in ["sheep", "ovelha"]:
		body_col = Color("#f4f4f5")
	var body_mat := _make_mat(body_col, 0.8, 0.0)
	var snout_mat := _make_mat(body_col.darkened(0.3), 0.7, 0.0)

	# Tronco do animal
	_add_box(root, Vector3(0.6, 0.6, 1.2), Vector3(0.0, 0.7, 0.0), body_mat)
	# Cabeça
	_add_box(root, Vector3(0.35, 0.35, 0.45), Vector3(0.0, 1.05, 0.65), body_mat)
	_add_box(root, Vector3(0.2, 0.2, 0.25), Vector3(0.0, 0.95, 0.95), snout_mat)
	# 4 patas
	for lx in [-0.22, 0.22]:
		for lz in [-0.4, 0.4]:
			_add_cylinder(root, 0.08, 0.07, 0.6, Vector3(lx, 0.3, lz), body_mat)
	return root

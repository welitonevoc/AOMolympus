class_name OlympusRandomMapPresets
extends RefCounted
## Os 27 Mapas Aleatórios Oficiais do Age of Mythology / The Titans (res://data/rm/*.xs).

const PRESET_ORDER: Array[String] = [
	"acropolis",
	"alfheim",
	"anatolia",
	"archipelago",
	"erebus",
	"ghost lake",
	"highland",
	"islands",
	"jotunheim",
	"king of the hill",
	"land unknown",
	"marsh",
	"mediterranean",
	"megaopolis",
	"midgard",
	"nomad",
	"oasis",
	"river nile",
	"savannah",
	"sea of worms",
	"sudden death",
	"team migration",
	"the unknown",
	"tundra",
	"valley of kings",
	"vinlandsaga",
	"watering hole",
]

const PRESETS: Dictionary = {
	"acropolis": {"id": "acropolis", "name": "Acropolis", "xs_file": "acropolis.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Platôs Elevados", "description": "Cada jogador começa em um platô elevado com recursos iniciais. Fácil de defender no início, mas exige expansão para o vale.", "topography_type": "plateau", "sea_level": -8.0},
	"alfheim": {"id": "alfheim", "name": "Alfheim", "xs_file": "alfheim.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Florestas Nórdicas", "description": "Colinas arborizadas e clareiras ricas em caça e ouro, ideal para batalhas terrestres intensas.", "topography_type": "forest", "sea_level": 0.0},
	"anatolia": {"id": "anatolia", "name": "Anatolia", "xs_file": "anatolia.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Dois Mares Laterais", "description": "Faixa central de terra flanqueada por dois mares ricos em pesca nas extremidades.", "topography_type": "desert", "sea_level": 0.0},
	"archipelago": {"id": "archipelago", "name": "Archipelago", "xs_file": "archipelago.xs", "pantheon_division": "atlantean", "default_biome": "mediterranean", "icon": "", "tagline": "Arquipélago", "description": "Conjunto de ilhas conectadas por mares abertos — domínio naval e transportes são decisivos.", "topography_type": "dual_coast", "sea_level": 0.0},
	"erebus": {"id": "erebus", "name": "Erebus", "xs_file": "erebus.xs", "pantheon_division": "greek", "default_biome": "erebus_volcanic", "icon": "", "tagline": "Submundo de Hades", "description": "Terras vulcânicas sombrias do Tártaro com rios de lava e grandes jazidas de ouro.", "topography_type": "magma_rift", "sea_level": -2.0},
	"ghost lake": {"id": "ghost lake", "name": "Ghost Lake", "xs_file": "ghost lake.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Lago Congelado", "description": "Um vasto lago gelado no centro onde não é possível construir, cercado por terras férteis.", "topography_type": "frozen_lake", "sea_level": 0.0},
	"highland": {"id": "highland", "name": "Highland", "xs_file": "highland.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Terras Altas & Rio", "description": "Um rio divide os jogadores com travessias estreitas (shallows) que se tornam pontos-chave de batalha.", "topography_type": "river_divide", "sea_level": 1.0},
	"islands": {"id": "islands", "name": "Islands", "xs_file": "islands.xs", "pantheon_division": "atlantean", "default_biome": "mediterranean", "icon": "", "tagline": "Ilhas Isoladas", "description": "Cada jogador começa em sua própria ilha, exigindo frota de guerra e invasões anfíbias.", "topography_type": "dual_coast", "sea_level": 0.0},
	"jotunheim": {"id": "jotunheim", "name": "Jotunheim", "xs_file": "jotunheim.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Montanhas dos Gigantes", "description": "Cordilheiras intransponíveis com poucos desfiladeiros estreitos entre as bases.", "topography_type": "open_plains", "sea_level": 0.0},
	"king of the hill": {"id": "king of the hill", "name": "King of the Hill", "xs_file": "king of the hill.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Rei da Colina", "description": "Dispute o Cofre da Abundância no centro do mapa para vencer.", "topography_type": "altar_hill", "sea_level": 0.0},
	"land unknown": {"id": "land unknown", "name": "Land Unknown", "xs_file": "land unknown.xs", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "", "tagline": "Terra Desconhecida", "description": "Mapa terrestre aleatório com bioma, relevo e recursos imprevisíveis a cada partida.", "topography_type": "open_plains", "sea_level": 0.0},
	"marsh": {"id": "marsh", "name": "Marsh", "xs_file": "marsh.xs", "pantheon_division": "egyptian", "default_biome": "rainforest", "icon": "", "tagline": "Pântano", "description": "Terreno alagadiço repleto de árvores, fauna selvagem e passagens estreitas.", "topography_type": "marshland", "sea_level": 1.0},
	"mediterranean": {"id": "mediterranean", "name": "Mediterranean", "xs_file": "mediterranean.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Mar Mediterrâneo", "description": "Um grande mar central rico em peixes cercado por terra firme — combate naval e terrestre equilibrado.", "topography_type": "central_sea", "sea_level": 0.0},
	"megaopolis": {"id": "megaopolis", "name": "Megaopolis", "xs_file": "megaopolis.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Megalópole", "description": "Mapa amplo com abundância de assentamentos neutros para rápida expansão.", "topography_type": "open_plains", "sea_level": 0.0},
	"midgard": {"id": "midgard", "name": "Midgard", "xs_file": "midgard.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Mar de Midgard", "description": "Grande ilha central cercada por oceano congelado repleto de cardumes.", "topography_type": "midgard_ring", "sea_level": 0.0},
	"nomad": {"id": "nomad", "name": "Nomad", "xs_file": "nomad.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Nômade", "description": "Comece sem Centro Urbano e escolha o melhor assentamento no mapa para erguer sua capital.", "topography_type": "open_plains", "sea_level": 0.0},
	"oasis": {"id": "oasis", "name": "Oasis", "xs_file": "oasis.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Oásis Central", "description": "Deserto árido ao redor de um grande oásis central rico em palmeiras e água.", "topography_type": "oasis", "sea_level": 0.0},
	"river nile": {"id": "river nile", "name": "River Nile", "xs_file": "river nile.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Rio Nilo", "description": "O grande Rio Nilo corta o deserto com margens férteis, travessias e ilhas de recursos.", "topography_type": "river_divide", "sea_level": 0.0},
	"savannah": {"id": "savannah", "name": "Savannah", "xs_file": "savannah.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Savana", "description": "Planícies abertas com abundância de caça (girafas, zebras, elefantes) e pouca madeira.", "topography_type": "open_plains", "sea_level": 0.0},
	"sea of worms": {"id": "sea of worms", "name": "Sea of Worms", "xs_file": "sea of worms.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Mar das Serpentes", "description": "Mares sinuosos e penínsulas estreitas que favorecem ataques surpresa.", "topography_type": "worm_sea", "sea_level": 0.0},
	"sudden death": {"id": "sudden death", "name": "Sudden Death", "xs_file": "sudden death.xs", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "", "tagline": "Morte Súbita", "description": "Cada jogador possui apenas uma Cidadela — perdê-la significa derrota imediata.", "topography_type": "open_plains", "sea_level": 0.0},
	"team migration": {"id": "team migration", "name": "Team Migration", "xs_file": "team migration.xs", "pantheon_division": "atlantean", "default_biome": "mediterranean", "icon": "", "tagline": "Migração", "description": "Ilhas iniciais pequenas com poucos recursos — migre cedo para o continente central.", "topography_type": "team_migration_sea", "sea_level": 0.0},
	"the unknown": {"id": "the unknown", "name": "The Unknown", "xs_file": "the unknown.xs", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "", "tagline": "O Desconhecido", "description": "Mapa totalmente aleatório (terra ou mar) com surpresas a cada nova partida.", "topography_type": "open_plains", "sea_level": 0.0},
	"tundra": {"id": "tundra", "name": "Tundra", "xs_file": "tundra.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Tundra Ártica", "description": "Planícies congeladas com bosques esparsos, caribus e grandes minas de ouro.", "topography_type": "open_plains", "sea_level": 0.5},
	"valley of kings": {"id": "valley of kings", "name": "Valley of Kings", "xs_file": "valley of kings.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Vale dos Reis", "description": "Vale desértico cercado por rochas, famoso pelas ricas minas de ouro nas bordas.", "topography_type": "canyon_divide", "sea_level": 0.0},
	"vinlandsaga": {"id": "vinlandsaga", "name": "Vinlandsaga", "xs_file": "vinlandsaga.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Vinlândia", "description": "Comece em ilhas frias e navegue até o continente fértil da Vinlândia.", "topography_type": "vinland_ice", "sea_level": 0.0},
	"watering hole": {"id": "watering hole", "name": "Watering Hole", "xs_file": "watering hole.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Bebedouro", "description": "Planície seca com vários poços d'água espalhados que concentram caça e palmeiras.", "topography_type": "watering_hole", "sea_level": 1.0},
}


static func get_default_preset_id() -> String:
	return "mediterranean"


static func get_preset(preset_id: String) -> Dictionary:
	return PRESETS.get(preset_id, PRESETS["mediterranean"])

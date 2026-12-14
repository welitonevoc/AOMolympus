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
	"acropolis": {"id": "acropolis", "name": "Acropolis", "xs_file": "acropolis.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Platôs Elevados", "description": "Cada jogador começa em um platô elevado com recursos iniciais. Fácil de defender no início, mas exige expansão para o vale."},
	"alfheim": {"id": "alfheim", "name": "Alfheim", "xs_file": "alfheim.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Florestas Nórdicas", "description": "Colinas arborizadas e clareiras ricas em caça e ouro, ideal para batalhas terrestres intensas."},
	"anatolia": {"id": "anatolia", "name": "Anatolia", "xs_file": "anatolia.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Dois Mares Laterais", "description": "Faixa central de terra flanqueada por dois mares ricos em pesca nas extremidades."},
	"archipelago": {"id": "archipelago", "name": "Archipelago", "xs_file": "archipelago.xs", "pantheon_division": "atlantean", "default_biome": "mediterranean", "icon": "", "tagline": "Arquipélago", "description": "Conjunto de ilhas conectadas por mares abertos — domínio naval e transportes são decisivos."},
	"erebus": {"id": "erebus", "name": "Erebus", "xs_file": "erebus.xs", "pantheon_division": "greek", "default_biome": "erebus_volcanic", "icon": "", "tagline": "Submundo de Hades", "description": "Terras vulcânicas sombrias do Tártaro com rios de lava e grandes jazidas de ouro."},
	"ghost lake": {"id": "ghost lake", "name": "Ghost Lake", "xs_file": "ghost lake.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Lago Congelado", "description": "Um vasto lago gelado no centro onde não é possível construir, cercado por terras férteis."},
	"highland": {"id": "highland", "name": "Highland", "xs_file": "highland.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Terras Altas & Rio", "description": "Um rio divide os jogadores com travessias estreitas (shallows) que se tornam pontos-chave de batalha."},
	"islands": {"id": "islands", "name": "Islands", "xs_file": "islands.xs", "pantheon_division": "atlantean", "default_biome": "mediterranean", "icon": "", "tagline": "Ilhas Isoladas", "description": "Cada jogador começa em sua própria ilha, exigindo frota de guerra e invasões anfíbias."},
	"jotunheim": {"id": "jotunheim", "name": "Jotunheim", "xs_file": "jotunheim.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Montanhas dos Gigantes", "description": "Cordilheiras intransponíveis com poucos desfiladeiros estreitos entre as bases."},
	"king of the hill": {"id": "king of the hill", "name": "King of the Hill", "xs_file": "king of the hill.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Rei da Colina", "description": "Dispute o Cofre da Abundância no centro do mapa para vencer."},
	"land unknown": {"id": "land unknown", "name": "Land Unknown", "xs_file": "land unknown.xs", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "", "tagline": "Terra Desconhecida", "description": "Mapa terrestre aleatório com bioma, relevo e recursos imprevisíveis a cada partida."},
	"marsh": {"id": "marsh", "name": "Marsh", "xs_file": "marsh.xs", "pantheon_division": "egyptian", "default_biome": "rainforest", "icon": "", "tagline": "Pântano", "description": "Terreno alagadiço repleto de árvores, fauna selvagem e passagens estreitas."},
	"mediterranean": {"id": "mediterranean", "name": "Mediterranean", "xs_file": "mediterranean.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Mar Mediterrâneo", "description": "Um grande mar central rico em peixes cercado por terra firme — combate naval e terrestre equilibrado."},
	"megaopolis": {"id": "megaopolis", "name": "Megaopolis", "xs_file": "megaopolis.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Megalópole", "description": "Mapa amplo com abundância de assentamentos neutros para rápida expansão."},
	"midgard": {"id": "midgard", "name": "Midgard", "xs_file": "midgard.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Mar de Midgard", "description": "Grande ilha central cercada por oceano congelado repleto de cardumes."},
	"nomad": {"id": "nomad", "name": "Nomad", "xs_file": "nomad.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Nômade", "description": "Comece sem Centro Urbano e escolha o melhor assentamento no mapa para erguer sua capital."},
	"oasis": {"id": "oasis", "name": "Oasis", "xs_file": "oasis.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Oásis Central", "description": "Deserto árido ao redor de um grande oásis central rico em palmeiras e água."},
	"river nile": {"id": "river nile", "name": "River Nile", "xs_file": "river nile.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Rio Nilo", "description": "O grande Rio Nilo corta o deserto com margens férteis, travessias e ilhas de recursos."},
	"savannah": {"id": "savannah", "name": "Savannah", "xs_file": "savannah.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Savana", "description": "Planícies abertas com abundância de caça (girafas, zebras, elefantes) e pouca madeira."},
	"sea of worms": {"id": "sea of worms", "name": "Sea of Worms", "xs_file": "sea of worms.xs", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "", "tagline": "Mar das Serpentes", "description": "Mares sinuosos e penínsulas estreitas que favorecem ataques surpresa."},
	"sudden death": {"id": "sudden death", "name": "Sudden Death", "xs_file": "sudden death.xs", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "", "tagline": "Morte Súbita", "description": "Cada jogador possui apenas uma Cidadela — perdê-la significa derrota imediata."},
	"team migration": {"id": "team migration", "name": "Team Migration", "xs_file": "team migration.xs", "pantheon_division": "atlantean", "default_biome": "mediterranean", "icon": "", "tagline": "Migração", "description": "Ilhas iniciais pequenas com poucos recursos — migre cedo para o continente central."},
	"the unknown": {"id": "the unknown", "name": "The Unknown", "xs_file": "the unknown.xs", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "", "tagline": "O Desconhecido", "description": "Mapa totalmente aleatório (terra ou mar) com surpresas a cada nova partida."},
	"tundra": {"id": "tundra", "name": "Tundra", "xs_file": "tundra.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Tundra Ártica", "description": "Planícies congeladas com bosques esparsos, caribus e grandes minas de ouro."},
	"valley of kings": {"id": "valley of kings", "name": "Valley of Kings", "xs_file": "valley of kings.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Vale dos Reis", "description": "Vale desértico cercado por rochas, famoso pelas ricas minas de ouro nas bordas."},
	"vinlandsaga": {"id": "vinlandsaga", "name": "Vinlandsaga", "xs_file": "vinlandsaga.xs", "pantheon_division": "norse", "default_biome": "nordic_tundra", "icon": "", "tagline": "Vinlândia", "description": "Comece em ilhas frias e navegue até o continente fértil da Vinlândia."},
	"watering hole": {"id": "watering hole", "name": "Watering Hole", "xs_file": "watering hole.xs", "pantheon_division": "egyptian", "default_biome": "nile_desert", "icon": "", "tagline": "Bebedouro", "description": "Planície seca com vários poços d'água espalhados que concentram caça e palmeiras."},
}


static func get_default_preset_id() -> String:
	return "mediterranean"


static func get_preset(preset_id: String) -> Dictionary:
	return PRESETS.get(preset_id, PRESETS["mediterranean"])

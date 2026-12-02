class_name OlympusRandomMapPresets
extends RefCounted
## Mapas Aleatórios Oficiais do Age of Mythology / The Titans (res://data/rm/*.xs).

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
	"the_tundra",
	"valley of kings",
	"vinlandsaga",
	"watering hole",
]

const PRESETS: Dictionary = {
	"acropolis": {"id": "acropolis", "name": "Acropolis", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "🏛️", "tagline": "Platôs Elevados", "description": "Em Acrópole, cada jogador começa em um pequeno platô com alguns recursos iniciais. Embora seja fácil construir muralhas na saída do platô, você precisará se aventurar além dele quando seus recursos iniciais acabarem."},
	"alfheim": {"id": "alfheim", "name": "Alfheim", "pantheon_division": "norse", "default_biome": "norse", "icon": "🌲", "tagline": "Florestas Nórdicas", "description": "Mapa oficial AoM (alfheim.xs)."},
	"anatolia": {"id": "anatolia", "name": "Anatolia", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "🌊", "tagline": "Dois Mares Laterais", "description": "Mapa oficial AoM (anatolia.xs)."},
	"archipelago": {"id": "archipelago", "name": "Archipelago", "pantheon_division": "atlantean", "default_biome": "atlantis", "icon": "🏝️", "tagline": "Arquipélago", "description": "Mapa oficial AoM (archipelago.xs)."},
	"erebus": {"id": "erebus", "name": "Erebus", "pantheon_division": "greek", "default_biome": "hades", "icon": "🌋", "tagline": "Submundo", "description": "Mapa oficial AoM (erebus.xs)."},
	"ghost lake": {"id": "ghost lake", "name": "Ghost Lake", "pantheon_division": "norse", "default_biome": "norse", "icon": "❄️", "tagline": "Lago Congelado", "description": "Mapa oficial AoM (ghost lake.xs)."},
	"highland": {"id": "highland", "name": "Highland", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "⛰️", "tagline": "Terras Altas & Rio", "description": "Mapa oficial AoM (highland.xs)."},
	"islands": {"id": "islands", "name": "Islands", "pantheon_division": "atlantean", "default_biome": "atlantis", "icon": "🏝️", "tagline": "Ilhas", "description": "Mapa oficial AoM (islands.xs)."},
	"jotunheim": {"id": "jotunheim", "name": "Jotunheim", "pantheon_division": "norse", "default_biome": "norse", "icon": "🏔️", "tagline": "Montanhas dos Gigantes", "description": "Mapa oficial AoM (jotunheim.xs)."},
	"king of the hill": {"id": "king of the hill", "name": "King of the Hill", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "👑", "tagline": "Rei da Colina", "description": "Mapa oficial AoM (king of the hill.xs)."},
	"land unknown": {"id": "land unknown", "name": "Land Unknown", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "❓", "tagline": "Terra Desconhecida", "description": "Mapa oficial AoM (land unknown.xs)."},
	"marsh": {"id": "marsh", "name": "Marsh", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "🌿", "tagline": "Pântano", "description": "Mapa oficial AoM (marsh.xs)."},
	"mediterranean": {"id": "mediterranean", "name": "Mediterranean", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "🌊", "tagline": "Mar Mediterrâneo", "description": "Mapa oficial AoM (mediterranean.xs)."},
	"megaopolis": {"id": "megaopolis", "name": "Megaopolis", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "🏙️", "tagline": "Megalópole", "description": "Mapa oficial AoM (megaopolis.xs)."},
	"midgard": {"id": "midgard", "name": "Midgard", "pantheon_division": "norse", "default_biome": "norse", "icon": "🛡️", "tagline": "Mar de Midgard", "description": "Mapa oficial AoM (midgard.xs)."},
	"nomad": {"id": "nomad", "name": "Nomad", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "⛺", "tagline": "Nômade", "description": "Mapa oficial AoM (nomad.xs)."},
	"oasis": {"id": "oasis", "name": "Oasis", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "🌴", "tagline": "Oásis Central", "description": "Mapa oficial AoM (oasis.xs)."},
	"river nile": {"id": "river nile", "name": "River Nile", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "🐊", "tagline": "Rio Nilo", "description": "Mapa oficial AoM (river nile.xs)."},
	"savannah": {"id": "savannah", "name": "Savannah", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "🦁", "tagline": "Savana", "description": "Mapa oficial AoM (savannah.xs)."},
	"sea of worms": {"id": "sea of worms", "name": "Sea of Worms", "pantheon_division": "greek", "default_biome": "mediterranean", "icon": "🌊", "tagline": "Mar das Serpentes", "description": "Mapa oficial AoM (sea of worms.xs)."},
	"sudden death": {"id": "sudden death", "name": "Sudden Death", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "💀", "tagline": "Morte Súbita", "description": "Mapa oficial AoM (sudden death.xs)."},
	"team migration": {"id": "team migration", "name": "Team Migration", "pantheon_division": "atlantean", "default_biome": "atlantis", "icon": "⛵", "tagline": "Migração", "description": "Mapa oficial AoM (team migration.xs)."},
	"the unknown": {"id": "the unknown", "name": "The Unknown", "pantheon_division": "all", "default_biome": "mediterranean", "icon": "❓", "tagline": "O Desconhecido", "description": "Mapa oficial AoM (the unknown.xs)."},
	"tundra": {"id": "tundra", "name": "Tundra", "pantheon_division": "norse", "default_biome": "norse", "icon": "❄️", "tagline": "Tundra", "description": "Mapa oficial AoM (tundra.xs)."},
	"the_tundra": {"id": "the_tundra", "name": "The Tundra 1.0", "pantheon_division": "norse", "default_biome": "norse", "icon": "🐺", "tagline": "Rio Ártico & Montanha de Ouro", "description": "Baseado em The Tundra.scx: rio central, fortaleza ao norte, costa ao sul e ouro no leste guardado por lobos."},
	"valley of kings": {"id": "valley of kings", "name": "Valley of Kings", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "🏜️", "tagline": "Vale dos Reis", "description": "Mapa oficial AoM (valley of kings.xs)."},
	"vinlandsaga": {"id": "vinlandsaga", "name": "Vinlandsaga", "pantheon_division": "norse", "default_biome": "norse", "icon": "⛵", "tagline": "Vinlândia", "description": "Mapa oficial AoM (vinlandsaga.xs)."},
	"watering hole": {"id": "watering hole", "name": "Watering Hole", "pantheon_division": "egyptian", "default_biome": "desert", "icon": "💧", "tagline": "Bebedouro", "description": "Mapa oficial AoM (watering hole.xs)."},
}

static func get_default_preset_id() -> String:
	return "acropolis"

static func get_preset(preset_id: String) -> Dictionary:
	return PRESETS.get(preset_id, PRESETS["acropolis"])

#!/usr/bin/env python3
import json
from pathlib import Path

with open('data/pipeline/anim_unit_mapping.json', 'r', encoding='utf-8') as f:
    mapping = json.load(f)

CULTURE_MAP = {'egyptian': 'Egyptian', 'egypt': 'Egyptian', 'greek': 'Greek', 'grecian': 'Greek', 'norse': 'Norse', 'nordic': 'Norse', 'atlantean': 'Atlantean', 'atlant': 'Atlantean'}
PANTHEON_MAP = {'Egyptian': 'egyptian', 'Greek': 'greek', 'Norse': 'norse', 'Atlantean': 'atlantean'}
LOOP_ANIMS = {'Idle', 'Walk', 'Run', 'carry', 'Bored', 'bored', 'Swim', 'Fly', 'Hover'}
ANIM_EVENTS = {'GatherChop': {'event': 'chop_hit', 'sound': 'GatherChop'}, 'GatherMine': {'event': 'mine_hit', 'sound': 'GatherMine'}, 'GatherFarm': {'event': 'farm_hit', 'sound': 'GatherFarm'}, 'GatherHunt': {'event': 'hunt_hit', 'sound': 'GatherHunt'}, 'Gatherbush': {'event': 'bush_hit', 'sound': 'Gatherbush'}, 'GatherFish': {'event': 'fish_hit', 'sound': 'GatherFish'}, 'Build': {'event': 'build_hit', 'sound': 'Build'}, 'Attack': {'event': 'attack_hit', 'sound': 'Attack'}, 'RangedAttack': {'event': 'ranged_hit', 'sound': 'RangedAttack'}, 'Death': {'event': 'death', 'sound': 'Death'}, 'Birth': {'event': 'birth', 'sound': 'Birth'}}

# Construir mapa: unit_folder_name -> culture baseado em pastas reais em models/civilizations/
models_root = Path('models/civilizations')
FOLDER_TO_CULTURE = {}
for pantheon_folder in models_root.iterdir():
    if not pantheon_folder.is_dir() or pantheon_folder.name.startswith('_') or pantheon_folder.name.startswith('.') or pantheon_folder.name in ['shared', 'aztec', 'chinese', 'roman']:
        continue
    culture = None
    if pantheon_folder.name == 'greek': culture = 'Greek'
    elif pantheon_folder.name == 'egyptian': culture = 'Egyptian'
    elif pantheon_folder.name == 'norse': culture = 'Norse'
    elif pantheon_folder.name == 'atlantean': culture = 'Atlantean'
    if culture:
        for unit_folder in pantheon_folder.iterdir():
            if unit_folder.is_dir() and not unit_folder.name.startswith('.'):
                FOLDER_TO_CULTURE[unit_folder.name.lower()] = culture
                for suf in ['_greek', '_egyptian', '_norse', '_atlantean']:
                    if unit_folder.name.lower().endswith(suf):
                        FOLDER_TO_CULTURE[unit_folder.name.lower()[: -len(suf)]] = culture

def guess_culture(unit_name, cultures_list):
    if cultures_list:
        for c in cultures_list:
            for k, v in CULTURE_MAP.items():
                if k in c.lower(): return v
    # Match direto contra pastas reais em models/civilizations/
    name_lower = unit_name.lower()
    if name_lower in FOLDER_TO_CULTURE: return FOLDER_TO_CULTURE[name_lower]
    for suf in ['_greek', '_egyptian', '_norse', '_atlantean']:
        if name_lower.endswith(suf):
            base = name_lower[: -len(suf)]
            if base in FOLDER_TO_CULTURE: return FOLDER_TO_CULTURE[base]
    # Match parcial: nome da unidade contido no nome da pasta (ex: ajax em ajax_greek)
    for folder_name, culture in FOLDER_TO_CULTURE.items():
        if name_lower in folder_name or folder_name in name_lower:
            return culture
    # Tentar inferir por prefixo do nome (ordem importa: mais específico primeiro)
    
    # Prefixos de cultura conhecidos
    if name_lower.startswith(('egyptian_', 'egypt_', 'egyptian', 'amnu', 'amnus', 'ahhotep', 'amnus_guard', 'apep_colossal', 'armored_elephant', 'avatar_isis', 'avatar_ra', 'avatar_set', 'avenger', 'axeman', 'camelry', 'caravan_egyptian', 'catapult', 'catapult_shot', 'chariot_archer', 'charon_ferry', 'djoser', 'drowned_man', 'embalmed', 'famine', 'guardian', 'hathor', 'horus', 'hotep', 'isis', 'merc', 'mummy', 'necropolis', 'obelisk', 'osiris', 'pharaoh', 'priest', 'ptah', 'ra', 'roc', 'scarab', 'seth', 'shaba', 'sethos', 'setna', 'shaba_ka', 'sling', 'sphinx', 'spear', 'tutankhamun', 'tye', 'wadjet', 'war_chariot', 'war_elephant', 'water_lilly')):
        return 'Egyptian'
    if name_lower.startswith(('greek_', 'greece_', 'hellen', 'achilles', 'agamemnon', 'agrianian', 'ajax', 'amazon', 'ankara', 'archer_zeus', 'arkantos', 'aspen_tree', 'athena', 'avatar_hades', 'avatar_poseidon', 'avatar_zeus', 'bramble', 'caravan_greek', 'carcinos', 'cataphract', 'centaur', 'charon', 'chimera', 'chiron', 'cidade', 'cinematic', 'circe', 'colossus', 'contarius', 'crossbowman', 'cyclops', 'cypress', 'dryad', 'einheriar', 'eitri', 'fury', 'greek', 'hades', 'hecatonchires', 'helepolis', 'heracles', 'hippikon', 'hippocampus', 'hoplite', 'hydra', 'inferno', 'iota', 'jason', 'kreios', 'lampades', 'lancer', 'lemurian', 'lyceus', 'manticore', 'medusa', 'melagius', 'minotaur', 'myrmidon', 'nemean', 'odysseus', 'orion', 'orthos', 'peltast', 'pegasus', 'perseus', 'petrobolos', 'phalanx', 'philoctetes', 'phobos', 'piers', 'pirate', 'poseidon', 'prometheus', 'proteus', 'pyramid', 'pythagoras', 'satyr', 'scylla', 'sea', 'sentinel', 'shade', 'shipwreck', 'siege_ship_greek', 'spartan', 'statue', 'stymph', 'swordman', 'tarkus', 'teleon', 'theban', 'theocrat', 'titan', 'toxotes', 'transport_ship_greek', 'trident', 'trireme', 'trojan', 'turna', 'underworld', 'villager_greek', 'weapons', 'zethos', 'zeus')):
        return 'Greek'
    if name_lower.startswith(('norse_', 'nordic_', 'viking_', 'akimbo', 'alfar', 'angrim', 'archer_bogsveigir', 'avatar_loki', 'avatar_odin', 'avatar_thor', 'axe', 'ballista', 'battle_boar', 'bjorn', 'bramble_stem', 'brokk', 'caravan_norse', 'dwarf', 'einheriar', 'eitri', 'female', 'fenris', 'fire_giant', 'frost', 'flaming_footprint', 'folstag', 'gold_mine_dwarven', 'harald', 'hero_brun', 'hersir', 'huldra', 'huldra', 'huscarl', 'ice', 'jormund', 'kvasir', 'loki', 'longhouse', 'mimir', 'nidhogg', 'norse', 'odin', 'olaf', 'ork', 'raid', 'ragnarok', 'raiding', 'raven', 'reginleif', 'rock', 'runestone', 'siege_ship_norse', 'skarde', 'skraeling', 'statue_valkyrie', 'thor', 'throwing_axeman', 'troll', 'tunnel', 'ulf', 'ulfsark', 'valkyrie', 'vibald', 'villager_norse', 'well_of_urd', 'wolf', 'yggdrasil')):
        return 'Norse'
    if name_lower.startswith(('atlantean_', 'atlant_', 'ajax_frost', 'ajax_older', 'amanra_older', 'archer_atlantean', 'argus', 'automaton', 'avatar_gaia', 'avatar_kronos', 'avatar_ouranos', 'ball_of_fire_prometheus', 'behemoth', 'bireme', 'bolder_rolling', 'caravan_atlantean', 'chieroballista', 'cidade', 'dryad', 'fendrel', 'fire_ship_atlantean', 'fire_siphon', 'fishing_ship_atlantean', 'flying_medic', 'forkboy', 'gaia_pool', 'heka', 'hesperides', 'javelin_cavalry', 'kastor', 'krios', 'kronny', 'lampades', 'lancer', 'man_o_war', 'murmillo', 'nereid', 'odins_tower', 'olympus', 'oracle', 'orichalcum', 'ouranos', 'promethean', 'royal_guard', 'satyr', 'servant', 'siege_onager', 'siege_ship_atlantean', 'spider', 'statue_of_automaton', 'stymph', 'summoning_tree', 'swordsman', 'tambal', 'tartarian', 'titan_atlantean', 'transport_ship_atlantean', 'trident_soldier', 'turna', 'villager_atlantean', 'volcano', 'vortex')):
        return 'Atlantean'
    
    # Fallback: verificar se contém indicadores no meio do nome
    if '_egyptian' in name_lower or '_egypt' in name_lower: return 'Egyptian'
    if '_greek' in name_lower or '_greece' in name_lower: return 'Greek'
    if '_norse' in name_lower or '_nordic' in name_lower: return 'Norse'
    if '_atlantean' in name_lower or '_atlant' in name_lower: return 'Atlantean'
    
    return 'Unknown'

def normalize_anim_name(name):
    known = {'Idle', 'Walk', 'Run', 'Attack', 'Death', 'Birth', 'Bored', 'Build', 'GatherChop', 'GatherMine', 'GatherFarm', 'GatherHunt', 'Gatherbush', 'GatherFish', 'RangedAttack', 'RangedWalkAttack', 'Pray', 'carry', 'flail', 'Flail', 'Pickup', 'Gore', 'Cinematic', 'Heal', 'Recover', 'Charging', 'walkAttack', 'JumpFly', 'JumpLand', 'JumpTakeoff', 'TeleportIn', 'TeleportOut', 'Throw', 'WhirlwindAttack', 'FreezeAttack', 'CastAttack', 'Convert', 'Empower', 'Eat', 'Swim', 'Fly', 'Hover'}
    return name if name in known else name.capitalize()

def is_loop_anim(name): return name in LOOP_ANIMS
def get_anim_event(name): return ANIM_EVENTS.get(name, {})

def extract_socket_from_connections(connections, define_name):
    for c in connections:
        if c['define'].lower() == define_name.lower(): return c['socket']
    return 'RightHand'

def process_unit(unit_key, unit_data):
    version = 'Titans' if 'Titans' in unit_data['versions'] else 'EE'
    info = unit_data['versions'][version]
    culture = guess_culture(unit_key, info.get('cultures', []))
    pantheon = PANTHEON_MAP.get(culture, culture.lower())
    animations = []
    for anim in info.get('animations', []):
        norm_name = normalize_anim_name(anim)
        anim_data = {'name': norm_name, 'loop': is_loop_anim(norm_name)}
        event_info = get_anim_event(norm_name)
        if event_info: anim_data.update(event_info)
        animations.append(anim_data)
    defines = {}
    for dname, dinfo in info.get('defines', {}).items():
        if not dinfo.get('visuals'): continue
        socket = extract_socket_from_connections(info.get('connections', []), dname)
        define_entry = {'visuals': dinfo['visuals'], 'socket': socket}
        for logic in dinfo.get('logic', []):
            if logic['type'] == 'TechLogic': define_entry['tech_logic'] = logic['value']
            elif logic['type'] == 'CarryTypeLogic': define_entry['carry_type_logic'] = logic['value']
            elif logic['type'] == 'TargetLogic': define_entry['target_logic'] = logic['value']
        defines[dname] = define_entry
    connections = []
    seen = set()
    for c in info.get('connections', []):
        key = (c['socket'], c['define'])
        if key not in seen:
            seen.add(key)
            connections.append({'socket': c['socket'], 'define': c['define']})
    # Model refs: visuals que parecem ser referências de modelo (contém _A, _B, Idle, Walk, Attack, Death, Carry, etc.)
    model_keywords = ['_A', '_B', '_C', 'Idle', 'Walk', 'Attack', 'Death', 'Carry', 'Run', 'Build', 'Gather', 'Chop', 'Mine', 'Farm', 'Hunt', 'Bush', 'Fish', 'Male', 'Female']
    model_refs = [v for v in info.get('visuals', []) if any(kw in v for kw in model_keywords)][:10]
    footprint = next((d for d in info.get('defines', {}) if 'footprint' in d.lower()), None)
    return {'unit_id': unit_key, 'display_name': unit_key.replace('_', ' ').title(), 'pantheon': pantheon, 'culture': culture, 'anim_file': unit_data.get('source_file', '').replace('\\\\', '/'), 'source': version, 'model_refs': model_refs, 'animations': animations, 'defines': defines, 'connections': connections, 'imports': info.get('imports', []), 'cultures': info.get('cultures', []), 'footprint': footprint}

pipeline_lookup = {}
for unit_key, unit_data in mapping.items():
    try: pipeline_lookup[unit_key] = process_unit(unit_key, unit_data)
    except Exception as e: print(f'Erro {unit_key}: {e}')

with open('data/pipeline/unit_pipeline_lookup.json', 'w', encoding='utf-8') as f:
    json.dump(pipeline_lookup, f, indent=2, ensure_ascii=False)

print(f'Pipeline: {len(pipeline_lookup)} unidades')
total_anims = sum(len(u['animations']) for u in pipeline_lookup.values())
total_defines = sum(len(u['defines']) for u in pipeline_lookup.values())
print(f'Total anims: {total_anims}, Total defines: {total_defines}')
print(json.dumps(pipeline_lookup.get('villager_greek', {}), indent=2, ensure_ascii=False)[:3000])
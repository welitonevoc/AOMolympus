#!/usr/bin/env python3
"""Reduz cultures 'Unknown' inferindo por nome (edifícios, efeitos, natureza sem pasta)."""
import json
from pathlib import Path
from collections import Counter

pipeline_path = Path('data/pipeline/unit_pipeline_lookup.json')

with open(pipeline_path, 'r', encoding='utf-8') as f:
    pipeline = json.load(f)

# Regras de inferência por nome -> cultura
NAME_TO_CULTURE = {
    # Egipcio
    'anubite': 'Egyptian', 'ape_of_set': 'Egyptian', 'apep': 'Egyptian', 'baboon': 'Egyptian',
    'bandit_migdol': 'Egyptian', 'migdol': 'Egyptian', 'obelisk': 'Egyptian', 'pharaoh': 'Egyptian',
    'priest': 'Egyptian', 'sphinx': 'Egyptian', 'mummy': 'Egyptian', 'scarab': 'Egyptian',
    'osiris': 'Egyptian', 'isis': 'Egyptian', 'ra': 'Egyptian', 'set': 'Egyptian', 'seth': 'Egyptian',
    'horus': 'Egyptian', 'hathor': 'Egyptian', 'ptah': 'Egyptian', 'anubis': 'Egyptian',
    'bastet': 'Egyptian', 'sobek': 'Egyptian', 'apep_colossal': 'Egyptian', 'ahhotep': 'Egyptian',
    'amnu': 'Egyptian', 'amnus_guard': 'Egyptian', 'djoser': 'Egyptian', 'neheb': 'Egyptian',
    'setna': 'Egyptian', 'shaba': 'Egyptian', 'shaba_ka': 'Egyptian', 'sethos': 'Egyptian',
    'tutankhamun': 'Egyptian', 'armored_elephant': 'Egyptian', 'dwarf_elephant': 'Egyptian',
    'nubian_archer': 'Egyptian', 'nubian_warrior': 'Egyptian', 'infantry_khopesh': 'Egyptian',
    'general_imothep': 'Egyptian', 'hero_osiris_falcon': 'Egyptian', 'corrupted_son_of_osiris': 'Egyptian',
    'avatar_ra': 'Egyptian', 'avatar_isis': 'Egyptian', 'avatar_set': 'Egyptian',
    'hero_amanra_queen': 'Egyptian', 'camelry': 'Egyptian', 'war_elephant': 'Egyptian',
    'catapult': 'Egyptian', 'chariot_archer': 'Egyptian', 'war_chariot': 'Egyptian',
    'sling': 'Egyptian', 'spear': 'Egyptian', 'axeman': 'Egyptian',
    # Grego
    'atlantis_tile': 'Greek', 'atlantis_tile_dead': 'Greek', 'atlantis_wall_connector': 'Greek',
    'atlantis_wall_long': 'Greek', 'atlantis_wall_short': 'Greek', 'atlantis': 'Greek',
    'cyclops': 'Greek', 'centaur': 'Greek', 'chimera': 'Greek', 'medusa': 'Greek',
    'minotaur': 'Greek', 'pegasus': 'Greek', 'hydra': 'Greek', 'griffin': 'Greek',
    'gorgon': 'Greek', 'satyr': 'Greek', 'dryad': 'Greek', 'nereid': 'Greek',
    'chiron': 'Greek', 'heracles': 'Greek', 'achilles': 'Greek', 'theseus': 'Greek',
    'perseus': 'Greek', 'jason': 'Greek', 'odysseus': 'Greek', 'bellerophon': 'Greek',
    'atlas': 'Greek', 'prometheus': 'Greek', 'arkantos': 'Greek', 'ajax': 'Greek',
    'hoplite': 'Greek', 'toxotes': 'Greek', 'prodromos': 'Greek', 'hetairoi': 'Greek',
    'hippikon': 'Greek', 'contarius': 'Greek', 'myrmidon': 'Greek', 'swordsman': 'Greek',
    'peltast': 'Greek', 'phalanx': 'Greek', 'spinther': 'Greek', 'agrianian': 'Greek',
    'theban': 'Greek', 'spartan': 'Greek', 'hoplite': 'Greek',
    # Norse
    'bear': 'Norse', 'wolf': 'Norse', 'boar': 'Norse', 'caribou': 'Norse', 'rhinoceros': 'Norse',
    'aurochs': 'Norse', 'battle_boar': 'Norse', 'frost_giant': 'Norse', 'fire_giant': 'Norse',
    'troll': 'Norse', 'fenris': 'Norse', 'nidhogg': 'Norse', 'jormund': 'Norse',
    'valkyrie': 'Norse', 'ulfsark': 'Norse', 'hersir': 'Norse', 'bondi': 'Norse',
    'huscarl': 'Norse', 'throwing_axeman': 'Norse', 'longboat': 'Norse',
    'odin': 'Norse', 'thor': 'Norse', 'loki': 'Norse', 'freya': 'Norse',
    'ragnarok': 'Norse', 'fimbulwinter': 'Norse',
    # Atlantean
    'automaton': 'Atlantean', 'behemoth': 'Atlantean', 'promethean': 'Atlantean',
    'argus': 'Atlantean', 'murmillo': 'Atlantean', 'lampades': 'Atlantean',
    'oracle': 'Atlantean', 'kastor': 'Atlantean', 'krios': 'Atlantean',
    'kronny': 'Atlantean', 'titan_atlantean': 'Atlantean', 'atlantean_titan': 'Atlantean',
    'fire_siphon': 'Atlantean', 'man_o_war': 'Atlantean', 'siege_onager': 'Atlantean',
}

# Regras por sufixo/palavra-chave
SUFFIX_TO_CULTURE = {
    '_egyptian': 'Egyptian', '_greek': 'Greek', '_norse': 'Norse', '_atlantean': 'Atlantean',
    '_egypt': 'Egyptian', '_greece': 'Greek', '_nordic': 'Norse', '_atlant': 'Atlantean',
    'building_e_': 'Egyptian',  # e = egyptian prefix in building names
}

# Regras adicionais por palavra-chave no nome
KEYWORD_TO_CULTURE = {
    # Egipcio
    'migdol': 'Egyptian', 'obelisk': 'Egyptian', 'pharaoh': 'Egyptian', 'sphinx': 'Egyptian',
    'scarab': 'Egyptian', 'osiris': 'Egyptian', 'isis': 'Egyptian', 'anubis': 'Egyptian',
    'bastet': 'Egyptian', 'sobek': 'Egyptian', 'baboon': 'Egyptian', 'camelry': 'Egyptian',
    'war_elephant': 'Egyptian', 'excavation': 'Egyptian', 'dig_pile': 'Egyptian',
    # Grego
    'academy': 'Greek', 'atlantis': 'Greek', 'fancy_gate': 'Greek', 'fancy_wall': 'Greek',
    'ferryman': 'Greek', 'golden_fleece': 'Greek',
    # Norse
    'dwarven': 'Norse', 'dwarf': 'Norse', 'elk': 'Norse', 'floating_ice': 'Norse',
    'avalanche': 'Norse',
    # Natureza/genérico - sem cultura específica (deixar Unknown)
}

fixed = 0
still_unknown = 0

for unit_id, data in pipeline.items():
    if data['culture'] != 'Unknown':
        continue
    
    name_lower = unit_id.lower()
    matched = False
    
    # 1. Match exato por nome
    if name_lower in NAME_TO_CULTURE:
        culture = NAME_TO_CULTURE[name_lower]
        data['culture'] = culture
        data['pantheon'] = culture.lower()
        fixed += 1
        matched = True
    
    if matched:
        continue
    
    # 2. Match por sufixo
    for suf, culture in SUFFIX_TO_CULTURE.items():
        if name_lower.endswith(suf):
            data['culture'] = culture
            data['pantheon'] = culture.lower()
            fixed += 1
            matched = True
            break
    
    if matched:
        continue
    
    # 3. Match por prefixo building_e_ (egípcio)
    for prefix, culture in SUFFIX_TO_CULTURE.items():
        if name_lower.startswith(prefix):
            data['culture'] = culture
            data['pantheon'] = culture.lower()
            fixed += 1
            matched = True
            break
    
    if matched:
        continue
    
    # 4. Match por palavra-chave no nome (NAME_TO_CULTURE)
    for key, culture in NAME_TO_CULTURE.items():
        if key in name_lower:
            data['culture'] = culture
            data['pantheon'] = culture.lower()
            fixed += 1
            matched = True
            break
    
    if matched:
        continue
    
    # 5. Match por palavra-chave adicional (KEYWORD_TO_CULTURE)
    for key, culture in KEYWORD_TO_CULTURE.items():
        if key in name_lower:
            data['culture'] = culture
            data['pantheon'] = culture.lower()
            fixed += 1
            matched = True
            break
    
    if not matched:
        still_unknown += 1

with open(pipeline_path, 'w', encoding='utf-8') as f:
    json.dump(pipeline, f, indent=2, ensure_ascii=False)

print(f"Fixed: {fixed}")
print(f"Still Unknown: {still_unknown}")
print(Counter(v['culture'] for v in pipeline.values()))
import os
import re
import json
from pathlib import Path

def parse_anim_file(filepath):
    '''Parse um _anim.txt e extrai animações, defines (hotspots/attachments), cultures, visuals.'''
    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    
    # 1. Animações: anim <Nome>
    animations = re.findall(r'^anim\s+(\S+)', content, re.MULTILINE)
    
    # 2. Defines (hotspots/attachments): define <nome> { ... }
    # Captura o nome do define e seus hotspots internos
    defines = {}
    define_blocks = re.findall(r'define\s+(\w+)\s*{([^}]+)}', content, re.DOTALL)
    for define_name, block in define_blocks:
        # Hotspots dentro do define: set hotspot { version { Visual ... } }
        hotspots_in_define = re.findall(r'set\s+hotspot\s*{([^}]+)}', block, re.DOTALL)
        visuals_in_define = []
        for hs in hotspots_in_define:
            vis = re.findall(r'Visual\s+([^\n{}]+)', hs)
            visuals_in_define.extend([v.strip() for v in vis])
        # TechLogic / CarryTypeLogic / TargetLogic
        tech_logic = re.findall(r'(TechLogic|CarryTypeLogic|TargetLogic)\s+([^\n{}]+)', block)
        defines[define_name] = {
            'visuals': list(set(visuals_in_define)),
            'logic': [{'type': t, 'value': v.strip()} for t, v in tech_logic]
        }
    
    # 3. CultureLogic (no nível raiz ou dentro de animações)
    cultures = re.findall(r'CultureLogic\s+([\w/]+)', content)
    
    # 4. Visual references (no nível raiz)
    visuals = re.findall(r'Visual\s+([^\n{}]+)', content)
    
    # 5. Connections em animações: connect <socket> <define> hotspot
    connections = re.findall(r'connect\s+(\S+)\s+(\S+)\s+hotspot', content)
    
    # 6. Imports
    imports = re.findall(r'import\s+([^\n]+)', content)
    
    return {
        'animations': sorted(list(set(animations))),
        'defines': defines,  # dict com visuals e logic
        'cultures': sorted(list(set(cultures))),
        'visuals': sorted(list(set([v.strip() for v in visuals]))),
        'connections': [{'socket': s, 'define': d} for s, d in connections],
        'imports': [i.strip() for i in imports]
    }

# Processar anim (EE) e anim2 (Titans)
anim_dir = Path('extraido/anim')
anim2_dir = Path('extraido/anim2')

mapping = {}

for folder, version in [(anim_dir, 'EE'), (anim2_dir, 'Titans')]:
    for file in folder.glob('*_anim.txt'):
        if file.name.startswith('!'):
            continue
        # Normalizar nome: remover _anim.txt, substituir espaços por _
        unit_name = file.stem.replace('_anim', '').replace(' ', '_').lower()
        try:
            parsed = parse_anim_file(file)
            if unit_name not in mapping:
                mapping[unit_name] = {'versions': {}}
            mapping[unit_name]['versions'][version] = parsed
            mapping[unit_name]['source_file'] = str(file)
        except Exception as e:
            print(f'Erro em {file}: {e}')

# Salvar JSON
with open('data/pipeline/anim_unit_mapping.json', 'w', encoding='utf-8') as f:
    json.dump(mapping, f, indent=2, ensure_ascii=False)

print(f'Total unidades mapeadas: {len(mapping)}')
print('Salvo em data/pipeline/anim_unit_mapping.json')

# Mostrar alguns exemplos detalhados
for i, (unit, data) in enumerate(list(mapping.items())[:10]):
    print(f'\n=== {unit} ===')
    for ver, info in data['versions'].items():
        print(f'  {ver}:')
        print(f'    animations ({len(info["animations"])}): {info["animations"][:15]}')
        print(f'    defines ({len(info["defines"])}): {list(info["defines"].keys())[:15]}')
        for dname, dinfo in list(info['defines'].items())[:5]:
            if dinfo['visuals']:
                print(f'      {dname}: visuals={dinfo["visuals"][:3]}')
            if dinfo['logic']:
                print(f'      {dname}: logic={dinfo["logic"]}')
        if info['cultures']:
            print(f'    cultures: {info["cultures"]}')
        if info['connections']:
            print(f'    connections: {info["connections"][:5]}')
        if info['imports']:
            print(f'    imports: {info["imports"][:5]}')
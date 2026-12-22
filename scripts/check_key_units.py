import json

with open('data/pipeline/anim_unit_mapping.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

# Ver cyclops
for key in data:
    if 'cyclops' in key:
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations: {info["animations"]}')
            print(f'    defines: {list(info["defines"].keys())}')
            if info['connections']:
                print(f'    connections: {info["connections"][:10]}')
        break

# Ver titan
for key in data:
    if key == 'titan':
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations: {info["animations"]}')
            print(f'    defines: {list(info["defines"].keys())}')
        break

# Ver promethean
for key in data:
    if 'promethean' in key and 'small' not in key:
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations: {info["animations"]}')
            print(f'    defines: {list(info["defines"].keys())}')
        break

# Ver automaton
for key in data:
    if 'automaton' in key and 'spc' not in key:
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations: {info["animations"]}')
            print(f'    defines: {list(info["defines"].keys())}')
        break

# Ver arkantos god
for key in data:
    if 'arkantos_god' in key:
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations: {info["animations"]}')
            print(f'    defines: {list(info["defines"].keys())}')
        break

# Ver atlantean villager
for key in data:
    if 'villager_atlantean' in key and 'hero' not in key:
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations: {info["animations"]}')
            print(f'    defines: {list(info["defines"].keys())}')
        break
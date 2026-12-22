import json

with open('data/pipeline/anim_unit_mapping.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

# Ver villager greek
for key in data:
    if 'villager' in key and 'greek' in key:
        print(f'=== {key} ===')
        for ver, info in data[key]['versions'].items():
            print(f'  {ver}:')
            print(f'    animations ({len(info["animations"])}): {info["animations"]}')
            print(f'    defines ({len(info["defines"])}): {list(info["defines"].keys())}')
            for dname, dinfo in info['defines'].items():
                if dinfo['visuals']:
                    print(f'      {dname}: visuals={dinfo["visuals"][:5]}')
                if dinfo['logic']:
                    print(f'      {dname}: logic={dinfo["logic"]}')
            if info['connections']:
                print(f'    connections: {info["connections"][:10]}')
            if info['imports']:
                print(f'    imports: {info["imports"]}')
        break

# Estatísticas gerais
print(f'\nTotal units: {len(data)}')
units_with_anims = sum(1 for u in data.values() if any(v['animations'] for v in u['versions'].values()))
units_with_defines = sum(1 for u in data.values() if any(v['defines'] for v in u['versions'].values()))
print(f'Units with animations: {units_with_anims}')
print(f'Units with defines: {units_with_defines}')

# Contar animações únicas totais
all_anims = set()
for u in data.values():
    for v in u['versions'].values():
        all_anims.update(v['animations'])
print(f'Unique animation names: {len(all_anims)}')
print(f'Animation names: {sorted(all_anims)}')

# Contar defines únicos
all_defines = set()
for u in data.values():
    for v in u['versions'].values():
        all_defines.update(v['defines'].keys())
print(f'\nUnique define names: {len(all_defines)}')
print(f'Define names: {sorted(all_defines)}')

# Contar connections únicos
all_conns = set()
for u in data.values():
    for v in u['versions'].values():
        for c in v['connections']:
            all_conns.add((c['socket'], c['define']))
print(f'\nUnique socket->define connections: {len(all_conns)}')
for s, d in sorted(all_conns)[:30]:
    print(f'  {s} -> {d}')
import json

f = open('data/pipeline/anim_unit_mapping.json', 'r', encoding='utf-8')
raw = json.load(f)
f.close()

info = raw['villager_greek']['versions']['Titans']
for dname, dinfo in info['defines'].items():
    print(f'{dname}: visuals={dinfo["visuals"]}')

# Testar o extract_socket
connections = info['connections']
for c in connections[:5]:
    print(f"  conn: {c['socket']} -> {c['define']}")

def extract_socket_from_connections(connections, define_name):
    for c in connections:
        if c['define'].lower() == define_name.lower():
            return c['socket']
    return 'RightHand'

for dname in info['defines']:
    sock = extract_socket_from_connections(connections, dname)
    print(f'  {dname} -> socket: {sock}')
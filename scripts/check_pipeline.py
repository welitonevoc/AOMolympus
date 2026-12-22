import json

with open('data/pipeline/unit_pipeline_lookup.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

for key in ['cyclops', 'titan', 'automaton', 'arkantos_god', 'villager_atlantean', 'promethean', 'ajax', 'amanra']:
    if key in data:
        u = data[key]
        print(f'=== {key} ===')
        print(f'  culture: {u["culture"]}, pantheon: {u["pantheon"]}, source: {u["source"]}')
        print(f'  anims: {[a["name"] for a in u["animations"]]}')
        print(f'  defines: {list(u["defines"].keys())}')
        print(f'  model_refs: {u["model_refs"][:5]}')
        print()
#!/usr/bin/env python3
"""Gera manifest.json para as 86 pastas órfãs em models/civilizations/"""
import json
from pathlib import Path

models_root = Path('models/civilizations')
pipeline_path = Path('data/pipeline/unit_pipeline_lookup.json')

with open(pipeline_path, 'r', encoding='utf-8') as f:
    pipeline = json.load(f)

# Índice: unit_id (lower) -> dados do pipeline
pipeline_index = {}
for uid, data in pipeline.items():
    pipeline_index[uid.lower()] = data

default_sockets = ["ATTACHPOINT", "LEFTHAND", "RIGHTHAND", "TOPOFHEAD",
                   "FRONTCHEST", "BACKCHEST", "FRONTABDOMEN", "LEFTFOOT",
                   "RIGHTFOOT", "LEFTFOREARM", "RIGHTFOREARM", "HITPOINTBAR"]
default_anims = {"idle": "animations/idle.glb", "attack": "animations/attack.glb",
                 "death": "animations/death.glb", "walk": "animations/walk.glb"}

generated = 0
skipped = 0
no_data = 0

for pantheon_folder in models_root.iterdir():
    if not pantheon_folder.is_dir() or pantheon_folder.name.startswith('_'):
        continue
    pantheon = pantheon_folder.name
    if pantheon not in ['greek', 'egyptian', 'norse', 'atlantean']:
        continue

    for unit_folder in pantheon_folder.iterdir():
        if not unit_folder.is_dir() or unit_folder.name.startswith('.'):
            continue

        manifest_path = unit_folder / 'manifest.json'
        if manifest_path.exists():
            skipped += 1
            continue

        unit_name = unit_folder.name.lower()
        pdata = pipeline_index.get(unit_name)

        if pdata:
            # Dados do pipeline
            anim_file = pdata.get('anim_file', '')
            source_anim = Path(anim_file).name if anim_file else f'{unit_name}_anim.txt'
            if not source_anim.endswith('.txt'):
                source_anim = f'{unit_name}_anim.txt'

            sockets = default_sockets
            if pdata.get('connections'):
                sockets = list(dict.fromkeys([c['socket'] for c in pdata['connections']] + default_sockets))[:12]

            animations = {}
            for a in pdata.get('animations', []):
                nm = a['name'].lower()
                animations[nm] = f'animations/{nm}.glb'
            if not animations:
                animations = default_anims

            textures = []
            for dname, dinfo in pdata.get('defines', {}).items():
                for v in dinfo.get('visuals', []):
                    if '.' not in v:
                        textures.append(v)

            manifest = {
                "unit": unit_name,
                "civ": pantheon,
                "category": "unidades",
                "source_anim_txt": source_anim,
                "base": f"{unit_name}_base.glb",
                "sockets": sockets,
                "animations": animations,
                "accessories": {},
                "textures": textures[:10]
            }
        else:
            # Sem dados no pipeline — manifest mínimo
            manifest = {
                "unit": unit_name,
                "civ": pantheon,
                "category": "unidades",
                "source_anim_txt": f"{unit_name}_anim.txt",
                "base": f"{unit_name}_base.glb",
                "sockets": default_sockets,
                "animations": default_anims,
                "accessories": {},
                "textures": []
            }
            no_data += 1

        with open(manifest_path, 'w', encoding='utf-8') as f:
            json.dump(manifest, f, indent=2, ensure_ascii=False)
        generated += 1

print(f"Manifests gerados: {generated}")
print(f"Já existiam (pulos): {skipped}")
print(f"Sem dados no pipeline (manifest mínimo): {no_data}")
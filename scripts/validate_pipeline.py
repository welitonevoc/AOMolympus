#!/usr/bin/env python3
"""
Validação do pipeline de animações:
- Unidades no data/pipeline/unit_pipeline_lookup.json sem pasta em models/civilizations/
- Pastas em models/civilizations/ sem entrada no JSON
- Verifica manifest.json se existe
"""
import json
import os
from pathlib import Path

# Carregar pipeline lookup
with open('data/pipeline/unit_pipeline_lookup.json', 'r', encoding='utf-8') as f:
    pipeline = json.load(f)

# Mapear pantheon do JSON -> pasta real
PANTHEON_FOLDER_MAP = {
    'greek': 'greek',
    'egyptian': 'egyptian',
    'norse': 'norse',
    'atlantean': 'atlantean',
    'unknown': None,
}

models_root = Path('models/civilizations')

# Coletar todas as pastas de unidades reais
real_units = {}  # pantheon -> set(unit_folder_names)
for pantheon_folder in models_root.iterdir():
    if not pantheon_folder.is_dir() or pantheon_folder.name.startswith('_') or pantheon_folder.name.startswith('.') or pantheon_folder.name in ['shared', 'aztec', 'chinese', 'roman']:
        continue
    units = set()
    for unit_folder in pantheon_folder.iterdir():
        if unit_folder.is_dir() and not unit_folder.name.startswith('.'):
            units.add(unit_folder.name.lower())
    if units:
        real_units[pantheon_folder.name] = units

print(f"Pastas reais encontradas:")
for pantheon, units in real_units.items():
    print(f"  {pantheon}: {len(units)} unidades")

# 1. Unidades no JSON sem pasta real
print("\n=== UNIDADES NO JSON SEM PASTA EM models/ ===")
missing_in_models = []
for unit_id, data in pipeline.items():
    pantheon = data.get('pantheon', 'unknown')
    real_pantheon = PANTHEON_FOLDER_MAP.get(pantheon)
    if not real_pantheon or real_pantheon not in real_units:
        missing_in_models.append((unit_id, pantheon, 'pantheon não mapeado'))
        continue
    # Tentar match exato ou fuzzy
    unit_folder_name = unit_id.lower()
    if unit_folder_name not in real_units[real_pantheon]:
        # Tentar variações comuns
        variations = [
            unit_folder_name,
            unit_folder_name.replace('_', '-'),
            unit_folder_name.replace('_greek', '').replace('_egyptian', '').replace('_norse', '').replace('_atlantean', ''),
        ]
        found = False
        for v in variations:
            if v in real_units[real_pantheon]:
                found = True
                break
        if not found:
            missing_in_models.append((unit_id, pantheon, f'pasta não encontrada (procurado: {unit_folder_name})'))

print(f"Total: {len(missing_in_models)}")
for unit_id, pantheon, reason in missing_in_models[:50]:
    print(f"  {unit_id} ({pantheon}): {reason}")
if len(missing_in_models) > 50:
    print(f"  ... e mais {len(missing_in_models) - 50}")

# 2. Pastas reais sem entrada no JSON
print("\n=== PASTAS EM models/ SEM ENTRADA NO JSON ===")
orphan_folders = []
for pantheon, real_unit_set in real_units.items():
    # Coletar unit_ids do JSON para este pantheon
    json_units = set()
    for unit_id, data in pipeline.items():
        if data.get('pantheon') == pantheon:
            json_units.add(unit_id.lower())
    
    for real_unit in real_unit_set:
        # Tentar match
        matched = False
        variations = [
            real_unit,
            real_unit.replace('-', '_'),
            real_unit + '_' + pantheon,
        ]
        for v in variations:
            if v in json_units:
                matched = True
                break
        if not matched:
            orphan_folders.append((pantheon, real_unit))

print(f"Total: {len(orphan_folders)}")
for pantheon, unit in orphan_folders[:50]:
    print(f"  {pantheon}/{unit}")
if len(orphan_folders) > 50:
    print(f"  ... e mais {len(orphan_folders) - 50}")

# 3. Verificar manifest.json
print("\n=== VERIFICAR manifest.json ===")
manifest_missing = []
manifest_broken = []
for pantheon, real_unit_set in real_units.items():
    for real_unit in real_unit_set:
        manifest_path = models_root / pantheon / real_unit / 'manifest.json'
        if not manifest_path.exists():
            manifest_missing.append(f"{pantheon}/{real_unit}")
        else:
            try:
                with open(manifest_path, 'r', encoding='utf-8') as f:
                    json.load(f)
            except json.JSONDecodeError as e:
                manifest_broken.append(f"{pantheon}/{real_unit}: {e}")

print(f"Sem manifest.json: {len(manifest_missing)}")
for m in manifest_missing[:30]:
    print(f"  {m}")
if len(manifest_missing) > 30:
    print(f"  ... e mais {len(manifest_missing) - 30}")

print(f"\nManifest quebrados: {len(manifest_broken)}")
for m in manifest_broken:
    print(f"  {m}")

# Resumo
print("\n=== RESUMO ===")
print(f"Unidades no pipeline: {len(pipeline)}")
print(f"Pastas reais totais: {sum(len(u) for u in real_units.values())}")
print(f"JSON sem pasta: {len(missing_in_models)}")
print(f"Pasta sem JSON: {len(orphan_folders)}")
print(f"Sem manifest.json: {len(manifest_missing)}")
print(f"Manifest quebrados: {len(manifest_broken)}")
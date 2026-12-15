#!/usr/bin/env python3
"""
Auditor completo dos 27 mapas oficiais de Age of Mythology: The Titans (`data/rm/*.xs`)
contra `RmsRuntime`, `RmsBridge`, `AomTerrainLibrary`, `OlympusAtmosphereDirector`
e `data/aom_official/lighting_sets.json`.
"""
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RM_DIR = os.path.join(ROOT, "data", "rm")
RMS_RUNTIME = os.path.join(ROOT, "scripts", "rms", "rms_runtime.gd")
RMS_BRIDGE = os.path.join(ROOT, "scripts", "rms", "rms_bridge.gd")
TERRAIN_LIB = os.path.join(ROOT, "scripts", "world", "aom_terrain_library.gd")
ATMOS_DIR = os.path.join(ROOT, "scripts", "world", "olympus_atmosphere_director.gd")
LIGHTING_JSON = os.path.join(ROOT, "data", "aom_official", "lighting_sets.json")

EXPECTED_27_MAPS = [
    "acropolis", "alfheim", "anatolia", "archipelago", "erebus",
    "ghost lake", "highland", "islands", "jotunheim", "king of the hill",
    "land unknown", "marsh", "mediterranean", "megaopolis", "midgard",
    "nomad", "oasis", "river nile", "savannah", "sea of worms",
    "sudden death", "team migration", "the unknown", "tundra",
    "valley of kings", "vinlandsaga", "watering hole",
]


def read_text(path: str) -> str:
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def strip_xs_comments(src: str) -> str:
    src = re.sub(r"/\*.*?\*/", "", src, flags=re.S)
    src = re.sub(r"//[^\n]*", "", src)
    return src


def audit_27_maps() -> int:
    errors = 0
    warnings = 0

    xs_files = sorted(f[:-3] for f in os.listdir(RM_DIR) if f.endswith(".xs"))
    print(f"=== 1. Mapas .xs em data/rm/: {len(xs_files)} ===")
    if xs_files != EXPECTED_27_MAPS:
        missing = set(EXPECTED_27_MAPS) - set(xs_files)
        extra = set(xs_files) - set(EXPECTED_27_MAPS)
        print(f"  [ERRO] Lista divergente! Faltando: {sorted(missing)} | Extras: {sorted(extra)}")
        errors += 1
    else:
        print("  [OK] Todos os 27 mapas oficiais do AoM: The Titans presentes (sem duplicatas).")

    rt_src = read_text(RMS_RUNTIME)
    rt_funcs = {}
    for m in re.finditer(r"func\s+(rm[A-Za-z0-9_]+)\s*\(([^)]*)\)", rt_src):
        fname = m.group(1)
        params_raw = m.group(2).strip()
        if not params_raw:
            rt_funcs[fname] = (0, 0)
        else:
            parts = [p.strip() for p in params_raw.split(",") if p.strip()]
            req = sum(1 for p in parts if "=" not in p)
            rt_funcs[fname] = (req, len(parts))

    lighting_data = json.loads(read_text(LIGHTING_JSON)) if os.path.exists(LIGHTING_JSON) else {}

    all_rm_calls = {}
    all_lightings = set()
    all_forests = set()
    all_cliffs = set()
    all_objects = set()
    all_terrains = set()
    map_summaries = []

    for slug in xs_files:
        raw = read_text(os.path.join(RM_DIR, slug + ".xs"))
        clean = strip_xs_comments(raw)

        # rm* calls
        for m in re.finditer(r"\b(rm[A-Z][A-Za-z0-9_]*)\s*\(", clean):
            fn = m.group(1)
            all_rm_calls.setdefault(fn, set()).add(slug)

        for m in re.finditer(r'rmSetLightingSet\s*\(\s*"([^"]+)"', clean):
            all_lightings.add(m.group(1))
        for m in re.finditer(r'rmSetAreaForestType\s*\([^,]+,\s*"([^"]+)"', clean):
            all_forests.add(m.group(1))
        for m in re.finditer(r'rmSetAreaCliffType\s*\([^,]+,\s*"([^"]+)"', clean):
            all_cliffs.add(m.group(1))
        for m in re.finditer(r'rmAddObjectDefItem\s*\([^,]+,\s*"([^"]+)"', clean):
            all_objects.add(m.group(1))
        for m in re.finditer(r'(?:rmTerrainInitialize|rmSetAreaTerrainType|rmAddAreaTerrainLayer|rmAddConnectionTerrainReplacement|rmAddAreaTerrainReplacement)\s*\([^)]*"([^"]+)"', clean):
            all_terrains.add(m.group(1))

        has_water = "rmSetSeaLevel" in clean or "water" in clean.lower() or "rmTerrainInitialize(\"water" in clean.lower()
        has_cliff = "rmSetAreaCliffType" in clean
        has_conn = "rmCreateConnection" in clean
        has_trig = "rmCreateTrigger" in clean
        map_summaries.append((slug, has_water, has_cliff, has_conn, has_trig))

    print(f"\n=== 2. Cobertura de funções rm* ({len(all_rm_calls)} únicas) ===")
    missing_funcs = sorted(fn for fn in all_rm_calls if fn not in rt_funcs)
    if missing_funcs:
        for fn in missing_funcs:
            print(f"  [ERRO] Função ausente em RmsRuntime: {fn} (usada em {sorted(all_rm_calls[fn])})")
            errors += 1
    else:
        print(f"  [OK] 100% das {len(all_rm_calls)} funções rm* implementadas em RmsRuntime.")

    print(f"\n=== 3. Lighting Sets ({len(all_lightings)} usados) ===")
    for lgt in sorted(all_lightings):
        if lgt.lower() not in lighting_data and lgt not in lighting_data:
            print(f"  [WARN] Lighting '{lgt}' não está em lighting_sets.json")
            warnings += 1
        else:
            print(f"  [OK] {lgt}")

    print(f"\n=== 4. Tipos de Floresta ({len(all_forests)}) e Penhasco ({len(all_cliffs)}) ===")
    for f in sorted(all_forests):
        if f.lower() not in rt_src.lower():
            print(f"  [WARN] Floresta '{f}' sem entrada explícita em RmsRuntime.FOREST_TYPES")
            warnings += 1
    for c in sorted(all_cliffs):
        if c.lower() not in rt_src.lower():
            print(f"  [WARN] Penhasco '{c}' sem entrada explícita em RmsRuntime.CLIFF_TYPES")
            warnings += 1
    if warnings == 0:
        print("  [OK] Todas as florestas e penhascos dos 27 mapas mapeados em RmsRuntime.")

    print(f"\n=== 5. Verificação de Objetos ({len(all_objects)} tipos únicos) ===")
    bridge_src = read_text(RMS_BRIDGE).lower()
    unmapped_important = []
    skip_words = ("invisible", "trigger", "cinematic", "blocker", "reveal", "flag", "torch", "banner")
    contains_keys = set(re.findall(r'otype\.contains\("([^"]+)"\)', bridge_src))
    eq_keys = set(re.findall(r'otype\s*==\s*"([^"]+)"', bridge_src))
    for lst in re.findall(r'otype\s+in\s+\[([^\]]+)\]', bridge_src):
        eq_keys.update(re.findall(r'"([^"]+)"', lst))
    for obj in sorted(all_objects):
        ol = obj.lower().strip()
        matched = (ol in eq_keys) or any(k in ol for k in contains_keys)
        if not matched and not any(sw in ol for sw in skip_words):
            unmapped_important.append(obj)
    if unmapped_important:
        print(f"  [WARN] Objetos sem palavra-chave direta em RmsBridge ({len(unmapped_important)}): {unmapped_important[:20]}")
        warnings += len(unmapped_important)
    else:
        print("  [OK] Todos os objetos relevantes dos 27 mapas reconhecidos em RmsBridge.")

    print("\n=== 6. Checagem estrita GDScript 4.8 nos arquivos editados na Fase 0 ===")
    phase0_files = [
        "scripts/rms/xs_interpreter.gd",
        "scripts/rms/rms_runtime.gd",
        "scripts/rms/rms_bridge.gd",
        "scripts/world/native_aom_map_generator.gd",
        "scripts/world/aom_terrain_library.gd",
        "scripts/world/olympus_atmosphere_director.gd",
        "scripts/world/olympus_map_ecology.gd",
        "scripts/world/aom_official_tables.gd",
        "scripts/world/battle_world.gd",
        "scripts/world/selection_controller.gd",
        "scripts/entities/unit_actor.gd",
        "scripts/entities/resource_node.gd",
        "scripts/autoload/pantheon_catalog.gd",
        "scripts/autoload/model_library.gd",
        "scripts/ai/enemy_ai_controller.gd",
        "scripts/ai/ai_economy_manager.gd",
        "scripts/ai/ai_military_manager.gd",
    ]
    variant_infer_hits = []
    for rel in phase0_files:
        fp = os.path.join(ROOT, rel)
        if not os.path.exists(fp):
            continue
        lines = read_text(fp).splitlines()
        for idx, line in enumerate(lines, 1):
            stripped = line.strip()
            if stripped.startswith("#"):
                continue
            # Godot 4.8 fails on `var x := dict.get(...)` or `var x := arr[i]` where RHS is Variant
            if re.search(r"\bvar\s+[A-Za-z0-9_]+\s*:=\s*.*\.get\s*\(", stripped):
                variant_infer_hits.append((rel, idx, stripped))
            if re.search(r"\bvar\s+[A-Za-z0-9_]+\s*:=\s*[A-Za-z0-9_.]+\[[^\]]+\]\s*$", stripped):
                # Allow typed arrays/Packed* if obvious, otherwise flag for inspection
                if "Packed" not in stripped and "Vector" not in stripped:
                    variant_infer_hits.append((rel, idx, stripped))
    if variant_infer_hits:
        print(f"  [ALERTA] {len(variant_infer_hits)} possíveis inferências `:=` de Variant (Godot 4.8 pode falhar!):")
        for rel, idx, txt in variant_infer_hits:
            print(f"    - {rel}:{idx}: {txt}")
    else:
        print("  [OK] Nenhuma inferência `:=` perigosa de Variant encontrada nos 17 arquivos da Fase 0.")

    print(f"\nResumo: {errors} erro(s), {warnings} aviso(s).")
    return 1 if errors > 0 else 0


if __name__ == "__main__":
    sys.exit(audit_27_maps())

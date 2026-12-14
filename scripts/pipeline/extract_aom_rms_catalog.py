#!/usr/bin/env python3
"""Extrai catalogo oficial dos 48 scripts RMS (.xs) do AoM original em Extraido/rm e Extraido/rm2."""

import json
import re
from pathlib import Path

ROOT = Path("/storage/emulated/0/Documents/age of mythology olympus")
RM_DIRS = [ROOT / "Extraido" / "rm", ROOT / "Extraido" / "rm2"]
OUT_JSON = ROOT / "scripts" / "rms" / "aom_rms_catalog.json"


def parse_xs_map(xs_path: Path) -> dict:
    txt = xs_path.read_text("utf-8", "ignore")
    sea_m = re.search(r"rmSetSeaLevel\s*\(\s*([-\d\.]+)\s*\)", txt)
    base_m = re.search(r"rmSetBaseHeight\s*\(\s*([-\d\.]+)\s*\)", txt)
    sea_type_m = re.search(r'rmSetSeaType\s*\(\s*"([^"]+)"\s*\)', txt)
    light_m = re.search(r'rmSetLightingSet\s*\(\s*"([^"]+)"\s*\)', txt)
    init_terr_m = re.search(r'rmTerrainInitialize\s*\(\s*"([^"]+)"(?:\s*,\s*([-\d\.]+))?\s*\)', txt)

    rm_calls = sorted(set(re.findall(r"\b(rm[A-Z][A-Za-z0-9_]*)\s*\(", txt)))
    has_water = ("rmSetSeaType" in txt) or ("water" in (init_terr_m.group(1).lower() if init_terr_m else ""))
    settlements = len(re.findall(r'Settlement', txt, re.I))
    gold_defs = len(re.findall(r'Gold Mine', txt, re.I))
    relic_defs = len(re.findall(r'"Relic"', txt, re.I))

    return {
        "id": xs_path.stem.lower().replace(" ", "_"),
        "file": xs_path.name,
        "source": xs_path.parent.name,
        "sea_level": float(sea_m.group(1)) if sea_m else 0.0,
        "base_height": float(base_m.group(1)) if base_m else (float(init_terr_m.group(2)) if (init_terr_m and init_terr_m.group(2)) else 2.0),
        "init_terrain": init_terr_m.group(1) if init_terr_m else "GrassA",
        "sea_type": sea_type_m.group(1) if sea_type_m else "",
        "lighting_set": light_m.group(1) if light_m else "",
        "has_water": has_water,
        "settlement_refs": settlements,
        "gold_mine_refs": gold_defs,
        "relic_refs": relic_defs,
        "rm_api_count": len(rm_calls),
        "rm_apis": rm_calls,
    }


def main() -> None:
    maps = {}
    all_apis = set()
    for d in RM_DIRS:
        if not d.exists():
            continue
        for xs in sorted(d.glob("*.xs")):
            entry = parse_xs_map(xs)
            maps[entry["id"]] = entry
            all_apis.update(entry["rm_apis"])

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "total_maps": len(maps),
        "total_unique_rm_apis": len(all_apis),
        "unique_rm_apis": sorted(all_apis),
        "maps": maps,
    }
    OUT_JSON.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"Catalogo gerado: {len(maps)} mapas oficiais, {len(all_apis)} APIs rm* unicas -> {OUT_JSON}")


if __name__ == "__main__":
    main()

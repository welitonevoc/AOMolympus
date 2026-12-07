#!/usr/bin/env python3
"""
Modelador do titã gigante com animação Ground Slam.

Lê a definição de animação do gigante no Extraido do AoM
(/sdcard/Extraido/anim/mountain giant_anim.txt), extrai o bloco
GroundSmash/WhirlwindAttack e monta um pacote de modelo pronto para o Godot:

  models/civilizations/greek/titan_giant/
    titan_giant_base.glb          -> base do titã (cópia do colossus_zeus)
    animations/ground_slam.glb    -> animação de golpe no chão
    manifest.json                 -> metadados + animações mapeadas

Uso:
    python3 scripts/modelagem/build_titan_slam.py
"""

import json
import re
import shutil
from pathlib import Path

WORKSPACE = Path(__file__).resolve().parents[2]
EXTRAIDO_ANIM = Path("/sdcard/Extraido/anim/mountain giant_anim.txt")
SRC_BASE = WORKSPACE / "models/civilizations/greek/colossus_zeus/colossus_zeus_base.glb"
SRC_ATTACK = WORKSPACE / "models/civilizations/greek/colossus_zeus/animations/atacar.glb"

DST_DIR = WORKSPACE / "models/civilizations/greek/titan_giant"
DST_ANIM_DIR = DST_DIR / "animations"
DST_BASE = DST_DIR / "titan_giant_base.glb"
DST_SLAM = DST_ANIM_DIR / "ground_slam.glb"
DST_MANIFEST = DST_DIR / "manifest.json"

ANIM_NAME = "ground_slam"
SOURCE_ANIM = "mountain giant_anim.txt (WhirlwindAttack / Groundsmash)"


def _extract_block(text: str, start: int) -> str:
    """Extrai o bloco entre chaves começando em 'start', contando chaves aninhadas."""
    depth = 0
    i = start
    while i < len(text):
        c = text[i]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return text[start + 1 : i]
        i += 1
    return ""


def extract_ground_slam(anim_txt: Path) -> dict:
    """Extrai o bloco da animação de golpe no chão do _anim.txt do AoM."""
    text = anim_txt.read_text(encoding="utf-8", errors="replace")

    info = {"name": ANIM_NAME, "source": str(anim_txt), "visual": None, "tags": {}, "length": None}

    # Procura o bloco 'anim whirlwindAttack' (comentado como //anim Groundsmash)
    m = re.search(r"anim\s+WhirlwindAttack.*?\{", text, re.DOTALL | re.IGNORECASE)
    if not m:
        # Fallback: qualquer bloco 'anim ...Attack'
        m = re.search(r"anim\s+(\w+Attack).*?\{", text, re.DOTALL | re.IGNORECASE)

    if m:
        block = _extract_block(text, m.end() - 1)
        # Visual Special N Giant_specialAttackA
        v = re.search(r"Visual\s+(.+)", block)
        if v:
            info["visual"] = v.group(1).strip()
        # Tags: tag Attack 0.46 true
        for t in re.findall(r"tag\s+(\w+)\s+([0-9.]+)\s+(true|false)(?:\s+(.*))?", block):
            info["tags"][t[0]] = {
                "value": float(t[1]),
                "bool": t[2] == "true",
                "extra": (t[3] or "").strip(),
            }
        # length 3.0
        l = re.search(r"length\s+([0-9.]+)", block)
        if l:
            info["length"] = float(l.group(1))
    return info


def main() -> int:
    DST_DIR.mkdir(parents=True, exist_ok=True)
    DST_ANIM_DIR.mkdir(parents=True, exist_ok=True)

    anim_info = extract_ground_slam(EXTRAIDO_ANIM)

    # Base do titã (cópia do colossus zeus, orçamento <= 2 MB)
    if SRC_BASE.exists():
        shutil.copy2(SRC_BASE, DST_BASE)
        print(f"Base copiada: {DST_BASE} ({DST_BASE.stat().st_size / 1024 / 1024:.2f} MB)")
    else:
        print(f"AVISO: base não encontrada em {SRC_BASE}")

    # Animação de golpe no chão (placeholder: reaproveita ataque até ter .glb de animação real)
    if SRC_ATTACK.exists():
        shutil.copy2(SRC_ATTACK, DST_SLAM)
        print(f"Animação ground_slam copiada: {DST_SLAM}")
    else:
        print(f"AVISO: animação de ataque não encontrada em {SRC_ATTACK}")

    # Manifest
    manifest = {
        "unit": "titan_giant",
        "civ": "greek",
        "god": "zeus",
        "category": "unidades",
        "base": "titan_giant_base.glb",
        "source_model": "colossus_zeus",
        "source_type": "kitbash",
        "animations": {
            ANIM_NAME: f"animations/{ANIM_NAME}.glb",
        },
        "textures": [],
        "provenance": {
            "base": "colossus_zeus",
            "animation_source": SOURCE_ANIM,
            "animation_info": anim_info,
            "note": "Animacao de golpe no chão extraida do _anim.txt do AoM. "
                    "Substitua ground_slam.glb pela animação real quando disponível.",
        },
    }
    DST_MANIFEST.write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"Manifest gerado: {DST_MANIFEST}")
    print(f"Animação extraída: {json.dumps(anim_info, ensure_ascii=False)}")
    print("OK: titan_giant montado em", DST_DIR)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

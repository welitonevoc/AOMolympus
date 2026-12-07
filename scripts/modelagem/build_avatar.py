#!/usr/bin/env python3
"""Monta um pacote de personagem/avatar AoM a partir de uma receita (*.recipe.json)."""

import argparse
import glob
import json
import os
import shutil
import struct
import sys
from pathlib import Path


def patch_glb_texture(glb_path: str, target_img_name: str, png_path: str) -> bool:
    with open(glb_path, "rb") as f:
        data = f.read()
    magic, version, _ = struct.unpack("<III", data[:12])
    jlen, _ = struct.unpack("<II", data[12:20])
    gltf = json.loads(data[20 : 20 + jlen].decode("utf-8"))
    blen, _ = struct.unpack("<II", data[20 + jlen : 28 + jlen])
    bin_data = data[28 + jlen : 28 + jlen + blen]

    with open(png_path, "rb") as f:
        new_png = f.read()

    tbv = None
    for img in gltf.get("images", []):
        if img.get("name") == target_img_name:
            tbv = img["bufferView"]
            break
    if tbv is None:
        return False

    new_bin = bytearray()
    for i, bv in enumerate(gltf["bufferViews"]):
        off = bv.get("byteOffset", 0)
        ln = bv["byteLength"]
        chunk = new_png if i == tbv else bin_data[off : off + ln]
        bv["byteOffset"] = len(new_bin)
        bv["byteLength"] = len(chunk)
        new_bin.extend(chunk)

    gltf["buffers"][0]["byteLength"] = len(new_bin)
    new_json = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(new_json) % 4 != 0:
        new_json += b" "

    total_len = 12 + 8 + len(new_json) + 8 + len(bin_data)
    out = bytearray()
    out.extend(struct.pack("<III", magic, version, total_len))
    out.extend(struct.pack("<II", len(new_json), 0x4E4F534A))
    out.extend(new_json)
    out.extend(struct.pack("<II", len(bin_data), 0x004E4942))
    out.extend(bin_data)
    with open(glb_path, "wb") as f:
        f.write(out)
    return True


def build_from_recipe(recipe_path: str, out_unit_id: str) -> int:
    with open(recipe_path, "r", encoding="utf-8") as f:
        recipe = json.load(f)

    pantheon = recipe.get("pantheon", "greek")
    base_unit = recipe["base"]["unit"]
    base_path = recipe["base"]["path"]
    if not os.path.exists(base_path):
        print(f"ERRO: base não encontrada em {base_path}", file=sys.stderr)
        return 1

    # Copia a pasta base inteira para o destino
    dst_dir = f"models/civilizations/{pantheon}/{out_unit_id}"
    base_dir = os.path.dirname(base_path)
    if os.path.exists(dst_dir):
        shutil.rmtree(dst_dir)
    shutil.copytree(base_dir, dst_dir)

    # Renomeia o base.glb
    base_glb_old = os.path.join(dst_dir, f"{base_unit}_base.glb")
    base_glb_new = os.path.join(dst_dir, f"{out_unit_id}_base.glb")
    if os.path.exists(base_glb_old):
        os.rename(base_glb_old, base_glb_new)

    # Compose textura albedo a partir da textura doado
    work_dir = os.path.join("work", "avatars", out_unit_id)
    os.makedirs(work_dir, exist_ok=True)

    # Procura a textura principal doado
    textures_dir = os.path.join(dst_dir, "textures")
    main_tex = None
    if os.path.isdir(textures_dir):
        for t in os.listdir(textures_dir):
            if t.endswith(".png") and "standard" in t.lower():
                main_tex = os.path.join(textures_dir, t)
                break

    out_tex = os.path.join(dst_dir, "textures", f"{out_unit_id}_albedo_v1.png")
    os.makedirs(os.path.dirname(out_tex), exist_ok=True)

    if main_tex and os.path.exists(main_tex):
        from PIL import Image
        im = Image.open(main_tex).convert("RGBA")
        px = im.load()
        w, h = im.size
        for y in range(h):
            for x in range(w):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
                # Verde/Gaia -> Ouro Olímpico
                if g > r + 10 and g > b + 10:
                    if lum > 0.52:
                        px[x, y] = (
                            min(255, int(242 * (0.45 + 0.55 * lum))),
                            min(255, int(196 * (0.45 + 0.55 * lum))),
                            min(255, int(62 * (0.45 + 0.55 * lum))),
                            a,
                        )
                elif lum > 0.78:
                    px[x, y] = (242, 246, 255, a)
                elif r >= g and r >= b:
                    px[x, y] = (
                        min(255, int(218 * (0.45 + 0.55 * lum))),
                        min(255, int(172 * (0.45 + 0.55 * lum))),
                        min(255, int(135 * (0.45 + 0.55 * lum))),
                        a,
                    )
        im.save(out_tex)

        # Atualiza textura nos GLBs
        patched = 0
        for g in [base_glb_new] + glob.glob(os.path.join(dst_dir, "animations/*.glb")):
            if patch_glb_texture(g, os.path.basename(main_tex).replace(".png", ""), out_tex):
                patched += 1
        print(f"GLBs atualizados com {os.path.basename(out_tex)}: {patched}")

    # Atualiza manifest
    mp = os.path.join(dst_dir, "manifest.json")
    if os.path.exists(mp):
        with open(mp, "r", encoding="utf-8") as f:
            m = json.load(f)
        m["unit"] = out_unit_id
        m["civ"] = pantheon
        m["god"] = "zeus"
        m["base"] = f"{out_unit_id}_base.glb"
        m["provenance"] = {
            "base": base_unit,
            "face_donor": "agamemnon",
            "armor_donor": "arkantos",
            "recipe": recipe_path,
        }
        with open(mp, "w", encoding="utf-8") as f:
            json.dump(m, f, indent=2, ensure_ascii=False)

    print(f"OK: {out_unit_id} montado em {dst_dir}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Monta avatar/personagem a partir de *.recipe.json")
    ap.add_argument("recipe", help="Caminho da receita JSON")
    ap.add_argument("--unit-id", default="archer_zeus_lightning", help="ID da pasta de saída")
    args = ap.parse_args()
    return build_from_recipe(args.recipe, args.unit_id)


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Extrai construcoes gregas originais (.brg) de /sdcard/aom/models/models.bar e converte para .glb."""

import json
import os
import struct
from pathlib import Path

BAR_PATH = Path("/sdcard/aom/models/models.bar")
OUT_ROOT = Path("/storage/emulated/0/Documents/age of mythology olympus/models/civilizations/greek/cidade")

# Mapeamento: slug -> { "base": brg_name, "ages": {1: brg, 2: brg, ...} }
GREEK_TARGETS = {
    "house": {
        "base": "building g housea age0.brg",
        "ages": {
            1: "building g housea age0.brg",
            2: "building g housea age1.brg",
            3: "building g housea age2.brg",
            4: "building g housea age3.brg",
        },
    },
    "granary": {
        "base": "building g storehouseage1.brg",
        "ages": {
            1: "building g storehouseage1.brg",
            2: "building g storehouseage2.brg",
            3: "building g storehouseage3.brg",
            4: "building g storehouseage3.brg",
        },
    },
    "market": {
        "base": "building g marketage2.brg",
        "ages": {
            1: "building g marketage2.brg",
            2: "building g marketage2.brg",
            3: "building g marketage3.brg",
            4: "building g marketage3.brg",
        },
    },
    "armory": {
        "base": "building g armoryage1.brg",
        "ages": {
            1: "building g armoryage1.brg",
            2: "building g armoryage2.brg",
            3: "building g armoryage3.brg",
        },
    },
    "dock": {
        "base": "building g dockage1.brg",
        "ages": {
            1: "building g dockage1.brg",
            2: "building g dockage2.brg",
            3: "building g dockage3.brg",
        },
    },
    "temple": {
        "base": "building g templeage0.brg",
        "ages": {
            1: "building g templeage0.brg",
            2: "building g templeage1.brg",
            3: "building g templeage2.brg",
            4: "building g templeage3.brg",
        },
    },
    "wonder": {
        "base": "building g wonder.brg",
        "ages": {},
    },
    "tower": {
        "base": "building g watchtower.brg",
        "ages": {
            1: "building g watchtower.brg",
            2: "building g guardtower.brg",
            3: "building g guardtower age3.brg",
        },
    },
    "wall": {
        "base": "building g wall short.brg",
        "ages": {
            1: "building g wall short.brg",
            2: "building g fortifiedwall short.brg",
        },
    },
    "farm": {
        "base": "world a farm cabage.brg",
        "ages": {
            1: "world a farm cabage.brg",
            2: "world a farm potato.brg",
        },
    },
}


def read_bar_index(bar_path: Path) -> dict[str, tuple[int, int]]:
    index: dict[str, tuple[int, int]] = {}
    with bar_path.open("rb") as f:
        f.seek(8)
        _, count = struct.unpack("<II", f.read(8))
        _, table_off = struct.unpack("<II", f.read(8))
        f.seek(table_off)
        offsets = struct.unpack("<" + "I" * count, f.read(count * 4))
        base = table_off + count * 4
        for o in offsets:
            f.seek(base + o)
            entry_off, entry_sz, _ = struct.unpack("<III", f.read(12))
            f.seek(base + o + 20)
            name = f.read(160).split(b"\x00", 1)[0].decode("ascii", "ignore").lower()
            if name:
                index[name] = (entry_off, entry_sz)
    return index


def _read_bfloat16(data: bytes, offset: int) -> float:
    """AoM BRG usa bfloat16 (16 bits superiores de um IEEE float32), nao float16."""
    return struct.unpack("<f", b"\x00\x00" + data[offset : offset + 2])[0]


def parse_brg_mesh(data: bytes):
    """Le o primeiro bloco MESI de um arquivo .brg do AoM (Bang! Engine)."""
    if len(data) < 96 or data[:4] != b"BANG":
        return None
    mesh_pos = data.find(b"MESI")
    if mesh_pos == -1:
        return None

    # No formato AoM BRG MESI:
    # +4: version(H), +6: format(H), +8: num_verts(H), +10: num_faces(H)
    pos = mesh_pos + 4
    if pos + 16 > len(data):
        return None
    version, _fmt, num_verts, num_faces = struct.unpack_from("<HHHH", data, pos)
    if num_verts == 0 or num_faces == 0 or num_verts > 65535 or num_faces > 65535:
        return None

    # Layout exato MESI v22 (confirmado pelo AoM-Blender-Addon):
    # +84              : verts          (nv * 6 bytes, bfloat16 x3)
    # +84 + nv*6       : norms          (nv * 6 bytes, bfloat16 x3)
    # +84 + nv*12      : uvs            (nv * 4 bytes, bfloat16 x2)
    # +84 + nv*16      : face_materials (nf * 2 bytes, uint16 <H)
    # +84 + nv*16+nf*2 : faces          (nf * 6 bytes, uint16 <HHH)
    v_off = mesh_pos + 84
    n_off = v_off + num_verts * 6
    uv_off = n_off + num_verts * 6
    fm_off = uv_off + num_verts * 4
    f_off = fm_off + num_faces * 2
    if f_off + num_faces * 6 > len(data):
        return None

    verts = [
        (
            _read_bfloat16(data, v_off + i * 6),
            _read_bfloat16(data, v_off + i * 6 + 2),
            -_read_bfloat16(data, v_off + i * 6 + 4),
        )
        for i in range(num_verts)
    ]
    uvs = [
        (
            _read_bfloat16(data, uv_off + i * 4),
            _read_bfloat16(data, uv_off + i * 4 + 2),
        )
        for i in range(num_verts)
    ]
    face_mats = struct.unpack_from("<" + "H" * num_faces, data, fm_off)

    # Identificar blocos MTRL para filtrar "Building Attachments" (ancoras invisiveis do AoM)
    mtrl_names: list[str] = []
    pos_m = f_off + num_faces * 6
    while True:
        mp_m = data.find(b"MTRL", pos_m)
        if mp_m == -1:
            break
        chunk = data[mp_m + 4 : mp_m + 96]
        # Extrair primeiro nome ASCII legivel do material
        name_chars = []
        for b in chunk:
            if 32 <= b <= 126:
                name_chars.append(chr(b))
            elif len(name_chars) >= 4:
                break
            else:
                name_chars.clear()
        mtrl_names.append("".join(name_chars).lower())
        pos_m = mp_m + 4

    skip_mat_indices = {
        idx for idx, mname in enumerate(mtrl_names)
        if "attachment" in mname or "shadow" in mname
    }

    faces = []
    for i in range(num_faces):
        if face_mats[i] in skip_mat_indices:
            continue
        a, b, c = struct.unpack_from("<HHH", data, f_off + i * 6)
        if a < num_verts and b < num_verts and c < num_verts:
            faces.extend([a, c, b])
    if not faces:
        return None

    # Recalcular normais suavizadas a partir dos triangulos (garante iluminacao correta no Godot)
    acc = [[0.0, 0.0, 0.0] for _ in range(num_verts)]
    for i in range(0, len(faces), 3):
        ia, ib, ic = faces[i], faces[i + 1], faces[i + 2]
        va, vb, vc = verts[ia], verts[ib], verts[ic]
        ux, uy, uz = vb[0] - va[0], vb[1] - va[1], vb[2] - va[2]
        vx, vy, vz = vc[0] - va[0], vc[1] - va[1], vc[2] - va[2]
        nx = uy * vz - uz * vy
        ny = uz * vx - ux * vz
        nz = ux * vy - uy * vx
        for idx_v in (ia, ib, ic):
            acc[idx_v][0] += nx
            acc[idx_v][1] += ny
            acc[idx_v][2] += nz
    clean_norms = []
    for nx, ny, nz in acc:
        length = (nx * nx + ny * ny + nz * nz) ** 0.5
        if length > 1e-6:
            clean_norms.append((nx / length, ny / length, nz / length))
        else:
            clean_norms.append((0.0, 1.0, 0.0))
    return verts, clean_norms, uvs, faces


def write_glb(out_path: Path, verts, norms, uvs, indices) -> None:
    v_bytes = b"".join(struct.pack("<fff", *v) for v in verts)
    n_bytes = b"".join(struct.pack("<fff", *n) for n in norms)
    uv_bytes = b"".join(struct.pack("<ff", u, v) for u, v in uvs)
    i_bytes = b"".join(struct.pack("<H", idx) for idx in indices)
    while len(i_bytes) % 4 != 0:
        i_bytes += b"\x00"

    bin_blob = v_bytes + n_bytes + uv_bytes + i_bytes
    while len(bin_blob) % 4 != 0:
        bin_blob += b"\x00"

    # Selecionar textura por Era (Age0 para base/age1; WallsAge1 para age2..4)
    if any(tag in out_path.stem for tag in ("_age2", "_age3", "_age4")):
        png_path = OUT_ROOT / "academy" / "textures" / "building_g_wallsage1.png"
    else:
        png_path = OUT_ROOT / "storehouse" / "textures" / "building_g_age0.png"
    if not png_path.exists():
        png_path = OUT_ROOT / "storehouse" / "textures" / "building_g_age0.png"
    png_bytes = png_path.read_bytes() if png_path.exists() else b""
    img_offset = len(bin_blob)
    if png_bytes:
        bin_blob += png_bytes
        while len(bin_blob) % 4 != 0:
            bin_blob += b"\x00"

    xs = [v[0] for v in verts]
    ys = [v[1] for v in verts]
    zs = [v[2] for v in verts]

    mat_pbr: dict = {
        "metallicFactor": 0.05,
        "roughnessFactor": 0.82,
    }
    if png_bytes:
        mat_pbr["baseColorTexture"] = {"index": 0}
        mat_pbr["baseColorFactor"] = [1.0, 1.0, 1.0, 1.0]
    else:
        mat_pbr["baseColorFactor"] = [0.92, 0.89, 0.82, 1.0]

    buffer_views = [
        {"buffer": 0, "byteOffset": 0, "byteLength": len(v_bytes), "target": 34962},
        {"buffer": 0, "byteOffset": len(v_bytes), "byteLength": len(n_bytes), "target": 34962},
        {"buffer": 0, "byteOffset": len(v_bytes) + len(n_bytes), "byteLength": len(uv_bytes), "target": 34962},
        {"buffer": 0, "byteOffset": len(v_bytes) + len(n_bytes) + len(uv_bytes), "byteLength": len(i_bytes), "target": 34963},
    ]
    if png_bytes:
        buffer_views.append({"buffer": 0, "byteOffset": img_offset, "byteLength": len(png_bytes)})

    gltf = {
        "asset": {"version": "2.0", "generator": "Olympus AoM BRG->GLB Extractor"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0, "name": out_path.stem}],
        "meshes": [
            {
                "primitives": [
                    {
                        "attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2},
                        "indices": 3,
                        "material": 0,
                    }
                ]
            }
        ],
        "materials": [{"pbrMetallicRoughness": mat_pbr, "doubleSided": True}],
        "buffers": [{"byteLength": len(bin_blob)}],
        "bufferViews": buffer_views,
        "accessors": [
            {
                "bufferView": 0,
                "componentType": 5126,
                "count": len(verts),
                "type": "VEC3",
                "min": [min(xs), min(ys), min(zs)],
                "max": [max(xs), max(ys), max(zs)],
            },
            {"bufferView": 1, "componentType": 5126, "count": len(norms), "type": "VEC3"},
            {"bufferView": 2, "componentType": 5126, "count": len(uvs), "type": "VEC2"},
            {"bufferView": 3, "componentType": 5123, "count": len(indices), "type": "SCALAR"},
        ],
    }
    if png_bytes:
        gltf["images"] = [{"bufferView": 4, "mimeType": "image/png"}]
        gltf["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
        gltf["textures"] = [{"sampler": 0, "source": 0}]

    json_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
    while len(json_bytes) % 4 != 0:
        json_bytes += b" "

    total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_blob)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    with out_path.open("wb") as out:
        out.write(struct.pack("<III", 0x46546C67, 2, total_len))
        out.write(struct.pack("<II", len(json_bytes), 0x4E4F534A))
        out.write(json_bytes)
        out.write(struct.pack("<II", len(bin_blob), 0x004E4942))
        out.write(bin_blob)


def main() -> None:
    index = read_bar_index(BAR_PATH)
    print(f"Indexados {len(index)} arquivos em {BAR_PATH.name}")
    extracted = 0
    with BAR_PATH.open("rb") as f:
        for slug, spec in GREEK_TARGETS.items():
            bundle_dir = OUT_ROOT / slug
            jobs = [(f"{slug}_base.glb", spec["base"])]
            for age, brg_name in spec["ages"].items():
                jobs.append((f"{slug}_age{age}.glb", brg_name))
            for out_name, brg_name in jobs:
                entry = index.get(brg_name.lower())
                if not entry:
                    print(f"[AVISO] Nao encontrado no .bar: {brg_name}")
                    continue
                off, sz = entry
                f.seek(off)
                raw = f.read(sz)
                parsed = parse_brg_mesh(raw)
                if not parsed:
                    print(f"[AVISO] Falha ao ler malha BRG: {brg_name}")
                    continue
                verts, norms, uvs, indices = parsed
                write_glb(bundle_dir / out_name, verts, norms, uvs, indices)
                extracted += 1
                print(f"[OK] {slug}/{out_name} <- {brg_name} ({len(verts)} verts)")
    print(f"Concluido: {extracted} arquivos .glb gerados.")


if __name__ == "__main__":
    main()

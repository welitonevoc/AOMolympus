#!/usr/bin/env python3
"""Extrai construcoes gregas originais (.brg) de /sdcard/aom/models/models.bar
com TODAS as texturas multi-material reais (MTRL -> extraido/textures/png) para .glb."""

import io
import json
import math
import re
import struct
from pathlib import Path
from PIL import Image

BAR_PATH = Path("/sdcard/aom/models/models.bar")
TEX_BAR_PATH = Path("/sdcard/aom/textures/textures.bar")
TEX_DIRS = [
    Path("/storage/emulated/0/Documents/age of mythology olympus/extraido/textures/png"),
    Path("/storage/emulated/0/Documents/age of mythology olympus/extraido/textures2/png"),
    Path("/storage/emulated/0/Documents/age of mythology olympus/assets/textures/custom"),
]
OUT_ROOT = Path("/storage/emulated/0/Documents/age of mythology olympus/models/civilizations/greek/cidade")

# Estágios oficiais da Fazenda em /sdcard/aom/anim/anim.bar (farm_anim.txt: ConstructionLogic 0 33 66)
FARM_STAGE_TEXTURES = {
    "farm_stage1.glb": "world a farm cabbage01.ddt",
    "farm_stage2.glb": "world a farm cabbage02.ddt",
    "farm_stage3.glb": "world a farm cabbage03.ddt",
    "farm_base.glb": "world a farm cabbage04.ddt",
    "farm_age1.glb": "world a farm cabbage04.ddt",
    "farm_age2.glb": "world a farm cabbage04.ddt",
}

# Mapeamento oficial: slug -> { "base": brg_name, "ages": {1: brg, 2: brg, ...} }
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
        "base": "world a farm potato.brg",
        "ages": {
            1: "world a farm potato.brg",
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


def build_tex_index() -> dict[str, Path]:
    idx: dict[str, Path] = {}
    for td in TEX_DIRS:
        if not td.exists():
            continue
        for ext in ("*.png", "*.webp"):
            for p in td.glob(ext):
                idx[p.stem.lower()] = p
    return idx


def _read_bfloat16(data: bytes, offset: int) -> float:
    return struct.unpack("<f", b"\x00\x00" + data[offset : offset + 2])[0]


def _load_material_png(mat_name: str, tex_idx: dict[str, Path], is_alpha_mask: bool) -> bytes:
    key = mat_name.strip().lower().replace("\\", "/")
    if "/" in key:
        key = key.split("/")[-1]
    png_path = tex_idx.get(key)
    if png_path is None:
        # Tenta sem sufixo " map" ou com "_"
        for alt in (key.replace(" map", ""), key.replace("_", " ")):
            if alt in tex_idx:
                png_path = tex_idx[alt]
                break
    if png_path is None or not png_path.exists():
        return b""
    im = Image.open(png_path)
    # Orienta para coincidir com a convenção UV do AoM BRG validada em town_center_age1.glb
    im = im.transpose(Image.FLIP_TOP_BOTTOM)
    if is_alpha_mask:
        im = im.convert("RGBA")
    else:
        # Texturas de construção grega (usage=1, fmt=5) têm alpha=0 em 97-99% da pedra/madeira/telhado
        # e alpha=255 apenas em pequenos detalhes de máscara. Converter direto para RGB preserva
        # 100% das cores originais (mármore, terracota, madeira e pedra), idêntico ao town_center!
        im = im.convert("RGB")
    buf = io.BytesIO()
    im.save(buf, format="PNG", optimize=True)
    return buf.getvalue()


def _decode_aom_fmt6(raw: bytes, w: int, h: int) -> Image.Image:
    """Decodifica formato RTS3 fmt=6 do AoM original (c0/c1 RGB444 + 4 linhas de [2B alpha 4-bit, 1B idx 2-bit])."""
    out = bytearray(w * h * 4)
    bw, bh = max(1, w // 4), max(1, h // 4)
    pos = 0
    for by in range(bh):
        for bx in range(bw):
            blk = raw[pos : pos + 16]
            pos += 16
            c0, c1 = struct.unpack_from("<HH", blk, 0)
            r0, g0, b0 = ((c0 >> 8) & 0xF) * 17, ((c0 >> 4) & 0xF) * 17, (c0 & 0xF) * 17
            r1, g1, b1 = ((c1 >> 8) & 0xF) * 17, ((c1 >> 4) & 0xF) * 17, (c1 & 0xF) * 17
            cols = (
                (r0, g0, b0),
                (r1, g1, b1),
                ((2 * r0 + r1) // 3, (2 * g0 + g1) // 3, (2 * b0 + b1) // 3),
                ((r0 + 2 * r1) // 3, (g0 + 2 * g1) // 3, (b0 + 2 * b1) // 3),
            )
            for row in range(4):
                ro = 4 + row * 3
                a16 = struct.unpack_from("<H", blk, ro)[0]
                ci8 = blk[ro + 2]
                py = by * 4 + row
                for col in range(4):
                    px = bx * 4 + col
                    a = ((a16 >> (col * 4)) & 0xF) * 17
                    r, g, b = cols[(ci8 >> (col * 2)) & 0x3]
                    di = (py * w + px) * 4
                    out[di : di + 4] = bytes((r, g, b, a))
    return Image.frombytes("RGBA", (w, h), bytes(out))


def build_official_aom_farms(out_dir: Path) -> int:
    """Gera os 4 estágios oficiais da Fazenda AoM (farm_anim.txt: World A Farm Cabbage01..04)
    com malha única voltada estritamente para +Y (sem faces duplicadas -Y que causavam preto no Vulkan)."""
    tex_index = read_bar_index(TEX_BAR_PATH)
    # Grade 8x8 de 6.8m x 6.8m com leve ondulação de sulcos arados (0.05m..0.11m), 100% voltada para +Y
    n_seg = 8
    half = 3.4
    verts: list[tuple[float, float, float]] = []
    norms: list[tuple[float, float, float]] = []
    uvs: list[tuple[float, float]] = []
    for iz in range(n_seg + 1):
        vz = iz / n_seg
        z = -half + vz * (2.0 * half)
        for ix in range(n_seg + 1):
            ux = ix / n_seg
            x = -half + ux * (2.0 * half)
            # Leve relevo de sulcos arados nas colunas centrais, plano nas bordas suaves
            edge_fade = min(ux, 1.0 - ux, vz, 1.0 - vz)
            fade = min(1.0, edge_fade * 4.0)
            y = 0.055 + 0.045 * fade * (0.5 + 0.5 * math.sin(ux * math.pi * 12.0))
            verts.append((x, y, z))
            norms.append((0.0, 1.0, 0.0))
            uvs.append((ux, vz))

    indices: list[int] = []
    stride = n_seg + 1
    for iz in range(n_seg):
        for ix in range(n_seg):
            a = iz * stride + ix
            b = a + 1
            c = a + stride
            d = c + 1
            # Winding CCW visto de +Y -> normal estritamente +Y (gl_FrontFacing = true!)
            indices.extend([a, c, b, b, c, d])

    v_bytes = b"".join(struct.pack("<fff", *v) for v in verts)
    n_bytes = b"".join(struct.pack("<fff", *n) for n in norms)
    uv_bytes = b"".join(struct.pack("<ff", u, v) for u, v in uvs)
    i_bytes = b"".join(struct.pack("<H", idx) for idx in indices)
    i_pad = i_bytes + b"\x00" * ((4 - (len(i_bytes) % 4)) % 4)

    xs = [v[0] for v in verts]
    ys = [v[1] for v in verts]
    zs = [v[2] for v in verts]

    generated = 0
    with TEX_BAR_PATH.open("rb") as tf:
        for out_name, ddt_name in FARM_STAGE_TEXTURES.items():
            entry = tex_index.get(ddt_name.lower())
            if not entry:
                print(f"[AVISO] Textura de fazenda nao encontrada: {ddt_name}")
                continue
            off, sz = entry
            tf.seek(off)
            blob = tf.read(sz)
            w, h = struct.unpack_from("<II", blob, 8)
            mo, ml = struct.unpack_from("<II", blob, 16)
            img = _decode_aom_fmt6(blob[mo : mo + ml], w, h)
            buf = io.BytesIO()
            img.save(buf, format="PNG", optimize=True)
            png_bytes = buf.getvalue()
            png_pad = png_bytes + b"\x00" * ((4 - (len(png_bytes) % 4)) % 4)

            off_v = 0
            off_n = len(v_bytes)
            off_uv = off_n + len(n_bytes)
            off_i = off_uv + len(uv_bytes)
            off_img = off_i + len(i_pad)
            bin_blob = v_bytes + n_bytes + uv_bytes + i_pad + png_pad

            gltf = {
                "asset": {"version": "2.0", "generator": "Olympus AoM Official Farm Plot Extractor v3"},
                "scene": 0,
                "scenes": [{"nodes": [0]}],
                "nodes": [{"mesh": 0, "name": Path(out_name).stem}],
                "meshes": [{
                    "primitives": [{
                        "attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2},
                        "indices": 3,
                        "material": 0,
                    }]
                }],
                "materials": [{
                    "name": Path(ddt_name).stem,
                    "pbrMetallicRoughness": {
                        "baseColorTexture": {"index": 0},
                        "baseColorFactor": [1.0, 1.0, 1.0, 1.0],
                        "metallicFactor": 0.0,
                        "roughnessFactor": 0.92,
                    },
                    "alphaMode": "BLEND",
                    "doubleSided": False,
                }],
                "buffers": [{"byteLength": len(bin_blob)}],
                "bufferViews": [
                    {"buffer": 0, "byteOffset": off_v, "byteLength": len(v_bytes), "target": 34962},
                    {"buffer": 0, "byteOffset": off_n, "byteLength": len(n_bytes), "target": 34962},
                    {"buffer": 0, "byteOffset": off_uv, "byteLength": len(uv_bytes), "target": 34962},
                    {"buffer": 0, "byteOffset": off_i, "byteLength": len(i_bytes), "target": 34963},
                    {"buffer": 0, "byteOffset": off_img, "byteLength": len(png_bytes)},
                ],
                "accessors": [
                    {"bufferView": 0, "componentType": 5126, "count": len(verts), "type": "VEC3",
                     "min": [min(xs), min(ys), min(zs)], "max": [max(xs), max(ys), max(zs)]},
                    {"bufferView": 1, "componentType": 5126, "count": len(norms), "type": "VEC3"},
                    {"bufferView": 2, "componentType": 5126, "count": len(uvs), "type": "VEC2"},
                    {"bufferView": 3, "componentType": 5123, "count": len(indices), "type": "SCALAR"},
                ],
                "images": [{"bufferView": 4, "mimeType": "image/png", "name": Path(ddt_name).stem}],
                "samplers": [{"magFilter": 9729, "minFilter": 9987, "wrapS": 33071, "wrapT": 33071}],
                "textures": [{"sampler": 0, "source": 0}],
            }
            j_bytes = json.dumps(gltf, separators=(",", ":")).encode("utf-8")
            while len(j_bytes) % 4 != 0:
                j_bytes += b" "
            total_len = 12 + 8 + len(j_bytes) + 8 + len(bin_blob)
            out_dir.mkdir(parents=True, exist_ok=True)
            with (out_dir / out_name).open("wb") as out:
                out.write(struct.pack("<III", 0x46546C67, 2, total_len))
                out.write(struct.pack("<II", len(j_bytes), 0x4E4F534A))
                out.write(j_bytes)
                out.write(struct.pack("<II", len(bin_blob), 0x004E4942))
                out.write(bin_blob)
            generated += 1
            print(f"[OK] farm/{out_name} <- {ddt_name} ({w}x{h} fmt=6 RGB444+Alpha4)")
    return generated


def parse_brg_multimat(data: bytes):
    """Lê malha MESI + TODOS os materiais MTRL (id -> nome) agrupando faces por material."""
    if len(data) < 96 or data[:4] != b"BANG":
        return None
    mesh_pos = data.find(b"MESI")
    if mesh_pos == -1:
        return None
    pos = mesh_pos + 4
    if pos + 16 > len(data):
        return None
    _ver, _fmt, num_verts, num_faces = struct.unpack_from("<HHHH", data, pos)
    if num_verts == 0 or num_faces == 0 or num_verts > 65535 or num_faces > 65535:
        return None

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

    # Lê todos os blocos MTRL: mat_id -> nome da textura original
    mtrl_by_id: dict[int, str] = {}
    pos_m = f_off + num_faces * 6
    while True:
        mp_m = data.find(b"MTRL", pos_m)
        if mp_m == -1:
            break
        mat_id, _mflags, _munk, nlen = struct.unpack_from("<IIII", data, mp_m + 4)
        cand = data[mp_m + 68 : mp_m + 68 + min(nlen, 80)].decode("ascii", "ignore").strip()
        if not cand or not cand[0].isalnum():
            m = re.search(rb"[A-Za-z][A-Za-z0-9_ \\/-]{3,60}", data[mp_m + 20 : mp_m + 180])
            cand = m.group(0).decode("ascii").strip() if m else ""
        if cand:
            mtrl_by_id[mat_id] = cand
        pos_m = mp_m + 4

    # Agrupa faces por nome da textura (ignorando attachments/shadows invisíveis)
    groups: dict[str, list[int]] = {}
    all_faces: list[int] = []
    for i in range(num_faces):
        mid = face_mats[i]
        mname = mtrl_by_id.get(mid, "")
        ml = mname.lower()
        if "attachment" in ml or "shadow" in ml:
            continue
        a, b, c = struct.unpack_from("<HHH", data, f_off + i * 6)
        if a < num_verts and b < num_verts and c < num_verts:
            tri = [a, c, b]
            groups.setdefault(mname, []).extend(tri)
            all_faces.extend(tri)

    if not all_faces:
        return None

    # Recalcula normais suavizadas
    acc = [[0.0, 0.0, 0.0] for _ in range(num_verts)]
    for i in range(0, len(all_faces), 3):
        ia, ib, ic = all_faces[i], all_faces[i + 1], all_faces[i + 2]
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
    return verts, clean_norms, uvs, groups


def write_multimat_glb(out_path: Path, verts, norms, uvs, groups: dict[str, list[int]], tex_idx: dict[str, Path]) -> list[str]:
    v_bytes = b"".join(struct.pack("<fff", *v) for v in verts)
    n_bytes = b"".join(struct.pack("<fff", *n) for n in norms)
    uv_bytes = b"".join(struct.pack("<ff", u, v) for u, v in uvs)

    bin_chunks = [v_bytes, n_bytes, uv_bytes]
    cur_off = len(v_bytes) + len(n_bytes) + len(uv_bytes)

    buffer_views = [
        {"buffer": 0, "byteOffset": 0, "byteLength": len(v_bytes), "target": 34962},
        {"buffer": 0, "byteOffset": len(v_bytes), "byteLength": len(n_bytes), "target": 34962},
        {"buffer": 0, "byteOffset": len(v_bytes) + len(n_bytes), "byteLength": len(uv_bytes), "target": 34962},
    ]
    xs = [v[0] for v in verts]
    ys = [v[1] for v in verts]
    zs = [v[2] for v in verts]
    accessors = [
        {
            "bufferView": 0, "componentType": 5126, "count": len(verts), "type": "VEC3",
            "min": [min(xs), min(ys), min(zs)], "max": [max(xs), max(ys), max(zs)],
        },
        {"bufferView": 1, "componentType": 5126, "count": len(norms), "type": "VEC3"},
        {"bufferView": 2, "componentType": 5126, "count": len(uvs), "type": "VEC2"},
    ]

    primitives = []
    materials = []
    images = []
    textures = []
    used_mats = []

    for mname, indices in groups.items():
        if not indices:
            continue
        i_bytes = b"".join(struct.pack("<H", idx) for idx in indices)
        pad = (4 - (len(i_bytes) % 4)) % 4
        i_bytes_padded = i_bytes + (b"\x00" * pad)

        idx_bv = len(buffer_views)
        buffer_views.append({"buffer": 0, "byteOffset": cur_off, "byteLength": len(i_bytes), "target": 34963})
        bin_chunks.append(i_bytes_padded)
        cur_off += len(i_bytes_padded)

        idx_acc = len(accessors)
        accessors.append({"bufferView": idx_bv, "componentType": 5123, "count": len(indices), "type": "SCALAR"})

        # Grass BRGs use the RGBA atlas alpha to recortar as folhas; descartá-lo
        # transforma o quad inteiro em uma placa texturizada.
        is_cutout_mask = (
            "roofage3" in mname.lower()
            or "plants" in mname.lower()
            or "grass" in mname.lower()
            or "settlement" in mname.lower()
            or "shared03" in mname.lower()
        )
        png_bytes = _load_material_png(mname, tex_idx, is_cutout_mask)
        mat_pbr: dict = {"metallicFactor": 0.02, "roughnessFactor": 0.86}
        mat_obj: dict = {"name": mname or "AoMMaterial", "pbrMetallicRoughness": mat_pbr, "doubleSided": True}
        if is_cutout_mask:
            mat_obj["alphaMode"] = "MASK"
            mat_obj["alphaCutoff"] = 0.48
        if png_bytes:
            pad_p = (4 - (len(png_bytes) % 4)) % 4
            png_padded = png_bytes + (b"\x00" * pad_p)
            img_bv = len(buffer_views)
            buffer_views.append({"buffer": 0, "byteOffset": cur_off, "byteLength": len(png_bytes)})
            bin_chunks.append(png_padded)
            cur_off += len(png_padded)

            img_idx = len(images)
            images.append({"bufferView": img_bv, "mimeType": "image/png", "name": mname})
            tex_i = len(textures)
            textures.append({"sampler": 0, "source": img_idx})
            mat_pbr["baseColorTexture"] = {"index": tex_i}
            mat_pbr["baseColorFactor"] = [1.0, 1.0, 1.0, 1.0]
            used_mats.append(f"{mname} [OK]")
        else:
            mat_pbr["baseColorFactor"] = [0.85, 0.80, 0.72, 1.0]
            used_mats.append(f"{mname} [FALLBACK]")

        mat_idx = len(materials)
        materials.append(mat_obj)
        primitives.append({
            "attributes": {"POSITION": 0, "NORMAL": 1, "TEXCOORD_0": 2},
            "indices": idx_acc,
            "material": mat_idx,
        })

    bin_blob = b"".join(bin_chunks)
    gltf: dict = {
        "asset": {"version": "2.0", "generator": "Olympus AoM MultiMat BRG->GLB Extractor v2"},
        "scene": 0,
        "scenes": [{"nodes": [0]}],
        "nodes": [{"mesh": 0, "name": out_path.stem}],
        "meshes": [{"primitives": primitives}],
        "materials": materials,
        "buffers": [{"byteLength": len(bin_blob)}],
        "bufferViews": buffer_views,
        "accessors": accessors,
    }
    if images:
        gltf["images"] = images
        gltf["samplers"] = [{"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497}]
        gltf["textures"] = textures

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
    return used_mats


def main() -> None:
    index = read_bar_index(BAR_PATH)
    tex_idx = build_tex_index()
    print(f"Indexados {len(index)} BRGs em {BAR_PATH.name} e {len(tex_idx)} texturas PNG oficiais.")
    extracted = 0
    with BAR_PATH.open("rb") as f:
        for slug, spec in GREEK_TARGETS.items():
            bundle_dir = OUT_ROOT / slug
            if slug == "farm":
                extracted += build_official_aom_farms(bundle_dir)
                continue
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
                parsed = parse_brg_multimat(raw)
                if not parsed:
                    print(f"[AVISO] Falha ao ler malha BRG: {brg_name}")
                    continue
                verts, norms, uvs, groups = parsed
                # Na Torre de Vigia (Era 1: building g watchtower.brg), o telhado original aponta para o
                # slot superior-esquerdo (tijolos/madeira). Quando houver textura HD customizada em
                # assets/textures/custom/building g towers.png, remapeia os 8 vértices exclusivos do telhado
                # para os azulejos azuis Egeus (superior-direito) da textura HD!
                if slug == "tower" and brg_name.lower() == "building g watchtower.brg":
                    custom_tower_tex = Path("/storage/emulated/0/Documents/age of mythology olympus/assets/textures/custom/building g towers.png")
                    if custom_tower_tex.exists():
                        uvs = list(uvs)
                        remapped_roof: set[int] = set()
                        for idx_list in groups.values():
                            for k in range(0, len(idx_list), 3):
                                ia, ib, ic = idx_list[k], idx_list[k + 1], idx_list[k + 2]
                                va, vb, vc = verts[ia], verts[ib], verts[ic]
                                cy = (va[1] + vb[1] + vc[1]) / 3.0
                                if cy > 6.2 and (norms[ia][1] + norms[ib][1] + norms[ic][1]) / 3.0 > 0.45:
                                    for vi in (ia, ib, ic):
                                        if vi in remapped_roof:
                                            continue
                                        u, v = uvs[vi]
                                        if u < 0.28 and 0.72 <= v <= 0.90:
                                            tu = max(0.0, min(1.0, (u - 0.017) / (0.240 - 0.017)))
                                            tv = max(0.0, min(1.0, (v - 0.746) / (0.867 - 0.746)))
                                            uvs[vi] = (0.515 + tu * (0.880 - 0.515), 0.846 + tv * (0.985 - 0.846))
                                            remapped_roof.add(vi)
                used = write_multimat_glb(bundle_dir / out_name, verts, norms, uvs, groups, tex_idx)
                extracted += 1
                print(f"[OK] {slug}/{out_name} <- {brg_name} | mats={used}")
    print(f"Concluido: {extracted} arquivos .glb multi-material gerados.")


if __name__ == "__main__":
    main()

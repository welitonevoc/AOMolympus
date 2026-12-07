#!/usr/bin/env python3
"""Inspeciona arquivo .glb (ossos, sockets, malhas, materiais, triângulos, AABB, animações).

Usa apenas biblioteca padrão do Python (roda nativo no Termux/AGY).
"""
import argparse
import json
import os
import struct
import sys

SOCKET_CANDIDATES = {
    "LEFTHAND", "RIGHTHAND", "TOPOFHEAD", "FRONTCHEST", "BACKCHEST",
    "FRONTABDOMEN", "LEFTFOOT", "RIGHTFOOT", "LEFTFOREARM", "RIGHTFOREARM",
    "HITPOINTBAR", "ATTACHPOINT", "CARRYPOINT", "LAUNCHPOINT",
}


def inspect_glb(path: str) -> dict:
    size_bytes = os.path.getsize(path)
    with open(path, "rb") as f:
        data = f.read()
    if len(data) < 20 or data[:4] != b"glTF":
        raise ValueError(f"Arquivo inválido (não é GLB 2.0): {path}")

    _, version, _ = struct.unpack("<III", data[:12])
    jlen, _ = struct.unpack("<II", data[12:20])
    gltf = json.loads(data[20 : 20 + jlen].decode("utf-8"))

    nodes = gltf.get("nodes", [])
    meshes = gltf.get("meshes", [])
    accessors = gltf.get("accessors", [])
    materials = gltf.get("materials", [])
    images = gltf.get("images", [])
    skins = gltf.get("skins", [])
    animations = gltf.get("animations", [])

    sockets = []
    node_names = []
    for i, n in enumerate(nodes):
        nm = n.get("name", f"node_{i}")
        node_names.append(nm)
        if nm.upper() in SOCKET_CANDIDATES or "ATTACH" in nm.upper() or "HAND" in nm.upper() or "HEAD" in nm.upper():
            sockets.append(nm)

    bones = []
    for sk in skins:
        for j_idx in sk.get("joints", []):
            if 0 <= j_idx < len(nodes):
                bones.append(nodes[j_idx].get("name", f"joint_{j_idx}"))

    total_tris = 0
    total_verts = 0
    bbox_min = [float("inf"), float("inf"), float("inf")]
    bbox_max = [float("-inf"), float("-inf"), float("-inf")]
    has_uv = False
    has_morphs = False
    mesh_infos = []

    for mi, m in enumerate(meshes):
        m_tris = 0
        m_verts = 0
        prims = m.get("primitives", [])
        for p in prims:
            attrs = p.get("attributes", {})
            if "TEXCOORD_0" in attrs:
                has_uv = True
            if p.get("targets"):
                has_morphs = True
            pos_idx = attrs.get("POSITION")
            if pos_idx is not None and 0 <= pos_idx < len(accessors):
                acc = accessors[pos_idx]
                m_verts += acc.get("count", 0)
                amn = acc.get("min")
                amx = acc.get("max")
                if amn and amx and len(amn) >= 3 and len(amx) >= 3:
                    for k in range(3):
                        bbox_min[k] = min(bbox_min[k], float(amn[k]))
                        bbox_max[k] = max(bbox_max[k], float(amx[k]))
            idx_acc_i = p.get("indices")
            if idx_acc_i is not None and 0 <= idx_acc_i < len(accessors):
                m_tris += accessors[idx_acc_i].get("count", 0) // 3
            elif pos_idx is not None and 0 <= pos_idx < len(accessors):
                m_tris += accessors[pos_idx].get("count", 0) // 3
        total_tris += m_tris
        total_verts += m_verts
        mesh_infos.append({"name": m.get("name", f"mesh_{mi}"), "verts": m_verts, "tris": m_tris, "primitives": len(prims)})

    dims = [0.0, 0.0, 0.0]
    if bbox_min[0] < float("inf"):
        dims = [round(bbox_max[k] - bbox_min[k], 4) for k in range(3)]
        bbox_min = [round(v, 4) for v in bbox_min]
        bbox_max = [round(v, 4) for v in bbox_max]
    else:
        bbox_min, bbox_max = None, None

    return {
        "file": path,
        "version": version,
        "size_kb": round(size_bytes / 1024.0, 2),
        "size_mb": round(size_bytes / (1024.0 * 1024.0), 4),
        "total_tris": total_tris,
        "total_verts": total_verts,
        "has_uv": has_uv,
        "has_morph_targets": has_morphs,
        "bbox_min": bbox_min,
        "bbox_max": bbox_max,
        "dimensions_xyz": dims,
        "meshes": mesh_infos,
        "materials": [m.get("name", f"mat_{i}") for i, m in enumerate(materials)],
        "images": [im.get("name", im.get("uri", f"img_{i}")) for i, im in enumerate(images)],
        "bones_count": len(bones),
        "bones": bones,
        "sockets_or_attach_nodes": sockets,
        "animations": [a.get("name", f"anim_{i}") for i, a in enumerate(animations)],
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Inspeciona um arquivo .glb do AoM Olympus.")
    ap.add_argument("glb", help="Caminho para o arquivo .glb")
    ap.add_argument("--json", action="store_true", help="Saída em JSON")
    args = ap.parse_args()

    if not os.path.isfile(args.glb):
        print(f"ERRO: arquivo não encontrado: {args.glb}", file=sys.stderr)
        return 1

    rep = inspect_glb(args.glb)
    if args.json:
        print(json.dumps(rep, indent=2, ensure_ascii=False))
        return 0

    print(f"=== inspect_glb :: {rep['file']} ===")
    print(f"Tamanho       : {rep['size_kb']} KB ({rep['size_mb']} MB)")
    print(f"Triângulos    : {rep['total_tris']} (vértices: {rep['total_verts']})")
    print(f"UV / Morphs   : UV={rep['has_uv']} | MorphTargets={rep['has_morph_targets']}")
    print(f"Dimensões XYZ : {rep['dimensions_xyz']} (min={rep['bbox_min']}, max={rep['bbox_max']})")
    mesh_summary = [f"{m['name']} ({m['tris']}t)" for m in rep["meshes"]]
    print(f"Malhas ({len(rep['meshes'])})    : {mesh_summary}")
    print(f"Materiais ({len(rep['materials'])}) : {rep['materials']}")
    print(f"Imagens ({len(rep['images'])})   : {rep['images']}")
    print(f"Ossos ({rep['bones_count']})     : {rep['bones'][:12]}{'...' if rep['bones_count'] > 12 else ''}")
    print(f"Sockets/Nós   : {rep['sockets_or_attach_nodes']}")
    print(f"Animações ({len(rep['animations'])}) : {rep['animations']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

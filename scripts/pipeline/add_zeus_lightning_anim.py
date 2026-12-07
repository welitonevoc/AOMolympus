#!/usr/bin/env python3
"""Adiciona a animação Cast_Lightning ao avatar_zeus_base-animated.glb."""

import json
import math
import os
import struct
from typing import Dict, List, Tuple

GLB_PATH = "models/civilizations/greek/avatar_zeus/avatar_zeus_base-animated.glb"
ANIM_NAME = "Cast_Lightning"


def euler_to_quat(rx_deg: float, ry_deg: float, rz_deg: float) -> Tuple[float, float, float, float]:
    """Converte ângulos de Euler XYZ (em graus) para quaternion (x, y, z, w)."""
    rx = math.radians(rx_deg) * 0.5
    ry = math.radians(ry_deg) * 0.5
    rz = math.radians(rz_deg) * 0.5
    cx, sx = math.cos(rx), math.sin(rx)
    cy, sy = math.cos(ry), math.sin(ry)
    cz, sz = math.cos(rz), math.sin(rz)
    return (
        sx * cy * cz + cx * sy * sz,
        cx * sy * cz - sx * cy * sz,
        cx * cy * sz + sx * sy * cz,
        cx * cy * cz - sx * sy * sz,
    )


def quat_mul(
    a: Tuple[float, float, float, float], b: Tuple[float, float, float, float]
) -> Tuple[float, float, float, float]:
    """Multiplica dois quaternions (x, y, z, w)."""
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return (
        aw * bx + ax * bw + ay * bz - az * by,
        aw * by - ax * bz + ay * bw + az * bx,
        aw * bz + ax * by - ay * bx + az * bw,
        aw * bw - ax * bx - ay * by - az * bz,
    )


def pad4(data: bytearray) -> bytearray:
    """Alinha buffer em múltiplos de 4 bytes."""
    rem = len(data) % 4
    if rem:
        data.extend(b"\x00" * (4 - rem))
    return data


def add_accessor(
    gltf: dict,
    bin_buf: bytearray,
    raw_bytes: bytes,
    component_type: int,
    acc_type: str,
    count: int,
    min_vals: List[float] = None,
    max_vals: List[float] = None,
) -> int:
    """Adiciona bufferView + accessor ao glTF e retorna o índice do accessor."""
    pad4(bin_buf)
    offset = len(bin_buf)
    bin_buf.extend(raw_bytes)
    bv_idx = len(gltf["bufferViews"])
    gltf["bufferViews"].append({
        "buffer": 0,
        "byteOffset": offset,
        "byteLength": len(raw_bytes),
    })
    acc = {
        "bufferView": bv_idx,
        "componentType": component_type,
        "count": count,
        "type": acc_type,
    }
    if min_vals is not None:
        acc["min"] = min_vals
    if max_vals is not None:
        acc["max"] = max_vals
    acc_idx = len(gltf["accessors"])
    gltf["accessors"].append(acc)
    return acc_idx


def main() -> None:
    with open(GLB_PATH, "rb") as f:
        magic, version, _ = struct.unpack("<III", f.read(12))
        if magic != 0x46546C67:
            raise ValueError("Arquivo não é um GLB válido")
        json_len, json_type = struct.unpack("<II", f.read(8))
        gltf = json.loads(f.read(json_len).decode("utf-8"))
        bin_len, bin_type = struct.unpack("<II", f.read(8))
        bin_buf = bytearray(f.read(bin_len))

    # Mapeia nome do osso -> índice do nó
    nodes = gltf["nodes"]
    bone_map: Dict[str, int] = {}
    for idx in gltf["skins"][0]["joints"]:
        name = nodes[idx].get("name")
        if name:
            bone_map[name] = idx

    # Remove animação anterior com mesmo nome, se existir
    gltf["animations"] = [a for a in gltf.get("animations", []) if a.get("name") != ANIM_NAME]

    times = [0.0, 0.25, 0.45, 0.70, 1.20]
    time_bytes = struct.pack(f"<{len(times)}f", *times)
    time_acc = add_accessor(gltf, bin_buf, time_bytes, 5126, "SCALAR", len(times), [times[0]], [times[-1]])

    # Deltas Euler (graus) por osso em cada keyframe: [t0, t1, t2, t3, t4]
    rot_tracks: Dict[str, List[Tuple[float, float, float]]] = {
        "pelvis":     [(0, 0, 0), (0, -15, -5), (0, 20, 8), (0, 15, 5), (0, 0, 0)],
        "spine_01":   [(0, 0, 0), (-5, -10, 0), (10, 12, 0), (6, 8, 0), (0, 0, 0)],
        "spine_02":   [(0, 0, 0), (-8, -12, 0), (12, 15, 0), (8, 10, 0), (0, 0, 0)],
        "spine_03":   [(0, 0, 0), (-5, -10, 0), (8, 12, 0), (5, 8, 0), (0, 0, 0)],
        "head":       [(0, 0, 0), (5, 18, 0), (-8, -15, 0), (-5, -10, 0), (0, 0, 0)],
        "clavicle_r": [(0, 0, 0), (0, 0, 15), (0, 0, -10), (0, 0, -8), (0, 0, 0)],
        "upperarm_r": [(0, 0, 0), (-110, 25, 20), (15, -15, -75), (10, -10, -65), (0, 0, 0)],
        "lowerarm_r": [(0, 0, 0), (-45, 0, 0), (-10, 0, 0), (-15, 0, 0), (0, 0, 0)],
        "hand_r":     [(0, 0, 0), (15, 0, 0), (-20, 0, 0), (-10, 0, 0), (0, 0, 0)],
        "clavicle_l": [(0, 0, 0), (0, 0, -10), (0, 0, 10), (0, 0, 5), (0, 0, 0)],
        "upperarm_l": [(0, 0, 0), (20, 10, 35), (-25, -15, 25), (-15, -10, 20), (0, 0, 0)],
        "lowerarm_l": [(0, 0, 0), (-30, 0, 0), (-40, 0, 0), (-25, 0, 0), (0, 0, 0)],
    }

    samplers = []
    channels = []

    for bone_name, deltas in rot_tracks.items():
        if bone_name not in bone_map:
            continue
        node_idx = bone_map[bone_name]
        rest = tuple(nodes[node_idx].get("rotation", [0.0, 0.0, 0.0, 1.0]))
        quats = []
        for rx, ry, rz in deltas:
            q = quat_mul(rest, euler_to_quat(rx, ry, rz))
            quats.extend(q)
        q_bytes = struct.pack(f"<{len(quats)}f", *quats)
        out_acc = add_accessor(gltf, bin_buf, q_bytes, 5126, "VEC4", len(times))
        samp_idx = len(samplers)
        samplers.append({
            "input": time_acc,
            "interpolation": "LINEAR",
            "output": out_acc,
        })
        channels.append({
            "sampler": samp_idx,
            "target": {"node": node_idx, "path": "rotation"},
        })

    gltf["animations"].append({
        "name": ANIM_NAME,
        "channels": channels,
        "samplers": samplers,
    })

    pad4(bin_buf)
    gltf["buffers"][0]["byteLength"] = len(bin_buf)

    json_bytes = bytearray(json.dumps(gltf, separators=(",", ":")).encode("utf-8"))
    while len(json_bytes) % 4 != 0:
        json_bytes.extend(b" ")

    total_len = 12 + 8 + len(json_bytes) + 8 + len(bin_buf)
    with open(GLB_PATH, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, version, total_len))
        f.write(struct.pack("<II", len(json_bytes), 0x4E4F534A))
        f.write(json_bytes)
        f.write(struct.pack("<II", len(bin_buf), 0x004E4942))
        f.write(bin_buf)

    print(f"Animação '{ANIM_NAME}' adicionada em {GLB_PATH} ({len(channels)} canais).")


if __name__ == "__main__":
    main()

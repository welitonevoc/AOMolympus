#!/usr/bin/env python3
"""Generate quiver_lightning.glb and lightning_bolt.glb procedurally for Archer Zeus Lightning."""

import json
import math
import struct
import sys
from pathlib import Path

import numpy as np
from pygltflib import (
    GLTF2, Scene, Node, Mesh, Primitive, Accessor, BufferView, Buffer,
    Material, PbrMetallicRoughness, Texture, TextureInfo, Image as GLTFImage,
    Attributes, VEC3, VEC2, SCALAR, UNSIGNED_SHORT, FLOAT,
    ARRAY_BUFFER, ELEMENT_ARRAY_BUFFER,
)

OUT_DIR = Path("models/civilizations/greek/archer_zeus_lightning/accessories")
OUT_DIR.mkdir(parents=True, exist_ok=True)


def create_buffer(data: np.ndarray, component_type: int) -> tuple:
    """Add vertex/normal/uv/index data to buffer and return (bv_idx, byte_offset)."""
    # Called sequentially - simple inline for now
    pass


def build_mesh_with_buffer(gltf: GLTF2, name: str, vertices: np.ndarray,
                           normals: np.ndarray, uvs: np.ndarray, indices: np.ndarray,
                           material_idx: int) -> int:
    vert_bytes = vertices.astype(np.float32).tobytes()
    norm_bytes = normals.astype(np.float32).tobytes()
    uv_bytes = uvs.astype(np.float32).tobytes()
    idx_bytes = indices.astype(np.uint16).tobytes()

    buf = gltf.buffers[0]
    byte_offset = buf.byteLength

    for data_bytes in (vert_bytes, norm_bytes, uv_bytes, idx_bytes):
        buf.byteLength += len(data_bytes)
        if not hasattr(buf, '_binary_blob') or buf._binary_blob is None:
            buf._binary_blob = bytearray()
        buf._binary_blob.extend(data_bytes)

    # Buffer views
    bv_pos = BufferView(buffer=0, byteOffset=byte_offset, byteLength=len(vert_bytes), target=ARRAY_BUFFER)
    gltf.bufferViews.append(bv_pos)
    bv_idx = len(gltf.bufferViews) - 1

    bv_norm = BufferView(buffer=0, byteOffset=byte_offset + len(vert_bytes), byteLength=len(norm_bytes), target=ARRAY_BUFFER)
    gltf.bufferViews.append(bv_norm)
    bv_norm_idx = len(gltf.bufferViews) - 1

    bv_uv = BufferView(buffer=0, byteOffset=byte_offset + len(vert_bytes) + len(norm_bytes), byteLength=len(uv_bytes), target=ARRAY_BUFFER)
    gltf.bufferViews.append(bv_uv)
    bv_uv_idx = len(gltf.bufferViews) - 1

    bv_idx_view = BufferView(buffer=0, byteOffset=byte_offset + len(vert_bytes) + len(norm_bytes) + len(uv_bytes), byteLength=len(idx_bytes), target=ELEMENT_ARRAY_BUFFER)
    gltf.bufferViews.append(bv_idx_view)
    bv_idx_view_idx = len(gltf.bufferViews) - 1

    # Accessors
    acc_pos = Accessor(bufferView=bv_idx, byteOffset=0, componentType=FLOAT, count=len(vertices),
                       type="VEC3", min=vertices.min(axis=0).tolist(), max=vertices.max(axis=0).tolist())
    gltf.accessors.append(acc_pos)

    acc_norm = Accessor(bufferView=bv_norm_idx, byteOffset=0, componentType=FLOAT, count=len(normals),
                        type="VEC3", min=normals.min(axis=0).tolist(), max=normals.max(axis=0).tolist())
    gltf.accessors.append(acc_norm)

    acc_uv = Accessor(bufferView=bv_uv_idx, byteOffset=0, componentType=FLOAT, count=len(uvs),
                      type="VEC2", min=uvs.min(axis=0).tolist(), max=uvs.max(axis=0).tolist())
    gltf.accessors.append(acc_uv)

    acc_indices = Accessor(bufferView=bv_idx_view_idx, byteOffset=0, componentType=UNSIGNED_SHORT,
                           count=len(indices), type="SCALAR")
    gltf.accessors.append(acc_indices)

    prim = Primitive(
        attributes=Attributes(POSITION=len(gltf.accessors) - 4, NORMAL=len(gltf.accessors) - 3,
                              TEXCOORD_0=len(gltf.accessors) - 2),
        indices=len(gltf.accessors) - 1,
        material=material_idx,
    )
    mesh = Mesh(name=name, primitives=[prim])
    gltf.meshes.append(mesh)
    return len(gltf.meshes) - 1


def create_accessory_material(gltf: GLTF2, name: str, base_color: list, metallic: float,
                              roughness: float, emissive: list = None, emissive_strength: float = 1.0) -> int:
    pbr = PbrMetallicRoughness(baseColorFactor=base_color, metallicFactor=metallic,
                               roughnessFactor=roughness)
    mat = Material(name=name, pbrMetallicRoughness=pbr)
    if emissive:
        mat.emissiveFactor = [c * emissive_strength for c in emissive]
    gltf.materials.append(mat)
    return len(gltf.materials) - 1


def add_node_with_mesh(gltf: GLTF2, name: str, mesh_idx: int, translation=None,
                       rotation=None, scale=None, parent_idx: int = None) -> int:
    node = Node(name=name)
    if mesh_idx is not None:
        node.mesh = mesh_idx
    if translation:
        node.translation = translation
    if rotation:
        node.rotation = rotation
    if scale:
        node.scale = scale
    gltf.nodes.append(node)
    node_idx = len(gltf.nodes) - 1
    if parent_idx is not None:
        if gltf.nodes[parent_idx].children is None:
            gltf.nodes[parent_idx].children = []
        gltf.nodes[parent_idx].children.append(node_idx)
    return node_idx


def create_lightning_bolt(length=0.6, segments=6, radius=0.02):
    """Create a lightning bolt mesh (zigzag tube)."""
    vertices = []
    normals = []
    uvs = []
    indices = []

    points = []
    for i in range(segments + 1):
        t = i / segments
        zigzag = 0.05 * math.sin(t * math.pi * 4)
        points.append([zigzag, -t * length, 0])

    for i, pt in enumerate(points):
        if i == 0:
            dir_vec = np.array(points[1]) - np.array(points[0])
        elif i == len(points) - 1:
            dir_vec = np.array(points[-1]) - np.array(points[-2])
        else:
            dir_vec = np.array(points[i+1]) - np.array(points[i-1])
        dir_vec = dir_vec / (np.linalg.norm(dir_vec) + 1e-6)
        up = np.array([0, 1, 0])
        right = np.cross(dir_vec, up)
        if np.linalg.norm(right) < 0.1:
            right = np.array([1, 0, 0])
        right = right / np.linalg.norm(right)
        up_vec = np.cross(right, dir_vec)

        for s in range(6):
            angle = 2 * math.pi * s / 6
            offset = radius * (math.cos(angle) * right + math.sin(angle) * up_vec)
            vert = np.array(pt) + offset
            vertices.append(vert.tolist())
            normals.append((offset / radius).tolist())
            uvs.append([s / 6, i / segments])

    for i in range(segments):
        for s in range(6):
            a = i * 6 + s
            b = i * 6 + (s + 1) % 6
            c = (i + 1) * 6 + s
            d = (i + 1) * 6 + (s + 1) % 6
            indices.extend([a, c, b, b, c, d])

    return (np.array(vertices, np.float32), np.array(normals, np.float32),
            np.array(uvs, np.float32), np.array(indices, np.uint16))


def create_quiver(width=0.15, height=0.5, depth=0.08, bolt_count=8):
    """Create a quiver mesh (cylinder-like container) with lightning bolt handles sticking out."""
    vertices = []
    normals = []
    uvs = []
    indices = []

    # Cylinder for quiver body
    rings = 12
    segments = 6
    for ring in range(rings + 1):
        lat = math.pi * 0.5 * ring / rings
        sin_l = math.sin(lat)
        cos_l = math.cos(lat)
        for seg in range(segments + 1):
            ang = 2 * math.pi * seg / segments
            x = width * math.cos(ang)
            z = width * math.sin(ang)
            y = -height / 2 + (height * ring / rings)
            vertices.append([x, y, z])
            normals.append([sin_l * math.cos(ang), cos_l, sin_l * math.sin(ang)])
            uvs.append([seg / segments, ring / rings])

    for ring in range(rings):
        for seg in range(segments):
            a = ring * (segments + 1) + seg
            b = a + 1
            c = (ring + 1) * (segments + 1) + seg
            d = c + 1
            indices.extend([a, c, b, b, c, d])

    # Add top cap
    top_center = len(vertices)
    vertices.append([0, height / 2, 0])
    normals.append([0, 1, 0])
    uvs.append([0.5, 0])
    for seg in range(segments + 1):
        ang = 2 * math.pi * seg / segments
        x = width * math.cos(ang)
        z = width * math.sin(ang)
        vertices.append([x, height / 2, z])
        normals.append([0, 1, 0])
        uvs.append([0.5 + 0.5 * math.cos(ang), 0.5 + 0.5 * math.sin(ang)])
        if seg > 0:
            indices.extend([top_center, top_center + seg, top_center + seg + 1])

    # Add bottom cap
    bottom_center = len(vertices)
    vertices.append([0, -height / 2, 0])
    normals.append([0, -1, 0])
    uvs.append([0.5, 1])
    for seg in range(segments + 1):
        ang = 2 * math.pi * seg / segments
        x = width * math.cos(ang)
        z = width * math.sin(ang)
        vertices.append([x, -height / 2, z])
        normals.append([0, -1, 0])
        uvs.append([0.5 + 0.5 * math.cos(ang), 0.5 - 0.5 * math.sin(ang)])
        if seg > 0:
            indices.extend([bottom_center, bottom_center + seg + 1, bottom_center + seg])

    # Add lightning bolts sticking out
    bolt_start_y = height / 2
    for i in range(bolt_count):
        ang = 2 * math.pi * i / bolt_count
        bx = width * math.cos(ang)
        bz = width * math.sin(ang)
        # Small cylinder base for each bolt
        for seg in range(4):
            s_ang = 2 * math.pi * seg / 4
            sx = bx + 0.02 * math.cos(s_ang)
            sz = bz + 0.02 * math.sin(s_ang)
            vertices.append([sx, bolt_start_y, sz])
            normals.append([0, 1, 0])
            uvs.append([seg / 4, 0])

    return (np.array(vertices, np.float32), np.array(normals, np.float32),
            np.array(uvs, np.float32), np.array(indices, np.uint16))


def save_glb(gltf: GLTF2, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    if hasattr(gltf.buffers[0], '_binary_blob'):
        gltf.buffers[0].byteLength = len(gltf.buffers[0]._binary_blob)
        gltf.set_binary_blob(bytes(gltf.buffers[0]._binary_blob))
    gltf.save_binary(str(path))


def main():
    # Initialize gltf
    gltf = GLTF2()
    gltf.asset = {"version": "2.0", "generator": "ZeusLightningAccessories"}
    gltf.scenes = [Scene(nodes=[])]
    gltf.nodes = []
    gltf.meshes = []
    gltf.materials = []
    gltf.textures = []
    gltf.images = []
    gltf.accessors = []
    gltf.bufferViews = []
    gltf.buffers = [Buffer(byteLength=0)]

    # Materials
    quiver_mat = create_accessory_material(gltf, "QuiverLightning", [0.8, 0.6, 0.3, 1.0], 0.2, 0.6)
    bolt_mat = create_accessory_material(gltf, "LightningBolt", [1.0, 1.0, 1.0, 1.0], 0.0, 0.1,
                                         emissive=[0.18, 0.78, 1.0], emissive_strength=3.0)

    # --- Quiver full of lightning bolts ---
    q_verts, q_norms, q_uvs, q_idx = create_quiver(width=0.12, height=0.55, depth=0.06, bolt_count=8)
    quiver_mesh_idx = build_mesh_with_buffer(gltf, "QuiverLightning", q_verts, q_norms, q_uvs, q_idx, quiver_mat)
    root_idx = add_node_with_mesh(gltf, "QuiverLightning_Root", quiver_mesh_idx, translation=[0, 0, 0])
    gltf.scenes[0].nodes = [root_idx]

    save_glb(gltf, OUT_DIR / "quiver_lightning.glb")
    print(f"Saved quiver_lightning.glb ({OUT_DIR / 'quiver_lightning.glb'})")

    # --- Lightning bolt ---
    gltf2 = GLTF2()
    gltf2.asset = {"version": "2.0", "generator": "ZeusLightningAccessories"}
    gltf2.scenes = [Scene(nodes=[])]
    gltf2.nodes = []
    gltf2.meshes = []
    gltf2.materials = []
    gltf2.textures = []
    gltf2.images = []
    gltf2.accessors = []
    gltf2.bufferViews = []
    gltf2.buffers = [Buffer(byteLength=0)]

    bolt_mat2 = create_accessory_material(gltf2, "LightningBolt", [1.0, 1.0, 1.0, 1.0], 0.0, 0.1,
                                          emissive=[0.18, 0.78, 1.0], emissive_strength=3.0)

    b_verts, b_norms, b_uvs, b_idx = create_lightning_bolt(length=0.8, segments=8, radius=0.03)
    bolt_mesh_idx = build_mesh_with_buffer(gltf2, "LightningBolt", b_verts, b_norms, b_uvs, b_idx, bolt_mat2)
    bolt_root_idx = add_node_with_mesh(gltf2, "LightningBolt_Root", bolt_mesh_idx, translation=[0, 0, 0])
    gltf2.scenes[0].nodes = [bolt_root_idx]

    save_glb(gltf2, OUT_DIR / "lightning_bolt.glb")
    print(f"Saved lightning_bolt.glb ({OUT_DIR / 'lightning_bolt.glb'})")


if __name__ == "__main__":
    main()

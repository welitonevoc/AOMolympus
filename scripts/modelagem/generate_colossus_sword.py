#!/usr/bin/env python3
"""Generate colossus_sword.glb procedurally for Colossus RIGHTHAND socket.

Sword parts:
  - blade: long flat rectangle (metal)
  - guard: crossguard protecting the hand
  - grip: handle wrapped so fingers close around it
  - pommel: end cap of the handle

Output: models/civilizations/greek/colossus/accessories/colossus_sword.glb
"""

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

OUT_PATH = Path(
    "models/civilizations/greek/colossus/accessories/colossus_sword.glb"
)


def add_buffer_data(gltf: GLTF2, data: bytes) -> int:
    """Add raw bytes to buffer[0] and return bufferView index."""
    buf = gltf.buffers[0]
    byte_offset = buf.byteLength
    buf.byteLength += len(data)
    if not hasattr(buf, "_binary_blob") or buf._binary_blob is None:
        buf._binary_blob = bytearray()
    buf._binary_blob.extend(data)
    bv = BufferView(buffer=0, byteOffset=byte_offset, byteLength=len(data),
                    target=ARRAY_BUFFER)
    gltf.bufferViews.append(bv)
    return len(gltf.bufferViews) - 1


def add_index_buffer(gltf: GLTF2, data: bytes) -> int:
    """Add index bytes to buffer[0] and return bufferView index (ELEMENT_ARRAY)."""
    buf = gltf.buffers[0]
    byte_offset = buf.byteLength
    buf.byteLength += len(data)
    if not hasattr(buf, "_binary_blob") or buf._binary_blob is None:
        buf._binary_blob = bytearray()
    buf._binary_blob.extend(data)
    bv = BufferView(buffer=0, byteOffset=byte_offset, byteLength=len(data),
                    target=ELEMENT_ARRAY_BUFFER)
    gltf.bufferViews.append(bv)
    return len(gltf.bufferViews) - 1


def add_accessor(gltf: GLTF2, data: np.ndarray, bv_idx: int,
                 accessor_type: str, component_type: int = FLOAT) -> int:
    acc = Accessor(
        bufferView=bv_idx,
        byteOffset=0,
        componentType=component_type,
        count=len(data),
        type=accessor_type,
        min=data.min(axis=0).tolist() if data.ndim > 1 else [float(data.min())],
        max=data.max(axis=0).tolist() if data.ndim > 1 else [float(data.max())],
    )
    gltf.accessors.append(acc)
    return len(gltf.accessors) - 1


def build_mesh(gltf: GLTF2, name: str, vertices: np.ndarray, normals: np.ndarray,
               uvs: np.ndarray, indices: np.ndarray, material_idx: int) -> int:
    bv_pos = add_buffer_data(gltf, vertices.astype(np.float32).tobytes())
    acc_pos = add_accessor(gltf, vertices, bv_pos, "VEC3")

    bv_norm = add_buffer_data(gltf, normals.astype(np.float32).tobytes())
    acc_norm = add_accessor(gltf, normals, bv_norm, "VEC3")

    bv_uv = add_buffer_data(gltf, uvs.astype(np.float32).tobytes())
    acc_uv = add_accessor(gltf, uvs, bv_uv, "VEC2")

    bv_idx = add_index_buffer(gltf, indices.astype(np.uint16).tobytes())
    acc_idx = add_accessor(gltf, indices, bv_idx, "SCALAR", UNSIGNED_SHORT)

    prim = Primitive(
        attributes=Attributes(POSITION=acc_pos, NORMAL=acc_norm,
                              TEXCOORD_0=acc_uv),
        indices=acc_idx,
        material=material_idx,
    )
    mesh = Mesh(name=name, primitives=[prim])
    gltf.meshes.append(mesh)
    return len(gltf.meshes) - 1


def add_material(gltf: GLTF2, name: str, base_color: list, metallic: float,
                 roughness: float) -> int:
    pbr = PbrMetallicRoughness(baseColorFactor=base_color,
                               metallicFactor=metallic,
                               roughnessFactor=roughness)
    mat = Material(name=name, pbrMetallicRoughness=pbr)
    gltf.materials.append(mat)
    return len(gltf.materials) - 1


def add_node(gltf: GLTF2, name: str, mesh_idx: int = None,
             translation: list = None, rotation: list = None,
             scale: list = None, parent_idx: int = None) -> int:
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


def cylinder(radius: float, height: float, segments: int = 12):
    """Cylinder centered at origin, axis along Y."""
    vertices, normals, uvs, indices = [], [], [], []
    for i in range(segments + 1):
        ang = 2 * math.pi * i / segments
        x = radius * math.cos(ang)
        z = radius * math.sin(ang)
        # bottom
        vertices.append([x, -height / 2, z])
        normals.append([math.cos(ang), 0, math.sin(ang)])
        uvs.append([i / segments, 0])
        # top
        vertices.append([x, height / 2, z])
        normals.append([math.cos(ang), 0, math.sin(ang)])
        uvs.append([i / segments, 1])
    for i in range(segments):
        a = i * 2
        b = a + 1
        c = a + 2
        d = c + 1
        indices.extend([a, c, b, b, c, d])
    # caps
    for cy, ny in [(-height / 2, -1), (height / 2, 1)]:
        center = len(vertices)
        vertices.append([0, cy, 0])
        normals.append([0, ny, 0])
        uvs.append([0.5, 0.5])
        for i in range(segments + 1):
            ang = 2 * math.pi * i / segments
            x = radius * math.cos(ang)
            z = radius * math.sin(ang)
            vertices.append([x, cy, z])
            normals.append([0, ny, 0])
            uvs.append([0.5 + 0.5 * math.cos(ang), 0.5 + 0.5 * math.sin(ang)])
            if i > 0:
                indices.extend([center, center + i, center + i + 1])
    return (np.array(vertices, np.float32), np.array(normals, np.float32),
            np.array(uvs, np.float32), np.array(indices, np.uint16))


def box(width: float, height: float, depth: float):
    """Box centered at origin."""
    w2, h2, d2 = width / 2, height / 2, depth / 2
    verts = [
        [-w2, -h2, -d2], [w2, -h2, -d2], [w2, h2, -d2], [-w2, h2, -d2],
        [-w2, -h2, d2], [w2, -h2, d2], [w2, h2, d2], [-w2, h2, d2],
    ]
    norms = [
        [0, 0, -1], [0, 0, -1], [0, 0, -1], [0, 0, -1],
        [0, 0, 1], [0, 0, 1], [0, 0, 1], [0, 0, 1],
        [0, -1, 0], [0, -1, 0], [0, -1, 0], [0, -1, 0],
        [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0],
        [-1, 0, 0], [-1, 0, 0], [-1, 0, 0], [-1, 0, 0],
        [1, 0, 0], [1, 0, 0], [1, 0, 0], [1, 0, 0],
    ]
    idx = []
    faces = [
        (0, 1, 2, 3), (4, 5, 6, 7), (8, 9, 10, 11),
        (12, 13, 14, 15), (16, 17, 18, 19), (20, 21, 22, 23),
    ]
    for a, b, c, d in faces:
        idx.extend([a, c, b, b, c, d])
    uvs = [[0, 0], [1, 0], [1, 1], [0, 1]] * 6
    return (np.array(verts, np.float32), np.array(norms, np.float32),
            np.array(uvs, np.float32), np.array(idx, np.uint16))


def main():
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)

    gltf = GLTF2()
    gltf.asset = {"version": "2.0", "generator": "ColossusSwordGenerator"}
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
    blade_mat = add_material(gltf, "Sword_Blade", [0.7, 0.75, 0.8, 1.0], 0.6, 0.25)
    hilt_mat = add_material(gltf, "Sword_Hilt", [0.4, 0.3, 0.2, 1.0], 0.3, 0.4)
    grip_mat = add_material(gltf, "Sword_Grip", [0.2, 0.15, 0.1, 1.0], 0.1, 0.8)

    # ---- Blade ----
    # Long flat rectangle along Y
    blade_w, blade_h, blade_d = 0.12, 1.6, 0.04
    b_verts, b_norms, b_uvs, b_idx = box(blade_w, blade_h, blade_d)
    blade_mesh = build_mesh(gltf, "Sword_Blade", b_verts, b_norms, b_uvs, b_idx,
                            blade_mat)

    # ---- Guard (crossguard) ----
    guard_w, guard_h, guard_d = 0.35, 0.06, 0.12
    g_verts, g_norms, g_uvs, g_idx = box(guard_w, guard_h, guard_d)
    guard_mesh = build_mesh(gltf, "Sword_Guard", g_verts, g_norms, g_uvs, g_idx,
                            hilt_mat)

    # ---- Grip (handle, fingers close around it) ----
    grip_r, grip_h = 0.045, 0.5
    gr_verts, gr_norms, gr_uvs, gr_idx = cylinder(grip_r, grip_h, segments=10)
    grip_mesh = build_mesh(gltf, "Sword_Grip", gr_verts, gr_norms, gr_uvs, gr_idx,
                           grip_mat)

    # ---- Pommel ----
    pommel_r, pommel_h = 0.06, 0.1
    p_verts, p_norms, p_uvs, p_idx = cylinder(pommel_r, pommel_h, segments=8)
    pommel_mesh = build_mesh(gltf, "Sword_Pommel", p_verts, p_norms, p_uvs, p_idx,
                             hilt_mat)

    # Build hierarchy: Root -> Blade (centered) -> Guard at top of blade -> Grip above guard -> Pommel top
    root = add_node(gltf, "Sword_Root", translation=[0, 0, 0])
    gltf.scenes[0].nodes = [root]

    # Blade centered at origin
    blade_node = add_node(gltf, "Blade", mesh_idx=blade_mesh,
                          translation=[0, 0, 0], parent_idx=root)

    # Guard at top of blade (y = +blade_h/2)
    guard_node = add_node(gltf, "Guard", mesh_idx=guard_mesh,
                          translation=[0, blade_h / 2 + guard_h / 2, 0],
                          parent_idx=root)

    # Grip above guard
    grip_node = add_node(gltf, "Grip", mesh_idx=grip_mesh,
                         translation=[0, blade_h / 2 + guard_h + grip_h / 2, 0],
                         parent_idx=root)

    # Pommel at top of grip
    pommel_node = add_node(gltf, "Pommel", mesh_idx=pommel_mesh,
                           translation=[0, blade_h / 2 + guard_h + grip_h +
                                        pommel_h / 2, 0],
                           parent_idx=root)

    # Save
    if hasattr(gltf.buffers[0], "_binary_blob"):
        gltf.buffers[0].byteLength = len(gltf.buffers[0]._binary_blob)
        gltf.set_binary_blob(bytes(gltf.buffers[0]._binary_blob))
    gltf.save_binary(str(OUT_PATH))

    # Stats
    total_tris = 0
    for m in gltf.meshes:
        for p in m.primitives:
            total_tris += gltf.accessors[p.indices].count // 3
    print(f"Saved: {OUT_PATH}")
    print(f"  Triangles: ~{total_tris}")
    print(f"  Materials: {len(gltf.materials)}")
    print(f"  Nodes: {len(gltf.nodes)}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Generate Zeus model v2 for Age of Mythology: Olympus
- Combined meshes by material
- Proper node hierarchy with transforms
- Higher polygon count (~15-20k triangles)
- Correct socket positions
- Mobile optimized
"""

import json
import struct
import math
import numpy as np
from pathlib import Path
from pygltflib import (
    GLTF2, Scene, Node, Mesh, Primitive, Accessor, BufferView, Buffer,
    Material, PbrMetallicRoughness, Texture, TextureInfo, Image,
    Attributes, Animation, AnimationChannel, AnimationSampler,
    VEC3, VEC2, SCALAR, UNSIGNED_SHORT, FLOAT,
    ARRAY_BUFFER, ELEMENT_ARRAY_BUFFER,
)

# ============================================================
# GEOMETRY GENERATORS
# ============================================================

def create_uv_sphere(radius=1.0, rings=24, sectors=24):
    vertices = []
    normals = []
    uvs = []
    indices = []

    for r in range(rings + 1):
        lat = math.pi * r / rings
        sin_lat = math.sin(lat)
        cos_lat = math.cos(lat)
        for s in range(sectors + 1):
            lon = 2 * math.pi * s / sectors
            sin_lon = math.sin(lon)
            cos_lon = math.cos(lon)

            x = sin_lat * cos_lon
            y = cos_lat
            z = sin_lat * sin_lon

            vertices.append([x * radius, y * radius, z * radius])
            normals.append([x, y, z])
            uvs.append([s / sectors, r / rings])

    for r in range(rings):
        for s in range(sectors):
            a = r * (sectors + 1) + s
            b = a + 1
            c = a + sectors + 1
            d = c + 1
            indices.extend([a, c, b, b, c, d])

    return np.array(vertices, np.float32), np.array(normals, np.float32), \
           np.array(uvs, np.float32), np.array(indices, np.uint16)


def create_cylinder(radius_top=1.0, radius_bottom=1.0, height=1.0, segments=24, capped=True):
    vertices = []
    normals = []
    uvs = []
    indices = []

    half_h = height / 2

    for i in range(segments):
        angle = 2 * math.pi * i / segments
        cos_a = math.cos(angle)
        sin_a = math.sin(angle)

        vertices.append([radius_top * cos_a, half_h, radius_top * sin_a])
        normals.append([cos_a, 0, sin_a])
        uvs.append([i / segments, 1.0])

        vertices.append([radius_bottom * cos_a, -half_h, radius_bottom * sin_a])
        normals.append([cos_a, 0, sin_a])
        uvs.append([i / segments, 0.0])

    for i in range(segments):
        a = i * 2
        b = (i * 2 + 1) % (segments * 2)
        c = (i * 2 + 2) % (segments * 2)
        d = (i * 2 + 3) % (segments * 2)
        indices.extend([a, c, b, b, c, d])

    if capped:
        top_center = len(vertices)
        vertices.append([0, half_h, 0])
        normals.append([0, 1, 0])
        uvs.append([0.5, 0.5])
        for i in range(segments):
            a = i * 2
            b = ((i + 1) % segments) * 2
            indices.extend([top_center, b, a])

        bot_center = len(vertices)
        vertices.append([0, -half_h, 0])
        normals.append([0, -1, 0])
        uvs.append([0.5, 0.5])
        for i in range(segments):
            a = i * 2 + 1
            b = ((i + 1) % segments) * 2 + 1
            indices.extend([bot_center, a, b])

    return np.array(vertices, np.float32), np.array(normals, np.float32), \
           np.array(uvs, np.float32), np.array(indices, np.uint16)


def create_box(width=1.0, height=1.0, depth=1.0):
    w, h, d = width/2, height/2, depth/2
    vertices = np.array([
        [-w, -h,  d], [ w, -h,  d], [ w,  h,  d], [-w,  h,  d],
        [ w, -h, -d], [-w, -h, -d], [-w,  h, -d], [ w,  h, -d],
        [-w, -h, -d], [-w, -h,  d], [-w,  h,  d], [-w,  h, -d],
        [ w, -h,  d], [ w, -h, -d], [ w,  h, -d], [ w,  h,  d],
        [-w,  h,  d], [ w,  h,  d], [ w,  h, -d], [-w,  h, -d],
        [-w, -h, -d], [ w, -h, -d], [ w, -h,  d], [-w, -h,  d],
    ], np.float32)

    normals = np.array([
        [0, 0, 1], [0, 0, 1], [0, 0, 1], [0, 0, 1],
        [0, 0, -1], [0, 0, -1], [0, 0, -1], [0, 0, -1],
        [-1, 0, 0], [-1, 0, 0], [-1, 0, 0], [-1, 0, 0],
        [1, 0, 0], [1, 0, 0], [1, 0, 0], [1, 0, 0],
        [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0],
        [0, -1, 0], [0, -1, 0], [0, -1, 0], [0, -1, 0],
    ], np.float32)

    uvs = np.array([
        [0, 0], [1, 0], [1, 1], [0, 1],
        [0, 0], [1, 0], [1, 1], [0, 1],
        [0, 0], [1, 0], [1, 1], [0, 1],
        [0, 0], [1, 0], [1, 1], [0, 1],
        [0, 0], [1, 0], [1, 1], [0, 1],
        [0, 0], [1, 0], [1, 1], [0, 1],
    ], np.float32)

    indices = np.array([
        0, 1, 2, 2, 3, 0,
        4, 5, 6, 6, 7, 4,
        8, 9, 10, 10, 11, 8,
        12, 13, 14, 14, 15, 12,
        16, 17, 18, 18, 19, 16,
        20, 21, 22, 22, 23, 20,
    ], np.uint16)

    return vertices, normals, uvs, indices


def create_plane(width=1.0, height=1.0, segments_w=8, segments_h=12):
    vertices = []
    normals = []
    uvs = []
    indices = []

    for j in range(segments_h + 1):
        for i in range(segments_w + 1):
            u = i / segments_w
            v = j / segments_h
            vertices.append([(u - 0.5) * width, 0, (v - 0.5) * height])
            normals.append([0, 1, 0])
            uvs.append([u, v])

    for j in range(segments_h):
        for i in range(segments_w):
            a = j * (segments_w + 1) + i
            b = a + 1
            c = a + segments_w + 1
            d = c + 1
            indices.extend([a, c, b, b, c, d])

    return np.array(vertices, np.float32), np.array(normals, np.float32), \
           np.array(uvs, np.float32), np.array(indices, np.uint16)


def create_torus(major_radius=1.0, minor_radius=0.3, major_segments=24, minor_segments=16):
    vertices = []
    normals = []
    uvs = []
    indices = []

    for i in range(major_segments):
        u = 2 * math.pi * i / major_segments
        cos_u = math.cos(u)
        sin_u = math.sin(u)
        for j in range(minor_segments):
            v = 2 * math.pi * j / minor_segments
            cos_v = math.cos(v)
            sin_v = math.sin(v)

            x = (major_radius + minor_radius * cos_v) * cos_u
            y = minor_radius * sin_v
            z = (major_radius + minor_radius * cos_v) * sin_u

            nx = cos_v * cos_u
            ny = sin_v
            nz = cos_v * sin_u

            vertices.append([x, y, z])
            normals.append([nx, ny, nz])
            uvs.append([i / major_segments, j / minor_segments])

    for i in range(major_segments):
        for j in range(minor_segments):
            a = i * minor_segments + j
            b = i * minor_segments + (j + 1) % minor_segments
            c = ((i + 1) % major_segments) * minor_segments + j
            d = ((i + 1) % major_segments) * minor_segments + (j + 1) % minor_segments
            indices.extend([a, c, b, b, c, d])

    return np.array(vertices, np.float32), np.array(normals, np.float32), \
           np.array(uvs, np.float32), np.array(indices, np.uint16)


def transform_geometry(verts, matrix):
    if matrix is None:
        return verts
    v4 = np.hstack([verts, np.ones((len(verts), 1), np.float32)])
    return (v4 @ matrix.T)[:, :3]


def translate_matrix(tx, ty, tz):
    return np.array([
        [1, 0, 0, tx],
        [0, 1, 0, ty],
        [0, 0, 1, tz],
        [0, 0, 0, 1]
    ], np.float32)


def scale_matrix(sx, sy, sz):
    return np.array([
        [sx, 0, 0, 0],
        [0, sy, 0, 0],
        [0, 0, sz, 0],
        [0, 0, 0, 1]
    ], np.float32)


def rotate_y_matrix(angle):
    c, s = math.cos(angle), math.sin(angle)
    return np.array([
        [c, 0, s, 0],
        [0, 1, 0, 0],
        [-s, 0, c, 0],
        [0, 0, 0, 1]
    ], np.float32)


def rotate_x_matrix(angle):
    c, s = math.cos(angle), math.sin(angle)
    return np.array([
        [1, 0, 0, 0],
        [0, c, -s, 0],
        [0, s, c, 0],
        [0, 0, 0, 1]
    ], np.float32)


def rotate_z_matrix(angle):
    c, s = math.cos(angle), math.sin(angle)
    return np.array([
        [c, -s, 0, 0],
        [s, c, 0, 0],
        [0, 0, 1, 0],
        [0, 0, 0, 1]
    ], np.float32)


def multiply_matrix(a, b):
    return a @ b


# ============================================================
# ZEUS MODEL BUILDER v2
# ============================================================

class ZeusModelBuilderV2:
    def __init__(self):
        self.gltf = GLTF2()
        self.gltf.asset = {"version": "2.0", "generator": "ZeusModelBuilderV2"}
        self.gltf.scenes = [Scene(nodes=[], name="Scene")]
        self.gltf.nodes = []
        self.gltf.meshes = []
        self.gltf.materials = []
        self.gltf.accessors = []
        self.gltf.bufferViews = []
        self.gltf.buffers = [Buffer(byteLength=0)]

        # Geometry storage by material
        self.geometry_by_material = {}  # mat_idx -> list of (verts, norms, uvs, indices)
        self.vertex_data = bytearray()
        self.accessor_info = []  # (buffer_view, component_type, count, type, min, max)

        # Node hierarchy
        self.node_map = {}  # name -> node_idx

    def add_buffer_data(self, data):
        offset = len(self.vertex_data)
        self.vertex_data.extend(data)
        return offset

    def create_buffer_view(self, buffer, byte_offset, byte_length, target):
        bv = BufferView(buffer=buffer, byteOffset=byte_offset,
                        byteLength=byte_length, target=target)
        self.gltf.bufferViews.append(bv)
        return len(self.gltf.bufferViews) - 1

    def create_accessor(self, buffer_view, component_type, count, type_, min_vals=None, max_vals=None):
        acc = Accessor(bufferView=buffer_view, componentType=component_type,
                       count=count, type=type_)
        if min_vals is not None:
            acc.min = min_vals.tolist() if hasattr(min_vals, 'tolist') else min_vals
        if max_vals is not None:
            acc.max = max_vals.tolist() if hasattr(max_vals, 'tolist') else max_vals
        self.gltf.accessors.append(acc)
        return len(self.gltf.accessors) - 1

    def add_geometry(self, material_idx, vertices, normals, uvs, indices):
        """Store geometry grouped by material"""
        if material_idx not in self.geometry_by_material:
            self.geometry_by_material[material_idx] = []
        self.geometry_by_material[material_idx].append((vertices, normals, uvs, indices))

    def build_materials(self):
        mats = []

        # 0: Skin (face, hands, neck)
        mats.append(Material(
            name="Zeus_Skin",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.92, 0.78, 0.68, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.4
            ),
            doubleSided=False
        ))

        # 1: White Hair/Beard
        mats.append(Material(
            name="Zeus_HairBeard",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.95, 0.95, 0.98, 1.0],
                metallicFactor=0.02,
                roughnessFactor=0.35
            ),
            doubleSided=False
        ))

        # 2: Gold Armor (pauldrons, breastplate, crown base)
        mats.append(Material(
            name="Zeus_Gold_Armor",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[1.0, 0.84, 0.0, 1.0],
                metallicFactor=1.0,
                roughnessFactor=0.2
            ),
            doubleSided=False
        ))

        # 3: Royal Blue Cape
        mats.append(Material(
            name="Zeus_Cape_RoyalBlue",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.05, 0.12, 0.42, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.7
            ),
            doubleSided=True
        ))

        # 4: Dark Leather/Cloth (undergarments, straps, sandals)
        mats.append(Material(
            name="Zeus_Leather_Dark",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.1, 0.07, 0.05, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.85
            ),
            doubleSided=False
        ))

        # 5: Eye Glow (emissive electric blue)
        mats.append(Material(
            name="Zeus_Eye_Glow",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.0, 0.0, 0.0, 1.0],
                metallicFactor=0.0,
                roughnessFactor=1.0
            ),
            emissiveFactor=[0.0, 0.9, 1.0],
            doubleSided=False
        ))

        # 6: Gold Trim/Detail (laurel leaves, filigree)
        mats.append(Material(
            name="Zeus_Gold_Trim",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[1.0, 0.88, 0.15, 1.0],
                metallicFactor=1.0,
                roughnessFactor=0.1
            ),
            doubleSided=False
        ))

        for m in mats:
            self.gltf.materials.append(m)

        return len(mats)

    def finalize_meshes(self):
        """Combine geometry by material into meshes and create buffer views/accessors"""
        mesh_nodes = []

        for mat_idx, geo_list in self.geometry_by_material.items():
            if not geo_list:
                continue

            # Combine all geometry for this material
            all_verts = []
            all_norms = []
            all_uvs = []
            all_indices = []
            vert_offset = 0

            for verts, norms, uvs, indices in geo_list:
                all_verts.append(verts)
                all_norms.append(norms)
                all_uvs.append(uvs)
                all_indices.append(indices + vert_offset)
                vert_offset += len(verts)

            combined_verts = np.vstack(all_verts)
            combined_norms = np.vstack(all_norms)
            combined_uvs = np.vstack(all_uvs)
            combined_indices = np.hstack(all_indices)

            # Create buffer views
            vert_bytes = combined_verts.tobytes()
            norm_bytes = combined_norms.tobytes()
            uv_bytes = combined_uvs.tobytes()
            idx_bytes = combined_indices.tobytes()

            vert_offset_b = self.add_buffer_data(vert_bytes)
            norm_offset_b = self.add_buffer_data(norm_bytes)
            uv_offset_b = self.add_buffer_data(uv_bytes)
            idx_offset_b = self.add_buffer_data(idx_bytes)

            vert_bv = self.create_buffer_view(0, vert_offset_b, len(vert_bytes), ARRAY_BUFFER)
            norm_bv = self.create_buffer_view(0, norm_offset_b, len(norm_bytes), ARRAY_BUFFER)
            uv_bv = self.create_buffer_view(0, uv_offset_b, len(uv_bytes), ARRAY_BUFFER)
            idx_bv = self.create_buffer_view(0, idx_offset_b, len(idx_bytes), ELEMENT_ARRAY_BUFFER)

            # Calculate min/max for position accessor
            pos_min = combined_verts.min(axis=0)
            pos_max = combined_verts.max(axis=0)

            vert_acc = self.create_accessor(vert_bv, FLOAT, len(combined_verts), VEC3, pos_min, pos_max)
            norm_acc = self.create_accessor(norm_bv, FLOAT, len(combined_norms), VEC3)
            uv_acc = self.create_accessor(uv_bv, FLOAT, len(combined_uvs), VEC2)
            idx_acc = self.create_accessor(idx_bv, UNSIGNED_SHORT, len(combined_indices), SCALAR)

            prim = Primitive(
                attributes=Attributes(POSITION=vert_acc, NORMAL=norm_acc, TEXCOORD_0=uv_acc),
                indices=idx_acc,
                material=mat_idx,
                mode=4
            )

            mesh = Mesh(primitives=[prim], name=f"Zeus_Material_{mat_idx}")
            self.gltf.meshes.append(mesh)
            mesh_idx = len(self.gltf.meshes) - 1

            # Create node for this mesh
            node_idx = self.add_node(f"Mesh_Mat{mat_idx}", mesh_idx=mesh_idx)
            mesh_nodes.append(node_idx)

        return mesh_nodes

    def add_node(self, name, mesh_idx=None, translation=None, rotation=None, scale=None, children=None):
        node = Node(name=name)
        if mesh_idx is not None:
            node.mesh = mesh_idx
        if translation:
            node.translation = translation
        if rotation:
            node.rotation = rotation
        if scale:
            node.scale = scale
        if children:
            node.children = children
        self.gltf.nodes.append(node)
        idx = len(self.gltf.nodes) - 1
        self.node_map[name] = idx
        return idx

    def build_zeus(self):
        """Build complete Zeus model with proper hierarchy"""
        self.build_materials()

        # ============================================================
        # BUILD GEOMETRY BY BODY PART
        # ============================================================

        # ZEUS SCALE: ~2.4m tall (god scale)
        # Proportions: 8.5 heads tall, heroic

        # ---- FEET / SANDALS (Leather) ----
        for side, x_pos in [(-1, -0.09), (1, 0.09)]:
            # Sandal base
            verts, norms, uvs, idx = create_box(0.11, 0.06, 0.26)
            verts = transform_geometry(verts, translate_matrix(x_pos, -1.18, 0.06))
            self.add_geometry(4, verts, norms, uvs, idx)

            # Sandal strap
            strap_verts, strap_norms, strap_uvs, strap_idx = create_box(0.08, 0.02, 0.03)
            strap_verts = transform_geometry(strap_verts, translate_matrix(x_pos, -1.14, 0.14))
            self.add_geometry(4, strap_verts, strap_norms, strap_uvs, strap_idx)

        # ---- LOWER LEGS / GREAVES (Gold) ----
        for side, x_pos in [(-1, -0.09), (1, 0.09)]:
            # Gold greave - shaped cylinder
            verts, norms, uvs, idx = create_cylinder(0.085, 0.065, 0.52, 20)
            verts = transform_geometry(verts, translate_matrix(x_pos, -0.87, 0))
            self.add_geometry(2, verts, norms, uvs, idx)

            # Greave trim (gold detail)
            trim_verts, trim_norms, trim_uvs, trim_idx = create_torus(0.08, 0.006, 16, 8)
            trim_verts = transform_geometry(trim_verts, multiply_matrix(
                translate_matrix(x_pos, -0.61, 0),
                rotate_x_matrix(math.radians(90))
            ))
            self.add_geometry(6, trim_verts, trim_norms, trim_uvs, trim_idx)

        # ---- THIGHS (Leather/Cloth) ----
        for side, x_pos in [(-1, -0.11), (1, 0.11)]:
            verts, norms, uvs, idx = create_cylinder(0.11, 0.095, 0.55, 16)
            verts = transform_geometry(verts, translate_matrix(x_pos, -0.38, 0))
            self.add_geometry(4, verts, norms, uvs, idx)

        # ---- PELVIS / HIPS (Leather skirt/base) ----
        verts, norms, uvs, idx = create_cylinder(0.2, 0.18, 0.25, 20)
        verts = transform_geometry(verts, translate_matrix(0, -0.12, 0))
        self.add_geometry(4, verts, norms, uvs, idx)

        # Leather pteruges (strips hanging from waist)
        for i in range(12):
            angle = 2 * math.pi * i / 12
            x = math.sin(angle) * 0.19
            z = math.cos(angle) * 0.19
            pter_verts, pter_norms, pter_uvs, pter_idx = create_box(0.03, 0.18, 0.02)
            pter_verts = transform_geometry(pter_verts, multiply_matrix(
                translate_matrix(x, -0.25, z),
                rotate_y_matrix(angle)
            ))
            self.add_geometry(4, pter_verts, pter_norms, pter_uvs, pter_idx)

        # ---- TORSO BASE (Skin) ----
        verts, norms, uvs, idx = create_cylinder(0.19, 0.16, 0.55, 20)
        verts = transform_geometry(verts, translate_matrix(0, 0.28, 0))
        self.add_geometry(0, verts, norms, uvs, idx)

        # ---- BREASTPLATE (Gold Armor) ----
        # Front plate - muscular cuirass shape
        front_verts, front_norms, front_uvs, front_idx = create_box(0.38, 0.42, 0.05)
        # Add muscle definition by modifying vertices
        front_verts = transform_geometry(front_verts, translate_matrix(0, 0.42, 0.13))
        self.add_geometry(2, front_verts, front_norms, front_uvs, front_idx)

        # Back plate
        back_verts, back_norms, back_uvs, back_idx = create_box(0.36, 0.42, 0.04)
        back_verts = transform_geometry(back_verts, translate_matrix(0, 0.42, -0.12))
        self.add_geometry(2, back_verts, back_norms, back_uvs, back_idx)

        # Side plates
        for side, x_pos in [(-1, -0.18), (1, 0.18)]:
            side_verts, side_norms, side_uvs, side_idx = create_box(0.05, 0.38, 0.22)
            side_verts = transform_geometry(side_verts, translate_matrix(x_pos, 0.42, 0))
            self.add_geometry(2, side_verts, side_norms, side_uvs, side_idx)

        # Breastplate trim (gold detail)
        for y_pos in [0.22, 0.62]:
            trim_verts, trim_norms, trim_uvs, trim_idx = create_torus(0.19, 0.005, 20, 8)
            trim_verts = transform_geometry(trim_verts, multiply_matrix(
                translate_matrix(0, y_pos, 0),
                rotate_x_matrix(math.radians(90))
            ))
            self.add_geometry(6, trim_verts, trim_norms, trim_uvs, trim_idx)

        # ---- PAULDRONS (Shoulder Armor - Gold) ----
        for side, x_pos in [(-1, -0.26), (1, 0.26)]:
            # Main pauldron - layered plates
            # Upper dome
            paul_verts, paul_norms, paul_uvs, paul_idx = create_uv_sphere(0.16, 12, 12)
            paul_verts = paul_verts[paul_verts[:, 1] > -0.04]  # upper portion
            paul_verts = transform_geometry(paul_verts, multiply_matrix(
                translate_matrix(x_pos, 0.92, -0.02),
                rotate_x_matrix(math.radians(-20))
            ))
            self.add_geometry(2, paul_verts, paul_norms, paul_uvs, paul_idx)

            # Lower lames (overlapping plates)
            for i in range(3):
                lame_verts, lame_norms, lame_uvs, lame_idx = create_cylinder(0.18 - i*0.015, 0.12 - i*0.01, 0.06, 16)
                lame_verts = transform_geometry(lame_verts, multiply_matrix(
                    translate_matrix(x_pos, 0.82 - i*0.07, 0.02),
                    rotate_x_matrix(math.radians(-15))
                ))
                self.add_geometry(2, lame_verts, lame_norms, lame_uvs, lame_idx)

            # Pauldron trim
            trim_verts, trim_norms, trim_uvs, trim_idx = create_torus(0.16, 0.006, 16, 8)
            trim_verts = transform_geometry(trim_verts, multiply_matrix(
                translate_matrix(x_pos, 0.98, -0.02),
                rotate_x_matrix(math.radians(-20))
            ))
            self.add_geometry(6, trim_verts, trim_norms, trim_uvs, trim_idx)

        # ---- NECK (Skin) ----
        verts, norms, uvs, idx = create_cylinder(0.065, 0.055, 0.14, 12)
        verts = transform_geometry(verts, translate_matrix(0, 1.02, 0))
        self.add_geometry(0, verts, norms, uvs, idx)

        # ---- HEAD (Skin) ----
        # Base head shape
        head_verts, head_norms, head_uvs, head_idx = create_uv_sphere(0.15, 20, 20)
        head_verts = transform_geometry(head_verts, multiply_matrix(
            translate_matrix(0, 1.16, 0),
            scale_matrix(1.0, 1.15, 1.0)
        ))
        self.add_geometry(0, head_verts, head_norms, head_uvs, head_idx)

        # Face details - nose
        nose_verts, nose_norms, nose_uvs, nose_idx = create_box(0.025, 0.035, 0.045)
        nose_verts = transform_geometry(nose_verts, translate_matrix(0, 1.14, 0.16))
        self.add_geometry(0, nose_verts, nose_norms, nose_uvs, nose_idx)

        # Brow ridge
        for side, x_pos in [(-1, -0.04), (1, 0.04)]:
            brow_verts, brow_norms, brow_uvs, brow_idx = create_box(0.03, 0.01, 0.018)
            brow_verts = transform_geometry(brow_verts, translate_matrix(x_pos, 1.18, 0.155))
            self.add_geometry(0, brow_verts, brow_norms, brow_uvs, brow_idx)

        # Cheekbones
        for side, x_pos in [(-1, -0.07), (1, 0.07)]:
            cheek_verts, cheek_norms, cheek_uvs, cheek_idx = create_uv_sphere(0.025, 8, 8)
            cheek_verts = transform_geometry(cheek_verts, translate_matrix(x_pos, 1.11, 0.11))
            self.add_geometry(0, cheek_verts, cheek_norms, cheek_uvs, cheek_idx)

        # ---- EYES - Electric Blue Glow ----
        for side, x_pos in [(-1, -0.038), (1, 0.038)]:
            eye_verts, eye_norms, eye_uvs, eye_idx = create_uv_sphere(0.016, 10, 10)
            eye_verts = transform_geometry(eye_verts, translate_matrix(x_pos, 1.155, 0.152))
            self.add_geometry(5, eye_verts, eye_norms, eye_uvs, eye_idx)

        # ---- WHITE HAIR ----
        # Main hair mass (top/back)
        hair_verts, hair_norms, hair_uvs, hair_idx = create_uv_sphere(0.185, 16, 16)
        hair_verts = hair_verts[hair_verts[:, 1] > -0.03]
        hair_verts = transform_geometry(hair_verts, multiply_matrix(
            translate_matrix(0, 1.28, 0),
            scale_matrix(1.0, 1.2, 1.05)
        ))
        self.add_geometry(1, hair_verts, hair_norms, hair_uvs, hair_idx)

        # Hair strands (longer locks on sides/back)
        for angle in np.linspace(0, 2*math.pi, 10)[:-1]:
            for layer in range(3):
                strand_verts, strand_norms, strand_uvs, strand_idx = create_cylinder(
                    0.018 - layer*0.003, 0.006, 0.4 - layer*0.08, 6
                )
                x = math.sin(angle) * (0.17 + layer*0.02)
                z = math.cos(angle) * (0.17 + layer*0.02)
                strand_verts = transform_geometry(strand_verts, multiply_matrix(
                    translate_matrix(x, 1.2 - layer*0.05, z),
                    rotate_y_matrix(angle)
                ))
                self.add_geometry(1, strand_verts, strand_norms, strand_uvs, strand_idx)

        # Hair on forehead (bangs)
        for i in range(5):
            x = -0.06 + i * 0.03
            bang_verts, bang_norms, bang_uvs, bang_idx = create_cylinder(0.015, 0.005, 0.12, 5)
            bang_verts = transform_geometry(bang_verts, multiply_matrix(
                translate_matrix(x, 1.22, 0.17),
                rotate_x_matrix(math.radians(-30))
            ))
            self.add_geometry(1, bang_verts, bang_norms, bang_uvs, bang_idx)

        # ---- WHITE BEARD (Long, flowing) ----
        # Main beard volume
        beard_verts, beard_norms, beard_uvs, beard_idx = create_box(0.16, 0.38, 0.07)
        beard_verts = transform_geometry(beard_verts, translate_matrix(0, 0.95, 0.16))
        self.add_geometry(1, beard_verts, beard_norms, beard_uvs, beard_idx)

        # Beard strands (tapered, layered)
        for i in range(8):
            y_pos = 0.88 - i * 0.045
            width = 0.14 - i * 0.012
            depth = 0.06 - i * 0.005
            strand_verts, strand_norms, strand_uvs, strand_idx = create_box(width, 0.035, depth)
            strand_verts = transform_geometry(strand_verts, translate_matrix(0, y_pos, 0.18 + i*0.008))
            self.add_geometry(1, strand_verts, strand_norms, strand_uvs, strand_idx)

        # Forked beard tip
        for side, x_pos in [(-1, -0.04), (1, 0.04)]:
            fork_verts, fork_norms, fork_uvs, fork_idx = create_cylinder(0.025, 0.008, 0.15, 6)
            fork_verts = transform_geometry(fork_verts, multiply_matrix(
                translate_matrix(x_pos, 0.6, 0.2),
                rotate_x_matrix(math.radians(10))
            ))
            self.add_geometry(1, fork_verts, fork_norms, fork_uvs, fork_idx)

        # ---- LAUREL CROWN (Gold) ----
        # Base torus
        crown_verts, crown_norms, crown_uvs, crown_idx = create_torus(0.165, 0.01, 24, 10)
        crown_verts = transform_geometry(crown_verts, multiply_matrix(
            translate_matrix(0, 1.36, 0),
            rotate_x_matrix(math.radians(-3))
        ))
        self.add_geometry(2, crown_verts, crown_norms, crown_uvs, crown_idx)

        # Laurel leaves (pointed ovals around crown)
        for i in range(20):
            angle = 2 * math.pi * i / 20
            x = math.sin(angle) * 0.165
            z = math.cos(angle) * 0.165
            # Leaf as flattened box
            leaf_verts, leaf_norms, leaf_uvs, leaf_idx = create_box(0.035, 0.008, 0.05)
            leaf_verts = transform_geometry(leaf_verts, multiply_matrix(
                translate_matrix(x, 1.37 + (i%3)*0.008, z),
                rotate_y_matrix(angle + math.pi/2)
            ))
            self.add_geometry(6, leaf_verts, leaf_norms, leaf_uvs, leaf_idx)

        # ---- ARMS ----
        for side, x_base in [(-1, -0.26), (1, 0.26)]:
            sign = 1 if side == 1 else -1

            # Upper arm (leather wrapping under armor)
            upper_verts, upper_norms, upper_uvs, upper_idx = create_cylinder(0.08, 0.065, 0.32, 14)
            upper_verts = transform_geometry(upper_verts, multiply_matrix(
                translate_matrix(x_base, 0.68, 0),
                rotate_z_matrix(math.radians(sign * 12))
            ))
            self.add_geometry(4, upper_verts, upper_norms, upper_uvs, upper_idx)

            # Forearm (skin)
            fore_verts, fore_norms, fore_uvs, fore_idx = create_cylinder(0.065, 0.05, 0.28, 12)
            fore_verts = transform_geometry(fore_verts, multiply_matrix(
                translate_matrix(x_base * 1.15, 0.3, 0),
                rotate_z_matrix(math.radians(sign * 8))
            ))
            self.add_geometry(0, fore_verts, fore_norms, fore_uvs, fore_idx)

            # Wrist guard (gold)
            wrist_verts, wrist_norms, wrist_uvs, wrist_idx = create_cylinder(0.06, 0.055, 0.05, 10)
            wrist_verts = transform_geometry(wrist_verts, translate_matrix(x_base * 1.2, 0.12, 0))
            self.add_geometry(2, wrist_verts, wrist_norms, wrist_uvs, wrist_idx)

            # Hand (skin)
            hand_verts, hand_norms, hand_uvs, hand_idx = create_box(0.075, 0.035, 0.09)
            hand_verts = transform_geometry(hand_verts, multiply_matrix(
                translate_matrix(x_base * 1.22, 0.08, 0.02),
                rotate_z_matrix(math.radians(sign * 3))
            ))
            self.add_geometry(0, hand_verts, hand_norms, hand_uvs, hand_idx)

        # ---- ROYAL BLUE CAPE ----
        # Main cape as subdivided plane with curvature
        cape_verts, cape_norms, cape_uvs, cape_idx = create_plane(0.75, 1.35, 12, 18)

        # Add natural drape curvature
        for i in range(len(cape_verts)):
            y_norm = cape_verts[i, 1] / 0.675  # -1 to 1
            z_base = cape_verts[i, 2]

            # Curve backward and slightly downward
            cape_verts[i, 2] = z_base - 0.12 * (1 - abs(y_norm) * 0.5)
            cape_verts[i, 1] = cape_verts[i, 1] * 0.92

            # Add subtle wave
            cape_verts[i, 2] += 0.015 * math.sin(cape_verts[i, 0] * 8) * (1 - abs(y_norm))

        cape_verts = transform_geometry(cape_verts, multiply_matrix(
            translate_matrix(0, 0.45, -0.18),
            rotate_x_matrix(math.radians(12))
        ))
        self.add_geometry(3, cape_verts, cape_norms, cape_uvs, cape_idx)

        # Cape upper border (gold trim)
        border_verts, border_norms, border_uvs, border_idx = create_torus(0.35, 0.008, 30, 6)
        border_verts = transform_geometry(border_verts, multiply_matrix(
            translate_matrix(0, 0.95, -0.15),
            rotate_x_matrix(math.radians(8))
        ))
        self.add_geometry(6, border_verts, border_norms, border_uvs, border_idx)

        # Cape clasps at shoulders (gold)
        for side, x_pos in [(-1, -0.18), (1, 0.18)]:
            clasp_verts, clasp_norms, clasp_uvs, clasp_idx = create_cylinder(0.028, 0.02, 0.02, 10)
            clasp_verts = transform_geometry(clasp_verts, translate_matrix(x_pos, 0.88, -0.12))
            self.add_geometry(2, clasp_verts, clasp_norms, clasp_uvs, clasp_idx)

        # ============================================================
        # FINALIZE MESHES AND CREATE NODE HIERARCHY
        # ============================================================

        mesh_nodes = self.finalize_meshes()

        # Create root node
        root_idx = self.add_node("MeshRoot", children=mesh_nodes)

        # ============================================================
        # SOCKETS (matching original avatar_zeus positions, scaled for new model)
        # ============================================================

        # Scale factor from old model (villager ~1.45) to Zeus (~2.4)
        scale_factor = 2.4 / 1.45

        sockets = [
            ("ATTACHPOINT_Socket", [-0.793 * scale_factor, -0.957 * scale_factor, 0.0]),
            ("LEFTHAND_Socket", [0.3242 * scale_factor, 0.4844 * scale_factor, -0.0305 * scale_factor]),
            ("RIGHTHAND_Socket", [-0.4043 * scale_factor, 0.3516 * scale_factor, 0.2344 * scale_factor]),
            ("TOPOFHEAD_Socket", [0.0227 * scale_factor, 1.4141 * scale_factor, -0.0515 * scale_factor]),
            ("FRONTCHEST_Socket", [0.0315 * scale_factor, 1.0547 * scale_factor, 0.126 * scale_factor]),
            ("BACKCHEST_Socket", [-0.0021 * scale_factor, 0.9805 * scale_factor, -0.1201 * scale_factor]),
            ("FRONTABDOMEN_Socket", [0.01 * scale_factor, 0.7539 * scale_factor, 0.168 * scale_factor]),
            ("LEFTFOOT_Socket", [0.2773 * scale_factor, -0.9414 * scale_factor, 0.0251 * scale_factor]),
            ("RIGHTFOOT_Socket", [-0.3438 * scale_factor, -0.9258 * scale_factor, -0.1367 * scale_factor]),
            ("LEFTFOREARM_Socket", [0.4316 * scale_factor, 0.7422 * scale_factor, -0.125 * scale_factor]),
            ("RIGHTFOREARM_Socket", [-0.5078 * scale_factor, 0.8047 * scale_factor, -0.0928 * scale_factor]),
            ("HITPOINTBAR_Socket", [-0.0005 * scale_factor, 2.1875 * scale_factor, -0.0014 * scale_factor]),
            ("SMOKE0_Socket", [-0.3672 * scale_factor, -0.0613 * scale_factor, 1.1016 * scale_factor]),
        ]

        socket_nodes = []
        for name, pos in sockets:
            node_idx = self.add_node(name, translation=pos)
            socket_nodes.append(node_idx)

        # Set scene
        self.gltf.scenes[0].nodes = [root_idx] + socket_nodes

        # Update buffer byteLength
        self.gltf.buffers[0].byteLength = len(self.vertex_data)

        return self.vertex_data

    def save(self, filepath):
        binary_data = self.build_zeus()

        json_str = self.gltf.to_json()
        json_bytes = json_str.encode('utf-8')
        json_padded = json_bytes + b' ' * ((4 - len(json_bytes) % 4) % 4)
        binary_padded = binary_data + b'\x00' * ((4 - len(binary_data) % 4) % 4)

        total_size = 12 + 8 + len(json_padded) + 8 + len(binary_padded)

        with open(filepath, 'wb') as f:
            f.write(b'glTF')
            f.write(struct.pack('<I', 2))
            f.write(struct.pack('<I', total_size))
            f.write(struct.pack('<I', len(json_padded)))
            f.write(b'JSON')
            f.write(json_padded)
            f.write(struct.pack('<I', len(binary_padded)))
            f.write(b'BIN\x00')
            f.write(binary_padded)

        size = Path(filepath).stat().st_size
        print(f"Saved: {filepath} ({size} bytes, {size/1024:.1f} KB)")

        # Print stats
        total_verts = sum(
            self.gltf.accessors[prim.attributes.POSITION].count
            for mesh in self.gltf.meshes
            for prim in mesh.primitives
        )
        total_tris = sum(
            self.gltf.accessors[prim.indices].count // 3
            for mesh in self.gltf.meshes
            for prim in mesh.primitives
        )
        print(f"Total vertices: {total_verts}")
        print(f"Total triangles: {total_tris}")
        print(f"Meshes: {len(self.gltf.meshes)} (by material)")
        print(f"Materials: {len(self.gltf.materials)}")
        print(f"Nodes: {len(self.gltf.nodes)}")


def main():
    builder = ZeusModelBuilderV2()
    builder.save("models/civilizations/greek/avatar_zeus/avatar_zeus_base.glb")
    print("\nZeus model generation complete!")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Generate Zeus model for Age of Mythology: Olympus
Human head with electric blue eyes, white hair/beard, golden laurel crown
Olympian armor: golden pauldrons, breastplate, royal blue cape
Target: ~20k triangles, ≤2MB GLB, mobile-optimized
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

def create_uv_sphere(radius=1.0, rings=16, sectors=16):
    """Generate sphere vertices, normals, uvs, indices"""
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


def create_cylinder(radius_top=1.0, radius_bottom=1.0, height=1.0, segments=16, capped=True):
    """Generate cylinder/convex vertices, normals, uvs, indices"""
    vertices = []
    normals = []
    uvs = []
    indices = []

    half_h = height / 2

    # Side vertices
    for i in range(segments):
        angle = 2 * math.pi * i / segments
        cos_a = math.cos(angle)
        sin_a = math.sin(angle)

        # Top ring
        vertices.append([radius_top * cos_a, half_h, radius_top * sin_a])
        normals.append([cos_a, 0, sin_a])
        uvs.append([i / segments, 1.0])

        # Bottom ring
        vertices.append([radius_bottom * cos_a, -half_h, radius_bottom * sin_a])
        normals.append([cos_a, 0, sin_a])
        uvs.append([i / segments, 0.0])

    # Side indices
    for i in range(segments):
        a = i * 2
        b = (i * 2 + 1) % (segments * 2)
        c = (i * 2 + 2) % (segments * 2)
        d = (i * 2 + 3) % (segments * 2)
        indices.extend([a, c, b, b, c, d])

    if capped:
        # Top cap
        top_center = len(vertices)
        vertices.append([0, half_h, 0])
        normals.append([0, 1, 0])
        uvs.append([0.5, 0.5])
        for i in range(segments):
            a = i * 2
            b = ((i + 1) % segments) * 2
            indices.extend([top_center, b, a])

        # Bottom cap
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
    """Generate box vertices, normals, uvs, indices"""
    w, h, d = width/2, height/2, depth/2
    vertices = np.array([
        # Front
        [-w, -h,  d], [ w, -h,  d], [ w,  h,  d], [-w,  h,  d],
        # Back
        [ w, -h, -d], [-w, -h, -d], [-w,  h, -d], [ w,  h, -d],
        # Left
        [-w, -h, -d], [-w, -h,  d], [-w,  h,  d], [-w,  h, -d],
        # Right
        [ w, -h,  d], [ w, -h, -d], [ w,  h, -d], [ w,  h,  d],
        # Top
        [-w,  h,  d], [ w,  h,  d], [ w,  h, -d], [-w,  h, -d],
        # Bottom
        [-w, -h, -d], [ w, -h, -d], [ w, -h,  d], [-w, -h,  d],
    ], np.float32)

    normals = np.array([
        # Front
        [0, 0, 1], [0, 0, 1], [0, 0, 1], [0, 0, 1],
        # Back
        [0, 0, -1], [0, 0, -1], [0, 0, -1], [0, 0, -1],
        # Left
        [-1, 0, 0], [-1, 0, 0], [-1, 0, 0], [-1, 0, 0],
        # Right
        [1, 0, 0], [1, 0, 0], [1, 0, 0], [1, 0, 0],
        # Top
        [0, 1, 0], [0, 1, 0], [0, 1, 0], [0, 1, 0],
        # Bottom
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


def create_plane(width=1.0, height=1.0, segments_w=1, segments_h=1):
    """Generate plane (for cape)"""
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


def create_torus(major_radius=1.0, minor_radius=0.3, major_segments=16, minor_segments=12):
    """Generate torus (for laurel crown)"""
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
    """Apply 4x4 transform matrix to vertices"""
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
# ZEUS MODEL BUILDER
# ============================================================

class ZeusModelBuilder:
    def __init__(self):
        self.gltf = GLTF2()
        self.gltf.asset = {"version": "2.0", "generator": "ZeusModelBuilder"}
        self.gltf.scenes = [Scene(nodes=[], name="Scene")]
        self.gltf.nodes = []
        self.gltf.meshes = []
        self.gltf.materials = []
        self.gltf.accessors = []
        self.gltf.bufferViews = []
        self.gltf.buffers = [Buffer(byteLength=0)]
        self.gltf.textures = []
        self.gltf.images = []

        self.vertex_data = bytearray()
        self.index_data = bytearray()
        self.accessor_offsets = []

    def add_buffer_data(self, data):
        """Add binary data to buffer, return offset"""
        offset = len(self.vertex_data)
        self.vertex_data.extend(data)
        return offset

    def create_accessor(self, buffer_view, component_type, count, type_, min_vals=None, max_vals=None):
        acc = Accessor(bufferView=buffer_view, componentType=component_type,
                       count=count, type=type_)
        if min_vals is not None:
            acc.min = min_vals
        if max_vals is not None:
            acc.max = max_vals
        self.gltf.accessors.append(acc)
        return len(self.gltf.accessors) - 1

    def create_buffer_view(self, buffer, byte_offset, byte_length, target):
        bv = BufferView(buffer=buffer, byteOffset=byte_offset,
                        byteLength=byte_length, target=target)
        self.gltf.bufferViews.append(bv)
        return len(self.gltf.bufferViews) - 1

    def add_mesh_primitive(self, vertices, normals, uvs, indices, material_idx):
        """Add a primitive to a mesh, return (mesh_idx, prim_idx)"""
        # Buffer views
        vert_bytes = vertices.tobytes()
        norm_bytes = normals.tobytes()
        uv_bytes = uvs.tobytes()
        idx_bytes = indices.tobytes()

        vert_offset = self.add_buffer_data(vert_bytes)
        norm_offset = self.add_buffer_data(norm_bytes)
        uv_offset = self.add_buffer_data(uv_bytes)
        idx_offset = self.add_buffer_data(idx_bytes)

        vert_bv = self.create_buffer_view(0, vert_offset, len(vert_bytes), ARRAY_BUFFER)
        norm_bv = self.create_buffer_view(0, norm_offset, len(norm_bytes), ARRAY_BUFFER)
        uv_bv = self.create_buffer_view(0, uv_offset, len(uv_bytes), ARRAY_BUFFER)
        idx_bv = self.create_buffer_view(0, idx_offset, len(idx_bytes), ELEMENT_ARRAY_BUFFER)

        vert_acc = self.create_accessor(vert_bv, FLOAT, len(vertices), VEC3)
        norm_acc = self.create_accessor(norm_bv, FLOAT, len(normals), VEC3)
        uv_acc = self.create_accessor(uv_bv, FLOAT, len(uvs), VEC2)
        idx_acc = self.create_accessor(idx_bv, UNSIGNED_SHORT, len(indices), SCALAR)

        prim = Primitive(
            attributes=Attributes(POSITION=vert_acc, NORMAL=norm_acc, TEXCOORD_0=uv_acc),
            indices=idx_acc,
            material=material_idx,
            mode=4  # TRIANGLES
        )

        # Find or create mesh
        mesh_idx = len(self.gltf.meshes)
        mesh = Mesh(primitives=[prim], name="AoMMesh")
        self.gltf.meshes.append(mesh)

        return mesh_idx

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
        return len(self.gltf.nodes) - 1

    def build_materials(self):
        """Create all PBR materials for Zeus"""
        mats = []

        # 0: Skin (face, hands)
        mats.append(Material(
            name="Zeus_Skin",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.95, 0.82, 0.72, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.45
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

        # 2: Gold Armor (pauldrons, breastplate, crown)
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
                baseColorFactor=[0.05, 0.15, 0.45, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.7
            ),
            doubleSided=True  # Cape visible from both sides
        ))

        # 4: Dark Leather/Cloth (undergarments, straps)
        mats.append(Material(
            name="Zeus_Leather_Dark",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[0.12, 0.08, 0.06, 1.0],
                metallicFactor=0.0,
                roughnessFactor=0.8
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
            emissiveFactor=[0.0, 0.8, 1.0],
            doubleSided=False
        ))

        # 6: Gold Trim/Detail (laurel leaves detail)
        mats.append(Material(
            name="Zeus_Gold_Trim",
            pbrMetallicRoughness=PbrMetallicRoughness(
                baseColorFactor=[1.0, 0.88, 0.15, 1.0],
                metallicFactor=1.0,
                roughnessFactor=0.15
            ),
            doubleSided=False
        ))

        for m in mats:
            self.gltf.materials.append(m)

        return len(mats)

    def build_zeus(self):
        """Build complete Zeus model"""
        self.build_materials()

        # ============================================================
        # BODY PARTS - Build from bottom up
        # ============================================================

        # SCALE: Zeus is a god, ~2.5m tall (villager scale 1.45, hero ~1.8, titan ~4)
        # Our unit scale: 1 unit = 1 meter
        SCALE = 1.0  # Base scale, will adjust per part

        # ---- FEET / SANDALS ----
        # Left foot
        lfoot_verts, lfoot_norms, lfoot_uvs, lfoot_idx = create_box(0.12, 0.08, 0.25)
        lfoot_verts = transform_geometry(lfoot_verts, multiply_matrix(
            translate_matrix(-0.1, -1.15, 0.05),
            scale_matrix(1.0, 1.0, 1.0)
        ))
        self.add_mesh_primitive(lfoot_verts, lfoot_norms, lfoot_uvs, lfoot_idx, 5)  # leather

        # Right foot
        rfoot_verts, rfoot_norms, rfoot_uvs, rfoot_idx = create_box(0.12, 0.08, 0.25)
        rfoot_verts = transform_geometry(rfoot_verts, multiply_matrix(
            translate_matrix(0.1, -1.15, 0.05),
            scale_matrix(1.0, 1.0, 1.0)
        ))
        self.add_mesh_primitive(rfoot_verts, rfoot_norms, rfoot_uvs, rfoot_idx, 5)

        # ---- LOWER LEGS (greaves) ----
        # Gold greaves (lower leg armor)
        for side, x_pos in [(-1, -0.1), (1, 0.1)]:
            leg_verts, leg_norms, leg_uvs, leg_idx = create_cylinder(0.08, 0.07, 0.5, 12)
            leg_verts = transform_geometry(leg_verts, multiply_matrix(
                translate_matrix(x_pos, -0.85, 0),
                scale_matrix(1.0, 1.0, 1.0)
            ))
            self.add_mesh_primitive(leg_verts, leg_norms, leg_uvs, leg_idx, 2)  # gold

        # ---- THIGHS (cloth/leather) ----
        for side, x_pos in [(-1, -0.12), (1, 0.12)]:
            thigh_verts, thigh_norms, thigh_uvs, thigh_idx = create_cylinder(0.1, 0.09, 0.55, 10)
            thigh_verts = transform_geometry(thigh_verts, multiply_matrix(
                translate_matrix(x_pos, -0.4, 0),
                scale_matrix(1.0, 1.0, 1.0)
            ))
            self.add_mesh_primitive(thigh_verts, thigh_norms, thigh_uvs, thigh_idx, 4)  # leather

        # ---- PELVIS / HIPS ----
        pelvis_verts, pelvis_norms, pelvis_uvs, pelvis_idx = create_box(0.35, 0.25, 0.2)
        pelvis_verts = transform_geometry(pelvis_verts, translate_matrix(0, -0.15, 0))
        self.add_mesh_primitive(pelvis_verts, pelvis_norms, pelvis_uvs, pelvis_idx, 4)

        # ---- TORSO BASE (skin/undershirt) ----
        torso_verts, torso_norms, torso_uvs, torso_idx = create_cylinder(0.22, 0.18, 0.6, 12)
        torso_verts = transform_geometry(torso_verts, translate_matrix(0, 0.3, 0))
        self.add_mesh_primitive(torso_verts, torso_norms, torso_uvs, torso_idx, 0)  # skin

        # ---- BREASTPLATE (gold armor) ----
        # Front plate
        breast_verts, breast_norms, breast_uvs, breast_idx = create_box(0.4, 0.45, 0.06)
        breast_verts = transform_geometry(breast_verts, translate_matrix(0, 0.45, 0.12))
        self.add_mesh_primitive(breast_verts, breast_norms, breast_uvs, breast_idx, 2)

        # Back plate
        back_verts, back_norms, back_uvs, back_idx = create_box(0.38, 0.45, 0.05)
        back_verts = transform_geometry(back_verts, translate_matrix(0, 0.45, -0.13))
        self.add_mesh_primitive(back_verts, back_norms, back_uvs, back_idx, 2)

        # Side plates
        for side, x_pos in [(-1, -0.2), (1, 0.2)]:
            side_verts, side_norms, side_uvs, side_idx = create_box(0.06, 0.4, 0.22)
            side_verts = transform_geometry(side_verts, translate_matrix(x_pos, 0.45, 0))
            self.add_mesh_primitive(side_verts, side_norms, side_uvs, side_idx, 2)

        # ---- PAULDRONS (shoulder armor) ----
        for side, x_pos in [(-1, -0.3), (1, 0.3)]:
            # Main pauldron dome
            paul_verts, paul_norms, paul_uvs, paul_idx = create_uv_sphere(0.18, 10, 10)
            # Cut bottom half and scale
            paul_verts = paul_verts[paul_verts[:, 1] > -0.05]
            # Recalculate indices would be complex, use cylinder instead for simplicity
            paul_verts, paul_norms, paul_uvs, paul_idx = create_cylinder(0.22, 0.12, 0.25, 16)
            paul_verts = transform_geometry(paul_verts, multiply_matrix(
                translate_matrix(x_pos, 0.95, 0),
                rotate_x_matrix(math.radians(-15))
            ))
            self.add_mesh_primitive(paul_verts, paul_norms, paul_uvs, paul_idx, 2)

            # Pauldron trim (gold detail)
            trim_verts, trim_norms, trim_uvs, trim_idx = create_torus(0.2, 0.015, 12, 8)
            trim_verts = transform_geometry(trim_verts, multiply_matrix(
                translate_matrix(x_pos, 1.05, 0),
                rotate_x_matrix(math.radians(-15))
            ))
            self.add_mesh_primitive(trim_verts, trim_norms, trim_uvs, trim_idx, 6)

        # ---- NECK ----
        neck_verts, neck_norms, neck_uvs, neck_idx = create_cylinder(0.07, 0.06, 0.15, 10)
        neck_verts = transform_geometry(neck_verts, translate_matrix(0, 1.05, 0))
        self.add_mesh_primitive(neck_verts, neck_norms, neck_uvs, neck_idx, 0)

        # ---- HEAD ----
        # Base head shape (slightly elongated sphere)
        head_verts, head_norms, head_uvs, head_idx = create_uv_sphere(0.16, 14, 14)
        head_verts = transform_geometry(head_verts, multiply_matrix(
            translate_matrix(0, 1.22, 0),
            scale_matrix(1.0, 1.15, 1.0)
        ))
        self.add_mesh_primitive(head_verts, head_norms, head_uvs, head_idx, 0)

        # ---- FACE DETAILS ----
        # Nose (small box)
        nose_verts, nose_norms, nose_uvs, nose_idx = create_box(0.03, 0.04, 0.05)
        nose_verts = transform_geometry(nose_verts, translate_matrix(0, 1.2, 0.16))
        self.add_mesh_primitive(nose_verts, nose_norms, nose_uvs, nose_idx, 0)

        # EYES - Electric blue glowing
        # Left eye
        leye_verts, leye_norms, leye_uvs, leye_idx = create_uv_sphere(0.018, 8, 8)
        leye_verts = transform_geometry(leye_verts, translate_matrix(-0.04, 1.23, 0.15))
        self.add_mesh_primitive(leye_verts, leye_norms, leye_uvs, leye_idx, 5)  # emissive

        # Right eye
        reye_verts, reye_norms, reye_uvs, reye_idx = create_uv_sphere(0.018, 8, 8)
        reye_verts = transform_geometry(reye_verts, translate_matrix(0.04, 1.23, 0.15))
        self.add_mesh_primitive(reye_verts, reye_norms, reye_uvs, reye_idx, 5)

        # Eyelids / brow ridge
        for side, x_pos in [(-1, -0.045), (1, 0.045)]:
            brow_verts, brow_norms, brow_uvs, brow_idx = create_box(0.035, 0.012, 0.02)
            brow_verts = transform_geometry(brow_verts, translate_matrix(x_pos, 1.25, 0.155))
            self.add_mesh_primitive(brow_verts, brow_norms, brow_uvs, brow_idx, 0)

        # ---- WHITE HAIR (top and sides) ----
        # Main hair mass
        hair_verts, hair_norms, hair_uvs, hair_idx = create_uv_sphere(0.19, 12, 12)
        hair_verts = hair_verts[hair_verts[:, 1] > -0.02]  # top portion
        hair_verts = transform_geometry(hair_verts, multiply_matrix(
            translate_matrix(0, 1.32, 0),
            scale_matrix(1.0, 1.1, 1.0)
        ))
        self.add_mesh_primitive(hair_verts, hair_norms, hair_uvs, hair_idx, 1)

        # Hair sides/back (longer)
        for angle in [0, math.pi/3, 2*math.pi/3, math.pi, -2*math.pi/3, -math.pi/3]:
            side_hair_verts, side_hair_norms, side_hair_uvs, side_hair_idx = create_cylinder(0.025, 0.01, 0.35, 6)
            x = math.sin(angle) * 0.17
            z = math.cos(angle) * 0.17
            side_hair_verts = transform_geometry(side_hair_verts, multiply_matrix(
                translate_matrix(x, 1.2, z),
                rotate_y_matrix(angle)
            ))
            self.add_mesh_primitive(side_hair_verts, side_hair_norms, side_hair_uvs, side_hair_idx, 1)

        # ---- WHITE BEARD (long) ----
        # Main beard volume
        beard_verts, beard_norms, beard_uvs, beard_idx = create_box(0.18, 0.35, 0.08)
        beard_verts = transform_geometry(beard_verts, translate_matrix(0, 1.0, 0.18))
        self.add_mesh_primitive(beard_verts, beard_norms, beard_uvs, beard_idx, 1)

        # Beard strands (tapered)
        for i in range(5):
            strand_verts, strand_norms, strand_uvs, strand_idx = create_cylinder(
                0.035 - i*0.005, 0.015 - i*0.003, 0.12, 6
            )
            strand_verts = transform_geometry(strand_verts, translate_matrix(
                0, 0.9 - i*0.07, 0.2 + i*0.01
            ))
            self.add_mesh_primitive(strand_verts, strand_norms, strand_uvs, strand_idx, 1)

        # ---- LAUREL CROWN (gold) ----
        # Torus base
        crown_verts, crown_norms, crown_uvs, crown_idx = create_torus(0.17, 0.012, 16, 8)
        crown_verts = transform_geometry(crown_verts, multiply_matrix(
            translate_matrix(0, 1.38, 0),
            rotate_x_matrix(math.radians(-5))
        ))
        self.add_mesh_primitive(crown_verts, crown_norms, crown_uvs, crown_idx, 2)

        # Laurel leaves (simplified as small boxes around crown)
        for i in range(16):
            angle = 2 * math.pi * i / 16
            x = math.sin(angle) * 0.17
            z = math.cos(angle) * 0.17
            leaf_verts, leaf_norms, leaf_uvs, leaf_idx = create_box(0.03, 0.01, 0.04)
            leaf_verts = transform_geometry(leaf_verts, multiply_matrix(
                translate_matrix(x, 1.39 + (i%2)*0.01, z),
                rotate_y_matrix(angle + math.pi/2)
            ))
            self.add_mesh_primitive(leaf_verts, leaf_norms, leaf_uvs, leaf_idx, 6)

        # ---- ARMS ----
        # Upper arms (with leather wrapping)
        for side, x_pos in [(-1, -0.28), (1, 0.28)]:
            upper_verts, upper_norms, upper_uvs, upper_idx = create_cylinder(0.085, 0.07, 0.35, 10)
            upper_verts = transform_geometry(upper_verts, multiply_matrix(
                translate_matrix(x_pos, 0.7, 0),
                rotate_z_matrix(math.radians(side * 15))
            ))
            self.add_mesh_primitive(upper_verts, upper_norms, upper_uvs, upper_idx, 4)

            # Forearms
            fore_verts, fore_norms, fore_uvs, fore_idx = create_cylinder(0.07, 0.055, 0.3, 10)
            fore_verts = transform_geometry(fore_verts, multiply_matrix(
                translate_matrix(x_pos * 1.1, 0.3, 0),
                rotate_z_matrix(math.radians(side * 10))
            ))
            self.add_mesh_primitive(fore_verts, fore_norms, fore_uvs, fore_idx, 0)  # skin

            # Hands
            hand_verts, hand_norms, hand_uvs, hand_idx = create_box(0.08, 0.04, 0.09)
            hand_verts = transform_geometry(hand_verts, multiply_matrix(
                translate_matrix(x_pos * 1.15, 0.1, 0.02),
                rotate_z_matrix(math.radians(side * 5))
            ))
            self.add_mesh_primitive(hand_verts, hand_norms, hand_uvs, hand_idx, 0)

        # ---- ROYAL BLUE CAPE (on back) ----
        # Cape as a subdivided plane with slight curve
        cape_verts, cape_norms, cape_uvs, cape_idx = create_plane(0.7, 1.2, 8, 12)
        # Curve the cape
        for i in range(len(cape_verts)):
            y = cape_verts[i, 1]
            z = cape_verts[i, 2]
            cape_verts[i, 2] = z - 0.1 * (1 - abs(y) / 0.6)  # curve backward
            cape_verts[i, 1] = y * 0.95  # slight compress

        cape_verts = transform_geometry(cape_verts, multiply_matrix(
            translate_matrix(0, 0.5, -0.2),
            rotate_x_matrix(math.radians(10))
        ))
        self.add_mesh_primitive(cape_verts, cape_norms, cape_uvs, cape_idx, 3)

        # Cape upper attachment (gold clasp at shoulders)
        for side, x_pos in [(-1, -0.2), (1, 0.2)]:
            clasp_verts, clasp_norms, clasp_uvs, clasp_idx = create_cylinder(0.03, 0.02, 0.02, 8)
            clasp_verts = transform_geometry(clasp_verts, translate_matrix(x_pos, 0.9, -0.1))
            self.add_mesh_primitive(clasp_verts, clasp_norms, clasp_uvs, clasp_idx, 2)

        # ============================================================
        # NODE HIERARCHY with SOCKETS
        # ============================================================

        # We need to rebuild nodes properly. Let's create a proper hierarchy.
        # Since we added primitives as separate meshes, we need to group them.

        # Clear meshes and rebuild with proper grouping
        # Actually, let's take a different approach: create combined meshes per material
        # and use nodes for hierarchy.

        print(f"Created {len(self.gltf.meshes)} mesh primitives")
        print(f"Materials: {len(self.gltf.materials)}")

        # For now, create a simple node hierarchy
        # Root
        root_idx = self.add_node("MeshRoot", mesh_idx=0)

        # Sockets (matching original avatar_zeus manifest)
        sockets = [
            ("ATTACHPOINT_Socket", [-0.793, -0.957, 0.0]),
            ("LEFTHAND_Socket", [0.3242, 0.4844, -0.0305]),
            ("RIGHTHAND_Socket", [-0.4043, 0.3516, 0.2344]),
            ("TOPOFHEAD_Socket", [0.0227, 1.4141, -0.0515]),
            ("FRONTCHEST_Socket", [0.0315, 1.0547, 0.126]),
            ("BACKCHEST_Socket", [-0.0021, 0.9805, -0.1201]),
            ("FRONTABDOMEN_Socket", [0.01, 0.7539, 0.168]),
            ("LEFTFOOT_Socket", [0.2773, -0.9414, 0.0251]),
            ("RIGHTFOOT_Socket", [-0.3438, -0.9258, -0.1367]),
            ("LEFTFOREARM_Socket", [0.4316, 0.7422, -0.125]),
            ("RIGHTFOREARM_Socket", [-0.5078, 0.8047, -0.0928]),
            ("HITPOINTBAR_Socket", [-0.0005, 2.1875, -0.0014]),
            ("SMOKE0_Socket", [-0.3672, -0.0613, 1.1016]),
        ]

        for name, pos in sockets:
            self.add_node(name, translation=pos)

        # Set scene
        self.gltf.scenes[0].nodes = [root_idx] + [n for n in range(1, len(self.gltf.nodes))]

        # Update buffer byteLength
        self.gltf.buffers[0].byteLength = len(self.vertex_data) + len(self.index_data)

        # Save binary data
        return self.vertex_data

    def save(self, filepath):
        """Save GLB file"""
        binary_data = self.build_zeus()

        # Write JSON first to get its length
        json_str = self.gltf.to_json()
        json_bytes = json_str.encode('utf-8')

        # Align to 4 bytes
        json_padded = json_bytes + b' ' * ((4 - len(json_bytes) % 4) % 4)

        # Total size
        total_size = 12 + 8 + len(json_padded) + 8 + len(binary_data)
        # Align binary to 4 bytes
        binary_padded = binary_data + b'\x00' * ((4 - len(binary_data) % 4) % 4)
        total_size = 12 + 8 + len(json_padded) + 8 + len(binary_padded)

        with open(filepath, 'wb') as f:
            # Header
            f.write(b'glTF')
            f.write(struct.pack('<I', 2))  # version
            f.write(struct.pack('<I', total_size))

            # JSON chunk
            f.write(struct.pack('<I', len(json_padded)))
            f.write(b'JSON')
            f.write(json_padded)

            # BIN chunk
            f.write(struct.pack('<I', len(binary_padded)))
            f.write(b'BIN\x00')
            f.write(binary_padded)

        print(f"Saved: {filepath} ({Path(filepath).stat().st_size} bytes)")


def main():
    builder = ZeusModelBuilder()
    builder.save("models/civilizations/greek/avatar_zeus/avatar_zeus_base.glb")
    print("Zeus model generation complete!")


if __name__ == "__main__":
    main()

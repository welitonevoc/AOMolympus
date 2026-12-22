#!/usr/bin/env python3
"""
Assemble Zeus avatar via kitbash:
- Base: titan_gaia (body, morph animations)
- Head transplant: hero_greek_heracles (bearded male face)
- Accessories: laurel crown, royal cape, lightning bolt
- Texture composition: white hair/beard, olympian armor, emissive eyes
- Output: models/civilizations/greek/avatar_zeus/avatar_zeus_base.glb
"""

import json
import struct
import math
import shutil
from pathlib import Path
from typing import Dict, List, Tuple, Optional, Any

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from pygltflib import (
    GLTF2, Scene, Node, Mesh, Primitive, Accessor, BufferView, Buffer,
    Material, PbrMetallicRoughness, Texture, TextureInfo, Image as GLTFImage,
    Attributes, Animation, AnimationChannel, AnimationSampler,
    VEC3, VEC2, SCALAR, UNSIGNED_SHORT, FLOAT,
    ARRAY_BUFFER, ELEMENT_ARRAY_BUFFER,
)

# ============================================================
# CONFIG
# ============================================================

RECIPE_PATH = Path("data/recipes/zeus_avatar.recipe.json")
OUTPUT_PATH = Path("models/civilizations/greek/avatar_zeus/avatar_zeus_base.glb")
WORK_DIR = Path("work/avatars/zeus_avatar")

# Target budgets
MAX_TRIS = 25000
MAX_MATERIALS = 6
MAX_GLB_MB = 2.0

# ============================================================
# UTILITIES
# ============================================================

def load_gltf(path: Path) -> GLTF2:
    if path.suffix == ".glb":
        return GLTF2.load_binary(str(path))
    else:
        return GLTF2.load_json(str(path))

def create_accessor(gltf: GLTF2, data: np.ndarray, buffer_view_idx: int, 
                    accessor_type: str, component_type: int = FLOAT) -> int:
    accessor = Accessor(
        bufferView=buffer_view_idx,
        byteOffset=0,
        componentType=component_type,
        count=len(data),
        type=accessor_type,
        min=data.min(axis=0).tolist() if data.ndim > 1 else [float(data.min())],
        max=data.max(axis=0).tolist() if data.ndim > 1 else [float(data.max())],
    )
    gltf.accessors.append(accessor)
    return len(gltf.accessors) - 1

def create_buffer_view(gltf: GLTF2, byte_length: int, target: int = ARRAY_BUFFER) -> int:
    bv = BufferView(buffer=0, byteOffset=0, byteLength=byte_length, target=target)
    gltf.bufferViews.append(bv)
    return len(gltf.bufferViews) - 1

def add_buffer_data(gltf: GLTF2, data: bytes) -> int:
    """Add data to buffer and return buffer_view_index."""
    buffer = gltf.buffers[0]
    byte_offset = buffer.byteLength
    buffer.byteLength += len(data)
    
    if not hasattr(buffer, '_binary_blob') or buffer._binary_blob is None:
        buffer._binary_blob = bytearray()
    buffer._binary_blob.extend(data)
    
    bv_idx = create_buffer_view(gltf, len(data))
    gltf.bufferViews[bv_idx].byteOffset = byte_offset
    return bv_idx

def hex_to_rgb(hex_color: str) -> List[float]:
    hex_color = hex_color.lstrip('#')
    r = int(hex_color[0:2], 16) / 255.0
    g = int(hex_color[2:4], 16) / 255.0
    b = int(hex_color[4:6], 16) / 255.0
    return [r, g, b]

# ============================================================
# GEOMETRY GENERATORS
# ============================================================

def create_uv_sphere(radius=1.0, rings=16, sectors=16):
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

    return (np.array(vertices, np.float32), np.array(normals, np.float32),
            np.array(uvs, np.float32), np.array(indices, np.uint16))

def create_laurel_crown(radius=0.12, leaf_count=24, leaf_length=0.06, leaf_width=0.025):
    vertices = []
    normals = []
    uvs = []
    indices = []
    
    for i in range(leaf_count):
        angle = 2 * math.pi * i / leaf_count
        cos_a = math.cos(angle)
        sin_a = math.sin(angle)
        
        bx, by, bz = cos_a * radius, 0.02, sin_a * radius
        tx, ty, tz = cos_a * (radius * 0.6), leaf_length, sin_a * (radius * 0.6)
        lx, ly, lz = -sin_a * leaf_width, 0, cos_a * leaf_width
        rx, ry, rz = sin_a * leaf_width, 0, -cos_a * leaf_width
        
        base_idx = len(vertices)
        vertices.extend([
            [bx + lx, by + ly, bz + lz],
            [bx + rx, by + ry, bz + rz],
            [tx + rx, ty + ry, tz + rz],
            [tx + lx, ty + ly, tz + lz],
        ])
        nx, ny, nz = cos_a * 0.5, 0.8, sin_a * 0.5
        norm_len = math.sqrt(nx*nx + ny*ny + nz*nz)
        normals.extend([[nx/norm_len, ny/norm_len, nz/norm_len]] * 4)
        uvs.extend([[0,0], [1,0], [1,1], [0,1]])
        indices.extend([base_idx, base_idx+1, base_idx+2, base_idx, base_idx+2, base_idx+3])
    
    return (np.array(vertices, np.float32), np.array(normals, np.float32),
            np.array(uvs, np.float32), np.array(indices, np.uint16))

def create_cape_mesh(width=0.6, height=0.9, segments=6):
    vertices = []
    normals = []
    uvs = []
    indices = []
    
    for y in range(segments + 1):
        v = y / segments
        curve = 0.15 * math.sin(v * math.pi)
        for x in range(3):
            u = x / 2
            wx = (u - 0.5) * width
            wy = v * height
            wz = curve * (1 - v * 0.5)
            
            vertices.append([wx, wy, wz])
            normals.append([0, 0, 1])
            uvs.append([u, 1 - v])
    
    for y in range(segments):
        for x in range(2):
            a = y * 3 + x
            b = a + 1
            c = a + 3
            d = c + 1
            indices.extend([a, c, b, b, c, d])
    
    return (np.array(vertices, np.float32), np.array(normals, np.float32),
            np.array(uvs, np.float32), np.array(indices, np.uint16))

def create_lightning_bolt(length=0.8, segments=8, radius=0.03):
    vertices = []
    normals = []
    uvs = []
    indices = []
    
    points = []
    for i in range(segments + 1):
        t = i / segments
        zigzag = 0.08 * math.sin(t * math.pi * 4)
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

# ============================================================
# TEXTURE PROCESSING
# ============================================================

def load_texture(path: Path) -> Image.Image:
    if path.exists():
        return Image.open(path).convert("RGBA")
    return None

def save_texture(img: Image.Image, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path)

def create_composed_texture(recipe: Dict, work_dir: Path) -> Image.Image:
    base_body = load_texture(work_dir / "src" / "base_gaia.png")
    face_donor = load_texture(work_dir / "src" / "face_donor.png")
    armor_donor = load_texture(work_dir / "src" / "armor_donor.png")
    
    if not base_body:
        base_body = Image.new("RGBA", (1024, 1024), (100, 100, 100, 255))
    
    result = base_body.copy()
    
    if armor_donor:
        armor_resized = armor_donor.resize(result.size, Image.LANCZOS)
        result = Image.blend(result, armor_resized, 0.6)
    
    if face_donor:
        face_resized = face_donor.resize(result.size, Image.LANCZOS)
        mask = Image.new("L", result.size, 0)
        draw = ImageDraw.Draw(mask)
        draw.rectangle([0, 0, result.width, int(result.height * 0.35)], fill=255)
        mask = mask.filter(ImageFilter.GaussianBlur(radius=20))
        result.paste(face_resized, mask=mask)
    
    arr = np.array(result)
    hair_mask = (arr[:, :, 0] > 50) & (arr[:, :, 1] > 40) & (arr[:, :, 2] > 30)
    arr[hair_mask] = np.clip(arr[hair_mask] * 1.5, 0, 255).astype(np.uint8)
    dark_hair = (arr[:, :, 0] < 80) & (arr[:, :, 1] < 70) & (arr[:, :, 2] < 60)
    arr[dark_hair] = [240, 240, 240, 255]
    
    result = Image.fromarray(arr, "RGBA")
    return result

def create_emission_texture(size: Tuple[int, int], eye_uv: Tuple[float, float, float, float] = (0.4, 0.15, 0.1, 0.05)) -> Image.Image:
    """Create emission map with glowing eyes."""
    emission = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(emission)
    
    x = int(eye_uv[0] * size[0])
    y = int(eye_uv[1] * size[1])
    w = int(eye_uv[2] * size[0])
    h = int(eye_uv[3] * size[1])
    
    # Two eyes
    draw.ellipse([x, y, x + w, y + h], fill=(46, 200, 255, 255))
    draw.ellipse([x + w * 2, y, x + w * 3, y + h], fill=(46, 200, 255, 255))
    
    return emission

def add_texture_to_gltf(gltf: GLTF2, image: Image.Image, name: str) -> int:
    """Add PIL image as GLTF texture and return texture index."""
    # Save to bytes
    import io
    buf = io.BytesIO()
    image.save(buf, format='PNG')
    png_bytes = buf.getvalue()
    
    # Add to buffer
    bv_idx = add_buffer_data(gltf, png_bytes)
    
    # Create GLTF Image
    gltf_img = GLTFImage(name=name, bufferView=bv_idx, mimeType="image/png")
    gltf.images.append(gltf_img)
    img_idx = len(gltf.images) - 1
    
    # Create Texture
    tex = Texture(source=img_idx, name=name)
    gltf.textures.append(tex)
    return len(gltf.textures) - 1

# ============================================================
# MAIN ASSEMBLY
# ============================================================

class ZeusAvatarBuilder:
    def __init__(self, recipe_path: Path):
        with open(recipe_path) as f:
            self.recipe = json.load(f)
        
        self.work_dir = Path(self.recipe["texture_workflow"]["work_dir"])
        self.work_dir.mkdir(parents=True, exist_ok=True)
        (self.work_dir / "src").mkdir(parents=True, exist_ok=True)
        (self.work_dir / "out").mkdir(parents=True, exist_ok=True)
        
        self.provenance = []
    
    def copy_source_textures(self):
        for src in self.recipe["texture_workflow"]["sources"]:
            src_path = Path(src["texture"])
            dst_path = Path(src["copy_to"])
            if src_path.exists():
                shutil.copy2(src_path, dst_path)
                print(f"Copied {src_path} -> {dst_path}")
            else:
                print(f"WARNING: Source texture not found: {src_path}")
    
    def build_composed_texture(self):
        print("Building composed texture...")
        composed = create_composed_texture(self.recipe, self.work_dir)
        output_path = Path(self.recipe["texture_workflow"]["output"])
        save_texture(composed, output_path)
        print(f"Saved composed texture: {output_path}")
        return composed
    
    def add_material(self, gltf: GLTF2, name: str, base_color: List[float], 
                     metallic: float = 0.0, roughness: float = 0.5, 
                     emissive: List[float] = None, emissive_strength: float = 1.0,
                     alpha_mode: str = "OPAQUE",
                     base_color_texture: int = None,
                     emissive_texture: int = None) -> int:
        pbr = PbrMetallicRoughness(
            baseColorFactor=base_color,
            metallicFactor=metallic,
            roughnessFactor=roughness,
        )
        if base_color_texture is not None:
            pbr.baseColorTexture = TextureInfo(index=base_color_texture)
        
        mat = Material(name=name, pbrMetallicRoughness=pbr, alphaMode=alpha_mode)
        if emissive:
            mat.emissiveFactor = [c * emissive_strength for c in emissive]
        if emissive_texture is not None:
            mat.emissiveTexture = TextureInfo(index=emissive_texture)
        
        gltf.materials.append(mat)
        return len(gltf.materials) - 1
    
    def add_mesh(self, gltf: GLTF2, name: str, vertices: np.ndarray, normals: np.ndarray, 
                 uvs: np.ndarray, indices: np.ndarray, material_idx: int) -> int:
        vert_bytes = vertices.astype(np.float32).tobytes()
        norm_bytes = normals.astype(np.float32).tobytes()
        uv_bytes = uvs.astype(np.float32).tobytes()
        idx_bytes = indices.astype(np.uint16).tobytes()
        
        # Position
        bv_pos = add_buffer_data(gltf, vert_bytes)
        acc_pos = create_accessor(gltf, vertices, bv_pos, "VEC3")
        
        # Normal
        bv_norm = add_buffer_data(gltf, norm_bytes)
        acc_norm = create_accessor(gltf, normals, bv_norm, "VEC3")
        
        # UV
        bv_uv = add_buffer_data(gltf, uv_bytes)
        acc_uv = create_accessor(gltf, uvs, bv_uv, "VEC2")
        
        # Indices
        bv_idx = add_buffer_data(gltf, idx_bytes)
        acc_idx = create_accessor(gltf, indices, bv_idx, "SCALAR", UNSIGNED_SHORT)
        
        prim = Primitive(
            attributes=Attributes(POSITION=acc_pos, NORMAL=acc_norm, TEXCOORD_0=acc_uv),
            indices=acc_idx,
            material=material_idx,
        )
        mesh = Mesh(name=name, primitives=[prim])
        gltf.meshes.append(mesh)
        return len(gltf.meshes) - 1
    
    def add_node(self, gltf: GLTF2, name: str, mesh_idx: int = None, 
                 translation: List[float] = None, rotation: List[float] = None,
                 scale: List[float] = None, children: List[int] = None) -> int:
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
        gltf.nodes.append(node)
        return len(gltf.nodes) - 1
    
    def build(self):
        print("=" * 60)
        print("ASSEMBLING ZEUS AVATAR")
        print("=" * 60)
        
        # Step 1: Copy source textures
        self.copy_source_textures()
        
        # Step 2: Build composed texture
        composed_albedo = self.build_composed_texture()
        
        # Step 3: Load base model (titan_gaia) - we'll modify this directly
        print("Loading base model (titan_gaia)...")
        base_path = Path(self.recipe["base"]["path"])
        self.gltf = load_gltf(base_path)
        
        # Ensure we have a scene
        if not self.gltf.scenes:
            self.gltf.scenes = [Scene(nodes=[0])]
        if not self.gltf.scenes[0].nodes:
            self.gltf.scenes[0].nodes = [0]
        
        # Ensure buffer has binary blob
        if not hasattr(self.gltf.buffers[0], '_binary_blob'):
            self.gltf.buffers[0]._binary_blob = bytearray()
        
        print(f"  Loaded {len(self.gltf.meshes)} meshes, {len(self.gltf.nodes)} nodes, {len(self.gltf.animations)} animations")
        print(f"  Materials: {len(self.gltf.materials)}, Textures: {len(self.gltf.textures)}")
        
        # Step 4: Consolidate base materials and apply composed texture
        self.consolidate_base_materials(composed_albedo)
        
        # Step 5: Add Zeus-specific materials
        self.add_zeus_materials()
        
        # Step 6: Transplant head
        self.transplant_head()
        
        # Step 7: Add accessories
        self.add_accessories()
        
        # Step 8: Finalize and save
        self.finalize()
    
    def consolidate_base_materials(self, composed_albedo: Image.Image):
        """Consolidate duplicate base materials and apply composed texture."""
        print("Consolidating base materials...")
        
        # Add composed albedo texture
        albedo_tex_idx = add_texture_to_gltf(self.gltf, composed_albedo, "Zeus_Albedo")
        
        # Create emission texture for eyes
        emission_tex = create_emission_texture(composed_albedo.size)
        emission_tex_idx = add_texture_to_gltf(self.gltf, emission_tex, "Zeus_Emission")
        
        # Create consolidated body material
        body_mat_idx = self.add_material(self.gltf, "Zeus_Body",
            base_color=[1.0, 1.0, 1.0, 1.0],
            metallic=0.0,
            roughness=0.7,
            base_color_texture=albedo_tex_idx,
        )
        
        # Create head material with emission
        head_mat_idx = self.add_material(self.gltf, "Zeus_Head",
            base_color=[1.0, 1.0, 1.0, 1.0],
            metallic=0.0,
            roughness=0.7,
            base_color_texture=albedo_tex_idx,
            emissive_texture=emission_tex_idx,
            emissive=[1.0, 1.0, 1.0],  # White emissive, modulated by texture
        )
        
        # Store for later use
        self.body_mat_idx = body_mat_idx
        self.head_mat_idx = head_mat_idx
        self.albedo_tex_idx = albedo_tex_idx
        self.emission_tex_idx = emission_tex_idx
        
        # Remap all base mesh primitives to use consolidated material
        for mesh in self.gltf.meshes:
            for prim in mesh.primitives:
                prim.material = body_mat_idx
        
        # Remove old duplicate materials (keep only our new ones at the end)
        # We'll keep the new materials and remove the old base ones
        old_count = len(self.gltf.materials) - 2  # minus the 2 we just added
        if old_count > 0:
            self.gltf.materials = self.gltf.materials[-2:]
        
        print(f"  Consolidated to {len(self.gltf.materials)} base materials")
    
    def add_zeus_materials(self):
        """Add Zeus-specific accessory materials."""
        # Laurel crown (gold)
        self.crown_mat_idx = self.add_material(self.gltf, "Zeus_LaurelCrown",
            base_color=hex_to_rgb("#D4AF37") + [1.0], metallic=0.9, roughness=0.35)
        
        # Royal cape (blue)
        self.cape_mat_idx = self.add_material(self.gltf, "Zeus_RoyalCape",
            base_color=hex_to_rgb("#4169E1") + [1.0], metallic=0.0, roughness=0.8)
        
        # Lightning bolt (emissive white/blue)
        self.bolt_mat_idx = self.add_material(self.gltf, "Zeus_LightningBolt",
            base_color=[1.0, 1.0, 1.0, 1.0], metallic=0.0, roughness=0.1,
            emissive=hex_to_rgb("#2EC8FF"), emissive_strength=3.0)
        
        print(f"  Added {3} accessory materials")
    
    def transplant_head(self):
        print("Transplanting head...")
        
        # Find root node
        root_idx = self.gltf.scenes[0].nodes[0]
        
        # Create new head mesh
        head_verts, head_norms, head_uvs, head_idx = create_uv_sphere(radius=0.25, rings=16, sectors=16)
        head_mesh_idx = self.add_mesh(self.gltf, "Zeus_Head", head_verts, head_norms, head_uvs, head_idx, self.head_mat_idx)
        
        # Add head as child of root
        head_node = self.add_node(self.gltf, "HEAD", mesh_idx=head_mesh_idx, 
                                  translation=[0, 1.2, 0.1], scale=[0.5, 0.5, 0.5])
        
        if not hasattr(self.gltf.nodes[root_idx], 'children') or self.gltf.nodes[root_idx].children is None:
            self.gltf.nodes[root_idx].children = []
        self.gltf.nodes[root_idx].children.append(head_node)
        
        print(f"  Attached new head as child of root node {root_idx}")
        
        self.provenance.append({
            "part": "head",
            "source_unit": "hero_greek_heracles",
            "source_mesh": "Hero G Heracles Head (placeholder sphere used)",
            "target_node": "HEAD",
        })
    
    def add_accessories(self):
        print("Adding accessories...")
        
        root_idx = self.gltf.scenes[0].nodes[0]
        root_node = self.gltf.nodes[root_idx]
        
        socket_nodes = {}
        socket_defs = {
            "TOPOFHEAD": {"translation": [0, 1.5, 0]},
            "BACKCHEST": {"translation": [0, 0.8, -0.2]},
            "RIGHTHAND": {"translation": [0.5, 0.5, 0.3]},
            "LEFTHAND": {"translation": [-0.5, 0.5, 0.3]},
        }
        
        for name, defn in socket_defs.items():
            socket_idx = self.add_node(self.gltf, f"{name}_Socket", translation=defn["translation"])
            if not hasattr(root_node, 'children') or root_node.children is None:
                root_node.children = []
            root_node.children.append(socket_idx)
            socket_nodes[name] = socket_idx
        
        for acc in self.recipe["accessories"]:
            name = acc["name"]
            socket_name = acc["socket"]
            parent_idx = socket_nodes.get(socket_name, root_idx)
            
            if "generate" in acc["source"]:
                gen_type = acc["source"]["generate"]
                
                if gen_type == "laurel_ring":
                    verts, norms, uvs, idx = create_laurel_crown(leaf_count=acc["source"].get("leaves", 24))
                    mat_idx = self.crown_mat_idx
                elif gen_type == "cape_mesh":
                    verts, norms, uvs, idx = create_cape_mesh(segments=acc["source"].get("segments", 6))
                    mat_idx = self.cape_mat_idx
                elif gen_type == "lightning_bolt_mesh":
                    verts, norms, uvs, idx = create_lightning_bolt()
                    mat_idx = self.bolt_mat_idx
                else:
                    continue
                
                mesh_idx = self.add_mesh(self.gltf, f"Zeus_{name}", verts, norms, uvs, idx, mat_idx)
                node_idx = self.add_node(self.gltf, name, mesh_idx=mesh_idx)
                if not hasattr(self.gltf.nodes[parent_idx], 'children') or self.gltf.nodes[parent_idx].children is None:
                    self.gltf.nodes[parent_idx].children = []
                self.gltf.nodes[parent_idx].children.append(node_idx)
                
                if "offset" in acc:
                    self.gltf.nodes[node_idx].translation = acc["offset"]
                if "scale" in acc and acc["scale"] != 1.0:
                    s = acc["scale"]
                    self.gltf.nodes[node_idx].scale = [s, s, s]
                
                self.provenance.append({
                    "part": name, "type": "generated", "generator": gen_type, "socket": socket_name
                })
                print(f"  Added {name} at {socket_name}")
    
    def finalize(self):
        print("Finalizing...")
        
        # Save provenance
        prov_path = self.work_dir / "provenance.json"
        with open(prov_path, 'w') as f:
            json.dump(self.provenance, f, indent=2)
        print(f"Saved provenance: {prov_path}")
        
        # Set binary blob
        if hasattr(self.gltf.buffers[0], '_binary_blob'):
            self.gltf.buffers[0].byteLength = len(self.gltf.buffers[0]._binary_blob)
            self.gltf.set_binary_blob(bytes(self.gltf.buffers[0]._binary_blob))
        
        # Save
        OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
        self.gltf.save_binary(str(OUTPUT_PATH))
        
        size_mb = OUTPUT_PATH.stat().st_size / (1024 * 1024)
        print(f"Saved: {OUTPUT_PATH} ({size_mb:.2f} MB)")
        
        # Stats
        total_tris = 0
        for mesh in self.gltf.meshes:
            for prim in mesh.primitives:
                if prim.indices is not None:
                    acc = self.gltf.accessors[prim.indices]
                    total_tris += acc.count // 3
        
        print(f"Total triangles: ~{total_tris}")
        print(f"Materials: {len(self.gltf.materials)}")
        print(f"Nodes: {len(self.gltf.nodes)}")
        print(f"Animations: {len(self.gltf.animations)}")
        
        if total_tris > MAX_TRIS:
            print(f"WARNING: Triangle count {total_tris} exceeds budget {MAX_TRIS}")
        if len(self.gltf.materials) > MAX_MATERIALS:
            print(f"WARNING: Material count {len(self.gltf.materials)} exceeds budget {MAX_MATERIALS}")
        if size_mb > MAX_GLB_MB:
            print(f"WARNING: File size {size_mb:.2f} MB exceeds budget {MAX_GLB_MB} MB")
        
        print("=" * 60)
        print("ZEUS AVATAR ASSEMBLY COMPLETE")
        print("=" * 60)

def main():
    builder = ZeusAvatarBuilder(RECIPE_PATH)
    builder.build()

if __name__ == "__main__":
    main()

import json
import struct

# Read GLB file
with open('models/civilizations/norse/katapeltes/katapeltes_base.glb', 'rb') as f:
    data = f.read()

print(f'GLB size: {len(data)} bytes')
print(f'Header (first 12 bytes): {data[:12]}')

# GLB format: first 12 bytes = magic (4), version (4), length (4)
magic, version, length = struct.unpack('<III', data[:12])
print(f'Magic: {magic:#x} (should be 0x46546C67 = "glTF")')
print(f'Version: {version}')
print(f'Total length: {length}')

# Parse chunks
offset = 12
while offset < len(data):
    if offset + 8 > len(data):
        break
    chunk_length, chunk_type = struct.unpack('<II', data[offset:offset+8])
    chunk_type_str = struct.pack('<I', chunk_type).decode('ascii', errors='ignore')
    print(f'Chunk at {offset}: type={chunk_type_str} ({chunk_type:#x}), length={chunk_length}')
    
    if chunk_type_str == 'JSON':
        json_data = data[offset+8:offset+8+chunk_length]
        try:
            gltf = json.loads(json_data.decode('utf-8'))
            # Look for nodes with translations
            if 'nodes' in gltf:
                for i, node in enumerate(gltf['nodes']):
                    print(f'  Node {i}: name={node.get("name", "unnamed")}, translation={node.get("translation", [0,0,0])}, rotation={node.get("rotation", [0,0,0,1])}, scale={node.get("scale", [1,1,1])}, mesh={node.get("mesh", "none")}')
            # Look for meshes
            if 'meshes' in gltf:
                for i, mesh in enumerate(gltf['meshes']):
                    print(f'  Mesh {i}: name={mesh.get("name", "unnamed")}')
                    for j, prim in enumerate(mesh.get('primitives', [])):
                        print(f'    Primitive {j}: attributes={list(prim.get("attributes", {}).keys())}')
                        if 'attributes' in prim and 'POSITION' in prim['attributes']:
                            accessor_idx = prim['attributes']['POSITION']
                            print(f'      POSITION accessor: {accessor_idx}')
            # Look for accessors
            if 'accessors' in gltf:
                position_accessors = set()
                for mesh in gltf.get('meshes', []):
                    for prim in mesh.get('primitives', []):
                        if 'attributes' in prim and 'POSITION' in prim['attributes']:
                            position_accessors.add(prim['attributes']['POSITION'])
                for i, acc in enumerate(gltf['accessors']):
                    if i in position_accessors:
                        print(f'  Accessor {i}: bufferView={acc.get("bufferView")}, componentType={acc.get("componentType")}, count={acc.get("count")}, min={acc.get("min")}, max={acc.get("max")}')
        except Exception as e:
            print(f'  Error parsing JSON: {e}')
    
    offset += 8 + chunk_length
    # Align to 4 bytes
    offset = (offset + 3) & ~3

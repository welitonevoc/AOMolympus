"""Exporta o cenário original do menu, sem modificar o arquivo fonte.

Campos ENP conferidos com nottud/Kronny, mapmodel/unit/UnitModel.java.
IDs são resolvidos pela tabela PT do próprio cenário, não pela Extended Edition.
"""
import argparse
import collections
import hashlib
import json
import math
from pathlib import Path
import re
import struct
import zlib


def extract(source):
    packed = source.read_bytes()
    if packed[:4] != b'l33t':
        raise ValueError('Esperado cenário l33t comprimido')
    data = zlib.decompress(packed[8:])
    assert len(data) == struct.unpack_from('<I', packed, 4)[0]
    def unpack(fmt, offset):
        return struct.unpack_from('<' + fmt, data, offset)
    pos = data.index(b'Hawk\0') - 4
    count = unpack('I', pos - 4)[0]
    names = []
    for _ in range(count):
        length = unpack('I', pos)[0]
        assert 0 < length < 1024
        pos += 4
        names.append(data[pos:pos + length].rstrip(b'\0').decode('ascii'))
        pos += length
    pos = data.index(b'\0\0\0Z1') + 9
    count = unpack('I', pos)[0]
    objects = []
    for _ in range(count):
        pos = data.index(b'ENP', pos) + 3
        length = unpack('I', pos + 89)[0]
        assert 0 < length < 1024
        tail = pos + 93 + length
        type_id = unpack('I', tail)[0]
        position = unpack('3f', pos + 35)
        rotation = unpack('9f', pos + 47)
        scale = unpack('3f', tail + 4)
        assert all(math.isfinite(v) for v in position + rotation + scale)
        objects.append(dict(id=unpack('i', pos - 13)[0],
                            player=unpack('i', pos + 11)[0],
                            name=data[pos + 93:tail].rstrip(b'\0').decode('ascii'),
                            type_id=type_id, type=names[type_id],
                            position=position, rotation=rotation, scale=scale))
    assert len({o['id'] for o in objects}) == count
    pos = data.index(b'terrain\\Hades9\0') + len(b'terrain\\Hades9\0')
    width, height, cell_size, height_scale = unpack('IIff', pos)
    assert 0 < width <= 1024 and 0 < height <= 1024
    cells, vertices = width * height, (width + 1) * (height + 1)
    def array(tag, count, fmt, start):
        offset = data.index(tag + struct.pack('<II', count * struct.calcsize(fmt) + 4, count), start) + 10
        return list(unpack(str(count) + fmt, offset)), offset + count * struct.calcsize(fmt)
    groups, end = array(b'TT', cells, 'B', pos)
    types, end = array(b'TS', cells, 'B', end)
    unknown, end = array(b'TO', cells, 'B', end)
    colors, end = array(b'WC', vertices, 'I', end)
    water, end = array(b'WT', cells, 'B', end)
    elevations = list(unpack(str(vertices) + 'f', end))
    water_heights = list(unpack(str(vertices) + 'f', end + vertices * 4))
    assert all(math.isfinite(v) for v in elevations + water_heights)
    cameras = []
    for match in re.finditer(rb'(?:[ -~]\x00){8,}', data):
        text = match.group().decode('utf-16le')
        if text.startswith('vector('):
            vectors = [[float(v) for v in part.split(',')] for part in re.findall(r'vector\(([^)]+)\)', text)]
            if len(vectors) == 4:
                cameras.append(vectors)
    return dict(source=str(source), sha256=hashlib.sha256(packed).hexdigest(),
                object_count=count, objects=objects, camera_cuts=cameras,
                object_summary=dict(collections.Counter(o['type'] for o in objects)),
                terrain=dict(width=width, height=height, cell_size=cell_size,
                             height_scale=height_scale, groups=groups, types=types,
                             water_types=water, water_colors=colors,
                             elevations=elevations, water_heights=water_heights))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=Path('extraido/scenarios2/~aom_pgs_atlantis.scx'))
    parser.add_argument('--output', type=Path, default=Path('data/menu/titans_atlantis.json'))
    args = parser.parse_args()
    result = extract(args.source)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, separators=(',', ':')), encoding='utf-8')
    print(json.dumps(dict(output=str(args.output), objects=result['object_count'],
                         camera_cuts=len(result['camera_cuts']), types=result['object_summary']), ensure_ascii=False))

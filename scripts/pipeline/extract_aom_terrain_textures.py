#!/usr/bin/env python3
"""Extrai TODAS as texturas de terreno do AoM original (textures.bar / textures2.bar).

Fonte (somente leitura): /sdcard/aom/textures/*.bar
Saida: assets/textures/terrain/aom/<nome>.png + catalog.json (gitignored, R9).

Formatos RTS3 suportados (descobertos por inspecao dos arquivos reais):
  fmt 3 -> 8 bits indexado; paleta BGRA32 no offset do cabecalho [20]
  fmt 7 -> 8 bits cinza (mascaras de blend entre terrenos)
Cabecalho: 'RTS3', usage, alpha, fmt, mips, w, h; mip table (offset,len) por mip.

Uso: python3 scripts/pipeline/extract_aom_terrain_textures.py [--src /sdcard/aom/textures]
"""
import argparse
import json
import struct
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]


def bar_entries(data: bytes):
    count, _dir_size, dir_off = struct.unpack_from('<III', data, 12)
    p = dir_off
    for _ in range(count):
        off, size = struct.unpack_from('<II', data, p)
        q = p + 20
        end = data.index(b'\0', q)
        yield data[q:end].decode('latin1'), off, size
        p = end + 1


def decode_ddt(blob: bytes):
    if blob[:4] != b'RTS3':
        return None
    fmt, mips = blob[6], blob[7]
    w, h = struct.unpack_from('<II', blob, 8)
    if fmt == 3:
        pal_count, pal_off = struct.unpack_from('<II', blob, 16)
        mip_off, mip_len = struct.unpack_from('<II', blob, 40)
        pal = blob[pal_off:pal_off + pal_count * 4]
        lut = [(pal[i * 4 + 2], pal[i * 4 + 1], pal[i * 4], 255) for i in range(pal_count)]
        idx = blob[mip_off:mip_off + w * h]
        img = Image.new('RGBA', (w, h))
        img.putdata([lut[i] if i < pal_count else (0, 0, 0, 255) for i in idx])
        return img.convert('RGB'), 'indexed'
    if fmt == 7:
        mip_off, _ = struct.unpack_from('<II', blob, 16)
        return Image.frombytes('L', (w, h), blob[mip_off:mip_off + w * h]), 'blend_mask'
    return None


def classify(name: str) -> str:
    n = name.lower()
    for key in ('blend', 'shoreline', 'cliff', 'river', 'road', 'forestfloor', 'citytile',
                'hades', 'snow', 'ice', 'tundra', 'sand', 'savannah', 'marsh', 'grass',
                'dirt', 'coral', 'water', 'mountain', 'rock', 'jungle', 'plain', 'olympus'):
        if key in n:
            return key
    return 'misc'


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('--src', default='/sdcard/aom/textures')
    ap.add_argument('--out', default=str(ROOT / 'assets/textures/terrain/aom'))
    args = ap.parse_args()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    catalog = {}
    skipped = []
    for bar in ('textures.bar', 'textures2.bar'):  # textures2 (Titans) sobrescreve
        data = (Path(args.src) / bar).read_bytes()
        for name, off, size in bar_entries(data):
            low = name.lower().replace('\\', '/')
            if not (low.startswith('terrain/') and low.endswith('.ddt')):
                continue
            stem = Path(low).stem
            res = decode_ddt(data[off:off + size])
            if res is None:
                skipped.append(f'{bar}:{low}')
                continue
            img, kind = res
            img.save(out / f'{stem}.png')
            catalog[stem] = {'source': f'{bar}:{low}', 'kind': kind,
                             'group': classify(stem), 'size': list(img.size)}
    (out / 'catalog.json').write_text(json.dumps(
        {'textures': dict(sorted(catalog.items())), 'skipped': skipped}, indent=1))
    print(f'{len(catalog)} texturas extraidas em {out}; {len(skipped)} ignoradas')


if __name__ == '__main__':
    main()

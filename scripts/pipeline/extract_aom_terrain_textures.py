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


def _decode_rgb565(c: int) -> tuple[int, int, int]:
    r = ((c >> 11) & 0x1F) * 255 // 31
    g = ((c >> 5) & 0x3F) * 255 // 63
    b = (c & 0x1F) * 255 // 31
    return r, g, b


def _decode_dxt_blocks(data: bytes, w: int, h: int, fmt: int) -> Image.Image:
    out = bytearray(w * h * 4)
    bw = max(1, (w + 3) // 4)
    bh = max(1, (h + 3) // 4)
    bsize = 8 if fmt == 4 else 16
    pos = 0
    for by in range(bh):
        for bx in range(bw):
            if pos + bsize > len(data):
                break
            blk = data[pos:pos + bsize]
            pos += bsize
            c_off = 0 if fmt == 4 else 8
            c0, c1, c_idx = struct.unpack_from('<HHI', blk, c_off)
            r0, g0, b0 = _decode_rgb565(c0)
            r1, g1, b1 = _decode_rgb565(c1)
            if fmt == 4 and c0 <= c1:
                cols = [(r0, g0, b0, 255), (r1, g1, b1, 255), ((r0 + r1) // 2, (g0 + g1) // 2, (b0 + b1) // 2, 255), (0, 0, 0, 0)]
            else:
                cols = [
                    (r0, g0, b0, 255),
                    (r1, g1, b1, 255),
                    ((2 * r0 + r1) // 3, (2 * g0 + g1) // 3, (2 * b0 + b1) // 3, 255),
                    ((r0 + 2 * r1) // 3, (g0 + 2 * g1) // 3, (b0 + 2 * b1) // 3, 255),
                ]
            alphas = [255] * 16
            if fmt == 5:  # BC2 / DXT3
                a_bits = struct.unpack_from('<Q', blk, 0)[0]
                alphas = [((a_bits >> (i * 4)) & 0xF) * 17 for i in range(16)]
            elif fmt == 6:  # BC3 / DXT5
                a0, a1 = blk[0], blk[1]
                a_lut = [a0, a1] + (
                    [((6 - k) * a0 + (k + 1) * a1) // 7 for k in range(6)]
                    if a0 > a1 else
                    [((4 - k) * a0 + (k + 1) * a1) // 5 for k in range(4)] + [0, 255]
                )
                a_bits = int.from_bytes(blk[2:8], 'little')
                alphas = [a_lut[(a_bits >> (i * 3)) & 0x7] for i in range(16)]
            for i in range(16):
                px = bx * 4 + (i % 4)
                py = by * 4 + (i // 4)
                if px < w and py < h:
                    r, g, b, a = cols[(c_idx >> (i * 2)) & 0x3]
                    if fmt in (5, 6):
                        a = alphas[i]
                    di = (py * w + px) * 4
                    out[di:di + 4] = bytes((r, g, b, a))
    return Image.frombytes('RGBA', (w, h), bytes(out))


def decode_ddt(blob: bytes):
    if blob[:4] != b'RTS3':
        return None
    fmt, mips = blob[6], blob[7]
    w, h = struct.unpack_from('<II', blob, 8)
    if fmt == 3:
        # RTS3 fmt 3 stores the palette count at 16 and the palette itself
        # immediately after the 48 byte header. The old decoder treated the
        # offset field at 20 as an absolute offset (zero), which decoded the
        # header bytes as colors and produced broken UI textures.
        pal_count = struct.unpack_from('<I', blob, 16)[0]
        pal_off = 48
        mip_off, mip_len = struct.unpack_from('<II', blob, 40)
        # BT8 possui offsets separados para RGB8, RGB565, R5G5B5, A1R5G5B5
        # e A4R4G4B4. Escolha a paleta que existe no arquivo.
        mip_off, mip_len = struct.unpack_from('<II', blob, 40)
        offsets = struct.unpack_from('<IIIII', blob, 20)
        if offsets[3]:  # A1R5G5B5
            pal_off = offsets[3]
            lut = []
            for i in range(pal_count):
                c = struct.unpack_from('<H', blob, pal_off + i * 2)[0]
                a = 255 if (c & 0x8000) else 0
                r = ((c >> 10) & 0x1F) * 255 // 31
                g = ((c >> 5) & 0x1F) * 255 // 31
                b = (c & 0x1F) * 255 // 31
                lut.append((r, g, b, a))
        elif offsets[1]:  # RGB565
            pal_off = offsets[1]
            lut = []
            for i in range(pal_count):
                c = struct.unpack_from('<H', blob, pal_off + i * 2)[0]
                lut.append((((c >> 11) & 0x1F) * 255 // 31,
                            ((c >> 5) & 0x3F) * 255 // 63,
                            (c & 0x1F) * 255 // 31, 255))
        elif offsets[0]:  # RGB8
            pal_off = offsets[0]
            lut = [(blob[pal_off + i * 3], blob[pal_off + i * 3 + 1], blob[pal_off + i * 3 + 2], 255) for i in range(pal_count)]
        else:
            return None
        idx = blob[mip_off:mip_off + w * h]
        img = Image.new('RGBA', (w, h))
        img.putdata([lut[i] if i < pal_count else (0, 0, 0, 0) for i in idx])
        img = img.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        return img.convert('RGB'), 'indexed'
    if fmt == 7:
        mip_off, _ = struct.unpack_from('<II', blob, 16)
        return Image.frombytes('L', (w, h), blob[mip_off:mip_off + w * h]), 'blend_mask'
    if fmt in (4, 5, 6):
        mip_off, mip_len = struct.unpack_from('<II', blob, 16)
        raw = blob[mip_off:mip_off + mip_len]
        return _decode_dxt_blocks(raw, w, h, fmt), f'bc{fmt - 3}'
    if fmt in (1, 2):
        mip_off, mip_len = struct.unpack_from('<II', blob, 16)
        raw = blob[mip_off:mip_off + mip_len]
        if len(raw) >= 2 and raw[0] == 0x78:
            raw = zlib.decompress(raw)
        mode = 'RGBA' if len(raw) >= w * h * 4 else 'RGB'
        return Image.frombytes(mode, (w, h), raw[:w * h * (4 if mode == 'RGBA' else 3)]), f'deflated_{mode.lower()}'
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

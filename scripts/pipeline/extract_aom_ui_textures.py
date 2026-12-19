#!/usr/bin/env python3
"""Extrai as texturas de UI do AoM original (textures.bar / textures2.bar) para PNG.

Fonte (somente leitura): /sdcard/aom/textures/*.bar
Saida: assets/textures/ui/aom_original/<nome_com_underscore>.png + ui_catalog.json

Formato RTS3 fmt=3 alpha=4 (UI com transparencia), descoberto por inspecao:
  paleta de N cores 0RGB444 (u16) no offset 48; depois grupos de 4 pixels:
  [2 bytes alpha A4 (nibble alto = pixel par)] + [4 bytes de indice]; linhas de baixo para cima.
Demais formatos reaproveitam decode_ddt() do extrator de terreno.

Uso: python3 scripts/pipeline/extract_aom_ui_textures.py [--filter pregame]
"""
import argparse
import json
import struct
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from extract_aom_terrain_textures import decode_ddt  # noqa: E402


def bar_entries(data: bytes):
    count, _dir_size, dir_off = struct.unpack_from('<III', data, 12)
    p = dir_off + count * 4
    for _ in range(count):
        off, size = struct.unpack_from('<II', data, p)
        q = p + 20
        end = data.index(b'\0', q)
        yield data[q:end].decode('latin1'), off, size
        p = end + 1


def decode_ui_alpha4(blob: bytes):
    if blob[:4] != b'RTS3':
        return None
    _usage, alpha, fmt, _mips = blob[4], blob[5], blob[6], blob[7]
    w, h = struct.unpack_from('<II', blob, 8)
    if fmt != 3 or alpha != 4:
        return None
    pal_count = struct.unpack_from('<I', blob, 16)[0]
    if pal_count == 0 or pal_count > 256:
        return None
    lut = []
    for i in range(pal_count):
        c = struct.unpack_from('<H', blob, 48 + i * 2)[0]
        lut.append((((c >> 8) & 0xF) * 17, ((c >> 4) & 0xF) * 17, (c & 0xF) * 17))
    off = 48 + pal_count * 2
    need = (w * h // 4) * 6
    if off + need > len(blob):
        return None
    out = bytearray(w * h * 4)
    for gi in range(w * h // 4):
        a0, a1 = blob[off], blob[off + 1]
        for pi in range(4):
            ab = a0 if pi < 2 else a1
            a4 = (ab >> 4) & 0xF if (pi & 1) == 0 else ab & 0xF
            idx = blob[off + 2 + pi]
            r, g, b = lut[idx] if idx < pal_count else (0, 0, 0)
            o = (gi * 4 + pi) * 4
            out[o] = r
            out[o + 1] = g
            out[o + 2] = b
            out[o + 3] = a4 * 17
        off += 6
    img = Image.frombytes('RGBA', (w, h), bytes(out))
    return img.transpose(Image.Transpose.FLIP_TOP_BOTTOM)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('--src', default='/sdcard/aom/textures')
    ap.add_argument('--out', default=str(ROOT / 'assets/textures/ui/aom_original'))
    ap.add_argument('--filter', default='', help='substring opcional no nome')
    args = ap.parse_args()
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    catalog = {}
    skipped = []
    for bar in ('textures.bar', 'textures2.bar'):  # textures2 (Titans) sobrescreve
        data = (Path(args.src) / bar).read_bytes()
        for name, off, size in bar_entries(data):
            low = name.lower().replace('\\', '/')
            if not (low.startswith('ui/') and low.endswith('.ddt')):
                continue
            if args.filter and args.filter not in low:
                continue
            stem = Path(low).stem.replace(' ', '_')
            blob = data[off:off + size]
            img = decode_ui_alpha4(blob)
            kind = 'ui_alpha4'
            if img is None:
                res = decode_ddt(blob)
                if res is None:
                    skipped.append(f'{bar}:{low}')
                    continue
                img, kind = res
            img.save(out / f'{stem}.png')
            catalog[stem] = {'source': f'{bar}:{low}', 'kind': kind, 'size': list(img.size)}
    (out / 'ui_catalog.json').write_text(json.dumps(
        {'textures': dict(sorted(catalog.items())), 'skipped': skipped}, indent=1))
    print(f'{len(catalog)} texturas de UI extraidas em {out}; {len(skipped)} ignoradas')


if __name__ == '__main__':
    main()

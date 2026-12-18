#!/usr/bin/env python3
"""
Extrai arquivos .bar da pasta data/ do Age of Mythology.

Formato detectado (variante do Ensemble BAR):
- Índice localizado no FINAL do arquivo (não no início)
- Cada entrada do índice:
    [nome_do_arquivo]\0
    [offset: uint32 LE]          -> posição do dado dentro do .bar
    [tamanho_comprimido: uint32 LE]
    [tamanho_descomprimido: uint32 LE]
    [flags/metadados: 6 bytes]
- No offset apontado:
    [mini-header: 8 bytes] -> "l33t" + 4 bytes desconhecidos
    [dados: zlib comprimido, começa com 0x78 0x9C]

Uso:
    python extrair_bar_v2.py arquivo.bar pasta_saida/
"""

import argparse
import os
import struct
import sys
import zlib
from pathlib import Path


def find_entries_in_tail(data: bytes, scan_size: int = 2_000_000):
    """
    Escaneia o final do arquivo procurando por nomes de arquivos null-terminated
    seguidos de metadados (offset, tamanho comprimido, tamanho descomprimido).
    Retorna lista de dicionários com name, offset, comp_size, decomp_size.
    """
    entries = []
    tail_start = max(0, len(data) - scan_size)
    tail = data[tail_start:]

    i = 0
    while i < len(tail):
        # Procura por byte nulo (fim de uma string)
        if tail[i] == 0:
            # Retrocede para encontrar o início da string
            j = i - 1
            while j >= 0 and tail[j] != 0:
                j -= 1
            name_bytes = tail[j + 1:i]
            try:
                name = name_bytes.decode('ascii')
            except UnicodeDecodeError:
                i += 1
                continue

            # Valida se parece com nome de arquivo (tem extensão ou é curto alfanumérico)
            if len(name) < 3 or len(name) > 60:
                i += 1
                continue

            # Lê os metadados depois do null terminator
            meta_start = i + 1
            if meta_start + 16 > len(tail):
                i += 1
                continue

            offset = struct.unpack_from('<I', tail, meta_start)[0]
            comp_size = struct.unpack_from('<I', tail, meta_start + 4)[0]
            decomp_size = struct.unpack_from('<I', tail, meta_start + 8)[0]
            flags = tail[meta_start + 12:meta_start + 16]

            # Valida se offset está dentro do arquivo
            if offset < 0 or offset >= len(data):
                i += 1
                continue

            # Valida se o offset aponta para algo que começa com "l33t" (mini-header)
            if offset + 8 <= len(data):
                magic = data[offset:offset + 4]
                if magic != b'l33t':
                    # Talvez não seja uma entrada válida, pula
                    i += 1
                    continue

            entries.append({
                'name': name,
                'offset': offset,
                'comp_size': comp_size,
                'decomp_size': decomp_size,
                'flags': flags.hex(),
            })

            # Avança depois dos metadados
            i = meta_start + 16
        else:
            i += 1

    return entries


def extract_bar(bar_path: str, output_dir: str, verbose: bool = False) -> int:
    bar_path = Path(bar_path)
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    with open(bar_path, 'rb') as f:
        data = f.read()

    entries = find_entries_in_tail(data)

    if verbose:
        print(f"Encontradas {len(entries)} entradas no índice")

    extracted = 0
    for entry in entries:
        offset = entry['offset']
        comp_size = entry['comp_size']
        decomp_size = entry['decomp_size']

        # Lê o mini-header (8 bytes) no offset
        if offset + 8 > len(data):
            if verbose:
                print(f"  ERRO: {entry['name']} offset fora do arquivo")
            continue

        magic = data[offset:offset + 4]
        if magic != b'l33t':
            if verbose:
                print(f"  ERRO: {entry['name']} magic invalido: {magic}")
            continue

        # Dados comprimidos começam após o mini-header (8 bytes)
        zlib_start = offset + 8
        if zlib_start + comp_size > len(data):
            if verbose:
                print(f"  ERRO: {entry['name']} dados excedem arquivo")
            continue

        compressed = data[zlib_start:zlib_start + comp_size]

        # Verifica se e zlib (78 9C)
        if compressed[:2] == b'\x78\x9c':
            try:
                decompressed = zlib.decompress(compressed)
            except Exception as e:
                if verbose:
                    print(f"  ERRO ao descomprimir {entry['name']}: {e}")
                continue
        else:
            # Nao e zlib, copia como esta
            decompressed = compressed

        # Valida tamanho descomprimido se informado
        if entry['decomp_size'] > 0 and len(decompressed) != entry['decomp_size']:
            if verbose:
                print(f"  AVISO: {entry['name']} tamanho {len(decompressed)} != {entry['decomp_size']}")

        # Salva
        out_path = output_dir / entry['name']
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_bytes(decompressed)
        extracted += 1

        if verbose:
            print(f"  {entry['name']} ({len(decompressed)} bytes)")

    print(f"Extraídos {extracted} arquivos para {output_dir}")
    return extracted


def main():
    ap = argparse.ArgumentParser(description='Extrai arquivos .bar da pasta data/ do Age of Mythology')
    ap.add_argument('arquivo', help='Arquivo .bar (ex: data.bar)')
    ap.add_argument('saida', help='Pasta de saída')
    ap.add_argument('-v', '--verbose', action='store_true', help='Lista arquivos extraídos')
    args = ap.parse_args()

    count = extract_bar(args.arquivo, args.saida, args.verbose)
    sys.exit(0 if count > 0 else 1)


if __name__ == '__main__':
    main()

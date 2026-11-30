#!/usr/bin/env python3
"""
Extrai arquivos .bar (archive Ensemble Studios) para pasta.
Formato: Header 'BAR\0' + version + file count + entries (name, offset, size, compressed).
Compressão: zlib (opcional por arquivo).
Uso: python extrair_bar.py arquivo.bar pasta_saida/
"""

import argparse
import os
import struct
import sys
import zlib
from pathlib import Path

def extrair_bar(bar_path: str, output_dir: str, verbose: bool = False) -> int:
    """Extrai .bar para diretório. Retorna número de arquivos extraídos."""
    bar_path = Path(bar_path)
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    with open(bar_path, 'rb') as f:
        data = f.read()

    # Header: 'BAR\0' (4 bytes) + version (uint32) + file_count (uint32)
    if len(data) < 12 or data[:4] != b'BAR\0':
        print(f"Erro: {bar_path} não é um .bar válido (header 'BAR\\0' não encontrado)", file=sys.stderr)
        return 0

    version, file_count = struct.unpack('<II', data[4:12])
    if verbose:
        print(f"BAR version: {version}, files: {file_count}")

    # Entries: cada uma = name (null-terminated) + offset (uint32) + size (uint32) + compressed (uint8)
    pos = 12
    extracted = 0

    for i in range(file_count):
        # Lê nome (null-terminated)
        name_start = pos
        while pos < len(data) and data[pos] != 0:
            pos += 1
        if pos >= len(data):
            print(f"Erro: nome truncado no entry {i}", file=sys.stderr)
            break
        name = data[name_start:pos].decode('ascii', errors='replace')
        pos += 1  # skip null

        # Offset, size, compressed flag
        if pos + 9 > len(data):
            print(f"Erro: entry {i} ({name}) incompleto", file=sys.stderr)
            break

        offset, size, compressed = struct.unpack('<IIB', data[pos:pos+9])
        pos += 9

        # Extrai dados
        file_data = data[offset:offset+size]
        if len(file_data) != size:
            print(f"Aviso: {name} tamanho inesperado ({len(file_data)} vs {size})", file=sys.stderr)

        # Descomprime se necessário
        if compressed == 1:
            try:
                file_data = zlib.decompress(file_data)
            except Exception as e:
                print(f"Erro ao descomprimir {name}: {e}", file=sys.stderr)
                continue

        # Salva
        out_path = output_dir / name
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_bytes(file_data)
        extracted += 1

        if verbose:
            print(f"  {name} ({size} bytes{' comprimido' if compressed else ''})")

    print(f"Extraídos {extracted} arquivos para {output_dir}")
    return extracted


def main():
    ap = argparse.ArgumentParser(description='Extrai arquivos .bar do Age of Mythology')
    ap.add_argument('arquivo', help='Arquivo .bar (ex: models.bar)')
    ap.add_argument('saida', help='Pasta de saída')
    ap.add_argument('-v', '--verbose', action='store_true', help='Lista arquivos extraídos')
    args = ap.parse_args()

    count = extrair_bar(args.arquivo, args.saida, args.verbose)
    sys.exit(0 if count > 0 else 1)


if __name__ == '__main__':
    main()

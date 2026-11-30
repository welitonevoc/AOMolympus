#!/usr/bin/env python3
"""Universal extrator de .bar - versão inicial"""
import sys
import os
import re
import struct
import zlib
from pathlib import Path
print("Módulo carregado - estrutura básica")

# ============================================================
# Tipos de formato conhecidos
# ============================================================

KNOWN_HEADERS = {
    b"L33T": "l33t",
    b"TXT ": "texto",
    b"RTS3": "rts3",
    b"RIF ": "riff",
    b"BAR\0": "bar0",
}

L33T_MAGIC = b"L33T"
TEXT_MAGIC = b"//=="
BAR0_MAGIC = b"BAR\0"


# ============================================================
# Detecção de formato
# ============================================================

def identificar_formato(data: bytes) -> str:
    """Tipo do arquivo pelo cabeçalho."""
    if len(data) >= 4 and data[:4] in KNOWN_HEADERS:
        return KNOWN_HEADERS[data[:4]]
    return "desconhecido"


# ============================================================
# Busca de entradas no início (formato bar0 clássico)
# ============================================================

def find_entries_inicio(data: bytes):
    """Busca entradas no início do arquivo (formato bar0 clássico)."""
    entries = []
    if len(data) < 12 or data[:4] != BAR0_MAGIC:
        return entries

    version, file_count = struct.unpack_from('<II', data, 4)

    pos = 12
    for i in range(file_count):
        name_start = pos
        while pos < len(data) and data[pos] != 0:
            pos += 1
        if pos >= len(data):
            break
        name = data[name_start:pos].decode('ascii', errors='replace')
        pos += 1

        if pos + 9 > len(data):
            break
        offset, size, compressed = struct.unpack_from('<IIB', data, pos)
        pos += 9

        if offset >= len(data):
            continue

        entries.append({
            'name': name,
            'offset': offset,
            'size': size,
            'compressed': compressed,
            'kind': 'bar0',
        })

    return entries


# ============================================================
# Busca de entradas no final (formatos l33t/texto/retold)
# ============================================================

def find_entries_fim(data: bytes, scan_size: int = 2_000_000):
    """Busca entradas no final do arquivo (formatos l33t/texto/retold)."""
    entries = []
    tail_start = max(0, len(data) - scan_size)
    tail = data[tail_start:]

    i = 0
    while i < len(tail):
        if tail[i] == 0:
            j = i - 1
            while j >= 0 and tail[j] != 0:
                j -= 1
            name_bytes = tail[j + 1:i]
            try:
                name = name_bytes.decode('ascii')
            except UnicodeDecodeError:
                i += 1
                continue

            if len(name) < 3 or len(name) > 60:
                i += 1
                continue

            meta_start = i + 1
            if meta_start + 16 > len(tail):
                i += 1
                continue

            offset = struct.unpack_from('<I', tail, meta_start)[0]
            comp_size = struct.unpack_from('<I', tail, meta_start + 4)[0]
            decomp_size = struct.unpack_from('<I', tail, meta_start + 8)[0]
            flags = tail[meta_start + 12:meta_start + 16]

            if offset < 0 or offset >= len(data):
                i = meta_start + 16
                continue

            if offset + 8 > len(data):
                i = meta_start + 16
                continue

            magic = data[offset:offset + 4]

            kind = None
            if magic == L33T_MAGIC:
                kind = "l33t"
            elif magic == TEXT_MAGIC and name.lower().endswith(".txt"):
                kind = "texto"
            else:
                kind = "desconhecido"

            entries.append({
                'name': name,
                'offset': offset,
                'comp_size': comp_size,
                'decomp_size': decomp_size,
                'flags': flags.hex() if isinstance(flags, bytes) else flags,
                'kind': kind,
            })

            i = meta_start + 16
        else:
            i += 1

    return entries
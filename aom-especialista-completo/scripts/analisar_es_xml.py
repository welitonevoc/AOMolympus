#!/usr/bin/env python3
"""
================================================================================
ANALISADOR ES XML — Age of Mythology
================================================================================
Analisa a estrutura binária dos arquivos ES XML extraídos de .bar.
Tenta identificar nomes de propriedades, tipos de dados e valores.

Baseado em pesquisas de:
- aom.heavengames.com/scendesign/modding/depthprotox/
- aom.heavengames.com/scendesign/modding/gps/
- gist.github.com/eelcodevlieger/744aa3877e3c5cc3a41e168ecce71f7a
- github.com/Weesals/AoM-BAR-Explorer-HTML
- github.com/mythicfreak/aom-tools-winbar

Uso:
    python analisar_es_xml.py arquivo.xml
    python analisar_es_xml.py pasta_com_arquivos/
================================================================================
"""

import argparse
import re
import struct
import sys
from pathlib import Path
from typing import List, Tuple, Optional


def extrair_strings_utf16le(data: bytes, min_chars: int = 3) -> List[Tuple[int, str, int]]:
    """
    Extrai todas as strings UTF-16LE do binário.
    Retorna lista de (posicao, string, tamanho_bytes).
    """
    strings = []
    pos = 0
    while pos < len(data) - 1:
        # Verificar se é início de string UTF-16LE (caractere ASCII seguido de 0x00)
        if 0x20 <= data[pos] <= 0x7E and data[pos + 1] == 0x00:
            start = pos
            chars = []
            while pos + 1 < len(data):
                c1 = data[pos]
                c2 = data[pos + 1]
                if c1 == 0 and c2 == 0:
                    break
                char_code = c1 | (c2 << 8)
                if 32 <= char_code <= 126 or char_code in (9, 10, 13):
                    chars.append(chr(char_code))
                else:
                    chars.append(f"[U+{char_code:04X}]")
                pos += 2
            if len(chars) >= min_chars:
                string = "".join(chars)
                strings.append((start, string, pos - start))
        else:
            pos += 1
    return strings


def extrair_numeros_32bits(data: bytes) -> List[Tuple[int, int]]:
    """
    Extrai todos os valores uint32 LE do binário.
    Retorna lista de (posicao, valor).
    """
    numeros = []
    for pos in range(0, len(data) - 3, 1):
        valor = struct.unpack_from("<I", data, pos)[0]
        # Filtrar apenas valores que parecem razoáveis (não muito grandes)
        if 0 <= valor <= 100000:
            numeros.append((pos, valor))
    return numeros


def analisar_estrutura(data: bytes) -> None:
    """
    Analisa e imprime a estrutura do arquivo ES XML.
    """
    print("=" * 70)
    print("ANALISE DA ESTRUTURA ES XML")
    print("=" * 70)
    print(f"Tamanho do arquivo: {len(data)} bytes")
    print()

    # Extrair strings UTF-16LE
    strings = extrair_strings_utf16le(data)
    print(f"\n{'='*70}")
    print("STRINGS UTF-16LE ENCONTRADAS:")
    print(f"{'='*70}")
    for i, (pos, string, tam) in enumerate(strings):
        print(f"  [{i:3d}] Pos {pos:4d} ({tam:3d} bytes): \"{string}\"")

    # Extrair números uint32 entre as strings
    print(f"\n{'='*70}")
    print("NUMEROS UINT32 LE ENTRE STRINGS:")
    print(f"{'='*70}")
    numeros = extrair_numeros_32bits(data)
    for pos, valor in numeros:
        # Verificar se está próximo de uma string
        prox_string = None
        for s_pos, s_str, s_tam in strings:
            if abs(s_pos - pos) <= 10:
                prox_string = (s_pos, s_str)
                break
        contexto = f" perto de '{prox_string[1]}'" if prox_string else ""
        print(f"  Pos {pos:4d}: {valor:6d} (0x{valor:08X}){contexto}")

    # Tentar identificar padrão: nome -> tipo -> valor
    print(f"\n{'='*70}")
    print("TENTATIVA DE PADRÃO: nome -> tipo -> valor")
    print(f"{'='*70}")

    # Para cada string, verificar o que vem antes e depois
    for i, (s_pos, s_str, s_tam) in enumerate(strings):
        # O que vem antes da string?
        antes = ""
        if s_pos >= 4:
            antes_val = struct.unpack_from("<I", data, s_pos - 4)[0]
            antes = f"antes: {antes_val} (0x{antes_val:08X})"
        
        # O que vem depois da string?
        depois_pos = s_pos + s_tam
        depois = ""
        if depois_pos + 4 <= len(data):
            depois_val = struct.unpack_from("<I", data, depois_pos)[0]
            depois = f"depois: {depois_val} (0x{depois_val:08X})"
        
        print(f"  \"{s_str}\" [{antes}] [{depois}]")


def decodificar_propriedades(data: bytes) -> List[dict]:
    """
    Tenta decodificar as propriedades ES XML.
    Retorna lista de dicionarios com nome, tipo, valor.
    """
    propriedades = []
    strings = extrair_strings_utf16le(data)
    
    for i, (s_pos, s_str, s_tam) in enumerate(strings):
        # Verificar se parece com nome de propriedade (não valor)
        # Propriedades geralmente vêm antes de um numero de tipo
        depois_pos = s_pos + s_tam
        if depois_pos + 4 > len(data):
            continue
        
        tipo_val = struct.unpack_from("<I", data, depois_pos)[0]
        
        # Tentar ler o valor baseado no tipo
        valor_str = ""
        valor_tamanho = 0
        
        if tipo_val == 0x02:  # int32
            if depois_pos + 8 <= len(data):
                valor_val = struct.unpack_from("<i", data, depois_pos + 4)[0]
                valor_str = str(valor_val)
                valor_tamanho = 8
        elif tipo_val == 0x03:  # float32
            if depois_pos + 8 <= len(data):
                valor_val = struct.unpack_from("<f", data, depois_pos + 4)[0]
                valor_str = f"{valor_val}"
                valor_tamanho = 8
        elif tipo_val == 0x04:  # string UTF-16LE
            valor_str, _ = extrair_uma_string_utf16le(data, depois_pos + 4)
            valor_tamanho = len(valor_str.encode('utf-16le'))
        elif tipo_val == 0x05:  # bool/byte
            if depois_pos + 5 <= len(data):
                valor_val = data[depois_pos + 4]
                valor_str = str(bool(valor_val))
                valor_tamanho = 5
        elif tipo_val == 0x0B:  # ref/dbid
            if depois_pos + 8 <= len(data):
                valor_val = struct.unpack_from("<I", data, depois_pos + 4)[0]
                valor_str = str(valor_val)
                valor_tamanho = 8
        
        if valor_str:
            propriedades.append({
                "nome": s_str,
                "tipo_code": tipo_val,
                "valor": valor_str,
                "pos_nome": s_pos,
                "pos_tipo": depois_pos,
            })
    
    return propriedades


def extrair_uma_string_utf16le(data: bytes, offset: int) -> Tuple[str, int]:
    """Extrai uma string UTF-16LE terminada por 0000."""
    chars = []
    pos = offset
    while pos + 1 < len(data):
        c1 = data[pos]
        c2 = data[pos + 1]
        if c1 == 0 and c2 == 0:
            break
        char_code = c1 | (c2 << 8)
        if 32 <= char_code <= 126:
            chars.append(chr(char_code))
        else:
            chars.append(f"[U+{char_code:04X}]")
        pos += 2
    return ("".join(chars), pos - offset)


def main():
    ap = argparse.ArgumentParser(
        description="Analisador ES XML do Age of Mythology"
    )
    ap.add_argument("caminhos", nargs="+", help="Arquivo(s) ES XML ou pasta")
    ap.add_argument("--propriedades", "-p", action="store_true",
                    help="Tentar decodificar propriedades")
    args = ap.parse_args()

    caminhos = []
    for c in args.caminhos:
        p = Path(c)
        if p.is_dir():
            caminhos.extend(sorted(p.glob("*.xml")))
        elif p.is_file():
            caminhos.append(p)

    if not caminhos:
        print("Nenhum arquivo encontrado.", file=sys.stderr)
        sys.exit(1)

    for caminho in caminhos:
        print(f"\n{'='*70}")
        print(f"ANALISANDO: {caminho.name}")
        print(f"{'='*70}")
        
        data = caminho.read_bytes()
        analisar_estrutura(data)
        
        if args.propriedades:
            print(f"\n{'='*70}")
            print("PROPRIEDADES DECODIFICADAS:")
            print(f"{'='*70}")
            props = decodificar_propriedades(data)
            for p in props:
                print(f"  {p['nome']} ({p['tipo_code']}): {p['valor']}")


if __name__ == "__main__":
    main()

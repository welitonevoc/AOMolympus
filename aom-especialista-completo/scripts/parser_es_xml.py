#!/usr/bin/env python3
"""
================================================================================
PARSER ES XML — Age of Mythology (Prototipo/Techtree/God Power binário)
================================================================================
Decodifica arquivos ES XML extraídos de .bar (tipo l33t+zlib).
O formato ES XML é UTF-16LE com tags tokenizadas e códigos de tipo binário.

Estrutura típica de entrada:
  [nome_propriedade: UTF-16LE][tipo: uint32 LE][valor: depende do tipo]

Type Codes observados:
  0x02 = int32
  0x03 = float32
  0x04 = string (UTF-16LE length-prefixed)
  0x05 = bool/byte
  0x0B = ref (dbid reference)
  0x0E = array
  0x0F = array/struct start
  0x10 = struct

Uso:
    python parser_es_xml.py arquivo.xml [--output saida.json] [--markdown saida.md]
    python parser_es_xml.py pasta_com_arquivos/ --output pasta_saida/
================================================================================
"""

import argparse
import json
import re
import struct
import sys
from collections import OrderedDict
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


# ---------------------------------------------------------------------------
# Type codes ES XML (observados nos arquivos reais)
# ---------------------------------------------------------------------------

TYPE_CODES: Dict[int, str] = {
    0x02: "int32",
    0x03: "float32",
    0x04: "string",
    0x05: "bool/byte",
    0x06: "short",
    0x07: "ushort",
    0x08: "int32_variant",
    0x09: "uint32",
    0x0A: "int64",
    0x0B: "ref/dbid",
    0x0C: "float_variant",
    0x0D: "int32_variant2",
    0x0E: "string_variant",
    0x0F: "array_start",
    0x10: "struct_start",
    0x11: "string_variant2",
    0x12: "string_variant3",
    0x13: "string_variant4",
    0x14: "string_variant5",
    0x15: "string_variant6",
    0x16: "string_variant7",
    0x17: "string_variant8",
    0x18: "string_variant9",
    0x19: "string_variant10",
    0x1A: "int32_dbid",
}


def read_uint16_le(data: bytes, offset: int) -> int:
    return struct.unpack_from("<H", data, offset)[0]


def read_uint32_le(data: bytes, offset: int) -> int:
    return struct.unpack_from("<I", data, offset)[0]


def read_int32_le(data: bytes, offset: int) -> int:
    return struct.unpack_from("<i", data, offset)[0]


def read_float32_le(data: bytes, offset: int) -> float:
    return struct.unpack_from("<f", data, offset)[0]


def read_utf16le_string(data: bytes, offset: int, max_len: int = 1024) -> Tuple[Optional[str], int]:
    """
    Lê uma string UTF-16LE terminada por 0x0000 a partir do offset.
    Retorna (string, novo_offset_apos_string).
    """
    chars = []
    pos = offset
    while pos + 1 < len(data) and len(chars) < max_len:
        c1 = data[pos]
        c2 = data[pos + 1]
        if c1 == 0 and c2 == 0:
            return ("".join(chars), pos + 2)
        char_code = c1 | (c2 << 8)
        if 32 <= char_code <= 126 or char_code in (9, 10, 13):
            chars.append(chr(char_code))
        else:
            chars.append(f"[{char_code:04X}]")
        pos += 2
    return ("".join(chars), pos)


def decode_es_xml(data: bytes) -> List[Dict[str, Any]]:
    """
    Decodifica um arquivo ES XML binário em uma lista de propriedades.
    Cada propriedade tem: nome, tipo, valor.
    """
    props: List[Dict[str, Any]] = []
    pos = 0

    # Pular possíveis headers iniciais (X1, XR, etc.)
    # O ES XML começa geralmente com strings UTF-16LE
    while pos < len(data) - 4:
        # Tentar ler uma string UTF-16LE (nome da propriedade)
        # Uma string UTF-16LE começa com um caractere ASCII (0x20-0x7E) seguido de 0x00
        if data[pos] == 0 and data[pos + 1] == 0:
            pos += 2
            continue

        # Verificar se parece com início de string UTF-16LE
        if 0x20 <= data[pos] <= 0x7E and data[pos + 1] == 0x00:
            nome, pos_nome = read_utf16le_string(data, pos)
            if not nome:
                pos += 2
                continue

            # Após o nome, deve vir o tipo (uint32 LE)
            if pos_nome + 4 > len(data):
                break
            tipo_code = read_uint32_le(data, pos_nome)
            tipo_nome = TYPE_CODES.get(tipo_code, f"unknown_0x{tipo_code:02X}")
            pos_val = pos_nome + 4

            # Ler o valor baseado no tipo
            valor: Any = None
            tamanho_valor = 0

            try:
                if tipo_code == 0x02:  # int32
                    valor = read_int32_le(data, pos_val)
                    tamanho_valor = 4
                elif tipo_code == 0x03:  # float32
                    valor = read_float32_le(data, pos_val)
                    tamanho_valor = 4
                elif tipo_code == 0x04:  # string UTF-16LE
                    valor, tamanho_str = read_utf16le_string(data, pos_val)
                    tamanho_valor = tamanho_str - pos_val
                elif tipo_code == 0x05:  # bool/byte
                    valor = data[pos_val]
                    tamanho_valor = 1
                elif tipo_code == 0x0B:  # ref/dbid
                    valor = read_uint32_le(data, pos_val)
                    tamanho_valor = 4
                elif tipo_code == 0x0E or tipo_code == 0x0F:  # array/struct
                    valor = f"<{tipo_nome} começa em {pos_val}>"
                    tamanho_valor = 0  # não sabemos onde termina sem parse recursivo
                elif tipo_code in (0x06, 0x07):  # short/ushort
                    valor = read_uint16_le(data, pos_val)
                    tamanho_valor = 2
                elif tipo_code == 0x0A:  # int64
                    valor = struct.unpack_from("<q", data, pos_val)[0]
                    tamanho_valor = 8
                elif tipo_code == 0x09:  # uint32
                    valor = read_uint32_le(data, pos_val)
                    tamanho_valor = 4
                elif tipo_code == 0x0C:  # float variant
                    valor = read_float32_le(data, pos_val)
                    tamanho_valor = 4
                elif tipo_code == 0x0D:  # int32 variant2
                    valor = read_int32_le(data, pos_val)
                    tamanho_valor = 4
                elif tipo_code in (0x11, 0x12, 0x13, 0x14, 0x15, 0x16, 0x17, 0x18, 0x19):  # string variants
                    valor, tamanho_str = read_utf16le_string(data, pos_val)
                    tamanho_valor = tamanho_str - pos_val
                elif tipo_code == 0x1A:  # int32 dbid
                    valor = read_int32_le(data, pos_val)
                    tamanho_valor = 4
                else:
                    valor = f"<tipo 0x{tipo_code:02X} não interpretado>"
                    tamanho_valor = 0
            except Exception as e:
                valor = f"<erro ao ler: {e}>"
                tamanho_valor = 0

            props.append({
                "nome": nome,
                "tipo": tipo_nome,
                "tipo_code": tipo_code,
                "valor": valor,
                "offset_nome": pos,
                "offset_tipo": pos_nome,
                "offset_valor": pos_val,
                "tamanho_valor": tamanho_valor,
            })

            # Avançar para a próxima propriedade
            if tamanho_valor > 0:
                pos = pos_val + tamanho_valor
            else:
                # Se não soubemos o tamanho, avançar 2 bytes para tentar encontrar próxima string
                pos = pos_val + 2
        else:
            pos += 1

    return props


def formatar_valor(valor: Any) -> str:
    """Formata um valor para exibição legível."""
    if isinstance(valor, float):
        return f"{valor}"
    elif isinstance(valor, int):
        return f"{valor} (0x{valor:08X})"
    elif isinstance(valor, str):
        return f'"{valor}"'
    else:
        return str(valor)


def decodificar_arquivo(caminho: Path) -> Dict[str, Any]:
    """Decodifica um único arquivo ES XML."""
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": caminho.name, "erro": str(e)}

    props = decode_es_xml(data)

    return {
        "arquivo": caminho.name,
        "tamanho_bytes": len(data),
        "total_propriedades": len(props),
        "propriedades": props,
    }


def main():
    ap = argparse.ArgumentParser(
        description="Parser ES XML do Age of Mythology — decodifica arquivos .bar extraídos"
    )
    ap.add_argument("caminhos", nargs="+", help="Arquivo(s) ES XML ou pasta")
    ap.add_argument("--output", "-o", help="Arquivo de saída JSON")
    ap.add_argument("--markdown", "-m", help="Arquivo de saída Markdown")
    args = ap.parse_args()

    caminhos = []
    for c in args.caminhos:
        p = Path(c)
        if p.is_dir():
            caminhos.extend(sorted(p.glob("*.xml")))
        elif p.is_file():
            caminhos.append(p)

    if not caminhos:
        print("Nenhum arquivo ES XML encontrado.", file=sys.stderr)
        sys.exit(1)

    resultados: List[Dict[str, Any]] = []

    for caminho in caminhos:
        print(f"Decodificando: {caminho.name}")
        res = decodificar_arquivo(caminho)
        resultados.append(res)

    # Relatório consolidado
    total_props = sum(r["total_propriedades"] for r in resultados if "erro" not in r)
    relatorio = {
        "total_arquivos": len(resultados),
        "total_propriedades": total_props,
        "arquivos": resultados,
    }

    print(f"\n{'='*60}")
    print("RELATÓRIO DE DECODIFICAÇÃO ES XML")
    print(f"{'='*60}")
    print(f"Arquivos processados: {relatorio['total_arquivos']}")
    print(f"Total de propriedades decodificadas: {relatorio['total_propriedades']}")

    for r in resultados:
        if "erro" in r:
            print(f"\n  {r['arquivo']}: ERRO - {r['erro']}")
            continue
        print(f"\n  {r['arquivo']} ({r['tamanho_bytes']} bytes, {r['total_propriedades']} propriedades):")
        for p in r["propriedades"][:10]:
            print(f"    - {p['nome']} ({p['tipo']}): {formatar_valor(p['valor'])}")
        if r["total_propriedades"] > 10:
            print(f"    ... e mais {r['total_propriedades'] - 10} propriedades")

    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.output}")

    if args.markdown:
        linhas = [
            "# Relatório de Decodificação ES XML — Age of Mythology",
            f"",
            f"Arquivos processados: {relatorio['total_arquivos']}",
            f"Total de propriedades decodificadas: {relatorio['total_propriedades']}",
            f"",
        ]
        for r in resultados:
            if "erro" in r:
                linhas.append(f"## {r['arquivo']}")
                linhas.append(f"ERRO: {r['erro']}")
                linhas.append(f"")
                continue
            linhas.append(f"## {r['arquivo']}")
            linhas.append(f"- Tamanho: {r['tamanho_bytes']} bytes")
            linhas.append(f"- Propriedades: {r['total_propriedades']}")
            linhas.append(f"")
            linhas.append(f"| Propriedade | Tipo | Valor |")
            linhas.append(f"|-------------|------|-------|")
            for p in r["propriedades"]:
                linhas.append(f"| {p['nome']} | {p['tipo']} | {formatar_valor(p['valor'])} |")
            linhas.append(f"")

        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

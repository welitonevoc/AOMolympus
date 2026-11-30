#!/usr/bin/env python3
"""
================================================================================
PARSER ES XML — Age of Mythology (Versão Corrigida)
================================================================================
Decodifica arquivos ES XML extraídos de .bar (tipo l33t+zlib).

ESTRUTURA DESCOBERTA através de engenharia reversa dos arquivos reais:

Cada arquivo contém propriedades no formato:
  [nome_propriedade: UTF-16LE][00 00][tipo_codigo: uint32 LE][valor...]

Onde:
- Nome vem em UTF-16LE (cada caractere = 2 bytes, terminado por 00 00)
- Tipo código vem após o nome (4 bytes LE)
- Valor depende do tipo:
  * Tipo 0x02 = int32 (4 bytes)
  * Tipo 0x03 = float32 (4 bytes)  
  * Tipo 0x04 = string UTF-16LE
  * Tipo 0x05 = bool/byte (1 byte)
  * Tipo 0x0B = ref/dbid (4 bytes)
  * Tipo 0x0C = ?
  * Tipo 0x10 = struct/array marker

Type codes observados nos arquivos reais:
  0x04 = string (ex: "power" -> "placement")
  0x05 = bool/byte
  0x07 = float? (ex: "20.0" vem antes de 0x07)
  0x08 = int/float? (ex: "maxrange" vem antes de 0x08)
  0x09 = ?
  0x0A = ?
  0x0B = ref/dbid
  0x0C = ?
  0x10 = struct/array

Uso:
    python parser_es_xml_v2.py arquivo.xml [--output saida.json]
    python parser_es_xml_v2.py pasta/ [--output saida.json]
================================================================================
"""

import argparse
import json
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


def read_uint32_le(data: bytes, offset: int) -> int:
    return struct.unpack_from("<I", data, offset)[0]


def read_int32_le(data: bytes, offset: int) -> int:
    return struct.unpack_from("<i", data, offset)[0]


def read_float32_le(data: bytes, offset: int) -> float:
    return struct.unpack_from("<f", data, offset)[0]


def read_utf16le_string(data: bytes, offset: int, max_len: int = 1024) -> Tuple[Optional[str], int]:
    """Lê string UTF-16LE terminada por 00 00."""
    chars = []
    pos = offset
    while pos + 1 < len(data) and len(chars) < max_len:
        c1 = data[pos]
        c2 = data[pos + 1]
        if c1 == 0 and c2 == 0:
            return ("".join(chars), pos + 2)
        char_code = c1 | (c2 << 8)
        if 32 <= char_code <= 126:
            chars.append(chr(char_code))
        else:
            chars.append(f"[U+{char_code:04X}]")
        pos += 2
    return ("".join(chars), pos)


def decodificar_propriedades_es_xml(data: bytes) -> List[Dict[str, Any]]:
    """
    Decodifica propriedades ES XML de um arquivo binário.
    
    Estrutura:
      [nome: UTF-16LE][00 00][tipo: uint32 LE][valor...]
    
    Retorna lista de propriedades com nome, tipo, valor.
    """
    props: List[Dict[str, Any]] = []
    pos = 0
    
    while pos < len(data) - 8:
        # Procurar início de string UTF-16LE (caractere ASCII + 0x00)
        if not (0x20 <= data[pos] <= 0x7E and data[pos + 1] == 0x00):
            pos += 1
            continue
        
        # Ler nome da propriedade
        nome, pos_nome = read_utf16le_string(data, pos)
        if not nome or len(nome) < 1:
            pos += 2
            continue
        
        # Depois do nome deve vir 00 00 (já consumido por read_utf16le_string)
        # Depois vem o tipo (uint32 LE)
        if pos_nome + 4 > len(data):
            break
        tipo_code = read_uint32_le(data, pos_nome)
        tipo_nome = _tipo_para_nome(tipo_code)
        pos_val = pos_nome + 4
        
        # Ler valor baseado no tipo
        valor: Any = None
        tamanho_valor = 0
        
        try:
            if tipo_code == 0x02:  # int32
                if pos_val + 4 <= len(data):
                    valor = read_int32_le(data, pos_val)
                    tamanho_valor = 4
            elif tipo_code == 0x03:  # float32
                if pos_val + 4 <= len(data):
                    valor = read_float32_le(data, pos_val)
                    tamanho_valor = 4
            elif tipo_code == 0x04:  # string UTF-16LE
                valor, tamanho_str = read_utf16le_string(data, pos_val)
                tamanho_valor = tamanho_str - pos_val
            elif tipo_code == 0x05:  # bool/byte
                if pos_val + 1 <= len(data):
                    valor = bool(data[pos_val])
                    tamanho_valor = 1
            elif tipo_code == 0x07:  # possível float
                if pos_val + 4 <= len(data):
                    # Tentar ler como float
                    val_f = read_float32_le(data, pos_val)
                    if -1000000 < val_f < 1000000:
                        valor = val_f
                        tamanho_valor = 4
                    else:
                        valor = read_int32_le(data, pos_val)
                        tamanho_valor = 4
            elif tipo_code == 0x08:  # int ou float
                if pos_val + 4 <= len(data):
                    val_f = read_float32_le(data, pos_val)
                    if -1000000 < val_f < 1000000:
                        valor = val_f
                        tamanho_valor = 4
                    else:
                        valor = read_int32_le(data, pos_val)
                        tamanho_valor = 4
            elif tipo_code == 0x09:  # desconhecido, pular 4 bytes
                if pos_val + 4 <= len(data):
                    valor = read_uint32_le(data, pos_val)
                    tamanho_valor = 4
            elif tipo_code == 0x0A:  # desconhecido, pular 4 bytes
                if pos_val + 4 <= len(data):
                    valor = read_uint32_le(data, pos_val)
                    tamanho_valor = 4
            elif tipo_code == 0x0B:  # ref/dbid
                if pos_val + 4 <= len(data):
                    valor = read_uint32_le(data, pos_val)
                    tamanho_valor = 4
            elif tipo_code == 0x0C:  # desconhecido
                if pos_val + 4 <= len(data):
                    valor = read_uint32_le(data, pos_val)
                    tamanho_valor = 4
            elif tipo_code == 0x10:  # struct/array marker
                valor = "<struct/array>"
                tamanho_valor = 0
            else:
                valor = f"<tipo 0x{tipo_code:02X}>"
                tamanho_valor = 0
        except Exception as e:
            valor = f"<erro: {e}>"
            tamanho_valor = 0
        
        props.append({
            "nome": nome,
            "tipo": tipo_nome,
            "tipo_code": tipo_code,
            "valor": valor,
            "pos_nome": pos,
            "pos_tipo": pos_nome,
            "pos_valor": pos_val,
            "tamanho_valor": tamanho_valor,
        })
        
        # Avançar para próxima propriedade
        if tamanho_valor > 0:
            pos = pos_val + tamanho_valor
        else:
            # Se não sabemos o tamanho, pular 2 bytes para tentar próximo
            pos = pos_val + 2
    
    return props


def _tipo_para_nome(codigo: int) -> str:
    nomes = {
        0x02: "int32",
        0x03: "float32",
        0x04: "string",
        0x05: "bool/byte",
        0x06: "short",
        0x07: "short",
        0x08: "int/float",
        0x09: "unknown_09",
        0x0A: "unknown_0A",
        0x0B: "ref/dbid",
        0x0C: "unknown_0C",
        0x0D: "int32_v2",
        0x0E: "string_v2",
        0x0F: "array_start",
        0x10: "struct_start",
        0x11: "string_v3",
        0x12: "string_v4",
        0x13: "string_v5",
        0x14: "string_v6",
        0x15: "string_v7",
        0x16: "string_v8",
        0x19: "string_v10",
        0x1A: "int32_dbid",
    }
    return nomes.get(codigo, f"unknown_0x{codigo:02X}")


def formatar_valor(valor: Any) -> str:
    if isinstance(valor, float):
        return f"{valor}"
    elif isinstance(valor, int):
        return f"{valor} (0x{valor:08X})"
    elif isinstance(valor, str):
        return f'"{valor}"'
    elif isinstance(valor, bool):
        return "true" if valor else "false"
    else:
        return str(valor)


def decodificar_arquivo(caminho: Path) -> Dict[str, Any]:
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": caminho.name, "erro": str(e)}
    
    props = decodificar_propriedades_es_xml(data)
    
    return {
        "arquivo": caminho.name,
        "tamanho_bytes": len(data),
        "total_propriedades": len(props),
        "propriedades": props,
    }


def main():
    ap = argparse.ArgumentParser(
        description="Parser ES XML do Age of Mythology (versão corrigida)"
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

    total_props = sum(r["total_propriedades"] for r in resultados if "erro" not in r)
    relatorio = {
        "total_arquivos": len(resultados),
        "total_propriedades": total_props,
        "arquivos": resultados,
    }

    print(f"\n{'='*70}")
    print("RELATÓRIO DE DECODIFICAÇÃO ES XML")
    print(f"{'='*70}")
    print(f"Arquivos processados: {relatorio['total_arquivos']}")
    print(f"Total de propriedades decodificadas: {relatorio['total_propriedades']}")

    for r in resultados:
        if "erro" in r:
            print(f"\n  {r['arquivo']}: ERRO - {r['erro']}")
            continue
        print(f"\n  {r['arquivo']} ({r['tamanho_bytes']} bytes, {r['total_propriedades']} propriedades):")
        for p in r["propriedades"]:
            print(f"    {p['nome']} ({p['tipo']}): {formatar_valor(p['valor'])}")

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

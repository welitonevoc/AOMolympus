#!/usr/bin/env python3
"""
================================================================================
EXTRATOR DE STRINGS ES XML — Age of Mythology
================================================================================
Extrai TODAS as strings UTF-16LE legíveis de arquivos ES XML extraídos de .bar.

Isso permite ver o conteúdo real de cada arquivo: nomes de propriedades,
valores de string, e outros dados textuais.

Uso:
    python extrair_strings_es_xml.py arquivo.xml [--output saida.json]
    python extrair_strings_es_xml.py pasta/ [--output saida.json]
================================================================================
"""

import argparse
import json
import re
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


def extrair_strings_utf16le(data: bytes, min_chars: int = 2) -> List[Dict[str, Any]]:
    """
    Extrai todas as strings UTF-16LE do binário.
    Retorna lista com posição, string e tamanho.
    """
    strings = []
    pos = 0
    while pos < len(data) - 1:
        # Início de string UTF-16LE: caractere imprimível seguido de 0x00
        if 0x20 <= data[pos] <= 0x7E and data[pos + 1] == 0x00:
            start = pos
            chars = []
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
            if len(chars) >= min_chars:
                string = "".join(chars)
                strings.append({
                    "posicao": start,
                    "string": string,
                    "tamanho_chars": len(chars),
                    "tamanho_bytes": pos - start,
                })
        else:
            pos += 1
    return strings


def extrair_numeros_entre_strings(data: bytes, strings: List[Dict]) -> List[Dict[str, Any]]:
    """
    Extrai números uint32 LE que aparecem entre as strings UTF-16LE.
    Esses números podem ser tipos de dados, tamanhos ou valores.
    """
    numeros = []
    for i in range(len(strings) - 1):
        s_atual = strings[i]
        s_proximo = strings[i + 1]
        
        # Espaço entre o final da string atual e o início da próxima
        pos_inicio = s_atual["posicao"] + s_atual["tamanho_bytes"]
        pos_fim = s_proximo["posicao"]
        
        if pos_fim > pos_inicio + 4:
            # Procurar números uint32 LE nesse espaço
            for pos in range(pos_inicio, pos_fim - 3, 4):
                valor = struct.unpack_from("<I", data, pos)[0]
                if 0 <= valor <= 100000:  # Filtrar valores razoáveis
                    numeros.append({
                        "posicao": pos,
                        "valor": valor,
                        "entre_strings": (s_atual["string"], s_proximo["string"]),
                    })
    
    return numeros


def analisar_arquivo(caminho: Path) -> Dict[str, Any]:
    """Analisa um arquivo ES XML e extrai todas as strings e números."""
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": caminho.name, "erro": str(e)}
    
    strings = extrair_strings_utf16le(data)
    numeros = extrair_numeros_entre_strings(data, strings)
    
    # Separar strings que parecem nomes de propriedade vs valores
    # Nomes de propriedade geralmente não contêm espaços e não são números
    nomes_propriedade = []
    valores_string = []
    valores_numericos = []
    
    for s in strings:
        s_str = s["string"]
        # Verificar se parece com um valor numérico (como "20.0", "5.0", etc.)
        try:
            float(s_str.replace("f", ""))
            valores_numericos.append(s)
        except ValueError:
            # Verificar se parece com nome de propriedade (não tem espaços, não é só números)
            if " " not in s_str and not s_str.isdigit():
                nomes_propriedade.append(s)
            else:
                valores_string.append(s)
    
    return {
        "arquivo": caminho.name,
        "tamanho_bytes": len(data),
        "total_strings": len(strings),
        "strings_todas": strings,
        "nomes_propriedade": nomes_propriedade,
        "valores_string": valores_string,
        "valores_numericos": valores_numericos,
        "numeros_entre_strings": numeros,
    }


def main():
    ap = argparse.ArgumentParser(
        description="Extrator de strings ES XML — Age of Mythology"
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
        print(f"Analisando: {caminho.name}")
        res = analisar_arquivo(caminho)
        resultados.append(res)

    print(f"\n{'='*70}")
    print("RELATÓRIO DE EXTRAÇÃO DE STRINGS ES XML")
    print(f"{'='*70}")
    print(f"Arquivos processados: {len(resultados)}")

    total_nomes = 0
    total_valores_string = 0
    total_valores_num = 0

    for r in resultados:
        if "erro" in r:
            print(f"\n  {r['arquivo']}: ERRO - {r['erro']}")
            continue
        print(f"\n  {r['arquivo']} ({r['tamanho_bytes']} bytes):")
        print(f"    Strings totais: {r['total_strings']}")
        print(f"    Nomes de propriedade: {len(r['nomes_propriedade'])}")
        print(f"    Valores string: {len(r['valores_string'])}")
        print(f"    Valores numéricos: {len(r['valores_numericos'])}")
        
        total_nomes += len(r['nomes_propriedade'])
        total_valores_string += len(r['valores_string'])
        total_valores_num += len(r['valores_numericos'])
        
        # Mostrar nomes de propriedade
        if r['nomes_propriedade']:
            print(f"    Nomes de propriedade:")
            for s in r['nomes_propriedade'][:15]:
                print(f"      - {s['string']}")
            if len(r['nomes_propriedade']) > 15:
                print(f"      ... e mais {len(r['nomes_propriedade']) - 15}")
        
        # Mostrar valores numéricos
        if r['valores_numericos']:
            print(f"    Valores numéricos:")
            for s in r['valores_numericos'][:10]:
                print(f"      - {s['string']}")
            if len(r['valores_numericos']) > 10:
                print(f"      ... e mais {len(r['valores_numericos']) - 10}")

    print(f"\n{'='*70}")
    print("RESUMO GERAL:")
    print(f"  Total nomes de propriedade: {total_nomes}")
    print(f"  Total valores string: {total_valores_string}")
    print(f"  Total valores numéricos: {total_valores_num}")

    # Relatório consolidado
    relatorio = {
        "total_arquivos": len(resultados),
        "total_nomes_propriedade": total_nomes,
        "total_valores_string": total_valores_string,
        "total_valores_numericos": total_valores_num,
        "arquivos": resultados,
    }

    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.output}")

    if args.markdown:
        linhas = [
            "# Relatório de Extração de Strings ES XML — Age of Mythology",
            f"",
            f"Arquivos processados: {len(resultados)}",
            f"Total nomes de propriedade: {total_nomes}",
            f"Total valores string: {total_valores_string}",
            f"Total valores numéricos: {total_valores_num}",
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
            linhas.append(f"- Strings totais: {r['total_strings']}")
            linhas.append(f"- Nomes de propriedade: {len(r['nomes_propriedade'])}")
            linhas.append(f"- Valores string: {len(r['valores_string'])}")
            linhas.append(f"- Valores numéricos: {len(r['valores_numericos'])}")
            linhas.append(f"")
            
            if r['nomes_propriedade']:
                linhas.append(f"### Nomes de Propriedade:")
                for s in r['nomes_propriedade']:
                    linhas.append(f"- {s['string']}")
                linhas.append(f"")
            
            if r['valores_numericos']:
                linhas.append(f"### Valores Numéricos:")
                for s in r['valores_numericos']:
                    linhas.append(f"- {s['string']}")
                linhas.append(f"")
            
            if r['valores_string']:
                linhas.append(f"### Valores String:")
                for s in r['valores_string'][:20]:
                    linhas.append(f"- {s['string']}")
                if len(r['valores_string']) > 20:
                    linhas.append(f"- ... e mais {len(r['valores_string']) - 20}")
                linhas.append(f"")
        
        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

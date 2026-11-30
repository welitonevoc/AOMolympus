#!/usr/bin/env python3
"""
================================================================================
ANALISADOR ES XML FINAL v2 — Age of Mythology
================================================================================
Extrai nomes de propriedade e valores de arquivos ES XML, limpando caracteres
de controle e tentando associar valores às propriedades.

Baseado em engenharia reversa dos arquivos reais em /sdcard/aom/.

Uso:
    python analisar_es_xml_final_v2.py pasta_com_arquivos/ [--output saida.json] [--markdown saida.md]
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
    """Extrai todas as strings UTF-16LE do binário."""
    strings = []
    pos = 0
    while pos < len(data) - 1:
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


def limpar_nome_propriedade(s: str) -> str:
    """Remove caracteres de controle no final do nome da propriedade."""
    # Remover [U+XXXX] no final
    s_limpo = re.sub(r'\[U\+\d+\]$', '', s)
    # Remover caracteres especiais no final
    s_limpo = s_limpo.strip('\t\n\r ')
    return s_limpo


def eh_nome_propriedade(s: str) -> bool:
    """Verifica se uma string parece um nome de propriedade ES XML."""
    s_limpo = limpar_nome_propriedade(s)
    if not s_limpo or len(s_limpo) < 2:
        return False
    try:
        float(s_limpo)
        return False
    except ValueError:
        pass
    if ' ' in s_limpo:
        return False
    if re.match(r'^[\d\[\]U\+]+$', s_limpo):
        return False
    return True


def eh_valor_numerico(s: str) -> bool:
    """Verifica se uma string parece um valor numérico."""
    s_limpo = re.sub(r'\[U\+\d+\]$', '', s)
    s_limpo = s_limpo.strip().replace('f', '')
    try:
        float(s_limpo)
        return True
    except ValueError:
        return False


def decodificar_arquivo(caminho: Path) -> Dict[str, Any]:
    """Decodifica um arquivo ES XML."""
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": caminho.name, "erro": str(e)}
    
    strings = extrair_strings_utf16le(data)
    
    nomes_propriedade = []
    valores_string = []
    valores_numericos = []
    
    for s in strings:
        s_str = s["string"]
        s_limpo = limpar_nome_propriedade(s_str)
        
        if eh_nome_propriedade(s_str):
            nomes_propriedade.append({
                "nome": s_limpo,
                "string_original": s_str,
                "posicao": s["posicao"],
            })
        elif eh_valor_numerico(s_str):
            valores_numericos.append({
                "valor": s_limpo,
                "string_original": s_str,
                "posicao": s["posicao"],
            })
        else:
            valores_string.append({
                "valor": s_limpo,
                "string_original": s_str,
                "posicao": s["posicao"],
            })
    
    return {
        "arquivo": caminho.name,
        "tamanho_bytes": len(data),
        "total_strings": len(strings),
        "nomes_propriedade": [n["nome"] for n in nomes_propriedade],
        "detalhes_nomes": nomes_propriedade,
        "valores_string": [v["valor"] for v in valores_string],
        "detalhes_valores_string": valores_string,
        "valores_numericos": [v["valor"] for v in valores_numericos],
        "detalhes_valores_numericos": valores_numericos,
    }


def main():
    ap = argparse.ArgumentParser(
        description="Analisador ES XML Final v2 — Age of Mythology"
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
        res = decodificar_arquivo(caminho)
        resultados.append(res)

    total_nomes = sum(len(r.get("nomes_propriedade", [])) for r in resultados if "erro" not in r)
    total_valores_num = sum(len(r.get("valores_numericos", [])) for r in resultados if "erro" not in r)
    total_valores_str = sum(len(r.get("valores_string", [])) for r in resultados if "erro" not in r)

    print(f"\n{'='*70}")
    print("RELATÓRIO DE ANÁLISE ES XML v2")
    print(f"{'='*70}")
    print(f"Arquivos processados: {len(resultados)}")
    print(f"Total nomes de propriedade: {total_nomes}")
    print(f"Total valores numéricos: {total_valores_num}")
    print(f"Total valores string: {total_valores_str}")

    for r in resultados:
        if "erro" in r:
            print(f"\n  {r['arquivo']}: ERRO - {r['erro']}")
            continue
        print(f"\n  {r['arquivo']} ({r['tamanho_bytes']} bytes):")
        print(f"    Nomes de propriedade ({len(r.get('nomes_propriedade', []))}):")
        for nome in r.get("nomes_propriedade", [])[:25]:
            print(f"      - {nome}")
        if len(r.get("nomes_propriedade", [])) > 25:
            print(f"      ... e mais {len(r['nomes_propriedade']) - 25}")
        
        if r.get("valores_numericos"):
            print(f"    Valores numéricos ({len(r['valores_numericos'])}):")
            for v in r["valores_numericos"][:15]:
                print(f"      - {v}")
            if len(r["valores_numericos"]) > 15:
                print(f"      ... e mais {len(r['valores_numericos']) - 15}")

    relatorio = {
        "total_arquivos": len(resultados),
        "total_nomes_propriedade": total_nomes,
        "total_valores_numericos": total_valores_num,
        "total_valores_string": total_valores_str,
        "arquivos": resultados,
    }

    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.output}")

    if args.markdown:
        linhas = [
            "# Relatório de Análise ES XML v2 — Age of Mythology (godpowers2.bar)",
            f"",
            f"Arquivos processados: {len(resultados)}",
            f"Total nomes de propriedade: {total_nomes}",
            f"Total valores numéricos: {total_valores_num}",
            f"Total valores string: {total_valores_str}",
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
            linhas.append(f"- Nomes de propriedade: {len(r.get('nomes_propriedade', []))}")
            linhas.append(f"- Valores numéricos: {len(r.get('valores_numericos', []))}")
            linhas.append(f"- Valores string: {len(r.get('valores_string', []))}")
            linhas.append(f"")
            
            if r.get('nomes_propriedade'):
                linhas.append(f"### Nomes de Propriedade:")
                for nome in r['nomes_propriedade']:
                    linhas.append(f"- {nome}")
                linhas.append(f"")
            
            if r.get('valores_numericos'):
                linhas.append(f"### Valores Numéricos:")
                for v in r['valores_numericos']:
                    linhas.append(f"- {v}")
                linhas.append(f"")
            
            if r.get('valores_string'):
                linhas.append(f"### Valores String:")
                for v in r['valores_string'][:15]:
                    linhas.append(f"- {v}")
                if len(r['valores_string']) > 15:
                    linhas.append(f"- ... e mais {len(r['valores_string']) - 15}")
                linhas.append(f"")
        
        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

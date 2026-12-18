#!/usr/bin/env python3
"""
Inspeciona arquivos .xs reais de RMS (rm/ e rm2/) do Age of Mythology
e extrai: funções usadas, classes definidas, constraints, tipos de terreno,
object defs e chamadas de place. Gera relatório baseado em dados reais.
"""

import argparse
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any, Dict, List, Set


# Funções RMS conhecidas (extraídas dos arquivos reais + documentação)
RMS_FUNCTIONS_PATTERN = re.compile(r'(rm\w+)\s*\(')

# Detecção de classes definidas
DEFINE_CLASS_PATTERN = re.compile(r'rmDefineClass\s*\(\s*"([^"]+)"\s*\)')

# Detecção de constraints por tipo
BOX_CONSTRAINT_PATTERN = re.compile(r'rmCreateBoxConstraint\s*\(\s*"([^"]+)"')
CLASS_DIST_PATTERN = re.compile(r'rmCreateClassDistanceConstraint\s*\(\s*"([^"]+)"')
TYPE_DIST_PATTERN = re.compile(r'rmCreateTypeDistanceConstraint\s*\(\s*"([^"]+)"')
TERRAIN_DIST_PATTERN = re.compile(r'rmCreateTerrainDistanceConstraint\s*\(\s*"([^"]+)"')
WATER_DIST_PATTERN = re.compile(r'rmCreateWaterDistanceConstraint\s*\(\s*"([^"]+)"')
CLIFF_DIST_PATTERN = re.compile(r'rmCreateCliffConstraint\s*\(\s*"([^"]+)"')
PLAYER_DIST_PATTERN = re.compile(r'rmCreatePlayerConstraint\s*\(\s*"([^"]+)"')

# Detecção de terreno
TERRAIN_INIT_PATTERN = re.compile(r'rmTerrainInitialize\s*\(\s*"([^"]+)"\s*\)')

# Detecção de object defs
CREATE_OBJECT_DEF_PATTERN = re.compile(r'rmCreateObjectDef\s*\(\s*"([^"]+)"\s*\)')
ADD_OBJECT_DEF_ITEM_PATTERN = re.compile(r'rmAddObjectDefItem\s*\(\s*\w+\s*,\s*"([^"]+)"')

# Detecção de place calls
PLACE_AT_LOC_PATTERN = re.compile(r'rmPlaceObjectDefAtLoc\s*\(')
PLACE_ALONG_LINE_PATTERN = re.compile(r'rmPlaceObjectDefAlongLine\s*\(')
PLACE_IN_AREA_PATTERN = re.compile(r'rmPlaceObjectDefInArea\s*\(')

# Detecção de conversões tile/metro
TILE_CONVERSION_PATTERN = re.compile(r'rm(X|Z)(TilesToFraction|FractionToMeters)\s*\(')


def inspecionar_arquivo(caminho: Path) -> Dict[str, Any]:
    """Inspeciona um único arquivo .xs de RMS."""
    try:
        content = caminho.read_text(encoding="utf-8", errors="replace")
    except Exception as e:
        return {"arquivo": str(caminho), "erro": str(e)}

    funcoes: Counter = Counter()
    for m in RMS_FUNCTIONS_PATTERN.finditer(content):
        funcoes[m.group(1)] += 1

    classes_definidas: List[str] = DEFINE_CLASS_PATTERN.findall(content)

    constraints_por_tipo: Dict[str, List[str]] = {
        "box": BOX_CONSTRAINT_PATTERN.findall(content),
        "class_distance": CLASS_DIST_PATTERN.findall(content),
        "type_distance": TYPE_DIST_PATTERN.findall(content),
        "terrain_distance": TERRAIN_DIST_PATTERN.findall(content),
        "water_distance": WATER_DIST_PATTERN.findall(content),
        "cliff_distance": CLIFF_DIST_PATTERN.findall(content),
        "player_distance": PLAYER_DIST_PATTERN.findall(content),
    }

    terrenos: List[str] = TERRAIN_INIT_PATTERN.findall(content)

    object_defs: List[str] = CREATE_OBJECT_DEF_PATTERN.findall(content)
    object_items: List[str] = ADD_OBJECT_DEF_ITEM_PATTERN.findall(content)

    place_calls: Dict[str, int] = {
        "rmPlaceObjectDefAtLoc": len(PLACE_AT_LOC_PATTERN.findall(content)),
        "rmPlaceObjectDefAlongLine": len(PLACE_ALONG_LINE_PATTERN.findall(content)),
        "rmPlaceObjectDefInArea": len(PLACE_IN_AREA_PATTERN.findall(content)),
    }

    conversoes_tile: List[str] = TILE_CONVERSION_PATTERN.findall(content)

    return {
        "arquivo": caminho.name,
        "funcoes_usadas": dict(funcoes),
        "classes_definidas": classes_definidas,
        "constraints_por_tipo": {k: v for k, v in constraints_por_tipo.items() if v},
        "terrenos": terrenos,
        "object_defs": object_defs,
        "object_items": object_items,
        "place_calls": place_calls,
        "conversoes_tile": conversoes_tile,
        "linhas": content.count("\n") + 1,
    }


def gerar_relatorio(dados: List[Dict[str, Any]]) -> Dict[str, Any]:
    """Agrega dados de múltiplos arquivos em um relatório consolidado."""
    todas_funcoes: Counter = Counter()
    todas_classes: Set[str] = set()
    todos_terrenos: Set[str] = set()
    todos_object_defs: Set[str] = set()
    todos_object_items: Set[str] = set()
    todos_constraints_nomes: List[str] = []
    place_total: Dict[str, int] = {}
    conversoes_total: Counter = Counter()

    for d in dados:
        if "erro" in d:
            continue
        for func, count in d.get("funcoes_usadas", {}).items():
            todas_funcoes[func] += count
        todas_classes.update(d.get("classes_definidas", []))
        todos_terrenos.update(d.get("terrenos", []))
        todos_object_defs.update(d.get("object_defs", []))
        todos_object_items.update(d.get("object_items", []))
        for tipo, nomes in d.get("constraints_por_tipo", {}).items():
            for nome in nomes:
                todos_constraints_nomes.append({"tipo": tipo, "nome": nome})
        for k, v in d.get("place_calls", {}).items():
            place_total[k] = place_total.get(k, 0) + v
        conversoes_total.update(d.get("conversoes_tile", []))

    # Converte chaves de tupla para string para serialização JSON
    conversoes_serializaveis = {}
    for k, v in conversoes_total.most_common():
        conversoes_serializaveis[f"{k[0]}{k[1]}"] = v

    return {
        "total_arquivos": len(dados),
        "arquivos_com_erro": sum(1 for d in dados if "erro" in d),
        "funcoes_rms_usadas": dict(todas_funcoes.most_common()),
        "classes_definidas_unicas": sorted(todas_classes),
        "terrenos_usados": sorted(todos_terrenos),
        "object_defs_definidos": sorted(todos_object_defs),
        "object_defs_items": sorted(todos_object_items),
        "constraints_por_nome": todos_constraints_nomes,
        "place_calls_total": place_total,
        "conversoes_tile_usadas": conversoes_serializaveis,
    }


def main():
    ap = argparse.ArgumentParser(
        description="Inspeciona arquivos .xs reais de RMS (rm/ e rm2/) do AoM"
    )
    ap.add_argument("diretorio", help="Diretório contendo arquivos .xs (ex: /sdcard/aom/rm/)")
    ap.add_argument("--output", "-o", help="Arquivo de saída JSON do relatório")
    ap.add_argument("--markdown", "-m", help="Arquivo de saída Markdown do relatório")
    args = ap.parse_args()

    diretorio = Path(args.diretorio)
    if not diretorio.is_dir():
        print(f"Diretório não encontrado: {diretorio}", file=sys.stderr)
        sys.exit(1)

    arquivos = sorted(diretorio.glob("*.xs"))
    if not arquivos:
        print(f"Nenhum arquivo .xs encontrado em {diretorio}", file=sys.stderr)
        sys.exit(1)

    print(f"Inspecionando {len(arquivos)} arquivos .xs em {diretorio}...")
    dados = [inspecionar_arquivo(a) for a in arquivos]
    relatorio = gerar_relatorio(dados)

    print(f"\n=== Relatório RMS Real ===")
    print(f"Arquivos processados: {relatorio['total_arquivos']}")
    print(f"Arquivos com erro: {relatorio['arquivos_com_erro']}")
    print(f"\nFunções RMS mais usadas:")
    for func, count in list(relatorio["funcoes_rms_usadas"].items())[:15]:
        print(f"  {func}: {count}x")
    print(f"\nClasses definidas ({len(relatorio['classes_definidas_unicas'])}):")
    for c in relatorio["classes_definidas_unicas"]:
        print(f"  - {c}")
    print(f"\nTerrenos usados: {relatorio['terrenos_usados']}")
    print(f"\nPlace calls: {relatorio['place_calls_total']}")

    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            json.dump({"por_arquivo": dados, "consolidado": relatorio}, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.output}")

    if args.markdown:
        linhas = [
            "# Relatório de Inspeção RMS — Dados Reais do AoM",
            f"",
            f"Arquivos processados: {relatorio['total_arquivos']}",
            f"Arquivos com erro: {relatorio['arquivos_com_erro']}",
            f"",
            f"## Funções RMS usadas (ordenadas por frequência)",
            f"",
        ]
        for func, count in relatorio["funcoes_rms_usadas"].items():
            linhas.append(f"- `{func}`: {count}x")
        linhas.append("")
        linhas.append(f"## Classes definidas ({len(relatorio['classes_definidas_unicas'])})")
        linhas.append("")
        for c in relatorio["classes_definidas_unicas"]:
            linhas.append(f"- `{c}`")
        linhas.append("")
        linhas.append(f"## Tipos de terreno usados")
        linhas.append("")
        for t in relatorio["terrenos_usados"]:
            linhas.append(f"- `{t}`")
        linhas.append("")
        linhas.append(f"## Object Defs definidos ({len(relatorio['object_defs_definidos'])})")
        linhas.append("")
        for o in relatorio["object_defs_definidos"]:
            linhas.append(f"- `{o}`")
        linhas.append("")
        linhas.append(f"## Place calls totais")
        linhas.append("")
        for k, v in relatorio["place_calls_total"].items():
            linhas.append(f"- `{k}`: {v}x")
        linhas.append("")
        linhas.append(f"## Conversões tile/metro usadas")
        linhas.append("")
        for k, v in relatorio["conversoes_tile_usadas"].items():
            linhas.append(f"- `{k[0]}{k[1]}`: {v}x")

        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
================================================================================
INSPEÇÃO COMPLETA DE TODOS OS DADOS DO AGE OF MYTHOLOGY
================================================================================
Varre todos os diretórios de dados do jogo real em /sdcard/aom/ e gera
relatórios detalhados baseados em dados REAIS (não suposições).

Sistemas inspecionados:
  1. Triggers (trigger/ e trigger2/) - condições e efeitos XS/XML
  2. IA (ai/ e ai2/) - scripts de IA XS
  3. God Powers (god powers/)
  4. Data (data/) - protox, techtreex, .bar, .lgt
  5. Models (models/)
  6. Scenario (scenario/)
  7. History (history/ e history2/)

Uso:
    python3 inspecionar_tudo.py /sdcard/aom/ --output relatorio_completo.json
================================================================================
"""

import argparse
import json
import re
import sys
import os
from collections import Counter, defaultdict
from pathlib import Path
from typing import Any, Dict, List, Set


# ============================================================================
# UTILITÁRIOS
# ============================================================================

def ler_arquivo(caminho: Path) -> str:
    """Lê conteúdo de arquivo com tratamento de erro."""
    try:
        return caminho.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return ""


def contar_arquivos(caminho: Path, extensao: str) -> int:
    """Conta arquivos com extensão específica."""
    if not caminho.is_dir():
        return 0
    return len(list(caminho.glob(f"*{extensao}")))


# ============================================================================
# 1. TRIGGERS
# ============================================================================

# Padrões de condições XS de trigger
TRIGGER_CONDITION_PATTERNS = [
    re.compile(r'(trCountUnitsTypeArea\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trCountUnitsInArea\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trPlayerHasUnit\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trUnitAlive\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trTime\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trQuestVarGet\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trQuestVarSet\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(xGetDatabaseCount\w*)\s*\(', re.IGNORECASE),
]

# Padrões de efeitos XS de trigger
TRIGGER_EFFECT_PATTERNS = [
    re.compile(r'(trUnitSelect\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trUnitChangeUnitType\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trUnitCreate\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trDamageUnit\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trHealUnit\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trUnitSetAnimation\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trSoundPlay\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trCameraCut\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trLetterBox\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trPlayMovie\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(trMessageSetText\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(xSetPointer\w*)\s*\(', re.IGNORECASE),
    re.compile(r'(xAddDatabaseRecord\w*)\s*\(', re.IGNORECASE),
]

# Variáveis globais de trigger
TRIGGER_GLOBAL_PATTERN = re.compile(r'(trQuestVarGet|trQuestVarSet)\s*\(\s*"([^"]+)"')


def inspecionar_trigger(caminho: Path) -> Dict[str, Any]:
    """Inspeciona um arquivo de trigger .xs."""
    content = ler_arquivo(caminho)
    if not content.strip():
        return {"arquivo": caminho.name, "vazio": True}

    conditions: Counter = Counter()
    for pat in TRIGGER_CONDITION_PATTERNS:
        for m in pat.finditer(content):
            conditions[m.group(1)] += 1

    effects: Counter = Counter()
    for pat in TRIGGER_EFFECT_PATTERNS:
        for m in pat.finditer(content):
            effects[m.group(1)] += 1

    quest_vars: Set[str] = set()
    for m in TRIGGER_GLOBAL_PATTERN.finditer(content):
        quest_vars.add(m.group(2))

    includes = re.findall(r'include\s+"([^"]+\.xs)"', content)
    functions = re.findall(r'(?:mutable\s+)?(\w+)\s+(\w+)\s*\(([^)]*)\)\s*\{', content)

    return {
        "arquivo": caminho.name,
        "condicoes_usadas": dict(conditions.most_common()),
        "efeitos_usados": dict(effects.most_common()),
        "quest_vars": sorted(quest_vars),
        "includes": includes,
        "funcoes_definidas": [f[1] for f in functions],
        "linhas": content.count("\n") + 1,
    }


# ============================================================================
# 2. IA (AI)
# ============================================================================

AI_MODULES = {
    "AOMDefaultAI.xs", "AOMDefaultAIEconomy.xs", "AOMDefaultAIProgress.xs",
    "AOMDefaultAIMilitary.xs", "AOMDefaultAIGodPowers.xs",
}

AI_FUNCTIONS = {
    # Econ
    "initEcon", "econAge2Handler", "econAge3Handler", "econAge4Handler",
    "findUnit", "findNumberOfUnitsInBase", "unitTypeExists",
    "getNumberUnits", "getUnit", "initFarming", "manageFarms",
    "findBestDropSite", "buildDropSite", "assignVillagersToFood",
    "assignVillagersToWood", "assignVillagersToGold", "balanceVillagers",
    "manageFishingBoats", "initTrade", "manageTrade",
    # Escrow
    "createEscrow", "canSpendEscrow", "spendEscrow", "releaseEscrow",
    # Progress
    "initProgress", "progressAge2Handler", "progressAge3Handler",
    "progressAge4Handler", "researchTech", "canResearchTech",
    "shouldAgeUp", "doAgeUp",
    # Military
    "initMilitary", "militaryAge2Handler", "militaryAge3Handler",
    "militaryAge4Handler", "createAttackPlan", "createDefensePlan",
    "createPatrolPlan", "createScoutPlan", "maintainArmySize",
    "retreatWeakUnits",
    # God Powers
    "initGodPowers", "gpHandler", "shouldUseGodPower",
    "findGodPowerTarget", "useGodPower",
    # Planner
    "initPlanner", "plannerHandler", "createPlan",
}

KB_QUERY_PATTERN = re.compile(r'kb(Unit|Building)Query\w*\s*\(')
ESCROW_PATTERN = re.compile(r'(createEscrow|canSpendEscrow|spendEscrow|releaseEscrow)\s*\(')


def inspecionar_ia(caminho: Path) -> Dict[str, Any]:
    """Inspeciona um arquivo de IA .xs."""
    content = ler_arquivo(caminho)
    if not content.strip():
        return {"arquivo": caminho.name, "vazio": True}

    includes = re.findall(r'include\s+"([^"]+\.xs)"', content)
    modulos_reconhecidos = [i for i in includes if i in AI_MODULES]

    funcoes_usadas: Counter = Counter()
    for func in AI_FUNCTIONS:
        if func + "(" in content:
            funcoes_usadas[func] += 1

    kb_queries = KB_QUERY_PATTERN.findall(content)
    escrows = ESCROW_PATTERN.findall(content)

    # Funções definidas
    func_pattern = re.compile(r'(?:mutable\s+)?(\w+)\s+(\w+)\s*\(([^)]*)\)\s*\{')
    funcoes_definidas = [m[1] for m in func_pattern.finditer(content)]

    return {
        "arquivo": caminho.name,
        "includes": includes,
        "modulos_reconhecidos": modulos_reconhecidos,
        "funcoes_ia_usadas": dict(funcoes_usadas.most_common()),
        "kb_queries": len(kb_queries),
        "escrow_uses": len(escrows),
        "funcoes_definidas": funcoes_definidas,
        "linhas": content.count("\n") + 1,
    }


# ============================================================================
# 3. GOD POWERS
# ============================================================================


def inspecionar_god_power(caminho: Path) -> Dict[str, Any]:
    """Inspeciona um arquivo de god power .xml/.bar."""
    content = ler_arquivo(caminho)
    if not content.strip():
        return {"arquivo": caminho.name, "vazio": True}

    # Busca por IDs de efeito de god power
    effect_ids = re.findall(r'(?:effect|Effect|gpEffect)[\s:=]*"([^"]+)"', content)
    effect_ids += re.findall(r'gp(\w+)', content)

    # Busca por custos de favor
    favor_costs = re.findall(r'(?:favor|Favor)[\s:=]*(\d+)', content)

    # Busca por cooldowns
    cooldowns = re.findall(r'(?:cooldown|Cooldown)[\s:=]*(\d+(?:\.\d+)?)', content)

    # Busca por targeting
    targeting = re.findall(r'(?:target|Target)[\s:=]*("([^"]+)"|(\w+))', content)
    targeting_clean = [t[0] or t[1] for t in targeting]

    return {
        "arquivo": caminho.name,
        "effect_ids": list(set(effect_ids))[:20],
        "favor_costs": list(set(favor_costs))[:10],
        "cooldowns": list(set(cooldowns))[:10],
        "targeting": list(set(targeting_clean))[:10],
        "linhas": content.count("\n") + 1,
    }


# ============================================================================
# 4. DATA
# ============================================================================


def inspecionar_data(caminho: Path) -> Dict[str, Any]:
    """Inspeciona arquivo de data (.bar, .lgt, protox, techtreex)."""
    content = ler_arquivo(caminho)
    if not content.strip():
        return {"arquivo": caminho.name, "vazio": True}

    ext = caminho.suffix.lower()

    resultado: Dict[str, Any] = {"arquivo": caminho.name, "extensao": ext}

    if ext == ".bar":
        # Detecção de strings legíveis em .bar
        strings = re.findall(rb'[ -~]{4,}', caminho.read_bytes())
        strings_decoded = [s.decode("utf-8", errors="replace") for s in strings[:100]]
        resultado["strings_legiveis"] = strings_decoded[:50]
        resultado["tamanho_bytes"] = caminho.stat().st_size

    elif ext in (".lgt",):
        # Arquivos de light/terrain
        resultado["tipo"] = "light_terrain"
        resultado["conteudo_primeiras_linhas"] = content[:500]

    elif "protox" in caminho.name.lower():
        resultado["tipo"] = "protox_binario"
        resultado["tamanho_bytes"] = caminho.stat().st_size
        # Busca por strings de unidades
        strings = re.findall(rb'[ -~]{4,}', caminho.read_bytes())
        unidades = [s.decode("utf-8", errors="replace") for s in strings[:100]]
        resultado["unidades_possiveis"] = unidades[:50]

    elif "techtreex" in caminho.name.lower():
        resultado["tipo"] = "techtreex_binario"
        resultado["tamanho_bytes"] = caminho.stat().st_size

    elif ext == ".xml":
        resultado["tipo"] = "xml"
        resultado["tags"] = re.findall(r'<(\w+)', content)[:50]

    elif ext == ".xmb":
        resultado["tipo"] = "xmb_binario"
        resultado["tamanho_bytes"] = caminho.stat().st_size

    else:
        resultado["tipo"] = "outro"
        resultado["tamanho_bytes"] = caminho.stat().st_size

    return resultado


# ============================================================================
# 5. MODELS
# ============================================================================


def inspecionar_model(caminho: Path) -> Dict[str, Any]:
    """Inspeciona arquivo de modelo .bar ou .glb."""
    resultado: Dict[str, Any] = {
        "arquivo": caminho.name,
        "extensao": caminho.suffix.lower(),
        "tamanho_bytes": caminho.stat().st_size,
    }
    return resultado


# ============================================================================
# 6. SCENARIO
# ============================================================================


def inspecionar_scenario(caminho: Path) -> Dict[str, Any]:
    """Inspeciona arquivo de cenário .bar/.cpx."""
    content = ler_arquivo(caminho)
    resultado: Dict[str, Any] = {
        "arquivo": caminho.name,
        "extensao": caminho.suffix.lower(),
        "tamanho_bytes": caminho.stat().st_size,
    }
    if content.strip():
        resultado["objetivos"] = re.findall(r'(?:objetivo|Objective|goal|Goal)[\s:=]*"([^"]+)"', content)[:10]
        resultado["victory_conditions"] = re.findall(r'(?:victory|Victory)[\s:=]*"([^"]+)"', content)[:10]
    return resultado


# ============================================================================
# 7. HISTORY
# ============================================================================


def inspecionar_history(caminho: Path) -> Dict[str, Any]:
    """Inspeciona arquivo de history/cinemática."""
    content = ler_arquivo(caminho)
    resultado: Dict[str, Any] = {
        "arquivo": caminho.name,
        "extensao": caminho.suffix.lower(),
        "tamanho_bytes": caminho.stat().st_size,
    }
    if content.strip():
        resultado["eventos"] = re.findall(r'(?:event|Event)[\s:=]*"([^"]+)"', content)[:20]
        resultado["filmes"] = re.findall(r'(?:movie|Movie|trPlayMovie)[\s:=]*"([^"]+)"', content)[:10]
    return resultado


# ============================================================================
# INSPEÇÃO MAESTRA
# ============================================================================


def inspecionar_diretorio(diretorio: Path, funcao_inspecionar, padrao: str = "*.xs") -> List[Dict[str, Any]]:
    """Inspeciona todos os arquivos de um diretório com uma função específica."""
    if not diretorio.is_dir():
        return [{"erro": f"Diretório não encontrado: {diretorio}"}]
    arquivos = sorted(diretorio.glob(padrao))
    return [funcao_inspecionar(a) for a in arquivos]


def main():
    ap = argparse.ArgumentParser(
        description="Inspeção completa de todos os dados do Age of Mythology"
    )
    ap.add_argument("raiz_aom", help="Caminho para /sdcard/aom/")
    ap.add_argument("--output", "-o", help="Arquivo de saída JSON completo")
    ap.add_argument("--markdown", "-m", help="Arquivo de saída Markdown resumido")
    args = ap.parse_args()

    raiz = Path(args.raiz_aom)
    if not raiz.is_dir():
        print(f"Diretório não encontrado: {raiz}", file=sys.stderr)
        sys.exit(1)

    relatorio: Dict[str, Any] = {
        "raiz": str(raiz),
        "sistemas": {},
        "resumo": {},
    }

    # ========================================================================
    # 1. TRIGGERS
    # ========================================================================
    print("Inspecionando triggers (trigger/ e trigger2/)...")
    triggers = {}
    for sub in ["trigger", "trigger2"]:
        d = raiz / sub
        if d.is_dir():
            triggers[sub] = inspecionar_diretorio(d, inspecionar_trigger, "*.xs")
    relatorio["sistemas"]["triggers"] = triggers

    # ========================================================================
    # 2. IA
    # ========================================================================
    print("Inspecionando IA (ai/ e ai2/)...")
    ia = {}
    for sub in ["ai", "ai2"]:
        d = raiz / sub
        if d.is_dir():
            ia[sub] = inspecionar_diretorio(d, inspecionar_ia, "*.xs")
    relatorio["sistemas"]["ia"] = ia

    # ========================================================================
    # 3. GOD POWERS
    # ========================================================================
    print("Inspecionando god powers...")
    gp_dir = raiz / "god powers"
    relatorio["sistemas"]["god_powers"] = inspecionar_diretorio(gp_dir, inspecionar_god_power, "*")

    # ========================================================================
    # 4. DATA
    # ========================================================================
    print("Inspecionando data...")
    data_dir = raiz / "data"
    relatorio["sistemas"]["data"] = inspecionar_diretorio(data_dir, inspecionar_data, "*")

    # ========================================================================
    # 5. MODELS
    # ========================================================================
    print("Inspecionando models...")
    models_dir = raiz / "models"
    relatorio["sistemas"]["models"] = inspecionar_diretorio(models_dir, inspecionar_model, "*")

    # ========================================================================
    # 6. SCENARIO
    # ========================================================================
    print("Inspecionando scenario...")
    scenario_dir = raiz / "scenario"
    relatorio["sistemas"]["scenario"] = inspecionar_diretorio(scenario_dir, inspecionar_scenario, "*")

    # ========================================================================
    # 7. HISTORY
    # ========================================================================
    print("Inspecionando history (history/ e history2/)...")
    history = {}
    for sub in ["history", "history2"]:
        d = raiz / sub
        if d.is_dir():
            history[sub] = inspecionar_diretorio(d, inspecionar_history, "*")
    relatorio["sistemas"]["history"] = history

    # ========================================================================
    # RESUMO CONSOLIDADO
    # ========================================================================
    resumo: Dict[str, Any] = {}

    # Triggers resumo
    all_triggers = []
    for sub, arquivos in triggers.items():
        all_triggers.extend(arquivos)
    todas_condicoes: Counter = Counter()
    todos_efeitos: Counter = Counter()
    todas_quest_vars: Set[str] = set()
    for t in all_triggers:
        if "vazio" in t:
            continue
        for c, n in t.get("condicoes_usadas", {}).items():
            todas_condicoes[c] += n
        for e, n in t.get("efeitos_usados", {}).items():
            todos_efeitos[e] += n
        todas_quest_vars.update(t.get("quest_vars", []))
    resumo["triggers"] = {
        "total_arquivos": len(all_triggers),
        "condicoes_mais_usadas": dict(todas_condicoes.most_common(20)),
        "efeitos_mais_usados": dict(todos_efeitos.most_common(20)),
        "quest_vars_unicas": sorted(todas_quest_vars),
    }

    # IA resumo
    all_ia = []
    for sub, arquivos in ia.items():
        all_ia.extend(arquivos)
    todas_funcoes_ia: Counter = Counter()
    todos_modulos: Counter = Counter()
    todos_kb = 0
    todos_escrow = 0
    for i in all_ia:
        if "vazio" in i:
            continue
        for f, n in i.get("funcoes_ia_usadas", {}).items():
            todas_funcoes_ia[f] += n
        for m in i.get("modulos_reconhecidos", []):
            todos_modulos[m] += 1
        todos_kb += i.get("kb_queries", 0)
        todos_escrow += i.get("escrow_uses", 0)
    resumo["ia"] = {
        "total_arquivos": len(all_ia),
        "funcoes_ia_mais_usadas": dict(todas_funcoes_ia.most_common(20)),
        "modulos_reconhecidos": dict(todos_modulos),
        "kb_queries_total": todos_kb,
        "escrow_uses_total": todos_escrow,
    }

    # God powers resumo
    all_gp = relatorio["sistemas"].get("god_powers", [])
    todos_effects: Set[str] = set()
    todos_favor: Set[str] = set()
    for g in all_gp:
        if "vazio" in g:
            continue
        todos_effects.update(g.get("effect_ids", []))
        todos_favor.update(g.get("favor_costs", []))
    resumo["god_powers"] = {
        "total_arquivos": len(all_gp),
        "effect_ids": sorted(todos_effects),
        "favor_costs": sorted(todos_favor),
    }

    # Data resumo
    all_data = relatorio["sistemas"].get("data", [])
    tipos_data: Counter = Counter()
    for d in all_data:
        if "erro" in d:
            continue
        tipos_data[d.get("tipo", "desconhecido")] += 1
    resumo["data"] = {
        "total_arquivos": len(all_data),
        "tipos": dict(tipos_data),
    }

    # Models resumo
    all_models = relatorio["sistemas"].get("models", [])
    resumo["models"] = {
        "total_arquivos": len(all_models),
    }

    # Scenario resumo
    all_scenario = relatorio["sistemas"].get("scenario", [])
    resumo["scenario"] = {
        "total_arquivos": len(all_scenario),
    }

    # History resumo
    all_history = []
    for sub, arquivos in history.items():
        all_history.extend(arquivos)
    resumo["history"] = {
        "total_arquivos": len(all_history),
    }

    relatorio["resumo"] = resumo

    # ========================================================================
    # SAÍDA
    # ========================================================================
    if args.output:
        with open(args.output, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON completo salvo em: {args.output}")

    if args.markdown:
        linhas = [
            "# Inspeção Completa — Age of Mythology (Dados Reais)",
            f"",
            f"Raiz: `{raiz}`",
            f"",
            f"## Resumo por Sistema",
            f"",
        ]
        for sistema, dados in resumo.items():
            linhas.append(f"### {sistema.upper()}")
            for k, v in dados.items():
                if isinstance(v, dict):
                    linhas.append(f"- **{k}:**")
                    for k2, v2 in v.items():
                        linhas.append(f"  - {k2}: {v2}")
                elif isinstance(v, list):
                    linhas.append(f"- **{k}:** {len(v)} itens")
                else:
                    linhas.append(f"- **{k}:** {v}")
            linhas.append(f"")

        linhas.append(f"## Detalhes por Subdiretório")
        linhas.append(f"")
        for sistema, subs in relatorio["sistemas"].items():
            if isinstance(subs, dict):
                for sub_nome, arquivos in subs.items():
                    if isinstance(arquivos, list):
                        linhas.append(f"- **{sistema}/{sub_nome}:** {len(arquivos)} arquivos")
            elif isinstance(subs, list):
                linhas.append(f"- **{sistema}:** {len(subs)} arquivos")

        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")

    # Resumo no console
    print(f"\n{'='*60}")
    print("RESUMO DA INSPEÇÃO COMPLETA")
    print(f"{'='*60}")
    for sistema, dados in resumo.items():
        print(f"\n{sistema.upper()}:")
        for k, v in dados.items():
            if isinstance(v, dict) and v:
                print(f"  {k}: {len(v)} itens")
            elif isinstance(v, int):
                print(f"  {k}: {v}")


if __name__ == "__main__":
    main()

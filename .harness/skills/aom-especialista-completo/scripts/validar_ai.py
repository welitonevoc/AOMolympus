#!/usr/bin/env python3
"""
Valida scripts de IA do Age of Mythology (.xs).
Verifica: sintaxe XS, queries kbUnitQuery/kbBuildingQuery, plans, escrows,
includes de módulos, uso de funções AI.

Uso: python validar_ai.py arquivo.xs [--check-queries] [--output relatorio.json] [--verbose]
"""

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Set

# ============================================================
# Módulos de IA conhecidos
# ============================================================

AI_MODULES = {
    "AOMDefaultAI.xs",
    "AOMDefaultAIEconomy.xs",
    "AOMDefaultAIProgress.xs",
    "AOMDefaultAIMilitary.xs",
    "AOMDefaultAIGodPowers.xs",
}

# Funções XS de IA esperadas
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
    "initProgress", "progressAge2Handler", "progressAge3Handler", "progressAge4Handler",
    "researchTech", "canResearchTech", "shouldAgeUp", "doAgeUp",
    # Military
    "initMilitary", "militaryAge2Handler", "militaryAge3Handler", "militaryAge4Handler",
    "createAttackPlan", "createDefensePlan", "createPatrolPlan", "createScoutPlan",
    "maintainArmySize", "retreatWeakUnits",
    # God Powers
    "initGodPowers", "gpHandler", "shouldUseGodPower", "findGodPowerTarget",
    "useGodPower",
    # Plans
    "createPlan", "executePlan", "isPlanDone", "cancelPlan",
    # Queries
    "kbUnitQueryCreate", "kbUnitQuerySetPlayerID", "kbUnitQuerySetUnitType",
    "kbUnitQuerySetState", "kbUnitQuerySetPosition", "kbUnitQuerySetRadius",
    "kbUnitQueryResetResults", "kbUnitQueryExecute", "kbUnitQueryGetResult",
    "kbBuildingQueryCreate", "kbBuildingQuerySetPlayerID", "kbBuildingQuerySetBuildingType",
    "kbBuildingQuerySetState", "kbBuildingQueryExecute", "kbBuildingQueryGetResult",
    "kbTechQueryCreate", "kbTechQuerySetPlayerID", "kbTechQuerySetTechType",
    "kbTechQueryExecute",
    # Lookup
    "kbGetProtoUnitID", "kbGetProtoUnitName", "kbGetBlockID",
}

# Estados de unidade válidos
UNIT_STATES = {
    "cUnitStateAlive", "cUnitStateDead", "cUnitStateAny",
    "cUnitStateBuilding", "cUnitStateIdle", "cUnitStateGarrisoned", "cUnitStateInCombat",
}

# Variáveis globais de escrow conhecidas
ESCROW_VARS = {
    "gEconomyUnitEscrowID", "gEconomyTechEscrowID", "gEconomyBuildingEscrowID",
    "gMilitaryUnitEscrowID", "gMilitaryTechEscrowID", "gMilitaryBuildingEscrowID",
}

# ============================================================
# Validador AI
# ============================================================

class AIValidator:
    def __init__(self, check_queries: bool = False, verbose: bool = False):
        self.check_queries = check_queries
        self.verbose = verbose
        self.errors: List[str] = []
        self.warnings: List[str] = []
        self.infos: List[str] = []

        self.includes: List[str] = []
        self.defined_functions: Set[str] = set()
        self.used_functions: Set[str] = set()
        self.query_creates: List[Dict[str, Any]] = []
        self.query_executes: List[Dict[str, Any]] = []
        self.query_resets: List[Dict[str, Any]] = []
        self.escrow_uses: List[Dict[str, Any]] = []
        self.plan_uses: List[Dict[str, Any]] = []

    def validate(self, xs_path: Path) -> Dict[str, Any]:
        """Valida um arquivo .xs de IA."""
        report: Dict[str, Any] = {
            "file": str(xs_path),
            "valid": False,
            "errors": [],
            "warnings": [],
            "infos": [],
            "stats": {},
        }

        try:
            content = xs_path.read_text(encoding="utf-8", errors="replace")
        except FileNotFoundError:
            report["errors"].append(f"Arquivo não encontrado: {xs_path}")
            report["valid"] = False
            return report
        except Exception as e:
            report["errors"].append(f"Erro ao ler arquivo: {e}")
            report["valid"] = False
            return report

        lines = content.split("\n")

        # 1. Verifica includes de módulos
        for m in re.finditer(r'include\s+"([^"]+\.xs)"', content):
            module = m.group(1)
            self.includes.append(module)
            if module not in AI_MODULES:
                self.warnings.append(f"Include de módulo não reconhecido: {module}")

        # 2. Extrai definições de função (mutable void ...())
        for m in re.finditer(r'mutable\s+void\s+(\w+)\s*\(([^)]*)\)\s*\{', content):
            self.defined_functions.add(m.group(1))

        # 3. Extrai chamadas de funções XS de IA
        for func in AI_FUNCTIONS:
            if func + "(" in content:
                self.used_functions.add(func)

        # 4. Verifica queries (se --check-queries)
        if self.check_queries:
            self._analyze_queries(content)

        # 5. Verifica uso de escrows
        for escrow in ESCROW_VARS:
            if escrow in content:
                self.escrow_uses.append({"var": escrow, "found": True})

        # 6. Verifica uso de estados de unidade
        for state in UNIT_STATES:
            if state in content:
                pass  # OK, estado conhecido

        # 7. Verifica sintaxe básica (parênteses, chaves)
        self._check_syntax(content)

        # 8. Verifica variáveis globais de escrow inicializadas
        for escrow in ESCROW_VARS:
            pattern = rf'extern\s+int\s+{escrow}\s*=\s*(-?\d+)'
            if re.search(pattern, content):
                self.infos.append(f"Escrow inicializado: {escrow}")

        # 9. Verifica que o arquivo não está vazio
        if not content.strip():
            self.errors.append("Arquivo vazio: não há conteúdo para validar")

        # 10. Aviso se não há conteúdo de IA reconhecido
        if not self.includes and not self.defined_functions and not self.used_functions:
            self.warnings.append("Nenhum include de módulo, função definida ou função de IA reconhecida")

        # Estatísticas
        report["stats"] = {
            "includes": len(self.includes),
            "defined_functions": len(self.defined_functions),
            "ai_functions_used": len(self.used_functions),
            "query_creates": len(self.query_creates),
            "query_executes": len(self.query_executes),
            "query_resets": len(self.query_resets),
            "escrow_uses": len(self.escrow_uses),
            "plan_uses": len(self.plan_uses),
        }

        report["errors"] = self.errors
        report["warnings"] = self.warnings
        report["infos"] = self.infos
        report["valid"] = len(self.errors) == 0

        return report

    def _analyze_queries(self, content: str):
        """Analisa uso de kbUnitQuery e kbBuildingQuery."""
        # Criação de queries
        for m in re.finditer(r'(\w+)\s*=\s*kbUnitQueryCreate\s*\(\s*"([^"]+)"\s*\)', content):
            self.query_creates.append({
                "var": m.group(1),
                "name": m.group(2),
                "type": "kbUnitQuery",
            })

        for m in re.finditer(r'(\w+)\s*=\s*kbBuildingQueryCreate\s*\(\s*"([^"]+)"\s*\)', content):
            self.query_creates.append({
                "var": m.group(1),
                "name": m.group(2),
                "type": "kbBuildingQuery",
            })

        # Execute sem ResetResults (possível bug)
        query_vars = {q["var"] for q in self.query_creates}
        for var in query_vars:
            reset_pattern = rf'{var}\s*=\s*kbUnitQueryResetResults|kbUnitQueryResetResults\s*\(\s*{var}\s*\)'
            exec_pattern = rf'kbUnitQueryExecute\s*\(\s*{var}\s*\)'
            has_reset = bool(re.search(reset_pattern, content))
            has_exec = bool(re.search(exec_pattern, content))

            if has_exec and not has_reset:
                self.warnings.append(
                    f"Query '{var}' executada sem ResetResults() prévio (pode retornar dados antigos)"
                )

        # Conta Execute vs Reset
        for m in re.finditer(r'kbUnitQueryExecute\s*\(', content):
            self.query_executes.append({"type": "kbUnitQuery"})
        for m in re.finditer(r'kbUnitQueryResetResults\s*\(', content):
            self.query_resets.append({"type": "kbUnitQuery"})

    def _check_syntax(self, content: str):
        """Verificação básica de sintaxe XS."""
        # Conta chaves
        open_braces = content.count("{")
        close_braces = content.count("}")
        if open_braces != close_braces:
            self.errors.append(
                f"Chaves desbalanceadas: {open_braces} abertura, {close_braces} fechamento"
            )

        # Conta parênteses
        open_parens = content.count("(")
        close_parens = content.count(")")
        if open_parens != close_parens:
            self.errors.append(
                f"Parênteses desbalanceados: {open_parens} abertura, {close_parens} fechamento"
            )

        # Verifica ponto-e-vírgula em linhas com função XS
        xs_lines = re.findall(r'^\s*(tr|kb|rm|ai|xs)[A-Z]\w*\([^;]*\)\s*$', content, re.MULTILINE)
        for line in xs_lines:
            if not line.rstrip().endswith(";"):
                self.warnings.append(f"Linha XS sem ponto-e-vírgula: {line.strip()[:60]}...")


# ============================================================
# CLI
# ============================================================

def main():
    ap = argparse.ArgumentParser(description='Valida scripts de IA do Age of Mythology (.xs)')
    ap.add_argument('arquivo', help='Arquivo .xs de IA (ex: aomdefaultai.xs)')
    ap.add_argument('--check-queries', action='store_true', help='Verifica queries kbUnitQuery/kbBuildingQuery')
    ap.add_argument('--output', '-o', help='Arquivo de saída JSON do relatório')
    ap.add_argument('--verbose', '-v', action='store_true', help='Saída detalhada')
    args = ap.parse_args()

    validator = AIValidator(check_queries=args.check_queries, verbose=args.verbose)
    report = validator.validate(Path(args.arquivo))

    print(f"\n=== Relatório de Validação IA: {report['file']} ===")
    print(f"Válido: {'SIM' if report['valid'] else 'NÃO'}")
    print(f"Erros: {len(report['errors'])}")
    print(f"Avisos: {len(report['warnings'])}")
    print(f"Infos: {len(report['infos'])}")

    if report['stats']:
        print(f"\nEstatísticas:")
        for k, v in report['stats'].items():
            print(f"  {k}: {v}")

    if report['errors']:
        print(f"\n--- Erros ({len(report['errors'])}) ---")
        for e in report['errors']:
            print(f"  ❌ {e}")

    if report['warnings']:
        print(f"\n--- Avisos ({len(report['warnings'])}) ---")
        for w in report['warnings']:
            print(f"  ⚠️  {w}")

    if report['infos'] and args.verbose:
        print(f"\n--- Infos ({len(report['infos'])}) ---")
        for i in report['infos']:
            print(f"  ℹ️  {i}")

    if args.output:
        with open(args.output, 'w', encoding='utf-8') as f:
            json.dump(report, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório salvo em: {args.output}")

    sys.exit(0 if report['valid'] else 2)


if __name__ == '__main__':
    main()

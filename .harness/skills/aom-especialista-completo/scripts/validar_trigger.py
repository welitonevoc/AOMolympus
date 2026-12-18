#!/usr/bin/env python3
"""
Valida arquivos de triggers do Age of Mythology (XML + XS).
Verifica: IDs únicos, tipos de parâmetros válidos, referências a funções XS,
enums de conditions/effects, loops e arrays.

Uso: python validar_trigger.py arquivo.xml [--check-refs] [--output relatorio.json] [--verbose]
"""

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

# ============================================================
# Enums de Conditions e Effects (do typetest.xml do /sdcard/aom)
# ============================================================

CONDITION_IDS: Dict[int, str] = {
    22289: "Always",
    22290: "Timer",
    22292: "Timer ms",
    22294: "Distance to Unit",
    22299: "Units in Area",
    22305: "Units in Area (Rect)",
    22310: "Unit Selected",
    22315: "Unit State",
    22320: "Unit Type Count",
    22330: "Player Resource Count",
    22335: "Player Population",
    22340: "Player Unit Count",
    22345: "Player Building Count",
    22350: "Diplomacy",
    22360: "Trigger Active",
    22365: "Quest Var",
    22370: "Quest Var (Array)",
    22375: "Counter",
    22380: "Terrain Type",
    22385: "Height Map",
    22390: "Water Depth",
    22400: "Cinematic Playing",
    22405: "In Objective Window",
    22410: "Chat Contains",
}

EFFECT_IDS: Dict[int, str] = {
    22350: "Create Unit",
    22355: "Create Unit at Unit",
    22360: "Change Unit Owner",
    22365: "Damage Unit",
    22370: "Kill Unit",
    22375: "Heal Unit",
    22380: "Move Unit",
    22385: "Teleport Unit",
    22390: "Garrison Unit",
    22395: "Eject Unit",
    22400: "Set Unit HP",
    22405: "Set Unit Max HP",
    22410: "Set Unit Attack",
    22415: "Set Unit Armor",
    22420: "Set Unit Speed",
    22425: "Set Unit LOS",
    22430: "Set Unit Name",
    22435: "Change Unit Type",
    22450: "Grant Resources",
    22455: "Take Resources",
    22460: "Set Player Resources",
    22465: "Set Population Cap",
    22470: "Set Diplomacy",
    22475: "Disable/Enable Trigger",
    22480: "Quest Var Set",
    22485: "Quest Var Add",
    22490: "Quest Var Multiply",
    22495: "Quest Var Array Set",
    22500: "Counter Set",
    22505: "Counter Add",
    22510: "Counter Display",
    22515: "Counter Clear",
    22520: "Play Movie",
    22525: "Letterbox",
    22530: "Camera Cut",
    22535: "Camera Track",
    22540: "Fade In/Out",
    22545: "Sound Play",
    22550: "UI Flash",
    22555: "Victory",
    22560: "Defeat",
    22565: "End Game",
    22570: "Reveal Map",
    22575: "Branch Scenario",
    22580: "Pause Game",
    22585: "Set Game Speed",
    22590: "Invoke God Power",
    22595: "Research Tech",
    22600: "Enable/Disable Tech",
}

# VarTypes válidos no XML de triggers
VALID_VARTYPES = {
    "string", "long", "float", "bool", "player", "protounit",
    "unit", "operator", "vector", "tech", "godpower", "stringid",
}

# Funções XS esperadas nos Command de Effects
XS_FUNCTIONS_PATTERN = re.compile(r'\b(tr|kb|rm|ai|xs)[A-Z]\w*\s*\(')

# ============================================================
# Validador
# ============================================================

class TriggerValidator:
    def __init__(self, check_refs: bool = False, verbose: bool = False):
        self.check_refs = check_refs
        self.verbose = verbose
        self.errors: List[str] = []
        self.warnings: List[str] = []
        self.infos: List[str] = []

        # Controle de IDs únicos
        self.condition_ids: Dict[str, int] = {}  # name -> line
        self.effect_ids: Dict[str, int] = {}
        self.trigger_names: Dict[str, int] = {}
        self.quest_vars: set = set()

        # Contador de IDs numéricos ($$XXXX$$)
        self.numeric_ids: Dict[int, str] = {}  # numeric_id -> element name

    def validate(self, xml_path: Path) -> Dict[str, Any]:
        """Valida um arquivo XML de triggers."""
        report: Dict[str, Any] = {
            "file": str(xml_path),
            "valid": False,
            "errors": [],
            "warnings": [],
            "infos": [],
            "stats": {},
        }

        try:
            tree = ET.parse(xml_path)
            root = tree.getroot()
        except ET.ParseError as e:
            report["errors"].append(f"Erro de parse XML: {e}")
            report["valid"] = False
            return report
        except FileNotFoundError:
            report["errors"].append(f"Arquivo não encontrado: {xml_path}")
            report["valid"] = False
            return report

        # Estrutura esperada: <trigger version="2"> com <Conditions> e <Effects>
        if root.tag != "trigger":
            report["errors"].append(f"Elemento raiz deve ser <trigger>, encontrado <{root.tag}>")
            report["valid"] = False
            return report

        version = root.get("version", "unknown")
        self.infos.append(f"Versão do trigger: {version}")

        # Valida Conditions
        conditions = root.find("Conditions")
        if conditions is not None:
            self._validate_section(conditions, "Condition", CONDITION_IDS, self.condition_ids)

        # Valida Effects
        effects = root.find("Effects")
        if effects is not None:
            self._validate_section(effects, "Effect", EFFECT_IDS, self.effect_ids)

        # Valida Triggers (se houver elementos <Trigger> diretamente)
        self._validate_triggers(root)

        # Verificações cruzadas (refs XS, loops, etc.)
        if self.check_refs:
            self._check_xs_references(root)

        # Estatísticas
        report["stats"] = {
            "conditions_count": len(self.condition_ids),
            "effects_count": len(self.effect_ids),
            "triggers_count": len(self.trigger_names),
            "quest_vars_count": len(self.quest_vars),
            "numeric_condition_ids": sum(1 for nid in self.numeric_ids if nid in CONDITION_IDS),
            "numeric_effect_ids": sum(1 for nid in self.numeric_ids if nid in EFFECT_IDS),
        }

        report["errors"] = self.errors
        report["warnings"] = self.warnings
        report["infos"] = self.infos
        report["valid"] = len(self.errors) == 0

        return report

    def _validate_section(self, section, element_type: str,
                          id_map: Dict[int, str], id_store: Dict[str, int]):
        """Valida uma seção (Conditions ou Effects)."""
        for elem in section.findall(element_type):
            name = elem.get("name", "")
            var_type = elem.get("VarType", "")
            line = 0  # sourceline não disponível no ElementTree padrão

            # Valida VarType
            if var_type and var_type not in VALID_VARTYPES:
                self.warnings.append(
                    f"{element_type} '{name}' (linha {line}): VarType '{var_type}' não é padrão "
                    f"(válidos: {', '.join(sorted(VALID_VARTYPES))})"
                )

            # Valida ID numérico ($$XXXX$$)
            numeric_id = self._extract_numeric_id(name)
            if numeric_id is not None:
                if numeric_id in id_map:
                    expected_name = id_map[numeric_id]
                    if expected_name not in name:
                        self.warnings.append(
                            f"{element_type} '{name}' (linha {line}): ID {numeric_id} "
                            f"esperava '{expected_name}' no nome"
                        )
                else:
                    self.infos.append(
                        f"{element_type} '{name}' (linha {line}): ID numérico {numeric_id} não reconhecido"
                    )
                self.numeric_ids[numeric_id] = name

            # Unicidade de nome
            if name:
                if name in id_store:
                    self.errors.append(
                        f"{element_type} '{name}' (linha {line}): nome duplicado "
                        f"(definido anteriormente na linha {id_store[name]})"
                    )
                id_store[name] = line

            # Valida Params
            self._validate_params(elem, element_type, name, line)

            # Valida Command (para Effects)
            if element_type == "Effect":
                self._validate_command(elem, name, line)

            # Valida Expression (para Conditions)
            if element_type == "Condition":
                self._validate_expression(elem, name, line)

            # Loop (para Conditions)
            loop = elem.get("loop", "")
            loop_parm = elem.get("loopParm", "")
            if loop and not loop_parm:
                self.warnings.append(
                    f"{element_type} '{name}' (linha {line}): loop='{loop}' sem loopParm definido"
                )

    def _validate_params(self, elem, element_type: str, name: str, line: int):
        """Valida parâmetros de um Condition/Effect."""
        for param in elem.findall("Param"):
            pname = param.get("name", "")
            ptype = param.get("VarType", "")
            disp = param.get("dispName", "")
            default = param.text or ""

            if ptype not in VALID_VARTYPES:
                self.warnings.append(
                    f"{element_type} '{name}' -> Param '{pname}' (linha {line}): "
                    f"VarType '{ptype}' inválido"
                )

            # Detecção de Quest Vars em defaults
            if ptype == "long" or ptype == "float":
                try:
                    float(default)
                except ValueError:
                    if default.strip() and not default.startswith("%"):
                        self.quest_vars.add(default.strip())

    def _validate_command(self, elem, name: str, line: int):
        """Valida o elemento Command de um Effect."""
        for cmd in elem.findall("Command"):
            cmd_text = cmd.text or ""
            cmd_loop = cmd.get("loop", "")
            cmd_loop_parm = cmd.get("loopParm", "")

            if self.check_refs and cmd_text.strip():
                # Procura funções XS conhecidas
                xs_calls = XS_FUNCTIONS_PATTERN.findall(cmd_text)
                if not xs_calls:
                    self.warnings.append(
                        f"Effect '{name}' (linha {line}): Command não contém função XS (tr/kb/rm/ai/xs): "
                        f"{cmd_text[:80]}..."
                    )
                else:
                    # Verifica parênteses balanceados
                    open_parens = cmd_text.count("(")
                    close_parens = cmd_text.count(")")
                    if open_parens != close_parens:
                        self.errors.append(
                            f"Effect '{name}' (linha {line}): Command com parênteses desbalanceados "
                            f"({open_parens} abertura, {close_parens} fechamento)"
                        )

            if cmd_loop and not cmd_loop_parm:
                self.warnings.append(
                    f"Effect '{name}' Command (linha {line}): loop='{cmd_loop}' sem loopParm"
                )

    def _validate_expression(self, elem, name: str, line: int):
        """Valida o elemento Expression de um Condition."""
        for expr in elem.findall("Expression"):
            expr_text = expr.text or ""
            if not expr_text.strip():
                self.warnings.append(
                    f"Condition '{name}' (linha {line}): Expression vazia"
                )
                return

            # Verifica operadores XS válidos
            valid_ops = ["==", "!=", ">=", "<=", ">", "<", "&&", "||", "!", "+", "-", "*", "/", "%"]
            has_valid_op = any(op in expr_text for op in valid_ops)
            if not has_valid_op and expr_text.strip() != "true" and expr_text.strip() != "false":
                self.warnings.append(
                    f"Condition '{name}' (linha {line}): Expression sem operador reconhecido: "
                    f"{expr_text[:80]}..."
                )

            # Detecção de Quest Vars
            qv_matches = re.findall(r'trQuestVarGet\(["\']([^"\']+)["\']\)', expr_text)
            for qv in qv_matches:
                self.quest_vars.add(qv)

    def _validate_triggers(self, root):
        """Valida elementos <Trigger> de nível superior (se existirem)."""
        for trigger in root.findall("Trigger"):
            tname = trigger.get("name", "")
            enabled = trigger.get("enabled", "1")
            line = 0

            if tname:
                if tname in self.trigger_names:
                    self.errors.append(
                        f"Trigger '{tname}' (linha {line}): nome duplicado "
                        f"(definido anteriormente na linha {self.trigger_names[tname]})"
                    )
                self.trigger_names[tname] = line

            if enabled not in ("0", "1", "true", "false"):
                self.warnings.append(
                    f"Trigger '{tname or '(sem nome)'}' (linha {line}): enabled='{enabled}' inválido"
                )

    def _check_xs_references(self, root):
        """Verifica referências a funções XS em todos os Commands."""
        xs_funcs = set()
        for cmd in root.iter("Command"):
            text = cmd.text or ""
            for match in XS_FUNCTIONS_PATTERN.finditer(text):
                xs_funcs.add(match.group(0).rstrip("("))

        if xs_funcs:
            self.infos.append(f"Funções XS referenciadas: {', '.join(sorted(xs_funcs))}")

    def _extract_numeric_id(self, name: str) -> Optional[int]:
        """Extrai ID numérico do formato $$XXXX$$."""
        match = re.match(r'\$\$(\d+)\$\$', name)
        if match:
            return int(match.group(1))
        return None


# ============================================================
# CLI
# ============================================================

def main():
    ap = argparse.ArgumentParser(description='Valida triggers do Age of Mythology (XML)')
    ap.add_argument('arquivo', help='Arquivo XML de triggers (ex: typetest.xml)')
    ap.add_argument('--check-refs', action='store_true', help='Verifica referências a funções XS')
    ap.add_argument('--output', '-o', help='Arquivo de saída JSON do relatório')
    ap.add_argument('--verbose', '-v', action='store_true', help='Saída detalhada')
    args = ap.parse_args()

    validator = TriggerValidator(check_refs=args.check_refs, verbose=args.verbose)
    report = validator.validate(Path(args.arquivo))

    print(f"\n=== Relatório de Validação: {report['file']} ===")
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

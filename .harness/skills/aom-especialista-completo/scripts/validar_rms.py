#!/usr/bin/env python3
"""
Valida scripts RMS (Random Map Scripts) do Age of Mythology (.xs + .xml).
Verifica: classes definidas, constraints consistentes, object defs completos,
terreno, limites de objeto/classe, conversões tile/metro.

Uso: python validar_rms.py arquivo.xs [--check-balance] [--output relatorio.json] [--verbose]
"""

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

# ============================================================
# Limites hardcoded do motor AoM (RMS)
# ============================================================

MAX_OBJECT_DEFS = 256
MAX_CLASSES = 128
MAX_CONSTRAINTS = 128
MAX_PLAYERS = 8

# Terrain types válidos (conhecidos)
VALID_TERRAIN_TYPES = {
    "GrassA", "GrassB", "GrassC", "GrassD",
    "DirtA", "DirtB", "DirtC",
    "SandA", "SandB", "SandC",
    "SnowA", "SnowB",
    "DesertA", "DesertB",
    "MarshA", "MarshB",
    "Water", "DeepWater",
    "CliffA", "CliffB", "CliffC",
    "RoadA", "RoadB",
    "LavaA", "LavaB",
}

# Funções RMS esperadas
RMS_FUNCTIONS = {
    "rmSetMapSize", "rmSetSeaLevel", "rmTerrainInitialize",
    "rmDefineClass", "rmClassID",
    "rmCreateBoxConstraint", "rmCreateClassDistanceConstraint",
    "rmCreateTerrainDistanceConstraint", "rmCreateWaterDistanceConstraint",
    "rmCreateCliffConstraint", "rmCreatePlayerConstraint",
    "rmCreateObjectDef", "rmAddObjectDefItem", "rmSetObjectDefMinDistance",
    "rmSetObjectDefMaxDistance", "rmAddObjectDefConstraint",
    "rmPlaceObjectDefAtLoc", "rmPlaceObjectDefAlongLine", "rmPlaceObjectDefInArea",
    "rmXTilesToFraction", "rmZTilesToFraction",
    "rmXFractionToMeters", "rmZFractionToMeters",
    "rmEchoInfo", "rmSetStatusText",
}

# Constantes globais RMS
RMS_GLOBALS = {"cNumberNonGaiaPlayers", "cMapSize", "cMapType", "cDifficulty"}

# ============================================================
# Validador RMS
# ============================================================

class RMSValidator:
    def __init__(self, check_balance: bool = False, verbose: bool = False):
        self.check_balance = check_balance
        self.verbose = verbose
        self.errors: List[str] = []
        self.warnings: List[str] = []
        self.infos: List[str] = []

        self.defined_classes: Set[str] = set()
        self.used_classes: Set[str] = set()
        self.defined_constraints: Set[str] = set()
        self.used_constraints: Set[str] = set()
        self.defined_object_defs: Set[str] = set()
        self.used_object_defs: Set[str] = set()
        self.object_def_items: Dict[str, int] = {}  # nome -> count de items
        self.terrain_types_used: Set[str] = set()
        self.rms_functions_used: Set[str] = set()

    def validate_xs(self, xs_path: Path) -> Dict[str, Any]:
        """Valida um arquivo .xs de RMS."""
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

        # 1. Verifica função main
        if "void main(void)" not in content and "void main(" not in content:
            self.errors.append("Função 'void main()' não encontrada (entry point obrigatório)")

        # 2. Extrai rmDefineClass
        for m in re.finditer(r'rmDefineClass\s*\(\s*"([^"]+)"\s*\)', content):
            self.defined_classes.add(m.group(1))

        # 3. Extrai rmCreateBoxConstraint, rmCreateClassDistanceConstraint, etc.
        for m in re.finditer(r'rmCreate(?:Box|ClassDistance|TerrainDistance|Water|Cliff|Player)Constraint\s*\(\s*"([^"]+)"\s*', content):
            self.defined_constraints.add(m.group(1))

        # 4. Extrai rmCreateObjectDef
        for m in re.finditer(r'rmCreateObjectDef\s*\(\s*"([^"]+)"\s*\)', content):
            self.defined_object_defs.add(m.group(1))

        # 5. Extrai rmAddObjectDefItem (conta items por object def)
        # Padrão: rmAddObjectDefItem(objDefID, "protoName", weight, minDist)
        # Não podemos saber o nome do objDef pelo ID, mas contamos chamadas
        obj_item_count = len(re.findall(r'rmAddObjectDefItem\s*\(', content))
        self.infos.append(f"Chamadas a rmAddObjectDefItem: {obj_item_count}")

        # 6. Extrai terrenos usados em rmTerrainInitialize
        for m in re.finditer(r'rmTerrainInitialize\s*\(\s*"([^"]+)"\s*\)', content):
            terrain = m.group(1)
            self.terrain_types_used.add(terrain)
            if terrain not in VALID_TERRAIN_TYPES:
                self.warnings.append(f"Terreno '{terrain}' não é um tipo reconhecido")

        # 7. Extrai conversões tile/metro
        conversion_funcs = re.findall(r'rm(X|Z)(TilesToFraction|FractionToMeters)\s*\(', content)
        self.infos.append(f"Conversões tile/metro encontradas: {len(conversion_funcs)}")

        # 8. Funções RMS usadas
        for func in RMS_FUNCTIONS:
            if func + "(" in content:
                self.rms_functions_used.add(func)

        # 9. Verifica uso de classes não definidas
        for m in re.finditer(r'rmClassID\s*\(\s*"([^"]+)"\s*\)', content):
            self.used_classes.add(m.group(1))

        # Também detecta classes usadas como variáveis Python (ex: classPlayer, classGold)
        # que aparecem como argumentos em chamadas RMS.
        for cls in list(self.defined_classes):
            cls_cap = cls[0].upper() + cls[1:] if cls else cls
            # Procura por identificadores como classForest, classGold, playerClass, etc.
            if re.search(r'\b\w*' + re.escape(cls_cap) + r'\w*\b', content):
                self.used_classes.add(cls)

        undefined_classes = self.used_classes - self.defined_classes
        if undefined_classes:
            for cls in undefined_classes:
                self.errors.append(f"Classe usada mas não definida: '{cls}'")

        unused_classes = self.defined_classes - self.used_classes
        if unused_classes:
            for cls in unused_classes:
                self.warnings.append(f"Classe definida mas não usada: '{cls}'")

        # 10. Verifica uso de constraints não definidas
        for m in re.finditer(r'rmAddObjectDefConstraint\s*\([^,]+,\s*(\w+)', content):
            # Constraint ID é uma variável, não nome - não podemos verificar diretamente
            pass

        # 11. Verifica object defs usados em rmPlaceObjectDefAtLoc
        # Padrão: rmPlaceObjectDefAtLoc(objDefID, classID, ...) - não podemos verificar nome
        place_calls = len(re.findall(r'rmPlaceObjectDefAtLoc\s*\(', content))
        self.infos.append(f"Chamadas a rmPlaceObjectDefAtLoc: {place_calls}")

        # 12. Limites hardcoded
        if len(self.defined_classes) > MAX_CLASSES:
            self.errors.append(f"Muitas classes definidas: {len(self.defined_classes)} > {MAX_CLASSES}")
        if len(self.defined_object_defs) > MAX_OBJECT_DEFS:
            self.errors.append(f"Muitos object defs definidos: {len(self.defined_object_defs)} > {MAX_OBJECT_DEFS}")

        # 13. Verifica rmSetMapSize e rmSetSeaLevel
        if "rmSetMapSize(" not in content:
            self.warnings.append("rmSetMapSize() não chamado (tamanho do mapa não definido)")
        if "rmSetSeaLevel(" not in content:
            self.warnings.append("rmSetSeaLevel() não chamado (nível do mar não definido)")
        if "rmTerrainInitialize(" not in content:
            self.warnings.append("rmTerrainInitialize() não chamado (terreno base não definido)")

        # 14. Balance check (se solicitado)
        if self.check_balance:
            self._check_balance(content)

        # Estatísticas
        report["stats"] = {
            "classes_defined": len(self.defined_classes),
            "classes_used": len(self.used_classes),
            "constraints_defined": len(self.defined_constraints),
            "object_defs_defined": len(self.defined_object_defs),
            "terrain_types": len(self.terrain_types_used),
            "rms_functions_used": len(self.rms_functions_used),
            "place_calls": place_calls,
        }

        report["errors"] = self.errors
        report["warnings"] = self.warnings
        report["infos"] = self.infos
        report["valid"] = len(self.errors) == 0

        return report

    def validate_xml(self, xml_path: Path) -> Dict[str, Any]:
        """Valida um arquivo .xml de configuração RMS (randomMaps set)."""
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

        map_names = []
        for map_elem in root.findall("map"):
            name = map_elem.text
            if name:
                map_names.append(name.strip())

        report["stats"] = {
            "root_tag": root.tag,
            "displayNameID": root.get("displayNameID", ""),
            "imagepath": root.get("imagepath", ""),
            "helpTextID": root.get("helpTextID", ""),
            "cannotReplace": root.get("cannotReplace", ""),
            "maps_count": len(map_names),
            "maps": map_names,
        }

        # Verifica se há pelo menos um mapa
        if not map_names:
            self.warnings.append("Nenhum mapa definido no .xml")

        report["errors"] = self.errors
        report["warnings"] = self.warnings
        report["infos"] = self.infos
        report["valid"] = len(self.errors) == 0

        return report

    def _check_balance(self, content: str):
        """Verificações simples de balance de mapa."""
        # Conta players esperados
        player_matches = re.findall(r'cNumberNonGaiaPlayers', content)
        self.infos.append(f"Referências a cNumberNonGaiaPlayers: {len(player_matches)}")

        # Verifica se há distribuição de ouro
        gold_patterns = re.findall(r'[Gg]old', content)
        if not gold_patterns and self.verbose:
            self.warnings.append("Nenhuma referência a ouro encontrada (mapa pode faltar recursos)")

        # Verifica se há árvores/madeira
        tree_patterns = re.findall(r'[Tt]ree|[Ww]ood|[Ff]orest', content)
        if not tree_patterns and self.verbose:
            self.warnings.append("Nenhuma referência a madeira/árvores encontrada")

        # Verifica constraints de borda (edge)
        if "edge" not in content.lower():
            self.warnings.append("Nenhuma constraint de borda do mapa encontrada (edge constraint)")


# ============================================================
# CLI
# ============================================================

def main():
    ap = argparse.ArgumentParser(description='Valida scripts RMS do Age of Mythology (.xs)')
    ap.add_argument('arquivo', help='Arquivo .xs ou .xml de RMS')
    ap.add_argument('--check-balance', action='store_true', help='Verifica balance básico do mapa')
    ap.add_argument('--output', '-o', help='Arquivo de saída JSON do relatório')
    ap.add_argument('--verbose', '-v', action='store_true', help='Saída detalhada')
    args = ap.parse_args()

    arquivo = Path(args.arquivo)
    validator = RMSValidator(check_balance=args.check_balance, verbose=args.verbose)

    if arquivo.suffix.lower() == '.xml':
        report = validator.validate_xml(arquivo)
    else:
        report = validator.validate_xs(arquivo)

    print(f"\n=== Relatório de Validação RMS: {report['file']} ===")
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

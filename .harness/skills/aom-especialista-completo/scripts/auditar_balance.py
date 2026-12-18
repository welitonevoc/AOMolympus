#!/usr/bin/env python3
"""
Audita balance de unidades entre civilizações a partir de protox JSON.
Detecta outliers, sugere patches e compara stats.

Uso: python auditar_balance.py protox.json [--civ Greek] [--format json|md|summary] [--output saida.md]
"""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional

# Estatísticas de referência (valores típicos para comparação)
REFERENCE_STATS = {
    "Villager": {"hp": 50, "speed": 4.8, "cost_food": 50, "pop": 1},
    "Hoplite": {"hp": 110, "speed": 4.0, "cost_food": 55, "cost_gold": 15, "pop": 1},
    "Toxotes": {"hp": 75, "speed": 4.8, "cost_food": 50, "cost_gold": 15, "pop": 1},
    "Priest": {"hp": 60, "speed": 4.8, "cost_food": 50, "cost_gold": 20, "pop": 1},
}

CULTURE_NAMES = {0: "Greek", 1: "Egyptian", 2: "Norse", 3: "Atlantean", 4: "Chinese"}

def load_protox_json(path: Path) -> List[Dict[str, Any]]:
    """Carrega protox JSON."""
    try:
        with open(path, 'r', encoding='utf-8') as f:
            return json.load(f)
    except Exception as e:
        print(f"Erro ao carregar JSON: {e}", file=sys.stderr)
        sys.exit(1)


def extract_cost(rec: Dict[str, Any]) -> Dict[str, float]:
    """Extrai custos de um registro (se cost for array)."""
    costs = {"food": 0, "wood": 0, "gold": 0, "favor": 0}
    cost_data = rec.get("cost", [])
    if isinstance(cost_data, list):
        for entry in cost_data:
            if isinstance(entry, dict):
                res_type = str(entry.get("resourcetype", "")).lower()
                value = entry.get("value1", 0)
                if res_type in ("food", "0"):
                    costs["food"] = float(value)
                elif res_type in ("wood", "1"):
                    costs["wood"] = float(value)
                elif res_type in ("gold", "2"):
                    costs["gold"] = float(value)
                elif res_type in ("favor", "3"):
                    costs["favor"] = float(value)
    elif isinstance(cost_data, dict):
        # Formato simplificado
        costs["food"] = float(cost_data.get("food", 0))
        costs["wood"] = float(cost_data.get("wood", 0))
        costs["gold"] = float(cost_data.get("gold", 0))
        costs["favor"] = float(cost_data.get("favor", 0))
    return costs


def analyze_units(records: List[Dict[str, Any]], culture: Optional[int] = None) -> Dict[str, Any]:
    """Analisa balance de unidades."""
    # Filtra por cultura se especificado
    if culture is not None:
        records = [r for r in records if r.get("allowedculture") == culture]

    units = []
    buildings = []
    heroes = []

    for rec in records:
        utype = str(rec.get("unittype", "")).lower()
        name = str(rec.get("editornameid", rec.get("displaynameid", "?")))
        dbid = rec.get("dbid", 0)
        hp = float(rec.get("maxhitpoints", 0))
        speed = float(rec.get("maxvelocity", 0))
        costs = extract_cost(rec)
        total_cost = costs["food"] + costs["wood"] + costs["gold"] + costs["favor"]
        pop = int(rec.get("populationcount", 0))
        cult = rec.get("allowedculture", -1)

        entry = {
            "dbid": dbid,
            "name": name,
            "type": utype,
            "culture": CULTURE_NAMES.get(cult, f"Unknown({cult})"),
            "hp": hp,
            "speed": speed,
            "cost_food": costs["food"],
            "cost_wood": costs["wood"],
            "cost_gold": costs["gold"],
            "cost_favor": costs["favor"],
            "total_cost": total_cost,
            "pop": pop,
        }

        if "building" in utype:
            buildings.append(entry)
        elif "hero" in utype or "titan" in utype:
            heroes.append(entry)
        else:
            units.append(entry)

    # Detecta outliers (HP fora de 1.5x IQR)
    outliers = []
    hp_values = [u["hp"] for u in units if u["hp"] > 0]
    if hp_values:
        hp_values.sort()
        q1 = hp_values[len(hp_values) // 4]
        q3 = hp_values[3 * len(hp_values) // 4]
        iqr = q3 - q1
        lower = q1 - 1.5 * iqr
        upper = q3 + 1.5 * iqr

        for u in units:
            if u["hp"] < lower or u["hp"] > upper:
                outliers.append({
                    "unit": u["name"],
                    "dbid": u["dbid"],
                    "hp": u["hp"],
                    "issue": "HP outlier" if u["hp"] > upper else "HP muito baixa",
                    "severity": "high" if (u["hp"] > upper * 1.5 or u["hp"] < lower * 0.5) else "medium",
                })

    # Calcula custo efetivo por HP (para unidades de combate)
    combat_units = [u for u in units if u["hp"] > 50 and u["total_cost"] > 0]
    cost_per_hp = []
    for u in combat_units:
        ratio = u["total_cost"] / u["hp"] if u["hp"] > 0 else 0
        cost_per_hp.append({**u, "cost_per_hp": ratio})

    cost_per_hp.sort(key=lambda x: x["cost_per_hp"])

    return {
        "culture": CULTURE_NAMES.get(culture, "Todas"),
        "total_units": len(units),
        "total_buildings": len(buildings),
        "total_heroes": len(heroes),
        "outliers": outliers,
        "cheapest_per_hp": cost_per_hp[:5],
        "most_expensive_per_hp": cost_per_hp[-5:],
        "units": units[:20],  # Amostra
    }


def generate_report(analysis: Dict[str, Any], format: str = "summary") -> str:
    """Gera relatório de balance."""
    if format == "json":
        return json.dumps(analysis, indent=2, ensure_ascii=False)

    lines = []
    lines.append(f"# Auditoria de Balance — {analysis['culture']}")
    lines.append("")
    lines.append(f"## Resumo")
    lines.append(f"- Unidades: {analysis['total_units']}")
    lines.append(f"- Edifícios: {analysis['total_buildings']}")
    lines.append(f"- Heróis: {analysis['total_heroes']}")
    lines.append(f"- Outliers detectados: {len(analysis['outliers'])}")
    lines.append("")

    if analysis["outliers"]:
        lines.append("## ⚠️ Outliers de HP")
        lines.append("")
        for o in analysis["outliers"]:
            lines.append(f"- **{o['unit']}** (DBID {o['dbid']}): HP {o['hp']} — {o['issue']} (severidade: {o['severity']})")
        lines.append("")

    lines.append("## 💰 Mais Baratos por HP (melhor custo-benefício)")
    lines.append("")
    for u in analysis["cheapest_per_hp"]:
        lines.append(f"- {u['name']}: {u['total_cost']:.0f} recursos / {u['hp']:.0f} HP = {u['cost_per_hp']:.2f} res/HP")
    lines.append("")

    lines.append("## 💸 Mais Caros por HP (pior custo-benefício)")
    lines.append("")
    for u in analysis["most_expensive_per_hp"]:
        lines.append(f"- {u['name']}: {u['total_cost']:.0f} recursos / {u['hp']:.0f} HP = {u['cost_per_hp']:.2f} res/HP")
    lines.append("")

    lines.append("## 📋 Amostra de Unidades")
    lines.append("")
    lines.append("| Nome | Cultura | HP | Speed | Custo Total | Pop |")
    lines.append("|------|---------|----|-------|-------------|-----|")
    for u in analysis["units"]:
        lines.append(f"| {u['name']} | {u['culture']} | {u['hp']:.0f} | {u['speed']:.1f} | {u['total_cost']:.0f} | {u['pop']} |")

    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser(description='Audita balance de unidades AoM')
    ap.add_argument('arquivo', help='Arquivo protox JSON (saída de inspecionar_protox.py)')
    ap.add_argument('--civ', '-c', type=int, choices=[0,1,2,3,4], help='Filtrar por cultura')
    ap.add_argument('--format', '-f', choices=['json','md','summary'], default='summary', help='Formato de saída')
    ap.add_argument('--output', '-o', help='Arquivo de saída')
    args = ap.parse_args()

    records = load_protox_json(Path(args.arquivo))
    analysis = analyze_units(records, culture=args.civ)
    output = generate_report(analysis, format=args.format)

    if args.output:
        Path(args.output).write_text(output, encoding="utf-8")
        print(f"Relatório salvo em: {args.output}")
    else:
        print(output)

    # Exit code: 2 se há outliers críticos
    critical = [o for o in analysis["outliers"] if o["severity"] == "high"]
    sys.exit(2 if critical else 0)


if __name__ == '__main__':
    main()

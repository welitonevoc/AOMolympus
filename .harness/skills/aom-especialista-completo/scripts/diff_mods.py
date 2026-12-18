#!/usr/bin/env python3
"""
Diff entre dois arquivos protox/techtree JSON (base vs mod).
Detecta adições, remoções e mudanças de valores.

Uso: python diff_mods.py base.json mod.json [--output diff.md] [--format md|json]
"""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional

def load_json(path: Path) -> List[Dict[str, Any]]:
    """Carrega arquivo JSON."""
    try:
        with open(path, 'r', encoding='utf-8') as f:
            data = json.load(f)
        if isinstance(data, list):
            return data
        elif isinstance(data, dict) and "records" in data:
            return data["records"]
        else:
            return [data]
    except Exception as e:
        print(f"Erro ao carregar {path}: {e}", file=sys.stderr)
        sys.exit(1)


def index_by_dbid(records: List[Dict[str, Any]]) -> Dict[int, Dict[str, Any]]:
    """Indexa registros por dbid."""
    indexed = {}
    for rec in records:
        dbid = rec.get("dbid")
        if dbid is not None:
            indexed[int(dbid)] = rec
    return indexed


def diff_records(base: Dict[str, Any], mod: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Compara dois registros e retorna lista de mudanças."""
    changes = []
    all_keys = set(base.keys()) | set(mod.keys())

    for key in all_keys:
        if key.startswith("_"):
            continue
        base_val = base.get(key)
        mod_val = mod.get(key)

        if key not in base:
            changes.append({
                "field": key,
                "change_type": "added",
                "old_value": None,
                "new_value": mod_val,
            })
        elif key not in mod:
            changes.append({
                "field": key,
                "change_type": "removed",
                "old_value": base_val,
                "new_value": None,
            })
        elif base_val != mod_val:
            changes.append({
                "field": key,
                "change_type": "modified",
                "old_value": base_val,
                "new_value": mod_val,
            })

    return changes


def diff_protox(base_path: Path, mod_path: Path) -> Dict[str, Any]:
    """Faz diff entre dois protox JSON."""
    base_records = load_json(base_path)
    mod_records = load_json(mod_path)

    base_indexed = index_by_dbid(base_records)
    mod_indexed = index_by_dbid(mod_records)

    base_dbids = set(base_indexed.keys())
    mod_dbids = set(mod_indexed.keys())

    added_dbids = mod_dbids - base_dbids
    removed_dbids = base_dbids - mod_dbids
    common_dbids = base_dbids & mod_dbids

    added = []
    removed = []
    modified = []

    for dbid in sorted(added_dbids):
        added.append({
            "dbid": dbid,
            "record": mod_indexed[dbid],
        })

    for dbid in sorted(removed_dbids):
        removed.append({
            "dbid": dbid,
            "record": base_indexed[dbid],
        })

    for dbid in sorted(common_dbids):
        changes = diff_records(base_indexed[dbid], mod_indexed[dbid])
        if changes:
            modified.append({
                "dbid": dbid,
                "name": base_indexed[dbid].get("editornameid", base_indexed[dbid].get("displaynameid", "?")),
                "changes": changes,
            })

    return {
        "base_file": str(base_path),
        "mod_file": str(mod_path),
        "base_count": len(base_records),
        "mod_count": len(mod_records),
        "added_count": len(added),
        "removed_count": len(removed),
        "modified_count": len(modified),
        "added": added,
        "removed": removed,
        "modified": modified,
    }


def format_md(diff: Dict[str, Any]) -> str:
    """Formata diff como Markdown."""
    lines = []
    lines.append("# Diff Protox/Techtree (Base vs Mod)")
    lines.append("")
    lines.append(f"- Base: `{diff['base_file']}` ({diff['base_count']} registros)")
    lines.append(f"- Mod: `{diff['mod_file']}` ({diff['mod_count']} registros)")
    lines.append(f"- Adicionados: {diff['added_count']}")
    lines.append(f"- Removidos: {diff['removed_count']}")
    lines.append(f"- Modificados: {diff['modified_count']}")
    lines.append("")

    if diff["added"]:
        lines.append("## ➕ Adicionados")
        lines.append("")
        for item in diff["added"]:
            rec = item["record"]
            name = rec.get("editornameid", rec.get("displaynameid", "?"))
            lines.append(f"- DBID {item['dbid']}: {name}")
        lines.append("")

    if diff["removed"]:
        lines.append("## ➖ Removidos")
        lines.append("")
        for item in diff["removed"]:
            rec = item["record"]
            name = rec.get("editornameid", rec.get("displaynameid", "?"))
            lines.append(f"- DBID {item['dbid']}: {name}")
        lines.append("")

    if diff["modified"]:
        lines.append("## 🔄 Modificados")
        lines.append("")
        for item in diff["modified"]:
            lines.append(f"### DBID {item['dbid']}: {item['name']}")
            lines.append("")
            for change in item["changes"]:
                old = change["old_value"]
                new = change["new_value"]
                if change["change_type"] == "modified":
                    lines.append(f"- `{change['field']}`: `{old}` → `{new}`")
                elif change["change_type"] == "added":
                    lines.append(f"- `{change['field']}`: (ausente) → `{new}`")
                elif change["change_type"] == "removed":
                    lines.append(f"- `{change['field']}`: `{old}` → (ausente)")
            lines.append("")

    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser(description='Diff entre protox/techtree JSON (base vs mod)')
    ap.add_argument('base', help='Arquivo JSON base')
    ap.add_argument('mod', help='Arquivo JSON modificado')
    ap.add_argument('--output', '-o', help='Arquivo de saída')
    ap.add_argument('--format', '-f', choices=['md', 'json'], default='md', help='Formato de saída')
    args = ap.parse_args()

    diff = diff_protox(Path(args.base), Path(args.mod))

    if args.format == 'json':
        output = json.dumps(diff, indent=2, ensure_ascii=False, default=str)
    else:
        output = format_md(diff)

    if args.output:
        Path(args.output).write_text(output, encoding="utf-8")
        print(f"Diff salvo em: {args.output}")
    else:
        print(output)

    # Exit code: 2 se há mudanças (útil para CI)
    total_changes = diff["added_count"] + diff["removed_count"] + diff["modified_count"]
    sys.exit(2 if total_changes > 0 else 0)


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""Rotula itens do catalogo manualmente (fica em catalog_overrides.json).
  catalog_label.py "textures/hero greek heracles.ddt" --gender male --tag face --tag greek --label "Heracles rosto" --note "barba castanha"
Depois rode build_catalog.py de novo para aplicar."""
import argparse, json, os
DEFAULT = ".harness/skills/modelagem-aom/references/catalogo/catalog_overrides.json"
ap = argparse.ArgumentParser()
ap.add_argument("id"); ap.add_argument("--file", default=DEFAULT)
ap.add_argument("--gender", choices=["male", "female"])
ap.add_argument("--tag", action="append", default=[])
ap.add_argument("--label"); ap.add_argument("--note")
a = ap.parse_args()
d = json.load(open(a.file, encoding="utf-8")) if os.path.exists(a.file) else {}
o = d.setdefault(a.id, {})
if a.gender: o["gender"] = a.gender
if a.tag: o["tags"] = sorted(set(o.get("tags", [])) | set(a.tag))
if a.label: o["label"] = a.label
if a.note: o["notes"] = a.note
os.makedirs(os.path.dirname(a.file), exist_ok=True)
json.dump(d, open(a.file, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("rotulado:", a.id, o)

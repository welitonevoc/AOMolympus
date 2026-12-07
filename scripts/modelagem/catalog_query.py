#!/usr/bin/env python3
"""Busca no catalogo. Titans (*2) ja prevalece. Exemplos:
  catalog_query.py --system textures --tag hero --tag greek
  catalog_query.py --system anim --text titan --limit 10
  catalog_query.py --system textures --gender male --text hero
  catalog_query.py --related "anim/hero greek heracles_anim.txt"
"""
import argparse, json, os

DEFAULT = ".harness/skills/modelagem-aom/references/catalogo/catalog.json"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--catalog", default=DEFAULT)
    ap.add_argument("--system"); ap.add_argument("--ext")
    ap.add_argument("--tag", action="append", default=[])
    ap.add_argument("--text", action="append", default=[], help="token no nome (AND)")
    ap.add_argument("--gender", choices=["male", "female"])
    ap.add_argument("--origin", choices=["base", "titans"])
    ap.add_argument("--related")
    ap.add_argument("--limit", type=int, default=15)
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    if not os.path.exists(a.catalog):
        raise SystemExit("Catalogo nao existe. Rode scripts/modelagem/build_catalog.py primeiro.")
    data = json.load(open(a.catalog, encoding="utf-8"))["entries"]
    byid = {e["id"]: e for e in data}
    if a.related:
        e = byid.get(a.related)
        res = [byid[i] for i in (e or {}).get("related_textures", []) if i in byid]
    else:
        res = data
        if a.system: res = [e for e in res if e["system"] == a.system]
        if a.ext: res = [e for e in res if e["ext"] == a.ext.lower().lstrip(".") or e["ext"] == "." + a.ext.lower().lstrip(".")]
        if a.origin: res = [e for e in res if e["origin"] == a.origin]
        if a.gender: res = [e for e in res if e.get("gender") == a.gender]
        for t in a.tag: res = [e for e in res if t in e["tags"]]
        for t in a.text: res = [e for e in res if any(t.lower() in k for k in e["tokens"])]
    res = res[: a.limit]
    if a.json:
        print(json.dumps(res, ensure_ascii=False, indent=1)); return
    print(f"{len(res)} resultado(s) (limite {a.limit})")
    for e in res:
        extra = ", ".join(e.get("animations", [])) if "animations" in e else (
            f'{e["w"]}x{e["h"]}' if "w" in e else "")
        print(f'- {e["id"]} [{e["origin"]}] tags={",".join(e["tags"])} '
              f'genero={e.get("gender") or "?"} {extra}')

if __name__ == "__main__":
    main()

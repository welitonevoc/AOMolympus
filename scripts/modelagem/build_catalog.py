#!/usr/bin/env python3
"""Cataloga /sdcard/age of mythology olympus/Extraido (somente leitura) em catalog.json + .md por sistema.

- Pastas terminadas em 2 (The Titans) prevalecem sobre as base.
- Só biblioteca padrão (roda no Termux).
- Rotulos manuais ficam em catalog_overrides.json e sao preservados entre execucoes.

Uso:
  python3 scripts/modelagem/build_catalog.py \
      --root "/sdcard/age of mythology olympus/Extraido" \
      --out .harness/skills/modelagem-aom/references/catalogo \
      --anim-md .harness/skills/modelagem-aom/references/catalogo_animacoes_aom.md
"""
import argparse, json, os, re, struct, sys, datetime

SYSTEMS = ["anim", "data", "godpowers", "textures", "sounds",
           "scenarios", "gamesettings", "ppdata"]

CIV = {"greek", "egyptian", "norse", "atlantean", "chinese", "mythic", "myth"}
KIND = {"hero", "god", "titan", "villager", "soldier", "building", "temple",
        "monster", "myth", "animal", "effect"}
PART = {"face", "head", "hair", "beard", "helmet", "armor", "armour", "shield",
        "cape", "cloak", "skirt", "body", "weapon", "sword", "spear", "axe",
        "bow", "staff", "crown", "wing", "wings"}
GENDER = {"male": "male", "man": "male", "woman": "female", "female": "female",
          "girl": "female", "boy": "male"}
VOCAB = CIV | KIND | PART | set(GENDER)


def tokens(stem):
    s = re.sub(r"([a-z])([A-Z])", r"\1 \2", stem)
    return [t for t in re.split(r"[^a-zA-Z0-9]+", s.lower()) if t]


def image_info(path):
    """Largura/altura/formato quando possivel (best-effort)."""
    try:
        with open(path, "rb") as f:
            h = f.read(32)
        ext = os.path.splitext(path)[1].lower()
        if h[:8] == b"\x89PNG\r\n\x1a\n":
            w, hh = struct.unpack(">II", h[16:24]); return {"w": w, "h": hh, "fmt": "png"}
        if h[:4] == b"DDS ":
            hh, w = struct.unpack("<II", h[12:20]); return {"w": w, "h": hh, "fmt": "dds"}
        if h[:3] == b"RTS":  # DDT do AoM: formato NAO verificado, so informativo
            w, hh = struct.unpack("<II", h[8:16])
            if 1 <= w <= 8192 and 1 <= hh <= 8192:
                return {"w": w, "h": hh, "fmt": "ddt?"}
        if ext == ".tga" and len(h) >= 16:
            w, hh = struct.unpack("<HH", h[12:16]); return {"w": w, "h": hh, "fmt": "tga"}
    except Exception:
        pass
    return {}


def parse_anim_md(path):
    """Le catalogo_animacoes_aom.md -> {nome_anim.txt: [animacoes]}"""
    out = {}
    if not path or not os.path.exists(path):
        return out
    for line in open(path, encoding="utf-8"):
        m = re.match(r"\|\s*`(.+?_anim\.txt)`\s*\|\s*(.*?)\s*\|", line)
        if m:
            out[m.group(1).lower()] = [a.strip() for a in m.group(2).split(",") if a.strip()]
    return out


FORMAT_DIRS = ["png", "ddt", "bti", "xml", "xmb", "string"]  # ordem de preferencia


def find_dir(parent, name):
    """Acha subpasta sem diferenciar maiusculas (Android/Linux podem divergir)."""
    try:
        for d in os.listdir(parent):
            p = os.path.join(parent, d)
            if d.lower() == name.lower() and os.path.isdir(p):
                return p
    except OSError:
        pass
    return None


def resolve_root(root):
    if os.path.isdir(root):
        return root
    parent, base = os.path.split(root.rstrip("/"))
    return find_dir(parent, base) if parent else None


def scan(root):
    """Textures: agrupa png/ddt/bti/xml/xmb/String do mesmo nome em UM item.
    Demais sistemas: um item por arquivo. Pastas *2 (Titans) prevalecem."""
    entries = {}
    for system in SYSTEMS:
        for folder, origin in ((system, "base"), (system + "2", "titans")):
            base = find_dir(root, folder)
            if not base:
                continue
            for dp, _, files in os.walk(base):
                for fn in files:
                    full = os.path.join(dp, fn)
                    rel_in = os.path.relpath(full, base)
                    parts = rel_in.replace("\\", "/").split("/")
                    stem, ext = os.path.splitext(fn)
                    relpath = os.path.relpath(full, root).replace("\\", "/")
                    if system == "textures":
                        fmt = parts[0].lower() if parts[0].lower() in FORMAT_DIRS and len(parts) > 1 else ext.lower().lstrip(".")
                        logical = "/".join(parts[1:] if (parts[0].lower() in FORMAT_DIRS and len(parts) > 1) else parts)
                        logical = os.path.splitext(logical)[0]
                        key = (system, logical.lower())
                        e = entries.get(key)
                        if e is None:
                            e = {"id": f"textures/{logical}", "system": system, "name": os.path.basename(logical),
                                 "size": 0, "files": {}, "overrides_base": False}
                            entries[key] = e
                        if origin == "titans" and fmt in e["files"]:
                            e["overrides_base"] = True
                        e["files"][fmt] = {"path": relpath, "origin": origin, "size": os.path.getsize(full)}
                        continue
                    key = (system, rel_in.lower())
                    entries[key] = {
                        "id": f"{system}/{rel_in}".replace("\\", "/"), "system": system, "name": stem,
                        "ext": ext.lower(), "size": os.path.getsize(full), "path": relpath,
                        "origin": origin, "overrides_base": key in entries and origin == "titans"}
    out = list(entries.values())
    for e in out:
        if e["system"] == "textures":
            pref = next((f for f in FORMAT_DIRS if f in e["files"]), next(iter(e["files"])))
            e["formats"] = sorted(e["files"])
            e["path"] = e["files"][pref]["path"]
            e["ext"] = "." + pref
            e["origin"] = e["files"][pref]["origin"]
            e["size"] = e["files"][pref]["size"]
    return out


def enrich(entries, anim_map, overrides):
    for e in entries:
        tk = tokens(e["name"])
        e["tokens"] = tk
        tags = sorted({t for t in tk if t in VOCAB})
        gender = next((GENDER[t] for t in tk if t in GENDER), None)
        if e["system"] == "textures":
            e.update(image_info(os.path.join(ROOT, e["path"])))
        if e["system"] == "anim":
            a = anim_map.get(os.path.basename(e["path"]).lower())
            if a is not None:
                e["animations"] = a
        o = overrides.get(e["id"], {})
        if "tags" in o:
            tags = sorted(set(tags) | set(o["tags"]))
        gender = o.get("gender", gender)
        e["tags"] = tags
        e["gender"] = gender
        e["label"] = o.get("label")
        e["notes"] = o.get("notes")
        e["curated"] = bool(o)
    # relacao textura <-> unidade (por tokens do nome da unidade)
    tex = [e for e in entries if e["system"] == "textures"]
    for e in entries:
        if e["system"] != "anim":
            continue
        unit = [t for t in e["tokens"] if t != "anim"]
        if not unit:
            continue
        e["related_textures"] = [t["id"] for t in tex if all(u in t["tokens"] for u in unit)][:20]


def write_md(entries, out):
    by = {}
    for e in entries:
        by.setdefault(e["system"], []).append(e)
    for system, lst in by.items():
        lst.sort(key=lambda x: x["name"].lower())
        with open(os.path.join(out, f"{system}.md"), "w", encoding="utf-8") as f:
            f.write(f"# Catalogo: {system}\n\n> Gerado em {datetime.date.today()}. "
                    f"`*2` prevalece. {len(lst)} itens.\n\n")
            f.write("| id | origem | tags | genero | extra |\n|---|---|---|---|---|\n")
            for e in lst:
                extra = ""
                if "animations" in e:
                    extra = ", ".join(e["animations"])
                elif "w" in e:
                    extra = f'{e["w"]}x{e["h"]} ' + "/".join(e.get("formats", []))
                elif e.get("formats"):
                    extra = "/".join(e["formats"])
                f.write(f'| `{e["id"]}` | {e["origin"]} | {", ".join(e["tags"])} | '
                        f'{e["gender"] or ""} | {extra} |\n')


def main():
    global ROOT
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default="/sdcard/age of mythology olympus/Extraido")
    ap.add_argument("--out", default=".harness/skills/modelagem-aom/references/catalogo")
    ap.add_argument("--anim-md", default=None)
    a = ap.parse_args()
    r = resolve_root(a.root)
    ROOT = r or a.root
    a.root = ROOT
    if not r:
        print(f"ERRO: {a.root} nao existe. Pare e avise o CEO.", file=sys.stderr); sys.exit(1)
    os.makedirs(a.out, exist_ok=True)
    ov_path = os.path.join(a.out, "catalog_overrides.json")
    overrides = json.load(open(ov_path, encoding="utf-8")) if os.path.exists(ov_path) else {}
    entries = scan(a.root)
    enrich(entries, parse_anim_md(a.anim_md), overrides)
    with open(os.path.join(a.out, "catalog.json"), "w", encoding="utf-8") as f:
        json.dump({"root": a.root, "generated": str(datetime.date.today()),
                   "count": len(entries), "entries": entries}, f, ensure_ascii=False)
    if not os.path.exists(ov_path):
        json.dump({}, open(ov_path, "w", encoding="utf-8"))
    write_md(entries, a.out)
    n = {}
    for e in entries: n[e["system"]] = n.get(e["system"], 0) + 1
    print(f"OK: {len(entries)} itens -> {a.out}\n" + "\n".join(f"  {k}: {v}" for k, v in sorted(n.items())))


if __name__ == "__main__":
    main()

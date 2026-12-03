#!/usr/bin/env python3
"""Validador do Age of Mythology: Olympus (AgEnFK verifyCommand).

Uso:
    python3 scripts/pipeline/verify_olympus.py            # erros -> exit 1
    python3 scripts/pipeline/verify_olympus.py --strict   # avisos tambem -> exit 1
    python3 scripts/pipeline/verify_olympus.py -v         # lista todos os achados

Checagens (somente biblioteca padrao, sem Godot instalado):
  1. Autoloads do project.godot: arquivo existe e class_name nao colide.
  2. Regras de Ouro Godot 4.x e restos de Godot 3 nos .gd.
  3. Cenas .tscn: ext_resource apontam para arquivos existentes.
  4. Pacotes AoM (models/civilizations/**/manifest.json): base, animacoes,
     texturas e slugs de AOM_UNIT_BUNDLES.

Para ignorar uma linha de .gd, coloque "verify-ignore" em um comentario nela.
"""
import argparse
import json
import re
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SKIP_DIRS = {
    ".git", ".godot", ".agenfk", "node_modules", "addons", "extraido",
    "fix-galeria-3d-temp", "aom-especialista-completo", "libs", "tundra",
    "build", "dist", "coverage", "__pycache__",
}

errors, warnings = [], []


def err(check, where, msg):
    errors.append((check, where, msg))


def warn(check, where, msg):
    warnings.append((check, where, msg))


def walk(exts, skip_models=True):
    """Percorre o projeto podando pastas pesadas/externas."""
    stack = [ROOT]
    while stack:
        d = stack.pop()
        try:
            entries = list(d.iterdir())
        except OSError:
            continue
        for p in entries:
            if p.is_dir():
                if p.name in SKIP_DIRS or (skip_models and p == ROOT / "models"):
                    continue
                stack.append(p)
            elif p.suffix in exts:
                yield p


def rel(p):
    try:
        return str(p.relative_to(ROOT))
    except ValueError:
        return str(p)


def res_path(res):
    return ROOT / res.replace("res://", "", 1)


def strip_comment(line):
    """Remove comentario '#' fora de strings."""
    if "#" not in line:
        return line
    quote = None
    i = 0
    while i < len(line):
        c = line[i]
        if quote:
            if c == "\\":
                i += 1
            elif c == quote:
                quote = None
        elif c in "\"'":
            quote = c
        elif c == "#":
            return line[:i]
        i += 1
    return line


def strip_strings(line):
    if '"' not in line and "'" not in line:
        return line
    return re.sub(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', '""', line)


# ---------------------------------------------------------------- 1. autoloads
def check_autoloads(gd_files):
    pg = ROOT / "project.godot"
    if not pg.exists():
        err("autoload", "project.godot", "arquivo nao encontrado")
        return 0
    names, in_section = {}, False
    for line in pg.read_text(encoding="utf-8", errors="replace").splitlines():
        s = line.strip()
        if s.startswith("["):
            in_section = s == "[autoload]"
            continue
        m = re.match(r'(\w+)="\*?(res://[^"]+)"', s)
        if in_section and m:
            names[m.group(1)] = m.group(2)
    for name, path in names.items():
        if not res_path(path).exists():
            err("autoload", "project.godot", f"{name} aponta para {path}, que nao existe")
    class_re = re.compile(r"^\s*class_name\s+(\w+)")
    for f in gd_files:
        for n, line in enumerate(f["lines"], 1):
            m = class_re.match(line)
            if m and m.group(1) in names:
                err("autoload", f"{f['rel']}:{n}",
                    f"class_name {m.group(1)} colide com o Autoload de mesmo nome")
    return len(names)


# ------------------------------------------------------------- 2. regras Godot
# (id, regex, severidade, mensagem)
RULES = [
    ("get_surface_material", r"\.get_surface_material\(", "error",
     "use mesh.surface_get_material(i) ou mi.get_surface_override_material(i)"),
    ("yield", r"\byield\s*\(", "error", "Godot 3: use await"),
    ("instance", r"\.instance\(\s*\)", "error", "Godot 3: use .instantiate()"),
    ("kinematic", r"\b(KinematicBody2?D?|Spatial)\b", "error",
     "Godot 3: use CharacterBody3D/Node3D"),
    ("rand_range", r"\brand_range\(", "error", "Godot 3: use randf_range/randi_range"),
    ("ticks", r"\bOS\.get_ticks_(msec|usec)\(", "error",
     "Godot 3: use Time.get_ticks_msec()/get_ticks_usec()"),
    ("export_var", r"^\s*export\s*(\(|var\b)", "error", "Godot 3: use @export"),
    ("onready_var", r"^\s*onready\s+var\b", "error", "Godot 3: use @onready"),
    ("tool_kw", r"^\s*tool\s*$", "error", "Godot 3: use @tool"),
    ("connect3", r"\.connect\(\s*\"[^\"]*\"\s*,\s*[\w.]+\s*,\s*\"", "error",
     "Godot 3: use signal.connect(callable)"),
    ("stringname_method",
     r"\.name\.(to_lower|to_upper|begins_with|ends_with|contains|split|replace|"
     r"find|substr|strip_edges|format|to_int|to_float|length|capitalize)\(",
     "warning", "use String(node.name) antes de metodos de String"),
]
RULES = [(i, re.compile(r), sev, m) for i, r, sev, m in RULES]


def load_gd():
    files = []
    for p in walk({".gd"}, skip_models=True):
        try:
            text = p.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        raw = text.splitlines()
        code = [strip_comment(l) for l in raw]
        files.append({"path": p, "rel": rel(p), "raw": raw, "code": code,
                      "lines": [strip_strings(l) for l in code]})
    return files


def check_godot_rules(gd_files):
    enums = {}
    enum_re = re.compile(r"^\s*enum\s+(\w+)\s*[{]")
    for f in gd_files:
        for line in f["lines"]:
            m = enum_re.match(line)
            if m:
                enums[m.group(1)] = f["rel"]
    enum_call = None
    if enums:
        enum_call = re.compile(r"(?<![\w.])(" + "|".join(map(re.escape, enums)) + r")\(")
    for f in gd_files:
        for n, line in enumerate(f["lines"], 1):
            if "verify-ignore" in f["raw"][n - 1] or not line.strip():
                continue
            for rid, rx, sev, msg in RULES:
                # as regras sobre strings usam a linha original sem comentario
                target = f["code"][n - 1] if rid == "connect3" else line
                if rx.search(target):
                    (err if sev == "error" else warn)("godot4", f"{f['rel']}:{n}", f"{rid}: {msg}")
            if enum_call:
                m = enum_call.search(line)
                if m and not line.lstrip().startswith(("func ", "static func ")):
                    err("godot4", f"{f['rel']}:{n}",
                        f"enum {m.group(1)} chamado como funcao: use `x as {m.group(1)}`")


# ------------------------------------------------------------------ 3. cenas
def check_scenes():
    ext_re = re.compile(r'^\[ext_resource[^\]]*\bpath="(res://[^"]+)"')
    count = 0
    for p in walk({".tscn"}, skip_models=True):
        count += 1
        text = p.read_text(encoding="utf-8", errors="replace").splitlines()
        if not text or not text[0].startswith("[gd_scene"):
            err("scene", rel(p), "cabecalho [gd_scene ...] ausente")
            continue
        for n, line in enumerate(text, 1):
            m = ext_re.match(line)
            if m and not res_path(m.group(1)).exists():
                err("scene", f"{rel(p)}:{n}", f"recurso inexistente: {m.group(1)}")
    return count


# ------------------------------------------------------------- 4. pacotes AoM
def check_packages():
    base = ROOT / "models" / "civilizations"
    if not base.exists():
        warn("aom", "models/civilizations", "pasta nao encontrada")
        return 0, set()
    count, slugs = 0, set()
    ignored_maps = []
    for mf in sorted(base.rglob("manifest.json")):
        count += 1
        d = mf.parent
        slugs.add(d.name)
        try:
            data = json.loads(mf.read_text(encoding="utf-8"))
        except (ValueError, OSError) as e:
            err("aom", rel(mf), f"JSON invalido: {e}")
            continue
        if not isinstance(data, dict):
            err("aom", rel(mf), "manifest deve ser um objeto JSON")
            continue
        b = data.get("base")
        if b and not (d / b).exists():
            err("aom", rel(mf), f"base inexistente: {b}")
        elif not b and not list(d.glob("*_base.glb")):
            warn("aom", rel(mf), "sem campo base e sem *_base.glb")
        anims = data.get("animations", {})
        for act, path in (anims.items() if isinstance(anims, dict) else []):
            if not (d / path).exists():
                err("aom", rel(mf), f"animacao '{act}' inexistente: {path}")
        texs = data.get("textures", [])
        if isinstance(texs, list):
            for t in texs:
                if not (d / "textures" / t).exists() and not (d / t).exists():
                    warn("aom", rel(mf), f"textura listada nao encontrada: {t}")
            if len(texs) > 1:
                tdir = d / "textures"
                if tdir.exists() and (any(tdir.glob("*_normal.png"))
                                      or any(tdir.glob("*_emissive.png"))):
                    ignored_maps.append(rel(d))
    for p in ignored_maps:
        warn("aom", p, "tem normal/emissive, mas o manifest lista >1 textura: "
                       "_apply_external_manifest_texture sai cedo e os mapas nao sao usados")
    return count, slugs


def check_unit_bundles(slugs_found):
    ml = ROOT / "scripts" / "autoload" / "model_library.gd"
    if not ml.exists():
        return
    text = ml.read_text(encoding="utf-8", errors="replace")
    m = re.search(r"const\s+AOM_UNIT_BUNDLES\s*:\s*Dictionary\s*=\s*\{", text)
    if not m:
        return
    i, depth = m.end() - 1, 0
    for j in range(i, len(text)):
        depth += text[j] == "{"
        depth -= text[j] == "}"
        if depth == 0:
            block = text[i:j + 1]
            break
    else:
        return
    base = ROOT / "models" / "civilizations"
    for civ_m in re.finditer(r'"(\w+)"\s*:\s*\{(.*?)\n\t\}', block, re.S):
        civ, body = civ_m.group(1), civ_m.group(2)
        for lst in re.finditer(r'"\w+"\s*:\s*\[(.*?)\]', body, re.S):
            for slug in re.findall(r'"([^"]+)"', lst.group(1)):
                if "/" in slug:
                    ok = (base / slug).exists()
                else:
                    ok = (base / civ / slug).exists() or (base / "greek" / slug).exists()
                if not ok:
                    warn("aom", "model_library.gd:AOM_UNIT_BUNDLES",
                         f"{civ}: pasta do pacote '{slug}' nao existe")


# ----------------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--strict", action="store_true", help="avisos tambem falham")
    ap.add_argument("-v", "--verbose", action="store_true", help="lista todos os achados")
    args = ap.parse_args()

    t0 = time.time()
    gd = load_gd()
    n_auto = check_autoloads(gd)
    check_godot_rules(gd)
    n_scenes = check_scenes()
    n_pkgs, slugs = check_packages()
    check_unit_bundles(slugs)

    def show(items, tag):
        by = {}
        for c, w, m in items:
            by.setdefault(c, []).append((w, m))
        for c, lst in by.items():
            limit = len(lst) if args.verbose else 8
            for w, m in lst[:limit]:
                print(f"  {tag} [{c}] {w}: {m}")
            if len(lst) > limit:
                print(f"  ... +{len(lst) - limit} {tag.lower()}s em [{c}] (use -v)")

    print(f"verify_olympus: {len(gd)} .gd, {n_auto} autoloads, {n_scenes} cenas, {n_pkgs} pacotes AoM")
    show(errors, "ERRO")
    show(warnings, "AVISO")
    failed = bool(errors) or (args.strict and bool(warnings))
    print(f"{'FALHOU' if failed else 'OK'}: {len(errors)} erro(s), {len(warnings)} aviso(s) "
          f"em {time.time() - t0:.2f}s")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

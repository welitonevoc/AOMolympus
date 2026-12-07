#!/usr/bin/env python3
"""Verifica ferramentas disponíveis no aparelho para o pipeline modelagem-aom."""
import argparse
import importlib
import json
import shutil
import sys


def check_module(mod_name: str) -> dict:
    try:
        mod = importlib.import_module(mod_name)
        ver = getattr(mod, "__version__", "installed")
        return {"available": True, "version": str(ver)}
    except Exception:
        return {"available": False, "version": None}


def check_bin(bin_name: str) -> dict:
    path = shutil.which(bin_name)
    return {"available": path is not None, "path": path}


def main() -> int:
    ap = argparse.ArgumentParser(description="Verifica ferramentas do pipeline modelagem-aom.")
    ap.add_argument("--json", action="store_true", help="Saída em JSON")
    args = ap.parse_args()

    report = {
        "python": {"available": True, "version": sys.version.split()[0], "executable": sys.executable},
        "modules": {
            "numpy": check_module("numpy"),
            "Pillow": check_module("PIL"),
            "trimesh": check_module("trimesh"),
            "pygltflib": check_module("pygltflib"),
        },
        "binaries": {
            "godot": check_bin("godot") if check_bin("godot")["available"] else check_bin("godot4"),
            "blender": check_bin("blender"),
        },
    }

    if args.json:
        print(json.dumps(report, indent=2))
        return 0

    print("=== modelagem-aom :: check_tools ===")
    print(f"python3   : OK ({report['python']['version']})")
    for k, v in report["modules"].items():
        status = f"OK ({v['version']})" if v["available"] else "AUSENTE"
        print(f"{k:<10}: {status}")
    for k, v in report["binaries"].items():
        status = f"OK ({v['path']})" if v["available"] else "AUSENTE"
        print(f"{k:<10}: {status}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

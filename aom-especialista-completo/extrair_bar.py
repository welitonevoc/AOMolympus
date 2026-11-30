#!/usr/bin/env python3
"""Extrator de arquivos .bar do Age of Mythology, com despacho por formato.

Formatos (identificados pelo conteúdo, não pelo nome do arquivo):

  Suportados para extração:
    l33t   Índice no fim do arquivo. Cada dado começa com "l33t" (8 bytes de cabeçalho)
           e, em geral, é zlib (0x78 0x9C). Se não for zlib, copia os bytes.
    texto  Índice no fim do arquivo. Dado é texto puro começando com "//==".

  Reconhecidos, ainda sem extrator (gravam diagnóstico):
    RTS3   Texturas (textures.bar, textures2.bar).
    RIFF   Áudio WAV (sounds.bar, sounds2.bar).
    outros Magic desconhecido (ex.: 434db800, "// g").

Uso:
    python extrair_bar.py arquivo.bar pasta_saida/ [--relatorio rel.json] [-v]
    python extrair_bar.py --diagnostico arquivo.bar [mais.bar ...] [-o diag.json]
    python extrair_bar.py --diagnostico pasta_com_bars/ [-o diag.json]
"""
import argparse
import json
import re
import struct
import sys
import zlib
from pathlib import Path

ENTRY = re.compile(rb"([\x20-\x7e]{3,60})\x00(.{16})", re.S)
HEADER = re.compile(rb"// ([^\r\n]+?\.txt)")

L33T = b"l33t"
TEXT = b"//=="
KNOWN_HEADERS = {b"RTS3": "rts3", b"RIFF": "riff"}


def identificar(data: bytes) -> str:
    """Tipo do arquivo pelo cabeçalho, para decidir o que fazer."""
    if data[:4] in KNOWN_HEADERS:
        return KNOWN_HEADERS[data[:4]]
    return "desconhecido"


def find_entries(data: bytes):
    """Entradas de índice que apontam para dados l33t ou texto."""
    entries = []
    for m in ENTRY.finditer(data):
        name = m.group(1).decode("ascii").lstrip("!")  # "!" vem de byte de metadado
        offset, comp, decomp = struct.unpack_from("<III", m.group(2))
        if offset >= len(data):
            continue
        magic = data[offset:offset + 4]
        if magic == L33T and offset + 8 <= len(data):
            kind = "l33t"
        elif magic == TEXT and name.lower().endswith(".txt"):
            kind = "texto"
        else:
            continue
        entries.append({"name": name, "offset": offset, "comp": comp,
                        "decomp": decomp, "kind": kind})
    return entries


def read_entry(data: bytes, e: dict) -> bytes:
    if e["kind"] == "texto":
        return data[e["offset"]:e["offset"] + e["comp"]]
    chunk = data[e["offset"] + 8:e["offset"] + 8 + e["comp"]]  # pula "l33t" + 4 bytes
    if chunk[:2] == b"\x78\x9c":
        return zlib.decompress(chunk)
    return chunk


def diagnostico(path: Path) -> dict:
    """Descreve a estrutura de um .bar sem extrair. Serve para formatos ainda não suportados."""
    data = path.read_bytes()
    entradas = find_entries(data)
    tipos = {}
    for e in entradas:
        tipos[e["kind"]] = tipos.get(e["kind"], 0) + 1
    nomes = [m.group(1).decode("ascii", "replace") for m in ENTRY.finditer(data)]
    return {
        "arquivo": path.name,
        "tamanho": len(data),
        "cabecalho_hex": data[:32].hex(" "),
        "cabecalho_ascii": "".join(chr(b) if 32 <= b < 127 else "." for b in data[:32]),
        "tipo_identificado": identificar(data),
        "entradas_reconhecidas": len(entradas),
        "entradas_por_tipo": tipos,
        "candidatos_a_nome_txt": sum(1 for n in nomes if n.lower().endswith(".txt")),
        "candidatos_a_nome_xmb": sum(1 for n in nomes if n.lower().endswith(".xmb")),
        "candidatos_a_nome_tga": sum(1 for n in nomes if n.lower().endswith(".tga")),
        "candidatos_a_nome_wav": sum(1 for n in nomes if n.lower().endswith(".wav")),
        "amostra_nomes": nomes[:8],
    }


def extrair(arquivo: Path, saida: Path, verbose: bool, relatorio: str | None) -> int:
    data = arquivo.read_bytes()
    tipo = identificar(data)
    entries = find_entries(data)
    rel = {"arquivo": arquivo.name, "tipo_identificado": tipo, "entradas": len(entries),
           "gravados": 0, "erros": [], "por_tipo": {}, "cabecalho_confere": 0,
           "cabecalho_divergente": [], "sem_cabecalho": 0}

    if not entries:
        msg = (f"{arquivo.name}: formato '{tipo}' ainda sem extrator. "
               "Rode com --diagnostico e envie o JSON.")
        print(msg, file=sys.stderr)
        if relatorio:
            Path(relatorio).write_text(json.dumps(rel | {"aviso": msg}, ensure_ascii=False,
                                                  indent=2), encoding="utf-8")
        return 2

    saida.mkdir(parents=True, exist_ok=True)
    used = set()
    for e in entries:
        rel["por_tipo"][e["kind"]] = rel["por_tipo"].get(e["kind"], 0) + 1
        try:
            body = read_entry(data, e)
        except zlib.error as err:
            rel["erros"].append({"arquivo": e["name"], "erro": str(err)})
            continue

        dest = saida / e["name"]
        if dest.name.lower() in used:
            dest = saida / f"{dest.stem}__{e['offset']}{dest.suffix}"
        used.add(dest.name.lower())
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(body)
        rel["gravados"] += 1

        if e["kind"] == "texto":
            m = HEADER.search(body[:400])
            if not m:
                rel["sem_cabecalho"] += 1
            elif m.group(1).decode("latin1").lower() == e["name"].lower():
                rel["cabecalho_confere"] += 1
            else:
                rel["cabecalho_divergente"].append(
                    {"indice": e["name"], "cabecalho": m.group(1).decode("latin1")})
        if verbose:
            print(f"  [{e['kind']}] {e['name']} ({len(body)} bytes)")

    print(f"{arquivo.name}: entradas {rel['entradas']} | gravados {rel['gravados']} | "
          f"tipos {rel['por_tipo']} | erros {len(rel['erros'])}")
    if rel["por_tipo"].get("texto"):
        print(f"  texto: cabeçalho confere {rel['cabecalho_confere']} | "
              f"divergente {len(rel['cabecalho_divergente'])} | sem cabeçalho {rel['sem_cabecalho']}")
    if relatorio:
        Path(relatorio).write_text(json.dumps(rel, ensure_ascii=False, indent=2), encoding="utf-8")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Extrai .bar do Age of Mythology")
    ap.add_argument("entrada", nargs="+", help="arquivo(s) .bar, ou pasta com .bar (diagnóstico)")
    ap.add_argument("saida", nargs="?", help="pasta de saída (modo extração)")
    ap.add_argument("--diagnostico", action="store_true", help="só descreve a estrutura")
    ap.add_argument("-o", "--out", help="JSON de saída do diagnóstico ou relatório")
    ap.add_argument("-v", "--verbose", action="store_true")
    args = ap.parse_args()

    if args.diagnostico:
        paths = []
        for e in args.entrada:
            p = Path(e)
            paths += sorted(p.glob("*.bar")) if p.is_dir() else [p]
        resultados = [diagnostico(p) for p in paths]
        texto = json.dumps(resultados, ensure_ascii=False, indent=2)
        if args.out:
            Path(args.out).write_text(texto, encoding="utf-8")
            print(f"Diagnóstico de {len(resultados)} arquivo(s) gravado em {args.out}")
        else:
            print(texto)
        return 0

    # No modo extração, o argparse põe a pasta de saída dentro de "entrada".
    entradas = list(args.entrada)
    saida = args.saida or (entradas.pop() if len(entradas) == 2 else None)
    if len(entradas) != 1 or not saida:
        ap.error("modo extração: informe um .bar e a pasta de saída")
    return extrair(Path(entradas[0]), Path(saida), args.verbose, args.out)


if __name__ == "__main__":
    raise SystemExit(main())

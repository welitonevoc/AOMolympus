#!/usr/bin/env python3
"""
================================================================================
EXTRATOR DE TEXTURAS .bar — Age of Mythology (RTS3)
================================================================================
Extrator especializado para arquivos .bar de texturas (formato RTS3).

Baseado em engenharia reversa dos arquivos reais e pesquisa na web sobre o
formato DDT/RTS3 do Age of Mythology.

Uso:
    python extrair_texturas_bar.py arquivo.bar pasta_saida/
================================================================================
"""

import argparse
import json
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional


def ler_cabecalho_rts3(data: bytes, offset: int = 0) -> Optional[Dict[str, Any]]:
    """Lê o cabeçalho de uma textura RTS3."""
    if offset + 32 > len(data):
        return None

    magic = data[offset:offset + 4]
    if magic != b'RTS3':
        return None

    try:
        tamanho_bloco = struct.unpack_from('<I', data, offset + 4)[0]
        largura = struct.unpack_from('<I', data, offset + 8)[0]
        altura = struct.unpack_from('<I', data, offset + 12)[0]
        formato = struct.unpack_from('<I', data, offset + 16)[0]

        return {
            "offset": offset,
            "tamanho_bloco": tamanho_bloco,
            "largura": largura,
            "altura": altura,
            "formato": formato,
        }
    except Exception:
        return None


def extrair_bar_universal(caminho: Path, pasta_saida: Path) -> Dict[str, Any]:
    """Extrai arquivos de um arquivo .bar."""
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": str(caminho), "erro": str(e)}

    # Ler cabeçalho (28 bytes + magic)
    if len(data) < 28:
        return {"arquivo": str(caminho), "erro": "arquivo muito pequeno"}

    cab_magic = data[28:32]
    try:
        magic_str = cab_magic.decode('ascii')
    except UnicodeDecodeError:
        magic_str = cab_magic.hex()

    # Normalizar magic
    if magic_str.startswith('l33t'):
        magic_norm = 'l33t'
    elif magic_str.startswith('//=='):
        magic_norm = '//=='
    elif magic_str.startswith('CM\x00'):
        magic_norm = 'CM'
    elif magic_str.startswith('RTS3'):
        magic_norm = 'RTS3'
    elif magic_str.startswith('RIFF'):
        magic_norm = 'RIFF'
    elif magic_str.startswith('// g'):
        magic_norm = '// ga'
    else:
        magic_norm = magic_str

    # Ler cabeçalho RTS3 se for textura
    cab = ler_cabecalho_rts3(data, 28) if magic_norm == "RTS3" else {}

    resultado: Dict[str, Any] = {
        "arquivo": str(caminho),
        "nome": caminho.name,
        "tamanho_total": len(data),
        "magic": magic_str,
        "magic_norm": magic_norm,
        "tipo": cab.get("tipo", "desconhecido"),
        "descricao": cab.get("descricao", "textura_rts3"),
        "arquivos_extraidos": [],
        "total_arquivos_extraidos": 0,
    }

    pasta_saida.mkdir(parents=True, exist_ok=True)
    nome_base = caminho.stem

    if magic_norm == "l33t":
        arquivos = _extrair_l33t_zlib(data, pasta_saida, nome_base)
    elif magic_norm == "RTS3":
        arquivos = _extrair_texturas_rts3(data, pasta_saida, nome_base)
    elif magic_norm == "//==":
        arquivos = _extrair_raw_payload(data, pasta_saida, nome_base, "modelos_animacoes_granny")
    elif magic_norm == "RIFF":
        arquivos = _extrair_payload_raw(data, pasta_saida, nome_base, "audio_wav_riff")
    elif magic_norm == "// ga":
        arquivos = _extrair_text_config(data, pasta_saida, nome_base)
    else:
        arquivos = _extrair_raw_payload(data, pasta_saida, nome_base, cab.get("tipo", "desconhecido"))

    resultado["arquivos_extraidos"] = arquivos
    resultado["total_arquivos_extraidos"] = len(arquivos)
    return resultado


def _extrair_l33t_zlib(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """Extrai arquivos de tipo l33t+zlib."""
    resultados: List[Dict[str, Any]] = []
    pos = 28
    entry_num = 0
    existing_names: set = set()

    while pos < len(data) - 8:
        l33t_pos = data.find(b'l33t', pos)
        if l33t_pos < 0:
            break

        try:
            size_dec = struct.unpack_from('<I', data, l33t_pos + 4)[0]
        except struct.error:
            break

        zlib_start = data.find(b'\x78\x9c', l33t_pos + 8)
        if zlib_start < 0:
            pos = l33t_pos + 4
            entry_num += 1
            continue

        try:
            d = zlib.decompressobj()
            decompressed = d.decompress(data[zlib_start:])
            consumed = len(data[zlib_start:]) - len(d.unused_data)
        except zlib.error:
            pos = l33t_pos + 4
            entry_num += 1
            continue

        detected_name = _detect_filename_from_content(decompressed, entry_num, existing_names)

        out_name = f"{detected_name}.xml"
        out_path = pasta_saida / out_name
        out_path.write_bytes(decompressed)

        resultados.append({
            "numero": entry_num,
            "nome_arquivo": out_name,
            "l33t_pos": l33t_pos,
            "zlib_start": zlib_start,
            "tamanho_comprimido": consumed,
            "tamanho_descomprimido": len(decompressed),
            "tamanho_declarado": size_dec,
            "caminho_saida": str(out_path),
            "conteudo_tipo": "es_xml_utf16le",
        })

        pos = zlib_start + consumed
        entry_num += 1

    return resultados


def _extrair_texturas_rts3(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """Extrai texturas de um arquivo .bar do tipo RTS3."""
    pasta_saida.mkdir(parents=True, exist_ok=True)
    resultados: List[Dict[str, Any]] = []
    pos = 28  # Começar após o cabeçalho do .bar (28 bytes)
    entry_num = 0

    while pos < len(data) - 8:
        # Procurar assinatura RTS3
        rts3_pos = data.find(b'RTS3', pos)
        if rts3_pos < 0:
            break

        info = ler_cabecalho_rts3(data, rts3_pos)
        if info is None:
            pos = rts3_pos + 4
            continue

        tamanho_bloco = info["tamanho_bloco"]
        if tamanho_bloco == 0 or tamanho_bloco > len(data):
            pos = rts3_pos + 4
            continue

        # Extrair a textura
        textura_data = data[rts3_pos:rts3_pos + tamanho_bloco]

        nome_arquivo = f"textura_{entry_num:04d}.rts3"
        caminho_saida = pasta_saida / nome_arquivo
        caminho_saida.write_bytes(textura_data)

        resultados.append({
            "numero": entry_num,
            "nome_arquivo": nome_arquivo,
            "offset": rts3_pos,
            "tamanho": len(textura_data),
            "tamanho_bloco": tamanho_bloco,
            "largura": info["largura"],
            "altura": info["altura"],
            "formato": info["formato"],
            "caminho_saida": str(caminho_saida),
        })

        pos = rts3_pos + tamanho_bloco
        entry_num += 1

    return resultados


def _extrair_raw_payload(data: bytes, pasta_saida: Path, nome_base: str, tipo: str) -> List[Dict[str, Any]]:
    """Extrai payload bruto de um arquivo .bar."""
    pasta_saida.mkdir(parents=True, exist_ok=True)
    ext = tipo.replace("_", ".")
    out_name = f"{nome_base}{ext}"
    out_path = pasta_saida / out_name
    out_path.write_bytes(data)

    return [{
        "numero": 0,
        "nome_arquivo": out_name,
        "offset": 0,
        "tamanho": len(data),
        "caminho_saida": str(out_path),
        "conteudo_tipo": "payload_bruto",
    }]


def _extrair_text_config(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """Extrai texto de configuração (game.cfg)."""
    pasta_saida.mkdir(parents=True, exist_ok=True)
    offset = 32
    if len(data) > offset:
        texto = data[offset:]
        try:
            texto_str = texto.decode('utf-8', errors='replace')
        except Exception:
            texto_str = texto.decode('latin-1', errors='replace')
        out_name = f"{nome_base}.cfg"
        out_path = pasta_saida / out_name
        out_path.write_text(texto_str, encoding='utf-8')
        return [{
            "numero": 0,
            "nome_arquivo": out_name,
            "offset": offset,
            "tamanho": len(texto),
            "caminho_saida": str(out_path),
            "conteudo_tipo": "texto_cfg",
            "preview": texto_str[:200],
        }]
    return []


def _detect_filename_from_content(data: bytes, fallback_num: int, existing_names: set = None) -> str:
    """Tenta detectar um nome de arquivo a partir do conteúdo ES XML."""
    import re

    matches = re.finditer(rb'([ -~]\x00){3,}', data[:500])
    best_name = None
    best_len = 0

    for m in matches:
        try:
            s = m.group().decode('utf-16le', errors='replace').replace('\x00', '').strip()
            if len(s) > best_len and len(s) >= 3:
                if s.lower() not in ('true', 'false', 'null', 'none', 'yes', 'no'):
                    best_name = s
                    best_len = len(s)
        except Exception:
            continue

    if best_name:
        safe = re.sub(r'[^\w\-_]', '_', best_name)
        base_name = safe[:50] if safe else f"entry_{fallback_num}"
    else:
        base_name = f"entry_{fallback_num}"

    if existing_names is not None:
        if base_name not in existing_names:
            existing_names.add(base_name)
            return base_name
        counter = 1
        while f"{base_name}_{counter}" in existing_names:
            counter += 1
        unique_name = f"{base_name}_{counter}"
        existing_names.add(unique_name)
        return unique_name

    return base_name


def main():
    ap = argparse.ArgumentParser(
        description="Extrator de .bar do Age of Mythology (aom-especialista-completo)"
    )
    ap.add_argument("arquivos", nargs="+", help="Arquivo(s) .bar para extrair")
    ap.add_argument("--output", "-o", default="./bar_extraido",
                    help="Pasta de saída (padrão: ./bar_extraido)")
    ap.add_argument("--json", "-j", help="Salva relatório JSON")
    ap.add_argument("--markdown", "-m", help="Salva relatório Markdown")
    args = ap.parse_args()

    pasta_saida = Path(args.output)
    pasta_saida.mkdir(parents=True, exist_ok=True)

    resultados: List[Dict[str, Any]] = []

    for arquivo in args.arquivos:
        caminho = Path(arquivo)
        if not caminho.exists():
            print(f"Arquivo não encontrado: {arquivo}", file=sys.stderr)
            continue
        print(f"Processando: {caminho.name}")
        res = extrair_bar_universal(caminho, pasta_saida)
        resultados.append(res)

    total_arquivos = sum(r["total_arquivos_extraidos"] for r in resultados)
    relatorio: Dict[str, Any] = {
        "total_processados": len(resultados),
        "total_arquivos_extraidos": total_arquivos,
        "por_tipo": {},
        "detalhes": resultados,
    }

    for r in resultados:
        tipo = r.get("tipo", "desconhecido")
        if tipo not in relatorio["por_tipo"]:
            relatorio["por_tipo"][tipo] = 0
        relatorio["por_tipo"][tipo] += r["total_arquivos_extraidos"]

    print(f"\n{'='*60}")
    print("RELATÓRIO DE EXTRAÇÃO .bar")
    print(f"{'='*60}")
    print(f"Arquivos .bar processados: {relatorio['total_processados']}")
    print(f"Total de arquivos internos extraídos: {relatorio['total_arquivos_extraidos']}")
    print(f"\nPor tipo:")
    for tipo, count in relatorio["por_tipo"].items():
        print(f"  {tipo}: {count} arquivos")

    print(f"\nDetalhes:")
    for r in resultados:
        print(f"\n  {r['nome']} ({r['magic_norm']})")
        print(f"    Tipo: {r['tipo']} — {r['descricao']}")
        print(f"    Arquivos extraídos: {r['total_arquivos_extraidos']}")
        for a in r["arquivos_extraidos"][:10]:
            print(f"      - {a['nome_arquivo']} ({a.get('tamanho', a.get('tamanho_payload_extraido', 0))} bytes)")
        if r["total_arquivos_extraidos"] > 10:
            print(f"      ... e mais {r['total_arquivos_extraidos'] - 10} arquivos")

    if args.json:
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.json}")

    if args.markdown:
        linhas = [
            "# Relatório de Extração .bar",
            f"",
            f"Arquivos .bar processados: {relatorio['total_processados']}",
            f"Total de arquivos internos extraídos: {relatorio['total_arquivos_extraidos']}",
            f"",
            f"## Por Tipo",
            f"",
        ]
        for tipo, count in relatorio["por_tipo"].items():
            linhas.append(f"- {tipo}: {count} arquivos")
        linhas.append(f"")
        linhas.append(f"## Detalhes por Arquivo .bar")
        linhas.append(f"")
        for r in resultados:
            linhas.append(f"### {r['nome']}")
            linhas.append(f"- Magic: `{r['magic']}` ({r['magic_norm']})")
            linhas.append(f"- Tipo: {r.get('tipo', 'desconhecido')}")
            linhas.append(f"- Arquivos extraídos: {r['total_arquivos_extraidos']}")
            for a in r["arquivos_extraidos"]:
                tamanho = a.get('tamanho', a.get('tamanho_payload_extraido', 0))
                linhas.append(f"  - {a['nome_arquivo']} ({tamanho} bytes)")
            linhas.append(f"")

        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

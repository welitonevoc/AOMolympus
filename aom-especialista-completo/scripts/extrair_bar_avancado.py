#!/usr/bin/env python3
"""
================================================================================
EXTRATOR AVANÇADO DE ARQUIVOS .bar — Age of Mythology
================================================================================
Extrator para arquivos .bar com estrutura de índice (models.bar, textures.bar,
etc.). Baseado em engenharia reversa dos arquivos reais e código-fonte do
Godot Harness / aoM-BAR-Explorer-HTML.

Estrutura dos .bar:
- Cabeçalho: 28 bytes + magic (l33t, //==, RTS3, RIFF, CM, // g)
- Para l33t+zlib: entradas [l33t][tamanho_descomprimido:4][78 9c][dados]
- Para .bar com índice (models, textures): índice no final com offsets e nomes
- Para outros: payload bruto

Uso:
    python extrair_bar_avancado.py arquivo.bar pasta_saida/
================================================================================
"""

import argparse
import json
import struct
import sys
import zlib
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


# ---------------------------------------------------------------------------
# Assinaturas para detecção de tipo pelo magic (bytes 28-31)
# ---------------------------------------------------------------------------
MAGIC_INFO: Dict[str, Dict[str, Any]] = {
    "l33t": {
        "desc": "Protox/techtree ES XML comprimido (zlib) — múltiplos arquivos individuais",
        "tipo": "protox_techtree_zlib",
        "extractor": "extract_l33t_zlib",
    },
    "//==": {
        "desc": "Modelos 3D Granny (.gr2/.grn) ou animações (.lng) — binário complexo",
        "tipo": "modelos_animacoes_granny",
        "extractor": "extract_raw_payload",
    },
    "CM\x00": {
        "desc": "Cenário compilado (.scn binário)",
        "tipo": "cenario_scn",
        "extractor": "extract_raw_payload",
    },
    "RTS3": {
        "desc": "Textura (formato RTS3)",
        "tipo": "textura_rts3",
        "extractor": "extract_raw_payload",
    },
    "RIFF": {
        "desc": "Áudio WAV empacotado",
        "tipo": "audio_wav_riff",
        "extractor": "extract_raw_payload",
    },
    "// ga": {
        "desc": "Configuração de texto (game.cfg)",
        "tipo": "config_texto_cfg",
        "extractor": "extract_text_config",
    },
}


def ler_cabecalho(data: bytes) -> Dict[str, Any]:
    """Lê o cabeçalho de 28 bytes + magic."""
    if len(data) < 28:
        return {"erro": "arquivo_muito_pequeno", "tamanho": len(data)}

    campo1 = struct.unpack_from('<I', data, 8)[0]
    campo2_offset = struct.unpack_from('<I', data, 12)[0]
    campo3 = struct.unpack_from('<I', data, 16)[0]
    campo4 = struct.unpack_from('<I', data, 20)[0]
    versao = struct.unpack_from('<I', data, 24)[0]
    magic_bytes = data[28:32]

    try:
        magic_str = magic_bytes.decode('ascii')
    except UnicodeDecodeError:
        magic_str = magic_bytes.hex()

    # Normalizar magic
    if magic_str.startswith('l33t'):
        magic_norm = 'l33t'
    elif magic_str.startswith('//=='):
        magic_norm = '//=='
    elif magic_str.startswith('CM'):
        magic_norm = 'CM'
    elif magic_str.startswith('RTS3'):
        magic_norm = 'RTS3'
    elif magic_str.startswith('RIFF'):
        magic_norm = 'RIFF'
    elif magic_str.startswith('// g'):
        magic_norm = '// ga'
    else:
        magic_norm = magic_str

    info = MAGIC_INFO.get(magic_norm, {
        "desc": f"Formato desconhecido ({magic_str})",
        "tipo": "desconhecido",
        "extractor": "extract_raw_payload",
    })

    return {
        "campo1": campo1,
        "campo2_offset": campo2_offset,
        "campo3": campo3,
        "campo4": campo4,
        "versao": versao,
        "magic": magic_str,
        "magic_norm": magic_norm,
        "tamanho_arquivo": len(data),
        "descricao": info["desc"],
        "tipo": info["tipo"],
        "extractor": info["extractor"],
    }


# ---------------------------------------------------------------------------
# Assinaturas para detecção de tipo pelo magic (bytes 28-31)
# ---------------------------------------------------------------------------

MAGIC_INFO: Dict[str, Dict[str, Any]] = {
    "l33t": {
        "desc": "Protox/techtree ES XML comprimido (zlib) — múltiplos arquivos individuais",
        "tipo": "protox_techtree_zlib",
        "extractor": "extract_l33t_zlib",
    },
    "//==": {
        "desc": "Modelos 3D Granny (.gr2/.grn) ou animações (.lng) — binário complexo",
        "tipo": "modelos_animacoes_granny",
        "extractor": "extract_raw_payload",
    },
    "CM\x00": {
        "desc": "Cenário compilado (.scn binário)",
        "tipo": "cenario_scn",
        "extractor": "extract_raw_payload",
    },
    "RTS3": {
        "desc": "Textura (formato RTS3)",
        "tipo": "textura_rts3",
        "extractor": "extract_raw_payload",
    },
    "RIFF": {
        "desc": "Áudio WAV empacotado",
        "tipo": "audio_wav_riff",
        "extractor": "extract_raw_payload",
    },
    "// ga": {
        "desc": "Configuração de texto (game.cfg)",
        "tipo": "config_texto_cfg",
        "extractor": "extract_text_config",
    },
}


def extrair_strings_utf16le(data: bytes, inicio: int, fim: int) -> List[str]:
    """Extrai strings UTF-16LE de uma região de bytes."""
    strings = []
    pos = inicio
    while pos + 1 < fim:
        if 0x20 <= data[pos] <= 0x7E and data[pos + 1] == 0x00:
            start = pos
            chars = []
            while pos + 1 < fim:
                c1 = data[pos]
                c2 = data[pos + 1]
                if c1 == 0 and c2 == 0:
                    pos += 2
                    break
                char_code = c1 | (c2 << 8)
                if 32 <= char_code <= 126:
                    chars.append(chr(char_code))
                else:
                    chars.append(f"[U+{char_code:04X}]")
                pos += 2
            if chars:
                strings.append("".join(chars))
        else:
            pos += 1
    return strings


def extrair_nomes_arquivos(data: bytes) -> List[str]:
    """Extrai nomes de arquivos .gr2, .grn, .lng, .dds, .png, .jpg do binário."""
    nomes = []
    import re
    for m in re.finditer(rb'[ -~]{1,60}\.(gr2|grn|lng|dds|png|jpg|tga|tif)\x00', data):
        nomes.append(m.group().decode('ascii', errors='replace'))
    return nomes


def detectar_indice(data: bytes, cabecalho: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Tenta detectar o índice de arquivos em arquivos .bar com formato de índice."""
    arquivos = []
    nomes = extrair_nomes_arquivos(data)
    if not nomes:
        return []
    resultados = []
    for nome in nomes:
        nome_bytes = nome.encode('ascii') + b'\x00'
        pos = data.find(nome_bytes)
        if pos < 0:
            continue
        if pos >= 8:
            offset_antes = struct.unpack_from('<I', data, pos - 8)[0]
            tamanho_antes = struct.unpack_from('<I', data, pos - 4)[0]
            if 0 < offset_antes < len(data) and tamanho_antes < len(data):
                resultados.append({
                    "nome": nome,
                    "offset": offset_antes,
                    "tamanho": tamanho_antes,
                    "posicao_nome": pos,
                })
    return resultados


def extrair_arquivo_por_offset(data: bytes, offset: int, tamanho: int) -> Optional[bytes]:
    """Extrai um bloco de dados a partir de um offset."""
    if offset < 0 or offset >= len(data):
        return None
    if offset + tamanho > len(data):
        tamanho = len(data) - offset
    if tamanho <= 0:
        return None
    return data[offset:offset + tamanho]


def extrair_bar_universal(caminho: Path, pasta_saida: Path) -> Dict[str, Any]:
    """Inspeciona e extrai um arquivo .bar de verdade."""
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": str(caminho), "erro": f"nao_pode_ler: {e}"}

    cab = ler_cabecalho(data)

    resultado: Dict[str, Any] = {
        "arquivo": str(caminho),
        "nome": caminho.name,
        "tamanho_total": cab.get("tamanho_arquivo", 0),
        "magic": cab.get("magic", ""),
        "magic_norm": cab.get("magic_norm", ""),
        "descricao": cab.get("descricao", ""),
        "tipo": cab.get("tipo", "desconhecido"),
        "cabecalho": cab,
        "arquivos_extraidos": [],
        "total_arquivos_extraidos": 0,
    }

    if "erro" in cab:
        resultado["erro"] = cab["erro"]
        return resultado

    pasta_saida.mkdir(parents=True, exist_ok=True)
    nome_base = caminho.stem

    extractor_nome = cab.get("extractor", "extract_raw_payload")

    if extractor_nome == "extract_l33t_zlib":
        arquivos = _extrair_l33t_zlib(data, pasta_saida, nome_base)
    elif extractor_nome == "extract_text_config":
        arquivos = _extrair_text_config(data, pasta_saida, nome_base)
    else:
        arquivos = _extrair_raw_payload(data, pasta_saida, nome_base, cab.get("tipo", "desconhecido"))

    resultado["arquivos_extraidos"] = arquivos
    resultado["total_arquivos_extraidos"] = len(arquivos)
    return resultado


def _extrair_l33t_zlib(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """Extrai todos os arquivos individuais de um .bar do tipo l33t+zlib."""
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


def _extrair_text_config(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """Extrai texto de configuração (game.cfg) a partir do offset 32."""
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
            "tamanho_arquivo": len(data),
            "tamanho_payload": len(texto),
            "caminho_saida": str(out_path),
            "conteudo_tipo": "texto_cfg",
            "preview": texto_str[:200],
        }]
    return []


def _extrair_raw_payload(data: bytes, pasta_saida: Path, nome_base: str, tipo: str) -> List[Dict[str, Any]]:
    """Extrai o payload bruto a partir do offset do cabeçalho."""
    pasta_saida.mkdir(parents=True, exist_ok=True)
    offset = 28
    if len(data) > 12:
        offset_from_header = struct.unpack_from('<I', data, 12)[0]
        if 0 < offset_from_header < len(data):
            offset = offset_from_header

    payload = data[offset:]
    ext = tipo.replace("_", ".")
    out_name = f"{nome_base}{ext}"
    out_path = pasta_saida / out_name
    out_path.write_bytes(payload)

    return [{
        "numero": 0,
        "nome_arquivo": out_name,
        "offset": offset,
        "tamanho_arquivo": len(data),
        "tamanho_payload": len(payload),
        "caminho_saida": str(out_path),
        "conteudo_tipo": tipo,
    }]


def _detect_filename_from_content(data: bytes, fallback_num: int, existing_names: set = None) -> str:
    """Tenta detectar um nome significativo para o arquivo a partir do conteúdo
    ES XML descomprimido (UTF-16LE)."""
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
        description="Extrator AVANÇADO de .bar do Age of Mythology (Retold/Voobly)"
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
    relatorio = {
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
    print("RELATÓRIO DE EXTRAÇÃO .bar (AVANÇADO)")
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
            "# Relatório de Extração .bar — Arquivos Individuais (Avançado)",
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
            linhas.append(f"- Descrição: {r.get('descricao', '')}")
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

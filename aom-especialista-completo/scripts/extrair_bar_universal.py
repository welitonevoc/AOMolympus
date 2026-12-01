#!/usr/bin/env python3
"""
================================================================================
EXTRATOR UNIVERSAL DE ARQUIVOS .bar — Age of Mythology (Retold/Voobly)
================================================================================
Extrator REAL que separa arquivos individuais dentro de cada .bar.

FORMATOS SUPORTADOS:

1. l33t + zlib  → data.bar, data2.bar, godpowers.bar, godpowers2.bar,
                  ppdata.bar, scenarios2.bar
   Estrutura por entrada:
     [l33t: 4 bytes][tamanho_descomprimido: 4 bytes LE][78 9c][dados zlib]
   Cada bloco zlib descomprimido = um arquivo ES XML individual (UTF-16LE).

2. //==          → models.bar, models2.bar, anim.bar, anim2.bin
   Estrutura: índice binário complexo (requer engenharia reversa adicional).
   Extração: payload bruto a partir do offset do cabeçalho.

3. RTS3          → textures.bar, textures2.bar
   Estrutura: formato de textura binário.
   Extração: payload bruto.

4. RIFF WAVE     → sounds.bar, sounds2.bar
   Estrutura: áudio WAV empacotado.
   Extração: payload bruto.

5. CM            → scenarios.bar
   Estrutura: cenário .scn binário.
   Extração: payload bruto.

6. // g          → gamesettings.bar, gamesettings2.bar
   Estrutura: texto de configuração (game.cfg).
   Extração: texto a partir do offset 32.

Uso:
    python extrair_bar_universal.py arquivo.bar pasta_saida/
    python extrair_bar_universal.py /sdcard/aom/data/data.bar ./saida/

Após a extração, cada entrada do tipo l33t+zlib é salva como um arquivo
individual nomeado pelo conteúdo detectado (ex: armybanners.xml, buttonsets.xml).
================================================================================
"""

import argparse
import json
import os
import re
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


# ---------------------------------------------------------------------------
# EXTRATOR TIPO 1: l33t + zlib (múltiplos arquivos individuais)
# ---------------------------------------------------------------------------

def extract_l33t_zlib(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """
    Extrai todos os arquivos individuais de um .bar do tipo l33t+zlib.

    Estrutura:
      Header: 28 bytes (bytes 28-31 = 'l33t')
      Entradas repetidas:
        [l33t: 4 bytes][tamanho_descomprimido: 4 bytes LE][78 9c][dados zlib]

    Cada bloco descomprimido = um arquivo ES XML (UTF-16LE).
    """
    resultados: List[Dict[str, Any]] = []
    pos = 28  # Começar após o cabeçalho global
    entry_num = 0
    existing_names: set = set()

    while pos < len(data) - 8:
        # Procurar próximo marcador l33t
        l33t_pos = data.find(b'l33t', pos)
        if l33t_pos < 0:
            break

        # Ler tamanho descomprimido (4 bytes após o l33t)
        try:
            size_dec = struct.unpack_from('<I', data, l33t_pos + 4)[0]
        except struct.error:
            break

        # Procurar o início dos dados zlib (78 9c) após o l33t + tamanho
        zlib_start = data.find(b'\x78\x9c', l33t_pos + 8)
        if zlib_start < 0:
            # Não encontrou zlib, pular este l33t
            pos = l33t_pos + 4
            entry_num += 1
            continue

        # Descomprimir os dados zlib
        try:
            d = zlib.decompressobj()
            decompressed = d.decompress(data[zlib_start:])
            consumed = len(data[zlib_start:]) - len(d.unused_data)
        except zlib.error:
            pos = l33t_pos + 4
            entry_num += 1
            continue

        # Tentar identificar o nome do arquivo a partir do conteúdo descomprimido
        # Os dados são ES XML em UTF-16LE. Procurar a primeira string significativa.
        detected_name = _detect_filename_from_content(decompressed, entry_num, existing_names)

        # Salvar o arquivo descomprimido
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

        # Próxima entrada começa após o final dos dados zlib
        pos = zlib_start + consumed
        entry_num += 1

    return resultados


def _detect_filename_from_content(data: bytes, fallback_num: int, existing_names: set = None) -> str:
    """
    Tenta detectar um nome significativo para o arquivo a partir do conteúdo
    ES XML descomprimido (UTF-16LE).
    
    Se existing_names for fornecido, garante que o nome retornado seja único
    adicionando sufixos numéricos (_1, _2, etc.) quando necessário.
    """
    import re

    # Procurar strings UTF-16LE (caractere ASCII seguido de 0x00)
    matches = re.finditer(rb'([ -~]\x00){3,}', data[:500])
    best_name = None
    best_len = 0

    for m in matches:
        try:
            s = m.group().decode('utf-16le', errors='replace').replace('\x00', '').strip()
            # Filtrar strings que parecem nomes de seções XML/protox
            if len(s) > best_len and len(s) >= 3:
                # Ignorar strings genéricas
                if s.lower() not in ('true', 'false', 'null', 'none', 'yes', 'no'):
                    best_name = s
                    best_len = len(s)
        except Exception:
            continue

    if best_name:
        # Sanitizar para uso como nome de arquivo
        safe = re.sub(r'[^\w\-_]', '_', best_name)
        base_name = safe[:50] if safe else f"entry_{fallback_num}"
    else:
        base_name = f"entry_{fallback_num}"

    # Se existem nomes já usados, adicionar sufixo numérico para evitar colisão
    if existing_names is not None:
        if base_name not in existing_names:
            existing_names.add(base_name)
            return base_name
        # Encontrar próximo sufixo disponível
        counter = 1
        while f"{base_name}_{counter}" in existing_names:
            counter += 1
        unique_name = f"{base_name}_{counter}"
        existing_names.add(unique_name)
        return unique_name

    return base_name


# ---------------------------------------------------------------------------
# EXTRATOR TIPO 2-6: payload bruto ou texto
# ---------------------------------------------------------------------------

def extract_raw_payload(data: bytes, pasta_saida: Path, nome_base: str, tipo: str) -> List[Dict[str, Any]]:
    """Extrai o payload bruto a partir do offset do cabeçalho."""
    pasta_saida.mkdir(parents=True, exist_ok=True)

    # Tentar usar o offset do cabeçalho (campo 12-15)
    offset = 28  # fallback: depois do magic
    if len(data) >= 16:
        offset_from_header = struct.unpack_from('<I', data, 12)[0]
        if 0 < offset_from_header < len(data):
            offset = offset_from_header

    payload = data[offset:]
    ext = tipo.replace("_", ".")
    out_name = f"{nome_base}.{ext}"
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


def extract_text_config(data: bytes, pasta_saida: Path, nome_base: str) -> List[Dict[str, Any]]:
    """Extrai texto de configuração (game.cfg) a partir do offset 32."""
    pasta_saida.mkdir(parents=True, exist_ok=True)

    # O texto começa depois do magic "// g" na posição 32
    offset = 32
    if len(data) > offset:
        texto = data[offset:]
        # Tentar decodificar como UTF-8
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


# ---------------------------------------------------------------------------
# LEITURA DE CABEÇALHO
# ---------------------------------------------------------------------------

def ler_cabecalho(data: bytes) -> Optional[Dict[str, Any]]:
    """Interpreta os primeiros 32 bytes do cabeçalho de um .bar."""
    if len(data) < 32:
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

    # Normalizar magic conhecido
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
        "desc": f"Formato desconhecido (magic={magic_str})",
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
# EXTRATOR PRINCIPAL
# ---------------------------------------------------------------------------

def extrair_bar(caminho: Path, pasta_saida: Path) -> Dict[str, Any]:
    """Inspeciona e extrai um único arquivo .bar de verdade."""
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
        arquivos = extract_l33t_zlib(data, pasta_saida, nome_base)
    elif extractor_nome == "extract_text_config":
        arquivos = extract_text_config(data, pasta_saida, nome_base)
    else:
        arquivos = extract_raw_payload(data, pasta_saida, nome_base, cab.get("tipo", "desconhecido"))

    resultado["arquivos_extraidos"] = arquivos
    resultado["total_arquivos_extraidos"] = len(arquivos)

    return resultado


# ---------------------------------------------------------------------------
# LINHA DE COMANDO
# ---------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(
        description="Extrator REAL de .bar do Age of Mythology — separa arquivos individuais"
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
        res = extrair_bar(caminho, pasta_saida)
        resultados.append(res)

    # Relatório consolidado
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
    print("RELATÓRIO DE EXTRAÇÃO .bar (EXTRATOS INDIVIDUAIS)")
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
        for a in r["arquivos_extraidos"][:5]:
            print(f"      - {a['nome_arquivo']} ({a.get('tamanho_descomprimido', a.get('tamanho_payload', 0))} bytes)")
        if r["total_arquivos_extraidos"] > 5:
            print(f"      ... e mais {r['total_arquivos_extraidos'] - 5} arquivos")

    if args.json:
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.json}")

    if args.markdown:
        linhas = [
            "# Relatório de Extração .bar — Arquivos Individuais",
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
                tamanho = a.get('tamanho_descomprimido', a.get('tamanho_payload', 0))
                linhas.append(f"  - {a['nome_arquivo']} ({tamanho} bytes)")
            linhas.append(f"")

        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

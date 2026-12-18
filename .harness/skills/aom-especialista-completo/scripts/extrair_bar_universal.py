#!/usr/bin/env python3
"""
================================================================================
EXTRATOR UNIVERSAL DE ARQUIVOS .bar — Age of Mythology (Retold/Voobly)
================================================================================
Suporta todos os 18 arquivos .bar encontrados em /sdcard/aom/:

1. l33t + zlib        → data.bar, data2.bar, godpowers.bar, godpowers2.bar
2. //====             → models.bar, models2.bar, anim.bar, anim2.bar
3. CM (binário)       → scenarios.bar, scenarios2.bar
4. RTS3               → textures.bar, textures2.bar
5. RIFF WAVE          → sounds.bar, sounds2.bar
6. // game.cfg        → gamesettings.bar, gamesettings2.bar

Estratégia:
  1. Lê o cabeçalho de 24 bytes para identificar o tipo
  2. Procura por assinaturas conhecidas no arquivo
  3. Para l33t+zlib: descomprime o payload zlib
  4. Para outros: extrai o payload cru a partir do offset detectado
  5. Detecta se o conteúdo contém .xs ou .xml (assinaturas de texto)

Uso:
    python extrair_bar_universal.py arquivo.bar pasta_saida/
================================================================================
"""

import argparse
import json
import struct
import sys
import zlib
from pathlib import Path
from typing import Any, Dict, List, Optional


# ---------------------------------------------------------------------------
# Assinaturas binárias para detecção de tipo de conteúdo
# ---------------------------------------------------------------------------
ASSINATURAS_TIPO = [
    (b'\x78\x9c', 'zlib_comprimido', 'Dados comprimidos com zlib'),
    (b'RIFF', 'riff_wave', 'Áudio WAV (RIFF)'),
    (b'//====', 'granny_model', 'Modelo Granny (.gr2/.grn)'),
    (b'RTS3', 'rts3_textura', 'Textura RTS3'),
    (b'CM\x00', 'cenario_scn', 'Cenário .scn binário'),
    (b'// g', 'config_texto', 'Configuração de texto (.cfg)'),
]

# Assinaturas de texto XS / XML para detecção dentro de binários
ASSINATURAS_XS_XML = [
    b'<trigger',
    b'</trigger>',
    b'void main',
    b'trUnitCreate',
    b'rmDefineClass',
    b'<?xml',
    b'<Condition',
    b'<Effect>',
    b'trQuestVar',
    b'kbUnitQuery',
    b'xAddDatabaseRecord',
    b'rmPlaceObjectDef',
    b'trSoundPlay',
    b'trCameraCut',
    b'trPlayMovie',
    b'trLetterBox',
]


def ler_cabecalho_24_bytes(data: bytes) -> Dict[str, Any]:
    """Interpreta os primeiros 24 bytes do cabeçalho."""
    if len(data) < 24:
        return {"erro": "arquivo_muito_pequeno", "tamanho": len(data)}

    # Bytes 0-7: zeros/padding
    # Bytes 8-11: campo1 (uint32 LE)
    campo1 = struct.unpack_from('<I', data, 8)[0]
    # Bytes 12-15: campo2 (uint32 LE) - frequentemente offset do payload
    campo2 = struct.unpack_from('<I', data, 12)[0]
    # Bytes 16-19: campo3 (uint32 LE)
    campo3 = struct.unpack_from('<I', data, 16)[0]
    # Bytes 20-23: campo4 (uint32 LE)
    campo4 = struct.unpack_from('<I', data, 20)[0]
    # Bytes 24-27: versão (uint32 LE, geralmente 8)
    versao = struct.unpack_from('<I', data, 24)[0]
    # Bytes 28-31: magic (4 bytes ASCII)
    magic_bytes = data[28:32]

    try:
        magic_str = magic_bytes.decode('ascii')
    except UnicodeDecodeError:
        magic_str = magic_bytes.hex()

    # Normaliza magic conhecido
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

    return {
        "campo1": campo1,
        "campo2_offset": campo2,
        "campo3": campo3,
        "campo4": campo4,
        "versao": versao,
        "magic": magic_str,
        "magic_norm": magic_norm,
        "tamanho_arquivo": len(data),
    }


def encontrar_assinatura(data: bytes, assinatura: bytes, inicio: int = 0) -> int:
    """Encontra a primeira ocorrência de uma assinatura a partir de um offset."""
    idx = data.find(assinatura, inicio)
    return idx


def extrair_desde_offset(data: bytes, offset: int) -> bytes:
    """Extrai dados a partir de um offset até o final do arquivo."""
    if offset < 0 or offset >= len(data):
        return b""
    return data[offset:]


def detectar_tipo_por_assinatura(data: bytes) -> List[Dict[str, Any]]:
    """Procura por assinaturas conhecidas em todo o arquivo."""
    encontrados = []
    for ass, tipo, desc in ASSINATURAS_TIPO:
        idx = data.find(ass)
        if idx >= 0:
            encontrados.append({
                "assinatura": ass.decode('ascii', errors='replace'),
                "tipo": tipo,
                "descricao": desc,
                "posicao": idx,
            })
    return encontrados


def detectar_xs_xml_em_bytes(data: bytes) -> List[str]:
    """Detecta assinaturas de XS/XML dentro de bytes."""
    encontradas: List[str] = []
    for ass in ASSINATURAS_XS_XML:
        if ass in data:
            encontradas.append(ass.decode('ascii', errors='replace'))
    return encontradas


def extrair_strings_legiveis(data: bytes, min_len: int = 6, limite: int = 50) -> List[str]:
    """Extrai strings legíveis (ASCII) de um blob binário."""
    strings: List[str] = []
    atual = bytearray()
    for b in data:
        if 32 <= b <= 126:
            atual.append(b)
        else:
            if len(atual) >= min_len:
                try:
                    strings.append(atual.decode('ascii'))
                except UnicodeDecodeError:
                    pass
            atual = bytearray()
            if len(strings) >= limite:
                break
    if len(atual) >= min_len and len(strings) < limite:
        try:
            strings.append(atual.decode('ascii'))
        except UnicodeDecodeError:
            pass
    return strings


def tentar_descomprimir_zlib(data: bytes) -> Optional[bytes]:
    """Tenta descomprimir dados zlib a partir de qualquer posição."""
    # Procura por header zlib 78 9c
    idx = data.find(b'\x78\x9c')
    if idx < 0:
        return None
    try:
        return zlib.decompress(data[idx:])
    except zlib.error:
        # Tenta com wbits negativo (raw deflate)
        try:
            return zlib.decompress(data[idx:], -15)
        except zlib.error:
            return None


def inspecionar_bar(caminho: Path, pasta_saida: Path) -> Dict[str, Any]:
    """Inspeciona e extrai um único arquivo .bar."""
    try:
        data = caminho.read_bytes()
    except Exception as e:
        return {"arquivo": str(caminho), "erro": f"nao_pode_ler: {e}"}

    cab = ler_cabecalho_24_bytes(data)

    resultado: Dict[str, Any] = {
        "arquivo": str(caminho),
        "nome": caminho.name,
        "tamanho_total": cab.get("tamanho_arquivo", 0),
        "cabecalho": cab,
    }

    if "erro" in cab:
        resultado["erro"] = cab["erro"]
        return resultado

    # Detecta tipo por assinatura binária
    assinaturas_encontradas = detectar_tipo_por_assinatura(data)
    resultado["assinaturas_binarias"] = assinaturas_encontradas

    # Determina o tipo principal
    tipo_principal = "desconhecido"
    payload_extraido: Optional[bytes] = None
    offset_payload_usado = None
    metodo_extracao = "nenhum"

    if cab["magic_norm"] == "l33t":
        # Protox/techtree comprimido com zlib
        tipo_principal = "protox_techtree_zlib"
        descomprimido = tentar_descomprimir_zlib(data)
        if descomprimido is not None:
            payload_extraido = descomprimido
            metodo_extracao = "zlib_descomprimido"
            offset_payload_usado = data.find(b'\x78\x9c')
        else:
            # Fallback: extrai a partir do offset do cabeçalho
            offset = cab["campo2_offset"]
            if 0 < offset < len(data):
                payload_extraido = data[offset:]
                offset_payload_usado = offset
                metodo_extracao = "offset_cabecalho"
            else:
                payload_extraido = data[32:]  # depois do magic l33t
                offset_payload_usado = 32
                metodo_extracao = "depois_magic"

    elif cab["magic_norm"] == "//==":
        tipo_principal = "modelos_animacoes_granny"
        # Tenta extrair a partir do offset do cabeçalho ou depois do magic
        offset = cab["campo2_offset"]
        if 0 < offset < len(data):
            payload_extraido = data[offset:]
            offset_payload_usado = offset
            metodo_extracao = "offset_cabecalho"
        else:
            payload_extraido = data[32:]
            offset_payload_usado = 32
            metodo_extracao = "depois_magic"

    elif cab["magic_norm"] == "CM":
        tipo_principal = "cenario_scn_binario"
        offset = cab["campo2_offset"]
        if 0 < offset < len(data):
            payload_extraido = data[offset:]
            offset_payload_usado = offset
            metodo_extracao = "offset_cabecalho"
        else:
            payload_extraido = data[32:]
            offset_payload_usado = 32
            metodo_extracao = "depois_magic"

    elif cab["magic_norm"] == "RTS3":
        tipo_principal = "textura_rts3"
        offset = cab["campo2_offset"]
        if 0 < offset < len(data):
            payload_extraido = data[offset:]
            offset_payload_usado = offset
            metodo_extracao = "offset_cabecalho"
        else:
            payload_extraido = data[32:]
            offset_payload_usado = 32
            metodo_extracao = "depois_magic"

    elif cab["magic_norm"] == "RIFF":
        tipo_principal = "audio_wav_riff"
        offset = cab["campo2_offset"]
        if 0 < offset < len(data):
            payload_extraido = data[offset:]
            offset_payload_usado = offset
            metodo_extracao = "offset_cabecalho"
        else:
            # RIFF começa onde a assinatura é encontrada
            idx = data.find(b'RIFF')
            if idx >= 0:
                payload_extraido = data[idx:]
                offset_payload_usado = idx
                metodo_extracao = "assinatura_riff"
            else:
                payload_extraido = data[32:]
                offset_payload_usado = 32
                metodo_extracao = "depois_magic"

    elif cab["magic_norm"] == "// ga":
        tipo_principal = "config_texto_cfg"
        # Texto começa depois do magic
        payload_extraido = data[32:]
        offset_payload_usado = 32
        metodo_extracao = "depois_magic"

    else:
        # Fallback genérico
        tipo_principal = "desconhecido"
        offset = cab["campo2_offset"]
        if 0 < offset < len(data):
            payload_extraido = data[offset:]
            offset_payload_usado = offset
            metodo_extracao = "offset_cabecalho"
        else:
            payload_extraido = data[32:]
            offset_payload_usado = 32
            metodo_extracao = "apos_cabecalho"

    resultado["tipo_principal"] = tipo_principal
    resultado["metodo_extracao"] = metodo_extracao
    resultado["offset_payload_usado"] = offset_payload_usado

    # Salva o payload extraído
    if payload_extraido is not None and len(payload_extraido) > 0:
        pasta_saida.mkdir(parents=True, exist_ok=True)
        nome_base = caminho.stem
        extensao = tipo_principal.replace("_", ".")
        arquivo_saida = pasta_saida / f"{nome_base}.{extensao}"
        arquivo_saida.write_bytes(payload_extraido)
        resultado["arquivo_extraido"] = str(arquivo_saida)
        resultado["tamanho_payload_extraido"] = len(payload_extraido)

        # Para dados descomprimidos, tenta detectar XS/XML e strings
        dados_para_analise = payload_extraido
        if metodo_extracao == "zlib_descomprimido":
            resultado["tamanho_descomprimido"] = len(dados_para_analise)

        # Detecta XS/XML
        assinaturas_xs = detectar_xs_xml_em_bytes(dados_para_analise)
        if assinaturas_xs:
            resultado["xs_xml_detectado"] = True
            resultado["assinaturas_xs_encontradas"] = assinaturas_xs
        else:
            resultado["xs_xml_detectado"] = False

        # Extrai strings legíveis
        resultado["strings_legiveis"] = extrair_strings_legiveis(
            dados_para_analise, min_len=6, limite=50
        )
    else:
        resultado["xs_xml_detectado"] = False
        resultado["strings_legiveis"] = []

    return resultado


def main():
    ap = argparse.ArgumentParser(
        description="Extrator universal de .bar do Age of Mythology (Retold/Voobly)"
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
        res = inspecionar_bar(caminho, pasta_saida)
        resultados.append(res)

    # Relatório consolidado
    xs_encontrado = [r for r in resultados if r.get("xs_xml_detectado")]
    relatorio = {
        "total_processados": len(resultados),
        "xs_xml_encontrado_em": [r["nome"] for r in xs_encontrado],
        "por_tipo": {},
        "detalhes": resultados,
    }

    for r in resultados:
        tipo = r.get("tipo_principal", "desconhecido")
        if tipo not in relatorio["por_tipo"]:
            relatorio["por_tipo"][tipo] = 0
        relatorio["por_tipo"][tipo] += 1

    print(f"\n{'='*60}")
    print("RELATÓRIO DE EXTRAÇÃO .bar")
    print(f"{'='*60}")
    print(f"Arquivos processados: {relatorio['total_processados']}")
    print(f"\nPor tipo:")
    for tipo, count in relatorio["por_tipo"].items():
        print(f"  {tipo}: {count}")
    print(f"\nArquivos com .xs/.xml detectado: {len(relatorio['xs_xml_encontrado_em'])}")
    for nome in relatorio["xs_xml_encontrado_em"]:
        print(f"  - {nome}")

    if args.json:
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump(relatorio, f, indent=2, ensure_ascii=False)
        print(f"\nRelatório JSON salvo em: {args.json}")

    if args.markdown:
        linhas = [
            "# Relatório de Extração .bar — Age of Mythology",
            f"",
            f"Arquivos processados: {relatorio['total_processados']}",
            f"",
            f"## Por Tipo",
            f"",
        ]
        for tipo, count in relatorio["por_tipo"].items():
            linhas.append(f"- {tipo}: {count}")
        linhas.append(f"")
        linhas.append(f"## Arquivos com .xs/.xml detectado")
        linhas.append(f"")
        if relatorio["xs_xml_encontrado_em"]:
            for nome in relatorio["xs_xml_encontrado_em"]:
                linhas.append(f"- {nome}")
        else:
            linhas.append("- Nenhum")
        linhas.append(f"")
        linhas.append(f"## Detalhes por Arquivo")
        linhas.append(f"")
        for r in resultados:
            linhas.append(f"### {r['nome']}")
            linhas.append(f"- Magic: `{r['cabecalho'].get('magic', 'N/A')}` ({r['cabecalho'].get('magic_norm', 'N/A')})")
            linhas.append(f"- Tipo: {r.get('tipo_principal', 'desconhecido')}")
            linhas.append(f"- Método: {r.get('metodo_extracao', 'N/A')}")
            linhas.append(f"- Offset payload: {r.get('offset_payload_usado', 'N/A')}")
            linhas.append(f"- Tamanho total: {r.get('tamanho_total', 0)} bytes")
            if "tamanho_payload_extraido" in r:
                linhas.append(f"- Tamanho payload extraído: {r['tamanho_payload_extraido']} bytes")
            if "tamanho_descomprimido" in r:
                linhas.append(f"- Tamanho descomprimido: {r['tamanho_descomprimido']} bytes")
            linhas.append(f"- .xs/.xml detectado: {'SIM' if r.get('xs_xml_detectado') else 'não'}")
            if r.get("assinaturas_xs_encontradas"):
                linhas.append(f"  - Assinaturas: {', '.join(r['assinaturas_xs_encontradas'])}")
            if r.get("assinaturas_binarias"):
                linhas.append(f"- Assinaturas binárias encontradas:")
                for ass in r["assinaturas_binarias"]:
                    linhas.append(f"  - `{ass['assinatura']}` ({ass['tipo']}) na posição {ass['posicao']}")
            if r.get("strings_legiveis"):
                linhas.append(f"- Strings legíveis (primeiras 10):")
                for s in r["strings_legiveis"][:10]:
                    linhas.append(f"  - `{s}`")
            linhas.append(f"")

        with open(args.markdown, "w", encoding="utf-8") as f:
            f.write("\n".join(linhas))
        print(f"\nRelatório Markdown salvo em: {args.markdown}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Gera documentação automática a partir dos arquivos do jogo em /sdcard/aom.
Varre protox, techtree, triggers, RMS, IA e gera references/*.md atualizados.

Uso: python gerar_documentacao.py --aom-dir /sdcard/aom --output references/
"""

import argparse
import json
import os
import sys
import zlib
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional

# Reutiliza o parser ES XML (mesmo formato de protox/techtree)
# Importação inline para não depender de outros scripts

def parse_es_xml(data: bytes) -> Dict[str, Any]:
    """Parse simples de ES XML (schema + dados binários)."""
    result = {"schema": [], "records": []}

    # Encontra schema end (primeiro record marker 0x58 0x4E)
    schema_end = 0
    for i in range(0, len(data) - 1, 2):
        if data[i] == 0x58 and data[i + 1] == 0x4E:
            schema_end = i
            break

    if schema_end == 0:
        return result

    # Decoda schema como UTF-16LE
    try:
        schema_text = data[:schema_end].decode('utf-16le')
    except Exception:
        return result

    # Parse fields: field_name + type_code (control char 0x02-0x1F)
    fields = []
    current_name = ''
    for ch in schema_text:
        code = ord(ch)
        if 0x02 <= code <= 0x1F:
            if current_name.strip():
                fields.append((current_name.strip(), code))
            current_name = ''
        elif code >= 0x20 or code in (0x09, 0x0A, 0x0D):
            current_name += ch

    start_idx = 0
    for i, (name, _) in enumerate(fields):
        if name == 'proto':
            start_idx = i
            break

    result["schema"] = fields[start_idx:]
    result["schema_end"] = schema_end
    return result


class DocumentationGenerator:
    def __init__(self, aom_dir: Path, output_dir: Path):
        self.aom_dir = aom_dir
        self.output_dir = output_dir
        self.output_dir.mkdir(parents=True, exist_ok=True)

    def generate_all(self):
        """Gera todas as referências de documentação."""
        print("=== Gerador de Documentação AoM ===")
        print(f"Fonte: {self.aom_dir}")
        print(f"Saída: {self.output_dir}")
        print()

        # 1. Protox
        protox_path = self.aom_dir / "data" / "protox.Voobly Balance Patch 6.0.6.0.1"
        if protox_path.exists():
            self._generate_protox_doc(protox_path)
        else:
            print(f"AVISO: protox não encontrado em {protox_path}")

        # 2. Techtree
        techtree_path = self.aom_dir / "data" / "techtreex.Voobly Balance Patch 6.0.6.0.1"
        if techtree_path.exists():
            self._generate_techtree_doc(techtree_path)
        else:
            print(f"AVISO: techtreex não encontrado em {techtree_path}")

        # 3. Triggers
        trigger_dir = self.aom_dir / "trigger"
        if trigger_dir.exists():
            self._generate_trigger_doc(trigger_dir)
        else:
            print(f"AVISO: pasta trigger não encontrada em {trigger_dir}")

        # 4. RMS
        rm_dir = self.aom_dir / "rm"
        if rm_dir.exists():
            self._generate_rms_doc(rm_dir)
        else:
            print(f"AVISO: pasta rm não encontrada em {rm_dir}")

        # 5. AI
        ai_dir = self.aom_dir / "ai"
        if ai_dir.exists():
            self._generate_ai_doc(ai_dir)
        else:
            print(f"AVISO: pasta ai não encontrada em {ai_dir}")

        # 6. God Powers
        gp_dir = self.aom_dir / "god powers"
        if gp_dir.exists():
            self._generate_godpowers_doc(gp_dir)
        else:
            print(f"AVISO: pasta god powers não encontrada em {gp_dir}")

        print("\nDocumentação gerada com sucesso!")

    def _read_protox(self, path: Path) -> Optional[Dict[str, Any]]:
        """Lê e parseia um arquivo protox/techtree."""
        try:
            with open(path, 'rb') as f:
                data = f.read()
        except Exception as e:
            print(f"Erro ao ler {path}: {e}")
            return None

        if len(data) < 12 or data[:4] != b'l33t':
            print(f"{path} não tem header 'l33t' válido")
            return None

        try:
            decompressed = zlib.decompress(data[8:])
        except Exception as e:
            print(f"Erro ao descomprimir {path}: {e}")
            return None

        return parse_es_xml(decompressed)

    def _generate_protox_doc(self, path: Path):
        """Gera documentação do protox."""
        print(f"[1/6] Gerando proto_sistema.md a partir de {path.name}")
        parsed = self._read_protox(path)
        if not parsed:
            return

        schema = parsed.get("schema", [])
        content = f"""# Sistema de Prototypes (protox) — Age of Mythology

**Arquivo fonte:** `{path.name}`
**Gerado automaticamente:** {{generated_date}}
**Formato:** ES XML (Header 'l33t' + zlib + UTF-16LE schema + binary data)

---

## Schema Extraído ({len(schema)} campos)

| Campo | Type Code | Tipo |
|-------|-----------|------|
"""

        type_names = {
            0x02: 'int', 0x03: 'float', 0x04: 'string', 0x05: 'byte',
            0x06: 'short', 0x07: 'ushort', 0x08: 'int2', 0x09: 'uint',
            0x0A: 'long', 0x0B: 'ref', 0x0C: 'float2', 0x0D: 'int3',
            0x0E: 'string2', 0x0F: 'array', 0x10: 'struct',
        }

        for name, tc in schema:
            tname = type_names.get(tc, f'unknown(0x{tc:02X})')
            content += f"| `{name}` | 0x{tc:02X} | {tname} |\n"

        content += """
---

## Comandos para Inspeção

```bash
# Inspecionar protox completo
python scripts/inspecionar_protox.py {path} --output protox.json

# Filtrar por cultura grega
python scripts/inspecionar_protox.py {path} --culture 0 --format json

# Filtrar unidade específica
python scripts/inspecionar_protox.py {path} --dbid 167 --verbose
```
"""

        out_path = self.output_dir / "proto_sistema.md"
        out_path.write_text(content, encoding="utf-8")
        print(f"  -> {out_path}")

    def _generate_techtree_doc(self, path: Path):
        """Gera documentação do tech tree."""
        print(f"[2/6] Gerando tech_tree.md a partir de {path.name}")
        parsed = self._read_protox(path)
        if not parsed:
            return

        schema = parsed.get("schema", [])
        content = f"""# Tech Tree System (techtreex) — Age of Mythology

**Arquivo fonte:** `{path.name}`
**Gerado automaticamente:** {{generated_date}}
**Formato:** ES XML (mesmo formato do protox)

---

## Schema Extraído ({len(schema)} campos)

| Campo | Type Code | Tipo |
|-------|-----------|------|
"""

        type_names = {
            0x02: 'int', 0x03: 'float', 0x04: 'string', 0x05: 'byte',
            0x06: 'short', 0x07: 'ushort', 0x08: 'int2', 0x09: 'uint',
            0x0A: 'long', 0x0B: 'ref', 0x0C: 'float2', 0x0D: 'int3',
            0x0E: 'string2', 0x0F: 'array', 0x10: 'struct',
        }

        for name, tc in schema:
            tname = type_names.get(tc, f'unknown(0x{tc:02X})')
            content += f"| `{name}` | 0x{tc:02X} | {tname} |\n"

        content += """

---

## Comandos para Inspeção

```bash
# Inspecionar techtreex completo
python scripts/inspecionar_techtree.py {path} --output techtree.json

# Filtrar por cultura grega
python scripts/inspecionar_techtree.py {path} --culture 0 --format json

# Filtrar por idade Heroic
python scripts/inspecionar_techtree.py {path} --age 3 --format json
```
"""

        out_path = self.output_dir / "tech_tree.md"
        out_path.write_text(content, encoding="utf-8")
        print(f"  -> {out_path}")

    def _generate_trigger_doc(self, trigger_dir: Path):
        """Gera documentação de triggers."""
        print(f"[3/6] Gerando trigger_sistema.md a partir de {trigger_dir}")
        xml_files = list(trigger_dir.glob("*.xml")) + list(trigger_dir.glob("*.XMB"))
        content = f"""# Trigger System (XS/XML) — Age of Mythology

**Arquivos fonte:** {trigger_dir.name}/ ({len(xml_files)} arquivos)
**Gerado automaticamente:** {{generated_date}}

## Arquivos Encontrados

"""
        for f in sorted(xml_files):
            content += f"- `{f.name}`\n"

        content += """
---

## Comandos para Validação

```bash
# Validar typetest.xml
python scripts/validar_trigger.py {trigger_dir}/typetest.xml --check-refs

# Validar trigger customizado
python scripts/validar_trigger.py meu_trigger.xml --output report.json
```
"""

        out_path = self.output_dir / "trigger_sistema.md"
        out_path.write_text(content, encoding="utf-8")
        print(f"  -> {out_path}")

    def _generate_rms_doc(self, rm_dir: Path):
        """Gera documentação de RMS."""
        print(f"[4/6] Gerando rms_sistema.md a partir de {rm_dir}")
        xs_files = list(rm_dir.glob("*.xs"))
        xml_files = list(rm_dir.glob("*.xml"))
        content = f"""# Random Map Scripts (RMS) — Age of Mythology

**Arquivos fonte:** {rm_dir.name}/ ({len(xs_files)} .xs, {len(xml_files)} .xml)
**Gerado automaticamente:** {{generated_date}}

## Mapas Encontrados (.xs)

"""
        for f in sorted(xs_files):
            content += f"- `{f.name}`\n"

        content += """
---

## Comandos para Validação

```bash
# Validar mapa RMS
python scripts/validar_rms.py {rm_dir}/acropolis.xs --check-balance

# Validar .xml de configuração
python scripts/validar_rms.py {rm_dir}/randommaps.set
```
"""

        out_path = self.output_dir / "rms_sistema.md"
        out_path.write_text(content, encoding="utf-8")
        print(f"  -> {out_path}")

    def _generate_ai_doc(self, ai_dir: Path):
        """Gera documentação de IA."""
        print(f"[5/6] Gerando ai_sistema.md a partir de {ai_dir}")
        xs_files = list(ai_dir.glob("*.xs"))
        xml_files = list(ai_dir.glob("*.xml"))
        content = f"""# AI System (XS) — Age of Mythology

**Arquivos fonte:** {ai_dir.name}/ ({len(xs_files)} .xs, {len(xml_files)} .xml)
**Gerado automaticamente:** {{generated_date}}

## Scripts de IA Encontrados

"""
        for f in sorted(xs_files):
            content += f"- `{f.name}`\n"

        content += """
---

## Comandos para Validação

```bash
# Validar IA base
python scripts/validar_ai.py {ai_dir}/aomdefaultai.xs --check-queries

# Validar IA customizada
python scripts/validar_ai.py minha_ia.xs --output report.json
```
"""

        out_path = self.output_dir / "ai_sistema.md"
        out_path.write_text(content, encoding="utf-8")
        print(f"  -> {out_path}")

    def _generate_godpowers_doc(self, gp_dir: Path):
        """Gera documentação de god powers."""
        print(f"[6/6] Gerando god_powers.md a partir de {gp_dir}")
        bar_files = list(gp_dir.glob("*.bar"))
        content = f"""# God Powers System — Age of Mythology

**Arquivos fonte:** {gp_dir.name}/ ({len(bar_files)} .bar)
**Gerado automaticamente:** {{generated_date}}

## Arquivos Encontrados

"""
        for f in sorted(bar_files):
            content += f"- `{f.name}`\n"

        content += """
---

## Comandos para Extração

```bash
# Extrair godpowers.bar
python scripts/extrair_bar.py {gp_dir}/godpowers.bar extracted_godpowers/

# Extrair godpowers2.bar
python scripts/extrair_bar.py {gp_dir}/godpowers2.bar extracted_godpowers2/
```
"""

        out_path = self.output_dir / "god_powers.md"
        out_path.write_text(content, encoding="utf-8")
        print(f"  -> {out_path}")


def main():
    ap = argparse.ArgumentParser(description='Gera documentação automática para AoM')
    ap.add_argument('--aom-dir', '-d', default='/sdcard/aom',
                    help='Diretório raiz do AoM (default: /sdcard/aom)')
    ap.add_argument('--output', '-o', default='references',
                    help='Diretório de saída para references (default: references)')
    args = ap.parse_args()

    aom_dir = Path(args.aom_dir)
    output_dir = Path(args.output)

    if not aom_dir.exists():
        print(f"Diretório do AoM não encontrado: {aom_dir}", file=sys.stderr)
        sys.exit(1)

    generator = DocumentationGenerator(aom_dir, output_dir)
    generator.generate_all()


if __name__ == '__main__':
    main()

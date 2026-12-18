#!/usr/bin/env python3
"""
Inspeciona protox binário do Age of Mythology (EE/Retold/Voobly).
Formato: Header 'l33t' + version (4 bytes) + zlib compressed ES XML.
ES XML = Schema (UTF-16LE text) + Data (binary custom format).

Uso:
  python inspecionar_protox.py arquivo.protox [--output saida.json] [--dbid ID] [--culture ID] [--type unit|building|hero|all] [--format json|csv|summary] [--verbose] [--limit N]
"""

import argparse
import json
import struct
import sys
import zlib
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

# ============================================================
# ES XML Parser (Schema from UTF-16LE text + Binary Data)
# ============================================================

class ESXMLParser:
    """Parser para formato ES XML (Ensemble Studios XML)."""

    RECORD_MARKER = 0x4E58  # '乘' em little-endian UTF-16

    # Type codes from schema (matching observed values)
    TYPE_INT = 0x02
    TYPE_FLOAT = 0x03
    TYPE_STRING = 0x04
    TYPE_BYTE = 0x05
    TYPE_SHORT = 0x06
    TYPE_USHORT = 0x07
    TYPE_INT2 = 0x08
    TYPE_UINT = 0x09
    TYPE_LONG = 0x0A
    TYPE_REF = 0x0B      # reference (dbid)
    TYPE_FLOAT2 = 0x0C
    TYPE_INT3 = 0x0D
    TYPE_STRING2 = 0x0E
    TYPE_ARRAY = 0x0F
    TYPE_STRUCT = 0x10
    TYPE_STRING3 = 0x11
    TYPE_STRING4 = 0x12
    TYPE_STRING5 = 0x13
    TYPE_STRING6 = 0x14
    TYPE_STRING7 = 0x15
    TYPE_STRING8 = 0x16
    TYPE_STRING9 = 0x17
    TYPE_STRING10 = 0x18
    TYPE_STRING11 = 0x19
    TYPE_DBID = 0x1A
    TYPE_INT4 = 0x1B
    TYPE_INT5 = 0x1C
    TYPE_INT6 = 0x1D
    TYPE_DISPLAYNAMEID = 0x1E
    TYPE_STRING12 = 0x1F

    TYPE_NAMES = {
        TYPE_INT: 'int', TYPE_FLOAT: 'float', TYPE_STRING: 'string',
        TYPE_BYTE: 'byte', TYPE_SHORT: 'short', TYPE_USHORT: 'ushort',
        TYPE_INT2: 'int2', TYPE_UINT: 'uint', TYPE_LONG: 'long',
        TYPE_REF: 'ref', TYPE_FLOAT2: 'float2', TYPE_INT3: 'int3',
        TYPE_STRING2: 'string2', TYPE_ARRAY: 'array', TYPE_STRUCT: 'struct',
        TYPE_STRING3: 'string3', TYPE_STRING4: 'string4', TYPE_STRING5: 'string5',
        TYPE_STRING6: 'string6', TYPE_STRING7: 'string7', TYPE_STRING8: 'string8',
        TYPE_STRING9: 'string9', TYPE_STRING10: 'string10', TYPE_STRING11: 'string11',
        TYPE_DBID: 'dbid', TYPE_INT4: 'int4', TYPE_INT5: 'int5', TYPE_INT6: 'int6',
        TYPE_DISPLAYNAMEID: 'displaynameid', TYPE_STRING12: 'string12',
    }

    def __init__(self, data: bytes):
        self.data = data
        self.pos = 0
        self.length = len(data)
        self.schema: List[Tuple[str, int]] = []  # [(field_name, type_code), ...]
        self.records: List[Dict[str, Any]] = []

    def parse(self) -> List[Dict[str, Any]]:
        """Parse completo: schema + data."""
        self._parse_schema_from_text()
        self._parse_binary_data()
        return self.records

    def _parse_schema_from_text(self):
        """Parseia schema da seção UTF-16LE text (antes do primeiro record marker)."""
        # Encontra fim do schema (primeiro record marker 0x58 0x4E alinhado em 2 bytes)
        schema_end = 0
        for i in range(0, self.length - 1, 2):
            if self.data[i] == 0x58 and self.data[i + 1] == 0x4E:
                schema_end = i
                break

        if schema_end == 0:
            print("AVISO: Record marker não encontrado", file=sys.stderr)
            return

        # Decoda schema como UTF-16LE
        schema_bytes = self.data[:schema_end]
        try:
            schema_text = schema_bytes.decode('utf-16le')
        except Exception as e:
            print(f"Erro ao decodificar schema UTF-16LE: {e}", file=sys.stderr)
            return

        # Parse fields: field_name (printable chars) + type_code (control char 0x02-0x1F)
        fields = []
        current_name = ''

        for ch in schema_text:
            code = ord(ch)
            if 0x02 <= code <= 0x1F:
                # Type code encontrado
                if current_name.strip():
                    fields.append((current_name.strip(), code))
                current_name = ''
            elif code >= 0x20 or code in (0x09, 0x0A, 0x0D):
                current_name += ch
            # Ignora outros control chars

        # Remove campos de header lixo (antes de 'proto')
        # O schema real começa com 'proto'
        start_idx = 0
        for i, (name, _) in enumerate(fields):
            if name == 'proto':
                start_idx = i
                break

        self.schema = fields[start_idx:]
        self.pos = schema_end  # Posiciona no início dos dados binários

        print(f"Schema parsed: {len(self.schema)} fields (starting from 'proto')")
        for i, (name, tc) in enumerate(self.schema[:10]):
            print(f"  [{i}] {name} = 0x{tc:02X} ({self.TYPE_NAMES.get(tc, 'unknown')})")

    def _parse_binary_data(self):
        """Parseia seção de dados binária."""
        record_count = 0
        max_records = 5000  # Safety limit

        while self.pos + 2 <= self.length and record_count < max_records:
            # Procura record marker (0x58 0x4E)
            if self.data[self.pos] == 0x58 and self.data[self.pos + 1] == 0x4E:
                record = self._parse_record()
                if record:
                    self.records.append(record)
                    record_count += 1
            else:
                self.pos += 1  # Scan byte by byte (not 2-byte aligned in data section)

        print(f"Total records parsed: {record_count}")

    def _parse_record(self) -> Optional[Dict[str, Any]]:
        """Parseia um record individual."""
        # Record marker
        self.pos += 2

        if self.pos + 4 > self.length:
            return None

        # Class ID (uint16) + Flags (uint16)
        class_id = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
        self.pos += 2
        flags = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
        self.pos += 2

        # Padding observado: 8 bytes
        self.pos += 8

        record = {
            '_class_id': class_id,
            '_flags': flags,
        }

        # Parse fields in schema order
        for field_name, type_code in self.schema:
            if self.pos >= self.length:
                break

            # Check for next record marker
            if (self.pos + 1 < self.length and
                self.data[self.pos] == 0x58 and self.data[self.pos + 1] == 0x4E):
                break

            value = self._read_value_by_type(type_code)
            if value is not None:
                record[field_name] = value

        return record

    def _read_value_by_type(self, type_code: int) -> Any:
        """Lê valor do stream binário baseado no type code."""
        if self.pos >= self.length:
            return None

        try:
            # Integer types (4 bytes little-endian)
            if type_code in (self.TYPE_INT, self.TYPE_INT2, self.TYPE_INT3,
                             self.TYPE_INT4, self.TYPE_INT5, self.TYPE_INT6,
                             self.TYPE_DBID, self.TYPE_DISPLAYNAMEID, self.TYPE_REF):
                if self.pos + 4 <= self.length:
                    val = struct.unpack('<i', self.data[self.pos:self.pos + 4])[0]
                    self.pos += 4
                    return val

            # Float types (4 bytes little-endian)
            elif type_code in (self.TYPE_FLOAT, self.TYPE_FLOAT2):
                if self.pos + 4 <= self.length:
                    val = struct.unpack('<f', self.data[self.pos:self.pos + 4])[0]
                    self.pos += 4
                    return round(val, 6)

            # String types: length-prefixed UTF-16LE (uint16 length in chars)
            elif type_code in (self.TYPE_STRING, self.TYPE_STRING2, self.TYPE_STRING3,
                               self.TYPE_STRING4, self.TYPE_STRING5, self.TYPE_STRING6,
                               self.TYPE_STRING7, self.TYPE_STRING8, self.TYPE_STRING9,
                               self.TYPE_STRING10, self.TYPE_STRING11, self.TYPE_STRING12):
                if self.pos + 2 <= self.length:
                    length = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
                    self.pos += 2
                    if length == 0:
                        return ''
                    byte_len = length * 2
                    if self.pos + byte_len <= self.length:
                        s = self.data[self.pos:self.pos + byte_len].decode('utf-16le')
                        self.pos += byte_len
                        return s
                    else:
                        # Truncated
                        self.pos = self.length
                        return ''

            # Byte (1 byte)
            elif type_code == self.TYPE_BYTE:
                val = self.data[self.pos]
                self.pos += 1
                return val

            # Short (2 bytes)
            elif type_code == self.TYPE_SHORT:
                if self.pos + 2 <= self.length:
                    val = struct.unpack('<h', self.data[self.pos:self.pos + 2])[0]
                    self.pos += 2
                    return val

            # UShort (2 bytes)
            elif type_code == self.TYPE_USHORT:
                if self.pos + 2 <= self.length:
                    val = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
                    self.pos += 2
                    return val

            # UInt (4 bytes)
            elif type_code == self.TYPE_UINT:
                if self.pos + 4 <= self.length:
                    val = struct.unpack('<I', self.data[self.pos:self.pos + 4])[0]
                    self.pos += 4
                    return val

            # Array/Struct start - complex, skip for now
            elif type_code in (self.TYPE_ARRAY, self.TYPE_STRUCT):
                # These indicate nested structures. For now, skip and return marker.
                return {'_complex': True, 'type': 'array' if type_code == self.TYPE_ARRAY else 'struct'}

        except Exception as e:
            # On error, try to recover by advancing 1 byte
            self.pos += 1

        return None


# ============================================================
# Protox Inspector (High-level)
# ============================================================

class ProtoxInspector:
    def __init__(self, filepath: str):
        self.filepath = Path(filepath)
        self.raw_data: bytes = b''
        self.decompressed: bytes = b''
        self.records: List[Dict[str, Any]] = []
        self.version: int = 0

    def load(self) -> bool:
        try:
            with open(self.filepath, 'rb') as f:
                self.raw_data = f.read()
        except Exception as e:
            print(f"Erro ao ler arquivo: {e}", file=sys.stderr)
            return False

        if len(self.raw_data) < 12 or self.raw_data[:4] != b'l33t':
            print("Arquivo não é protox válido (header 'l33t' não encontrado)", file=sys.stderr)
            return False

        self.version = struct.unpack('<I', self.raw_data[4:8])[0]
        print(f"Protox version: {self.version} (0x{self.version:X})")

        try:
            self.decompressed = zlib.decompress(self.raw_data[8:])
            print(f"Descomprimido: {len(self.decompressed)} bytes")
        except Exception as e:
            print(f"Erro ao descomprimir zlib: {e}", file=sys.stderr)
            return False

        return True

    def parse(self) -> bool:
        parser = ESXMLParser(self.decompressed)
        try:
            self.records = parser.parse()
            print(f"Records parseados: {len(self.records)}")
        except Exception as e:
            print(f"Erro ao parsear: {e}", file=sys.stderr)
            import traceback
            traceback.print_exc()
            return False
        return True

    def filter(self, dbid: Optional[int] = None,
               culture: Optional[int] = None,
               class_id: Optional[int] = None) -> List[Dict[str, Any]]:
        results = []
        for rec in self.records:
            if dbid is not None and rec.get('dbid') != dbid:
                continue
            if culture is not None and rec.get('allowedculture') != culture:
                continue
            if class_id is not None and rec.get('_class_id') != class_id:
                continue
            results.append(rec)
        return results

    def to_json(self, records: List[Dict[str, Any]]) -> str:
        def clean(obj):
            if isinstance(obj, dict):
                return {k: clean(v) for k, v in obj.items()
                        if not (isinstance(v, dict) and v.get('_complex'))}
            elif isinstance(obj, list):
                return [clean(v) for v in obj]
            elif isinstance(obj, (str, int, float, bool, type(None))):
                return obj
            else:
                return str(obj)
        return json.dumps([clean(r) for r in records], indent=2, ensure_ascii=False)

    def to_csv(self, records: List[Dict[str, Any]]) -> str:
        if not records:
            return ''
        # Campos mais úteis para CSV
        fields = ['dbid', 'displaynameid', 'editornameid', 'initialhitpoints', 'maxhitpoints',
                  'los', 'maxvelocity', 'movementtype', 'trainpoints', 'populationcount',
                  'allowedculture', 'allowedage', 'buildlimit', 'footprint', 'unittype',
                  'carrycapacity', 'icon', 'portraiticon', '_class_id']
        lines = [','.join(fields)]
        for rec in records:
            row = []
            for f in fields:
                val = rec.get(f, '')
                if isinstance(val, float):
                    val = f'{val:.4f}'
                row.append(str(val).replace(',', ';'))
            lines.append(','.join(row))
        return '\n'.join(lines)

    def print_summary(self, records: List[Dict[str, Any]], verbose: bool = False):
        for rec in records:
            dbid = rec.get('dbid', '?')
            name_id = rec.get('displaynameid', rec.get('editornameid', '?'))
            utype = rec.get('unittype', '?')
            hp = rec.get('maxhitpoints', '?')
            cid = rec.get('_class_id', '?')
            cult = rec.get('allowedculture', '?')
            print(f"  DBID: {str(dbid):>5} | NameID: {str(name_id):>5} | Type: {str(utype):12s} | HP: {hp} | Class: {cid} | Culture: {cult}")
            if verbose:
                for k, v in sorted(rec.items()):
                    if not k.startswith('_') and k not in ('flag', 'action', 'armor', 'cost', 'tech', 'train', 'contain', 'param'):
                        print(f"    {k}: {v}")


# ============================================================
# CLI
# ============================================================

def main():
    ap = argparse.ArgumentParser(description='Inspeciona protox do Age of Mythology')
    ap.add_argument('arquivo', help='Arquivo protox (ex: protox.Voobly Balance Patch 6.0.6.0.1)')
    ap.add_argument('--output', '-o', help='Arquivo de saída JSON')
    ap.add_argument('--dbid', '-d', type=int, help='Filtrar por DBID')
    ap.add_argument('--culture', '-c', type=int, choices=[0,1,2,3,4], help='Filtrar por cultura (0=Greek,1=Egyptian,2=Norse,3=Atlantean,4=Chinese)')
    ap.add_argument('--class-id', type=int, help='Filtrar por Class ID interno')
    ap.add_argument('--type', '-t', choices=['unit','building','hero','tech','all'], default='all', help='Tipo de proto (filtro por unittype)')
    ap.add_argument('--format', '-f', choices=['json','csv','summary'], default='summary', help='Formato de saída')
    ap.add_argument('--verbose', '-v', action='store_true', help='Saída detalhada')
    ap.add_argument('--limit', '-l', type=int, default=0, help='Limite de resultados (0=todos)')

    args = ap.parse_args()

    inspector = ProtoxInspector(args.arquivo)
    if not inspector.load():
        sys.exit(1)
    if not inspector.parse():
        sys.exit(1)

    results = inspector.filter(
        dbid=args.dbid,
        culture=args.culture,
        class_id=args.class_id
    )

    # Filtro adicional por unittype se especificado
    if args.type != 'all':
        type_map = {'unit': 'Unit', 'building': 'Building', 'hero': 'Hero', 'tech': 'Tech'}
        target = type_map.get(args.type, args.type)
        results = [r for r in results if str(r.get('unittype', '')).lower() == target.lower()]

    if args.limit > 0:
        results = results[:args.limit]

    print(f"\nResultados: {len(results)}")

    if args.format == 'json':
        output = inspector.to_json(results)
        if args.output:
            with open(args.output, 'w', encoding='utf-8') as f:
                f.write(output)
            print(f"Salvo em {args.output}")
        else:
            print(output)
    elif args.format == 'csv':
        output = inspector.to_csv(results)
        if args.output:
            with open(args.output, 'w', encoding='utf-8') as f:
                f.write(output)
            print(f"Salvo em {args.output}")
        else:
            print(output)
    else:
        inspector.print_summary(results, args.verbose)

    sys.exit(0 if results else 2)


if __name__ == '__main__':
    main()

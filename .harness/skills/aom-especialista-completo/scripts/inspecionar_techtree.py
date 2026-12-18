#!/usr/bin/env python3
"""
Inspeciona techtreex binário do Age of Mythology (mesmo formato ES XML do protox).
Uso: python inspecionar_techtree.py arquivo.techtree [--output saida.json] [--culture ID] [--age ID] [--format json|csv|summary]
"""

import argparse
import json
import struct
import sys
import zlib
from pathlib import Path
from typing import Any, Dict, List, Optional

# Reutiliza o parser ES XML do protox (mesmo formato)
# Copiado/adaptado de inspecionar_protox.py

class ESXMLParser:
    RECORD_MARKER = 0x4E58

    TYPE_INT = 0x02
    TYPE_FLOAT = 0x03
    TYPE_STRING = 0x04
    TYPE_BYTE = 0x05
    TYPE_SHORT = 0x06
    TYPE_USHORT = 0x07
    TYPE_INT2 = 0x08
    TYPE_UINT = 0x09
    TYPE_LONG = 0x0A
    TYPE_REF = 0x0B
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

    def __init__(self, data: bytes):
        self.data = data
        self.pos = 0
        self.length = len(data)
        self.schema: List[tuple] = []
        self.records: List[Dict[str, Any]] = []

    def parse(self) -> List[Dict[str, Any]]:
        self._parse_schema_from_text()
        self._parse_binary_data()
        return self.records

    def _parse_schema_from_text(self):
        schema_end = 0
        for i in range(0, self.length - 1, 2):
            if self.data[i] == 0x58 and self.data[i + 1] == 0x4E:
                schema_end = i
                break

        if schema_end == 0:
            return

        schema_bytes = self.data[:schema_end]
        try:
            schema_text = schema_bytes.decode('utf-16le')
        except Exception:
            return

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

        self.schema = fields[start_idx:]
        self.pos = schema_end

    def _parse_binary_data(self):
        record_count = 0
        max_records = 5000

        while self.pos + 2 <= self.length and record_count < max_records:
            if self.data[self.pos] == 0x58 and self.data[self.pos + 1] == 0x4E:
                record = self._parse_record()
                if record:
                    self.records.append(record)
                    record_count += 1
            else:
                self.pos += 1

    def _parse_record(self) -> Optional[Dict[str, Any]]:
        self.pos += 2

        if self.pos + 4 > self.length:
            return None

        class_id = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
        self.pos += 2
        flags = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
        self.pos += 2
        self.pos += 8  # padding

        record = {'_class_id': class_id, '_flags': flags}

        for field_name, type_code in self.schema:
            if self.pos >= self.length:
                break
            if (self.pos + 1 < self.length and
                self.data[self.pos] == 0x58 and self.data[self.pos + 1] == 0x4E):
                break

            value = self._read_value_by_type(type_code)
            if value is not None:
                record[field_name] = value

        return record

    def _read_value_by_type(self, type_code: int) -> Any:
        if self.pos >= self.length:
            return None

        try:
            if type_code in (self.TYPE_INT, self.TYPE_INT2, self.TYPE_INT3,
                             self.TYPE_INT4, self.TYPE_INT5, self.TYPE_INT6,
                             self.TYPE_DBID, self.TYPE_DISPLAYNAMEID, self.TYPE_REF):
                if self.pos + 4 <= self.length:
                    val = struct.unpack('<i', self.data[self.pos:self.pos + 4])[0]
                    self.pos += 4
                    return val

            elif type_code in (self.TYPE_FLOAT, self.TYPE_FLOAT2):
                if self.pos + 4 <= self.length:
                    val = struct.unpack('<f', self.data[self.pos:self.pos + 4])[0]
                    self.pos += 4
                    return round(val, 6)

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
                        self.pos = self.length
                        return ''

            elif type_code == self.TYPE_BYTE:
                val = self.data[self.pos]
                self.pos += 1
                return val

            elif type_code == self.TYPE_SHORT:
                if self.pos + 2 <= self.length:
                    val = struct.unpack('<h', self.data[self.pos:self.pos + 2])[0]
                    self.pos += 2
                    return val

            elif type_code == self.TYPE_USHORT:
                if self.pos + 2 <= self.length:
                    val = struct.unpack('<H', self.data[self.pos:self.pos + 2])[0]
                    self.pos += 2
                    return val

            elif type_code == self.TYPE_UINT:
                if self.pos + 4 <= self.length:
                    val = struct.unpack('<I', self.data[self.pos:self.pos + 4])[0]
                    self.pos += 4
                    return val

            elif type_code in (self.TYPE_ARRAY, self.TYPE_STRUCT):
                return {'_complex': True, 'type': 'array' if type_code == self.TYPE_ARRAY else 'struct'}

        except Exception:
            pass

        self.pos += 1
        return None


class TechtreeInspector:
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
            print("Arquivo não é techtreex válido (header 'l33t' não encontrado)", file=sys.stderr)
            return False

        self.version = struct.unpack('<I', self.raw_data[4:8])[0]
        print(f"Techtree version: {self.version} (0x{self.version:X})")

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

    def filter(self, culture: Optional[int] = None, age: Optional[int] = None,
               class_id: Optional[int] = None) -> List[Dict[str, Any]]:
        results = []
        for rec in self.records:
            if culture is not None and rec.get('culture') != culture:
                continue
            if age is not None and rec.get('age') != age:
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
        fields = ['dbid', 'displaynameid', 'editornameid', 'age', 'culture', 'god',
                  'cost_food', 'cost_wood', 'cost_gold', 'cost_favor',
                  'researchpoints', 'prereq_count', 'effect_count', '_class_id']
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
            age = rec.get('age', '?')
            cult = rec.get('culture', '?')
            cid = rec.get('_class_id', '?')
            print(f"  DBID: {str(dbid):>5} | NameID: {str(name_id):>5} | Age: {age} | Culture: {cult} | Class: {cid}")
            if verbose:
                for k, v in sorted(rec.items()):
                    if not k.startswith('_') and k not in ('prereqs', 'effects', 'cost'):
                        print(f"    {k}: {v}")


def main():
    ap = argparse.ArgumentParser(description='Inspeciona techtreex do Age of Mythology')
    ap.add_argument('arquivo', help='Arquivo techtreex (ex: techtreex.Voobly Balance Patch 6.0.6.0.1)')
    ap.add_argument('--output', '-o', help='Arquivo de saída JSON')
    ap.add_argument('--culture', '-c', type=int, choices=[0,1,2,3,4], help='Filtrar por cultura (0=Greek,1=Egyptian,2=Norse,3=Atlantean,4=Chinese)')
    ap.add_argument('--age', '-a', type=int, choices=[1,2,3,4,5], help='Filtrar por idade (1=Archaic,2=Classical,3=Heroic,4=Mythic,5=Titan)')
    ap.add_argument('--class-id', type=int, help='Filtrar por Class ID interno')
    ap.add_argument('--format', '-f', choices=['json','csv','summary'], default='summary', help='Formato de saída')
    ap.add_argument('--verbose', '-v', action='store_true', help='Saída detalhada')
    ap.add_argument('--limit', '-l', type=int, default=0, help='Limite de resultados (0=todos)')

    args = ap.parse_args()

    inspector = TechtreeInspector(args.arquivo)
    if not inspector.load():
        sys.exit(1)
    if not inspector.parse():
        sys.exit(1)

    results = inspector.filter(
        culture=args.culture,
        age=args.age,
        class_id=args.class_id
    )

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

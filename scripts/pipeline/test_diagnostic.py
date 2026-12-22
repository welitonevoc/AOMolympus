#!/usr/bin/env python3
import sys
sys.path.insert(0, '.')
from extrair_bar import diagnostico
import pathlib

p = pathlib.Path('data.bar')
result = diagnostico(p)
import json
print(json.dumps(result, indent=2))
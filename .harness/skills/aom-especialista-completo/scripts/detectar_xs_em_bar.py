#!/usr/bin/env python3
"""
Detecta se um arquivo .bar do Age of Mythology contém arquivos .xs ou .xml
(trigger, RMS, IA, etc.) empacotados internamente.

Uso:
    python detectar_xs_em_bar.py arquivo.bar [arquivo2.bar ...]

Saída:
    arquivo.bar: PODE CONTER .xs/.xml   (assinaturas encontradas)
    arquivo.bar: Não detectado          (sem assinaturas)
"""

import sys
from pathlib import Path


# Assinaturas que indicam presença de XS/XML dentro do binário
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
]


def contem_xs_ou_xml(bar_path: str) -> bool:
    """Verifica se o .bar contém assinaturas de XS ou XML."""
    try:
        data = Path(bar_path).read_bytes()
    except Exception as e:
        print(f"Erro ao ler {bar_path}: {e}", file=sys.stderr)
        return False

    for ass in ASSINATURAS_XS_XML:
        if ass in data:
            return True
    return False


def main():
    if len(sys.argv) < 2:
        print("Uso: python detectar_xs_em_bar.py arquivo.bar [arquivo2.bar ...]")
        sys.exit(1)

    for bar in sys.argv[1:]:
        tem = contem_xs_ou_xml(bar)
        status = "PODE CONTER .xs/.xml" if tem else "Não detectado"
        print(f"{bar}: {status}")


if __name__ == '__main__':
    main()

#!/usr/bin/env python3
"""
Parser v2: lida com braces aninhados corretamente
"""
import json
import re
from pathlib import Path

def extract_balanced_braces(text, start_idx):
    """Extrai conteúdo entre braces balanceados a partir de start_idx (que deve ser um '{')"""
    if text[start_idx] != '{':
        return None, start_idx
    depth = 0
    for i in range(start_idx, len(text)):
        if text[i] == '{':
            depth += 1
        elif text[i] == '}':
            depth -= 1
            if depth == 0:
                return text[start_idx+1:i], i+1  # conteúdo sem as braces externas
    return None, start_idx

def parse_anim_file_v2(filepath):
    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    
    # 1. Animações: anim <Nome>
    animations = re.findall(r'^anim\s+(\S+)', content, re.MULTILINE)
    
    # 2. Defines com parser de braces balanceados
    defines = {}
    # Encontra todos os "define <nome> {"
    for match in re.finditer(r'define\s+(\w+)\s*{', content):
        define_name = match.group(1)
        brace_start = match.end() - 1  # posição do '{'
        define_content, _ = extract_balanced_braces(content, brace_start)
        if define_content is None:
            continue
        
        # Dentro do define: procura "set hotspot { ... }" com braces balanceados
        visuals = []
        logic = []
        
        # TechLogic/CarryTypeLogic/TargetLogic (no nível do define)
        for logic_match in re.finditer(r'(TechLogic|CarryTypeLogic|TargetLogic)\s+([^\n{}]+)', define_content):
            logic.append({'type': logic_match.group(1), 'value': logic_match.group(2).strip()})
        
        # Procura set hotspot { ... } aninhados
        pos = 0
        while True:
            hs_match = re.search(r'set\s+hotspot\s*{', define_content[pos:])
            if not hs_match:
                break
            hs_start = pos + hs_match.end() - 1
            hs_content, next_pos = extract_balanced_braces(define_content, hs_start)
            if hs_content is None:
                pos = hs_start + 1
                continue
            # Dentro do hotspot: procura version { Visual ... }
            ver_match = re.search(r'version\s*{', hs_content)
            if ver_match:
                ver_start = ver_match.end() - 1
                ver_content, _ = extract_balanced_braces(hs_content, ver_start)
                if ver_content:
                    vis_matches = re.findall(r'Visual\s+([^\n{}]+)', ver_content)
                    visuals.extend([v.strip() for v in vis_matches])
            pos = pos + next_pos
        
        defines[define_name] = {
            'visuals': list(set(visuals)),
            'logic': logic
        }
    
    # 3. CultureLogic
    cultures = re.findall(r'CultureLogic\s+([\w/]+)', content)
    
    # 4. Visual references (no nível raiz)
    visuals = re.findall(r'Visual\s+([^\n{}]+)', content)
    
    # 5. Connections em animações: connect <socket> <define> hotspot
    connections = re.findall(r'connect\s+(\S+)\s+(\S+)\s+hotspot', content)
    
    # 6. Imports
    imports = re.findall(r'import\s+([^\n]+)', content)
    
    return {
        'animations': sorted(list(set(animations))),
        'defines': defines,
        'cultures': sorted(list(set(cultures))),
        'visuals': sorted(list(set([v.strip() for v in visuals]))),
        'connections': [{'socket': s, 'define': d} for s, d in connections],
        'imports': [i.strip() for i in imports]
    }

# Testar no villager greek
test_file = Path('extraido/anim2/villager greek_anim.txt')
result = parse_anim_file_v2(test_file)

print(f"Animações ({len(result['animations'])}): {result['animations']}")
print(f"\nDefines ({len(result['defines'])}):")
for dname, dinfo in result['defines'].items():
    print(f"  {dname}: visuals={dinfo['visuals']}, logic={dinfo['logic']}")
print(f"\nConnections: {result['connections'][:10]}")
print(f"Imports: {result['imports']}")
print(f"Cultures: {result['cultures']}")
print(f"Visuals (root): {result['visuals'][:5]}")
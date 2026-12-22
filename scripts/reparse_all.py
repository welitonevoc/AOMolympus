#!/usr/bin/env python3
import json, re
from pathlib import Path

def extract_balanced_braces(text, start_idx):
    if text[start_idx] != '{': return None, start_idx
    depth = 0
    for i in range(start_idx, len(text)):
        if text[i] == '{': depth += 1
        elif text[i] == '}':
            depth -= 1
            if depth == 0: return text[start_idx+1:i], i+1
    return None, start_idx

def parse_anim_file(filepath):
    with open(filepath, 'r', encoding='utf-8', errors='ignore') as f:
        content = f.read()
    animations = re.findall(r'^anim\s+(\S+)', content, re.MULTILINE)
    defines = {}
    for match in re.finditer(r'define\s+(\w+)\s*{', content):
        define_name = match.group(1)
        brace_start = match.end() - 1
        define_content, _ = extract_balanced_braces(content, brace_start)
        if define_content is None: continue
        visuals = []
        logic = []
        for logic_match in re.finditer(r'(TechLogic|CarryTypeLogic|TargetLogic)\s+([^\n{}]+)', define_content):
            logic.append({'type': logic_match.group(1), 'value': logic_match.group(2).strip()})
        pos = 0
        while True:
            hs_match = re.search(r'set\s+hotspot\s*{', define_content[pos:])
            if not hs_match: break
            hs_start = pos + hs_match.end() - 1
            hs_content, next_pos = extract_balanced_braces(define_content, hs_start)
            if hs_content is None:
                pos = hs_start + 1
                continue
            ver_match = re.search(r'version\s*{', hs_content)
            if ver_match:
                ver_start = ver_match.end() - 1
                ver_content, _ = extract_balanced_braces(hs_content, ver_start)
                if ver_content:
                    vis_matches = re.findall(r'Visual\s+([^\n{}]+)', ver_content)
                    visuals.extend([v.strip() for v in vis_matches])
            pos = pos + next_pos
        defines[define_name] = {'visuals': list(set(visuals)), 'logic': logic}
    cultures = re.findall(r'CultureLogic\s+([\w/]+)', content)
    visuals = re.findall(r'Visual\s+([^\n{}]+)', content)
    connections = re.findall(r'connect\s+(\S+)\s+(\S+)\s+hotspot', content)
    imports = re.findall(r'import\s+([^\n]+)', content)
    return {'animations': sorted(list(set(animations))), 'defines': defines, 'cultures': sorted(list(set(cultures))), 'visuals': sorted(list(set([v.strip() for v in visuals]))), 'connections': [{'socket': s, 'define': d} for s, d in connections], 'imports': [i.strip() for i in imports]}

anim_dir = Path('extraido/anim')
anim2_dir = Path('extraido/anim2')
mapping = {}
for folder, version in [(anim_dir, 'EE'), (anim2_dir, 'Titans')]:
    for file in folder.glob('*_anim.txt'):
        if file.name.startswith('!'): continue
        unit_name = file.stem.replace('_anim', '').replace(' ', '_').lower()
        try:
            parsed = parse_anim_file(file)
            if unit_name not in mapping: mapping[unit_name] = {'versions': {}}
            mapping[unit_name]['versions'][version] = parsed
            mapping[unit_name]['source_file'] = str(file)
        except Exception as e: print(f'Erro {file}: {e}')

with open('data/pipeline/anim_unit_mapping.json', 'w', encoding='utf-8') as f:
    json.dump(mapping, f, indent=2, ensure_ascii=False)
print(f'Mapping: {len(mapping)} unidades')
#!/usr/bin/env python3
"""
Consolida animações de vilão por civilização em um único GLB com múltiplos AnimationClips.

Lê os manifest.json de cada civilização, carrega cada GLB de animação separada,
e cria um único GLB por civilização contendo todas as animações (idle, walk, gather,
attack, death, pray, build, gather_bush, gather_hunt, gather_wood, gather_gold, etc.).
"""

import json
import os
import shutil
from pathlib import Path
from pygltflib import GLTF2

# Mapeamento de civilização -> pasta
CIVILIZATIONS = {
    "greek": "models/civilizations/greek/villager_greek",
    "egyptian": "models/civilizations/egyptian/villager_egyptian",
    "norse": "models/civilizations/norse/villager_norse",
    "atlantean": "models/civilizations/atlantean/villager_atlantean",
    "atlantean_hero": "models/civilizations/atlantean/villager_atlantean_hero",
    "aztec": "models/civilizations/aztec/villager_aztec",
    "aztec_female": "models/civilizations/aztec/villager_female_aztec",
}

WORKSPACE = Path("/storage/emulated/0/Documents/age of mythology olympus")
OUTPUT_DIR = WORKSPACE / "models" / "civilizations_consolidated"

def load_manifest(civ_path: Path) -> dict:
    manifest_path = civ_path / "manifest.json"
    if manifest_path.exists():
        with open(manifest_path) as f:
            return json.load(f)
    return {}

def load_glb_animations(glb_path: Path):
    """Carrega um GLB e retorna (scene, animation_clips)"""
    gltf = GLTF2().load(glb_path)
    animations = []
    for anim in gltf.animations or []:
        animations.append(anim)
    return gltf, animations

def consolidate_civilization(civ_name: str, civ_rel_path: str):
    """Consolida todas as animações de uma civilização em um único GLB"""
    civ_path = WORKSPACE / civ_rel_path
    manifest = load_manifest(civ_path)
    
    if not manifest:
        print(f"⚠️  {civ_name}: manifest.json não encontrado")
        return
    
    animations_dict = manifest.get("animations", {})
    if not animations_dict:
        print(f"⚠️  {civ_name}: nenhuma animação no manifest")
        return
    
    print(f"\n{'='*60}")
    print(f"Consolidando: {civ_name}")
    print(f"{'='*60}")
    
    # Carrega o modelo base (primeiro GLB disponível ou base.glb)
    base_glb_rel = manifest.get("base", f"{civ_name}_base.glb")
    base_glb_path = civ_path / base_glb_rel
    
    # Tenta encontrar qualquer GLB como base
    base_gltf = None
    if base_glb_path.exists():
        base_gltf = GLTF2().load(base_glb_path)
    else:
        # Procura por qualquer .glb na pasta
        for f in civ_path.glob("*.glb"):
            base_gltf = GLTF2().load(f)
            base_glb_path = f
            break
    
    if base_gltf is None:
        print(f"❌ {civ_name}: nenhum GLB base encontrado")
        return
    
    print(f"  Modelo base: {base_glb_path.name}")
    
    # Remove animações existentes do base (vamos adicionar nossas próprias)
    base_gltf.animations = []
    
    # Para cada animação no manifest, carrega e adiciona
    for action_name, glb_rel in animations_dict.items():
        glb_path = civ_path / glb_rel
        if not glb_path.exists():
            print(f"  ⚠️  {action_name}: arquivo não encontrado ({glb_rel})")
            continue
        
        try:
            anim_gltf = GLTF2().load(glb_path)
            if anim_gltf.animations:
                for anim in anim_gltf.animations:
                    anim.name = action_name
                    base_gltf.animations.append(anim)
                print(f"  ✅ {action_name}: {len(anim_gltf.animations)} animação(ões) adicionada(s)")
            else:
                print(f"  ⚠️  {action_name}: sem animações no arquivo")
        except Exception as e:
            print(f"  ❌ {action_name}: erro ao carregar - {e}")
    
    # Salva o GLB consolidado
    output_civ_dir = OUTPUT_DIR / civ_name
    output_civ_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_civ_dir / f"{civ_name}_consolidated.glb"
    
    base_gltf.save(output_path)
    print(f"  💾 Salvo: {output_path}")
    print(f"  📊 Total de animações: {len(base_gltf.animations)}")
    
    # Atualiza o manifest para apontar para o arquivo consolidado
    new_manifest = dict(manifest)
    new_manifest["animations"] = {"idle": f"{civ_name}_consolidated.glb"}
    new_manifest["base"] = f"{civ_name}_consolidated.glb"
    new_manifest["consolidated"] = True
    new_manifest["original_manifest"] = manifest
    
    manifest_output_path = output_civ_dir / "manifest.json"
    with open(manifest_output_path, "w") as f:
        json.dump(new_manifest, f, indent=2)
    print(f"  📄 Manifest atualizado: {manifest_output_path}")

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    print("=" * 60)
    print("CONSOLIDAÇÃO DE ANIMAÇÕES POR CIVILIZAÇÃO")
    print("=" * 60)
    
    for civ_name, civ_rel_path in CIVILIZATIONS.items():
        consolidate_civilization(civ_name, civ_rel_path)
    
    print(f"\n{'='*60}")
    print("CONCLUÍDO!")
    print(f"{'='*60}")
    print(f"Arquivos salvos em: {OUTPUT_DIR}")

if __name__ == "__main__":
    main()

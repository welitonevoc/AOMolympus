---
name: godot-animation
description: Animações do Olympus: AnimationPlayer, modelos AoM com morph targets, troca de ação por modelo e animação de morte. Use ao mexer em animação de unidades.
---

# Animação no Olympus

**Arquivos:** `scripts/animation/olympus_animation_director.gd`, `scripts/entities/unit_actor.gd`, `scripts/autoload/model_library.gd`.

## Como funciona (modelos AoM)
- Cada ação (idle, walk, attack, death) é um **GLB separado** em `models/civilizations/<civ>/<unidade>/animations/`, listado no `manifest.json`.
- Usam **morph targets (blend shapes)**, não ossos.
- `ModelLibrary.switch_aom_action(holder, "walk")` **troca a instância inteira** do modelo. Por isso não há blend entre ações e cada troca custa uma instanciação.
- `unit_actor.gd` chama `_set_visual_action("idle"|"walk"|"attack")` conforme o `State`.

## Regras
- Só chame `_set_visual_action` quando a ação **mudar** (o código já ignora se for a mesma).
- Morte: se existir `death` no manifest, use-a antes do `queue_free()`: toque a ação, espere o fim (`animation_finished`), deixe o corpo alguns segundos e então remova. Nunca remova na hora, com exceção de unidades sem `death`.
- Ação ausente no manifest: `switch_aom_action` retorna `false`. Trate o fallback.
- Para modelos novos com **esqueleto** (Skeleton3D), um único GLB com várias animações no `AnimationPlayer` é o caminho; use `play(nome, blend)` com 0,15–0,25 s.
- Não confunda: `unit_actor.gd` e `model_library.gd` são arquivos grandes. O card deve dizer exatamente qual função alterar.

## Checklist
- [ ] Ação nova existe no `manifest.json` e o arquivo `.glb` existe (o verificador checa).
- [ ] Testada no aparelho: sem piscar nem travar na troca.

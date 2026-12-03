---
name: gamedev-router
description: Roteador de tarefas: decide qual frente, skill e arquivos usar em cada pedido, e como dividir em cards pequenos. Use antes de criar ou atribuir um card.
---

# Roteador de Tarefas

## Passo a passo
1. Entenda o pedido e classifique: **Frente 1** (gameplay, engine, IA) ou **Frente 2** (UI, visual, animação, áudio).
2. Escolha a(s) skill(s) da tabela.
3. Liste os **arquivos alvo** (1 a 3). Mais que isso, divida em outro card.
4. Garanta que **duas frentes nunca editam o mesmo arquivo** ao mesmo tempo.
5. Defina o critério objetivo: `python3 scripts/pipeline/verify_olympus.py` verde + teste manual descrito.

## Tabela
| Pedido | Frente | Skills | Arquivos típicos |
|---|---|---|---|
| Combate, habilidades, vida | 1 | `godot-gdscript`, `game-feel` | `unit_actor.gd`, `combat_resolver.gd` |
| IA inimiga | 1 | `game-ai`, `godot-gdscript` | `scripts/ai/*` |
| Sinais entre sistemas | 1 | `godot-signals-groups` | conforme o caso |
| Cenas e nós | 1 | `godot-nodes-scenes` | `scenes/*.tscn` |
| HUD, menus | 2 | `godot-ui-control`, `game-ui-ux` | `scripts/ui/*` |
| Animação de unidade | 2 | `godot-animation` | `unit_actor.gd`, `model_library.gd`, `manifest.json` |
| Sons | 2 | `audio-design` | `audio_director.gd` |
| Dados do AoM original | qualquer | `aom-especialista-completo` | consulta; atualiza a skill se achar erro |

## Atenção
- `unit_actor.gd` e `model_library.gd` misturam áreas. Indique no card **a função** a alterar.
- Mudou `scripts/`, `scenes/` ou `models/civilizations/`? Lembre o `bash sync-to-device.sh`.

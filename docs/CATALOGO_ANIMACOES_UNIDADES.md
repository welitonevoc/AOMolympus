# 📋 Catálogo de Animações de Unidades — Age of Mythology: Olympus

**Objetivo:** referência para criação de novos personagens. Cada animação listada com o nome exato usado no Godot, se é loop, evento/som associado, o que faz no jogo e qual função do `unit_actor.gd` a dispara.

**Fontes:** `unit_pipeline_lookup.json`, `anim_states.json`, `unit_actor.gd` (linhas 1–1673), `manifest.json` de unidades existentes.

---

## 1. Como o sistema de animação funciona no código

### Estados da unidade (`enum State` em `unit_actor.gd`)

| Estado | Valor | Quando é usado |
|--------|-------|----------------|
| `IDLE` | 0 | Unidade parada, sem ação |
| `MOVING` | 1 | Unidade se deslocando para um alvo |
| `GATHERING` | 2 | Aldeão coletando recurso |
| `RETURNING` | 3 | Aldeão entregando recurso no depósito |
| `BUILDING` | 4 | Aldeão construindo edifício |
| `ATTACKING` | 5 | Unidade em combate corpo a corpo ou à distância |
| `PRAYING` | 6 | Aldeão orando no templo (gera Favor) |

### Função que mapeia ação → animação (`_set_visual_action`)

Localizada em `unit_actor.gd` (linha 994). Recebe uma `action` (string como `"idle"`, `"walk"`, `"attack"`, `"build"`, `"pray"`) e tenta tocar a animação correspondente no `AnimationPlayer`. Se a animação for `LOOP_NONE` (não é loop), ela é forçada para `LOOP_LINEAR` para não travar.

### Função que toca animação por palavra-chave (`_play_named_anim`)

Localizada em `unit_actor.gd` (linha 1118). Recebe uma palavra-chave (ex: `"atacar"`, `"andar"`, `"attack"`, `"walk"`) e procura no `AnimationPlayer` qualquer animação cujo nome contenha essa palavra (case-insensitive). Útil para variações como `"Sword_Regular_C"`, `"WalkA"`, etc.

---

## 2. Catálogo de animações por função

### 🟦 MOVIMENTAÇÃO

| Animação | Loop | Evento | Som | O que faz no jogo | Disparada por | Unidades exemplo |
|----------|------|--------|-----|-------------------|---------------|------------------|
| `Idle` / `idle` | ✅ Sim | — | — | Unidade parada. Respiração leve, animação de ociosidade. | `_animate_idle()` (State.IDLE) | Todas |
| `Bored` / `bored` | ✅ Sim | — | — | Animação de tédio após ficar parado por tempo (ex: olhar ao redor, bocejar). Acionada por `_bored_timer`. | `_animate_idle()` → tween de rotação aleatória | Todas (heróis, unidades míticas) |
| `Walk` / `walk` / `andar` | ✅ Sim | — | — | Unidade andando para destino (movimento normal de combate ou deslocamento). | `_step_navigation()` (State.MOVING) | Todas |
| `Run` / `run` | ✅ Sim | — | — | Corrida (mais rápida que Walk). Usada por unidades montadas, heróis, ou quando há bônus de velocidade. | `_step_navigation()` (quando `speed_mult` > 1 ou unidade montada) | Cavalaria, heróis, algumas míticas |
| `base` | ✅ Sim | — | — | Animação base/bind pose usada ao iniciar visual de divinos e titãs. | `_rebuild_visual()` (linha 1105) | Deuses (zeus_\*, poseidon_\*, etc.), Titãs |

### ⚔️ COMBATE

| Animação | Loop | Evento | Som | O que faz no jogo | Disparada por | Unidades exemplo |
|----------|------|--------|-----|-------------------|---------------|------------------|
| `Attack` / `attack` / `atacar` | ❌ Não | `attack_hit` | `Attack` | Ataque corpo a corpo. Unidade para, se volta para o alvo e golpeia. | `_animate_attack()` (State.ATTACKING) | Todas unidades militares |
| `RangedAttack` | ❌ Não | — | — | Ataque à distância (arco, funda, etc.). Dispara projétil. | `_process_attacking()` (quando `is_ranged == true`) | Arqueiros, atiradores, unidades de ranged |
| `WalkAttack` | ❌ Não | — | — | Ataque enquanto caminha (unidade não para completamente para golpear). | `_step_navigation()` + estado de ataque | Arqueiros montados, alguns heróis |
| `WhirlAttack` / `whirlwindAttack` | ❌ Não | — | — | Ataque em área (tornado/giro). Dano em redor da unidade. | `cast_special_ability()` (habilidade especial) | Arkantos, Avenger, sphinx, scorpion man, etc. |
| `Flail` / `flail` | ❌ Não | — | — | Unidade sendo arremessada/derribada (knockback por impacto divino ou pesado). | `apply_mythic_flail()` em `take_damage()` | Todas (quando levam dano divino >= 140) |
| `Gore` | ❌ Não | — | — | Animação de morte violenta / golpe crítico. | Combate (morte por dano alto) | Ajax, hérois, algumas míticas |
| `Recover` / `recover` | ❌ Não | — | — | Recuperação após ataque ou flail (volta ao estado neutro). | `_process_attacking()` / pós-combat | Heróis, unidades míticas |

### 💀 MORTE

| Animação | Loop | Evento | Som | O que faz no jogo | Disparada por | Unidades exemplo |
|----------|------|--------|-----|-------------------|---------------|------------------|
| `Death` / `death` | ❌ Não | `death` | `Death` | Unidade morre. Animação final, depois `queue_free()`. | `_die()` (quando `current_hp <= 0`) | Todas |

### 🛠️ TRABALHO / COLETA (Aldeões)

| Animação | Loop | Evento | Som | O que faz no jogo | Disparada por | Unidades exemplo |
|----------|------|--------|-----|-------------------|---------------|------------------|
| `GatherChop` | ❌ Não | `chop_hit` | `GatherChop` | Cortando árvore (madeira). | `_animate_work()` → `gather_wood` | Aldeão grego |
| `GatherMine` | ❌ Não | `mine_hit` | `GatherMine` | Minerando ouro. | `_animate_work()` → `gather_gold` | Aldeão grego |
| `GatherFarm` | ❌ Não | — | — | Plantando/colhendo fazenda. | `_animate_work()` → `gather_farm` | Aldeão grego |
| `GatherHunt` | ❌ Não | — | — | Caçando animal. | `_animate_work()` → `gather_hunt` | Aldeão grego |
| `Gatherbush` | ❌ Não | — | — | Colhendo baga (fruta). | `_animate_work()` → `gather_bush` | Aldeão grego |
| `carry` | ✅ Sim | — | — | Aldeão carregando recurso (visual da carga nas costas/mãos). | `_update_carry_visual(true)` (State.RETURNING) | Aldeões |
| `ouro` | ❌ Não | — | — | Animação específica de carregar ouro. | `_animate_work()` (carried_kind == "gold") | Aldeão grego |
| `pesca` | ❌ Não | — | — | Animação específica de pesca. | `_animate_work()` (carried_kind == "fish") | Aldeão grego |
| `madeira` | ❌ Não | — | — | Animação específica de carregar madeira. | `_animate_work()` (default) | Aldeão grego |
| `build` | ❌ Não | — | — | Construindo edifício (animação de martelo). | `_process_building()` (State.BUILDING) | Aldeão grego |
| `pray` | ❌ Não | — | — | Orando no templo (gera Favor Divino ao longo do tempo). | `_process_praying()` (State.PRAYING) | Aldeão grego |

### 🎬 CINEMÁTICA / ESPECIAL

| Animação | Loop | Evento | Som | O que faz no jogo | Disparada por | Unidades exemplo |
|----------|------|--------|-----|-------------------|---------------|------------------|
| `Cinematic` | ❌ Não | — | — | Animação usada apenas em cutscenes/campanha (não em gameplay normal). | Não disparada no loop de jogo | Heróis, deuses em cenários |
| `Birth` / `Birth` | ❌ Não | — | — | Nascimento / aparição da unidade (spawn visual). | `_rebuild_visual()` ou spawn de unidade mítica | Unidades míticas, deuses |
| `Pickup` | ❌ Não | — | — | Unidade levanta/arremeça inimigo (ataque especial de Cyclops, por exemplo). | Habilidade especial / ataque específico | Cyclops |
| `Sword_Regular_C` | ❌ Não | — | — | Animação específica do Colossus de Zeus (golpe com espada). | `_physics_process()` (colossus_zeus, State.ATTACKING) | Colossus de Zeus |

---

## 3. Mapeamento rápido: Estado → Animação (para copiar em novo personagem)

Use esta tabela ao criar o `manifest.json` de um novo personagem:

| `State` no GDScript | Animação(s) no `AnimationPlayer` | Loop? | Função que dispara |
|---------------------|----------------------------------|-------|--------------------|
| `IDLE` | `"Idle"` / `"idle"` / `"base"` | ✅ | `_animate_idle()` |
| `MOVING` | `"Walk"` / `"walk"` / `"andar"` / `"Run"` / `"run"` | ✅ | `_step_navigation()` |
| `ATTACKING` | `"Attack"` / `"attack"` / `"atacar"` / `"RangedAttack"` | ❌ | `_animate_attack()` / `_process_attacking()` |
| `GATHERING` | `"GatherChop"`, `"GatherMine"`, `"GatherFarm"`, `"GatherHunt"`, `"Gatherbush"`, `"carry"` | ❌ / ✅ | `_animate_work()` |
| `RETURNING` | `"carry"` (visual de carga) | ✅ | `_update_carry_visual(true)` |
| `BUILDING` | `"build"` | ❌ | `_process_building()` |
| `PRAYING` | `"pray"` | ❌ | `_process_praying()` |
| Morte | `"Death"` / `"death"` | ❌ | `_die()` |
| Dano divino / knockback | `"Flail"` / `"flail"` | ❌ | `apply_mythic_flail()` |

---

## 4. Estrutura do `manifest.json` para novo personagem

Caminho: `models/civilizations/<panteao>/<unidade>/manifest.json`

```json
{
  "unit_id": "nome_da_unidade",
  "display_name": "Nome de Exibição",
  "pantheon": "greek",
  "culture": "Greek",
  "anim_file": "extraido\\anim2\\<nome>_anim.txt",
  "source": "Titans",
  "model_refs": [
    "Visual NomeDaUnidade Base",
    "Visual NomeDaUnidade Death"
  ],
  "animations": [
    { "name": "Idle", "loop": true },
    { "name": "Walk", "loop": true },
    { "name": "Attack", "loop": false, "event": "attack_hit", "sound": "Attack" },
    { "name": "Death", "loop": false, "event": "death", "sound": "Death" },
    { "name": "Bored", "loop": true },
    { "name": "Flail", "loop": false }
  ],
  "defines": {},
  "connections": [],
  "imports": [],
  "cultures": ["Greek"],
  "footprint": null
}
```

### Regras obrigatórias para novo personagem:

1. **Pelo mínimo:** `Idle` (loop), `Walk` (loop), `Attack` (não loop), `Death` (não loop).
2. Se for aldeão: adicionar `build`, `pray`, `gather_*` conforme o recurso.
3. Se for montada/herói: adicionar `Run` (loop).
4. Se for mítica com ataque em área: adicionar `WhirlAttack`.
5. Os nomes das animações devem bater com os arquivos `.glb` na pasta `animations/` da unidade.
6. O `verify_olympus.py` valida que toda animação listada no `manifest.json` tem arquivo correspondente.

---

## 5. Checklist para criar um novo personagem

1. [ ] Criar pasta `models/civilizations/<panteao>/<unidade>/`
2. [ ] Colocar `<unidade>_base.glb` com `Skeleton3D` + `MeshInstance3D` + `Skin` (bind pose, sem `AnimationPlayer`)
3. [ ] Colocar animações em `models/civilizations/<panteao>/<unidade>/animations/<acao>.glb`
4. [ ] Criar `manifest.json` com `animations[]` listando todas as animações
5. [ ] Adicionar texturas em `textures/` e acessórios em `accessories/` se houver
6. [ ] Rodar `python3 scripts/pipeline/verify_olympus.py` → deve dar 0 erros
7. [ ] No `unit_actor.gd`, garantir que o `setup()` reconheça o `unit_kind` novo (ou use `create_divine_unit_visual` se for deus/titã)
8. [ ] Testar no aparelho: `bash sync-to-device.sh`

---

## 6. Exemplo real: aldeão grego (referência completa)

Do `unit_pipeline_lookup.json` → `villager_greek`:

```
Animations:
- Idle (loop)
- Walk (loop)
- GatherChop (loop=false, event=chop_hit, sound=GatherChop)
- GatherMine (loop=false, event=mine_hit, sound=GatherMine)
- GatherFarm (loop=false)
- GatherHunt (loop=false)
- Gatherbush (loop=false)
- Build (loop=false)
- Attack (loop=false)
- RangedAttack (loop=false)
- Death (loop=false)
- Bored (loop=true)
- Pray (loop=false)
- carry (loop=true)
- flail (loop=false)

Defines: axe, pickaxe, carryStuff, weapon, basket, Seeds, hammer, hoe, knife
Sockets: RightHand, LeftHand
```

---

## 7. Notas importantes

- **Case sensitivity:** O Godot 4 diferencia maiúsculas/minúsculas. No catálogo acima, `Idle` e `idle` aparecem porque diferentes unidades usam convenções diferentes. Escolha **um padrão** por unidade e mantenha consistente.
- **`_play_named_anim`** faz busca por substring (case-insensitive). Se você nomear `"WalkA"` e `"WalkB"`, tocar `"walk"` pegará a primeira que encontrar.
- **Animações não-loop (`LOOP_NONE`)** são forçadas para `LOOP_LINEAR` pelo código ao tocar, exceto `"death"`.
- **LOD Mobile:** Quando a unidade está `CULLED` (fora da câmera), a animação é pausada (`_visual_holder.visible = false`). Não afeta a lógica, apenas renderização.

---

> **Gerado a partir de:** `unit_pipeline_lookup.json`, `anim_states.json`, `unit_actor.gd`, `manifest.json` existentes.  
> **Última atualização:** 2026-12-07
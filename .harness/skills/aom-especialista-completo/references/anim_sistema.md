# Animações (.bar) — Pasta `anim/` — Age of Mythology

**Arquivos fonte:**
- `E:\Age of Mythology\anim\anim.bar` — **1.175** definições de animação `_anim.txt` (EE)
- `E:\Age of Mythology\anim\anim2.bar` — **1.403** definições de animação `_anim.txt` (The Titans / Retold)

**Formato:** Arquivos binários contendo definições de texto `_anim.txt` embebidas (não é archive `BAR\0` padrão — o script `extrair_bar.py` não reconhece o header desses arquivos).

**Diferença (Titans adiciona):** **229** novos `_anim.txt` em `anim2.bar` não presentes no `anim.bar`.

---

## Conteúdo real de `anim.bar` (1.175 arquivos)

Exemplos de arquivos `_anim.txt` encontrados:

| Categoria | Exemplos |
|-----------|----------|
| Unidades humanas | `ajax_anim.txt`, `axeman_anim.txt`, `bowman_anim.txt`, `dwarf_anim.txt`, `hoplite_anim.txt`, `toxotes_anim.txt`, `ulfsark_anim.txt`, `villager_anim.txt` |
| Unidades míticas | `anubite_anim.txt`, `centaur_anim.txt`, `chimera_anim.txt`, `cyclops_anim.txt`, `harpy_anim.txt`, `medusa_anim.txt`, `minotaur_anim.txt`, `troll_anim.txt`, `wraith_anim.txt` |

> **Nota (Ciclope — fonte: `/sdcard/Extraido/anim2/cyclops_anim.txt`, 2026-12-06):** Além de `Idle`, `Walk`, `Attack`, `death` e `Bored`, o Ciclope possui `anim Pickup` (linha 219) para o ataque especial de levantar e arremessar o inimigo longe, e `anim Flail` (linha 17) para o estado de arremesso.
| Titãs / Heróis | `arkantos_anim.txt`, `chiron_anim.txt`, `gargarensis_anim.txt`, `heracles_anim.txt`, `titan_anim.txt`, `valkyrie_anim.txt` |
| Edifícios | `armory_anim.txt`, `barracks_anim.txt`, `dock_anim.txt`, `fortress_anim.txt`, `granary_anim.txt`, `house_anim.txt`, `town center_anim.txt`, `wall_anim.txt`, `tower_anim.txt` |
| Naves | `catapult_anim.txt`, `trireme_anim.txt`, `transport ship_anim.txt`, `war ship_anim.txt`, `fishing boat_anim.txt` |
| Animais | `bear_anim.txt`, `boar_anim.txt`, `crocodile_anim.txt`, `elephant_anim.txt`, `horse_anim.txt`, `lion_anim.txt`, `wolf_anim.txt`, `zebra_anim.txt` |
| Efeitos / Partículas | `blood_anim.txt`, `fire large_anim.txt`, `tornado_anim.txt`, `lightning_anim.txt`, `earthquake_anim.txt`, `meteor_anim.txt` |
| UI | `ui army banner archer_anim.txt`, `ui army banner infantry_anim.txt`, `ui army banner myth_anim.txt`, `ui logo_anim.txt` |
| Cenários / Cinemática | `cinematic block_anim.txt`, `cinematic dead bodies_anim.txt`, `cinematic pirate ship_anim.txt` |
| Natureza | `tree pine_anim.txt`, `walking woods oak_anim.txt`, `waterfall_anim.txt`, `wave_anim.txt` |
| **Attachments/Defines/Weapons** | `archer helmet define_anim.txt`, `axe_defines_anim.txt`, `bow_defines_anim.txt`, `construction_defines_anim.txt`, `civ_statue_defines_anim.txt`, `egyptian_axeman_shield_anim.txt`, `egyptian_camelry_shield_anim.txt`, `egyptian_spearman_shield_anim.txt`, `greek_archer_shield_anim.txt`, `greek_cavalry_shield_anim.txt`, `greek_large_shield_anim.txt`, `greek_sword_anim.txt`, `norse_2_hand_axe_anim.txt`, `norse_archer_shield_anim.txt`, `norse_axe_anim.txt`, `norse_cavalry_shield_anim.txt`, `norse_sword_anim.txt`, `shield_defines_anim.txt`, `spear_defines_anim.txt`, `sword_defines_anim.txt`, `footprint_anim.txt`, `footprint animal large_anim.txt`, `footprint cavalry_anim.txt`, `footprint elephant_anim.txt`, `footprint giant_anim.txt`, `footprint hydra_anim.txt`, `footprint military_anim.txt`, `footprint scarab_anim.txt`, `footprint scorpion_anim.txt`, `footprint siege_anim.txt`, `footprint villager_anim.txt`, `footprint wheel_anim.txt`, `giant footprint_anim.txt`, `armor glow small_anim.txt`, `crossbowman_anim.txt` |

---

## Conteúdo real de `anim2.bar` (1.403 arquivos)

Inclui tudo de `anim.bar` mais **229 novos** arquivos da expansão The Titans:

| Adicionado em anim2.bar | Exemplos |
|------------------------|----------|
| Atlantean | `atlantean titana_anim.txt`, `atlantean villager_anim.txt`, `automaton_anim.txt` |
| Heróis expandidos | `arkantos god_anim.txt`, `ajax older_anim.txt`, `amanra older_anim.txt` |
| Novos mitos | `flying purple hippo_anim.txt`, `fire giant_anim.txt`, `frost giant_anim.txt` |
| Novos edifícios | `world e brazier_anim.txt`, `world g brazier_anim.txt`, `world n brazier_anim.txt` |
| **Attachments/Defines/Weapons (novos)** | `import Atlantis_Large_Shield_anim.txt`, `import Atlantis_Mace_anim.txt`, `import Atlantis_Sword_anim.txt`, `import atlantis_mace_anim.txt`, `import atlantis_small_shield_anim.txt`, `import atlantis_sword_anim.txt`, `import bow_atlantean_anim.txt`, `import Large_Norse_Shield_anim.txt`, `javelin cavalry_anim.txt`, `javelin flaming_anim.txt`, `maceman_anim.txt` |

---

## Estrutura de um arquivo `_anim.txt` (exemplo real)

```
//==============================================================================
// house_anim.txt
//==============================================================================
anim Idle
   SetSelector none
   {
      CultureLogic Egyptian/Greek/Norse
      setSelector
      {
   ConstructionLogic 0 33 66
      set hotspot
         {
         VariationLogic
set hotspot
         {
            version
            {
               Visual Building Construction small A
            }
         }
```

**Elementos principais:**
- `anim <Nome>` — define o nome da animação
- `SetSelector` — seleciona variantes baseadas em cultura/idade
- `CultureLogic` — filtra por civilização (Egyptian/Greek/Norse/Atlantean)
- `ConstructionLogic` / `VariationLogic` — lógica de construção/variante
- `set hotspot` — pontos de ancoragem
- `version` — versões do modelo (A, B, C)
- `Visual <Nome>` — referência ao modelo visual (.gr2/.grn)

---

## Diferença: `anim.bar` vs `anim2.bar`

| Recurso | `anim.bar` (EE) | `anim2.bar` (Titans/Retold) |
|---------|-----------------|------------------------------|
| Arquivos `_anim.txt` | **1.175** | **1.403** |
| Novos no Titans | — | **+229** |
| Civilizações | Greek, Egyptian, Norse | + Atlantean |
| Titãs | Não | Sim (`titan_anim.txt`, `atlantean titana_anim.txt`) |
| Autômatos | Não | Sim (`automaton_anim.txt`) |
| Heróis expandidos | Base | + versões "god", "older" |

---

## Pipeline para Godot 4.x

1. Os arquivos `_anim.txt` são **definições de animação em texto**, não malha 3D direta
2. Eles referenciam modelos `.gr2`/`.grn` (extraídos de `models.bar`/`models2.bar`)
3. Fluxo de trabalho:
   - Ler `_anim.txt` para entender sequências de animação
   - Extrair modelo 3D correspondente dos arquivos `models/`
   - Converter `.gr2` → GLB (Blender + Granny Importer)
   - Importar GLB no Godot 4.x
   - Criar `AnimationPlayer`/`AnimationTree` baseado nas definições do `_anim.txt`

---

## Armadilhas Conhecidas

1. **Não é archive `BAR\0`** — `anim.bar` e `anim2.bar` não seguem o formato esperado por `scripts/extrair_bar.py` (header `BAR\0`). O conteúdo é texto `_anim.txt` embebido diretamente.
2. **`_anim.txt` não é animação pronta** — é definição de logística de animação; a malha 3D vem de arquivos `.gr2`/`.grn` separados.
3. **Cultura importa** — definições filtram por `CultureLogic`; use a correta para cada civilização.
4. **anim2 requer The Titans** — não use animações de Atlantean/Titã em mods apenas EE.

---

## Ferramentas

| Ferramenta | Função |
|------------|--------|
| PowerShell / Python | Extrair nomes de arquivos `_anim.txt` dos `.bar` |
| Blender + Granny Importer | Converter `.gr2`/`.grn` para GLB |
| Godot 4.x | Importar GLB, configurar `AnimationTree` |
| `scripts/inspecionar_tudo.py` | Inspecionar conteúdo real de `anim/` |

---

## Referências

- **Granny 3D SDK Docs** — Formato `.gr2`/`.grn` (RAD Game Tools)
- **AoM Heaven Modeling Wiki** — Tutoriais de animação `_anim.txt`
- **Godot GLTF Spec** — Requisitos de importação de animação

---

## Ferramentas do Aldeão Grego (`villager greek_anim.txt`)

> Fonte: `/sdcard/Extraido/anim2/villager greek_anim.txt` (consultado em 2026-12-06).

- **`define axe`** (`TechLogic Hand Axe/Bow Saw/Carpenters`):
  - Base: `Visual Attachments A Axe Hatchet`
  - Upgrade 1: `Visual Attachments A Axe Wood`
  - Upgrade 2: `Visual Attachments A Axe DoubleBit`
- **Acoplamento:** conectado diretamente via `connect hotspot axe hotspot` no `define weapon` (`TargetLogic none/wood`). No Godot 4, a animação `gather_wood.glb` já anima o osso/socket da mão direita — não aplicar rotação procedural manual em `RIGHTHAND_Socket`.

---

## Mapeamento por Unidade (Estrutura para Catálogo `models/civilizations/`)

> **Fonte:** `scripts/parse_anim_mapping.py` processou **1.175** (EE) + **1.403** (Titans) arquivos `_anim.txt` extraídos em `extraido/anim/` e `extraido/anim2/`. Gerou `anim_unit_mapping.json` com **1.064 unidades únicas**, **71 nomes de animação únicos**, **608 defines/hotspots únicos**, **619 connections socket→define**.

### Estrutura esperada no `manifest.json` por unidade

Cada pasta `models/civilizations/<panteao>/<unidade>/` deve conter um `manifest.json` com:

```json
{
  "unit_id": "villager_greek",
  "display_name": "Villager (Greek)",
  "pantheon": "greek",
  "culture": "Greek",
  "anim_file": "villager greek_anim.txt",
  "source": "EE",  // ou "Titans"
  "model_refs": ["Visual Villager G male", "Visual Villager G female"],
  "animations": [
    {"name": "Idle", "loop": true},
    {"name": "Walk", "loop": true},
    {"name": "GatherChop", "loop": false, "event": "chop_hit", "sound": "GatherChop"},
    {"name": "GatherMine", "loop": false, "event": "mine_hit", "sound": "GatherMine"},
    {"name": "GatherFarm", "loop": false},
    {"name": "GatherHunt", "loop": false},
    {"name": "Gatherbush", "loop": false},
    {"name": "Build", "loop": false},
    {"name": "Attack", "loop": false},
    {"name": "RangedAttack", "loop": false},
    {"name": "Death", "loop": false},
    {"name": "Bored", "loop": true},
    {"name": "Pray", "loop": false},
    {"name": "carry", "loop": true},
    {"name": "flail", "loop": false}
  ],
  "defines": {
    "axe": {
      "tech_logic": "Hand Axe/Bow Saw/Carpenters",
      "visuals": [
        "Attachments A Axe Hatchet",
        "Attachments A Axe Wood",
        "Attachments A Axe DoubleBit"
      ],
      "socket": "RightHand"
    },
    "pickaxe": {
      "tech_logic": "PickAxe/Shaft Mine/Quarry",
      "visuals": [
        "Tool Pickaxe Stone",
        "Tool Pickaxe MetalBit",
        "Tool Pickaxe Miners"
      ],
      "socket": "RightHand"
    },
    "carryStuff": {
      "carry_type_logic": "grain/meat/fish/wood/gold",
      "visuals": [
        "Attachments A Resource Grain",
        "Attachments A Resource Meat",
        "Attachments A Resource Fish",
        "Attachments A Resource Wood",
        "Attachments A Resource Gold"
      ],
      "socket": "RightHand"
    },
    "weapon": {
      "target_logic": "none/wood",
      "visuals": ["Attachments A Knife"],
      "socket": "RightHand"
    }
  },
  "connections": [
    {"socket": "RightHand", "define": "axe"},
    {"socket": "RightHand", "define": "pickaxe"},
    {"socket": "RightHand", "define": "weapon"},
    {"socket": "LeftHand", "define": "bow"}
  ],
  "imports": ["bow_defines_anim.txt"],
  "cultures": ["Greek"],
  "footprint": "footprint villager_anim.txt"
}
```

### Exemplos de unidades-chave

| Unidade | Arquivo `_anim.txt` | Animações Principais | Defines Críticos | Sockets Principais |
|---------|---------------------|---------------------|------------------|-------------------|
| **villager_greek** | `villager greek_anim.txt` | Idle, Walk, GatherChop, GatherMine, Build, Attack, Death, Bored, Pray, carry, flail | axe, pickaxe, carryStuff, weapon, basket, Seeds, hammer, hoe, knife | RightHand, LeftHand |
| **cyclops** | `cyclops_anim.txt` | Idle, Walk, Attack, death, Bored, **Pickup**, **Flail** | greekbirthSFX | HOTSPOT |
| **titan** | `titan_anim.txt` | Idle, Walk, Attack, Death, Bored, Charging, walkAttack | Club | — |
| **automaton** | `automaton_anim.txt` (Titans) | Idle, Walk, Attack, Death, Birth, Bored, Flail, Heal, Recover | AtlanteanBirthSFX, HealSparks, HealSparks2, birthrocks, hammer | — |
| **arkantos_god** | `arkantos god_anim.txt` (Titans) | Birth, [hero anims] | heavenlight, godglow, godlight, Streak | — |
| **villager_atlantean** | `villager atlantean_anim.txt` (Titans) | Igual ao grego + Run | axe, pickaxe, carryStuff (sem digdust/hoe/knife/hammer) | RightHand, LeftHand |

### Tipos de Lógica (`*_Logic`) encontrados

| Tipo | Uso | Exemplo |
|------|-----|---------|
| `CultureLogic` | Filtra variante por civilização | `Egyptian/Greek/Norse/Atlantean` |
| `TechLogic` | Upgrade de tech desbloqueia visual | `Hand Axe/Bow Saw/Carpenters` |
| `CarryTypeLogic` | Recurso carregado muda visual | `grain/meat/fish/wood/gold` |
| `TargetLogic` | Alvo da ação muda attachment | `none/wood` |
| `ConstructionLogic` | Progresso de construção (0/33/66%) | Edifícios |
| `VariationLogic` | Variação aleatória/sexo | Male/Female villagers |

### Pipeline de consumo no Godot 4.x

1. **Carregar `unit_pipeline_lookup.json`** (gerado a partir de `anim_unit_mapping.json`)
2. **Para cada unidade:** ler `animations` → criar `AnimationPlayer` com tracks
3. **Para cada `define`:** instanciar GLB do `visual` → anexar no `socket` do esqueleto
4. **Aplicar `*_Logic`:** trocar visual conforme tech/carry/target em runtime
5. **Footprint:** usar `footprint_*.anim.txt` para spawn de partículas/decals

### Arquivos gerados

| Arquivo | Descrição |
|---------|-----------|
| `anim_unit_mapping.json` | Bruto: todas as 1.064 unidades com dados completos por versão (EE/Titans) |
| `unit_pipeline_lookup.json` | **Pronto para Godot:** filtrado, normalizado, com campos derivados (loop, events, sockets) |
| `scripts/parse_anim_mapping.py` | Parser reutilizável para re-gerar quando houver mudanças |

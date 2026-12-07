# Animações (.bar) — Pasta `anim/` — Age of Mythology

**Arquivos fonte:**
- `E:\Age of Mythology\anim\anim.bar` — 1365 definições de animação `_anim.txt` (EE)
- `E:\Age of Mythology\anim\anim2.bar` — 1625 definições de animação `_anim.txt` (The Titans / Retold)

**Formato:** Arquivos binários contendo definições de texto `_anim.txt` embebidas (não é archive `BAR\0` padrão — o script `extrair_bar.py` não reconhece o header desses arquivos).

---

## Conteúdo real de `anim.bar` (1365 arquivos)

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

---

## Conteúdo real de `anim2.bar` (1625 arquivos)

Inclui tudo de `anim.bar` mais conteúdo da expansão The Titans:

| Adicionado em anim2.bar | Exemplos |
|------------------------|----------|
| Atlantean | `atlantean titana_anim.txt`, `atlantean villager_anim.txt`, `automaton_anim.txt` |
| Heróis expandidos | `arkantos god_anim.txt`, `ajax older_anim.txt`, `amanra older_anim.txt` |
| Novos mitos | `flying purple hippo_anim.txt`, `fire giant_anim.txt`, `frost giant_anim.txt` |
| Novos edifícios | `world e brazier_anim.txt`, `world g brazier_anim.txt`, `world n brazier_anim.txt` |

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
| Arquivos `_anim.txt` | 1365 | 1625 |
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

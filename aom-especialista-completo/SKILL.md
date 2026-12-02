---
name: aom-especialista-completo
description: Especialista em Age of Mythology (EE / Retold / The Titans + mods). Skill de CONSULTA para sistemas de dados do jogo original: prototypes (protox/.xmb), tech trees, triggers (XS/XML), RMS, IA, god powers, animações (_anim.txt), texturas (.ddt/.bti), sons (.wav/.xmb/.xml), cenários (.scn/.scx/.cam), configurações (.cfg), localização (.xmb) e convenções. Use como referência sob TASK do CEO — pode gerar esboços de GDScript/Godot baseados nos valores reais, com implementação final revisada pelas skills godot-gdscript ou game-ai.
---

# Age of Mythology — Especialista Completo (All Systems)

**Escopo:** Sistemas de dados e script do jogo original AoM (EE / Retold / The Titans), baseados em inspeção direta de `/sdcard/Extraido/` (pastas: anim, anim2, data, data2, textures, textures2, sounds, sounds2, scenarios, scenarios2, godpowers, godpowers2, gamesettings, gamesettings2, ppdata). Skill de **consulta conceitual** — pode gerar esboços de GDScript/Godot baseados nos valores reais, com implementação final revisada pelas skills `godot-gdscript` ou `game-ai`.

## Quando ativar

Use como **consulta de referência** (sob TASK do CEO) quando o pedido envolver sistemas de dados do jogo original AoM, incluindo mas não limitado a:

- **Prototypes / Balance:** stats de unidade/edifício, custos, pop, prereqs, tecs (protox / .xmb), civ-specific, hero/god bonuses
- **Tech Trees:** tecs por idade/civ, efeitos, árvore de dependência
- **Triggers (XS/XML):** conditions, effects, variáveis, arrays, loops, timers
- **RMS (mapas aleatórios):** classes, constraints, object defs, terreno, player starts
- **IA (XS):** módulos econ/militar/godpowers, loaders, queries
- **God Powers:** targeting, cooldown, favor, efeitos (44 base + 71 expandido)
- **Cenários/Campanhas:** objetivos, victory conditions, cinemáticas (.scn/.scx/.cam)
- **Modelos/Animações:** _anim.txt (876 base + 1068 expandido), .bar/.lng/.gr2
- **Texturas:** .ddt/.bti (2.873 base + 666 expandido)
- **Sons:** .wav/.xmb/.xml (1.772 base + 654 expandido)
- **Configurações:** .cfg (game.cfg, production.cfg, gamex.cfg)
- **Localização:** .xmb (33 arquivos, 30 idiomas)
- **Automação/Tooling:** scripts Python para validar, converter, gerar docs, patchar, auditar balance, diff de mods

**Use como referência de dados do AoM original.** Pode gerar esboços de GDScript/Godot baseados nos valores reais documentados, mas a implementação final em cenas `.tscn`, autoloads e automações deve ser revisada com as skills `godot-gdscript` ou `game-ai`.

## Fontes de verdade (read-only, no dispositivo)

```text
/sdcard/Extraido/
├── anim/           # 876 arquivos _anim.txt (animações base)
├── anim2/          # 1.068 arquivos _anim.txt (animações + The Titans)
├── data/           # 126 arquivos .xmb/.txt/.tga (dados base)
├── data2/          # 135 arquivos .xmb/.txt/.tga (dados + The Titans)
├── textures/       # 2.873 arquivos .ddt/.bti (texturas base)
├── textures2/      # 666 arquivos .ddt/.bti (texturas + The Titans)
├── sounds/         # 1.772 arquivos .wav/.xmb/.xml (sons base)
├── sounds2/        # 654 arquivos .wav/.xmb/.xml (sons + The Titans)
├── scenarios/      # 3 arquivos .cam/.scn (cenários base)
├── scenarios2/     # 10 arquivos .scx (cenários + The Titans)
├── godpowers/      # 44 arquivos .xmb (god powers base)
├── godpowers2/     # 71 arquivos .xmb (god powers + The Titans)
├── gamesettings/   # 2 arquivos .cfg (game.cfg, production.cfg)
├── gamesettings2/  # 2 arquivos .cfg (gamex.cfg, production.cfg)
└── ppdata/         # 33 arquivos .xmb (30 idiomas + countryinfo, lcidmap, postalcodeprefixes)
```

## Fluxo obrigatório

1. **Identifique o sistema(s)** envolvido(s) no pedido (pode ser múltiplos: ex.: "criar god power que spawnada unidade customizada" → god powers + protox + trigger).
2. **Leia a(s) referência(s) correspondente(s)** em `references/` — elas documentam o formato real, enums, funções, convenções.
3. **Use os scripts em `scripts/`** para extrair, inspecionar, validar ou gerar — eles rodam no Termux (stdlib only).
4. **Consulte `templates/`** para boilerplate (trigger, RMS, AI personality, god power).
5. **Documente descobertas novas** de volta nas referências (a skill evolui com o projeto).
6. **Respeite convenções** em `references/convencoes.md` (tiles, escalas, nomes, IDs, versionamento).

## Referências (carregue conforme necessário)

| Arquivo | Sistema | Conteúdo-chave |
|---------|---------|----------------|
| `proto_sistema.md` | Prototypes | UnitType/BuildingType, stats, custos, tecs, civ bonuses, hero/god modifiers |
| `tech_tree.md` | Tech Tree | TechType por civ/idade, efeitos, prereqs, custos, árvore de dependência |
| `trigger_sistema.md` | Triggers | conditions, effects, XS API (tr*, kb*, rm*, ai*), vars, arrays, loops |
| `rms_sistema.md` | RMS | Classes, constraints, object defs, terrain, water, cliffs, player placement |
| `ai_sistema.md` | IA | Módulos, loaders, escrows, plans, queries, personalities, difficulty |
| `godpowers_sistema.md` | God Powers | 44 base + 71 expandido, targeting, cooldown, favor, efeitos, tech prereqs |
| `cenarios.md` | Cenários | Objetivos, cinemáticas, branching, victory, multiplayer triggers |
| `anim_sistema_completo.md` | Animações | _anim.txt: 876 base + 1068 expandido, define/anim/SetSelector/TechLogic/tags |
| `modelos_animacoes.md` | Modelos | .bar/.gr2/.grn, .lng, skeletons, sockets, LODs, particles, attachments |
| `textures_sistema.md` | Texturas | .ddt/.bti: 2.873 base + 666 expandido, sufixos map/shadow/bronze/copper/iron |
| `sounds_sistema.md` | Sons | .wav/.xmb/.xml: 1.772 base + 654 expandido, bancos *_snds, categorias de áudio |
| `scenarios_sistema.md` | Cenários | .scn/.scx/.cam: 3 base + 10 expandido, mapas Atlantis/Egypt/Greece/Midgard/Olympus/etc |
| `gamesettings_sistema.md` | Configurações | .cfg: game.cfg/gamex.cfg/production.cfg, balance, rede, vídeo, som, debug |
| `ppdata_sistema.md` | Localização | .xmb: 33 arquivos, 30 idiomas, countryinfo, lcidmap, postalcodeprefixes |
| `data_sistema.md` | Dados do jogo | proto.xmb, techtree.xmb, majorgods.xmb, minorgods.xmb, resources.xmb, moods.txt, unitaitypes.txt |
| `proto_sistema.md` | Prototypes | UnitType/BuildingType, stats, custos, tecs, civ bonuses, hero/god modifiers |
| `tech_tree.md` | Tech Tree | TechType por civ/idade, efeitos, prereqs, custos, árvore de dependência |
| `data_modding.md` | Modding | Extração .bar, edição binária, ferramentas, workflow, testing, versionamento |
| `convencoes.md` | Convenções | Tiles (4m), escalas, naming, IDs, enums, versionamento de mods |

## Scripts (Python 3, stdlib only — Termux ready)

| Script | Função | Uso típico |
|--------|--------|------------|
| `extrair_bar.py` | Extrai `.bar` → pasta (header `BAR\0` + zlib opcional) | `python extrair_bar.py arquivo.bar saida/ [-v]` |
| `inspecionar_protox.py` | Parseia protox binário → JSON/CSV/summary | `python inspecionar_protox.py arquivo.protox [--output s.json] [--dbid ID] [--culture 0..4] [--type unit|building|hero|tech|all] [--format json|csv|summary] [-v]` |
| `inspecionar_techtree.py` | Parseia techtreex binário → JSON por civ | `python inspecionar_techtree.py arquivo.techtreex [--output s.json]` |
| `inspecionar_tudo.py` | Varre `/sdcard/aom/` → relatório JSON/Markdown completo | `python inspecionar_tudo.py /sdcard/aom/ --output rel.json [--markdown rel.md]` |
| `validar_trigger.py` | Valida XML/XS: IDs únicos, params, refs XS, enums | `python validar_trigger.py arquivo.xml [--check-refs] [--output r.json] [-v]` |
| `validar_rms.py` | Valida `.xs`/`.xml`: classes, constraints, object defs, terrain | `python validar_rms.py arquivo.xs|xml [--output r.json]` |
| `validar_ai.py` | Valida scripts IA: sintaxe XS, queries, plans, escrows | `python validar_ai.py arquivo.xs [--output r.json]` |
| `converter_xs.py` | Utilidades XS ↔ JSON/TS (para tooling web) | `python converter_xs.py ...` |
| `diff_mods.py` | Diff entre dois protox/techtree (base vs mod) | `python diff_mods.py base.mod modificado.mod` |
| `auditar_balance.py` | Compara stats entre civs, detecta outliers, sugere patches | `python auditar_balance.py protox [--output r.json]` |
| `extrair_bar_universal.py` | Extração universal de `.bar` | `python extrair_bar_universal.py arquivo.bar saida/` |
| `detectar_xs_em_bar.py` | Detecta código XS embarcado em `.bar` | `python detectar_xs_em_bar.py arquivo.bar` |
| `inspecionar_rms_reais.py` | Inspeciona mapas RMS reais | `python inspecionar_rms_reais.py caminho/rm` |
| `gerar_documentacao.py` | Varre `/sdcard/aom` → atualiza `references/*.md` | `python gerar_documentacao.py /sdcard/aom/` |

**Notas de CLI:** cada script expõe `--help`; as flags exatas variam por script (consulte `--help` antes de usar). Códigos de saída típicos: `0` OK / `1` erro ou arquivo não encontrado / `2` validação falhou ou sem resultados — confirme no `--help` de cada script.

## Templates (boilerplate pronto)

| Template | Uso |
|----------|-----|
| `trigger_template.xml` | Condition/Effect com params tipados |
| `rms_template.xs` | Esqueleto de mapa aleatório com players, terrain, objects |
| `ai_personality.xml` | Personalidade de IA (loader + weights) |
| `godpower_template.xml` | God power customizado (targeting, effects, cost) |
| `scenario_template.xs` | Cenário com objetivos, cinemáticas, branching |

## Orçamento & Qualidade

- **Scripts:** Python 3.10+, stdlib only, < 500 linhas cada, tipados, logging estruturado.
- **Referências:** Markdown, exemplos de código reais do `/sdcard/aom`, enums completos.
- **Templates:** Comentados, prontos para copiar/colar no editor do jogo.
- **Mobile-first:** Tudo roda no Termux (tablet/celular), sem dependências nativas.

## Honestidade técnica

- **Não tenho acesso ao source do motor** (C++/Granny). Trabalho com formatos de dados conhecidos (protox, techtree, XS, XML, .bar, .xmb).
- **Protox/Techtree binários** são engenharia reversa documentada pela comunidade; os scripts implementam o que é público.
- **Para mudanças profundas de gameplay** (novos sistemas, engine mods), o usuário precisa de ferramentas externas (AOMEd, modding SDK). Esta skill cobre **data-driven modding** 100%.
- **Sempre valide no jogo** após gerar/editar. Os scripts avisam; não garantem.

## Formato de resposta

1. **Sistema(s) identificado(s)** (1 linha)
2. **Referência(s) consultada(s)**
3. **Código/Script/Template gerado** (ou diff proposto)
4. **Checklist "a calibrar/testar no jogo"**
5. **Próximo passo sugerido**

---

**Se faltar informação crítica** (qual civ, qual idade, EE vs Retold vs The Titans, Voobly patch vs vanilla), faço **uma** pergunta objetiva e avanço com suposição declarada.


### Descoberta Crítica: Texturas RGBA & `alphaMode: "MASK"` nos GLBs (Árvores e Frutas)
- **Causa raiz dos "quadrados"**: Os GLBs originais convertidos em `models/civilizations/...` e `models/fauna/berry/berry_base.glb` tinham suas texturas embutidas salvas em **`RGB` (sem canal alfa)** e materiais com **`alphaMode: "OPAQUE"`**. Sem canal alfa, `ALPHA_SCISSOR` no Godot não tem o que recortar.
- **Onde está o alfa original**: Os PNGs extraídos em `extraido/textures/png/` (`world g oak mapb.png`, `world e palm mapb.png`, `world e savannah map.png`, `world n pine map2.png`, `world n pine map2snow.png`, `world n pine map2 dead tree.png`, `world a berries.png`) estão em **`RGBA`** com o canal alfa intacto `(0, 255)`.
- **Correção nos GLBs**: Ao reempacotar/corrigir GLBs de vegetação, injetar o PNG `RGBA` de `extraido/textures/png/` no `bufferView` da imagem e definir no material glTF: `alphaMode: "MASK"`, `alphaCutoff: 0.5`, `doubleSided: true`.
- **Regra para Frutas (`berry`) em `model_library.gd`**: Em `create_fauna_placeholder("berry")`, `berry_base.glb` **também** deve passar por `_apply_alpha_scissor_foliage(inst)` e **nunca** por `_force_opaque_materials(inst)`.

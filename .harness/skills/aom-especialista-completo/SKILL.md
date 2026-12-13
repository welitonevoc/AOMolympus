---
name: aom-especialista-completo
description: Especialista em Age of Mythology (EE / Retold / The Titans + mods). Skill de CONSULTA para sistemas de dados do jogo original: prototypes (protox/.xmb), tech trees, triggers (XS/XML), RMS, IA, god powers, convenções. Use como referência sob TASK do CEO — nunca para gerar código Godot/GDScript do projeto Olympus.
---

# Age of Mythology — Especialista Completo (All Systems)

**Escopo:** Sistemas de dados e script do jogo original AoM (EE / Retold / The Titans). Skill de **consulta conceitual** — não gera código Godot/GDScript. Use para entender triggers, RMS, IA, god powers, tech trees e convenções do jogo original.

## Quando ativar

Use como **consulta de referência** (sob TASK do CEO) quando o pedido envolver sistemas de dados do jogo original AoM, incluindo mas não limitado a:

- **Prototypes / Balance:** stats de unidade/edifício, custos, pop, prereqs, tecs (protox / .xmb), civ-specific, hero/god bonuses
- **Tech Trees:** tecs por idade/civ, efeitos, árvore de dependência
- **Triggers (XS/XML):** conditions, effects, variáveis, arrays, loops, timers
- **RMS (mapas aleatórios):** classes, constraints, object defs, terreno, player starts
- **IA (XS):** módulos econ/militar/godpowers, loaders, queries
- **God Powers:** targeting, cooldown, favor, efeitos
- **Cenários/Campanhas:** objetivos, victory conditions, cinemáticas
- **Modelos/Animações:** .bar/.lng/.gr2, data modding
- **Automação/Tooling:** scripts Python para validar, converter, gerar docs, patchar, auditar balance, diff de mods

**NÃO** use para escrever GDScript, cenas `.tscn` ou autoloads do projeto Olympus. Para isso, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

## Fontes de verdade (read-only, no dispositivo)

```text
/sdcard/aom/
├── data/
│   ├── protox.*                          # prototypes binário (EE/Retold/Voobly)
│   ├── techtreex.*                       # tech tree binário (EE/Retold/Voobly)
│   ├── *.xmb                             # The Titans binários (projeto Olympus)
│   ├── data.bar / data2.bar              # assets gerais
│   └── *.lgt, *.cpn, *.cpx, *.xml        # dados diversos
├── trigger/ / trigger2/                  # conditions/effects XML + XS
├── rm/ / rm2/                            # Random Map Scripts (.xs + .xml)
├── ai/ / ai2/                            # IA scripts XS (default + campaign + personalities)
├── god powers/                           # godpowers.bar / godpowers2.bar
├── models/ / models2/                    # modelos .bar + animações .lng
├── scenario/                             # campanhas .bar
├── history/ / history2/                  # histórico/cinemáticas
├── anim/ / avi/ / sound/ / textures/ / fonts/  # assets de mídia
└── *.exe, *.dll, *.cfg                   # binários do jogo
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
| `terreno_relevo_malhas.md` | Terreno & Malhas | Relevos, montanhas, cliffs, vales, rios/lagos, lava/Hades, deserto, gelo/neve, `blends.txt` e mapeamento Godot 4 |
| `ai_sistema.md` | IA | Módulos, loaders, escrows, plans, queries, personalities, difficulty |
| `god_powers.md` | God Powers | Tipos, targeting, cooldown, favor, efeitos, tech prereqs, customização |
| `cenarios.md` | Cenários | Objetivos, cinemáticas, branching, victory, multiplayer triggers |
| `modelos_animacoes.md` | Modelos | .bar/.gr2/.grn, .lng, skeletons, sockets, LODs, particles, attachments |
| `data_modding.md` | Modding | Extração .bar, edição binária, ferramentas, workflow, testing, versionamento |
| `engine_re_craft_anything.md` | Engenharia Reversa | Análise `aomxnocd.exe` + `granny.dll` (Ghidra 12.1.4) + 17.801 strings `language.dll`/`xpacklanguage.dll` + catálogo XS/C++ |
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

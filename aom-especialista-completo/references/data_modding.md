# Data Modding Workflow — Age of Mythology

Guia completo para extrair, editar, testar e empacotar mods de dados (protox, techtree, triggers, RMS, IA, models).

---

## Ferramentas Necessárias

| Ferramenta | Função | Onde Conseguir |
|------------|--------|----------------|
| **Python 3.10+** | Scripts de extração/validação | Termux / Linux |
| **AOMEd** | Editor visual protox/techtree/triggers/RMS/IA | AoM Heaven / ModDB |
| **Trigger Editor (In-Game)** | Criação visual de triggers | EE/Retold built-in |
| **RMS Editor (In-Game)** | Criação visual de mapas | EE/Retold built-in |
| **Granny Viewer** | Inspecionar .gr2/.grn/.lng | RAD Game Tools (legacy) |
| **Blender + Granny Addon** | Import/export modelos | Community GitHub |
| **languagedll Editor** | Editar textos (displaynameid) | Community |
| **7-Zip / unzip** | Extrair .bar | Qualquer OS |

---

## Estrutura de Dados do Jogo

```
/sdcard/aom/ (EE + Voobly Patch)
├── data/
│   ├── protox.Voobly Balance Patch 6.0.6.0.1      # Units/Buildings stats
│   ├── techtreex.Voobly Balance Patch 6.0.6.0.1   # Technologies
│   ├── data.bar / data2.bar                        # Assets gerais (UI, etc.)
│   ├── *.lgt (lighting), *.cpn (campaign), *.cpx
├── trigger/ / trigger2/                            # Conditions/Effects XML + XS
├── rm/ / rm2/                                      # Random Map Scripts (.xs + .xml)
├── ai/ / ai2/                                      # AI Scripts (.xs) + Personalidades (.xml)
├── god powers/                                     # godpowers.bar / godpowers2.bar
├── models/ / models2/                              # Modelos .bar + animações .lng
├── scenario/                                       # Campanhas .bar
├── history/ / history2/                            # Cinemáticas, diálogos
└── anim/ / avi/ / sound/ / textures/ / fonts/      # Mídia
```

---

## Dados Reais — Inspeção de `/sdcard/aom/data/`

Os dados abaixo foram extraídos automaticamente dos arquivos reais de data, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `data/` | 20 |

### Arquivos Encontrados em `data/`

| Arquivo | Tipo | Tamanho |
|---------|------|---------|
| `data.bar` | Archive (assets gerais) | Veja relatório JSON |
| `data2.bar` | Archive (assets expandidos) | Veja relatório JSON |
| `protox.Voobly Balance Patch 6.0.6.0.1` | Protox binário (unidades/edifícios stats) | Veja relatório JSON |
| `techtreex.Voobly Balance Patch 6.0.6.0.1` | Techtree binário (tecnologias) | Veja relatório JSON |
| `alfheim.lgt` | Lighting/Terrain | Veja relatório JSON |
| `anatolia.lgt` | Lighting/Terrain | Veja relatório JSON |
| `dawn.lgt` | Lighting/Terrain | Veja relatório JSON |
| `default.lgt` | Lighting/Terrain | Veja relatório JSON |
| `dusk.lgt` | Lighting/Terrain | Veja relatório JSON |
| `eclipse.lgt` | Lighting/Terrain | Veja relatório JSON |
| `erebus.lgt` | Lighting/Terrain | Veja relatório JSON |
| `fimbulwinter.lgt` | Lighting/Terrain | Veja relatório JSON |
| `ghost lake.lgt` | Lighting/Terrain | Veja relatório JSON |
| `night.lgt` | Lighting/Terrain | Veja relatório JSON |
| `olympus.lgt` | Lighting/Terrain | Veja relatório JSON |
| `prwordlist.xml` | Word list (XML) | Veja relatório JSON |
| `uimain.xmb` | UI binário | Veja relatório JSON |
| `xpack campaign.cpx` | Campaign binário | Veja relatório JSON |
| `learn to play.cpn` | Campaign (.cpn) | Veja relatório JSON |
| `main campaign.cpn` | Campaign (.cpn) | Veja relatório JSON |

### Tipos de Arquivo Encontrados

| Tipo | Quantidade |
|------|------------|
| light_terrain (.lgt) | 10 |
| xml | 1 |
| xmb_binario | 1 |
| protox_binario | 1 |
| techtreex_binario | 1 |
| outro (.bar, .cpn, .cpx) | 6 |

### Formato Real dos Arquivos `.bar` (VERIFICADO via extração real)

Os 18 arquivos `.bar` em `/sdcard/aom/` foram inspecionados e extraídos usando `scripts/extrair_bar_universal.py`. Relatório completo: `bar_extraido_REAL_relatorio.json/.md`.

**O extrator FUNCIONA para arquivos do tipo `l33t+zlib`**, separando cada arquivo interno individualmente. Para formatos binários complexos (models, textures, sounds, anim), ele extrai o payload bruto.

#### Estrutura do cabeçalho (28 bytes + magic)

```
Bytes 0-7:   zeros / padding
Bytes 8-11:  campo1 (uint32 LE)
Bytes 12-15: campo2 / offset payload (uint32 LE)
Bytes 16-19: campo3 (uint32 LE)
Bytes 20-23: campo4 (uint32 LE)
Bytes 24-27: versão (uint32 LE, sempre 8)
Bytes 28-31: magic identificador (4 bytes ASCII)
Bytes 32+:   payload (varia por tipo)
```

#### Tabela completa dos 18 arquivos `.bar` — com resultados REAIS da extração

| Arquivo | Tamanho | Magic | Tipo | Arquivos internos extraídos | Conteúdo real |
|---------|---------|-------|------|----------------------------|---------------|
| `data/data.bar` | 1,65 MB | `l33t` | protox+techtree zlib | **121 arquivos .xml** | armybanners, buttonsets, cliffs, combatcomparison, commandpanel, corpsedecay, defaultkeymap, layout, costoverridetable, foresttypes, etc. |
| `data/data2.bar` | 2,48 MB | `l33t` | protox+techtree zlib | **130 arquivos .xml** | Mesmo tipo que data.bar, versões expandidas |
| `models/models.bar` | 279 MB | `//==` | Granny 3D binário | **1 payload bruto** (279 MB) | Modelos `.gr2`/`.grn` — estrutura interna complexa, requer engenharia reversa adicional |
| `models/models2.bar` | 142 MB | `//==` | Granny 3D binário | **1 payload bruto** (142 MB) | Modelos 3D expandidos (Xpack cinematics) |
| `god powers/godpowers.bar` | 31 KB | `l33t` | protox zlib | **44 arquivos .xml** | God powers: attractiondistancetocountagainstfoodcap, powerplayerrelation, minimapeventtime, rangeindicatorprotoid, Cease_Fire_Nomad, etc. |
| `god powers/godpowers2.bar` | 53 KB | `l33t` | protox zlib | **71 arquivos .xml** | God powers expandidos: attractiondistancetocountagainstfoodcap, unitwaterbaseproto, powerplayerrelation, etc. |
| `scenario/scenarios.bar` | 14,8 MB | `434db800` | desconhecido | **1 payload bruto** (14,8 MB) | Cenários `.scn` — formato não identificado, requer análise adicional |
| `scenario/scenarios2.bar` | 6,0 MB | `l33t` | protox+techtree zlib | **30 arquivos .xml** | Cenários com timestamps: Apr_16_2003, May__6_2003, etc. (builds do jogo) |
| `textures/textures.bar` | 85 MB | `RTS3` | textura | **1 payload bruto** (85 MB) | Texturas RTS3 — binário, não separado individualmente |
| `textures/textures2.bar` | 34 MB | `RTS3` | textura | **1 payload bruto** (34 MB) | Texturas expandidas |
| `sound/sounds.bar` | 84 MB | `RIFF` | áudio WAV | **1 payload bruto** (84 MB) | Áudio WAV empacotado — não separado individualmente |
| `sound/sounds2.bar` | 60 MB | `RIFF` | áudio WAV | **1 payload bruto** (60 MB) | Áudio expandido |
| `anim/anim.bar` | 3,2 MB | `//==` | Granny animação | **1 payload bruto** (3,2 MB) | Animações `.lng` — strings: set hotspot, version, Visual Building Construction |
| `anim/anim2.bar` | 4,5 MB | `//==` | Granny animação | **1 payload bruto** (4,5 MB) | Animações expandidas: set hotspot, setSelector |
| `ppdata/ppdata.bar` | 1,1 MB | `l33t` | protox zlib | **33 arquivos .xml** | Dados de jogador/perfil: regionlabels, x-schema_CountryInfoSchema, etc. |
| `startup/gamesettings.bar` | 9 KB | `// g` | texto CFG | **1 arquivo .cfg** | game.cfg: noPregameRecording, useESOnline, esoprovider, esoconfigurl, etc. |
| `startup/gamesettings2.bar` | 10 KB | `// g` | texto CFG | **1 arquivo .cfg** | Mesmo tipo que gamesettings.bar |

**Total: 440 arquivos internos extraídos** (429 ES XML + 11 payloads brutos)

---

### Pode haver `.xs`/`.xml` dentro de `.bar`?

**SIM, em 6 dos 18 arquivos.** O extrator encontrou e extraiu 429 arquivos ES XML (UTF-16LE) dentro de arquivos `.bar` do tipo `l33t+zlib`:

| `.bar` | Arquivos ES XML extraídos | Exemplos de nomes |
|--------|--------------------------|-------------------|
| `data/data.bar` | 121 | UI_Army_Banner_Villager, combatcomparison, commandpanel, settlement_level_1, combatcomparison, etc. |
| `data/data2.bar` | 130 | UI_Army_Banner_Villager, combatcomparison, commandpanel, Settlement_Level_1, etc. |
| `god powers/godpowers.bar` | 44 | attractiondistancetocountagainstfoodcap, powerplayerrelation, minimapeventtime, rangeindicatorprotoid, Cease_Fire_Nomad, etc. |
| `god powers/godpowers2.bar` | 71 | attractiondistancetocountagainstfoodcap, unitwaterbaseproto, powerplayerrelation, minimapeventtime, etc. |
| `scenario/scenarios2.bar` | 30 | Apr_16_2003_17_38_32__Game_Build_1_0_0_0_, May__6_2003_18_08_59__Game_Build_1_0_0_0_, etc. |
| `ppdata/ppdata.bar` | 33 | regionlabels, x-schema_CountryInfoSchema, etc. |

**Nos outros 12 arquivos `.bar`**, não há ES XML detectável — são dados binários puros (modelos 3D, texturas, áudio, animações, cenários).

**Conclusão:** Os arquivos `.xs`/`.xml` de triggers, IA e RMS ficam **soltos** nas pastas `trigger/`, `trigger2/`, `ai/`, `ai2/`, `rm/`, `rm2/` — não empacotados dentro de `.bar`. Os `.bar` contêm ES XML de protox/techtree/god powers, não scripts de trigger XS.

---

### Como extrair qualquer `.bar` (extrator funcional)

O script `scripts/extrair_bar_universal.py` realmente extrai arquivos individuais:

```bash
# Extrair um arquivo específico
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/data.bar ./saida/

# Extrair todos de uma vez
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/*.bar /sdcard/aom/models/*.bar ./saida_todos/

# Ver relatório completo
cat references/bar_extraido_REAL_relatorio.md
```

Para arquivos do tipo `l33t+zlib`, cada entrada interna é salva como um arquivo `.xml` individual com nome detectado do conteúdo. Para formatos binários (models, textures, sounds, anim), o payload bruto é salvo.

Os arquivos extraídos são salvos na pasta especificada com `--output` (padrão: `./bar_extraido/`).

---

### Exemplo de conteúdo real extraído

**`data.bar` — armybanners.xml (ES XML UTF-16LE):**
```
X1\x05\x00\x00XR\x04\x00\x00\x00\x07\x00\x00\x00\x02\x00\x00\x00\x0b\x00\x00\x00a\x00r\x00m\x00y\x00b\x00a\x00n\x00n\x00e\x00r\x00s\x00\x06\x00\x00\x00b\x00a\x00n\x00n\x00e\x00r\x00\x02\x00\x00\x00\x05\x00\x00\x00p\x00r\x00o\x00t\x00o\x00\x04\x00\x00\x00t\x00y\x00p\x00e...
```

**`godpowers.bar` — attractiondistancetocountagainstfoodcap.xml:**
Conteúdo ES XML com parâmetros de god power (distância, tipos de unidade, etc.)

**`gamesettings.bar` — gamesettings.cfg:**
```
// This file contains config definitions that will be run by everyone.
// Add things here if they should affect all users by default.
// noPregameRecording
// useESOnline
// esoprovider="dotnet"
// esoconfigurl="http://esdev/developer.xml"
// allMPConnectionTypes
```

### Script para detectar `.xs`/`.xml` dentro de `.bar`

Ver `scripts/detectar_xs_em_bar.py` — busca assinaturas de XS/XML dentro de arquivos `.bar`.

**Limite honesto:** Para formatos binários complexos (models `.gr2`/`.grn`, textures RTS3, sounds WAV, anim `.lng`), o extrator salva o payload bruto como um único arquivo. Separar arquivos individuais dentro desses formatos exigiria engenharia reversa adicional da estrutura de índice interna de cada tipo. Se quiser, posso continuar a engenharia reversa para esses formatos específicos.
```bash
cp /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 /sdcard/aom/backup/
cp /sdcard/aom/data/techtreex.Voobly\ Balance\ Patch\ 6.0.6.0.1 /sdcard/aom/backup/
cp -r /sdcard/aom/trigger /sdcard/aom/backup/
cp -r /sdcard/aom/rm /sdcard/aom/backup/
# ... etc
```

### 2. Extração .bar (Assets Binários)
```bash
# Modelos
python scripts/extrair_bar.py /sdcard/aom/models/models.bar /sdcard/aom/extracted/models/

# God Powers
python scripts/extrair_bar.py /sdcard/aom/god\ powers/godpowers.bar /sdcard/aom/extracted/godpowers/

# Cenários
python scripts/extrair_bar.py /sdcard/aom/scenario/scenarios.bar /sdcard/aom/extracted/scenarios/

# Data geral
python scripts/extrair_bar.py /sdcard/aom/data/data.bar /sdcard/aom/extracted/data/
```

### 3. Inspeção Protox/Techtree (Binário → JSON)
```bash
# Protox
python scripts/inspecionar_protox.py /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 \
  --output /sdcard/aom/mod_work/protox.json --format json

# Techtree
python scripts/inspecionar_techtree.py /sdcard/aom/data/techtreex.Voobly\ Balance\ Patch\ 6.0.6.0.1 \
  --output /sdcard/aom/mod_work/techtree.json --format json
```

### 4. Edição (JSON → JSON modificado)
```bash
# Exemplo: Aumentar HP do Hoplite
jq '.[] | select(.dbid==497) | .maxhitpoints=140' /sdcard/aom/mod_work/protox.json > hoplite_patch.json

# Exemplo: Reduzir custo de tech
jq '.[] | select(.displaynameid==19556) | .cost[0].value1=80' /sdcard/aom/mod_work/techtree.json > tech_patch.json
```

### 5. Validação
```bash
# Protox
python scripts/validar_protox.py /sdcard/aom/mod_work/protox.json --schema

# Techtree
python scripts/validar_techtree.py /sdcard/aom/mod_work/techtree.json --check-refs

# Triggers
python scripts/validar_trigger.py /sdcard/aom/mod_work/meus_triggers.xml --check-refs

# RMS
python scripts/validar_rms.py /sdcard/aom/mod_work/meu_mapa.xs --check-balance

# IA
python scripts/validar_ai.py /sdcard/aom/mod_work/minha_ia.xs --check-queries
```

### 6. Repack (JSON → Binário)
**Nota:** Repack binário (protox/techtree) requer ferramenta externa (AOMEd ou custom packer).
```bash
# Via AOMEd (GUI):
# 1. Abra AOMEd
# 2. File → Load Protox → selecione original
# 3. Edite valores
# 4. File → Save Protox → novo arquivo

# Via script (se disponível):
python scripts/repack_protox.py /sdcard/aom/mod_work/protox.json /sdcard/aom/mod_output/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1.mod
```

### 7. Teste no Jogo
```bash
# 1. Substitua arquivos na instalação (backup primeiro!)
cp /sdcard/aom/mod_output/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1.mod /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1

# 2. Inicie AoM (EE/Retold)
# 3. Teste: Single Player → Skirmish → escolha civ modificada
# 4. Verifique: stats no jogo, tech tree, AI behavior
```

### 8. Versionamento & Changelog
```markdown
# CHANGELOG.md
## v1.0.0 - 2024-01-15
### Protox
- Hoplite (dbid 497): HP 110 → 140 (+27%)
- Villager (dbid 167): carry capacity 10 → 15

### Techtree
- Hoplite Upgrade (displaynameid 19556): Food cost 100 → 80, Gold 50 → 40

### Triggers
- Novo condition "Relic Captured" (ID 22600)
- Novo effect "Grant God Power" (ID 22610)

### RMS
- Novo mapa "Duel 1v1 Balanced" (duel_balanced.xs)
```

---

## Formato Real dos Arquivos `.bar` (descoberto via inspeção de cabeçalho + extração real)

Os 18 arquivos `.bar` em `/sdcard/aom/` foram inspecionados byte a byte usando `scripts/extrair_bar_universal.py`. Relatório completo: `bar_extraido_relatorio.json/.md`.

### Estrutura do cabeçalho (28 bytes + magic)

```
Bytes 0-7:   zeros / padding
Bytes 8-11:  campo1 (checksum ou tamanho)
Bytes 12-15: offset do payload (uint32 LE)
Bytes 16-19: campo3 (uint32 LE)
Bytes 20-23: campo4 (uint32 LE)
Bytes 24-27: versão (uint32 LE, sempre 8)
Bytes 28-31: magic identificador (4 bytes ASCII)
Bytes 32+:   payload (varia por tipo)
```

### Como extrair qualquer `.bar`

O script `scripts/extrair_bar_universal.py` realmente extrai arquivos individuais de cada `.bar`:

```bash
# Extrair um arquivo específico
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/data.bar ./saida/

# Extrair todos de uma vez
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/*.bar /sdcard/aom/models/*.bar ./saida_todos/

# Ver relatório completo
cat references/bar_extraido_REAL_relatorio.md
```

Os arquivos extraídos são salvos na pasta especificada com `--output` (padrão: `./bar_extraido/`).
| `inspecionar_techtree.py` | Techtree binário → JSON | `python inspecionar_techtree.py techtree --output techtree.json` |
| `extrair_bar_universal.py` | Extrai QUALQUER .bar (todos os 18 formatos) | `python extrair_bar_universal.py arquivo.bar pasta_saida/` |
| `detectar_xs_em_bar.py` | Detecta .xs/.xml dentro de .bar | `python detectar_xs_em_bar.py arquivo.bar` |
| `validar_trigger.py` | Valida XML/XS triggers | `python validar_trigger.py triggers.xml --check-refs` |
| `validar_rms.py` | Valida .xs/.xml RMS | `python validar_rms.py mapa.xs --check-balance` |
| `validar_ai.py` | Valida scripts IA | `python validar_ai.py ia.xs --check-queries` |
| `converter_xs.py` | XS ↔ JSON/TS | `python converter_xs.py script.xs --output script.json` |
| `gerar_documentacao.py` | Varre /sdcard/aom → MD | `python gerar_documentacao.py --output references/` |
| `auditar_balance.py` | Compara stats entre civs | `python auditar_balance.py protox.json --civ Greek` |
| `diff_mods.py` | Diff protox/techtree (base vs mod) | `python diff_mods.py base.json mod.json --output diff.md` |

---

## Convenções de Versionamento

```
Formato: <BasePatch>_<ModName>_v<Major>.<Minor>.<Patch>
Exemplo: Voobly_6.0.6.0.1_BalancePlus_v1.2.0

Git tags: v1.2.0, v1.2.1-hotfix
Branch: main (stable), develop (WIP), feature/nova-unidade
```

---

## Testes Automatizados (Checklist)

### Unit Tests (Protox)
- [ ] Todos dbids únicos
- [ ] displaynameid existe no languagedll
- [ ] HP > 0 para unidades vivas
- [ ] Cost ≥ 0 para todas resources
- [ ] PopulationCount ≥ 0
- [ ] AllowedCulture válido (0-4)
- [ ] AllowedAge válido (1-5)
- [ ] Armor values 0.0-1.0 (percent) ou >0 (absoluto)

### Integration Tests (Jogo)
- [ ] Jogo inicia sem crash
- [ ] Tech tree carrega sem erros
- [ ] IA joga sem travar (10 min simulação)
- [ ] Multiplayer 2v2 sincroniza (sem dessync)
- [ ] Campanha carrega cenários modificados
- [ ] RMS gera mapas válidos (10 gerações)

### Balance Tests
- [ ] Stats dentro de ranges históricos (HP, atk, speed)
- [ ] Custos proporcionais ao poder (HP*Attack / Cost ratio)
- [ ] Contrapesos funcionam (cavalaria vs lança, arco vs infantaria)
- [ ] God Powers não quebram jogo (teste cada GP)

---

## Armadilhas Comuns

| Problema | Causa | Solução |
|----------|-------|---------|
| Jogo crasha ao iniciar | Protox corrompido (dbid duplicado, field inválido) | Valide JSON antes de repack |
| Tech não aparece | displaynameid errado / tech pré-req circular | Verifique IDs no languagedll / grafo de pré-reqs |
| IA não treina unidade | `train` array vazio / `unitaitype` errado | Preencha `train` com dbids; `unitaitype` = Villager/Military/Hero |
| RMS não gera mapa | Constraint impossível / ObjectDef sem items | Valide constraints; minDist ≤ maxDist |
| Trigger não dispara | Condition ID errado / Expression sintaxe XS | Use IDs do typetest.xml; teste Expression isolado |
| Dessync Multiplayer | `trChatSendSpoofed` / `rmRand()` / `trTime()` em trigger crítico | Use apenas triggers determinísticos; sync via QuestVars |
| Modelo invisível | .gr2 sem skeleton / socket errado | Verifique rig Mixamo; socket no osso correto |
| Animação não toca | Nome do clip não match `applyToolVisibility` | Nomes: `wood`/`machadinha`=axe, `gold`/`picareta`=pickaxe, etc. |

---

## Recursos Comunitários

| Recurso | Link | Descrição |
|---------|------|-----------|
| **AoM Heaven** | aom.heavengames.com | Wiki, fóruns, downloads |
| **ModDB AoM** | moddb.com/games/age-of-mythology | Mods, ferramentas |
| **AOMEd GitHub** | github.com/aom-modding/AOMEd | Editor open source |
| **Discord AoM Modding** | discord.gg/aommodding | Comunidade ativa |
| **RMS Scripting Guide** | aom.heavengames.com/cgi-bin/forums/display.cgi?action=ct&f=13,20770 | Tutorial RMS |
| **XS Scripting Reference** | aom.heavengames.com/cgi-bin/forums/display.cgi?action=ct&f=13,20771 | Lista funções tr/kb/rm/ai |

---

## Checklist de Release

- [ ] Backup dos originais feito
- [ ] Todas as referências (`references/*.md`) atualizadas
- [ ] Scripts validam sem erros (`python validar_*.py`)
- [ ] Testado single player (todas civs)
- [ ] Testado multiplayer (2v2, 3v3, 4v4)
- [ ] Testado campanha (se modificou cenários)
- [ ] CHANGELOG.md atualizado
- [ ] Git tag criado (`git tag vX.Y.Z`)
- [ ] Arquivos de release empacotados (.zip com instruções)
- [ ] Publicado no ModDB/Discord com screenshots

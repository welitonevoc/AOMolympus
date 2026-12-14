# Engenharia Reversa do Motor AoM: The Titans (`Craft Anything + Ghidra 12.1.4 ARM64`)
> **Gerado em:** 2026-12-13 | **Fonte:** `/sdcard/aom/` (read-only) | **Artefatos brutos:** `Extraido/re_craft_anything/`
## 1. Inventário de Binários Analisados
| Binário | Arquitetura | Estado | Métricas / Descobertas |
|---|---|---|---|
| `aomx.exe` | PE x86 (32-bit), MSVC 6.0 | Packed (entropia `.text` = 7.97) | Proteção de CD original; usar `aomxnocd.exe` para análise estática |
| `aomxnocd.exe` | PE x86 (32-bit), MSVC 6.0 | **Limpo (desempacotado)** | Entry `0x4ce392`, 3.769 funções, 42.860 basic blocks, 67.071 xrefs, 17.062 strings, 431 imports (17 DLLs) |
| `granny.dll` | PE DLL x86 (32-bit), MSVC | **Limpo + Ghidra 12.1.4** | Entry `0x100509e2`, **101 exports** Granny 3D 1.x (`granny_ghidra_decompile.json`) |
| `language.dll` | PE DLL x86 (recursos) | **Extraído** | **7.779 strings** UTF-16LE (`language_strings.json`) |
| `xpacklanguage.dll` | PE DLL x86 (recursos) | **Extraído** | **10.022 strings** UTF-16LE (`xpacklanguage_strings.json`) |

## 2. Pastas Completadas em `Extraido/`
Além dos 12.270 arquivos previamente extraídos dos `.bar` (`anim`, `data`, `gamesettings`, `godpowers`, `json_convertido`, `ppdata`, `scenarios`, `sounds`, `textures`), foram copiadas de `/sdcard/aom/` para `Extraido/` as 11 pastas faltantes (1.920 arquivos):
- `ai/` (57), `ai2/` (122) — scripts XS de IA
- `rm/` (44), `rm2/` (56) — scripts XS de Random Maps
- `trigger/` (3), `trigger2/` (4) — definições de triggers
- `gfxconfig/` (98), `gfxconfig2/` (99) — perfis gráficos
- `history/` (628), `history2/` (800) — compêndio e lore
- `startup/` (9) — configs de inicialização

## 3. Catálogo do Motor `aomxnocd.exe` (`aomx_engine_catalog.json`)
| Categoria | Quantidade | Uso no Projeto Olympus |
|---|---|---|
| `xs_ai_api` | **208** | Funções `ai*` da engine XS (planos, economia, ataque, defesa, GodPowers) |
| `xs_kb_api` | **318** | Funções `kb*` da Knowledge Base (queries de unidades, recursos, áreas) |
| `xs_tr_api` | **177** | Funções `tr*` de Triggers de campanha/cenário |
| `xs_rm_api` | **163** | Funções `rm*` de geração procedural de mapas (RMS) |
| `engine_constants` | **141** | Constantes `const int c...` registradas pela engine no runtime XS |
| `cpp_classes` | **160** | Classes e métodos C++ internos (`BUnit::`, `BAIPlan*::`, etc.) |
| `combat_damage_strings` | **362** | Marcadores de combate, dano (Hack/Pierce/Crush), bônus, armadura e coleta |
| `pathfinding_formation_strings` | **80** | Marcadores de pathfinding, obstrução, formações e movimento |
| `godpower_tech_strings` | **409** | Marcadores de God Powers, Tech Tree, Idades, Favor e Unidades Míticas |
| `file_formats` | **44** | Referências a `.bar`, `.brg`, `.grn`, `.ddt`, `.xmb`, `.prt`, etc. |

### Amostra de Classes C++ Internas (`B*::`)
```text
Finished BGame::initializeDependent
BRecordGame::startUpdatePlayback !mGameStream->getFileMarkerPost
BRecordGame::startUpdatePlayback !mGameStream->getFileMarker
BRecordGame::startUpdatePlayback isBuffered && !buffering
BRandomMapGenerator::initializeTerrain -- failed: terrain size not yet set!
BRandomMapGenerator::initializeTerrain -- failed: could not find mix specified
BRandomMapGenerator::initializeTerrain -- failed: you must set a valid sea type to create a water based map.
BRandomMapGenerator::initializeTerrain -- failed: could not get gameuistate.
BRandomMapGenerator::initializeTerrain -- failed: could not get terrain type manager
BRandomMapGenerator::initializeTerrain -- failed: terrain did not initialize properly.
BRandomMapGenerator::initializeTerrain -- failed: could not allocate terrain
BRandomMapGenerator::initializeTerrain -- failed: no world!
BRandomMapGenerator::initializeTerrain -- failed: bad type string!
BTriggerRuntime::update:
BXSRuntime::interpretCode:
BXSRuntime::interpretRules: currentTime=%d, timeLimit=%d:
BXSRuntime::interpretTrigger: currentTime=%d:
BXSRuntime::interpretHandler: functionID=%d, parameter=%d:
BXSRuntime::interpretBreakpoint:
BXSRuntime::interpretEvents: %d events:
BStats::getResultPlayerStats -- pEntityStats is NULL
BStats::getResultPlayerStats -- pEntityStatsResult is NULL
BStats::launchPlayerStats -- pEntityStats is NULL
BStats::getResultSummaryStats -- pSummaryStats is NULL
BStats::getResultSummaryStats -- pSummaryStatsResult is NULL
```

### Amostra de Constantes da Engine (`const int c...`)
```text
const int cMapResources=%d;
const int cMapSize=%d;
const int cConnectEnemies=%d;
const int cConnectAllies=%d;
const int cConnectPlayers=%d;
const int cConnectAreas=%d;
const int cCiv%s=%d;
const int cCulture%s=%d;
const int cNumberTeams=%d;
const int cNumberNonGaiaPlayers=%d;
const int cNumberPlayers=%d;
const int cGameModeDeathmatch=%d;
const int cGameModeLightning=%d;
const int cGameModeConquest=%d;
const int cGameModeSupremacy=%d;
const int cUnitStateAliveOrBuilding=%d;
const int cUnitStateAny=%d;
const int cUnitStateDead=%d;
const int cUnitStateAlive=%d;
const int cUnitStateBuilding=%d;
const int cUnitStateNone=%d;
const int cUnitType%s=%d;
const int cTech%s=%d;
const int cWallTypeArea=%d;
const int cWallTypeRing=%d;
```

### Amostra de Formatos Proprietários Referenciados
```text
%s*.xmb
%sterrain1.tga
textures\%s_miplevel%d.tga
textures\%s_face%d_miplevel%d.tga
ppdata.bar
godpowers2.bar
scenarios.bar
scenarios2.bar
gamesettings2.bar
sounds.bar
sounds2.bar
data2.bar
anim2.bar
models.bar
models2.bar
textures.bar
textures2.bar
.xmb
xpack\xMusic\a matt named kittens.mp3
Music\Interface\ma'am...some other sunset.mp3
Music\Interface\If you can use a doorknob.mp3
Music\Interface\gank sneakin'.mp3
%s - %d %d.tga
.grn
.prt
```

## 4. API Granny 3D (`granny.dll` — 101 Exports + Ghidra 12.1.4)
Principais grupos de funções exportadas por `granny.dll` (decompilação completa das rotinas `GrannyOpen*` em `Extraido/re_craft_anything/granny_ghidra_decompile.json`):
- **Abertura/Ciclo de Vida:** `_GrannyOpenVersion@20`, `_GrannyOpenModel@12`, `_GrannyOpenAnimation@12`, `_GrannyOpenSequence@12`, `_GrannyOpenPose@12`, `_GrannyClose@4`
- **Animação & Blend:** `_GrannyAddAnimation@16`, `_GrannyAddControlledAnimation@20`, `_GrannyAddControlledIK@40`, `_GrannyAdvanceTime@12`, `_GrannySetAnimationParameter@24`
- **Esqueleto & Attachments:** `_GrannyGetBoneCount@12`, `_GrannyGetBoneIndexFromName@16`, `_GrannyGetBoneTreeState@20`, `_GrannyAttachSequence@32`, `_GrannyWearSequence@16`
- **Renderização & Raycast:** `_GrannyLockSequenceForRendering@16`, `_GrannyLockNextNewMesh@12`, `_GrannyLockSequenceForRayIntersection@20`

## 5. Decompilação Completa em Lote (`Ghidra 12.1.4 ARM64`)

Projeto Ghidra persistente em `/data/user/0/com.agy/files/usr/tmp/ghidra-projects/aomx_re` (31.009 funções decompiladas no total, **99,99% de sucesso**).

### `granny.dll` (`Extraido/re_craft_anything/decompiled/granny/`)
- **Total:** 2.231 funções (**2.230 OK**, 1 falha) em 54s
- `granny_3d.c`: 103 funções (API Granny 3D)
- `core_misc.c`: 2.128 funções internas
- Índice: `functions_index.json` + `summary.md`

### `aomxnocd.exe` (`Extraido/re_craft_anything/decompiled/aomx/`)
- **Total:** 28.778 funções (**28.776 OK**, 2 falhas) em 11m17s
- `godpowers_tech.c`: 31 funções
- `combat_economy.c`: 28 funções
- `pathfinding_formation.c`: 22 funções
- `triggers_rm.c`: 12 funções
- `formats_bar_brg_grn.c`: 12 funções
- `ai_kb.c`: 6 funções
- `granny_3d.c`: 4 funções
- `core_misc.c`: 28.663 funções (núcleo C++ completo da engine)
- Índice: `functions_index.json` + `summary.md`


---

## Especificacao Verificada: Extracao de Modelos `.bar` / `.brg` (`MESI v22`) e Texturas `.ddt`

Documentado via engenharia reversa (`aomxnocd.exe` / Craft Anything) + verificacao binaria em `/sdcard/aom/models/models.bar` + referencias da comunidade (*AoM-Blender-Addon*, *AoM Model Editor*):

### 1. Formato `.bar` (`models.bar`, `textures.bar`)
- Header em `0x08`: `dir_off (uint32)`, `count (uint32)` (8.658 arquivos em `models.bar`).
- Em `0x14`: `table_off (uint32)` — tabela de `count` offsets `uint32` apontando para registros a partir de `table_off + count * 4`.
- Cada registro: `entry_off (uint32)`, `entry_sz (uint32)`, `entry_sz2 (uint32)`, `meta (8 bytes)`, `filename (ASCII null-terminated)`.

### 2. Formato `.brg` (`BANG` + `MESI v22` + `MTRL`)
- Magic `BANG` em `0x00` (28 bytes), seguido do bloco `MESI` em `0x1C` (`version=22`, `format=4`, `num_verts (uint16)`, `num_faces (uint16)`).
- Layout binario exato de `MESI v22` (validado em `building g housea age0.brg`, 293 verts, 139 faces):
  - `MESI + 84`: posicoes dos vertices (`nv * 6` bytes, `float16 <eee`, sistema *Left-Handed*).
  - `+ nv * 6`: normais (`nv * 6` bytes, `float16 <eee`).
  - `+ nv * 12`: coordenadas UV (`nv * 4` bytes, `float16 <ee`, inverter `1.0 - v` para glTF/Godot).
  - `+ nv * 16`: `face_materials` (`nf * 2` bytes, `uint16 <H` indicando qual bloco `MTRL` pertence a cada face).
  - `+ nf * 2`: indices das faces (`nf * 6` bytes, `uint16 <HHH`).
- Blocos `MTRL` no final do arquivo definem os nomes das texturas (ex.: `Building G Age0`, `Building Attachments`).

### 3. O que e obrigatorio para uma extracao 100% fiel (sem artefatos)
1. **Filtrar `Building Attachments`:** faces cujo `face_material` aponta para `Building Attachments` sao planos/ancoras invisiveis de anexos do motor — devem ser descartados ou separados, nunca renderizados como geometria solida.
2. **Separar submalhas por `MTRL`:** cada `MTRL` usa sua propria textura `.ddt` de `textures.bar`.
3. **Player Color no canal Alpha das `.ddt`:** no AoM, o canal Alpha das texturas de construcoes/unidades representa a **mascara de cor do jogador** (nao transparencia). Ao converter `.ddt -> .png`, o alpha deve ser composto com a cor da faccao ou separado em mascara.
4. **Ferramentas de referencia:** *MrTheRich/AoM-Blender-Addon* (GitHub) e *Petar's AoM Model Editor* (conversor completo `.brg`/`.grn` -> `glTF/glb`).

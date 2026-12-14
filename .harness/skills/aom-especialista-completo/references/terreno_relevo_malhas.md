# Terreno, Relevos, Água, Biomas, Texturas e Malhas — Age of Mythology Original

> **Fonte real inspecionada:** `/sdcard/aom/rm2/*.xs` (27 mapas Titans) e `/sdcard/aom/textures/textures.bar` + `textures2.bar` (395 entradas em `terrain\`, incluindo `terrain\blends.txt`).
> Atualizado: 2026-12-13.

---

## 1. Como a Malha e as Texturas são Montadas no AoM Original

1. **Grade de vértices (heightfield único):** o mapa inteiro é uma malha contínua de `size × size` metros (cada tile = 2m). Cada vértice guarda **altura (`Y`)** e **tipo de terreno** (1 textura base por tile).
2. **Transições por máscaras (`terrain\blends.txt`):** em vez de ruído aleatório, o motor compara o terreno de um tile com seus 8 vizinhos e aplica uma máscara alpha 8-bit (`fmt=7`, `32×32`) do conjunto `newdefault` (`blendcornerbh`, `blendedgebh`, `blendtwoedgesbh`, `blendlshapebh`, `blendushapebh`, `blendcirclebh`, etc., mais variantes `*shorebh` para costa).
3. **Camadas concêntricas (`rmAddAreaTerrainLayer`):** toda área criada no RMS pode receber anéis de transição (`minDist`, `maxDist` em tiles) — ex.: `IceA` no centro → `IceB` (6–10) → `SnowGrass25` (0–8) → `SnowB`.
4. **Suavização e mistura de altura:**
   - `rmSetAreaBaseHeight(id, h)` define a cota da área em metros AoM.
   - `rmSetAreaSmoothDistance(id, d)` suaviza a rampa da borda (`10` = encosta firme, `20` = suave, `50` = bacia de lago/oásis).
   - `rmSetAreaHeightBlend(id, n)` define passos de mistura (`1`–`2` padrão; `4` para colinas largas de tundra).

---

## 2. Relevos, Montanhas, Penhascos (Cliffs) e Vales

| Recurso | Como o AoM monta no `.xs` | Texturas reais (`textures.bar`) |
|---|---|---|
| **Montanhas / Bordas altas** | `rmTerrainInitialize("cliffNorseA", 12.0)` (Jotunheim) ou `rmTerrainInitialize("CliffEgyptianA", 9.0)` (Valley of Kings) cria o mapa inteiro elevado, e depois escava os vales jogáveis em `BaseHeight = 0.0` a `2.0`. | `cliffgreeka/b`, `cliffegyptiana/b`, `cliffnorsea/b`, `hadescliff`, `mountain01..04`, `mountainfloora/b` |
| **Platôs com penhascos e rampas** | `rmSetAreaCliffType(id, "Greek"\|"Norse"\|"Hades")` + `rmSetAreaCliffHeight(id, 7..9, 1.0, 0.5..1.0)` + `rmSetAreaCliffEdge(id, count, size, variance, spacing, mapEdge)`. As aberturas no `CliffEdge` formam as **rampas naturais** (Acropolis, Erebus, Ghost Lake, Highland). | Parede automática do `CliffType` + chão do platô (`GrassA`, `Hades4`, `SnowB`) |
| **Vales e passagens** | Escavados com `rmSetAreaBaseHeight(teamID, 0.0)` / `plainsID = 2.0` + `rmCreateConnection` entre vales (Jotunheim, Valley of Kings). | `cliffNorseB` / `cliffEgyptianB` nas bordas do vale (`0..3` tiles) |
| **Colinas e ondulações** | Áreas pequenas de elevação (`elevID`) com `BaseHeight` `3.0–5.0` (Acropolis/Nile/Savannah) ou `8.0–10.0` (Tundra/Erebus) e `HeightBlend` `1–4`. | `GrassB`, `GrassDirt25/50/75`, `TundraGrassA/B`, `SavannahA/B/C` |
| **Rochas e formações** | Combinação de patches de terreno rochoso (`TundraRockA/B`, `rocka/c/d/e`, `blackrock`) + objetos 3D (`Rock Granite Big/Small`, `Rock Sandstone`, `Rock River`). | `tundrarocka/b`, `rocka/c/d/e`, `blackrock`, `miningground` |

---

## 3. Rios, Lagoas, Lagos e Mares

- **Plano único de água (`rmSetSeaLevel`):** a água é um plano horizontal na cota `seaLevel`. Qualquer vértice com `Y < seaLevel` fica submerso; a inclinação da malha define a margem.
  - Mapas secos: `rmSetSeaLevel(-8)` (Acropolis), `0.0` (Oasis, Ghost Lake, Jotunheim, Valley of Kings, River Nile).
  - Mapas com água alta: `1.0` (Highland, Marsh), `5.0` (Erebus), `6.0` (Savannah).
- **Lagos e lagoas isoladas:** `rmSetAreaWaterType(id, "<tipo>")` + `rmSetAreaBaseHeight(id, 0.0)` + `rmSetAreaSmoothDistance(id, 50)`:
  - `Greek River` (Acropolis, Highland)
  - `Egyptian Nile` (River Nile, Oasis, Valley of Kings)
  - `Savannah Water Hole` (Savannah)
  - `Tundra Pool` (Tundra)
  - `Marsh Pool` (Marsh)
  - `Styx River` (Erebus)
- **Mares costeiros:** `Mediterranean Sea`, `Aegean Sea`, `North Atlantic Ocean`, `Norwegian Sea`, `Red Sea`.
- **Texturas de água e margens:**
  - Animação de água: `water0000..water0029` (30 quadros) + `waterbump0000..0030`; para o Rio Estige / Erebus: `blackwater0001..blackwater0008` (8 quadros).
  - Margens/costas: `shorelinemediterraneana..d`, `shorelineaegeana..c`, `shorelineatlantica..c`, `shorelinenorwegiana..c`, `shorelineredseaa..c`, `shorelinetundraa..d`, `shorelinesanda`, `rivergrassya..c`, `rivericya..c`, `rivermarsha..c`, `riversandya..c`, `corala..f`.

---

## 4. Biomas Especiais no Original

### Magma / Lava / Submundo (Erebus — `rm2/erebus.xs`)
- **Base:** `rmSetSeaType("styx river")` + `rmTerrainInitialize("HadesCliff")` + platôs em `BaseHeight = 7.0..10.0` com `rmSetAreaCliffType("Hades")` (`CliffHeight = 9`).
- **Lava e rocha vulcânica:** manchas (`lavaPatch`) usando `Hades3` (rachaduras de magma incandescente), `Hades4/5/7` (basalto/cinza), `Hades1/2` (bordas escuras) e `HadesBuildable1/2` (áreas planas construíveis).

### Areia / Deserto / Oásis / Savana (`oasis.xs`, `river nile.xs`, `savannah.xs`, `valley of kings.xs`)
- **Deserto/Oásis:** base `SandC`, anéis `SandA` (1–2) e `SandB` (0–1), 4 núcleos de água `Egyptian Nile` cercados por anéis de palmeiras (`forestfloorpalm`) com `SmoothDistance = 50`.
- **Savana:** base `SavannahA`, variações `SavannahB/C/D`, `forestfloorsavannah`, lagoas `savannah water hole` (`BaseHeight = 0.0` contra terreno `4.0`).

### Gelo / Neve / Tundra (`ghost lake.xs`, `tundra.xs`, `jotunheim.xs`)
- **Ghost Lake:** base `SnowB`, lago central congelado em `BaseHeight = -1.0` pintado com `IceA` (0–6) e `IceB` (6–10) — **gelo navegável a pé**, sem água aberta — e bordas `SnowGrass25` (0–8) + penhascos `Norse`.
- **Tundra:** base `TundraRockA`, colinas (`wrinkles`) de `TundraGrassA/B` (`BaseHeight = 8–10`, `HeightBlend = 4`), poças `Tundra Pool`, `forestfloortundra` e `shorelinetundraa..d`.

---

## 5. Mapeamento no Projeto Olympus (Godot 4)

- **Extrator:** `scripts/pipeline/extract_aom_terrain_textures.py` → extrai os 320 PNGs (`fmt=3` indexado + `fmt=7` máscaras) para `assets/textures/terrain/aom/` (gitignored, R9).
- **Biblioteca + Shader:** `scripts/world/aom_terrain_library.gd` (`AomTerrainLibrary`):
  - Splat de 4 camadas (`R, G, B, A` na cor do vértice) × 2 variantes AoM por camada + penhasco por inclinação (`tex_cliff`) + máscara original `blendedgebh.png` (`tex_blend`).
  - Água animada via `Texture2DArray` (`load_water_sequence_array`: `water0000..0029` e `blackwater0001..0008`).
- **Geradores conectados:** `scripts/world/native_aom_map_generator.gd` (Acropolis, Tundra) e `scripts/world/biome_map_generator.gd` (todos os 5 biomas).

---

## 6. Iluminação (`rmSetLightingSet`) e Mecânicas Especiais dos 27 Mapas

- **Iluminação por mapa:** o AoM usa `rmSetLightingSet("<nome>")` (arquivos `.lgt` em `lighting/`) para definir sol, cor ambiente, neblina e skybox (ex.: `egypt`, `norse`, `erebus`, `tundra`, `rain`, `night`).
- **Mecânicas únicas por mapa que não são apenas bioma:**
  - `Ghost Lake`: lago central de gelo sólido navegável a pé (`IceA`/`IceB` em `BaseHeight = -1.0`, sem água aberta).
  - `Jotunheim` / `Valley of Kings`: mapa inteiro elevado (`cliffNorseA` 12m / `CliffEgyptianA` 9m) com vales escavados e passagens (`rmCreateConnection`).
  - `Erebus`: `Styx River` (`blackwater`), platôs `HadesCliff` com rampas e manchas de lava `Hades3`.
  - `King of the Hill`: morro central elevado com **Plenty Vault** no topo.
  - `Nomad`: início sem Town Center (apenas aldeões).
  - `Oasis`: 4 núcleos de água `Egyptian Nile` cercados por anéis de palmeiras (`forestfloorpalm`).

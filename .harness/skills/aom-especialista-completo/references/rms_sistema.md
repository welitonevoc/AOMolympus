# Random Map Scripts (RMS) — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/rm/*.xs` + `*.xml` — Mapas base (EE)
- `/sdcard/aom/rm2/*.xs` + `*.xml` — Mapas expandidos (Retold/Voobly)
- `/sdcard/aom/rm/randommaps.set` — Lista de mapas "Fast"
- `/sdcard/aom/rm/fastrandom.set` — Lista de mapas rápidos

**Formato:** `.xs` (lógica XS) + `.xml` (configuração UI) — mesmo motor XS dos triggers

---

## Estrutura de um Mapa RMS (.xs)

### Assentamentos vazios e centros da cidade

O AoM distingue o ponto de expansão neutro do centro da cidade construído. Os
RMS usam o protótipo `Settlement` para pontos comuns e `Settlement Level 1` para
os assentamentos iniciais dos jogadores. O visual genérico `Settlement` é
definido por `Visual Building Settlement` em `settlement_anim.txt`; já o
protótipo evolutivo `Settlement Level 1` usa visuais por cultura/era, como
`Building G Settlement0` e `Building G Settlement01` para os gregos, em
`settlement level 1_anim.txt`. Portanto, o ponto vazio não deve reutilizar o
centro grego/egípcio construído nem receber um toro procedural como decoração.

**Fonte consultada em 2026-12-18:** `/sdcard/aom/rm2/acropolis.xs` (linhas de
definição dos objetos `Settlement` e `Settlement Level 1`), arquivos extraídos
`extraido/anim2/settlement_anim.txt` e
`extraido/anim2/settlement level 1_anim.txt`. O `Settlement` comum é objeto
neutro reivindicável; ao ser reivindicado, o jogo o substitui pelo centro da
cidade pertencente ao jogador. No Olympus, `models/neutral/empty_settlement.glb`
usa somente a primitiva do material original `Building Settlement`, isolada do
GLB extraído `models/civilizations/egyptian/cidade/settlement_level_1/settlement_level_1_base.glb`;
as primitivas egípcias de `Settlement Level 1` não representam o ponto neutro.

```xs
// Main entry point
void main(void)
{
  // 1. Status text
  rmSetStatusText("", 0.01);

  // 2. Map Size
  int playerTiles = 8500;
  if (cMapSize == 1) { playerTiles = 11050; }  // Large
  int size = 2.0 * sqrt(cNumberNonGaiaPlayers * playerTiles / 0.9);
  rmEchoInfo("Map size=" + size + "m x " + size + "m");
  rmSetMapSize(size, size);

  // 3. Sea Level
  rmSetSeaLevel(-8);  // Terra: -8; Naval: -2 a 0

  // 4. Base Terrain
  rmTerrainInitialize("GrassA");

  // 5. Define Classes
  int classPlayer = rmDefineClass("player");
  rmDefineClass("corner");
  rmDefineClass("starting_settlement");
  int classTower = rmDefineClass("starting_towers");
  int classLake = rmDefineClass("lake");
  int classForest = rmDefineClass("forest");
  int classFirstForest = rmDefineClass("starting_forest");

  // 6. Constraints
  int edgeConstraint = rmCreateBoxConstraint("edge_of_map",
    rmXTilesToFraction(2), rmZTilesToFraction(2),
    1.0 - rmXTilesToFraction(2), 1.0 - rmZTilesToFraction(2));

  if (cNumberNonGaiaPlayers < 4)
    rmCreateBoxConstraint("far_avoid_edge",
      rmXTilesToFraction(30), rmZTilesToFraction(30),
      1.0 - rmXTilesToFraction(30), 1.0 - rmZTilesToFraction(30));
  else
    rmCreateBoxConstraint("medium_avoid_edge",
      rmXTilesToFraction(20), rmZTilesToFraction(20),
      1.0 - rmXTilesToFraction(20), 1.0 - rmZTilesToFraction(20));

  int cornerConstraint = rmCreateClassDistanceConstraint("stay_away_from_corner",
    rmClassID("corner"), 15.0);
  int cornerOverlapConstraint = rmCreateClassDistanceConstraint("dont_overlap_corner",
    rmClassID("corner"), 2.0);
  int playerConstraint = rmCreateClassDistanceConstraint("stay_away_from_players",
    classPlayer, 15.0);

  // 7. Player Placement
  for (int i = 1; i <= cNumberNonGaiaPlayers; i++) {
    int playerConstraint = rmCreateClassDistanceConstraint("player_" + i,
      classPlayer, 15.0);  // Distância entre players
    // ... lógica de posicionamento
  }

  // 8. Object Definitions (Objetos a colocar)
  // Árvores
  int treeID = rmCreateObjectDef("tree");
  rmAddObjectDefItem(treeID, "Tree Oak", 1, 0.0);
  rmSetObjectDefMinDistance(treeID, 4.0);
  rmAddObjectDefConstraint(treeID, playerConstraint);
  rmAddObjectDefConstraint(treeID, edgeConstraint);

  // Florestas
  int forestID = rmCreateObjectDef("forest");
  rmAddObjectDefItem(forestID, "Tree Oak", 1, 0.0);
  rmSetObjectDefMinDistance(forestID, 2.0);
  rmAddObjectDefConstraint(forestID, classFirstForest);
  rmPlaceObjectDefAtLoc(forestID, classFirstForest, 0.5, 0.5, 100);

  // Ouro
  int goldID = rmCreateObjectDef("gold");
  rmAddObjectDefItem(goldID, "Gold Large", 1, 0.0);
  rmSetObjectDefMinDistance(goldID, 6.0);
  rmAddObjectDefConstraint(goldID, playerConstraint);
  rmPlaceObjectDefAtLoc(goldID, classPlayer, 0.5, 0.5, 3);

  // 9. Terrain Patches (Opcional)
  // rmTerrainPatch(...)

  // 10. Finalize
  rmSetStatusText("", 1.0);
}
```

---

## Funções RMS Principais (rm*)

### Mapa & Terreno
```c
// Tamanho
void rmSetMapSize(float widthMeters, float heightMeters);
void rmSetSeaLevel(float levelMeters);  // Negativo = terra, 0 = nível do mar

// Terreno Base
void rmTerrainInitialize(string baseTerrainType);
// Tipos: "GrassA", "GrassB", "GrassC", "GrassD", "DirtA", "DirtB", "DirtC",
// "SandA", "SandB", "SandC", "SnowA", "SnowB", "DesertA", "DesertB",
// "MarshA", "MarshB", "Water", "DeepWater", "CliffA", "CliffB", "CliffC",
// "RoadA", "RoadB", "LavaA", "LavaB"

// Terrain Patches (áreas de terreno diferente)
void rmTerrainPatch(string name, int classID, string terrainType, float opacity=1.0);
// Ex: rmTerrainPatch("dirt_path", classPlayer, "DirtA", 0.8);
```

### Classes & Constraints
```c
// Classes (grupos de posicionamento)
int rmDefineClass(string className);  // Retorna classID
int rmClassID(string className);      // Obtém ID existente

// Constraints (restrições de posicionamento)
// Box: retângulo em coordenadas normalizadas 0..1
int rmCreateBoxConstraint(string name, float x1, float z1, float x2, float z2);

// Distância de Classe
int rmCreateClassDistanceConstraint(string name, int classID, float distanceMeters);

// Distância de Terreno
int rmCreateTerrainDistanceConstraint(string name, string terrainType, bool inside, float distanceMeters);

// Distância de Água
int rmCreateWaterDistanceConstraint(string name, float distanceMeters);

// Cliff Constraint
int rmCreateCliffConstraint(string name, bool avoid);

// Player Constraint (distância entre players)
int rmCreatePlayerConstraint(string name, float minDistMeters, float maxDistMeters);
```

### Conversões Tile ↔ Metro ↔ Fração
```c
// Tiles para Fração (0..1 do mapa)
float rmXTilesToFraction(int tiles);
float rmZTilesToFraction(int tiles);

// Fração para Metros
float rmXFractionToMeters(float fraction);
float rmZFractionToMeters(float fraction);

// Metros para Tiles (aproximado)
int rmMetersToXTiles(float meters);
int rmMetersToZTiles(float meters);
```

**Constante:** 1 Tile = 4 metros. Mapa padrão 256x256 tiles = 1024x1024 metros.

### Object Definitions (Definições de Objetos)
```c
// Cria definição de objeto
int rmCreateObjectDef(string name);

// Adiciona item (proto unit) à definição
void rmAddObjectDefItem(int objDefID, string protoUnitName, int weight, float minDistance);

// Múltiplos items (pesos relativos)
rmAddObjectDefItem(forestID, "Tree Oak", 3, 1.0);
rmAddObjectDefItem(forestID, "Tree Pine", 2, 1.0);
rmAddObjectDefItem(forestID, "Tree Palm", 1, 1.0);

// Distâncias
void rmSetObjectDefMinDistance(int objDefID, float meters);
void rmSetObjectDefMaxDistance(int objDefID, float meters);

// Constraints no objeto
void rmAddObjectDefConstraint(int objDefID, int constraintID);

// Placement
// Em localização específica (fração 0..1)
void rmPlaceObjectDefAtLoc(int objDefID, int classID, float xFrac, float zFrac, int count);

// Ao longo de linha
void rmPlaceObjectDefAlongLine(int objDefID, float x1, float z1, float x2, float z2, int count, float spacing);

// Em área (classe)
void rmPlaceObjectDefInArea(int objDefID, int classID, int count, float minDist, float maxDist);
```

### Player Start & Town Center
```c
// Town Center placement
void rmPlaceStartingTownCenter(int playerID, int classID, float xFrac, float zFrac);
// Ou usa o sistema automático de classes "player" e "starting_settlement"
```

### Debug & Info
```c
void rmEchoInfo(string message);  // Log no console do jogo
void rmSetStatusText(string text, float progress);  // UI de loading (0.0 a 1.0)
```

---

## Arquivo .xml (Configuração UI)

```xml
<?xml version="1.0" encoding="UTF-8"?>
<randomMap displayNameID="20465"
           imagepath="ui\ui_map_random_fast_256x256"
           helpTextID="18882"
           cannotReplace="">
  <map>Alfheim</map>
  <map>Anatolia</map>
  <map>Ghost Lake</map>
  <map>Mediterranean</map>
  <map>Midgard</map>
  <map>Oasis</map>
  <map>Savannah</map>
  <map>Watering Hole</map>
</randomMap>
```

- `displayNameID`: String ID no languagedll (nome no menu)
- `imagepath`: Imagem de preview (256x256)
- `helpTextID`: String ID da descrição
- `cannotReplace`: Se true, não substitui mapa base
- `<map>`: Nomes dos arquivos .xs (sem extensão) incluídos neste set

---

## Mapas Base (EE) — `/sdcard/aom/rm/`

| Mapa | Arquivo .xs | Tipo | Características |
|------|-------------|------|-----------------|
| Acropolis | acropolis.xs | Land | Colina central, players nas encostas |
| Alfheim | alfheim.xs | Land | Florestas densas, clareiras |
| Anatolia | anatolia.xs | Land | Planície aberta, rios |
| Archipelago | archipelago.xs | Water | Ilhas pequenas, naval |
| Erebus | erebus.xs | Land | Escuro, cavernas, ouro no centro |
| Ghost Lake | ghost_lake.xs | Hybrid | Lago central, terra nas bordas |
| Jotunheim | jotunheim.xs | Land | Montanhoso, neve |
| King of the Hill | king_of_the_hill.xs | Land | Colina central = victory |
| Mediterranean | mediterranean.xs | Hybrid | Mar mediterrâneo, ilhas |
| Midgard | midgard.xs | Land | Padrão balanceado |
| Nomad | nomad.xs | Land | Sem TC inicial, wagons |
| Oasis | oasis.xs | Land | Deserto, oásis central |
| River Nile | river_nile.xs | Hybrid | Rio central, terra fértil |
| Savannah | savannah.xs | Land | Planície africana, animais |
| Sea of Worms | sea_of_worms.xs | Water | Serpentes marinhas |
| Sudden Death | sudden_death.xs | Land | TC frágil, 1 hit kill |
| Team Migration | team_migration.xs | Land | Teams migram juntos |
| The Unknown | the_unknown.xs | Land | Mapa aleatório a cada jogo |
| Valley of Kings | valley_of_kings.xs | Land | Vale central, monumentos |
| Vinlandsaga | vinlandsaga.xs | Hybrid | Terra + água, estilo viking |
| Watering Hole | watering_hole.xs | Land | Poço central, animais |

---

## Mapas Expandidos (Retold/Voobly) — `/sdcard/aom/rm2/`

Adiciona: Highland, Islands, Land Unknown, Marsh, Megaopolis, Tundra, etc.

---

## Exemplo Prático: Mapa "Custom Duel 1v1"

```xs
// custom_duel.xs
void main(void)
{
  rmSetStatusText("", 0.01);

  // Mapa pequeno para 2 players
  int size = 2.0 * sqrt(2 * 5000 / 0.9);  // ~210m
  rmSetMapSize(size, size);
  rmSetSeaLevel(-8);
  rmTerrainInitialize("GrassA");

  // Classes
  int classPlayer = rmDefineClass("player");
  int classGold = rmDefineClass("gold");
  int classWood = rmDefineClass("wood");
  int classRelic = rmDefineClass("relic");

  // Constraints
  int edge = rmCreateBoxConstraint("edge",
    rmXTilesToFraction(3), rmZTilesToFraction(3),
    1.0 - rmXTilesToFraction(3), 1.0 - rmZTilesToFraction(3));
  int playerDist = rmCreateClassDistanceConstraint("player_dist", classPlayer, 30.0);

  // Players em cantos opostos
  // Player 1: canto inferior esquerdo
  int p1Box = rmCreateBoxConstraint("p1_area",
    rmXTilesToFraction(5), rmZTilesToFraction(5),
    rmXTilesToFraction(20), rmZTilesToFraction(20));
  rmAddClassConstraint(classPlayer, p1Box);

  // Player 2: canto superior direito
  int p2Box = rmCreateBoxConstraint("p2_area",
    1.0 - rmXTilesToFraction(20), 1.0 - rmZTilesToFraction(20),
    1.0 - rmXTilesToFraction(5), 1.0 - rmZTilesToFraction(5));
  rmAddClassConstraint(classPlayer, p2Box);

  // Ouro: 2 minas por player, perto do TC
  int goldID = rmCreateObjectDef("gold");
  rmAddObjectDefItem(goldID, "Gold Large", 1, 0.0);
  rmSetObjectDefMinDistance(goldID, 8.0);
  rmAddObjectDefConstraint(goldID, playerDist);
  rmPlaceObjectDefAtLoc(goldID, classPlayer, 0.5, 0.5, 2);

  // Madeira: florestas médias
  int woodID = rmCreateObjectDef("wood");
  rmAddObjectDefItem(woodID, "Tree Oak", 1, 0.0);
  rmSetObjectDefMinDistance(woodID, 3.0);
  rmAddObjectDefConstraint(woodID, playerDist);
  rmPlaceObjectDefAtLoc(woodID, classPlayer, 0.5, 0.5, 40);

  // Relíquias: 3 no centro
  int relicID = rmCreateObjectDef("relic");
  rmAddObjectDefItem(relicID, "Relic", 1, 0.0);
  int centerBox = rmCreateBoxConstraint("center",
    0.4, 0.4, 0.6, 0.6);
  rmAddObjectDefConstraint(relicID, centerBox);
  rmPlaceObjectDefAtLoc(relicID, 0, 0.5, 0.5, 3);  // classID 0 = anywhere

  rmSetStatusText("", 1.0);
}
```

---

## Boas Práticas de Balance

1. **Recursos Simétricos:** Mesmo ouro/madeira/food por player
2. **Distância de TC:** Mínimo 25-30 tiles entre Town Centers
3. **Caça/Animais:** 2-3 grupos de caça por player (gazelle, deer, etc.)
4. **Relíquias:** Ímpar (3, 5, 7) no centro ou distribuídas
5. **Trade Routes:** Em mapas team, rotas de comércio viáveis
6. **Cliffs/Water:** Use para criar choke points naturais
7. **Teste Multiplayer:** Sempre teste com 2v2, 3v3, 4v4

---

## Variáveis Globais RMS (Contexto)

| Variável | Tipo | Descrição |
|----------|------|-----------|
| `cNumberNonGaiaPlayers` | int | Número de players humanos/IA (1-8) |
| `cMapSize` | int | 0=Normal, 1=Large, 2=Giant (se suportado) |
| `cMapType` | int | Tipo de mapa (land, water, hybrid) |
| `cDifficulty` | int | Dificuldade (para ajustes de recursos) |

---

## Armadilhas Conhecidas

1. **Constraints são AND** — todos devem ser satisfeitos; para OR, use múltiplos ObjectDefs
2. **rmPlaceObjectDefAtLoc** com classID=0 coloca em qualquer lugar (sem classe)
3. **Sea Level** — -8 = terra padrão; -2 a 0 = mapas navais; positivo = mapa inundado
4. **Min/Max Distance** — se min > max, objeto não coloca
4. **Weight em AddObjectDefItem** — peso relativo (soma não precisa ser 100)
5. **Player IDs** — 1 a 8 (Gaia=0, mas não use para players)
6. **Terrain Types** — case-sensitive: "GrassA" != "grassa"
7. **Performance** — muitos ObjectDefs/Constraints = geração lenta; limite ~50 defs
8. **Multiplayer Sync** — RMS deve ser determinístico; evite `rmRand()` sem seed fixa

---

## Parser/Validador

Ver `scripts/validar_rms.py` — valida `.xs`/`.xml`: classes definidas, constraints consistentes, object defs completos.

### Uso:
```bash
python validar_rms.py /sdcard/aom/rm/acropolis.xs --check-balance
python validar_rms.py meu_mapa.xs --output report.json
```

---

## Referências Externas

- **RMS Editor (in-game)** — Editor visual no EE/Retold
- **AoM Heaven RMS Guide** — Tutoriais comunitários
- **rms_functions.xs** — Biblioteca de funções auxiliares (community)
- **ES XML RMS Spec** — Formato interno (reverse-engineered)

---

## Dados Reais — Inspeção de `/sdcard/aom/rm/` e `/sdcard/aom/rm2/`

Os dados abaixo foram extraídos automaticamente dos arquivos `.xs` reais do jogo (21 mapas em `rm/` + 27 mapas em `rm2/`), usando `scripts/inspecionar_rms_reais.py`. Relatórios detalhados: `rm_inspecao_dados_reais.json/.md` e `rm2_inspecao_dados_reais.json/.md`.

### Funções RMS Mais Usadas (dados reais)

| Função | Uso em `rm/` | Uso em `rm2/` | O que faz |
|--------|-------------|---------------|-----------|
| `rmAddObjectDefConstraint` | 1238x | 1724x | Adiciona constraint a um object def |
| `rmAddObjectDefItem` | 751x | 1063x | Adiciona proto unit a um object def |
| `rmCreateObjectDef` | 527x | 700x | Cria definição de objeto |
| `rmSetObjectDefMinDistance` | 495x | 661x | Define distância mínima do objeto |
| `rmSetObjectDefMaxDistance` | 492x | 658x | Define distância máxima do objeto |
| `rmAddAreaConstraint` | 400x | 533x | Adiciona constraint de área |
| `rmCreateTypeDistanceConstraint` | 379x | 492x | Constraint por tipo de objeto |
| `rmRandFloat` | 316x | 461x | Número aleatório float |
| `rmRandInt` | 255x | 418x | Número aleatório int |
| `rmAreaTilesToFraction` | 308x | 393x | Converte tiles de área para fração |
| `rmPlaceObjectDefPerPlayer` | 250x | 330x | Coloca objetos por player |
| `rmPlaceObjectDefAtLoc` | 224x | 294x | Coloca objeto em localização específica |
| `rmCreateClassDistanceConstraint` | 217x | 296x | Constraint de distância entre classes |
| `rmSetAreaSize` | 217x | 276x | Define tamanho de área |
| `rmCreateArea` | 202x | — | Cria área nomeada |
| `rmClassID` | — | 256x | Obtém ID de classe existente |

### Classes Definidas nos Mapas Reais (30–32 classes)

| Classe | Presente em `rm/` | Presente em `rm2/` |
|--------|:---:|:---:|
| `player` | ✅ | ✅ |
| `forest` | ✅ | ✅ |
| `lake` | ✅ | ✅ |
| `corner` | ✅ | ✅ |
| `starting settlement` | ✅ | ✅ |
| `starting towers` | ✅ | ✅ |
| `starting forest` | ✅ | ✅ |
| `team` | ✅ | ✅ |
| `big continent` | ✅ | ✅ |
| `bonus huntable` | ✅ | ✅ |
| `bonus island` | ✅ | ✅ |
| `center` | ✅ | ✅ |
| `cliff` | ✅ | ✅ |
| `ice` | ✅ | ✅ |
| `island` | ✅ | ✅ |
| `ocean` | ✅ | ✅ |
| `pond` | ✅ | ✅ |
| `teamClass` | ✅ | ✅ |
| `classHill` | ✅ | ✅ |
| `classPatch` | ✅ | ✅ |
| `connection` | ✅ | ✅ |
| `elevation` | ✅ | ✅ |
| `islandClass` | ✅ | ✅ |
| `islandsX/Y/Z` | ✅ | ✅ |
| `patch` | ✅ | ✅ |
| `patchClass` | ✅ | ✅ |
| `pathableClass` | ✅ | ✅ |
| `player core` | ✅ | ✅ |
| `rock pile` | — | ✅ |
| `shallows` | — | ✅ |

### Tipos de Terreno Reais Usados

| Terreno | `rm/` | `rm2/` |
|---------|:---:|:---:|
| `GrassA` | ✅ | ✅ |
| `GrassDirt25` | ✅ | ✅ |
| `HadesCliff` | ✅ | ✅ |
| `SandA` | ✅ | ✅ |
| `SandB` | ✅ | ✅ |
| `SandC` | ✅ | ✅ |
| `SavannahA` | ✅ | ✅ |
| `SavannahB` | ✅ | ✅ |
| `SnowA` | ✅ | ✅ |
| `SnowB` | ✅ | ✅ |
| `SnowSand25` | ✅ | ✅ |
| `water` | ✅ | ✅ |
| `TundraRockA` | — | ✅ |

### Place Calls Totais

| Função | `rm/` | `rm2/` | Total |
|--------|-------|--------|-------|
| `rmPlaceObjectDefAtLoc` | 224 | 294 | 518 |
| `rmPlaceObjectDefPerPlayer` | 250 | 330 | 580 |
| `rmPlaceObjectDefInArea` | 69 | 101 | 170 |
| `rmPlaceObjectDefAlongLine` | 0 | 0 | 0 |

> Nota: `rmPlaceObjectDefAlongLine` não aparece em nenhum mapa real — não use para mapas baseados no jogo original.

### Object Defs Mais Comuns (exemplos reais)

Definições encontradas nos mapas reais incluem: árvores (Tree Oak, Tree Pine, etc.), minas de ouro (Gold Large), florestas, relíquias (Relic), rebanhos (herdable), arbustos de baga (berry bush), edifícios (Building).

---

## Constantes e Regras

- **1 Tile = 4 metros**
- Mapa padrão: 256x256 tiles = 1024x1024 metros
- `cNumberNonGaiaPlayers`: 1-8 (players humanos + IA)
- `cMapSize`: 0=Normal, 1=Large
- **Sea Level:** -8 = terra padrão; -2 a 0 = naval/hibrido; positivo = inundado
- **Constraints são AND** — todos devem ser satisfeitos; para OR, use múltiplos ObjectDefs
- **Min/Max Distance:** se min > max, objeto não coloca
- **Terrain Types:** case-sensitive (`"GrassA"` ≠ `"grassa"`)

### Funções NOT present in real maps (não use)

As seguintes funções aparecem na documentação comunitária mas **não foram encontradas** em nenhum dos 48 mapas reais inspecionados:

- `rmPlaceObjectDefAlongLine` (0 chamadas)
- `rmTerrainPatch` (0 chamadas)
- `rmPlaceStartingTownCenter` (0 chamadas)

Se precisar dessas funcionalidades, use alternativas dos mapas reais (ex: `rmPlaceObjectDefAtLoc` em vez de `AlongLine`).

---

## Parser/Validador

Ver `scripts/validar_rms.py` — valida `.xs`/`.xml`: classes definidas, constraints consistentes, object defs completos.

### Uso:
```bash
python validar_rms.py /sdcard/aom/rm/acropolis.xs --check-balance
python validar_rms.py meu_mapa.xs --output report.json
```

### Script de inspeção (dados reais):
```bash
python inspecionar_rms_reais.py /sdcard/aom/rm/ --output rm_inspecao.json --markdown rm_inspecao.md
python inspecionar_rms_reais.py /sdcard/aom/rm2/ --output rm2_inspecao.json --markdown rm2_inspecao.md
```

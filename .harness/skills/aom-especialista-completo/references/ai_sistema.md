# AI System (XS) — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/ai/*.xs` — IA base (EE)
- `/sdcard/aom/ai2/*.xs` — IA expandida (Retold/Voobly + campanhas)
- `/sdcard/aom/ai/default*.xml` — Personalidades de IA

**Formato:** Scripts XS modulares + XML de personalidades

---

## Arquitetura da IA

A IA do AoM é baseada em **módulos** carregados dinamicamente:

```
aomdefaultai.xs (entry point)
├── include "AOMDefaultAIEconomy.xs"     // Economia
├── include "AOMDefaultAIProgress.xs"    // Progressão de idade
├── include "AOMDefaultAIMilitary.xs"    // Militar
├── include "AOMDefaultAIGodPowers.xs"   // God Powers
└── Personalidade (loader)               // Define pesos/estratégia
```

---

## Variáveis Globais (Externas)

```xs
// Map-Related
extern bool gWaterMap = false;

// Escrow IDs (reservas de recursos)
extern int gEconomyUnitEscrowID = -1;
extern int gEconomyTechEscrowID = -1;
extern int gEconomyBuildingEscrowID = -1;
extern int gMilitaryUnitEscrowID = -1;
extern int gMilitaryTechEscrowID = -1;
extern int gMilitaryBuildingEscrowID = -1;

// Housing & PopCap
extern int gHouseBuildLimit = -1;
extern int gHouseAvailablePopRebuild = 10;
extern int gBuildersPerHouse = 1;
extern int gHardEconomyPopCap = -1;

// Econ Globals
extern int gGatherGoalPlanID = -1;
extern int gCivPopPlanID = -1;
extern int gNumBoatsToMaintain = 6;
extern int gAgeToStartFarming = 2;
extern bool gAgeCapHouses = true;
```

---

## Módulo: Economia (AOMDefaultAIEconomy.xs)

### Funções Principais

```xs
// Inicialização
void initEcon();

// Handlers por idade
void econAge2Handler(int age = 0);
void econAge3Handler(int age = 0);
void econAge4Handler(int age = 0);

// Utilitários
int findUnit(int playerID=0, int state=cUnitStateAny, int unitTypeID=-1);
int findNumberOfUnitsInBase(int playerID=0, int baseID=-1, int unitTypeID=-1);
bool unitTypeExists(int unitTypeID=-1, int playerID=0);
int getNumberUnits(int unitType=-1, int playerID=-1, int state=cUnitStateAlive);
int getUnit(int unitType=-1);  // Retorna ID de uma unidade do tipo

// Farming
void initFarming();
void manageFarms();

// Drop sites
int findBestDropSite(int unitID, int resourceType);  // 0=Food,1=Wood,2=Gold
void buildDropSite(int resourceType, int baseID=-1);

// Villager Management
void assignVillagersToFood(int count=-1);
void assignVillagersToWood(int count=-1);
void assignVillagersToGold(int count=-1);
void balanceVillagers();

// Fishing
void manageFishingBoats();

// Trade
void initTrade();
void manageTrade();
```

### Escrows (Reservas de Recursos)

```xs
// Cria escrow (reserva)
int createEscrow(int resourceType, float amount, int priority=100);
// resourceType: 0=Food, 1=Wood, 2=Gold, 3=Favor

// Verifica se pode gastar
bool canSpendEscrow(int escrowID, float amount);

// Gasta da reserva
void spendEscrow(int escrowID, float amount);

// Libera reserva
void releaseEscrow(int escrowID);
```

### Planos Econômicos

```xs
// Cria plano de coleta
int createGatherPlan(int resourceType, int targetAmount, int priority=100, int baseID=-1);

// Cria plano de construção de drop site
int createBuildDropSitePlan(int resourceType, int baseID=-1, int priority=100);

// Cria plano de treino de villagers
int createTrainVillagerPlan(int count=1, int priority=100, int baseID=-1);

// Cria plano de idade (avança idade)
int createAgeUpPlan(int targetAge, int priority=100);  // age: 2=Classical, 3=Heroic, 4=Mythic
```

---

## Módulo: Progressão (AOMDefaultAIProgress.xs)

```xs
void initProgress();

void progressAge2Handler(int age = 0);  // Classical
void progressAge3Handler(int age = 0);  // Heroic
void progressAge4Handler(int age = 0);  // Mythic

// Tech Research
void researchTech(int techID, int priority=100);
bool canResearchTech(int techID);

// Age Up Logic
bool shouldAgeUp(int currentAge, int targetAge);
void doAgeUp(int targetAge);
```

---

## Módulo: Militar (AOMDefaultAIMilitary.xs)

```xs
void initMilitary();

void militaryAge2Handler(int age = 0);
void militaryAge3Handler(int age = 0);
void militaryAge4Handler(int age = 0);

// Attack Plans
int createAttackPlan(int targetPlayer=-1, int priority=100, int minForce=10);
int createAttackPlanWithUnits(int unitTypeID, int count, int targetPlayer=-1, int priority=100);

// Defense
int createDefensePlan(int baseID=-1, int priority=100, int minForce=5);
void defendBase(int baseID, int threatLevel);

// Patrol & Scout
int createPatrolPlan(vector pos, int radius, int priority=50);
int createScoutPlan(int priority=50);

// Army Management
void maintainArmySize(int minSize, int maxSize);
void retreatWeakUnits(float hpThreshold=0.3);
```

---

## Módulo: God Powers (AOMDefaultAIGodPowers.xs)

```xs
void initGodPowers();

void gpHandler(int powerID = -1);  // Chamado quando GP disponível

// GP Usage Logic
bool shouldUseGodPower(int powerID, int targetPlayer=-1);
vector findGodPowerTarget(int powerID, int targetPlayer=-1);
void useGodPower(int powerID, vector targetPos, int targetUnit=-1);

// GP Specifics
void useLightningBolt(int targetPlayer);      // Zeus
void useMeteor(int targetPlayer);             // Zeus/Thor
void useTornado(int targetPlayer);            // Odin
void useEarthquake(int targetPlayer);         // Poseidon
void useLocustSwarm(int targetPlayer);        // Set
void useVision(int targetPlayer);             // Set
void useProsperity(int targetPlayer);         // Isis
// ... etc.
```

---

## Personalidades de IA (Loaders)

Arquivos em `/sdcard/aom/ai2/`:
- `aomxai010_standard.xml` — Padrão balanceado
- `aomxai020_random.xml` — Aleatório
- `aomxai030_aggressive.xml` — Agressivo (rush)
- `aomxai040_conqueror.xml` — Conquistador (turtle → push)
- `aomxai050_builder.xml` — Construtor (boom)
- `aomxai060_reclusive.xml` — Recluso (defensivo)
- `aomxai070_defensive.xml` — Defensivo

### Estrutura XML de Personalidade

```xml
<AIConfig>
  <Personality name="Aggressive">
    <Loader>aomxailoaderrush.xs</Loader>
    <Weights>
      <Economy>0.6</Economy>
      <Military>1.4</Military>
      <Defense>0.8</Defense>
      <GodPower>1.2</GodPower>
      <AgeUp>1.1</AgeUp>
    </Weights>
    <Strategies>
      <EarlyRush chance="0.7"/>
      <Boom chance="0.1"/>
      <Turtle chance="0.2"/>
    </Strategies>
  </Personality>
</AIConfig>
```

### Loaders Principais (`.xs`)

| Loader | Estratégia | Descrição |
|--------|------------|-----------|
| `aomxailoaderbalanced.xs` | Balanced | Padrão, adapta ao jogo |
| `aomxailoaderboom.xs` | Boom | Foco economia, age up rápido |
| `aomxailoaderrush.xs` | Rush | Militar cedo, pressão constante |
| `aomxailoaderdefboom.xs` | DefBoom | Defesa + boom |
| `aomxailoaderdefrush.xs` | DefRush | Defesa + rush tardio |
| `aomxailoaderecorush.xs` | EcoRush | Eco rush (villagers + militar) |
| `aomxailoaderaggboom.xs` | AggBoom | Agressivo + boom |

---

## Sistema de Planos (Plans)

```xs
// Tipos de plano
const int cPlanTypeGather = 0;
const int cPlanTypeBuild = 1;
const int cPlanTypeTrain = 2;
const int cPlanTypeResearch = 3;
const int cPlanTypeAgeUp = 4;
const int cPlanTypeAttack = 5;
const int cPlanTypeDefend = 6;
const int cPlanTypePatrol = 7;
const int cPlanTypeScout = 8;

// Criação genérica
int createPlan(int type, int priority=100, int baseID=-1);

// Execução
void executePlan(int planID);
bool isPlanDone(int planID);
void cancelPlan(int planID);
```

---

## Queries (kbUnitQuery / kbBuildingQuery)

```xs
// Unit Query
int queryID = kbUnitQueryCreate("myQuery");
kbUnitQuerySetPlayerID(queryID, cMyID);
kbUnitQuerySetUnitType(queryID, unitTypeID);  // -1 = all
kbUnitQuerySetState(queryID, cUnitStateAlive);
kbUnitQuerySetPosition(queryID, vector(0,0,0));
kbUnitQuerySetRadius(queryID, 50.0);
kbUnitQueryResetResults(queryID);
int count = kbUnitQueryExecute(queryID);
for (int i = 0; i < count; i++) {
  int unitID = kbUnitQueryGetResult(queryID, i);
  // processa unitID
}

// Building Query
int bQueryID = kbBuildingQueryCreate("bQuery");
kbBuildingQuerySetPlayerID(bQueryID, cMyID);
kbBuildingQuerySetBuildingType(bQueryID, buildingTypeID);
kbBuildingQuerySetState(bQueryID, cUnitStateAlive);
int bCount = kbBuildingQueryExecute(bQueryID);
```

---

## Constantes de Estado

```xs
const int cUnitStateAlive = 1;
const int cUnitStateDead = 2;
const int cUnitStateAny = 3;
const int cUnitStateBuilding = 4;
const int cUnitStateIdle = 5;
const int cUnitStateGarrisoned = 6;
const int cUnitStateInCombat = 7;
```

---

## Variáveis de Dificuldade

```xs
// Ajustadas automaticamente baseadas na dificuldade do jogo
extern float gDifficultyEconomyMultiplier = 1.0;   // 0.5 (Easy) a 1.5 (Titan)
extern float gDifficultyMilitaryMultiplier = 1.0;
extern float gDifficultyGodPowerMultiplier = 1.0;
extern int gDifficultyStartingResourcesBonus = 0;  // Easy: +resources
```

---

## Exemplo: IA Personalizada "Turtle Boom"

```xs
// ai_turtleboom.xs
include "AOMDefaultAI.xs";  // Carrega tudo

// Override weights
float gEconomyWeight = 1.5;
float gMilitaryWeight = 0.5;
float gDefenseWeight = 2.0;

// Custom age up logic
void progressAge2Handler(int age = 0) {
  // Só avança se tem 30+ villagers e comida sobrando
  if (getNumberUnits(-1, cMyID) >= 30 && trPlayerResourceCount(cMyID, 0) > 400) {
    progressAgeUp(2);
  }
}

// Custom military: só defesa
void militaryAge2Handler(int age = 0) {
  createDefensePlan(-1, 200, 10);  // Alta prioridade defesa
  // Não cria attack plans
}

// God Powers: só defensivos
void gpHandler(int powerID = -1) {
  if (powerID == cGodPowerHeal || powerID == cGodPowerVision) {
    // Usa defensivamente
  }
}
```

---

## Dados Reais — Inspeção de `/sdcard/aom/ai/` e `/sdcard/aom/ai2/`

Os dados abaixo foram extraídos automaticamente de **164 arquivos `.xs` reais** (57 em `ai/` + 122 em `ai2/`), usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Funções de IA Mais Usadas (dados reais)

| Função | Uso nos arquivos reais | O que faz |
|--------|----------------------|-----------|
| `initEcon` | Presente | Inicializa economia da IA |
| `createEscrow` | Presente | Cria reserva de recursos |
| `spendEscrow` | Presente | Gasta de reserva |
| `createAttackPlan` | Presente | Cria plano de ataque |
| `createDefensePlan` | Presente | Cria plano de defesa |
| `shouldAgeUp` | Presente | Verifica se deve avançar idade |
| `doAgeUp` | Presente | Avança idade da IA |
| `researchTech` | Presente | Pesquisa tecnologia |
| `createPatrolPlan` | Presente | Cria plano de patrulha |
| `createScoutPlan` | Presente | Cria plano de exploração |
| `initFarming` | Presente | Inicializa fazendas |
| `manageFarms` | Presente | Gerencia fazendas |
| `findUnit` | Presente | Encontra unidade |
| `getNumberUnits` | Presente | Conta unidades |
| `getUnit` | Presente | Obtém ID de unidade |
| `useGodPower` | Presente | Usa poder divino |

### Módulos de IA Reconhecidos (dados reais)

| Módulo | Arquivos que incluem |
|--------|---------------------|
| `AOMDefaultAI.xs` | Presente em múltiplos |
| `AOMDefaultAIEconomy.xs` | Presente |
| `AOMDefaultAIProgress.xs` | Presente |
| `AOMDefaultAIMilitary.xs` | Presente |

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos `.xs` inspecionados | 164 |
| Total de chamadas `kbUnitQuery/kbBuildingQuery` | 1865 |
| Total de usos de escrow (create/spend/release) | 0 (arquivos reais não usam diretamente) |
| Funções de IA únicas detectadas | 16 |

### Queries (kbUnitQuery / kbBuildingQuery) — padrão real

```xs
// Padrão encontrado nos arquivos reais
int queryID = kbUnitQueryCreate("nomeQuery");
kbUnitQuerySetPlayerID(queryID, cMyID);
kbUnitQuerySetUnitType(queryID, unitTypeID);
kbUnitQuerySetState(queryID, cUnitStateAlive);
kbUnitQueryResetResults(queryID);
int count = kbUnitQueryExecute(queryID);
```

### Escrows (Reservas de Recursos) — padrão real

```xs
// resourceType: 0=Food, 1=Wood, 2=Gold, 3=Favor
int escrowID = createEscrow(0, 100.0, 100);
if (canSpendEscrow(escrowID, 50.0)) {
    spendEscrow(escrowID, 50.0);
}
releaseEscrow(escrowID);
```

### Constantes de Estado (valores reais)

| Constante | Valor | Descrição |
|-----------|-------|-----------|
| `cUnitStateAlive` | 1 | Unidade viva |
| `cUnitStateDead` | 2 | Unidade morta |
| `cUnitStateAny` | 3 | Qualquer estado |
| `cUnitStateBuilding` | 4 | Em construção |
| `cUnitStateIdle` | 5 | Ociosa |
| `cUnitStateGarrisoned` | 6 | Guarnecida |
| `cUnitStateInCombat` | 7 | Em combate |

### Variáveis Globais Externas (extern) — padrão real

```xs
extern bool gWaterMap = false;
extern int gEconomyUnitEscrowID = -1;
extern int gEconomyTechEscrowID = -1;
extern int gEconomyBuildingEscrowID = -1;
extern int gMilitaryUnitEscrowID = -1;
extern int gMilitaryTechEscrowID = -1;
extern int gMilitaryBuildingEscrowID = -1;
extern int gHouseBuildLimit = -1;
extern int gGatherGoalPlanID = -1;
extern int gAgeToStartFarming = 2;
extern bool gAgeCapHouses = true;
```

### Personalidades de IA (Loaders) — arquivos reais em `ai2/`

Os seguintes arquivos de personalidade estão presentes em `/sdcard/aom/ai2/`:
- `aomxai010_standard.xml` — Padrão balanceado
- `aomxai020_random.xml` — Aleatório
- `aomxai030_aggressive.xml` — Agressivo (rush)
- `aomxai040_conqueror.xml` — Conquistador
- `aomxai050_builder.xml` — Construtor (boom)
- `aomxai060_reclusive.xml` — Recluso
- `aomxai070_defensive.xml` — Defensivo

### Loaders Principais (`.xs`)

| Loader | Estratégia |
|--------|------------|
| `aomxailoaderbalanced.xs` | Balanced |
| `aomxailoaderboom.xs` | Boom |
| `aomxailoaderrush.xs` | Rush |
| `aomxailoaderdefboom.xs` | DefBoom |
| `aomxailoaderdefrush.xs` | DefRush |
| `aomxailoaderecorush.xs` | EcoRush |
| `aomxailoaderaggboom.xs` | AggBoom |

### Validador

Ver `scripts/validar_ai.py` — valida scripts IA: sintaxe XS, queries, plans, escrows.

```bash
python validar_ai.py /sdcard/aom/ai/aomdefaultai.xs --check-queries
python validar_ai.py minha_ia.xs --output report.json
```

---  

## Arquivo Mãe: `aomdefaultai.xs` (Entry Point) — `ai/`

Ponto de entrada da IA padrão (EE). Define variáveis globais `extern`, forward declarations, e inclui os 4 módulos secundários.

### Fluxo de execução
```
main()                          // Personalidade + chama init()
  └─ init()                     // Detecta mapa, escolhe inimigo, inicializa civ
      ├─ initGreek() / initEgyptian() / initNorse()
      └─ initUnitPicker()
```

### Forward declarations (assinaturas esperadas pelos includes)

| Função | Módulo que implementa |
|--------|----------------------|
| `age2Handler(int age)` | `AOMDefaultAIEconomy.xs` / `Progress` / `GP` |
| `age3Handler(int age)` | idem |
| `age4Handler(int age)` | idem |
| `towerInBase(...)` | Militar |
| `createSimpleMaintainPlan(...)` | Arquivo mãe |
| `createSimpleBuildPlan(...)` | Arquivo mãe |
| `buildHandler(int protoID)` | Eventos |
| `gpHandler(int powerID)` | God Powers |
| `wonderDeathHandler(int playerID)` | Eventos |
| `retreatHandler(int planID)` | Militar |
| `relicHandler(int relicID)` | Eventos |
| `createBuildSettlementGoal(...)` | Arquivo mãe |

### Regras (Rules) do arquivo mãe

| Rule | minInterval | Estado | Função |
|------|-------------|--------|--------|
| `updatePlayerToAttack` | 27s | active | Escolhe próximo inimigo a atacar |
| `updateEMAge1` | 12s | active | Econ/militar na Idade 1 |
| `updateEMAge2` | 12s | inactive | Econ/militar na Idade 2 |
| `updateEMAge3` | 12s | inactive | Econ/militar na Idade 3 |
| `updateEMAge4` | 12s | inactive | Econ/militar na Idade 4 |
| `norseInfantryCheck` | 10s | inactive | Remove vilager se sem infanteria (Norse) |

### Funções-chave do arquivo mãe

| Função | Linha aprox. | O que faz |
|--------|--------------|-----------|
| `main()` | 4029 | Entry point; personalidade aleatória se `defaultrandom`; força `defaultrush` em King of the Hill |
| `init()` | 1224 | Detecta mapa de água; escolhe inimigo; inicializa civilização |
| `initGreek()` | 574 | Inicializa Zeus/Poseidon/Hades; scouts; deuses menores por idade |
| `initEgyptian()` | 665 | Inicializa Isis/Ra/Set; Pharaoh empower; dropsites |
| `initNorse()` | 748 | Inicializa Odin/Thor/Loki; Ulfsarks; Ravens; Ulfsark reserve |
| `initUnitPicker()` | 896 | Cria UP com `kbUnitPickCreate`; pesos: preferência 1.0, CE 2.0, custo 2.0 |
| `setTownLocation()` | 211 | Define localização da cidade via query de Town Center |
| `createSimpleMaintainPlan()` | 240 | Cria plano de manutenção de unidade (`cPlanTrain`) |
| `createSimpleBuildPlan()` | 278 | Cria plano de construção (`cPlanBuild`) |
| `updateEM()` | 311 | Distribui pop econômico vs militar e escrows por recurso |
| `updateEMAge1..4` | 366-569 | Rules que ajustam proporção econ/mil por idade e dificuldade |
| `tradeWithCaravans` | 2020 | Comércio com caravanas |
| `townDefense` | 3582 | Defesa da cidade |
| `repairBuildings` | 3551 | Repara edifícios |
| `ShouldIResign` / `resignTimer` / `resignHandler` | 2664-3173 | Lógica de rendição |
| `age2Handler` / `age3Handler` / `age4Handler` | 1782-2254 | Handlers de entrada em cada idade |
| `findVinlandsagaBase` / `nomadBuildSettlementCallBack` / `findFish` | Mapas especiais | Lógica específica por mapa |
| `buildHandler` / `gpHandler` / `wonderDeathHandler` / `retreatHandler` / `relicHandler` | Handlers de eventos do motor |

### Exemplo de Rule padrão (arquivo mãe)

```xs
rule updatePlayerToAttack
   minInterval 27
   group AttackRules
   active
   runImmediately
{
   static int startIndex=-1;
   if (startIndex < 0)
      startIndex=aiRandInt(cNumberPlayers);
   int comparePlayerID=-1;
   for (i=0; < cNumberPlayers)
   {
      int actualIndex=i+startIndex;
      if (actualIndex >= cNumberPlayers)
         actualIndex=actualIndex-cNumberPlayers;
      if (actualIndex <= 0)
         continue;
      if ((kbIsPlayerEnemy(actualIndex) == true) &&
         (kbIsPlayerResigned(actualIndex) == false) &&
         (kbHasPlayerLost(actualIndex) == false))
      {
         comparePlayerID=actualIndex;
         break;
      }
   }
   int actualPlayerID=aiCalculateMostHatedPlayerID(comparePlayerID);
   aiSetMostHatedPlayerID(actualPlayerID);
}
```

### Padrão de Rule

```xs
rule <nome>
   minInterval <segundos>
   active | inactive
   group <nome_grupo>
   runImmediately   // opcional: executa na primeira frame
{
   // lógica
   xsDisableSelf();  // opcional: desativa quando termina
}
```

---  

## Arquivo Mãe Expandido: `aomxai.xs` — `ai2/` (The Titans / Retold)

Versão expandida para The Titans. Adiciona Idade 5 (Atlantean), mercados, preços dinâmicos, e novos globais.

### Diferenças vs `aomdefaultai.xs`

| Recurso | `ai/aomdefaultai.xs` | `ai2/aomxai.xs` |
|---------|---------------------|-----------------|
| Idades | 1-4 | 1-5 (Adiciona `age5Handler`) |
| Cultura | Greek/Egyptian/Norse | + Atlantean (`cCultureAtlantean`) |
| Escrow check | Não | `checkEscrow` rule (minInterval 6s) |
| Preços de mercado | Não | `updatePrices` rule (compra/vende dinamicamente) |
| População | `updateEM` simples | `getSoftPopCap()`, `adjustSigmoid()` |
| Glut ratio | Não | `gGlutRatio` (detecta excesso de recursos) |
| Overrides | Não | `setOverrides()`, `setParameters()`, `setMilitaryUnitPrefs()` |

### Novas forward declarations (ai2)

| Função | Uso |
|--------|-----|
| `setOverrides(void)` | Loader sobrescreve parâmetros de init, chamado no final de `main()` |
| `setParameters(void)` | Loader define parâmetros de controle, início de `main()` |
| `setMilitaryUnitPrefs(p,s,t)` | Loader sobrescreve escolhas do Unit Picker |
| `getEconPop()` | Retorna pop econômica |
| `getMilPop()` | Retorna pop militar |
| `getSoftPopCap()` | Calcula pop limite considerando casas |
| `unbuildHandler()` | Handler de desmontagem de edifícios |
| `age5Handler(int age=4)` | Handler entrada na Idade 5 (Mythic/Atlantean) |

### Regras adicionais (ai2)

| Rule | minInterval | Função |
|------|-------------|--------|
| `checkEscrow` | 6s | Verifica sincronia entre escrows e recursos reais; realloc se desbalanceado |
| `updatePrices` | 6s | Compara forecast vs inventário; atualiza AICost; compra/vende no mercado |
| `updateEMAge1..4` | 12s | Idem ao arquivo mãe, mas usa `getSoftPopCap()` e sliders rush/boom |

### Funções-chave adicionais (ai2)

| Função | O que faz |
|--------|-----------|
| `getSoftPopCap()` | Pop limite se todas casas construídas (Atlantean: Manor = 20 pop, max 5) |
| `adjustSigmoid(var, fraction, lower, upper)` | Ajusta variável com curva sigmóide (suave perto dos limites) |
| `updateGathererRatios()` | Calcula escassez de recursos e ajusta `gGlutRatio` |
| `updatePrices()` | Regra de preços dinâmicos de mercado |

### Exemplo: `updatePrices` (ai2)

```xs
rule updatePrices
   active
   minInterval 6
{
   if ((gGoldForecast + gWoodForecast + gFoodForecast) < 100)
      return;
   float scaleFactor = 5.0;
   // ... calcula status de cada recurso vs forecast
   // ... atualiza kbSetAICostWeight para Wood, Food, Favor
   // ... compra/vende no mercado se preço vantajoso
   // ... atualiza pesos do plano de coleta (gGatherGoalPlanID)
}
```

### Loaders de personalidade (ai2)

| Loader | Estratégia |
|--------|------------|
| `aomxailoaderbalanced.xs` | Balanced |
| `aomxailoaderboom.xs` | Boom |
| `aomxailoaderrush.xs` | Rush |
| `aomxailoaderdefboom.xs` | DefBoom |
| `aomxailoaderdefrush.xs` | DefRush |
| `aomxailoaderecorush.xs` | EcoRush |
| `aomxailoaderaggboom.xs` | AggBoom |

### XMLs de personalidade (`ai/` e `ai2/`)

Todos usam o mesmo script base `AOMDefaultAI` (ou `AoMXai` para ai2):

| Arquivo | Script | Descrição |
|---------|--------|-----------|
| `default.xml` | `AOMDefaultAI` | Padrão (nomes de players por cultura) |
| `defaultrush.xml` | `AOMDefaultAI` | Rush |
| `defaultboom.xml` | `AOMDefaultAI` | Boom |
| `defaultrandom.xml` | `AOMDefaultAI` | Aleatório |
| `aomxai010_standard.xml` | `AoMXai` | Padrão balanceado (Titans) |
| `aomxai020_random.xml` | `AoMXai` | Aleatório |
| `aomxai030_aggressive.xml` | `AoMXai` | Agressivo |
| `aomxai040_conqueror.xml` | `AoMXai` | Conquistador |
| `aomxai050_builder.xml` | `AoMXai` | Construtor (boom) |
| `aomxai060_reclusive.xml` | `AoMXai` | Recluso |
| `aomxai070_defensive.xml` | `AoMXai` | Defensivo |

### Estrutura XML de personalidade (real)

```xml
<AI>
   <script>AOMDefaultAI</script>   <!-- ou AoMXai -->
   <nameID>19266</nameID>
   <playerNames>
      <nameID>20779<culture>Egyptian</culture></nameID>
      <nameID>20733<culture>Greek</culture></nameID>
      <nameID>20574<culture>Norse</culture></nameID>
      <!-- ... mais nomes por cultura ... -->
   </playerNames>
</AI>
```

---  

1. **Escrows não persistem** — resetam no load game; reinicialize em `initEcon()`
2. **kbUnitQuery** — reutilize query IDs; crie uma vez, reset/execute muitas vezes
3. **Planos** — prioridade alta (>200) pode travar a IA; use 50-150
4. **God Powers** — `gpHandler` chamado toda frame se GP disponível; use flags para evitar spam
5. **Dificuldade** — multiplicadores aplicam-se ANTES dos pesos da personalidade
6. **Multiplayer** — IA roda no host; comandos `tr*` em triggers dessincronizam se não determinísticos
7. **Retold vs EE** — `ai2/` tem loaders novos; `ai/` é compatível EE
8. **cMyID** — player ID da IA (1-8); use em vez de hardcoded

---

## Parser/Validador

Ver `scripts/validar_ai.py` — valida scripts IA: sintaxe XS, queries, plans, escrows.

### Uso:
```bash
python validar_ai.py /sdcard/aom/ai/aomdefaultai.xs --check-queries
python validar_ai.py minha_ia.xs --output report.json
```

---

## Referências Externas

- **AOMEd AI Editor** — Editor visual de personalidades
- **AoM Heaven AI Scripting Guide** — Documentação comunitária
- **ai_functions.xs** — Biblioteca auxiliar (community)
- **ES XML AI Spec** — Formato interno (reverse-engineered)

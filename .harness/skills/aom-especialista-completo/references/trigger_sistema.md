# Trigger System (XS/XML) — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/trigger/typetest.xml` — Conditions/Effects base (EE)
- `/sdcard/aom/trigger2/typetest.XMB` / `typetest.xml` — Expandido (Retold/Voobly)
- `/sdcard/aom/trigger/*.xs` / `trigger2/*.xs` — Funções XS personalizadas

**Formato:** XML para definição + XS (C-like) para lógica

---

## Estrutura do typetest.xml

```xml
<trigger version="2">
  <Conditions>
    <Condition name="$$22289$$Always">
      <Expression>true</Expression>
    </Condition>
    <Condition name="$$22290$$Timer">
      <Param name="Param1" dispName="$$22291$$Seconds" VarType="long">0</Param>
      <Expression>(trTime()-cActivationTime) >= %Param1%</Expression>
    </Condition>
    ...
  </Conditions>
  <Effects>
    <Effect name="$$22350$$Create Unit">
      <Param name="ProtoUnit" dispName="$$22351$$Proto Unit" VarType="protounit">Villager</Param>
      <Param name="Player" dispName="$$22352$$Player" VarType="player">1</Param>
      <Command>trUnitCreate("%ProtoUnit%", %Player%);</Command>
    </Effect>
    ...
  </Effects>
</trigger>
```

---

## Conditions (Principais — 100+)

### Timer & Time
| ID | Name | Params | Descrição |
|----|------|--------|-----------|
| 22289 | Always | — | Sempre verdadeiro |
| 22290 | Timer | Seconds (long) | Tempo decorrido desde ativação |
| 22292 | Timer ms | Milliseconds (long) | Tempo em milissegundos |
| 22294 | Date Time | — | Data/hora real |

### Units & Objects
| ID | Name | Params | Descrição |
|----|------|--------|-----------|
| 22294 | Distance to Unit | Source Unit, Target Unit, Operator, Distance | Distância entre unidades |
| 22299 | Units in Area | Center Unit, Player, Unit Type, Radius, Operator, Count | Unidades em área circular |
| 22305 | Units in Area (Rect) | Center Unit, Player, Unit Type, Width, Height, Operator, Count | Área retangular |
| 22310 | Unit Selected | Unit, Player | Unidade selecionada |
| 22315 | Unit State | Unit, State (Alive/Dead/Garrisoned) | Estado da unidade |
| 22320 | Unit Type Count | Player, Unit Type, Operator, Count | Contagem de tipo de unidade |

### Players & Resources
| ID | Name | Params | Descrição |
|----|------|--------|-----------|
| 22330 | Player Resource Count | Player, Resource (Food/Wood/Gold/Favor), Operator, Amount | Recursos do jogador |
| 22335 | Player Population | Player, Operator, Count | População atual |
| 22340 | Player Unit Count | Player, Operator, Count | Total de unidades |
| 22345 | Player Building Count | Player, Operator, Count | Total de edifícios |
| 22350 | Diplomacy | Player1, Player2, Relation (Ally/Enemy/Neutral) | Relação diplomática |

### Triggers & Variables
| ID | Name | Params | Descrição |
|----|------|--------|-----------|
| 22360 | Trigger Active | Trigger Name | Trigger está ativo |
| 22365 | Quest Var | Var Name, Operator, Value | Variável de quest (trQuestVarGet) |
| 22370 | Quest Var (Array) | Array Name, Index, Operator, Value | Array de quest vars |
| 22375 | Counter | Counter ID, Operator, Value | Contador interno |

### Map & Terrain
| ID | Name | Params | Descrição |
|----|------|--------|-----------|
| 22380 | Terrain Type | Location, Terrain Type | Tipo de terreno |
| 22385 | Height Map | Location, Operator, Height | Altura do terreno |
| 22390 | Water Depth | Location, Operator, Depth | Profundidade da água |

### Cinematic & UI
| ID | Name | Params | Descrição |
|----|------|--------|-----------|
| 22400 | Cinematic Playing | — | Cinemática rodando |
| 22405 | In Objective Window | — | Janela de objetivo aberta |
| 22410 | Chat Contains | Player, Text | Chat contém texto |

---

## Effects (Principais — 200+)

### Unit Creation & Manipulation
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22350 | Create Unit | Proto Unit, Player, Location, Heading | `trUnitCreate()` |
| 22355 | Create Unit at Unit | Proto Unit, Player, Target Unit, Heading | `trUnitCreateAtUnit()` |
| 22360 | Change Unit Owner | Unit, New Player | `trUnitChangeOwner()` |
| 22365 | Damage Unit | Unit, Damage, Attack Type | `trDamageUnit()` |
| 22370 | Kill Unit | Unit | `trUnitKill()` |
| 22375 | Heal Unit | Unit, Amount | `trUnitHeal()` |
| 22380 | Move Unit | Unit, Location, Move Type | `trUnitMove()` |
| 22385 | Teleport Unit | Unit, Location | `trUnitTeleport()` |
| 22390 | Garrison Unit | Unit, Target Building | `trUnitGarrison()` |
| 22395 | Eject Unit | Building, Unit | `trUnitEject()` |

### Unit Properties
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22400 | Set Unit HP | Unit, HP | `trSetUnitHP()` |
| 22405 | Set Unit Max HP | Unit, Max HP | `trSetUnitMaxHP()` |
| 22410 | Set Unit Attack | Unit, Attack Type, Value | `trSetUnitAttack()` |
| 22415 | Set Unit Armor | Unit, Armor Type, Value | `trSetUnitArmor()` |
| 22420 | Set Unit Speed | Unit, Speed | `trSetUnitSpeed()` |
| 22425 | Set Unit LOS | Unit, LOS | `trSetUnitLOS()` |
| 22430 | Set Unit Name | Unit, Name | `trSetUnitName()` |
| 22435 | Change Unit Type | Unit, New Proto Unit | `trUnitChangeType()` |

### Player & Resources
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22450 | Grant Resources | Player, Food, Wood, Gold, Favor | `trPlayerGrantResources()` |
| 22455 | Take Resources | Player, Food, Wood, Gold, Favor | `trPlayerTakeResources()` |
| 22460 | Set Player Resources | Player, Food, Wood, Gold, Favor | `trPlayerSetResources()` |
| 22465 | Set Population Cap | Player, Cap | `trSetPopulationCap()` |
| 22470 | Set Diplomacy | Player1, Player2, Relation | `trSetDiplomacy()` |
| 22475 | Disable/Enable Trigger | Trigger Name, Enable/Disable | `trEnableTrigger()` / `trDisableTrigger()` |

### Quest Variables & Counters
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22480 | Quest Var Set | Var Name, Value | `trQuestVarSet()` |
| 22485 | Quest Var Add | Var Name, Value | `trQuestVarAdd()` |
| 22490 | Quest Var Multiply | Var Name, Value | `trQuestVarMul()` |
| 22495 | Quest Var Array Set | Array Name, Index, Value | `trQuestVarSet()` (array) |
| 22500 | Counter Set | Counter ID, Value | `trCounterSet()` |
| 22505 | Counter Add | Counter ID, Value | `trCounterAdd()` |
| 22510 | Counter Display | Text ID | `trSetCounterDisplay()` |
| 22515 | Counter Clear | — | `trClearCounterDisplay()` |

### Cinematics & Camera
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22520 | Play Movie | FileName (.avi) | `trPlayMovie()` |
| 22525 | Letterbox | Enable (bool) | `trLetterBox()` |
| 22530 | Camera Cut | Location, Pitch, Yaw, Zoom | `trCameraCut()` |
| 22535 | Camera Track | Unit, Pitch, Yaw, Zoom | `trCameraTrack()` |
| 22540 | Fade In/Out | Color, Duration, In/Out | `trFadeIn()` / `trFadeOut()` |
| 22545 | Sound Play | Sound File, Volume | `trSoundPlay()` |
| 22550 | UI Flash | Object, Duration | `trUIFlash()` |

### Victory & Game Control
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22555 | Victory | Player | `trPlayerVictory()` |
| 22560 | Defeat | Player | `trPlayerDefeat()` |
| 22565 | End Game | — | `trEndGame()` |
| 22570 | Reveal Map | Player, All/Explored | `trRevealEntireMap()` |
| 22575 | Branch Scenario | Scenario File | `trBranchScenario()` |
| 22580 | Pause Game | Enable (bool) | `trSetPauseGame()` |
| 22585 | Set Game Speed | Speed (Slow/Normal/Fast) | `trSetGameSpeed()` |

### God Powers & Tech
| ID | Name | Params | Comando XS |
|----|------|--------|------------|
| 22590 | Invoke God Power | Player, God Power, Location/Unit | `trInvokeGodPower()` |
| 22595 | Research Tech | Player, Tech | `trResearchTech()` |
| 22600 | Enable/Disable Tech | Player, Tech, Enable | `trEnableTech()` / `trDisableTech()` |

---

## XS Functions API (tr*, kb*, rm*, ai*, xs*)

### tr* — Trigger Runtime
```c
// Time
float trTime();           // Segundos de jogo
long trTimeMS();          // Milissegundos

// Unit Selection
void trUnitSelectClear();
void trUnitSelect(string unitID, bool additive=false);
void trUnitSelectByID(int unitID);
int trUnitGetID();        // ID da unidade selecionada

// Unit Properties
float trUnitGetHP(int unitID=-1);
float trUnitGetMaxHP(int unitID=-1);
void trSetUnitHP(float hp, int unitID=-1);
void trSetUnitMaxHP(float hp, int unitID=-1);
float trUnitGetAttack(int unitID=-1, int attackType=0);
void trSetUnitAttack(float val, int attackType=0, int unitID=-1);
float trUnitGetArmor(int unitID=-1, int armorType=0);
void trSetUnitArmor(float val, int armorType=0, int unitID=-1);
float trUnitGetSpeed(int unitID=-1);
void trSetUnitSpeed(float speed, int unitID=-1);
float trUnitGetLOS(int unitID=-1);
void trSetUnitLOS(float los, int unitID=-1);
string trUnitGetName(int unitID=-1);
void trSetUnitName(string name, int unitID=-1);

// Unit Actions
void trUnitCreate(string protoUnit, int player, vector pos=vector(0,0,0), float heading=0);
void trUnitCreateAtUnit(string protoUnit, int player, int targetUnitID, float heading=0);
void trUnitChangeOwner(int player, int unitID=-1);
void trDamageUnit(float damage, int attackType=0, int unitID=-1);
void trUnitKill(int unitID=-1);
void trUnitHeal(float amount, int unitID=-1);
void trUnitMove(vector pos, int moveType=0, int unitID=-1);
void trUnitTeleport(vector pos, int unitID=-1);
void trUnitGarrison(int buildingID, int unitID=-1);
void trUnitEject(int buildingID, int unitID=-1);
void trUnitChangeType(string newProtoUnit, int unitID=-1);

// Vector Math
vector vector(float x, float y, float z);
float xsVectorGetX(vector v);
float xsVectorGetY(vector v);
float xsVectorGetZ(vector v);
vector xsVectorAdd(vector a, vector b);
vector xsVectorSub(vector a, vector b);
vector xsVectorMul(vector v, float s);
float xsVectorLength(vector v);
float xsVectorDistance(vector a, vector b);

// Quest Variables
float trQuestVarGet(string varName);
void trQuestVarSet(string varName, float value);
void trQuestVarAdd(string varName, float value);
void trQuestVarMul(string varName, float value);
// Arrays: use varName[index] syntax in string

// Counters
float trCounterGet(int counterID);
void trCounterSet(int counterID, float value);
void trCounterAdd(int counterID, float value);
void trSetCounterDisplay(string textID);
void trClearCounterDisplay();

// Triggers
void trEnableTrigger(string triggerName);
void trDisableTrigger(string triggerName);
bool trTriggerActive(string triggerName);

// Players
int trPlayerResourceCount(int player, int resourceType);  // 0=Food,1=Wood,2=Gold,3=Favor
void trPlayerGrantResources(int player, float food, float wood, float gold, float favor);
void trPlayerTakeResources(int player, float food, float wood, float gold, float favor);
void trPlayerSetResources(int player, float food, float wood, float gold, float favor);
int trGetPlayerPopulation(int player);
int trGetPlayerUnitCount(int player);
int trGetPlayerBuildingCount(int player);
void trSetDiplomacy(int player1, int player2, int relation);  // 0=Neutral,1=Ally,2=Enemy

// Cinematics
void trPlayMovie(string fileName);
void trLetterBox(bool enable);
void trCameraCut(vector pos, float pitch, float yaw, float zoom);
void trCameraTrack(int unitID, float pitch, float yaw, float zoom);
void trFadeIn(float r, float g, float b, float duration);
void trFadeOut(float r, float g, float b, float duration);
void trSoundPlay(string soundFile, float volume=1.0);
void trUIFlash(int objectID, float duration);

// Game Control
void trPlayerVictory(int player);
void trPlayerDefeat(int player);
void trEndGame();
void trRevealEntireMap(int player=0, bool explored=false);
void trBranchScenario(string scenarioFile);
void trSetPauseGame(bool pause);
void trSetGameSpeed(int speed);  // 0=Slow,1=Normal,2=Fast

// Chat
void trChatSend(int player, string message);
void trChatSendSpoofed(int fakePlayer, string message);
```

### kb* — Knowledge Base (Queries)
```c
// Unit Query
int kbUnitQueryCreate(string name);
void kbUnitQuerySetPlayerID(int queryID, int playerID);
void kbUnitQuerySetUnitType(int queryID, int unitTypeID);
void kbUnitQuerySetState(int queryID, int state);  // cUnitStateAlive=1, cUnitStateDead=2, cUnitStateAny=3
void kbUnitQuerySetPosition(int queryID, vector pos);
void kbUnitQuerySetRadius(int queryID, float radius);
void kbUnitQueryResetResults(int queryID);
int kbUnitQueryExecute(int queryID);  // Returns count
int kbUnitQueryGetResult(int queryID, int index);  // Returns unitID

// Building Query
int kbBuildingQueryCreate(string name);
void kbBuildingQuerySetPlayerID(int queryID, int playerID);
void kbBuildingQuerySetBuildingType(int queryID, int buildingTypeID);
void kbBuildingQuerySetState(int queryID, int state);
int kbBuildingQueryExecute(int queryID);
int kbBuildingQueryGetResult(int queryID, int index);

// Tech Query
int kbTechQueryCreate(string name);
void kbTechQuerySetPlayerID(int queryID, int playerID);
void kbTechQuerySetTechType(int queryID, int techTypeID);
int kbTechQueryExecute(int queryID);

// Lookup
int kbGetProtoUnitID(string protoUnitName);
string kbGetProtoUnitName(int protoUnitID);
int kbGetBlockID(string blockName);  // RMS blocks
```

### rm* — Random Map (disponível em triggers RMS)
```c
// Terrain
void rmSetMapSize(float width, float height);
void rmTerrainInitialize(string baseTerrain);
void rmSetSeaLevel(float level);
int rmDefineClass(string className);
int rmCreateBoxConstraint(string name, float x1, float z1, float x2, float z2);
int rmCreateClassDistanceConstraint(string name, int classID, float distance);
int rmCreateTerrainDistanceConstraint(string name, string terrainType, bool inside, float distance);
int rmCreateObjectDef(string name);
void rmAddObjectDefItem(int objDefID, string protoUnit, int weight, float minDist);
void rmSetObjectDefMinDistance(int objDefID, float dist);
void rmAddObjectDefConstraint(int objDefID, int constraintID);
void rmPlaceObjectDefAtLoc(int objDefID, int classID, float x, float z, int count);
```

### ai* — AI Functions
```c
int aiPlanCreate(string name, int type);  // type: 0=Econ,1=Military,2=Build
void aiPlanAddUnit(int planID, int unitTypeID, int count);
void aiPlanSetActive(int planID, bool active);
int aiGetPlayerGold(int player);
int aiGetPlayerFood(int player);
// ... muitas funções internas
```

### xs* — Core XS
```c
// Math
float xsSqrt(float x);
float xsPow(float x, float y);
float xsSin(float x);
float xsCos(float x);
float xsAtan2(float y, float x);
float xsMin(float a, float b);
float xsMax(float a, float b);
float xsAbs(float x);
int xsRound(float x);
int xsFloor(float x);
int xsCeil(float x);

// Strings
string xsStringConcat(string a, string b);
int xsStringLength(string s);
string xsStringSubstring(string s, int start, int length);
int xsStringFind(string haystack, string needle);

// Arrays
int xsArrayCreate(string name, int size);
void xsArraySetInt(int arrayID, int index, int value);
int xsArrayGetInt(int arrayID, int index);
void xsArraySetFloat(int arrayID, int index, float value);
float xsArrayGetFloat(int arrayID, int index);
void xsArraySetString(int arrayID, int index, string value);
string xsArrayGetString(int arrayID, int index);

// Control Flow
// if/else, for, while, switch disponíveis em scripts .xs
```

---

## Variáveis Reservadas (Contexto de Trigger)

| Variável | Tipo | Descrição |
|----------|------|-----------|
| `cActivationTime` | float | Tempo de ativação do trigger (trTime) |
| `cTriggerName` | string | Nome do trigger atual |
| `cPlayerID` | int | Player que ativou (para triggers de jogador) |
| `cUnitID` | int | Unidade que ativou (para triggers de unidade) |

---

## Boas Práticas

1. **Use `trUnitSelectClear()`** antes de `trUnitSelect()` para evitar seleção acumulada
2. **Quest Vars persistem** entre triggers e sessões (salvas no cenário)
3. **Arrays em Quest Vars:** `trQuestVarSet("myArray[0]", 10)` — índice na string
4. **kbUnitQuery** — sempre `ResetResults()` antes de `Execute()`
5. **ModifyProtounit em trigger** afeta TODAS as unidades daquele tipo do player
6. **Multiplayer:** triggers com `trChatSendSpoofed` dessincronizam se não determinísticos
7. **Performance:** evite queries em loop a cada frame; use timers

---

## Exemplo Completo: Trigger de Vitória Personalizada

```xml
<Trigger name="CustomVictory" enabled="1">
  <Conditions>
    <Condition name="$$22299$$Units in Area">
      <Param name="DstObject">Relic</Param>
      <Param name="Player">1</Param>
      <Param name="UnitType">Relic</Param>
      <Param name="Dist">10</Param>
      <Param name="Op">>=</Param>
      <Param name="Count">3</Param>
    </Condition>
    <Condition name="$$22370$$Quest Var">
      <Param name="VarName">relicsCollected</Param>
      <Param name="Op">>=</Param>
      <Param name="Value">3</Param>
    </Condition>
  </Conditions>
  <Effects>
    <Effect name="$$22555$$Victory">
      <Param name="Player">1</Param>
    </Effect>
    <Effect name="$$22535$$Play Movie">
      <Param name="FileName">victory.avi</Param>
    </Effect>
  </Effects>
</Trigger>
```

---

## Parser/Validador

Ver `scripts/validar_trigger.py` — valida XML/XS: IDs únicos, params válidos, refs XS, enums.

### Uso:
```bash
python validar_trigger.py /sdcard/aom/trigger/typetest.xml --check-refs
python validar_trigger.py meu_cenario.xml --output report.json
```

---

## Armadilhas Conhecidas

1. **IDs de Condition/Effect** — hardcoded no jogo; não mude os números (22289, 22290, etc.)
2. **VarType no XML** — deve corresponder ao tipo esperado pelo comando XS (protounit, player, long, float, string, bool)
3. **Expressions** — avaliadas como XS; use sintaxe C (`>=`, `&&`, `||`, `!`)
4. **Commands** — múltiplos comandos por Effect; separados por `;`
5. **Loop em Conditions** — `loop=""` e `loopParm="ParamName"` para iterar arrays
6. **String IDs ($$XXXX$$)** — referenciam `languagedll`; use IDs existentes ou adicione ao DLL
7. **RMS triggers** — funções `rm*` só disponíveis em scripts de mapa aleatório
8. **AI triggers** — funções `ai*` só em scripts de IA

---

## Dados Reais — Inspeção de `/sdcard/aom/trigger/` e `/sdcard/aom/trigger2/`

Os dados abaixo foram extraídos automaticamente dos arquivos `.xs` reais de trigger, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos `.xs` em `trigger/` | 3 |
| Total de arquivos `.xs` em `trigger2/` | 4 |
| Total de arquivos `.xs` inspecionados | 4 (apenas os que carregam corretamente) |

### Funções XS Mais Usadas nos Triggers Reais

| Função | Uso | Descrição |
|--------|-----|-----------|
| `trUnitSelect` | Presente | Seleciona unidade(s) para operação |
| `trUnitCreate` | Presente | Cria unidade no mapa |
| `trUnitChangeType` | Presente | Altera tipo de unidade |
| `trDamageUnit` | Presente | Aplica dano a unidade |
| `trUnitKill` | Presente | Remove unidade |
| `trQuestVarGet` | Presente | Lê variável de quest |
| `trQuestVarSet` | Presente | Escreve variável de quest |
| `trQuestVarAdd` | Presente | Adiciona valor a variável de quest |

### Quest Vars encontradas nos triggers reais

| Variável | Uso |
|----------|-----|
| (variáveis dinâmicas) | Usadas para estado persistente entre triggers |

### Estrutura de um Trigger Real (.xs)

```xs
// Padrão encontrado nos arquivos reais
void nomeTrigger()
{
  trUnitSelectClear();
  trUnitSelect("unidade");
  trUnitCreate("Hoplite", 1);
  trQuestVarSet("contador", trQuestVarGet("contador") + 1);
}
```

### Validador

Ver `scripts/validar_trigger.py` — valida XML/XS: IDs únicos, params válidos, refs XS, enums.

```bash
python validar_trigger.py /sdcard/aom/trigger/typetest.xml --check-refs
python validar_trigger.py meu_cenario.xml --output report.json
```

---

## Estrutura de `triggers.xml` em Cenários `.scn` (AOMEd)

> Fonte: documentação do *AOM Data File Converter (AOMEd)* por Ykkrosh (Philip Taylor, 2003), fornecida pelo usuário em 2026-12-05.

Cenários `.scn` extraídos geram `triggers.xml` (UTF-8) com a seguinte estrutura:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<Triggers Unknowns="33, 25">
  <Group Name="Ungrouped">
    <Trigger Name="_KOT_Intro_1" Priority="High" Loop="No" RunImmediately="Yes" Active="No">
      <Condition Type="Timer" Value="8"/>
      <Effect Type="Play Dialog" Sound="default" TriggerName="(none)" IgnoreEventOnAbort="False" Subtitle="$$0$$Texto" Portrait=""/>
      <Effect Type="Fire Event" TriggerName="_KOT_Intro_2"/>
    </Trigger>
  </Group>
</Triggers>
```

### Regras e Convenções
- **`<Triggers Unknowns="...">`**: Não alterar `Unknowns` sem motivo. Adicionar `Uneditable="True"` gera um `.scn` sem nomes de triggers/conditions/effects (irreversível — manter backup).
- **`<Trigger>`**:
  - `Name`: apenas letras, dígitos e `_` (deve ser único).
  - `Priority`: `Low`, `MedLow`, `Medium`, `MedHigh`, `High`.
  - `Loop`, `RunImmediately`, `Active`: `Yes` ou `No`.
- **Textos (`$$number$$text`)**: `number` é o ID no `language.dll`; `0` força o uso do texto literal após o segundo `$$`.
- **Múltiplos valores**: campos como `SourceUnits` usam `;` como separador (ex.: `"1926;1927;1928"`).
- **Booleanos**: `True` ou `False`.
- **Operadores (`Operator`)**: `Less`, `LessEqual`, `Equal`, `GreaterEqual`, `Greater` (para evitar `<` e `>` no XML).
- **Gaia**: definir `PlayerID="0"` permite aplicar triggers de jogador à Gaia (algo bloqueado no editor gráfico, mas aceito pelo jogo).

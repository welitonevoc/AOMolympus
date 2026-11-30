# Cenários & Campanhas — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/scenario/scenarios.bar` / `scenarios2.bar` — Cenários compilados
- `/sdcard/aom/history/` / `history2/` — Cinemáticas, diálogos, branching
- `/sdcard/aom/trigger/` / `trigger2/` — Conditions/Effects disponíveis
- `/sdcard/aom/ai/` / `ai2/` — Scripts de IA para cenários

**Formato:** `.scn` (binário) dentro de `.bar`; editado via Trigger Editor in-game

---

## Estrutura de um Cenário

Um cenário (.scn) contém:
1. **Mapa** — Terreno, objetos, players (base RMS ou custom)
2. **Triggers** — Lógica de jogo (conditions + effects)
3. **Cinematics** — Movies, camera cuts, dialogues
4. **Objectives** — Objetivos primários/secundários
5. **Victory Conditions** — Condições de vitória/derrota
6. **AI Scripts** — IA personalizada por player
6. **Branching** — Ramificações para próximos cenários

---

## Trigger Editor (In-Game)

A forma padrão de criar cenários:
1. Abra o Editor no jogo (EE/Retold)
2. Crie mapa base (RMS ou blank)
3. Adicione Triggers na aba "Triggers"
4. Configure Conditions → Effects
5. Teste com "Play Scenario"

---

## Objetivos (Objectives)

### Tipos de Objetivo
| Tipo | Descrição | Exemplo |
|------|-----------|---------|
| **Primary** | Obrigatório para vitória | "Destrua o Wonder inimigo" |
| **Secondary** | Opcional, bônus | "Sobrevivam 30 minutos" |
| **Hidden** | Revelado após condição | "Encontre a relíquia secreta" |
| **Timed** | Com limite de tempo | "Segure a posição por 10 min" |

### Comandos XS para Objetivos
```c
// Cria objetivo
int trCreateObjective(string name, string description, int type=0);  // 0=Primary,1=Secondary

// Atualiza status
void trSetObjectiveComplete(int objectiveID, bool complete);
void trSetObjectiveFailed(int objectiveID, bool failed);

// Mostra/oculta
void trShowObjective(int objectiveID, bool show);

// Contador no objetivo
void trSetCounterDisplay(string textID);  // Ex: "Inimigos restantes: %count%"
void trClearCounterDisplay();
```

---

## Cinemáticas

### Movie Playback
```c
void trPlayMovie(string fileName);  // .avi em /sdcard/aom/avi/
void trLetterBox(bool enable);      // Barras pretas cinemáticas
```

### Camera Control
```c
// Cut instantâneo
void trCameraCut(vector pos, float pitch, float yaw, float zoom);

// Track unidade
void trCameraTrack(int unitID, float pitch, float yaw, float zoom);

// Pan suave
void trCameraPan(vector fromPos, vector toPos, float duration, float pitch, float yaw, float zoom);

// Shake
void trCameraShake(float intensity, float duration);
```

### Fade
```c
void trFadeIn(float r, float g, float b, float duration);
void trFadeOut(float r, float g, float b, float duration);
```

### Dialogue & Text
```c
// Chat spoofado (falso jogador)
void trChatSendSpoofed(int fakePlayerID, string message);

// Chat real
void trChatSend(int player, string message);

// Objetivo com texto
void trSetObjectiveText(int objectiveID, string textID);  // String ID do languagedll
```

---

## Branching (Ramificação de Campanha)

```c
// Carrega próximo cenário baseado em escolha
void trBranchScenario(string scenarioFileName);  // .scn sem extensão

// Exemplo: escolha do jogador
// Trigger: "Player escolhe caminho A"
// Effect: trBranchScenario("campaign_mission_05a");
// Trigger: "Player escolhe caminho B"
// Effect: trBranchScenario("campaign_mission_05b");
```

### Variáveis de Campanha (Persistentes)
```c
// Variáveis que persistem entre cenários da campanha
void trSetCampaignVar(string varName, float value);
float trGetCampaignVar(string varName);
// Ex: trSetCampaignVar("chosePathA", 1);
```

---

## Victory & Defeat Conditions

### Vitória Padrão
```c
void trPlayerVictory(int player);      // Vitória imediata
void trPlayerDefeat(int player);       // Derrota imediata
void trEndGame();                      // Fim de jogo (empate/todos derrotados)
```

### Condições Personalizadas (via Triggers)
```xml
<!-- Vitória: Player 1 destrói Wonder do Player 2 -->
<Condition name="Units in Area">
  <Param name="DstObject">Wonder_P2</Param>
  <Param name="Player">1</Param>
  <Param name="UnitType">Wonder</Param>
  <Param name="Dist">50</Param>
  <Param name="Op"><=</Param>
  <Param name="Count">0</Param>
</Condition>
<Effect name="Victory">
  <Param name="Player">1</Param>
</Effect>
```

---

## Multiplayer Scenarios (Coop/Versus)

### Sincronização
- Triggers **determinísticos** apenas (sem `rmRand()`, `trTime()` em conditions críticas)
- `trChatSendSpoofed` → dessincroniza se não idêntico em todos clients
- Use `trQuestVarGet/Set` para estado compartilhado (sync automático)

### Player Slots
```c
// cNumberNonGaiaPlayers = players humanos + IA
// Player 1 = host, Players 2-8 = clients/IA
// Gaia = 0 (natureza)
```

---

## Exemplo: Cenário "Defenda o Wonder"

### Mapa
- Player 1 (Human): Base com Wonder no centro
- Player 2 (AI): Base inimiga, waves de ataque
- Player 0 (Gaia): Relíquias, recursos neutros

### Triggers Principais

**Trigger 1: Setup Inicial**
```xml
<Conditions>
  <Condition name="Always"/>
</Conditions>
<Effects>
  <Effect name="Quest Var Set"><Param name="VarName">wave</Param><Param name="Value">0</Param></Effect>
  <Effect name="Quest Var Set"><Param name="VarName">wonderHP</Param><Param name="Value">100</Param></Effect>
  <Effect name="Create Objective"><Param name="Name">DefendWonder</Param><Param name="Desc">Proteja o Wonder por 20 minutos</Param></Effect>
</Effects>
```

**Trigger 2: Timer de Vitória (20 min = 1200s)**
```xml
<Conditions>
  <Condition name="Timer"><Param name="Seconds">1200</Param></Condition>
</Conditions>
<Effects>
  <Effect name="Set Objective Complete"><Param name="ObjectiveID">DefendWonder</Param></Effect>
  <Effect name="Victory"><Param name="Player">1</Param></Effect>
</Effects>
```

**Trigger 3: Wonder Destruído = Derrota**
```xml
<Conditions>
  <Condition name="Units in Area">
    <Param name="DstObject">Wonder_P1</Param>
    <Param name="Player">1</Param>
    <Param name="UnitType">Wonder</Param>
    <Param name="Dist">10</Param>
    <Param name="Op"><=</Param>
    <Param name="Count">0</Param>
  </Condition>
</Conditions>
<Effects>
  <Effect name="Defeat"><Param name="Player">1</Param>
</Effects>
```

**Trigger 4: Waves de Inimigos (a cada 2 min)**
```xml
<Conditions>
  <Condition name="Timer"><Param name="Seconds">120</Param></Condition>
  <Condition name="Quest Var"><Param name="VarName">wave</Param><Param name="Op"><</Param><Param name="Value">10</Param></Condition>
</Conditions>
<Effects>
  <Effect name="Quest Var Add"><Param name="VarName">wave</Param><Param name="Value">1</Param></Effect>
  <Effect name="Create Unit"><Param name="ProtoUnit">Hoplite</Param><Param name="Player">2</Param><Param name="Location">EnemySpawn</Param><Param name="Count">10</Param></Effect>
  <Effect name="Create Unit"><Param name="ProtoUnit">Toxotes</Param><Param name="Player">2</Param><Param name="Location">EnemySpawn</Param><Param name="Count">5</Param></Effect>
  <Effect name="AI Move to Unit"><Param name="Unit">Wonder_P1</Param><Param name="Player">2</Param></Effect>
</Effects>
```

---

## Cinemática de Introdução (Exemplo)

```xs
// intro_cinematic.xs (trigger "Cinematic Intro" at time 0)
void cinematicIntro() {
  trLetterBox(true);
  trFadeIn(0, 0, 0, 2.0);
  trCameraCut(vector(50, 0, 50), 45, 0, 30);
  trPlayMovie("introCG.avi");
  trChatSendSpoofed(99, "Há muito tempo, os deuses caminhavam entre os mortais...");
  trCameraPan(vector(50,0,50), vector(100,0,100), 10.0, 45, 0, 30);
  trChatSendSpoofed(99, "Agora, o destino de Atlantis está em suas mãos.");
  trFadeOut(0, 0, 0, 2.0);
  trLetterBox(false);
  trEnableTrigger("Gameplay_Start");
}
```

---

## Armadilhas Conhecidas

1. **Trigger Loop** — Conditions com `loop=""` iteram arrays; cuidado com performance
2. **Quest Var Names** — Case-sensitive; use prefixo consistente (`qv_`)
3. **Cinematic Timing** — `trPlayMovie` bloqueia input; use `trLetterBox` para controlar UI
4. **Branching** — `trBranchScenario` carrega novo .scn; variáveis `trQuestVar` NÃO persistem (use `trCampaignVar`)
5. **Multiplayer Sync** — Evite `trTime()`, `rmRand()`, `kbUnitQuery` em conditions de vitória
6. **AI em Cenários** — Use `aomxai*.xml` personalizados; `aiPlanCreate` etc. funcionam
7. **Save/Load** — Triggers salvam estado; `trQuestVar` persiste, variáveis locais XS NÃO
8. **String IDs** — Textos no `languagedll`; IDs customizados precisam de DLL editado

---

## Dados Reais — Inspeção de `/sdcard/aom/scenario/` e `/sdcard/aom/history/`

Os dados abaixo foram extraídos automaticamente dos arquivos reais de cenários e history, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `scenario/` | 2 |
| Total de arquivos em `history/` | 32 |
| Total de arquivos em `history2/` | 32 |
| Total de arquivos de history/cinemática | 64 |

### Arquivos em `scenario/`

| Arquivo | Tipo | Tamanho |
|---------|------|---------|
| `scenarios.bar` / `scenarios2.bar` | Cenários compilados (.scn dentro de .bar) | Veja relatório JSON |

### Arquivos em `history/` e `history2/` (Cinemáticas)

| Subdiretório | Quantidade | Tipo |
|--------------|------------|------|
| `history/` | 32 | Cinemáticas, diálogos, eventos |
| `history2/` | 32 | Cinemáticas expandidas |

### Tipos de Conteúdo em History

| Tipo | Descrição |
|------|-----------|
| `eventos` | Eventos de história/campanha |
| `filmes` | Arquivos .avi para `trPlayMovie` |
| `diálogos` | Textos de NPC/narração |
| `branching` | Ramificações de campanha |

### Pipeline de Cenário

```bash
# 1. Extrair .bar de cenários
python scripts/extrair_bar.py /sdcard/aom/scenario/scenarios.bar /sdcard/aom/extracted/scenarios/

# 2. Inspecionar .scn extraído (binário)
# Usar AOMEd ou hexdump para visualizar

# 3. Editar triggers do cenário
python scripts/validar_trigger.py /sdcard/aom/extracted/scenarios/meu_ceneario.xml --check-refs

# 4. Repacotar (se necessário)
```

### Comandos XS Comuns em Cenários Reais

| Comando | Uso em Cenários |
|---------|-----------------|
| `trUnitCreate` | Spawna unidades inimigas |
| `trQuestVarSet/Get` | Estado persistente entre triggers |
| `trPlayMovie` | Cinemática (.avi) |
| `trCameraCut` | Corte de câmera |
| `trCameraTrack` | Segue unidade |
| `trLetterBox` | Barras pretas |
| `trFadeIn/Out` | Transições |
| `trPlayerVictory/Defeat` | Condições de vitória |
| `trChatSendSpoofed` | Diálogo de NPC |
| `trBranchScenario` | Carrega próximo cenário |

### Validador

Ver `scripts/validar_trigger.py` — valida triggers XML/XS de cenários.

```bash
python validar_trigger.py /sdcard/aom/extracted/scenarios/meu_cenario.xml --check-refs
```

## Referências Externas

- **AoM Heaven Scenario Design Wiki** — Tutoriais completos
- **Campaign Editor Guide** — Documentação oficial (EE)
- **XS Scripting Reference** — Lista completa de funções `tr*`, `kb*`, `rm*`, `ai*`
- **languagedll Editor** — Para textos customizados

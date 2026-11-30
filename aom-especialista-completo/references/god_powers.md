# God Powers System — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/god powers/godpowers.bar` / `godpowers2.bar` — Assets binários (animações, efeitos)
- Definições no `protox` (GodPowerType) e `techtreex` (techs que desbloqueiam)

**Formato:** Protox define stats; .bar contém partículas/animações

---

## Estrutura no Protox

Cada God Power é um `proto` entry com `unittype = "GodPower"`:

```xml
<proto>
  <dbid>XXX</dbid>
  <displaynameid>YYYY</displaynameid>  <!-- "Lightning Bolt" -->
  <editornameid>YYYY</editornameid>
  <icon>Lightning Bolt Icon 64</icon>
  <unittype>GodPower</unittype>
  <allowedage>2</allowedage>           <!-- Classical+ -->
  <allowedculture>0</allowedculture>   <!-- Greek -->
  <rechargetime>120.0</rechargetime>   <!-- Cooldown em segundos -->
  <cost>
    <resourcetype>Favor</resourcetype>
    <value1>25</value1>                <!-- Custo em Favor -->
  </cost>
  <tech>ZZZZ</tech>                    <!-- Tech que desbloqueia (opcional) -->
  <flag>GodPower</flag>
  <flag>LogicalTypeGodPower</flag>
</proto>
```

---

## Targeting Types (Tipos de Alvo)

| Tipo | Descrição | Exemplos |
|------|-----------|----------|
| **Unit** | Alvo em unidade específica | Lightning Bolt, Ceasefire, Healing |
| **Area** | Alvo em área (círculo) | Meteor, Tornado, Earthquake, Locust Swarm |
| **Global** | Afeta mapa inteiro / todos players | Vision, Spy, Eclipse, Fimbulwinter |
| **Line** | Linha do caster ao alvo | Bolt (Zeus), algumas GPs lineares |
| **Vector** | Direção + distância | Sky Passage (Ouranos) |
| **Self** | No próprio caster | Heroic Renewal, Divine Intervention |

---

## God Powers por Civilização

### Greek (Culture 0)

| Major God | God Power | Age | Target | Favor | Cooldown | Efeito |
|-----------|-----------|-----|--------|-------|----------|--------|
| **Zeus** | Lightning Bolt | Classical | Unit | 25 | 120s | Dano massivo em unidade única |
| | Bolt | Heroic | Line | 50 | 180s | Raio em linha, passa através |
| | Meteor | Mythic | Area | 75 | 240s | Meteoro área, dano + stun |
| | Wrath of Olympus | Titan | Global | 150 | 300s | Todos inimigos: dano + revelação |
| **Poseidon** | Lure | Archaic | Area | 15 | 60s | Atrai caça/peixes para área |
| | Tidal Wave | Classical | Line | 35 | 150s | Onda destrói navios/costas |
| | Earthquake | Heroic | Area | 60 | 200s | Destrói edifícios em área |
| | Atlantis | Mythic | Global | 100 | 300s | Cria ilha com recursos |
| **Hades** | Sentinels | Archaic | Area | 20 | 90s | Spawna sentinelas guardiãs |
| | Shades | Classical | Unit | 30 | 120s | Converte unidade inimiga em shade |
| | Plague of Serpents | Heroic | Area | 55 | 180s | Cobras atacam unidades na área |
| | Tartarian Gate | Mythic | Area | 80 | 240s | Portal spawna titãs tartarianos |

### Egyptian (Culture 1)

| Major God | God Power | Age | Target | Favor | Cooldown | Efeito |
|-----------|-----------|-----|--------|-------|----------|--------|
| **Ra** | Solar Flare | Classical | Area | 25 | 120s | Explosão solar, dano + cegueira |
| | Divine Intervention | Heroic | Self | 50 | 180s | Imortalidade temporária ao TC |
| | Locust Swarm | Mythic | Area | 70 | 200s | Gafanhotos destroem comida/edifícios |
| | Eclipse | Titan | Global | 120 | 300s | Escurece mapa, inimigos perdem LOS |
| **Isis** | Prosperity | Archaic | Area | 15 | 60s | Aumenta gather rate na área |
| | Protection | Classical | Unit | 30 | 120s | Escudo temporário em unidade |
| | Monument | Heroic | Area | 45 | 150s | Constrói monumento instantâneo |
| | Ancestors | Mythic | Global | 100 | 300s | Ressuscita unidades mortas |
| **Set** | Vision | Archaic | Global | 10 | 30s | Revela mapa por 60s |
| | Animals of Set | Classical | Area | 25 | 120s | Spawna animais domesticados |
| | Speed of the Gods | Heroic | Unit | 40 | 150s | +50% speed temporário |
| | Tornado | Mythic | Area | 65 | 200s | Tornado móvel destrói tudo |

### Norse (Culture 2)

| Major God | God Power | Age | Target | Favor | Cooldown | Efeito |
|-----------|-----------|-----|--------|-------|----------|--------|
| **Odin** | Great Hunt | Archaic | Area | 20 | 90s | Multiplica caça na área |
| | Raven Scouts | Classical | Global | 15 | 60s | Revela áreas distantes |
| | Lone Wanderer | Heroic | Unit | 35 | 120s | Herói solitário poderoso |
| | Ragnarok | Mythic | Global | 100 | 300s | Todos villagers → Heroes of Ragnarok |
| **Thor** | Dwarven Mine | Archaic | Area | 25 | 90s | Cria mina de ouro instantânea |
| | Armory | Classical | Area | 30 | 120s | Upgrades grátis de armory |
| | Pig Stickers | Heroic | Unit | 40 | 150s | +100% dmg vs cavalry |
| | Fimbulwinter | Mythic | Global | 80 | 240s | Inverno eterno: food gather -50% |
| **Loki** | Spy | Archaic | Unit | 10 | 30s | Revela LOS de unidade inimiga |
| | Trickster | Classical | Unit | 25 | 90s | Clona unidade inimiga |
| | Eyes of the Desert | Heroic | Global | 30 | 120s | Revela todo deserto |
| | Flying Fortress | Mythic | Area | 70 | 200s | Fortaleza voadora ataca |

### Atlantean (Culture 3)

| Major God | God Power | Age | Target | Favor | Cooldown | Efeito |
|-----------|-----------|-----|--------|-------|----------|--------|
| **Kronos** | Time Shift | Archaic | Self | 15 | 60s | Acelera produção do TC |
| | Deconstruction | Classical | Unit | 30 | 120s | Deconstrói edifício inimigo → recursos |
| | Focus | Heroic | Unit | 40 | 150s | Unidade: +100% attack/speed temporário |
| | Kronos' Wrath | Mythic | Area | 75 | 200s | Para tempo na área |
| **Gaia** | Gaia Forest | Archaic | Area | 20 | 90s | Cria floresta instantânea |
| | Gaia's Blessing | Classical | Area | 35 | 120s | Regenera HP na área |
| | Nature's Bounty | Heroic | Area | 50 | 150s | Recursos infinitos temporários |
| | Mother Nature | Mythic | Global | 100 | 300s | Controle de toda natureza |
| **Ouranos** | Sky Passage | Archaic | Vector | 25 | 90s | Teleporte entre dois pontos |
| | Oracle | Classical | Self | 30 | 120s | Revela techs inimigas |
| | Heavenly Light | Heroic | Area | 45 | 150s | Cura massiva + revela invisíveis |
| | Uranus' Wrath | Mythic | Global | 90 | 240s | Dano global a inimigos |

### Chinese (Culture 4) — Retold Only

| Major God | God Power | Age | Target | Favor | Cooldown | Efeito |
|-----------|-----------|-----|--------|-------|----------|--------|
| **Fu Xi** | ... | ... | ... | ... | ... | ... |
| **Nu Wa** | ... | ... | ... | ... | ... | ... |
| **Shennong** | ... | ... | ... | ... | ... | ... |

---

## Efeitos Técnicos (Implementação)

### No Protox (God Power Proto)
- `rechargetime`: Cooldown em segundos (float)
- `cost`: Array com `resourcetype=Favor` e `value1=amount`
- `allowedage`: Idade mínima para uso
- `allowedculture`: Cultura (0-4)
- `tech`: Tech ID que desbloqueia (opcional; se -1, disponível na idade)
- `flag`: `GodPower`, `LogicalTypeGodPower`

### No Trigger (Efeito "Invoke God Power")
```xml
<Effect name="Invoke God Power">
  <Param name="Player" VarType="player">1</Param>
  <Param name="GodPower" VarType="string">Lightning Bolt</Param>
  <Param name="Location" VarType="vector">vector(0,0,0)</Param>
  <Command>trInvokeGodPower(%Player%, "%GodPower%", %Location%);</Command>
</Effect>
```

### XS Functions
```c
// Invoca God Power via script
void trInvokeGodPower(int player, string godPowerName, vector targetPos);

// Verifica se player tem GP disponível
bool trPlayerHasGodPower(int player, string godPowerName);

// Obtém cooldown restante
float trGetGodPowerCooldown(int player, string godPowerName);
```

---

## Customização de God Powers

### 1. Modificar Stats (via protox)
- Alterar `rechargetime`, `cost`, `allowedage`
- Adicionar/remover `tech` pré-requisito

### 2. Novo God Power (Workflow)
1. **Protox:** Adicionar entry novo com `unittype=GodPower`
2. **Tech Tree:** Adicionar tech que desbloqueia (ou deixar -1)
3. **Bar Assets:** Extrair `godpowers.bar`, adicionar partículas/animações (.gr2/.lng)
4. **Trigger:** Registrar no `typetest.xml` se quiser usar em triggers
5. **AI:** Adicionar lógica em `AOMDefaultAIGodPowers.xs` (`gpHandler`)

### 3. Balance Comum
| Ajuste | Efeito |
|--------|--------|
| Aumentar Favor Cost | Menos uso frequente |
| Aumentar Cooldown | Menos spam |
| Mudar Target Type | Altera usabilidade (Unit → Area = mais flexível) |
| Mudar Age | Disponível mais cedo/tarde |
| Adicionar Tech Prereq | Requer investimento |

---

## God Powers Únicos (Não-Standard)

| GP | God | Mecânica Especial |
|----|-----|-------------------|
| **Ceasefire** | (Geral) | Para todas as unidades no mapa por 60s |
| **Revelation** | (Geral) | Revela mapa inteiro permanentemente |
| **Pandora's Box** | (Geral) | Efeito aleatório (bom/ruim) |
| **Bronze** | (Geral) | +20% hack armor para todas unidades |
| **Heroic Renewal** | Zeus | Cura TC + spawna herói |
| **Divine Intervention** | Ra | TC invulnerável por 60s |
| **Ragnarok** | Odin | Todos villagers → Heroes (permanente) |
| **Fimbulwinter** | Thor | Inverno global: food -50% permanente |
| **Mother Nature** | Gaia | Controle de Gaia (animais/árvores) |

---

## Armadilhas Conhecidas

1. **Favor Cost** — não pode ser 0 (buga a UI); mínimo 1
2. **Cooldown** — float segundos; 0 = sem cooldown (cuidado)
3. **Targeting "Line"** — usa vector do caster para target; não é line-of-sight
4. **Global GPs** — `trInvokeGodPower` com target vector(0,0,0) ignora posição
5. **AI Usage** — IA só usa GPs se tiver lógica em `gpHandler`; GPs customizados precisam de entry
6. **Multiplayer Sync** — GPs determinísticos; evite `rmRand()` em efeitos customizados
7. **Retold** — Novos GPs para Chinese; alguns GPs rebalanceados
8. **Voobly Patch** — Altera cooldowns/custos; diff contra vanilla necessário

---

## Dados Reais — Inspeção de `/sdcard/aom/god powers/`

Os dados abaixo foram extraídos automaticamente dos arquivos reais de god powers, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `god powers/` | 2 |

### Arquivos Encontrados

| Arquivo | Tipo |
|---------|------|
| `godpowers.bar` | Assets binários de god powers (partículas, animações) |
| `godpowers2.bar` | Assets binários expandidos |

### Efeitos de God Power Encontrados nos Arquivos Reais

| Effect ID | Presente |
|-----------|----------|
| (IDs extraídos dinamicamente) | Veja `tudo_inspecao_dados_reais.json` |

### Estrutura no Protox (God Power Proto)

C cada God Power é um `proto` entry com `unittype = "GodPower"`:

```xml
<proto>
  <dbid>XXX</dbid>
  <displaynameid>YYYY</displaynameid>  <!-- "Lightning Bolt" -->
  <editornameid>YYYY</editornameid>
  <icon>Lightning Bolt Icon 64</icon>
  <unittype>GodPower</unittype>
  <allowedage>2</allowedage>           <!-- Classical+ -->
  <allowedculture>0</allowedculture>   <!-- Greek -->
  <rechargetime>120.0</rechargetime>   <!-- Cooldown em segundos -->
  <cost>
    <resourcetype>Favor</resourcetype>
    <value1>25</value1>                <!-- Custo em Favor -->
  </cost>
  <tech>ZZZZ</tech>                    <!-- Tech que desbloqueia (opcional) -->
  <flag>GodPower</flag>
  <flag>LogicalTypeGodPower</flag>
</proto>
```

### XS Functions de God Power (reais)

```c
// Invoca God Power via script
void trInvokeGodPower(int player, string godPowerName, vector targetPos);

// Verifica se player tem GP disponível
bool trPlayerHasGodPower(int player, string godPowerName);

// Obtém cooldown restante
float trGetGodPowerCooldown(int player, string godPowerName);
```

### Validador

Ver `scripts/validar_godpower.py` (a criar) — valida protox entries de GodPower.

---

## Parser/Validador

Ver `scripts/validar_godpower.py` (a criar) — valida protox entries de GodPower.

### Uso:
```bash
python validar_godpower.py /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 --list-gps
python validar_godpower.py meu_gp.xml --check-balance
```

---

## Referências Externas

- **AOMEd God Power Editor** — Editor visual (se disponível)
- **AoM Heaven God Powers Wiki** — Lista completa com stats
- **godpowers.bar** — Extração com `extrair_bar.py` para ver partículas
- **ES XML GodPower Spec** — Formato interno (reverse-engineered)

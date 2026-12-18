# Convenções do Projeto Age of Mythology

Documento vivo: atualize sempre que descobrir novos padrões nos arquivos reais em `/sdcard/aom`.

---

## Unidades de Medida

| Conceito | Valor | Origem |
|----------|-------|--------|
| **1 Tile** | 4 metros | `rmXTilesToFraction(1)` = 0.015625 (mapa 256 tiles = 1024m) |
| **Altura padrão do chão** | y = 0 | RMS `rmSetSeaLevel(-8)` → água em -8m |
| **Escala de modelos (GR2)** | 1 unidade = 1 metro | Mixamo rig: aldeão = 1.45m de altura |
| **Velocidade** | tiles/segundo | `Speed` no protox = tiles/s |
| **Tempo de jogo** | segundos | `trTime()` retorna segundos; `trTimeMS()` milissegundos |

---

## Convenção de Tiles (RMS)

```xs
// Mapa quadrado: size x size metros
int playerTiles = 8500; // tiles² por jogador (pequeno)
int size = 2.0 * sqrt(cNumberNonGaiaPlayers * playerTiles / 0.9);
rmSetMapSize(size, size); // metros

// Conversões úteis
rmXTilesToFraction(tiles)   // tiles → fração 0..1 do mapa em X
rmZTilesToFraction(tiles)   // tiles → fração 0..1 do mapa em Z
rmXFractionToMeters(frac)   // fração → metros em X
rmZFractionToMeters(frac)   // fração → metros em Z
```

**Regras práticas:**
- Player start area: mínimo 15 tiles de borda (`rmXTilesToFraction(15)`)
- Florestas: `rmCreateObjectDef` com `minDistance` 6-8 metros entre árvores
- Ouro/pedra: clusters de 3-6 minas, espaçadas 12-18 metros
- Água: `rmSetSeaLevel(-8)` para mapa terrestre; `-2` a `0` para mapas navais

---

## IDs e Naming

### Protox (UnitType / BuildingType)
```
Formato: <Civ>_<Role>_<Nome>     // Ex: Greek_Hero_Hercules, Egyptian_Unit_Priest
Prefixos de civ: Greek, Egyptian, Norse, Atlantean, Chinese
Sufixos comuns: _Hero, _Unit, _Building, _Tech, _GodPower
IDs numéricos: sequenciais no protox (não edite à mão — use ferramenta)
```

### Tech Tree (TechType)
```
Formato: <Civ>_<Age>_<Categoria>_<Nome>  // Ex: Greek_Classical_Military_HopliteUpgrade
Idades: Archaic, Classical, Heroic, Mythic, Titan (EE/Retold)
Categorias: Economic, Military, Mythic, GodPower, Civic, Wall, Tower
```

### Triggers (XS/XML)
```
Condition IDs:  22289+ (Always, Timer, Distance, UnitsInArea, ...)
Effect IDs:     22350+ (CreateUnit, DamageUnit, ChangeUnitOwner, ...)
Variáveis:      cActivationTime, cTriggerName, cPlayerID (reservados)
Arrays:         trQuestVarGet/Set (qv_ prefixo recomendado: qv_meuArray)
Funções XS:     camelCase, prefixo pelo sistema: tr*, kb*, rm*, ai*, xs*
```

### RMS (XS/XML)
```
Classes:        rmDefineClass("nome_sem_espacos")  // ex: "playerStart", "goldMine"
Constraints:    nomes descritivos: "avoidPlayers", "nearWater", "onLand"
ObjectDefs:     rmCreateObjectDef("nomeObjeto")    // ex: "oakTree", "goldLarge"
Terrain Types:  "GrassA", "GrassB", "DirtA", "SandA", "Water", "CliffA", ...
```

### God Powers
```
Nome interno:   <MajorGod>_<PowerName>  // ex: Zeus_Lightning, Isis_Prosperity
Targeting:      Unit, Area, Global, Line, Vector
Favor Cost:     inteiro (0-500+)
Cooldown:       segundos (float)
Tech Prereq:    TechType (opcional)
```

---

## Escalas de Modelos (.bar / .gr2 / .grn)

| Tipo | Triângulos | Materiais | Altura (m) | Ossos (Mixamo) |
|------|------------|-----------|------------|----------------|
| Aldeão/Unidade comum | 6k-15k | ≤5 | 1.45-2.5 | 50-60 |
| Herói | 15k-25k | ≤6 | 2.5-3.5 | 50-60 |
| Titã/Colosso | 25k-40k | ≤8 | 15-30 | 60-80 |
| Edifício (casa) | 3k-6k | ≤3 | 3-6 | 0 (static) |
| Edifício (templo/fortaleza) | 15k-40k | ≤5 | 10-25 | 0 |
| Prop/Arma | 500-3k | ≤2 | 0.5-3 | 0 ou 1 (socket) |

**Sockets (attachment points):**
- `hand_r` / `hand_l` — armas, ferramentas (origem = centro da empunhadura)
- `head` — capacetes, coroas (origem = topo do crânio)
- `back` — escudos, mochilas
- `mount` — cavalos, carros (origem = centro do quadril)

---

## Versionamento de Mods

```
Formato: <BasePatch>_<ModName>_v<Major>.<Minor>.<Patch>
Exemplo: Voobly_6.0.6.0.1_BalancePlus_v1.2.0

Changelog obrigatório por versão:
- Protox: unidades alteradas (ID, stat old→new)
- Techtree: tecs adicionadas/removidas/modificadas
- Triggers: novas conditions/effects ou XS functions
- RMS: novos mapas ou alterações em mapas base
- IA: novos loaders/personalities ou tweaks de weights
```

---

## Limites Hardcoded (conhecidos)

| Limite | Valor | Nota |
|--------|-------|------|
| Max players | 8 (0-7 + Gaia=8) | `cNumberNonGaiaPlayers` ≤ 8 |
| Max pop por player | 300 (EE) / 500 (Retold) | `PopulationCap` no protox |
| Max unidades simultâneas | ~2000 | Engine limit, causa lag |
| Max triggers por cenário | 1024 | Editor limita; runtime aguenta mais |
| Max quest vars | 1000 | `trQuestVarGet/Set` |
| Max object defs por RMS | 256 | `rmCreateObjectDef` |
| Max classes por RMS | 128 | `rmDefineClass` |
| String length (XS) | 1024 chars | Nomes de trigger, variáveis |
| Array size (XS) | 1000 elementos | `xsArrayCreate` |

---

## Enums de Referência Rápida

### Idades (Age)
```
1 = Archaic
2 = Classical  
3 = Heroic
4 = Mythic
5 = Titan (EE/Retold only)
```

### Civs (Culture)
```
0 = Greek
1 = Egyptian
2 = Norse
3 = Atlantean
4 = Chinese (Retold)
```

### Resource Types
```
0 = Food
1 = Wood
2 = Gold
3 = Favor
4 = Population (pseudo-resource)
```

### Unit States (kbUnitQuerySetState)
```
cUnitStateAlive = 1
cUnitStateDead = 2
cUnitStateAny = 3
cUnitStateBuilding = 4
cUnitStateIdle = 5
```

### Terrain Types (comuns)
```
GrassA, GrassB, GrassC, GrassD
DirtA, DirtB, DirtC
SandA, SandB, SandC
SnowA, SnowB
DesertA, DesertB
MarshA, MarshB
Water, DeepWater
CliffA, CliffB, CliffC
RoadA, RoadB
LavaA, LavaB
```

---

## Workflow de Modding (Checklist)

1. **Backup** dos arquivos originais (`protox`, `techtreex`, `.bar` originais)
2. **Extrair** `.bar` → `scripts/extrair_bar.py arquivo.bar pasta_saida/`
3. **Inspecionar** binários → `scripts/inspecionar_protox.py protox --output protox.json`
4. **Editar** JSONs ou XMLs/XSs com validação → `scripts/validar_*.py`
5. **Repack** `.bar` (ferramenta externa: AOMEd ou bar_packer)
6. **Testar** no jogo: single player → multiplayer → campanha
7. **Documentar** mudanças em `CHANGELOG.md` do mod
8. **Versionar** (git + tag `vX.Y.Z`)

---

## Ferramentas Externas Recomendadas

| Ferramenta | Função | Onde conseguir |
|------------|--------|----------------|
| **AOMEd** | Editor visual protox/techtree/triggers/RMS | AoM Heaven / ModDB |
| **Trigger Editor** | Editor gráfico de triggers (XML/XS) | Incluso no EE / Retold |
| **RMS Editor** | Editor visual de mapas aleatórios | Incluso no EE / Retold |
| **Granny Viewer** | Inspecionar .gr2/.grn/.lng | RAD Game Tools (legacy) |
| **bar_extractor.py** | Community script para .bar | GitHub: `aom-modding/bar-tools` |
| **protox_diff.py** | Diff de protox binários | Esta skill: `scripts/diff_mods.py` |

---

## Atualização deste Documento

**Toda vez que você descobrir:**
- Um novo enum não listado → adicione na seção correspondente
- Um limite hardcoded diferente → atualize a tabela
- Uma convenção de naming nova → documente aqui
- Um bug/edge case do motor → adicione em "Armadilhas Conhecidas" (próxima seção)

```bash
# Para editar rapidamente:
nano /data/user/0/com.androidharness.app/files/skills/aom-especialista-completo/references/convencoes.md
```

---

## Armadilhas Conhecidas (Engine Quirks)

- **ModifyProtounit em trigger** afeta **todas** as unidades daquele tipo do player, não só a selecionada.
- **trUnitSelect** limpa seleção anterior; use `trUnitSelectClear()` antes.
- **kbUnitQuery** reutiliza query ID; sempre `kbUnitQueryResetResults()` antes de `Execute()`.
- **RMS constraints** são **AND** por default; para OR, use múltiplos object defs.
- **IA escrows** não salvam entre sessões; reinicializam no load.
- **God power targeting "Line"** usa vector do caster para target; não é line-of-sight.
- **Cinemáticas `trPlayMovie`** travam input; use `trLetterBox(true/false)` para controlar UI.
- **Multiplayer:** triggers com `trChatSendSpoofed` dessincronizam se não forem deterministic.
- **Retold vs EE:** protox/techtree têm campos extras (Titan age, Chinese civ); valide `--versao` nos scripts.

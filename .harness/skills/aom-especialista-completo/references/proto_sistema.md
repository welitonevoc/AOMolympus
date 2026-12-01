# Sistema de Prototypes (protox) — Age of Mythology

**Arquivo fonte:** `/sdcard/aom/data/protox.Voobly Balance Patch 6.0.6.0.1` (binário zlib + header custom)
**Formato:** ES XML (tokenizado, UTF-16LE) — não é XML padrão

---

## Estrutura do Arquivo

```
[Header 8 bytes]
  0-3:  "l33t" (magic)
  4-7:  version (uint32 little-endian) — ex: 0x002E1BD8 = 3021784
[Zlib compressed data]
  Offset 8+: stream zlib (0x78 0x9c = default compression)
[Decompressed: UTF-16LE ES XML]
  1. Schema section: definição de campos (nome + type code)
  2. Data section: registros (units, buildings, techs, effects, etc.)
```

---

## Schema (Campos Conhecidos)

Extraído do header do arquivo. Cada campo tem: **nome** + **type code**.

### Type Codes (observados)

| Code | Tipo | Descrição |
|------|------|-----------|
| 0x02 | `int` | Inteiro 32-bit |
| 0x03 | `float` | Float 32-bit |
| 0x04 | `string` | String UTF-16LE length-prefixed |
| 0x05 | `bool` / `byte` | Byte único |
| 0x06 | `short` | Int16? |
| 0x07 | `ushort` | UInt16? |
| 0x08 | `int` | Int32 (variant) |
| 0x09 | `uint` | UInt32? |
| 0x0A | `long` | Int64? |
| 0x0B | `ref` | Referência a outro proto (dbid) |
| 0x0C | `float` | Float (variant) |
| 0x0D | `int` | Int32 (variant) |
| 0x0E | `string` | String (variant) |
| 0x0F | `array` | Início de array |
| 0x10 | `struct` | Início de struct/sub-objeto |
| 0x11 | `string` | String (variant) |
| 0x12 | `string` | String (variant) |
| 0x13 | `string` | String (variant) |
| 0x14 | `string` | String (variant) |
| 0x15 | `string` | String (variant) |
| 0x16 | `string` | String (variant) |
| 0x17 | `string` | String (variant) |
| 0x18 | `string` | String (variant) |
| 0x19 | `string` | String (variant) |
| 0x1A | `int` | Int32 (dbid reference) |
| 0x1B | `int` | Int32 (variant) |
| 0x1C | `int` | Int32 (variant) |
| 0x1D | `int` | Int32 (variant) |
| 0x1E | `int` | Int32 (displaynameid) |
| 0x1F | `string` | String (variant) |

> **Nota:** Os códigos 0x0F+ parecem indicar estruturas complexas (arrays, structs, sub-objetos). O parser completo precisa de máquina de estados.

---

### Campos Principais (Unit/Building)

| Campo | Code | Tipo | Descrição |
|-------|------|------|-----------|
| `dbid` | 0x04 | int | ID único no banco de dados (chave primária) |
| `displaynameid` | 0x0D | int | String ID no `languagedll` (ex: 18794 = "Villager") |
| `editornameid` | 0x0D | int | Nome no editor (pode ser diferente do display) |
| `icon` | 0x04 | string | Arquivo de ícone (ex: "World Hawk Icon 64") |
| `portraiticon` | 0x04 | string | Ícone de retrato grande |
| `initialhitpoints` | 0x10 | float | HP inicial |
| `maxhitpoints` | 0x0C | float | HP máximo |
| `los` | 0x03 | float | Line of Sight (tiles) |
| `obstructionradiusx` | 0x12 | float | Raio de obstrução X |
| `obstructionradiusz` | 0x12 | float | Raio de obstrução Z |
| `maxvelocity` | 0x0B | float | Velocidade máxima (tiles/s) |
| `movementtype` | 0x08 | int | Tipo de movimento (land, air, water, etc.) |
| `turnrate` | 0x0C | float | Taxa de rotação (graus/s) |
| `bountyfactor` | 0x0C | float | Multiplicador de bounty (recursos ao matar) |
| `minimapcolor` | 0x09 | int | Cor no minimapa (RGB packed) |
| `heightbob` | 0x08 | float | Bob de altura (animação) |
| `unittype` | 0x04 | string | Classe lógica (Unit, Building, Hero, Titan, etc.) |
| `flag` | 0x06 | array | Flags lógicas (LogicalType*) |
| `action` | 0x10 | array | Ações (Move, Attack, Build, etc.) |
| `param` | 0x05 | struct | Parâmetros da ação |
| `deadreplacement` | 0x0F | ref | Proto unit que substitui ao morrer |
| `initialunitaistance` | 0x13 | float | Distância inicial de ataque? |
| `ballisticsplashproto` | 0x08 | ref | Proto de splash do projétil |
| `lifespan` | 0x05 | float | Tempo de vida (projéteis, etc.) |
| `decay` | 0x0B | float | Taxa de decaimento |
| `trainpoints` | 0x0C | float | Pontos de treino (tempo = trainpoints / workrate) |
| `soundvariant` | 0x10 | int | Variante de som |
| `buildingworkrate` | 0x15 | float | Taxa de trabalho (construção/reparo) |
| `allowedheightvariance` | 0x0C | float | Variação de altura permitida |
| `idletimeout` | 0x0A | float | Timeout de idle (segundos) |
| `unitaitype` | 0x0B | int | Tipo de IA (villager, military, hero, etc.) |
| `buildpoints` | 0x0D | float | Pontos de construção |
| `resourcedecay` | 0x0F | float | Decaimento de recurso |
| `resourcesubtype` | 0x05 | int | Subtipo de recurso |
| `armor` | 0x14 | array | Array de armaduras (type, value, percentflag) |
| `rollovertextid` | 0x0E | int | String ID do tooltip |
| `ballisticimpactproto` | 0x10 | ref | Proto de impacto balístico |
| `creationfadetime` | 0x06 | float | Tempo de fade in ao criar |
| `bounty` | 0x06 | array | Bounty por recurso (Food, Wood, Gold, Favor) |
| `projectileprotounit` | 0x04 | ref | Proto do projétil |
| `tech` | 0x0E | array | Techs que afetam esta unidade |
| `wanderdistance` | 0x0C | float | Distância de wander |
| `maxcontained` | 0x07 | int | Max unidades contidas (garnison) |
| `contain` | 0x0F | array | Unidades que pode conter |
| `initialresource` | 0x10 | float | Recurso inicial (para minas, etc.) |
| `texturepainttype` | 0x13 | int | Tipo de paint de textura |
| `texturepaintsubtype` | 0x13 | int | Subtipo de paint |
| `formationcategory` | 0x11 | int | Categoria de formação |
| `buttonpos` | 0x09 | struct | Posição no painel (row, column, page) |
| `command` | 0x07 | array | Comandos disponíveis |
| `ballisticbounceproto` | 0x04 | ref | Proto de bounce balístico |
| `cost` | 0x14 | array | Custo (resourcetype, value1, value2, type) |
| `buildlimit` | 0x09 | int | Limite de construção por player |
| `footprint` | 0x0F | string | Footprint (ex: "Footprint Military7") |
| `populationcount` | 0x0F | int | População consumida |
| `rolloveruseagainstid` | 0x10 | int | Tooltip "use against" |
| `birthreplacement` | 0x10 | ref | Proto ao nascer (spawn) |
| `allowedage` | 0x0C | int | Idade mínima (1=Archaic, 2=Classical, 3=Heroic, 4=Mythic, 5=Titan) |
| `rechargetime` | 0x15 | float | Recarga (god powers, skills) |
| `rollovercounterwithid` | 0x15 | int | Tooltip counter |
| `corpsedecaltime` | 0x10 | float | Tempo de decaimento do cadáver |
| `corpsedecaydelay` | 0x10 | float | Delay antes de decair |
| `containedattack` | 0x0F | bool | Pode atacar de dentro (garnison) |
| `rolloverbonusdamageid` | 0x13 | int | Tooltip bonus damage |
| `rolloverupgradeatid` | 0x0D | int | Tooltip upgrade at |
| `carrycapacity` | 0x0D | int | Capacidade de carga (villagers) |
| `train` | 0x05 | array | Unidades que pode treinar |
| `allowedculture` | 0x0E | int | Cultura permitida (0=Greek, 1=Egyptian, 2=Norse, 3=Atlantean, 4=Chinese) |
| `partisantype` | 0x0D | int | Tipo de partidário |
| `partisancount` | 0x0D | int | Contagem de partidários |
| `populationcapaddition` | 0x15 | int | Adição ao pop cap (Town Center = +10) |
| `deathmessage` | 0x0F | int | Mensagem de morte |
| `socketprotounit` | 0x0B | ref | Proto para socket (attachment) |
| `cultureicon` | 0x17 | string | Ícone da cultura |
| `deadreplacementlifespan` | 0x0F | float | Lifespan do dead replacement |
| `autoattackrange` | 0x16 | float | Range de auto-ataque |

---

## Flags Lógicas (LogicalType*) — Conhecidas

| Flag | Descrição |
|------|-----------|
| `LogicalTypeSuperPredatorsAutoAttack` | Super predadores auto-atacam |
| `LogicalTypeCanBeHealed` | Pode ser curado |
| `LogicalTypeValidTraitorsTarget` | Alvo válido para Traitor (god power) |
| `LogicalTypeTornadoAttack` | Ataque de tornado |
| `LogicalTypeSuperPredatorsAttack` | Ataque de super predadores |
| `LogicalTypeValidBoltTarget` | Alvo válido para Bolt (Zeus) |
| `LogicalTypeValidShiftingSandsTarget` | Alvo válido para Shifting Sands |
| `LogicalTypeUnitsNotBuildings` | Unidades, não edifícios |
| `LogicalTypeRangedUnitsAttack` | Unidades de ataque à distância |
| `LogicalTypeTartarianGateValidOverlapPlacement` | Tartarian Gate overlap |
| `LogicalTypeAffectedByHeroize` | Afetado por Heroize |
| `NatureClass` | Classe natureza (Nature, Unit, Building, Hero, Titan) |
| `FlyingUnit` | Unidade voadora |
| `DoNotShowOnMiniMap` | Não mostra no minimapa |
| `NoTieToGround` | Não prende ao chão (voa livre) |
| `DontRotateObstruction` | Não rotaciona obstrução |
| `NonAutoFormedUnit` | Não forma automaticamente |
| `ForceToGaia` | Força para Gaia (natureza) |
| `VisibleUnderFog` | Visível sob nevoeiro |
| `NotSelectable` | Não selecionável |
| `NonCollideable` | Não colide |
| `NoBloodOnDeath` | Sem sangue na morte |
| `Immoveable` | Imóvel |
| `DestroyUnderBuilding` | Destruído se construir em cima |
| `VisibleUnderFogOnlyAfterSeen` | Visível no fog só depois de visto |
| `NoIdleActions` | Sem ações de idle |
| `NoHPBar` | Sem barra de HP |
| `Projectile` | É um projétil |
| `EmbellishmentClass` | Classe de embelezamento |
| `DoNotCreateUnitGroupAutomatically` | Não cria grupo automático |
| `DoNotDieAtZeroHitpoints` | Não morre com 0 HP |
| `NotPlayerPlaceable` | Não colocável pelo jogador |
| `NotSearchable` | Não pesquisável |
| `StartOnNoUpdate` | Inicia sem update |
| `RMCanRotate` | Pode rotacionar no RMS |
| `AdjustPositionOnTerrainCollision` | Ajusta posição em colisão |
| `DestroyProjectile` | Destroi projétil |

---

## Tipos de Movimento (MovementType)

| Valor | Tipo |
|-------|------|
| `land` | Terrestre |
| `air` | Aérea |
| `water` | Aquática |
| `amphibious` | Anfíbia |
| `fly` | Voo (diferente de air?) |

---

## Tipos de Unidade (UnitType / NatureClass)

| Tipo | Descrição |
|------|-----------|
| `Unit` | Unidade padrão |
| `Building` | Edifício |
| `Hero` | Herói |
| `Titan` | Titã |
| `Nature` | Natureza (Gaia) |
| `Projectile` | Projétil |
| `Embellishment` | Decoração |

---

## Recursos (ResourceType)

| ID | Nome |
|----|------|
| 0 | Food |
| 1 | Wood |
| 2 | Gold |
| 3 | Favor |
| 4 | Population (pseudo) |

---

## Culturas (AllowedCulture)

| ID | Cultura |
|----|---------|
| 0 | Greek |
| 1 | Egyptian |
| 2 | Norse |
| 3 | Atlantean |
| 4 | Chinese (Retold) |

---

## Idades (AllowedAge)

| ID | Idade |
|----|-------|
| 1 | Archaic |
| 2 | Classical |
| 3 | Heroic |
| 4 | Mythic |
| 5 | Titan (EE/Retold) |

---

## Exemplos Práticos

### Villager Grego (dbid ~ 167, displaynameid 18794)
```xml
<unit>
  <dbid>167</dbid>
  <displaynameid>18794</displaynameid>  <!-- "Villager" -->
  <editornameid>18794</editornameid>
  <icon>Villager Icon 64</icon>
  <portraiticon>Villager Portrait</portraiticon>
  <initialhitpoints>50</initialhitpoints>
  <maxhitpoints>50</maxhitpoints>
  <los>12</los>
  <maxvelocity>4.8</maxvelocity>
  <movementtype>land</movementtype>
  <cost>
    <resourcetype>Food</resourcetype>
    <value1>50</value1>
  </cost>
  <trainpoints>25</trainpoints>
  <populationcount>1</populationcount>
  <allowedculture>0</allowedculture>  <!-- Greek -->
  <carrycapacity>10</carrycapacity>
  <unitaitype>Villager</unitaitype>
  <flag>LogicalTypeVillagersAttack</flag>
  <flag>LogicalTypeHandUnitsAttack</flag>
  <flag>LogicalTypeCanBeHealed</flag>
  ...
</unit>
```

### Hoplite (dbid ~ 497, displaynameid ~ 18556)
```xml
<unit>
  <dbid>497</dbid>
  <displaynameid>18556</displaynameid>  <!-- "Hoplite" -->
  <initialhitpoints>110</initialhitpoints>
  <maxhitpoints>110</maxhitpoints>
  <maxvelocity>4.0</maxvelocity>
  <cost>
    <resourcetype>Food</resourcetype>
    <value1>55</value1>
    <resourcetype>Gold</resourcetype>
    <value1>15</value1>
  </cost>
  <trainpoints>22</trainpoints>
  <populationcount>1</populationcount>
  <armor>
    <type>Hack</type>
    <value1>0.31</value1>  <!-- 31% hack armor -->
    <percentflag>1</percentflag>
  </armor>
  <armor>
    <type>Pierce</type>
    <value1>0.10</value1>
    <percentflag>1</percentflag>
  </armor>
  <flag>LogicalTypeRangedUnitsAttack</flag>
  <flag>LogicalTypeHandUnitsAttack</flag>
  ...
</unit>
```

---

## Armadura (Armor Array)

Cada entrada de armor:
```
<armor>
  <damagetype>Hack|Pierce|Crush|...|</damagetype>
  <value1>0.31</value1>        <!-- valor (0-1 = %, >1 = absoluto?) -->
  <percentflag>1</percentflag>  <!-- 1 = porcentagem, 0 = absoluto -->
</armor>
```

**Damage Types conhecidos:** Hack, Pierce, Crush, Fire, Lightning, Magic, Poison, ... (ver tech tree)

---

## Custo (Cost Array)

```
<cost>
  <resourcetype>Food</resourcetype>
  <value1>50</value1>
  <value2>0</value2>
  <type>0</type>
</cost>
```

---

## Ações (Action Array)

Ações conhecidas: `Move`, `Attack`, `Build`, `Gather`, `Repair`, `Heal`, `Convert`, `Research`, `Train`, `Transform`, `CastGodPower`, `Garrison`, `Ungarrison`, `Patrol`, `Stop`, `Delete`.

Cada action tem `param` sub-estrutura com parâmetros específicos.

---

## Parser Reference (Python)

Ver `scripts/inspecionar_protox.py` — parser completo para JSON.

### Uso rápido:
```bash
python inspecionar_protox.py /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 --output protox.json
python inspecionar_protox.py /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 --unit Villager --json
python inspecionar_protox.py /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 --culture Greek --type unit --csv
```

---

## Armadilhas Conhecidas

1. **Não é XML padrão** — não use `xml.etree` ou `lxml` direto. Precisa de parser tokenizado.
2. **UTF-16LE** — sempre decode com `'utf-16le'`.
3. **Header custom** — 8 bytes antes do zlib (`l33t` + version).
4. **Dbids não são sequenciais** — há gaps; use dbid como chave, não índice.
5. **DisplayNameID ≠ EditorNameID** — às vezes diferem; use displaynameid para UI.
6. **AllowedCulture** — unidades compartilhadas têm múltiplas entradas? Verificar.
7. **Techs referenciam protos** — `tech` array contém dbids de techs que modificam a unidade.
8. **Flags são strings** — armazenadas como array de strings no campo `flag`.
9. **Cost pode ter múltiplas entradas** — Food + Wood + Gold + Favor.
10. **Retold adiciona campos** — Chinese civ (4), Titan age (5), novos damage types.

---

## Referências Externas

- **AOMEd Source** — parser C# de referência
- **AoM Heaven Modding Wiki** — documentação comunitária
- **protox.xsd** — schema não oficial (community)
- **bar_extractor tools** — para extrair protox de .bar se necessário

---

## Dados Reais — Inspeção de `/sdcard/aom/data/`

Os dados abaixo foram extraídos automaticamente dos arquivos reais de data, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais da pasta `data/`

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `data/` | 20 |

### Arquivos Binários de Data Encontrados

| Arquivo | Tipo | Tamanho (bytes) |
|---------|------|-----------------|
| `protox.Voobly Balance Patch 6.0.6.0.1` | protox_binario | Veja relatório JSON |
| `techtreex.Voobly Balance Patch 6.0.6.0.1` | techtreex_binario | Veja relatório JSON |
| `uimain.xmb` | xmb_binario | Veja relatório JSON |

### Arquivos de Terreno/Lighting (.lgt)

| Arquivo | Tipo |
|---------|------|
| `alfheim.lgt` | light_terrain |
| `anatolia.lgt` | light_terrain |
| `dawn.lgt` | light_terrain |
| `default.lgt` | light_terrain |
| `dusk.lgt` | light_terrain |
| `eclipse.lgt` | light_terrain |
| `erebus.lgt` | light_terrain |
| `fimbulwinter.lgt` | light_terrain |
| `ghost lake.lgt` | light_terrain |
| `night.lgt` | light_terrain |
| `olympus.lgt` | light_terrain |

### Arquivos de Campanha (.cpn / .cpx)

| Arquivo | Tipo |
|---------|------|
| `learn to play.cpn` | Campaign (.cpn) |
| `main campaign.cpn` | Campaign (.cpn) |
| `xpack campaign.cpx` | Campaign binário (.cpx) |

### Arquivos Gerais (.bar)

| Arquivo | Tipo |
|---------|------|
| `data.bar` | Archive (assets gerais) |
| `data2.bar` | Archive (assets expandidos) |
| `prwordlist.xml` | Word list (XML) |

### Como Extrair e Inspecionar Protox

```bash
# Extrair protox do arquivo binário
python scripts/inspecionar_protox.py "/sdcard/aom/data/protox.Voobly Balance Patch 6.0.6.0.1" \
  --output /sdcard/aom/mod_work/protox.json --format json

# Listar unidades por cultura
python scripts/inspecionar_protox.py "/sdcard/aom/data/protox.Voobly Balance Patch 6.0.6.0.1" \
  --culture Greek --type unit --csv

# Buscar unidade específica
python scripts/inspecionar_protox.py "/sdcard/aom/data/protox.Voobly Balance Patch 6.0.6.0.1" \
  --unit Villager --json

# Ver todas as unidades de uma cultura
python scripts/inspecionar_protox.py "/sdcard/aom/data/protox.Voobly Balance Patch 6.0.6.0.1" \
  --culture 0 --type unit --summary
```

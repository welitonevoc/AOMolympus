# Tech Tree System (techtreex) — Age of Mythology

**Arquivo fonte:** `/sdcard/aom/data/techtreex.Voobly Balance Patch 6.0.6.0.1` (binário, mesmo formato ES XML do protox)
**Formato:** ES XML (Header 'l33t' + zlib + UTF-16LE schema + binary data)

---

## Estrutura do Arquivo

Idêntica ao protox:
```
[Header 8 bytes: 'l33t' + version]
[Zlib compressed ES XML]
  -> Schema (UTF-16LE text): TechType fields + type codes
  -> Data (binary): Tech records com class_id, flags, field values
```

---

## Schema Principal (Campos de Tech)

Extraído do formato (similar ao protox, mas para tecnologias):

| Campo | Type Code | Tipo | Descrição |
|-------|-----------|------|-----------|
| `dbid` | 0x0D | int | ID único da tech |
| `displaynameid` | 0x04 | string | String ID no languagedll |
| `editornameid` | 0x0B | int | Nome no editor |
| `icon` | 0x10 | struct | Ícone da tech |
| `cost` | 0x0E | array | Custo (resource type, value1, value2, type) |
| `prereqs` | 0x0E | array | Techs pré-requisito (dbids) |
| `age` | 0x0C | int | Idade (1=Archaic, 2=Classical, 3=Heroic, 4=Mythic, 5=Titan) |
| `culture` | 0x0C | int | Cultura (0=Greek, 1=Egyptian, 2=Norse, 3=Atlantean, 4=Chinese) |
| `god` | 0x0B | int | Major God necessário (ou -1 para todas) |
| `effects` | 0x0F | array | Efeitos da tech (ModifyProtounit, EnableUnit, etc.) |
| `researchpoints` | 0x0C | float | Pontos de pesquisa (tempo = researchpoints / workrate) |
| `researchworkrate` | 0x0C | float | Taxa de pesquisa base |
| `status` | 0x05 | byte | Status (0=unavailable, 1=available, 2=researched) |
| `rollovertextid` | 0x14 | int | Tooltip description |
| `buttonpos` | 0x07 | struct | Posição no painel (row, column, page) |
| `flag` | 0x06 | array | Flags (GodPower, AutoResearch, etc.) |

---

## Tipos de Efeito (Effect Types)

Cada tech tem array `effects` com estruturas:
```
<effect>
  <type>ModifyProtounit|EnableUnit|DisableUnit|ResearchTech|...</type>
  <target>dbid da unidade/tech alvo</target>
  <value1>float</value1>
  <value2>float</value2>
  <value3>float</value3>
  <param>string</param>
</effect>
```

### Effect Types Conhecidos

| Tipo | Descrição | Parâmetros |
|------|-----------|------------|
| `ModifyProtounit` | Modifica stat de unidade | target=unit dbid, value1=field_id, value2=new_value, value3=operation (0=set, 1=add, 2=multiply) |
| `EnableUnit` | Habilita unidade | target=unit dbid |
| `DisableUnit` | Desabilita unidade | target=unit dbid |
| `ResearchTech` | Pesquisa tech automaticamente | target=tech dbid |
| `UnlockGodPower` | Desbloqueia God Power | target=godpower dbid |
| `ModifyGodPower` | Modifica God Power | target=godpower dbid, value1=cooldown, value2=cost |
| `GrantResource` | Concede recursos | value1=resource_type, value2=amount |
| `SetTechStatus` | Define status de tech | target=tech dbid, value1=status |

### Field IDs para ModifyProtounit (comuns)

| Field ID | Campo | Exemplo |
|----------|-------|---------|
| 1 | `maxhitpoints` | HP máximo |
| 2 | `initialhitpoints` | HP inicial |
| 3 | `maxvelocity` | Velocidade |
| 4 | `attack` (Hack) | Ataque corpo a corpo |
| 5 | `attack` (Pierce) | Ataque à distância |
| 6 | `attack` (Crush) | Ataque esmagamento |
| 7 | `armor` (Hack) | Armadura corte |
| 8 | `armor` (Pierce) | Armadura perfuração |
| 9 | `armor` (Crush) | Armadura esmagamento |
| 10 | `los` | Line of Sight |
| 11 | `trainpoints` | Tempo de treino |
| 12 | `cost` (Food) | Custo comida |
| 13 | `cost` (Wood) | Custo madeira |
| 14 | `cost` (Gold) | Custo ouro |
| 15 | `cost` (Favor) | Custo favor |
| 16 | `populationcount` | População |
| 17 | `buildlimit` | Limite de construção |
| 18 | `range` | Alcance |
| 19 | `rechargetime` | Recarga |
| 20 | `projectile` | Projétil |

---

## Árvores por Civilização (Resumo)

### Greek (Culture 0)
**Major Gods:** Zeus, Poseidon, Hades
**Ages:** Archaic → Classical → Heroic → Mythic → Titan

**Techs Únicas por God:**
- **Zeus:** Lightning Bolt (GP), Athenian Units, Heroic Renewal
- **Poseidon:** Lure (GP), Hippikon, Tidal Wave
- **Hades:** Sentinels (GP), Shades, Vaults of Erebus

### Egyptian (Culture 1)
**Major Gods:** Ra, Isis, Set
**Ages:** Archaic → Classical → Heroic → Mythic → Titan

**Techs Únicas por God:**
- **Ra:** Solar Flare (GP), Empowered Priests, Divine Intervention
- **Isis:** Prosperity (GP), Monument Builders, Guardian XP
- **Set:** Vision (GP), Animals of Set, Speed of the Gods

### Norse (Culture 2)
**Major Gods:** Odin, Thor, Loki
**Ages:** Archaic → Classical → Heroic → Mythic → Titan

**Techs Únicas por God:**
- **Odin:** Great Hunt (GP), Raven Scouts, Lone Wanderer
- **Thor:** Dwarven Mine (GP), Armory Techs, Pig Stickers
- **Loki:** Spy (GP), Hersir, Trickster

### Atlantean (Culture 3)
**Major Gods:** Kronos, Gaia, Ouranos
**Ages:** Archaic → Classical → Heroic → Mythic → Titan

**Techs Únicas por God:**
- **Kronos:** Time Shift (GP), Deconstruction, Focus
- **Gaia:** Gaia Forest (GP), Gaia's Blessing, Nature's Bounty
- **Ouranos:** Sky Passages (GP), Oracle, Heavenly Light

### Chinese (Culture 4) — Retold Only
**Major Gods:** Fu Xi, Nu Wa, Shennong
**Ages:** Archaic → Classical → Heroic → Mythic → Titan

---

## Exemplo Prático: Tech "Hoplite Upgrade" (Greek)

```xml
<tech>
  <dbid>1234</dbid>
  <displaynameid>19556</displaynameid>  <!-- "Hoplite Upgrade" -->
  <editornameid>19556</editornameid>
  <icon>Hoplite Upgrade Icon 64</icon>
  <cost>
    <resourcetype>Food</resourcetype>
    <value1>100</value1>
    <resourcetype>Gold</resourcetype>
    <value1>50</value1>
  </cost>
  <prereqs>
    <tech>1230</tech>  <!-- Classical Age -->
    <tech>1231</tech>  <!-- Armory -->
  </prereqs>
  <age>3</age>  <!-- Heroic -->
  <culture>0</culture>  <!-- Greek -->
  <god>-1</god>  <!-- All Greek gods -->
  <researchpoints>60</researchpoints>
  <effects>
    <effect>
      <type>ModifyProtounit</type>
      <target>497</target>  <!-- Hoplite dbid -->
      <value1>1</value1>    <!-- maxhitpoints -->
      <value2>30</value2>   <!-- +30 HP -->
      <value3>1</value3>    <!-- operation: add -->
    </effect>
    <effect>
      <type>ModifyProtounit</type>
      <target>497</target>
      <value1>4</value1>    <!-- hack attack -->
      <value2>3</value2>    <!-- +3 attack -->
      <value3>1</value3>
    </effect>
  </effects>
</tech>
```

---

## Parser Reference

Ver `scripts/inspecionar_techtree.py` (similar ao protox parser).

### Uso:
```bash
python inspecionar_techtree.py /sdcard/aom/data/techtreex.Voobly\ Balance\ Patch\ 6.0.6.0.1 --output techtree.json
python inspecionar_techtree.py ... --culture Greek --age Heroic --json
```

---

## Armadilhas Conhecidas

1. **Mesmo formato ES XML do protox** — mesmas limitações do parser
2. **Field IDs do ModifyProtounit** — não documentados oficialmente; descobertos por engenharia reversa
3. **Techs de God Power** — têm `flag` com `GodPower` e `effects` com `UnlockGodPower`
4. **Auto-research techs** — `flag` com `AutoResearch`, pesquisadas automaticamente na idade
5. **Retold adiciona** — Chinese culture (4), Titan age (5), novas techs
6. **Voobly Balance Patch** — altera custos, efeitos, pré-reqs; diff contra vanilla necessário
7. **Prereqs podem ser OR/AND** — formato suporta lógica complexa; parser simples assume AND

---

## Workflow de Modding Tech Tree

1. **Extrair:** `python inspecionar_techtree.py techtreex --output base.json`
2. **Editar JSON:** modificar custos, efeitos, pré-reqs
3. **Validar:** `python validar_techtree.py mod.json --schema`
4. **Repack:** Ferramenta externa (AOMEd) para gerar binário
5. **Testar:** No jogo, verificar se tech aparece, pesquisa, aplica efeitos

---

## Referências Externas

- **AOMEd Tech Tree Editor** — Editor visual para techtreex
- **AoM Heaven Tech Tree Wiki** — Documentação comunitária
- **techtreex.xsd** — Schema não oficial
- **ES XML Spec** — Formato binário (community reverse-engineered)

---

## Dados Reais — Inspeção de `/sdcard/aom/data/`

Os dados abaixo foram extraídos automaticamente dos arquivos reais de data, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais da pasta `data/`

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `data/` | 20 |

### Arquivos de Tech Tree Encontrados

| Arquivo | Tipo | Tamanho (bytes) |
|---------|------|-----------------|
| `techtreex.Voobly Balance Patch 6.0.6.0.1` | techtreex_binario | Veja relatório JSON |

### Como Extrair e Inspecionar Tech Tree

```bash
# Extrair techtreex do arquivo binário
python scripts/inspecionar_techtree.py "/sdcard/aom/data/techtreex.Voobly Balance Patch 6.0.6.0.1" \
  --output /sdcard/aom/mod_work/techtree.json --format json

# Filtrar por cultura
python scripts/inspecionar_techtree.py "/sdcard/aom/data/techtreex.Voobly Balance Patch 6.0.6.0.1" \
  --culture Greek --age Heroic --json

# Filtrar por idade
python scripts/inspecionar_techtree.py "/sdcard/aom/data/techtreex.Voobly Balance Patch 6.0.6.0.1" \
  --age 3 --summary

# Listar todas as techs de uma cultura
python scripts/inspecionar_techtree.py "/sdcard/aom/data/techtreex.Voobly Balance Patch 6.0.6.0.1" \
  --culture 0 --csv
```

### Diferenças entre Voobly Patch e Vanilla

O arquivo `techtreex.Voobly Balance Patch 6.0.6.0.1` pode ter:
- Custos de recursos alterados
- Efeitos de ModifyProtounit ajustados
- Pré-requisitos modificados
- Novas techs adicionadas (Retold/Voobly)

Para diff contra vanilla, mantenha cópia do arquivo original antes de modificar.

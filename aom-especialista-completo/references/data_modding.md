# Data Modding Workflow — Age of Mythology

Guia completo para extrair, editar, testar e empacotar mods de dados (protox, techtree, triggers, RMS, IA, models).

---

## Ferramentas Necessárias

| Ferramenta | Função | Onde Conseguir |
|------------|--------|----------------|
| **Python 3.10+** | Scripts de extração/validação | Termux / Linux |
| **AOMEd** | Editor visual protox/techtree/triggers/RMS/IA | AoM Heaven / ModDB |
| **Trigger Editor (In-Game)** | Criação visual de triggers | EE/Retold built-in |
| **RMS Editor (In-Game)** | Criação visual de mapas | EE/Retold built-in |
| **Granny Viewer** | Inspecionar .gr2/.grn/.lng | RAD Game Tools (legacy) |
| **Blender + Granny Addon** | Import/export modelos | Community GitHub |
| **languagedll Editor** | Editar textos (displaynameid) | Community |
| **7-Zip / unzip** | Extrair .bar | Qualquer OS |

---

## Estrutura de Dados do Jogo

```
/sdcard/aom/ (EE + Voobly Patch)
├── data/
│   ├── protox.Voobly Balance Patch 6.0.6.0.1      # Units/Buildings stats
│   ├── techtreex.Voobly Balance Patch 6.0.6.0.1   # Technologies
│   ├── data.bar / data2.bar                        # Assets gerais (UI, etc.)
│   ├── *.lgt (lighting), *.cpn (campaign), *.cpx
├── trigger/ / trigger2/                            # Conditions/Effects XML + XS
├── rm/ / rm2/                                      # Random Map Scripts (.xs + .xml)
├── ai/ / ai2/                                      # AI Scripts (.xs) + Personalidades (.xml)
├── god powers/                                     # godpowers.bar / godpowers2.bar
├── models/ / models2/                              # Modelos .bar + animações .lng
├── scenario/                                       # Campanhas .bar
├── history/ / history2/                            # Cinemáticas, diálogos
└── anim/ / avi/ / sound/ / textures/ / fonts/      # Mídia
```

---

## Dados Reais — Inspeção de `/sdcard/aom/data/` e Extração de `.bar`

Os dados abaixo foram extraídos automaticamente dos arquivos reais de `/sdcard/aom/data/` usando `scripts/inspecionar_tudo.py` e `scripts/extrair_bar_universal.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md` e `bar_extraido_REAL_relatorio.json/.md`.

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `data/` | 20 |
| Total de arquivos `.bar` | 2 (`data.bar`, `data2.bar`) |
| Total de arquivos ES XML dentro de `.bar` | 251 |
| Total de nomes de propriedade ES XML | 278.847 |
| Total de valores numéricos ES XML | 68.641 |
| Total de valores string ES XML | 78.636 |

### Arquivos ES XML Extraídos de `data.bar` (121 arquivos)

| Arquivo | Tamanho | Propriedades | Valores Numéricos | Valores String |
|---------|---------|--------------|-------------------|----------------|
| `obstructionradiusx.xml` | 1,84 MB | 30.544 | 8.092 | 2.095 |
| `prereqsnotmetrollover.xml` | 484 KB | 10.246 | 2.960 | 1.603 |
| `tilebackgroundhoriz_14.xml` | — | 4.957 | 1.453 | 3.830 |
| `repetition-ok.xml` | — | 4.084 | 384 | 36 |
| `tilebackgroundhoriz_9.xml` | — | 3.857 | 1.199 | 3.048 |
| `tilebackgroundhoriz_21.xml` | — | 3.043 | 896 | 2.344 |
| `blockmoderendering.xml` | — | 2.944 | 73 | 3.120 |
| `tilebackground.xml` | — | 1.696 | 402 | 1.843 |
| `formattextusedatareplace.xml` | — | 1.543 | 406 | 1.360 |
| `tilebackgroundhoriz_17.xml` | — | 706 | 138 | 707 |
| `allowmultiplebindings.xml` | — | 665 | 12 | 628 |
| `tilebackgroundhoriz_10.xml` | — | 593 | 100 | 434 |
| `tilebackgroundhoriz_19.xml` | — | 570 | 194 | 490 |
| `tilebackgroundhoriz_2.xml` | — | 561 | 131 | 420 |
| `tilebackgroundhoriz_20.xml` | — | 549 | 170 | 490 |
| ... e mais 106 arquivos | | | | |

#### Estrutura do Protox (`obstructionradiusx.xml`)

O arquivo `obstructionradiusx.xml` contém o protox completo com **30.544 propriedades** e **8.092 valores numéricos**. Estrutura de cada entrada de unidade:

| Propriedade | Tipo | Descrição |
|-------------|------|-----------|
| `proto` | string | Nome do prototype |
| `unit` | string | Nome da unidade |
| `dbid` | int32 | ID único da unidade |
| `displaynameid` | string | ID de exibição no idioma |
| `icon` | string | Nome do ícone |
| `initialhitpoints` | float32 | HP inicial |
| `maxhitpoints` | float32 | HP máximo |
| `los` | float32 | Line of Sight (visão) |
| `portraiticon` | string | Ícone do retrato |
| `obstructionradiusx` | float32 | Raio de obstrução X |
| `obstructionradiusz` | float32 | Raio de obstrução Z |
| `maxvelocity` | float32 | Velocidade máxima |
| `movementtype` | int32 | Tipo de movimento |
| `turnrate` | float32 | Taxa de rotação |
| `bountyfactor` | float32 | Fator de recompensa |
| `minimapcolor` | int32 | Cor no minimapa |
| `heightbob` | float32 | Altura de bob |
| `unittype` | string | Tipo de unidade |
| `flag` | string | Flags da unidade |
| `action` | string | Ação padrão |
| `param` | array | Parâmetros da ação |
| `deadreplacement` | string | Unidade ao morrer |
| `initialunitaistance` | float32 | Distância inicial |
| `ballisticsplashproto` | string | Protótipo de salpicão balístico |
| `lifespan` | float32 | Tempo de vida |
| `decay` | float32 | Taxa de decaimento |
| `trainpoints` | int32 | Pontos de treino |
| `soundvariant` | int32 | Variante de som |
| `buildingworkrate` | float32 | Taxa de construção |
| `allowedheightvariance` | float32 | Variância de altura permitida |
| `editornameid` | string | ID de nome no editor |
| `idletimeout` | float32 | Timeout de idle |
| `unitaitype` | string | Tipo de unidade (Villager/Military/Hero) |
| `buildpoints` | int32 | Pontos de construção |
| `resourcedecay` | float32 | Decaimento de recurso |
| `resourcesubtype` | string | Subtipo de recurso |
| `armor` | float32 | Armadura |
| `rollovertextid` | string | ID do texto do mouse-over |
| `ballisticimpactproto` | string | Protótipo de impacto balístico |
| `creationfadetime` | float32 | Tempo de fade de criação |
| `bounty` | float32 | Recompensa ao morrer |
| `projectileprotounit` | string | Protótipo de projétil |
| `tech` | array | Techs que afetam esta unidade |
| `wanderdistance` | float32 | Distância de vagar |
| `maxcontained` | int32 | Máximo contido (garrison) |
| `contain` | array | O que pode conter |
| `initialresource` | float32 | Recurso inicial |
| `texturepainttype` | string | Tipo de textura de pintura |
| `texturepaintsubtype` | string | Subtipo de textura de pintura |
| `formationcategory` | string | Categoria de formação |

**Exemplo de valores numéricos:**
- HP inicial: 20.0, 10.0, 6.0, 12.0, 18.0, etc.
- Velocidade: 5.0, 5.6, 6.0, 7.0, 8.0, etc.
- Linha de visão: 13.0, 14.0, 15.0, 16.0, 17.0, etc.
- IDs de unidade: 167, 497, 10850, 10852, etc.

#### Estrutura de Dados do Tech Tree (`prereqsnotmetrollover.xml`)

O arquivo `prereqsnotmetrollover.xml` contém o tech tree completo com **10.246 propriedades** e **2.960 valores numéricos**. Estrutura de cada entrada de tech:

| Propriedade | Tipo | Descrição |
|-------------|------|-----------|
| `techtree` | string | Nome do tech tree |
| `tech` | string | Nome da tecnologia |
| `dbid` | int32 | ID único da tecnologia |
| `displaynameid` | string | ID de exibição |
| `researchpoints` | float32 | Pontos de pesquisa |
| `status` | byte | Status da tech |
| `delay` | float32 | Delay de pesquisa |
| `flag` | array | Flags da tech |
| `effects` | array | Efeitos da tech |
| `effect` | object | Efeito individual |
| `target` | string | Alvo do efeito |
| `icon` | string | Ícone da tech |
| `cost` | array | Custo da tech |
| `rollovertextid` | string | ID do texto do mouse-over |
| `buttonpos` | array | Posição no botão (row, column, page) |
| `prereqs` | ref/dbid | Tech pré-requisito |
| `specificage` | string | Idade específica |
| `culture` | int32 | Cultura (0=Gregos, 1=Egípcios, 2=Nordicos, 3=Atlantes, 4=Chineses) |
| `culturename` | string | Nome da cultura |
| `techstatus` | int32 | Status da tech |
| `civilization` | string | Civilização |
| `civname` | string | Nome da civilização |
| `typecount` | int32 | Contagem de tipos |
| `exclude` | array | Techs excluídas |
| `pattern` | string | Padrão de aplicação |
| `offset` | int32 | Deslocamento |

**Exemplo de valores numéricos:**
- Custos de tech: comida, madeira, ouro, favor com valores variados
- Pré-requisitos: cadeia de dependências entre techs
- IDs de tech: 64, 65, 66, etc.

#### Outros Arquivos ES XML Importantes de `data.bar`

| Arquivo | Propriedades | Conteúdo Principal |
|---------|--------------|-------------------|
| `combatcomparison.xml` | 7 | Comparação de combate: combatcomparison, techlevel, tech, level |
| `UI_Army_Banner_Villager.xml` | 16 | Banners de exército: armybanners, banner, proto, type, AbstractVillager, AbstractInfantry, AbstractArcher, LogicalTypeCavalryAndScout, MythUnit, AbstractSiegeWeapon, Huntable, Ship, Hero, AbstractCart, AbstractTradeUnit, Building |
| `ForestFloorPalm.xml` | 31 | Florestas: foresttypes, forest, protounit, name, iconname, floor, ui\\GForest64, ForestFloorOak, ui\\EForest64, ForestFloorPalm, Palm, ui\\NForest64, ForestFloorPine, Pine, ForestFloorPineSnow, ForestFloorOak |
| `SkySunset.xml` | 6 | Céus: skies, sky, SkyBlue, SkySunset, SkyStormy, SkyWinter |
| `This_is_a_villager.xml` | 8 | Descrições de unidades: icondataset, icondata, icon, techname, position |
| `commandpanel.xml` | — | Painel de comando: layout, gadget, name, type, size1024, background, bevel, closebutton, gadaiprompt |

---

### Arquivos ES XML Extraídos de `data2.bar` (130 arquivos)

| Arquivo | Tamanho | Propriedades | Valores Numéricos | Valores String |
|---------|---------|--------------|-------------------|----------------|
| `obstructionradiusx_2.xml` | — | 45.009 | 10.709 | 2.975 |
| `obstructionradiusx_1.xml` | — | 45.003 | 10.700 | 2.969 |
| `obstructionradiusx.xml` | — | 30.516 | 8.094 | 2.095 |
| `prereqsnotmetrollover_2.xml` | — | 13.992 | 4.035 | 2.266 |
| `prereqsnotmetrollover_1.xml` | — | 13.894 | 4.015 | 2.246 |
| `prereqsnotmetrollover.xml` | — | 10.249 | 2.963 | 1.605 |
| `tilebackgroundhoriz_17.xml` | — | 6.050 | 1.663 | 4.568 |
| `tilebackgroundhoriz_28.xml` | — | 5.079 | 1.482 | 3.900 |
| `blockmoderendering.xml` | — | 3.951 | 96 | 4.253 |
| `tilebackgroundhoriz_11.xml` | — | 3.841 | 1.201 | 3.031 |
| `tilebackgroundhoriz_24.xml` | — | 3.066 | 908 | 2.365 |
| `formattextusedatareplace.xml` | — | 1.703 | 451 | 1.464 |
| `tilebackground.xml` | — | 1.699 | 402 | 1.845 |
| `tilebackgroundhoriz_4.xml` | — | 816 | 185 | 462 |
| `allowmultiplebindings.xml` | — | 789 | 12 | 749 |
| ... e mais 115 arquivos | | | | |

#### Exemplos de Valores Extraídos

**Protox (obstructionradiusx.xml):**
- Unidades: aldeão, hoplite, toxotes, hippikon, hetairoi, etc.
- HP inicial: 20.0, 10.0, 6.0, 12.0, 18.0, etc.
- Velocidade: 5.0, 5.6, 6.0, 7.0, 8.0, etc.
- Linha de visão: 13.0, 14.0, 15.0, 16.0, 17.0, etc.
- IDs de unidade: 167, 497, 10850, 10852, etc.

**Tech Tree (prereqsnotmetrollover.xml):**
- Eras: Age 1 (Archaic), Age 2 (Classical), Age 3 (Heroic), Age 4 (Mythic), Age 5 (Titan)
- Culturas: Greek (0), Egyptian (1), Norse (2), Atlantean (3), Chinese (4)
- Techs: Settlement Level 1, Medium Archers, Heavy Archers, Throwing Axeman, etc.
- Custos: comida, madeira, ouro, favor com valores variados
- Pré-requisitos: cadeia de dependências entre techs

#### Modelos de Unidade por Classe

| Classe | Unidades | Propriedades Principais |
|--------|----------|------------------------|
| `AbstractVillager` | Aldeão | trainpoints, buildpoints, maxhitpoints, maxvelocity, los |
| `AbstractInfantry` | Hoplite, Toxotes | maxhitpoints, maxvelocity, los, attack, armor, damage |
| `AbstractArcher` | Arqueiros | maxhitpoints, maxvelocity, los, attack, range, armor |
| `AbstractCavalry` | Cavalaria | maxhitpoints, maxvelocity, los, attack, armor |
| `AbstractSiegeWeapon` | Cerco | maxhitpoints, maxvelocity, los, attack, armor, popcost |
| `MythUnit` | Mitológicas | maxhitpoints, maxvelocity, los, attack, armor, favorcost |
| `Hero` | Heróis | maxhitpoints, maxvelocity, los, attack, armor, bountyfactor |

---

### Como Extrair e Analisar os Arquivos ES XML

```bash
# Extrair todos os arquivos de um .bar
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/data.bar ./saida_data/
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/data2.bar ./saida_data2/

# Analisar um arquivo ES XML específico
python3 scripts/analisar_es_xml_final_v2.py ./saida_data/obstructionradiusx.xml

# Analisar todos os arquivos de uma pasta
python3 scripts/analisar_es_xml_final_v2.py ./saida_data/ --output relatorio.json --markdown relatorio.md

# Extrair apenas strings legíveis
python3 scripts/extrair_strings_es_xml.py ./saida_data/ --output strings.json
```

#### Exemplo de Conteúdo Real Extraído

**`data.bar` — `data.bar` — armybanners.xml (ES XML UTF-16LE):**
```
X1\x05\x00\x00XR\x04\x00\x00\x00\x07\x00\x00\x00\x02\x00\x00\x00\x0b\x00\x00\x00a\x00r\x00m\x00y\x00b\x00a\x00n\x00n\x00e\x00r\x00s\x00\x06\x00\x00\x00b\x00a\x00n\x00n\x00e\x00r\x00\x02\x00\x00\x00\x05\x00\x00\x00p\x00r\x00o\x00t\x00o\x00\x04\x00\x00\x00t\x00y\x00p\x00e...
```

**`data.bar` — `obstructionradiusx.xml` (protox de unidades — ES XML UTF-16LE):**
Propriedades incluem `proto`, `unit`, `dbid`, `displaynameid`, `icon`, `initialhitpoints`, `maxhitpoints`, `los`, `portraiticon`, `obstructionradiusx`, `obstructionradiusz`, `maxvelocity`, `movementtype`, `turnrate`, `bountyfactor`, `minimapcolor`, `heightbob`, `unittype`, `flag`, `action`, `param`, `deadreplacement`, `initialunitaistance`, `ballisticsplashproto`, `lifespan`, `decay`, `trainpoints`, `soundvariant`, `buildingworkrate`, `allowedheightvariance`, `editornameid`, `idletimeout`, `unitaitype`, `buildpoints`, `resourcedecay`, `resourcesubtype`, `armor`, `rollovertextid`, `ballisticimpactproto`, `creationfadetime`, `bounty`, `projectileprotounit`, `tech`, `wanderdistance`, `maxcontained`, `contain`, `initialresource`, `texturepainttype`, `texturepaintsubtype`, `formationcategory`

**`data2.bar` — `prereqsnotmetrollover.xml` (tech tree — ES XML UTF-16LE):**
Propriedades incluem `techtree`, `tech`, `dbid`, `displaynameid`, `researchpoints`, `status`, `delay`, `flag`, `effects`, `effect`, `target`, `icon`, `cost`, `rollovertextid`, `buttonpos`, `prereqs`, `specificage`, `culture`, `culturename`, `techstatus`, `civilization`, `civname`, `prereqsnotmetrollovertextid`, `typecount`, `exclude`, `pattern`, `offset`, `version`, `name`, `type`, `amount`, `subtype`, `resource`, `relativity`, `action`, `unittype`, `damagetype`, `resourcetype`, `row`, `column`, `proto`, `culture`, `newname`, `component`, `stat`, `unit`, `count`, `state`, `operator`, `all`, `generator`, `speed`, `radius`, `quantity`, `minradius`, `mute`

**`gamesettings.bar` — `gamesettings.cfg`:**
```
// This file contains config definitions that will be run by everyone.
// Add things here if they should affect all users by default.
// noPregameRecording
// useESOnline
// esoprovider="dotnet"
// esoconfigurl="http://esdev/developer.xml"
// allMPConnectionTypes
```

### Arquivos ES XML Extraídos de `scenarios2.bar` (30 arquivos)

Os 30 arquivos ES XML de `scenarios2.bar` contêm dados de cenários do jogo com builds antigas do Age of Mythology (The Titans). Cada arquivo representa um snapshot de build do jogo com dados de cenários, objetos, triggers e configurações de mapa.

| Arquivo | Tamanho | Propriedades | Valores Numéricos | Valores String |
|---------|---------|--------------|-------------------|----------------|
| `Apr_16_2003_17_38_32__Game_Build_1_0_0_0_.xml` | 160 KB | 1.918 | 227 | 1.560 |
| `Apr_16_2003_17_38_32__Game_Build_1_0_0_0__1.xml` | 218 KB | 2.191 | 516 | 1.442 |
| `Apr_16_2003_17_38_32__Game_Build_1_0_0_0__2.xml` | 157 KB | 1.925 | 141 | 1.450 |
| `Apr_16_2003_17_38_32__Game_Build_1_0_0_0__3.xml` | 169 KB | 1.846 | 283 | 1.392 |
| `Apr_16_2003_17_38_32__Game_Build_1_0_0_0__4.xml` | 109 KB | 1.235 | 121 | 1.458 |
| ... e mais 25 arquivos | | | | |

**Total:** 30 arquivos, 28.909 nomes de propriedade, 55.031 valores numéricos, 132.761 valores string.

**Propriedades encontradas:**
- `G[U+5301][U+344D]` — Gerador de objetos do jogo
- `a[U+FFFF][U+FFFF][U+0100]` — Atributos de objetos
- `t[U+000B]`, `t[U+000D]`, `t[U+000C]`, `e[U+000C]` — Tipos de elementos
- `false` — Flags booleanos
- `1`, `2` — Contadores e flags
- Vetores: `vector(x,y,z)` — Posições e direções no mapa
- Nomes de objetos do jogo

**Exemplo de conteúdo:**
```
aomxp.exe 04.2003.04.1600.0417R (none)
Apr 16 2003 17:38:32 (Game Build 1.0.0.0)
vector(-4.038571,75.572708,-5.061412), vector(0.500000,-0.707107,0.500000), vector(0.500000,0.707107,0.500000), vector(0.707107,0.000000,-0.707107)
```

---

### Arquivos ES XML Extraídos de `ppdata.bar` (33 arquivos)

Os 33 arquivos ES XML de `ppdata.bar` contêm dados de jogador e perfil (player profile data), incluindo localizações regionais, países, fusos horários e configurações de localidade.

| Arquivo | Tamanho | Propriedades | Valores Numéricos | Valores String |
|---------|---------|--------------|-------------------|----------------|
| `regionlabels.xml` | 182 KB | 958 | 2.163 | 426 |
| `regionlabels_1.xml` | 185 KB | 2.062 | 2.165 | 617 |
| `regionlabels_2.xml` | 187 KB | 2.057 | 2.164 | 619 |
| `regionlabels_11.xml` | 191 KB | 1.914 | 2.242 | 639 |
| `regionlabels_12.xml` | 193 KB | 2.084 | 2.242 | 673 |
| `regionlabels_13.xml` | 185 KB | 2.065 | 2.164 | 612 |
| `regionlabels_14.xml` | 181 KB | 1.774 | 2.242 | 603 |
| `regionlabels_15.xml` | 181 KB | 1.889 | 2.242 | 619 |
| `regionlabels_16.xml` | 185 KB | 2.084 | 2.164 | 594 |
| `regionlabels_17.xml` | 184 KB | 2.091 | 2.163 | 587 |
| `x-schema_CountryInfoSchema_xsd.xml` | 32 KB | 245 | 0 | 0 |
| ... e mais 22 arquivos | | | | |

**Total:** 33 arquivos, 58.927 nomes de propriedade, 67.782 valores numéricos, 18.733 valores string.

**Propriedades encontradas:**
- `localeinfo`, `lcids`, `lcid`, `regionlabels`, `regionlabel`, `postallabels`, `postallabel`, `timezonedefs`, `timezoneinfo`, `description`, `abbrev`, `countries`, `country`, `name`, `regions`, `region`, `timezones`, `timezone`, `iso`, `lcid`

**Valores numéricos (LCIDs):**
- 1025, 3082, 1031, 1033, 1040, 1046, 2070, 1045, 1054, 1055, 1029, 1030, 1049, 1051, 1060, etc. (IDs de locale para diferentes países e regiões)

**Valores string:**
- Nomes de países e regiões em múltiplos idiomas: `Andorra, Andorra`, `Dubai, Emirados Árabes Unidos`, `Kabul, Afeganistão`, `Antígua, Antígua e Barbuda`, `Anguilla, Anguilla`, `China (Simplificado)`, `Chinês (Simplificado)`, `Português (Brasil)`, `Português (Portugal)`, etc.
- Nomes de fusos horários: `Universal Time`, etc.

**Exemplo de conteúdo do schema:**
```
countryinfo
  country
    dbid (ref/dbid)
    regionlabel
    postallabel
    phonecode
    iso
    x-schema:CountryInfoSchema.xsd
    AF, AL, DZ, AS, AD, AO, AI, AQ, AG, AR, AM, AW, ...
```

---

### Arquivos Extraídos de `gamesettings.bar` e `gamesettings2.bar` (2 arquivos .cfg)

Os dois arquivos `.bar` contêm arquivos de configuração de texto do jogo (`game.cfg`). Não são ES XML, mas arquivos de texto puro.

| Arquivo | Tamanho | Conteúdo |
|---------|---------|----------|
| `gamesettings.bar` | 9 KB | `gamesettings.cfg` (9.391 bytes) |
| `gamesettings2.bar` | 10 KB | `gamesettings2.cfg` (10.759 bytes) |

**Conteúdo do `gamesettings.cfg`:**
```
// This file contains config definitions that will be run by everyone.
// Add things here if they should affect all users by default.
// noPregameRecording
// useESOnline
// esoprovider="dotnet"
// esoconfigurl="http://esdev/developer.xml"
// allMPConnectionTypes

//Footprint controls.
-footprints

// IMPORTANT STUFF!! BEWARE OF KILLER MONKEY PACKS IF YOU CHANGE THIS!!!
hackPregameBackground "iansbigideer"
untiledPregameBackground

//DCP/PDB Changes 08/29/00
MPScenario

// jce 8/27/2000 -- make some default settings for resolution/3d device
primary
xres=1024
copyUpDirectory="u:\\RTS3Logs"
```

**Configurações principais:**
- `noPregameRecording` — Desativa gravação de pré-jogo
- `useESOnline` — Habilita conexão online
- `esoprovider="dotnet"` — Provedor ES
- `esoconfigurl="http://esdev/developer.xml"` — URL de configuração ES
- `allMPConnectionTypes` — Todos os tipos de conexão multiplayer
- `-footprints` — Desativa pegadas no mapa
- `hackPregameBackground "iansbigideer"` — Fundo de pré-jogo
- `untiledPregameBackground` — Fundo sem telas
- `MPScenario` — Cenário multijogador
- `primary` — Configuração primária
- `xres=1024` — Resolução horizontal 1024
- `copyUpDirectory="u:\\RTS3Logs"` — Diretório de logs

---


---

## Scripts Necessários para Trabalhar com `.bar` e ES XML

| Script | Função | Uso |
|--------|--------|-----|
| `extrair_bar_universal.py` | Extrai QUALQUER .bar (todos os 18 formatos) | `python extrair_bar_universal.py arquivo.bar pasta_saida/` |
| `detectar_xs_em_bar.py` | Detecta .xs/.xml dentro de .bar | `python detectar_xs_em_bar.py arquivo.bar` |
| `analisar_es_xml_final_v2.py` | Analisa ES XML: propriedades, valores | `python analisar_es_xml_final_v2.py arquivo.xml` |
| `parser_es_xml.py` a `parser_es_xml_v4.py` | Parsers ES XML progressivos | `python parser_es_xml_v4.py arquivo.xml` |
| `extrair_strings_es_xml.py` | Extrai strings UTF-16LE | `python extrair_strings_es_xml.py arquivo.xml` |

---

## Scripts Necessários para Trabalhar com Protox e TechTree

| Script | Função | Uso |
|--------|--------|-----|
| `inspecionar_protox.py` | Protox binário → JSON | `python inspecionar_protox.py arquivo --output protox.json` |
| `inspecionar_techtree.py` | Techtree binário → JSON | `python inspecionar_techtree.py arquivo --output techtree.json` |
| `validar_protox.py` | Valida protox JSON | `python validar_protox.py protox.json --schema` |
| `validar_techtree.py` | Valida techtreex JSON | `python validar_techtree.py techtree.json --check-refs` |
| `diff_mods.py` | Diff protox/techtree (base vs mod) | `python diff_mods.py base.json mod.json --output diff.md` |
| `auditar_balance.py` | Compara stats entre civs | `python auditar_balance.py protox.json --civ Greek` |

---

## Exemplos de Comandos Práticos

### Extrair e Analisar Protox do data.bar:

```bash
# Extrair todos os arquivos do data.bar
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/data.bar ./saida_data/

# Analisar protox (obstructionradiusx.xml)
python3 scripts/analisar_es_xml_final_v2.py ./saida_data/obstructionradiusx.xml

# Gerar relatório completo
python3 scripts/analisar_es_xml_final_v2.py ./saida_data/ --output relatorio_protox.json --markdown relatorio_protox.md
```

### Extrair e Analisar TechTree do data2.bar:

```bash
# Extrair todos os arquivos do data2.bar
python3 scripts/extrair_bar_universal.py /sdcard/aom/data/data2.bar ./saida_data2/

# Analisar tech tree (prereqsnotmetrollover.xml)
python3 scripts/analisar_es_xml_final_v2.py ./saida_data2/prereqsnotmetrollover.xml

# Gerar relatório completo
python3 scripts/analisar_es_xml_final_v2.py ./saida_data2/ --output relatorio_techtree.json --markdown relatorio_techtree.md
```

---

## Regras de Ouro para Modding de Data

1. **SEMPRE faça backup** antes de modificar qualquer arquivo .bar ou .xmb.
2. **Nunca edite arquivos .bar/binários diretamente** — sempre extraia, edite o JSON/XML e repack se necessário.
3. **dbids devem ser únicos** — nunca reutilize IDs de unidades/techs existentes.
4. **displaynameid deve existir no languagedll** — senão o jogo mostrará o ID numérico.
5. **Pré-requisitos de tech devem formar um DAG** — não crie ciclos.
6. **unitaitype deve ser válido** — Villager/Military/Hero para unidades treináveis.
7. **Não modifique arquivos .bar diretamente** — sempre use extração → edição → repack.

---

## Recursos Comunitários

| Recurso | Link | Descrição |
|---------|------|-----------|
| **AoM Heaven** | aom.heavengames.com | Wiki, fóruns, downloads |
| **ModDB AoM** | moddb.com/games/age-of-mythology | Mods, ferramentas |
| **AOMEd GitHub** | github.com/aom-modding/AOMEd | Editor open source |
| **Discord AoM Modding** | discord.gg/aommodding | Comunidade ativa |
| **RMS Scripting Guide** | aom.heavengames.com/cgi-bin/forums/display.cgi?action=ct&f=13,20770 | Tutorial RMS |
| **XS Scripting Reference** | aom.heavengames.com/cgi-bin/forums/display.cgi?action=ct&f=13,20771 | Lista funções tr/kb/rm/ai |

---

## Checklist de Release

- [ ] Backup dos originais feito
- [ ] Todas as referências (`references/*.md`) atualizadas
- [ ] Scripts validam sem erros (`python validar_*.py`)
- [ ] Testado single player (todas civs)
- [ ] Testado multiplayer (2v2, 3v3, 4v4)
- [ ] Testado campanha (se modificou cenários)
- [ ] CHANGELOG.md atualizado
- [ ] Git tag criado (`git tag vX.Y.Z`)
- [ ] Arquivos de release empacotados (.zip com instruções)
- [ ] Publicado no ModDB/Discord com screenshots

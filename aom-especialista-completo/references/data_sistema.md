# Dados do Jogo — Pastas `data/` e `data2/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos extraídos diretamente de `/sdcard/Extraido/data` e `/sdcard/Extraido/data2` no dispositivo. São os arquivos de dados binários e de texto do Age of Mythology (EE / Retold / The Titans): prototypes, tech tree, deuses, recursos, campanhas, UI, iluminação e listas de palavras.
>
> **Atenção:** Este é um documento de **consulta de dados do jogo original**. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos | Arquivos únicos (não estão na outra) |
|-------|-------------------|--------------------------------------|
| `data` | **126** | 0 (todos também estão em data2) |
| `data2` | **135** | 9 (arquivos extras da expansão) |

**Relação:** `data` é um subconjunto de `data2` (100% dos arquivos de data estão em data2). Os 9 arquivos extras de `data2` são conteúdo de expansão/campanhas.

---

## 2. Arquivos Únicos do `data2` (9 extras)

| Arquivo | Tipo | Descrição provável |
|---------|------|-------------------|
| `learn to play.xmb` | Campanha/tutorial | Tutorial inicial do jogo |
| `main campaign.xmb` | Campanha principal | Campanha principal (binário) |
| `proto101x.xmb` | Prototype | Proto alternativo/expandido (101x) |
| `protox.xmb` | Prototype | Prototypes expandidos (Titans/Retold) |
| `relics2.xmb` | Relics | Relíquias expandidas |
| `techtree101x.xmb` | Tech tree | Tech tree alternativo/expandido |
| `techtreex.xmb` | Tech tree | Tech tree expandido (Titans/Retold) |
| `test campaign.xmb` | Campanha de teste | Campanha interna de teste |
| `uiimagedialog.xmb` | UI | Diálogo de imagem da interface |
| `uistrategicmap.xmb` | UI | Mapa estratégico da interface |
| `upmpsetupfinal.xmb` | UI/Multiplayer | Setup final multiplayer (UPMP) |

> **Nota:** A diff original mostrou 11 linhas diferentes, mas após análise completa, `data2` tem 9 arquivos adicionais reais. Alguns nomes aparecem com sufixos diferentes (ex: `impsetupfinal.xmb` em data vs `upmpsetupfinal.xmb` em data2).

---

## 3. Formato dos Arquivos `.xmb` (XML Binary da Ensemble Studios)

Todos os arquivos `.xmb` em `data` e `data2` usam o mesmo formato binário ES XML da Ensemble Studios:

### 3.1. Estrutura do Arquivo

```
[Header 8 bytes]
  0-3:  Magic "l33t" (0x6C333374)
  4-7:  Versão (uint32 little-endian)
[Zlib compressed data]
  Offset 8+: stream zlib (0x78 0x9C = default compression)
[Decompressed: UTF-16LE ES XML]
  Schema section: definição de campos (nome + type code)
  Data section: registros binários (units, buildings, techs, gods, etc.)
```

### 3.2. Como Descomprimir (Python)

```python
import zlib

with open('proto.xmb', 'rb') as f:
    data = f.read()

# Verificar magic
assert data[:4] == b'l33t', "Não é um arquivo .xmb válido"

# Descomprimir a partir do byte 8
decompressed = zlib.decompress(data[8:])

# O resultado é ES XML em UTF-16LE com schema + dados binários mistos
# Strings UTF-16LE podem ser extraídas com regex
```

### 3.3. Exemplo Real — `proto.xmb`

O arquivo `proto.xmb` (132 KB) descomprime para ~1,8 MB de ES XML contendo definições de todas as unidades e edifícios do jogo. Campos extraídos incluem:

```
dbid, displaynameid, editornameid, icon, portraiticon,
initialhitpoints, maxhitpoints, los, obstructionradiusx, obstructionradiusz,
maxvelocity, movementtype, turnrate, bountyfactor, minimapcolor,
heightbob, unittype, flag, action, param, deadreplacement,
trainpoints, soundvariant, buildingworkrate, idletimeout,
unitaitype, buildpoints, armor, rollovertextid, bounty,
projectileprotounit, tech, maxcontained, contain, initialresource,
buttonpos, command, cost, buildlimit, footprint, populationcount,
allowedage, rechargetime, carrycapacity, train, allowedculture,
populationcapaddition, deathmessage, socketprotounit, cultureicon,
autoattackrange, version, name
```

**Type codes observados no protox:** 0x02 (int), 0x03 (float), 0x04 (string UTF-16LE), 0x05 (bool/byte), 0x06 (short), 0x07 (ushort), 0x08-0x1F (variantes: int, uint, long, ref, array, struct, string variants).

---

## 4. Inventário Completo de Arquivos

### 4.1. Arquivos de Texto Legível (sem descompressão)

| Arquivo | Pasta | Tamanho | Conteúdo |
|---------|-------|---------|----------|
| `moods.txt` | data | 325 bytes | Definições de humor/população por idade |
| `unitaitypes.txt` | data | 4,6 KB | Tipos de IA (Passive, Civilian, Scout, HandCombative, etc.) |

### 4.2. Arquivos `.xmb` Principais — Prototypes e Balance

| Arquivo | Pasta | Tamanho | Conteúdo |
|---------|-------|---------|----------|
| `proto.xmb` | data / data2 | 132 KB | Prototypes de unidades e edifícios (stats, custos, pop, armor) |
| `protox.xmb` | data2 | (binário) | Prototypes expandidos (Titans/Retold) |
| `proto101x.xmb` | data2 | (binário) | Proto alternativo |
| `techtree.xmb` | data / data2 | 44 KB | Tech tree (techs, efeitos, pré-requisitos) |
| `techtreex.xmb` | data2 | (binário) | Tech tree expandido (Titans/Retold) |
| `techtree101x.xmb` | data2 | (binário) | Tech tree alternativo |
| `relics.xmb` | data / data2 | 938 bytes | Relíquias |
| `relics2.xmb` | data2 | (binário) | Relíquias expandidas |
| `majorgods.xmb` | data / data2 | 1,1 KB | Deuses maiores (Zeus, Poseidon, Hades, Ra, Isis, Set, Odin, Thor, Loki, Kronos, Gaia, Ouranos) |
| `minorgods.xmb` | data / data2 | 862 bytes | Deuses menores |
| `resources.xmb` | data / data2 | 618 bytes | Tipos de recurso (Food, Wood, Gold, Favor) |

### 4.3. Arquivos `.xmb` de Campanha

| Arquivo | Pasta | Conteúdo |
|---------|-------|----------|
| `learn to play.xmb` | data2 | Tutorial |
| `main campaign.xmb` | data2 | Campanha principal |
| `test campaign.xmb` | data2 | Campanha de teste |

### 4.4. Arquivos `.xmb` de UI (Interface)

Todos os arquivos `ui*.xmb` estão em ambas as pastas. Exemplos:

| Arquivo | Descrição |
|---------|-----------|
| `uimain.xmb` | Interface principal (menus, telas) |
| `uicampaign.xmb` | Tela de campanha |
| `uicampaigneditor.xmb` | Editor de campanha |
| `uieditormenu.xmb` | Menu do editor |
| `uigodpicker.xmb` | Seleção de deus |
| `uigodbuffetdialog.xmb` | Diálogo de buff de deus |
| `uitechtree.xmb` | Árvore de tech na UI |
| `uitriggereditor.xmb` | Editor de triggers |
| `uitriggroupeditor.xmb` | Editor de grupos de trigger |
| `uixsdebugger.xmb` | Debugger XS (scripting) |
| `uiobjectives.xmb` | Objetivos |
| `uiobjectivesdialog.xmb` | Diálogo de objetivos |
| `uisounddlg.xmb` | Diálogo de som |
| `uisoundsetdlg.xmb` | Conjunto de som |
| `uioptions.xmb` | Opções |
| `uihotkeys.xmb` | Teclas de atalho |
| `uihotkeysetup.xmb` | Setup de teclas |
| `uiplayerlogin.xmb` | Login de jogador |
| `uiplayerstatusdialog.xmb` | Status de jogador |
| `uiplayerstatusdialog2.xmb` | Status de jogador 2 |
| `uipr...*` | Vários diálogos multiplayer (imp*) |
| `uiarmyedit.xmb` | Editor de exército |
| `uiarmybanner...` | Banners de exército |

### 4.5. Outros Arquivos `.xmb`

| Arquivo | Pasta | Conteúdo |
|---------|-------|----------|
| `armybanner.xmb` | data / data2 | Banner de exército |
| `buttonsets.xmb` | data / data2 | Conjuntos de botões |
| `clifftypes.xmb` | data / data2 | Tipos de penhasco |
| `combatcomparison.xmb` | data / data2 | Comparação de combate |
| `commandpanel.xmb` | data / data2 | Painel de comandos |
| `corpsedecay.xmb` | data / data2 | Decaimento de cadáveres |
| `defaultkeymap.xmb` | data / data2 | Mapeamento padrão de teclas |
| `dialogtest.xmb` | data / data2 | Teste de diálogo |
| `faketechtreecosts.xmb` | data / data2 | Custos fake de tech tree |
| `forest.xmb` | data / data2 | Floresta |
| `heronames.xmb` | data / data2 | Nomes de heróis |
| `icons.xmb` | data / data2 | Ícones |
| `lightning.xmb` | data / data2 | Relâmpago |
| `meteor.xmb` | data / data2 | Meteoro |
| `objectives.xmb` | data / data2 | Objetivos |
| `playercolors.xmb` | data / data2 | Cores de jogador |
| `predefinedchats.xmb` | data / data2 | Chats pré-definidos |
| `skies.xmb` | data / data2 | Céus |
| `unittransform.xmb` | data / data2 | Transformação de unidades |
| `waterbodies.xmb` | data / data2 | Corpos d'água |

### 4.6. Arquivos de Imagem

| Arquivo | Pasta | Formato | Descrição |
|---------|-------|---------|-----------|
| `minimapbackground.tga` | data / data2 | TGA | Fundo do minimapa |
| `terrain1.tga` | data / data2 | TGA | Textura de terreno 1 |

---

## 5. Conteúdo Detalhado dos Arquivos de Texto

### 5.1. `moods.txt`

Define parâmetros de população por idade:

```
Age 0
Population 0 10 -2
Population 1 20 8
Population 2 1000 18
```

Formato: `Population <idade> <valor_base> <modificador>`

### 5.2. `unitaitypes.txt`

Define tipos de IA e suas regras de combate/auto-ataque. Formato:

```
// Type "Nome do tipo" (usado em proto.txt)
// Attack / NoAttack — pode atacar ou não
// AutoAttack / NoAutoAttack — auto-ataque ligado ou desligado
// RespondToAttack / NoRespondToAttack — responde a ataque ou não
// NoRunAway — restringe fuga quando não pode atacar de volta
```

Tipos definidos (exemplos reais):
- `Passive` — sem ataque, sem auto-ataque, sem resposta
- `Civilian` — ataca "LogicalTypeVillagersAttack", responde "LogicalTypeVillagersRespondToAttack"
- `Scout` — ataca "LogicalTypeHandUnitsAttack"
- `HandCombative` — unidades que lutam (soldados)
- E vários outros tipos específicos

---

## 6. Campos Principais do Proto (Unidades/Edifícios)

Extraídos da descompressão de `proto.xmb`. Cada unidade/edifício tem estes campos:

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `dbid` | int | ID único (chave primária) |
| `displaynameid` | int | ID da string de exibição (languagedll) |
| `editornameid` | int | ID do nome no editor |
| `icon` | string | Arquivo de ícone |
| `portraiticon` | string | Ícone de retrato |
| `initialhitpoints` | float | HP inicial |
| `maxhitpoints` | float | HP máximo |
| `los` | float | Line of Sight (tiles) |
| `obstructionradiusx/z` | float | Raio de obstrução |
| `maxvelocity` | float | Velocidade máxima |
| `movementtype` | string | land / air / water / amphibious / fly |
| `turnrate` | float | Taxa de rotação |
| `bountyfactor` | float | Multiplicador de bounty |
| `minimapcolor` | int | Cor no minimapa |
| `unittype` | string | Unit / Building / Hero / Titan / Nature |
| `flag` | array | Flags lógicas (LogicalType*) |
| `action` | array | Ações (Move, Attack, Build, Gather, etc.) |
| `cost` | array | Custo (resourcetype, value1, value2, type) |
| `armor` | array | Armadura (type, value1, percentflag) |
| `trainpoints` | float | Pontos de treino |
| `populationcount` | int | População consumida |
| `buildlimit` | int | Limite por jogador |
| `footprint` | string | Pegada no terreno |
| `allowedage` | int | Idade mínima (1=Archaic, 5=Titan) |
| `allowedculture` | int | Cultura (0=Greek, 1=Egyptian, 2=Norse, 3=Atlantean, 4=Chinese) |
| `carrycapacity` | int | Capacidade de carga |
| `unitaitype` | int | Tipo de IA |
| `train` | array | Unidades que pode treinar |
| `tech` | array | Techs que afetam esta unidade |
| `maxcontained` | int | Max unidades em garrison |
| `contain` | array | Unidades que pode conter |
| `initialresource` | float | Recurso inicial |
| `buttonpos` | struct | Posição no painel (row, column, page) |
| `command` | array | Comandos disponíveis |
| `autoattackrange` | float | Range de auto-ataque |
| `rechargetime` | float | Tempo de recarga |

### Damage Types conhecidos:
Hack, Pierce, Crush, Fire, Lightning, Magic, Poison

### Recursos (ResourceType):
| ID | Nome |
|----|------|
| 0 | Food |
| 1 | Wood |
| 2 | Gold |
| 3 | Favor |
| 4 | Population (pseudo) |

### Culturas (AllowedCulture):
| ID | Cultura |
|----|---------|
| 0 | Greek |
| 1 | Egyptian |
| 2 | Norse |
| 3 | Atlantean |
| 4 | Chinese (Retold) |

### Idades (AllowedAge):
| ID | Idade |
|----|-------|
| 1 | Archaic |
| 2 | Classical |
| 3 | Heroic |
| 4 | Mythic |
| 5 | Titan (EE/Retold) |

---

## 7. Campos Principais do Tech Tree

Extraídos de `techtree.xmb`. Cada tech tem:

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `dbid` | int | ID único da tech |
| `displaynameid` | int | ID da string de exibição |
| `editornameid` | int | Nome no editor |
| `icon` | struct | Ícone da tech |
| `cost` | array | Custo de pesquisa |
| `prereqs` | array | Techs pré-requisito (dbids) |
| `age` | int | Idade necessária |
| `culture` | int | Cultura |
| `god` | int | Major God necessário (-1 = todos) |
| `effects` | array | Efeitos da tech |
| `researchpoints` | float | Pontos de pesquisa |
| `researchworkrate` | float | Taxa de pesquisa |
| `status` | byte | Status (0=unavailable, 1=available, 2=researched) |
| `rollovertextid` | int | Tooltip description |
| `buttonpos` | struct | Posição no painel |
| `flag` | array | Flags (GodPower, AutoResearch, etc.) |

### Effect Types conhecidos:

| Tipo | Descrição |
|------|-----------|
| `ModifyProtounit` | Modifica stat de unidade |
| `EnableUnit` | Habilita unidade |
| `DisableUnit` | Desabilita unidade |
| `ResearchTech` | Pesquisa tech automaticamente |
| `UnlockGodPower` | Desbloqueia God Power |
| `ModifyGodPower` | Modifica God Power |
| `GrantResource` | Concede recursos |
| `SetTechStatus` | Define status de tech |

---

## 8. Flags Lógicas (LogicalType*) — Conhecidas

Extraídas dos arquivos de data e usadas nos campos `flag` do proto:

| Flag | Descrição |
|------|-----------|
| `LogicalTypeVillagersAttack` | Vilagers podem atacar |
| `LogicalTypeVillagersRespondToAttack` | Vilagers respondem a ataque |
| `LogicalTypeHandUnitsAttack` | Unidades de mão podem atacar |
| `LogicalTypeScoutsRespondToAttack` | Scouts respondem a ataque |
| `LogicalTypeCanBeHealed` | Pode ser curado |
| `LogicalTypeRangedUnitsAttack` | Unidades à distância atacam |
| `LogicalTypeSuperPredatorsAutoAttack` | Super predadores auto-atacam |
| `LogicalTypeValidBoltTarget` | Alvo válido para Bolt (Zeus) |
| `LogicalTypeValidShiftingSandsTarget` | Alvo válido para Shifting Sands |
| `LogicalTypeValidTraitorsTarget` | Alvo válido para Traitor |
| `LogicalTypeTornadoAttack` | Ataque de tornado |
| `LogicalTypeFlyingUnit` | Unidade voadora |
| `LogicalTypeProjectile` | É um projétil |
| `LogicalTypeImmoveable` | Imóvel |
| `LogicalTypeNotSelectable` | Não selecionável |
| `LogicalTypeNoBloodOnDeath` | Sem sangue na morte |
| `LogicalTypeForceToGaia` | Força para Gaia |

---

## 9. Diferenças entre `data` e `data2`

| Aspecto | `data` | `data2` |
|---------|--------|---------|
| Total de arquivos | 126 | 135 |
| `proto.xmb` | Sim | Sim |
| `techtree.xmb` | Sim | Sim |
| `protox.xmb` | Não | **Sim** (expandido Titans) |
| `techtreex.xmb` | Não | **Sim** (expandido Titans) |
| `relics2.xmb` | Não | **Sim** |
| Campanhas | Não | **Sim** (learn to play, main, test) |
| `uiimagedialog.xmb` | Não | **Sim** |
| `uistrategicmap.xmb` | Não | **Sim** |
| `upmpsetupfinal.xmb` | Não | **Sim** |

> **Conclusão:** `data2` é a versão expandida com conteúdo de The Titans / Retold. Para um jogo baseado em AoM, use `data2` como base se quiser incluir titãs, atlantes e recursos expandidos.

---

## 10. Pipeline para Godot 4.x

### 10.1. Carregar `.xmb` (Proto / Tech Tree / Gods)

1. Ler header 8 bytes (`l33t` + versão)
2. Descomprimir zlib a partir do offset 8
3. Extrair strings UTF-16LE do schema e dados
4. Montar dicionário de unidades/edifícios/techs por `dbid`
5. Criar `Resource` no Godot para cada proto unit

### 10.2. Iluminação (`.lgt`)

> **Nota:** Arquivos `.lgt` não estão nas pastas `data`/`data2` do usuário (estão em `/sdcard/aom/data/`). Mantido como referência do skill original.

1. Ler valores RGB e ângulos do sol
2. Criar `DirectionalLight3D` no Godot
3. Aplicar `ambientLightColor` no `WorldEnvironment`

### 10.3. Campanhas (`.cpn`/`.cpx`)

> **Nota:** Campanhas em `.cpn`/`.cpx` não estão em `data`/`data2` do usuário (estão em `/sdcard/aom/data/`). Os arquivos `.xmb` de campanha em `data2` são versões binárias.

### 10.4. UI

1. Arquivos `ui*.xmb` contêm dados de interface binários
2. Requerem descompilador XMB para leitura/edição
3. Mapear para cenas Godot (`Control`, `Button`, `TextureRect`)

### 10.5. Filtro de Chat (`prwordlist.xml`)

> **Nota:** Não está em `data`/`data2` do usuário. Mantido como referência.

1. Importar lista de palavras para moderação de chat mobile
2. Implementar equivalências leet speak (4=A, @=A, etc.)

---

## 11. Armadilhas Conhecidas

1. **`.xmb` não é XML padrão** — não use `xml.etree` ou `lxml` direto. Precisa de parser tokenizado ES XML.
2. **UTF-16LE** — sempre decode strings com `'utf-16le'`.
3. **Header custom** — 8 bytes antes do zlib (`l33t` + version).
4. **Dbids não são sequenciais** — há gaps; use `dbid` como chave, não índice.
5. **DisplayNameID ≠ EditorNameID** — às vezes diferem; use `displaynameid` para UI.
6. **AllowedCulture** — unidades compartilhadas podem ter múltiplas entradas por cultura.
7. **Techs referenciam protos** — `tech` array contém dbids de techs que modificam a unidade.
8. **Flags são strings** — armazenadas como array de strings no campo `flag`.
9. **Cost pode ter múltiplas entradas** — Food + Wood + Gold + Favor.
10. **`data2` é superconjunto de `data`** — use `data2` para conteúdo expandido (Titans/Retold).

---

## 12. Scripts Relacionados no Skill

| Script | Função |
|--------|--------|
| `scripts/inspecionar_protox.py` | Parser completo de protox para JSON |
| `scripts/inspecionar_techtree.py` | Parser de tech tree para JSON |
| `scripts/inspecionar_tudo.py` | Inspeção geral de todos os arquivos de data |
| `scripts/extrair_bar.py` | Extração de .bar (não funciona em xmb) |
| `scripts/extrair_bar_v2.py` | Extração de .bar variante |

### Uso rápido (exemplo com caminhos reais do usuário):

```bash
# Descomprimir proto.xmb para leitura
python3 -c "
import zlib
with open('/sdcard/Extraido/data/proto.xmb','rb') as f:
    data = f.read()
print(zlib.decompress(data[8:])[:500])
"

# Listar todos os arquivos de data
ls /sdcard/Extraido/data/ | wc -l      # 126
ls /sdcard/Extraido/data2/ | wc -l     # 135
```

---

## 13. Referências Externas

- **Ensemble Studios XMB format** — Formato binário de UI e dados
- **ES XML Spec** — Formato tokenizado (community reverse-engineered)
- **AoM Heaven Modding Wiki** — Documentação comunitária de modding
- **AOMEd Source** — Parser C# de referência
- **Voobly Balance Patch** — Patches comunitários de balance

---

*Documento gerado a partir de inspeção direta de `/sdcard/Extraido/data` (126 arquivos) e `/sdcard/Extraido/data2` (135 arquivos), incluindo descompressão real de `proto.xmb` e leitura de `moods.txt` e `unitaitypes.txt`.*

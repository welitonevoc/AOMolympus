# Dados do Jogo — Pasta `data/` — Age of Mythology

**Arquivos fonte:**
- `E:\Age of Mythology\data\` — Dados de iluminação, campanhas, balance, UI e listas de palavras

---

## Estrutura da pasta

| Arquivo | Tamanho | Tipo | Descrição |
|---------|---------|------|-----------|
| `alfheim.lgt` | 222 bytes | Iluminação | Lighting set "Alfheim" |
| `anatolia.lgt` | 265 bytes | Iluminação | Lighting set "Anatolia" |
| `dawn.lgt` | 220 bytes | Iluminação | Lighting set "Dawn" |
| `default.lgt` | 297 bytes | Iluminação | Lighting set padrão |
| `dusk.lgt` | 219 bytes | Iluminação | Lighting set "Dusk" |
| `eclipse.lgt` | 223 bytes | Iluminação | Lighting set "Eclipse" |
| `erebus.lgt` | 224 bytes | Iluminação | Lighting set "Erebus" |
| `fimbulwinter.lgt` | 205 bytes | Iluminação | Lighting set "Fimbulwinter" |
| `ghost lake.lgt` | 228 bytes | Iluminação | Lighting set "Ghost Lake" |
| `night.lgt` | 219 bytes | Iluminação | Lighting set "Night" |
| `olympus.lgt` | 266 bytes | Iluminação | Lighting set "Olympus" |
| `data.bar` | 1,65 MB | Archive BAR | Dados binários do jogo base (EE) |
| `data2.bar` | 2,48 MB | Archive BAR | Dados binários da expansão (Titans/Retold) |
| `learn to play.cpn` | 2,26 KB | Campanha XML | Campanha tutorial |
| `main campaign.cpn` | 40,88 KB | Campanha XML | Campanha principal |
| `xpack campaign.cpx` | 8,87 KB | Campanha XML | Campanha da expansão (Titans) |
| `protox.Voobly Balance Patch 6.0.6.0.1` | 380 KB | Balance Patch | Balance de protótipos (Voobly) |
| `techtreex.Voobly Balance Patch 6.0.6.0.1` | 101 KB | Balance Patch | Balance de tech tree (Voobly) |
| `prwordlist.xml` | 247 KB | XML Unicode | Lista de palavras para filtro de chat |
| `uimain.xmb` | 21 KB | Binário XMB | Interface principal (UI) |

---

## Formato `.lgt` (Lighting Sets)

Arquivos de texto que definem iluminação de cenários.

### Exemplo: `default.lgt`
```
\\lighting set file

LightingSet "Default"
  suncolor 255.000000 255.000000 255.000000
  sunspecular 10.000000 40.000002 50.000001
  ambientcolor 115.00000 115.00000 115.00000
  terrainambientcolor 180.000009 180.00000 180.00000
  suninclination 38.00000
  sunrotation 243.00000
```

### Exemplo: `olympus.lgt` (com comentários de alteração)
```
LightingSet "Olympus"
  suncolor 255 214 62
  \\ was 255 220 38
  sunspecular 255.000000 107.000000 20.000001
  \\ was 120 70 20
  ambientcolor 125 149 140
  terrainambientcolor 196 203 255
  suninclination 53
  sunrotation 180
```

### Campos suportados

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `suncolor` | RGB | Cor da luz solar |
| `sunspecular` | RGB | Especular do sol |
| `ambientcolor` | RGB | Luz ambiente |
| `terrainambientcolor` | RGB | Luz ambiente do terreno |
| `suninclination` | float | Inclinação do sol (graus) |
| `sunrotation` | float | Rotação do sol (graus) |

---

## Formato `.cpn` / `.cpx` (Campanhas)

Arquivos XML que definem campanhas, cenários e backgrounds.

### Estrutura XML
```xml
<?xml version = "1.0" encoding = "UTF-8"?>
<campaign name = "$$20622$$LearN 2 Play Loz0r" version = "1" nextcampaign = "Main Campaign">
  <BackgroundSet name = "Atlantis">
    <Image pos = "1">ui\campmap_atlantis1</Image>
    <!-- ... mais imagens ... -->
  </BackgroundSet>
  <Scenario dispName = "$$11726$$Age of Mythology" filename = "spc\cinematics\cineintr" BackgroundSet = "Greece">$$20657$$Brief introduction cinematic with narration.</Scenario>
  <Scenario dispName = "$$20619$$Hunt for a Killer" filename = "spc\aomsp01" BackgroundSet = "Atlantis">$$20658$$Learn to select units and issue commands.</Scenario>
</campaign>
```

### Atributos principais

| Elemento | Atributo | Descrição |
|----------|----------|-----------|
| `<campaign>` | `name` | Nome da campanha (com ID de string `$$XXXX$$`) |
| `<campaign>` | `version` | Versão da campanha |
| `<campaign>` | `nextcampaign` | Próxima campanha na sequência |
| `<BackgroundSet>` | `name` | Nome do conjunto de backgrounds |
| `<Image>` | `pos` | Posição no mapa (1-12) |
| `<Image>` | `textureReplace` | Substituição de textura (opcional) |
| `<Scenario>` | `dispName` | Nome exibido (com ID de string) |
| `<Scenario>` | `filename` | Arquivo do cenário (`.scx` ou `.scn`) |
| `<Scenario>` | `BackgroundSet` | Referência ao BackgroundSet |
| `<Overlay>` | `offset` | Posição do overlay (X Y) |
| `<Overlay>` | `size` | Tamanho do overlay (W H) |

### Exemplos reais

| Arquivo | Campanha | Cenários | Expansão |
|---------|----------|----------|----------|
| `learn to play.cpn` | "LearN 2 Play Loz0r" | 3 cenários tutorial | EE |
| `main campaign.cpn` | Campanha principal | Múltiplos cenários | EE |
| `xpack campaign.cpx` | "The New Atlantis" | 12 cenários + cinemáticas | The Titans |

### BackgroundSets em `xpack campaign.cpx`
- Atlantis (12 imagens)
- Greece (12 imagens)
- Egypt (12 imagens)
- Norselands (12 imagens)

---

## Arquivos `.bar` (Data Archive)

| Arquivo | Tamanho | Conteúdo |
|---------|---------|----------|
| `data.bar` | 1,65 MB | Dados base do jogo (EE) — não tem header `BAR\0`, contém dados binários embebidos |
| `data2.bar` | 2,48 MB | Dados da expansão (Titans/Retold) — mesmo formato |

**Nota:** Ambos são arquivos binários compactados. O script `scripts/extrair_bar.py` espera header `BAR\0`, que não está presente nesses arquivos específicos. Eles usam um formato variante do BAR da Ensemble Studios.

Para extrair esses arquivos, use o script dedicado:
```bash
python scripts/extrair_bar_v2.py data.bar pasta_saida/
python scripts/extrair_bar_v2.py data2.bar pasta_saida2/
```

O `extrair_bar_v2.py` suporta o formato variante detectado:
- Índice localizado no FINAL do arquivo (não no início)
- Cada entrada: `[nome]\0 [offset:4LE] [tamanho_comprimido:4LE] [tamanho_descomprimido:4LE] [flags:6 bytes]`
- No offset apontado: mini-header de 8 bytes (`l33t` + 4 bytes) seguido de dados zlib (`78 9C`)

---

## Balance Patches (Voobly)

| Arquivo | Tamanho | Descrição |
|---------|---------|-----------|
| `protox.Voobly Balance Patch 6.0.6.0.1` | 380 KB | Balance de unidades/edifícios (protox) |
| `techtreex.Voobly Balance Patch 6.0.6.0.1` | 101 KB | Balance de tech tree |

**Uso:** Estes arquivos alteram custos, stats e pré-requisitos de unidades e tecnologias. São referências importantes para modding de balance.

---

## `prwordlist.xml` (Filtro de Chat)

Arquivo XML Unicode (UTF-16) que define palavras filtradas no chat do jogo.

### Estrutura
```xml
<root>
  <options>
    <equivalences>
      <char id="A">
        <equiv>4</equiv>
        <equiv>@</equiv>
        <!-- ... mais equivalências ... -->
      </char>
      <!-- ... mais chars ... -->
    </equivalences>
    <word-breaks>
      <char>*</char>
      <char>+</char>
      <!-- ... mais chars de quebra ... -->
    </word-breaks>
  </options>
  <words>
    <word id="SNOPP" match-type="whole" repetition-ok="yes" locale="10">
      <context type="nick" action="kill" />
      <context type="room" action="kill" />
      <!-- ... mais contextos ... -->
    </word>
    <!-- ... mais palavras ... -->
  </words>
</root>
```

### Elementos principais

| Elemento | Atributo | Descrição |
|----------|----------|-----------|
| `<char>` | `id` | Caractere base para equivalência |
| `<equiv>` | — | Caractere equivalente (leet speak) |
| `<word>` | `id` | Palavra filtrada |
| `<word>` | `match-type` | `whole` ou `substring` |
| `<word>` | `repetition-ok` | `yes`/`no` |
| `<word>` | `locale` | ID de localidade |
| `<context>` | `type` | `nick`, `room`, `topic`, `message` |
| `<context>` | `action` | `kill` (bloquear) |

### Palavras de exemplo encontradas
- `SNOPP`, `SKIT`, `SKLAVIN`, `SLAVE`, `SVARTSKALE`, `SVARTING`...

---

## `uimain.xmb` (Interface Principal)

Arquivo binário no formato XMB (XML Binary) da Ensemble Studios. Contém dados da interface principal do jogo (menus, telas, botões). Não é legível como texto puro — requer descompilador XMB.

---

## Pipeline para Godot 4.x

### Iluminação (`.lgt`)
1. Ler valores RGB e ângulos do sol
2. Criar `DirectionalLight3D` no Godot com cor e direção correspondentes
3. Aplicar `ambientLightColor` no `WorldEnvironment`
4. Mapear `suninclination` + `sunrotation` para rotação da luz direcional

### Campanhas (`.cpn`/`.cpx`)
1. Ler XML para extrair cenários, backgrounds e overlays
2. Criar cenas de mapa de campanha no Godot com `TextureRect` para cada imagem de background
3. Mapear `filename` para cenas de cenário (`.tscn` Godot)
4. Usar IDs `$$XXXX$$` como chaves de tradução (i18n)

### Balance (`.Voobly`)
1. Importar valores de `protox` e `techtreex` para dados de unidade/edifício do Godot
2. Usar como referência para ajustar custos, HP, ataque, população, etc.

### Filtro de chat (`prwordlist.xml`)
1. Importar lista de palavras para sistema de moderação de chat mobile
2. Implementar equivalências leet speak (4=A, @=A, etc.)
3. Aplicar contextos (nick, room, message) com ação `kill`

---

## Armadilhas Conhecidas

1. **`.lgt` são arquivos de texto simples** — fácil de parser, mas valores RGB podem estar em inteiros (0-255) ou floats (0-1)
2. **`.bar` não têm header `BAR\0`** — `extrair_bar.py` não funciona diretamente nesses arquivos
3. **`uimain.xmb` é binário** — requer ferramenta XMB para leitura/edição
4. **`prwordlist.xml` é UTF-16** — não é UTF-8 puro; requer decodificação correta
5. **IDs de string `$$XXXX$$`** — referenciam tabela de strings do jogo (`.lng` ou similar), não são texto direto

---

## Referências

- **Ensemble Studios BAR format** — Formato de archive de dados
- **XMB (XML Binary)** — Formato de UI da Ensemble Studios
- **Voobly Balance Patch** — Patches comunitários de balance para AoM
- **Godot WorldEnvironment** — Configuração de iluminação 3D
- **Godot ResourceLoader** — Carregamento de XML e dados de campanha

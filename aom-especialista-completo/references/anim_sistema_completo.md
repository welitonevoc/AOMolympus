# Animações (_anim.txt) — Sistema Completo do Age of Mythology

> **Contexto:** Este documento descreve em detalhe como funcionam os arquivos de animação `_anim.txt` do Age of Mythology (EE / Retold / The Titans), extraídos diretamente de `/sdcard/Extraido/anim` e `/sdcard/Extraido/anim2`. Serve como referência conceitual para quem está criando um jogo baseado em AoM e quer reproduzir o mesmo sistema de animação por partes, seleção por idade/tech e eventos temporais.
>
> **Atenção:** Este é um documento de **consulta de dados do jogo original**. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Visão Geral do Sistema

O sistema de animação do Age of Mythology não armazena animações prontas em `_anim.txt`. Em vez disso, cada arquivo `_anim.txt` é uma **definição de logística de animação** que responde a quatro perguntas:

| Pergunta | Resposta no arquivo |
|----------|---------------------|
| Quais partes compõem esta unidade? | Blocos `define Nome { ... }` |
| Qual animação tocar em cada estado? | Blocos `anim Nome { ... }` |
| Qual versão do visual usar por idade/tech? | `SetSelector` com `TechLogic` |
| Quando disparar sons, passos e golpes? | Diretivas `tag` dentro de `version` |

O motor do jogo lê o `_anim.txt` associado à unidade no momento do spawn. Para cada estado (Idle, Walk, Attack, Death...), ele resolve qual animação Granny (`.gr2`/`.grn`) tocar, quais partes conectar (ex: lança na mão direita, escudo no braço esquerdo, cabeça no topo) e em que instante disparar eventos de áudio/animação.

---

## 2. Estrutura de um Arquivo `_anim.txt`

Um arquivo típico segue esta ordem:

```
//==============================================================================
// NomeDoArquivo_anim.txt
//==============================================================================

import OutroArquivo_anim.txt
import DefinesCompartilhados_anim.txt

//==============================================================================
define NomeDaParte
{
   SetSelector
   {
      TechLogic Idade1/Idade2/Idade3
      set hotspot
      {
         version
         {
            Visual Caminho NomeDaVersao
            connect Parte hotspot
            tag Evento 0.00 true
         }
      }
   }
}

//==============================================================================
anim NomeDaAnimacao
{
   SetSelector
   {
      [CinematicLogic | ContainLogic]
      SetSelector
      {
         TechLogic Idade1/Idade2
         set hotspot
         {
            version
            {
               VisualGranny NomeDaAnimacaoGranny
               tag Attack 0.49 true
               tag GenericSound 0.40 true
               connect Parte hotspot
               ReplaceTexture A/B
            }
         }
      }
   }
}
```

### 2.1. `import`

Carrega defines de partes de outro arquivo `_anim.txt`, permitindo reutilização de escudos, armas, cabeças e efeitos entre várias unidades.

Exemplo:
```
import Greek_Large_Shield_anim.txt
import spear_defines_anim.txt
```

### 2.2. `define Nome { ... }`

Define uma **parte/hotspot reutilizável** da unidade. Cada `define` representa um componente visual montável.

Estrutura:
```
define Head
{
   SetSelector
   {
      TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
      set hotspot
      {
         version
         {
            Visual Infantry G Hoplite Head Standard
         }
      }
      set hotspot
      {
         version
         {
            Visual Infantry G Hoplite Head Copper
         }
      }
   }
}
```

- `TechLogic`: lista de idades/techs válidas para esta versão do visual. Separado por `/`.
- `set hotspot { version { Visual ... } }`: aplica um visual específico a um ponto de conexão.
- `Visual Caminho Nome`: referência a um modelo/textura do jogo (ex: `Infantry G Hoplite Head Standard`).
- `VisualGranny Nome`: referência direta a uma animação Granny 3D (`.gr2`).

### 2.3. `anim Nome { ... }`

Define uma animação específica (estado da unidade). Cada estado do jogo tem seu próprio bloco `anim`.

Estados comuns:
- `Idle` — parado
- `Walk` / `run` — movimento
- `Attack` — ataque
- `Death` — morte
- `Flail` — morte violenta / desmaio
- `Bored` — animação de tédio (espera prolongada)
- `Recover` — recuperação após ataque
- `Gore` — morte com sangue (versões específicas)
- `Cinematic` — apenas para cenas
- `Gather`, `Build`, `Repair`, etc. — ações de trabalho

Exemplo simplificado:
```
anim Attack
{
   SetSelector
   {
      CinematicLogic
      SetSelector
      {
         TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
         set hotspot
         {
            version
            {
               Visual Infantry G Hoplite_AttackA
               tag Attack 0.49 true
               tag GenericSound 0.40 true
               connect RightHand Spear hotspot
               connect LeftForearm LargeGreekShield hotspot
               Connect TopOfHead Head hotspot
            }
            version
            {
               Visual Infantry G Hoplite_AttackB
               tag Attack 0.61 true
               tag GenericSound 0.40 true
            }
         }
      }
   }
}
```

### 2.4. `SetSelector` e Lógica Aninhada

`SetSelector` é um bloco de seleção lógica. Pode ser aninhado. O motor avalia os seletores de fora para dentro até encontrar um que corresponda ao estado atual da unidade (idade, tech, cinemático, etc.).

Tipos de lógica:
- `CinematicLogic` — marca que a animação é usada apenas em cenas cinemáticas
- `ContainLogic` — lógica de contenção / alternativa de visual
- `TechLogic a/b/c` — filtra por idade ou tecnologia pesquisada

Exemplo de aninhamento:
```
SetSelector
{
   CinematicLogic
   SetSelector
   {
      TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
      set hotspot { ... }
   }
}
```

### 2.5. `set hotspot { version { ... } }`

Aplica uma versão de visual a um ponto de conexão (hotspot) do modelo. Dentro de `version` ficam os comandos de visual, conexão e eventos.

### 2.6. `Visual` vs `VisualGranny`

| Comando | O que referencia | Uso |
|---------|-----------------|-----|
| `Visual Caminho Nome` | Modelo estático / textura / parte do corpo | Cabeça, escudo, lança, textura de idade |
| `VisualGranny Nome` | Animação Granny 3D (`.gr2` / `.grn`) | Animação completa do corpo ou parte |

### 2.7. `connect Parte hotspot`

Conecta uma parte definida a um hotspot do modelo principal. Isso monta a unidade dinamicamente.

Exemplos reais encontrados nos arquivos:
- `connect RightHand Spear hotspot` — lança na mão direita
- `connect LeftForearm LargeGreekShield hotspot` — escudo no antebraço esquerdo
- `Connect TopOfHead Head hotspot` — cabeça no topo da cabeça
- `connect FRONTABDOMEN heroglow hotspot` — efeito de brilho no abdômen frontal (herói)

### 2.8. `ReplaceTexture A/B`

Substitui uma textura por outra. Usado para variações de idade (Copper, Bronze, Iron) sem trocar o modelo inteiro.

Exemplo:
```
ReplaceTexture Infantry G Hoplite Standard/Infantry G Hoplite Copper
```

### 2.9. `tag Evento Tempo true`

Marca um evento temporalmente dentro da animação. O tempo é um valor de 0.00 a 1.00 (normalizado à duração da animação).

Tags comuns:
| Tag | Significado | Exemplo real |
|-----|-------------|--------------|
| `tag Attack X true` | Instante do golpe / impacto | `tag Attack 0.49 true`, `tag Attack 0.61 true`, `tag Attack 0.52 true` |
| `tag FootstepLeft X true` | Passo esquerdo | `tag FootstepLeft 0.00 true` |
| `tag FootstepRight X true` | Passo direito | `tag FootstepRight 0.50 true` |
| `tag GenericSound X true` | Som genérico da animação | `tag GenericSound 0.40 true` |
| `tag SpecificSoundSet Nome` | Conjunto de som específico | `tag SpecificSoundSet MaleDeath`, `tag SpecificSoundSet SwordSwing` |

Exemplo real (Ajax death):
```
tag Attack 0.47 true
tag SpecificSoundSet SwordSwing
```

Exemplo real (hoplite attack):
```
tag Attack 0.49 true
tag GenericSound 0.40 true
```

---

## 3. Fluxo de Execução Completo (Passo a Passo)

Quando o jogo precisa animar uma unidade, ele segue este fluxo:

### Passo 1: Carregamento do Arquivo
O motor carrega o `_anim.txt` associado ao tipo de unidade (ex: `hoplite_anim.txt` para um hoplite grego). Se houver `import`, os arquivos importados são carregados primeiro para resolver defines compartilhados.

### Passo 2: Resolução de Partes (Define)
Cada bloco `define` resolve quais modelos/texturas compõem a unidade. Exemplo: um hoplite é composto por corpo + escudo grande + lança + cabeça. Cada parte pode ter versões por idade.

### Passo 3: Seleção por Idade/Tech (TechLogic)
Para cada animação, o motor avalia `TechLogic` e escolhe a versão do visual adequada à idade do jogador:
- `none` — Idade Arcaica (sem upgrade)
- `Medium Infantry` / `Heavy Infantry` / `Champion Infantry` — idades posteriores com upgrades de infantaria
- `Copper Weapons / Bronze Weapons / Iron Weapons` — upgrades de arma

### Passo 4: Execução da Animação
Para o estado atual (ex: `Attack`), o motor toca a animação Granny referenciada (`VisualGranny` ou `Visual` com nome de animação) e aplica as conexões de partes definidas em `connect`.

### Passo 5: Eventos Temporais (tag)
Durante a reprodução da animação, nos tempos marcados por `tag`, o jogo dispara:
- Sons (`GenericSound`, `SpecificSoundSet`)
- Passos (`FootstepLeft`, `FootstepRight`)
- Golpes/impactos (`Attack`)

### Passo 6: Conexões Hierárquicas
As partes são montadas no modelo base através de `connect`. Exemplo de montagem completa de um hoplite atacando:
```
connect RightHand Spear hotspot       -> lança fixada na mão direita
connect LeftForearm LargeGreekShield hotspot  -> escudo no antebraço esquerdo
Connect TopOfHead Head hotspot        -> cabeça no topo
```

---

## 4. Exemplo Completo com Explicação Linha por Linha

### 4.1. `hoplite_anim.txt` (unidade grega básica)

```
import Greek_Large_Shield_anim.txt
import spear_defines_anim.txt

define Head
{
   SetSelector
   {
      TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
      set hotspot
      {
         version
         {
            Visual Infantry G Hoplite Head Standard
         }
      }
      set hotspot
      {
         version
         {
            Visual Infantry G Hoplite Head Copper
         }
      }
      set hotspot
      {
         version
         {
            Visual Infantry G Hoplite Head Bronze
         }
      }
      set hotspot
      {
         version
         {
            Visual Infantry G Hoplite Head Iron
         }
      }
   }
}
```

**O que faz:** Define a cabeça do hoplite com 4 versões, uma por idade/tech. Quando o jogador está na Idade Arcaica (`none`), usa `Head Standard`. Após pesquisar upgrades, muda para `Copper`, `Bronze` ou `Iron`.

```
anim Bored
{
   SetSelector
   {
      CinematicLogic
      SetSelector
      {
         TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
         set hotspot
         {
            version
            {
               Visual Infantry G Hoplite_BoredA
               connect RightHand Spear hotspot
               connect LeftForearm LargeGreekShield hotspot
               Connect TopOfHead Head hotspot
            }
         }
         set hotspot
         {
            version
            {
               Visual Infantry G Hoplite_BoredA
               ReplaceTexture Infantry G Hoplite Standard/Infantry G Hoplite Copper
            }
         }
      }
   }
}
```

**O que faz:** Animação de tédio (`Bored`). Primeira versão conecta lança, escudo e cabeça. Segunda versão apenas troca a textura para Cobre (variação visual sem mudar a animação).

```
anim Attack
{
   SetSelector
   {
      SetSelector
      {
         TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
         set hotspot
         {
            version
            {
               Visual Infantry G Hoplite_AttackA
               tag Attack 0.49 true
               tag GenericSound 0.40 true
               connect RightHand Spear hotspot
               connect LeftForearm LargeGreekShield hotspot
               Connect TopOfHead Head hotspot
            }
         }
         set hotspot
         {
            version
            {
               Visual Infantry G Hoplite_AttackB
               tag Attack 0.61 true
               tag GenericSound 0.40 true
            }
         }
      }
      SetSelector
      {
         set hotspot
         {
            version
            {
               VisualGranny Hop_AttackA
               tag Attack 0.61 true
               tag GenericSound 0.40 true
            }
         }
      }
   }
}
```

**O que faz:** Animação de ataque com duas variações (A e B) por idade, mais uma animação Granny genérica (`Hop_AttackA`). Cada variação tem seu próprio tempo de golpe (`tag Attack`) e som genérico.

```
anim Death
{
   SetSelector
   {
      CinematicLogic
      SetSelector
      {
         TechLogic none/Medium Infantry/Heavy Infantry/Champion Infantry
         set hotspot
         {
            version
            {
               Visual Infantry G Hoplite_DeathA
               tag SpecificSoundSet MaleDeath
            }
         }
      }
   }
}
```

**O que faz:** Animação de morte com som específico de morte masculina (`MaleDeath`).

---

### 4.2. `ajax_anim.txt` (herói grego — exemplo complexo com efeitos)

O herói Ajax tem definições de efeito (glow, alma, luz celestial) e dezenas de animações cinemáticas nomeadas.

Partes definidas:
- `SunLight`, `GroundGlow`, `heroglow`, `soul`, `soulaurora`, `heavenlight`, `soulbirth`, `mortalDeath`, `axe`

Exemplo de `define heroglow`:
```
define heroglow
{
   set hotspot
   {
      version
      {
         Visual Ajax heroglow
      }
   }
}
```

Exemplo de animação `death` do herói (ascensão da alma):
```
anim death
{
   SetSelector
   {
      set hotspot
      {
         version
         {
            Visual Ajax_death
            tag SpecificSoundSet HeroDeath
         }
      }
      set hotspot
      {
         version
         {
            Visual soul
            connect TopOfHead soul hotspot
         }
      }
      set hotspot
      {
         version
         {
            Visual soulaurora
            connect FRONTABDOMEN soulaurora hotspot
         }
      }
      set hotspot
      {
         version
         {
            Visual heavenlight
            connect FRONTABDOMEN heavenlight hotspot
         }
      }
      set hotspot
      {
         version
         {
            Visual soulbirth
            connect FRONTABDOMEN soulbirth hotspot
         }
      }
   }
}
```

**O que faz:** Ao morrer, Ajax toca a animação de morte, solta a alma (`soul`) da cabeça, e conecta efeitos de aurora e luz celestial no abdômen frontal.

Animações cinemáticas nomeadas (exemplos reais):
- `Ajax_talk2sec`, `Ajax_cine332executeidle`, `Ajax_cine332execute`, `Ajax_cine332areyousure`, `Ajax_cine332thisisfor`, `Ajax_cine30yougofirst`, `Ajax_aomsp33gettingup`, `Ajax_aomsp33layingdown`, `Ajax_aomsp33midwesurrender`, `Ajax_aomsp35werenotgoing`

Cada uma referencia um `VisualGranny` diferente, permitindo cenas de história com falas e ações específicas.

---

## 5. Diferenças entre `anim` e `anim2`

| | anim | anim2 |
|---|------|-------|
| Total de arquivos | 876 | 1.068 |
| Arquivos exclusivos | 0 | 192 |
| anim ⊂ anim2? | — | **Sim (100% subset)** |

**O que `anim2` adiciona (192 arquivos extras):**
Conteúdo da expansão **The Titans** e campanhas:

- **Atlantes:** `archer atlantean`, `barracks atlantean`, `caravan atlantean`, `fire ship atlantean`, `fishing ship atlantean`, `siege camp atlantean`, `siege ship atlantean`, `transport ship atlantean`, `villager atlantean`, `villager atlantean hero`, `war chariot hero`, etc.
- **Titãs:** `titan atlantean`, `titan atlantean footprint`, `titan death`, `titan gaia`, `titan gate`, `titan gate dead`, `titan kronos`, `titan prometheus`, `titan bad`, etc.
- **Efeitos de deus menor:** `implode debris`, `implode lightning effect`, `implode pull effect`, `implode shockwave`, `implode sphere`, `implode sphere effect`, `vortex start`, `vortex finish`, `vortex landing`, `vortex start linked`, `vortex finish linked`, `timeshift in`, `vortex finish linked`, etc.
- **Monstros/míticas:** `behemoth`, `dryad`, `fanatic`, `heka gigantes`, `heka shockwave sfx`, `kastor`, `kastor adult`, `kastor staff`, `katapeltes`, `lancer`, `maceman`, `murmillo`, `nereid`, `oracle hero`, `phoenix`, `promethean`, `satyr`, `servant`, `stymphalian bird`, `swordsman hero`, `trident soldier`, `trident soldier hero`, etc.
- **Estátuas:** `statue chimera`, `statue cyclops`, `statue hydra`, `statue manticore`, `statue melagius`, `statue nemean lion`, `statue of automaton`, `statue of automaton base`, `statue of lightning`, `statue of loki`, `statue of major god`, `statue of melagius`, `statue of odin`, `statue of thor`, `statue pharaoh`, `statue valkyrie`, `statue lion left`, `statue lion right`.
- **Portões/estruturas:** `tartarian gate`, `tartarian gate birth`, `tartarian gate creature effect`, `tartarian gate flame`, `tartarian gate placement`, `tartarian gate spawn`, `tartarian rubble`, `temple kronos`, `temple overgrown`, `hades door`, `hades door small`, etc.
- **Árvores/ambiente:** `aspen tree`, `gaia forest tree`, `gaia forest tree burning`, `gaia pool`, `gaia forest effect`, `gaiacreepflowers`, `hesperides tree`, `tundra tree`, `tundra tree burning`, `tundra stump`, `marsh tree`, `marsh tree burning`, `marsh stump`, `walking woods marsh`, `walking woods tundra`, `volcano`, `volcano1`, `volcano debris`, etc.
- **UI:** `ui army banner furled`, `ui range indicator atlantean sfx`, `victory marker`, etc.
- **Efeitos diversos:** `spider`, `spider door`, `spider egg`, `spider warn`, `implode`, `earth`, `audrey`, `audrey water`, `audrey water base`, `audrey base`, `guardian sleeping`, `guardian sleeping xp`, `guardian xp`, `summoning tree`, `summoning tree 2`, `tremor`, etc.

---

## 6. Categorização Completa dos Arquivos

### Por tipo de entidade:

**Unidades humanas (infantaria, cavaleiros, etc.):**
`axeman`, `bowman`, `dwarf`, `hoplite`, `toxotes`, `ulfsark`, `villager`, `spearman`, `swordsman`, `murmillo`, `hypaspist`, `hetairoi`, `contarius`, `hippikon`, `cataphract`, `javelin cavalry`, `lancer`, `maceman`, `throwing axeman`, `fanatic`, `militia`, `slinger`, `archer`, `crossbowman`, `petrobolos`, `oxybeles`, `ballista`, `chieroballista`, `helepolis`, etc.

**Unidades míticas:**
`anubite`, `centaur`, `chimera`, `cyclops`, `harpy`, `medusa`, `minotaur`, `troll`, `wraith`, `hydra`, `scylla`, `nereid`, `pegasus`, `phoenix`, `satyr`, `dryad`, `lampsades`, `manticore`, `nemean lion`, `fenris wolf`, `kraken`, `leviathan`, `roc`, etc.

**Titãs e deuses:**
`titan`, `titan atlantean`, `titan kronos`, `titan gaia`, `titan prometheus`, `titan death`, `titan bad`, `arkantos`, `gargarensis`, `chiron`, `heracles`, `valkyrie`, `ragnarok`, etc.

**Heróis:**
`ajax`, `agamemnon`, `amanra`, `arkantos`, `chiron`, `odysseus`, `achilles`, `theseus`, `perseus`, `jason`, `bellerophon`, `atalanta`, `hippolyta`, `atlantis`, etc.

**Edifícios:**
`academy`, `armory`, `barracks`, `dock`, `fortress`, `granary`, `house`, `town center`, `wall`, `tower`, `temple`, `storehouse`, `stable`, `archery range`, `dock`, `lumber camp`, `mining camp`, `farm`, `market`, `palace`, `citadel`, `hill fort`, `odins tower`, `well of urd`, etc.

**Naves:**
`trireme`, `transport ship`, `war ship`, `fishing ship`, `longboat`, `knorr`, `bireme`, `catapult`, `man o war`, `ramming ship`, `siege ship`, `fire ship`, `pirate ship`, `utility ship`, etc.

**Animais:**
`bear`, `boar`, `crocodile`, `elephant`, `horse`, `lion`, `wolf`, `zebra`, `gazelle`, `deer`, `cow`, `pig`, `sheep`, `camel`, `giraffe`, `rhinoceros`, `walrus`, `whale`, `orca`, `shark`, `sea serpent`, `sea snake`, `sea turtle`, `monkey`, `hyena`, `gazelle of set`, `hippo of set`, `crocodile of set`, `ape of set`, `battle boar`, `water buffalo`, `nubian goat`, `crowned crane`, `dove`, `raven`, `seagull`, `squid`, etc.

**Efeitos / partículas / god powers:**
`lightning`, `lightning storm`, `bolt`, `meteor`, `meteorite`, `earthquake`, `tornado`, `volcano`, `vortex`, `implode`, `timeshift`, `fire`, `frost`, `curse`, `plague`, `pestilence`, `poison`, `regeneration`, `healing spring`, `increase prosperity`, `cease fire`, `citadel`, `create gold`, `dwarven tunnel`, `goatunheim`, `great hunt`, `healing spring`, etc.

**UI:**
`ui army banner *`, `ui range indicator *`, `ui hero banner`, `ui idle banner`, `ui logo`, `ui menu flare`, `ui sparkle`, `ui town bell banner`, `ui army banner furled`, etc.

**Ambiente / decoração:**
`rock`, `tree`, `pine`, `oak`, `cypress`, `palm`, `savannah tree`, `tundra tree`, `marsh tree`, `walking woods`, `berry bush`, `vegetable patch`, `flowers`, `shrub`, `bush`, `grass`, `mist`, `snow drift`, `sand drift`, `water decoration`, `waterfall`, `wave`, `ice block`, `ice sheet`, etc.

**Estruturas de cena / cinemático:**
`cinematic trees`, `cinematic rocks`, `cinematic palms`, `cinematic dead bodies`, `cinematic hero horse`, `cinematic hero mounted`, `cinematic hero on foot`, `cinematic scorch`, `cinematic wake`, `cinematic block`, `test attack dummy`, `test dummy building`, `test misc building`, `test object`, etc.

---

## 7. Checklist para Implementação em Qualquer Engine

Se você está criando um jogo baseado em AoM e quer reproduzir este sistema, verifique cada item:

- [ ] **Arquivos de definição:** Cada unidade tem um arquivo de texto que define partes e animações (equivalente a `_anim.txt`).
- [ ] **Sistema de partes (hotspots):** Você consegue conectar partes dinamicamente (ex: lança na mão direita, escudo no braço esquerdo).
- [ ] **Seleção por idade/tech:** A mesma unidade pode ter visuais diferentes conforme a idade (Copper/Bronze/Iron) via `TechLogic`.
- [ ] **Animações Granny:** Você tem animações 3D separadas (`.gr2`/`.grn` ou equivalente) referenciadas pelos arquivos de definição.
- [ ] **Eventos temporais:** Você consegue marcar instantes na animação para disparar sons, passos e golpes (`tag`).
- [ ] **Troca de textura por idade:** Você consegue trocar apenas a textura, não o modelo inteiro, para variações de idade (`ReplaceTexture`).
- [ ] **Animações cinemáticas nomeadas:** Você suporta animações de história separadas das animações de gameplay.
- [ ] **Definições compartilhadas (`import`):** Partes como escudos, armas e cabeças são reutilizáveis entre várias unidades.
- [ ] **Efeitos de herói:** Você suporta efeitos visuais conectados a partes específicas (ex: brilho no abdômen, alma saindo da cabeça).

---

## 8. Fontes e Arquivos de Referência no Skill

- `aom-especialista-completo/references/anim_sistema.md` — referência original (formato BAR)
- `aom-especialista-completo/references/modelos_animacoes.md` — modelos e animações
- `aom-especialista-completo/references/proto_sistema.md` — prototypes (.xmb)
- `aom-especialista-completo/references/godpowers_sistema.md` — poderes divinos
- `aom-especialista-completo/references/convencoes.md` — convenções de naming e IDs
- `aom-especialista-completo/scripts/extrair_bar.py` — extração de .bar
- `aom-especialista-completo/scripts/extrair_bar_universal.py` — extração universal
- `aom-especialista-completo/scripts/inspecionar_tudo.py` — inspeção geral

---

## 9. Próximos Passos Sugeridos

1. Escolha uma unidade simples (ex: `hoplite_anim.txt`) e mapeie cada bloco para o seu sistema de animação.
2. Implemente um carregador de arquivos de definição que resolva `import`, `define` e `anim`.
3. Crie um sistema de hotspots/sockets para conectar partes dinamicamente.
4. Implemente eventos de animação (`tag`) para sons e passos.
5. Teste com uma unidade de cada civilização (grega, egípcia, nórdica, atlanteana) para garantir que o sistema escala.
6. Só então comece a modificar visuais e nomes para a identidade "Age of Mythology: Olympus".

---

*Documento gerado a partir de inspeção direta de `/sdcard/Extraido/anim` (876 arquivos) e `/sdcard/Extraido/anim2` (1.068 arquivos), com leitura detalhada de `hoplite_anim.txt`, `ajax_anim.txt`, `katapeltes_anim.txt` e `spear_defines_anim.txt`.*

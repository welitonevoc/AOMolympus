# God Powers — Pastas `godpowers/` e `godpowers2/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos de poderes divinos extraídos de `/sdcard/Extraido/godpowers` e `/sdcard/Extraido/godpowers2`. São arquivos `.xmb` (XML Binary da Ensemble Studios) que definem cada god power: custo de favor, cooldown, targeting, efeito, duração, área de efeito, pré-requisitos e assets visuais.
>
> **Atenção:** Documento de consulta de dados do jogo original. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos | Formato | Conteúdo |
|-------|-------------------|---------|----------|
| `godpowers` | **44** | `.xmb` (binário ES XML) | God powers base do jogo (EE/Retold) |
| `godpowers2` | **71** | `.xmb` (binário ES XML) | God powers expandidos (The Titans + extras) |
| **Total geral** | **115** | | |

> `godpowers2` é um **superconjunto** de `godpowers`: contém todos os 44 arquivos de `godpowers` mais 27 arquivos exclusivos da expansão.

---

## 2. Diferenças entre `godpowers` e `godpowers2`

### Arquivos em `godpowers2` mas NÃO em `godpowers` (27 exclusivos):

```
audrey.xmb
bronze xp05.xmb
change caladrius.xmb
change chimera.xmb
change cyclops.xmb
change hydra.xmb
change manticore.xmb
change nemean.xmb
chaos.xmb
gaia forest spc.xmb
gaia forest.xmb
heroize.xmb
hesperides.xmb
implode.xmb
reverse time.xmb
reverse wonder.xmb
seed of gaia.xmb
spclightning storm.xmb
spiders.xmb
tartarian gate.xmb
titangate.xmb
tornado xp05.xmb
traitors.xmb
traitorsspc.xmb
tremor.xmb
volcano.xmb
vortex.xmb
```

### Arquivos comuns às duas pastas (44):
Todos os 44 arquivos de `godpowers` também existem em `godpowers2` com nomes idênticos.

### Arquivos de `godpowers` (44):
```
animal magnetism.xmb
blessing of zeus.xmb
bolt.xmb
bronze.xmb
cease fire nomad.xmb
cease fire.xmb
chicken storm.xmb
citadel.xmb
create gold.xmb
curse.xmb
dwarven tunnel.xmb
earthquake.xmb
eclipse.xmb
flaming weapons.xmb
forestfire.xmb
frost.xmb
goatunheim.xmb
great hunt.xmb
healing spring.xmb
lightning storm.xmb
locust swarm.xmb
meteor.xmb
nidhogg.xmb
pestilence.xmb
plenty.xmb
prosperity.xmb
ragnarok.xmb
rain.xmb
restoration.xmb
sandstorm.xmb
sentinel.xmb
serpents.xmb
skeleton power.xmb
snow storm.xmb
son of osiris.xmb
spcmeteor.xmb
spy.xmb
tornado.xmb
undermine.xmb
underworld passage.xmb
vision.xmb
walking berry bushes.xmb
walking woods.xmb
well of urd.xmb
```

---

## 3. Formato dos Arquivos `.xmb` (God Power)

Todos os arquivos usam o formato **ES XML binário da Ensemble Studios**:

```
[Header 8 bytes]
  0-3: Magic "l33t" (0x6C333374)
  4-7: Versão (uint32 little-endian)
[Zlib compressed data]
  Offset 8+: stream zlib (0x78 0x9C)
[Decompressed: UTF-16LE ES XML]
  Define o god power: nome, ícone, custo de favor, cooldown, targeting, efeito, etc.
```

> **Limitação:** Não foi possível descomprimir os arquivos neste ambiente (sem `zlib`/shell disponível). Os campos abaixo são baseados no conhecimento do formato AoM e devem ser confirmados descomprimindo algum arquivo com Python `zlib`.

---

## 4. Campos Típicos de um God Power (formato AoM)

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `name` | string | Nome interno do poder |
| `displaynameid` | int | ID da string de exibição (UI) |
| `icon` | string | Arquivo de ícone da UI |
| `favorcost` | int/float | Custo de favor para usar |
| `cooldown` | float | Tempo de recarga em segundos |
| `targeting` | enum | Tipo de alvo: `unit`, `building`, `ground`, `area`, `self`, `tree`, `gaia` |
| `range` | float | Alcance máximo |
| `blast radius` / `area of effect` | float | Raio de efeito em área |
| `duration` | float | Duração do efeito (se aplicável) |
| `damage type` | enum | Hack, Pierce, Crush, Fire, Lightning, Magic, Poison |
| `damage` | float | Quantidade de dano |
| `effect type` | enum | `damage`, `heal`, `transform`, `summon`, `weather`, `create`, `reveal`, `teleport`, etc. |
| `age required` | int | Idade mínima (1=Archaic...5=Titan) |
| `god required` | int | Major God necessário (-1 = todos) |
| `tech prereq` | array | Techs pré-requisito (dbids) |
| `culture` | int | Cultura (0=Greek, 1=Egyptian, 2=Norse, 3=Atlantean, 4=Chinese) |
| `particle effect` | string | Referência a partícula/efeito visual |
| `sound` | string | Som de ativação |
| `animation` | string | Animação de lançamento |

---

## 5. Categorização dos God Powers por Tipo (inferida pelos nomes)

| Categoria | Exemplos | Provável efeito |
|-----------|----------|-----------------|
| **Dano direto** | `bolt`, `meteor`, `earthquake`, `lightning storm`, `tornado`, `volcano`, `ragnarok` | Dano em área ou alvo único |
| **Meteoros / impacto** | `meteor`, `spcmeteor`, `meteorite` | Impacto de meteoro |
| **Clima / ambiente** | `rain`, `frost`, `snow storm`, `sandstorm`, `forestfire`, `eclipse`, `chaos` | Alteração de clima/terreno |
| **Cura / restauração** | `healing spring`, `restoration`, `plenty`, `prosperity` | Cura unidades/restaura edifícios |
| **Economia / recursos** | `create gold`, `plenty`, `prosperity`, `well of urd` | Geração de recursos |
| **Transformação** | `change caladrius`, `change chimera`, `change cyclops`, `change hydra`, `change manticore`, `change nemean` | Transforma unidades em míticas |
| **Invocação / portais** | `tartarian gate`, `titangate`, `walking woods`, `walking berry bushes`, `gaia forest` | Invoca unidades ou cria portais |
| **Utilidade / visão** | `vision`, `spy`, `sentinel`, `citadel`, `dwarven tunnel`, `underworld passage` | Visão, túnel, passagem |
| **Desfazer / reversão** | `reverse time`, `reverse wonder` | Reverte efeitos ou tempo |
| **Controle de multidão** | `curse`, `pestilence`, `locust swarm`, `chicken storm`, `serpents`, `spiders`, `nidhogg`, `son of osiris` | Debuffs, transformação de unidades inimigas |
| **Defesa / proteção** | `cease fire`, `shield`, `sentinel` | Protege áreas ou para combate |
| **Titanes (The Titans)** | `tartarian gate`, `titangate`, `titan`, `gaia forest`, `hesperides`, `seed of gaia` | Conteúdo da expansão Titans |

---

## 6. Sufixos e Variações

| Sufixo | Significado provável | Exemplos |
|--------|---------------------|----------|
| `spc` | Variante "special" (específica de cenário/campanha) | `spcmeteor.xmb`, `spclightning storm.xmb`, `gaia forest spc.xmb`, `traitorsspc.xmb` |
| `xp05` | Variante de expansão pack | `bronze xp05.xmb`, `tornado xp05.xmb` |
| `change <unidade>` | Transformação de unidade em mítica | `change chimera.xmb`, `change hydra.xmb` |
| `reverse ...` | Reversão/desfazer efeito | `reverse time.xmb`, `reverse wonder.xmb` |

---

## 7. Pipeline para Godot 4.x

1. **Descompressão dos `.xmb`:** Ler header `l33t`, descomprimir zlib do offset 8, parsear ES XML UTF-16LE para extrair campos do god power.
2. **Recurso Godot:** Criar `Resource` chamado `GodPowerData` com campos: `name`, `favor_cost`, `cooldown`, `targeting_type`, `range`, `aoe_radius`, `damage`, `damage_type`, `effect_type`, `particle_effect`, `sound`, `animation`, `age_required`, `god_required`, `culture`, `icon_texture`.
3. **Sistema de favor:** Implementar barras de favor por jogador (gregos geram por oração, egípcios por monumentos, nórdicos por combate, atlanteanos por favor passivo).
4. **Cooldown:** Timer por jogador para cada god power.
5. **Targeting:** Sistema de seleção de alvo (clique em unidade, clique no chão, área circular, etc.).
6. **Efeitos:** Instanciar partículas, aplicar dano, curar, transformar unidades, criar unidades, alterar clima, etc.
7. **UI:** Botões de god power no painel com ícone, custo de favor, contador de cooldown, tooltip.

---

## 8. Checklist de Implementação

- [ ] Parser de `.xmb` para extrair dados de god power
- [ ] Recurso `GodPowerData` no Godot com todos os campos
- [ ] Sistema de favor por civilização
- [ ] Cooldown por jogador e por god power
- [ ] Sistema de targeting (alvo único, área, chão, unidade)
- [ ] Efeitos de partícula e som para cada god power
- [ ] UI de botões de god power com ícone, custo, cooldown
- [ ] Integração com animações de lançamento (do sistema `_anim.txt`)

---

## 9. Referências no Skill

- `aom-especialista-completo/references/anim_sistema_completo.md` — animações de lançamento de god power
- `aom-especialista-completo/references/data_sistema.md` — prototypes que podem ser afetados por god powers
- `aom-especialista-completo/references/textures_sistema.md` — ícones e partículas de god power
- `aom-especialista-completo/templates/godpower_template.xml` — template para criar novos god powers

---

*Documento baseado na inspeção de `/sdcard/Extraido/godpowers` (44 arquivos) e `/sdcard/Extraido/godpowers2` (71 arquivos). Todos são `.xmb` binários ES XML da Ensemble Studios.*

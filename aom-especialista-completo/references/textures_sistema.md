# Texturas — Pastas `textures/` e `textures2/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos de textura extraídos diretamente de `/sdcard/Extraido/textures` e `/sdcard/Extraido/textures2`. São os arquivos de superfície visual do jogo: mapas de textura de unidades, edifícios, animais, efeitos, terreno, UI e acessórios.
>
> **Atenção:** Documento de consulta de dados do jogo original. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos | Formato principal |
|-------|-------------------|-------------------|
| `textures` | **2.873** | `.ddt` e `.bti` |
| `textures2` | **666** | `.ddt` e `.bti` |
| **Total geral** | **3.539** | |

> `textures` é a pasta base com texturas do jogo original (EE/Retold). `textures2` adiciona 666 texturas extras, principalmente da expansão **The Titans** (Atlantes, Titanes, efeitos de deus menor, etc.).

---

## 2. Formatos Detectados

| Extensão | Quantidade (textures) | Quantidade (textures2) | Formato | Descrição |
|----------|----------------------|------------------------|---------|-----------|
| `.ddt` | ~2.800 | ~640 | **DirectDraw Texture** (DDS custom da Ensemble Studios) | Textura comprimida para DirectX, usada para mapas de superfície, normais, specular, etc. |
| `.bti` | ~73 | ~26 | **Bitmap Texture Image** | Textura de bitmap, frequentemente usada para ícones, mapas de escudo, mapas de cabeça, banners, etc. |

> Ambos são formatos binários de textura. Não são legíveis como texto. Requerem conversão (ex: `.ddt` → DDS/PNG, `.bti` → PNG) para uso em motores modernos como Godot 4.x.

---

## 3. Padrão de Nomenclatura

Os arquivos seguem o padrão:

```
<categoria> <nome> <variante>.<ext>
```

ou

```
<categoria><nome>.<ext>
```

### Exemplos reais encontrados (inventário parcial de `textures`):

**Animais:**
```
animal aurochs map.ddt
animal bear map.ddt
animal boar map.ddt
animal camel map.ddt
animal caribou map.ddt
animal chicken map.ddt
animal crocodile map.ddt
animal deer map.ddt
animal elephant map.ddt
animal elk map.ddt
animal giraffe map.ddt
animal goat map.ddt
animal hawk map.ddt
animal hippo map.ddt
animal horse map.ddt
animal hyena map.ddt
animal lion map.ddt
animal monkey map.ddt
animal orca map.ddt
animal pig map.ddt
animal polar bear map.ddt
animal ram map.ddt
animal rhino map.ddt
animal shark map.ddt
animal walrus map.ddt
animal waterbuffalo map.ddt
animal whale map.ddt
animal wolf map.ddt
animal zebra map.ddt
animal flying purple hippo love.bti
animal flying purple hippo.ddt
animal flying purple love.ddt
animal flying purple rainbow.ddt
```

**Arqueiros / unidades de ataque à distância:**
```
archer e slinger map.ddt
archer g peltast map.bti
archer g peltast sheild map.bti
archer g toxotes map.ddt
archer n archer map.bti
archer n throwing axeman map.bti
archer n trollkarien map.bti
```

**Acessórios (armas, escudos, flechas, etc.):**
```
attachments a arrow map.ddt
attachments a axe map.ddt
attachments a bow bronze.ddt
attachments a bow copper.ddt
attachments a bow iron.ddt
attachments a bow map.ddt
attachments a bow standard.ddt
attachments a quiver.ddt
attachments a spear bronze.ddt
attachments a spear copper.ddt
attachments a spear iron.ddt
attachments a spear standard.ddt
attachments a sword swoosh.ddt
attachments a trident map.ddt
attachments a wheel solid.ddt
attachments a wheel spoked.ddt
attachments e axe bronze.ddt
attachments e axe copper.ddt
attachments e axe iron.ddt
attachments e axe standard.ddt
attachments e shield bronze.ddt
attachments e shield copper.ddt
attachments e shield iron.ddt
attachments e sword bronze.ddt
attachments e sword copper.ddt
attachments e sword iron.ddt
attachments e sword standard.ddt
attachments g flag blank map.bti
attachments g flag hades map.bti
attachments g flag poseidon map.bti
attachments g flag zeus map.bti
attachments g helmet map.bti
attachments g hoplite helmet map_01.bti
attachments g hoplite helmet map_02.bti
attachments g hoplite helmet map_03.bti
attachments g shield bronze.ddt
attachments g shield copper.ddt
attachments g shield iron cine.ddt
attachments g shield iron.ddt
attachments g sword bronze.ddt
attachments g sword copper.ddt
attachments g sword iron.ddt
attachments g sword standard.ddt
attachments n axe bronze.ddt
attachments n axe copper.ddt
attachments n axe iron.ddt
attachments n axe standard.ddt
attachments n flag blank map.bti
attachments n flag loki map.bti
attachments n flag odin map.bti
attachments n flag thor map.bti
attachments n shield archer bronze map.bti
attachments n shield archer copper map.bti
attachments n shield archer iron map.bti
attachments n shield bronze.ddt
attachments n shield cav copper map.bti
attachments n shield cav iron map.bti
attachments n shield infantry bronze map.bti
attachments n shield iron.ddt
attachments n sword bronze.ddt
attachments n sword copper.ddt
attachments n sword iron.ddt
attachments n sword standard.ddt
```

**Edifícios (gregos, egípcios, nórdicos):**
```
building g academy shadow.ddt
building g armory shadow.ddt
building g barracks shadow.ddt
building g dockage1 shadow.ddt
building g fortress shadow.ddt
building g fortress.ddt
building g gate shadow.ddt
building g granary shadow.ddt
building g house destructed shadow.ddt
building g housea age1 shadow.ddt
building g market shadow.ddt
building g mining camp shadow.ddt
building g siegecamp shadow.ddt
building g stable shadow.ddt
building g storehouse shadow.ddt
building g temple shadow.ddt
building g temple.ddt
building g towncenter shadow.ddt
building g towerconstruction shadow.ddt
building g wallconnector shadow.ddt
building g wallsage1.ddt
building g wallsage2.ddt
building g wallsage3.ddt
building g watchtower shadow.ddt
building g wonder.ddt
building g zeus wonder shadow.ddt
building e academy shadow.ddt
building e armory shadow age2.ddt
building e barracks shadow age2.ddt
building e dock age1 shadow.ddt
building e fortress shadow.ddt
building e gate shadow.ddt
building e granary shadow age2.ddt
building e housea shadow age1.ddt
building e market shadow age2.ddt
building e mining camp shadow.ddt
building e siege camp age2 shadow.ddt
building e stable shadow age2.ddt
building e storehouse shadow.ddt
building e temple shadow age1.ddt
building e towncenter shadow age2.ddt
building e tradedock shadow age1.ddt
building e wallconnector age2 shadow.ddt
building e walllong age2 shadow.ddt
building e wallshort age2 shadow.ddt
building n archery range shadow.ddt
building n armory shadow.ddt
building n barracks shadow.ddt
building n dock shadow.ddt
building n gateall.ddt
building n hillfort shadow.ddt
building n house a shadow.ddt
building n loki wonder shadow.ddt
building n majortemple shadow.ddt
building n market shadow.ddt
building n mining camp shadow.ddt
building n odin wonder shadow.ddt
building n settlementage1 shadow.ddt
building n shrine shadow.ddt
building n stable shadow.ddt
building n storehouse shadow.ddt
building n temple shadow.ddt
building n tower shadow.ddt
building n towncenter shadow.ddt
building n wallage4.ddt
building n wonder.ddt
```

**Sombras e construções:**
```
building construction 5x2.ddt
building construction large shadow.ddt
building construction longwalla shadow.ddt
building construction medium shadow.ddt
building construction small shadow.ddt
building construction xlarge shadow.ddt
building construction xsmall shadow.ddt
building construction.ddt
```

**Efeitos variados:**
```
blood.ddt
blackcircle.ddt
blackedgecorner.ddt
blacklshape.ddt
blackround.ddt
blue.ddt
bluesparkle.ddt
bronze.bti
buckler.bti
```

**UI / ícones:**
```
aom_logo.bti
ankh.ddt
arrow_down.ddt
arrow_up.ddt
ashbow.ddt
ashbowquiver.ddt
athenamap.ddt
```

---

## 4. Convenções de Sufixo

| Sufixo | Significado provável |
|--------|----------------------|
| `map` | Mapa de textura principal (difuso/albedo) |
| `shadow` | Mapa de sombra / oclusão |
| `head` | Textura de cabeça (para unidades com troca de visual por idade) |
| `bronze`, `copper`, `iron`, `standard` | Versão por idade do visual (Idade do Cobre/Bronze/Ferro/Standard) |
| `low` | Versão LOD (baixa resolução/distância) |
| `corpse bodya` / `corpse skeletona` | Textura de cadáver (corpo/esqueleto) |
| `cape` | Textura de capa |
| `shield` | Textura de escudo |
| `sword`, `axe`, `bow`, `spear`, `trident` | Textura de arma |
| `quiver` | Textura de aljava |
| `helmet` | Textura de elmo/capacete |
| `flag` | Bandeira/facção |
| `wonder` | Maravilha |
| `shadow` | Sombra projetada |

---

## 5. Organização por Civilização

O prefixo após o espaço indica a civilização:

| Prefixo | Civilização |
|---------|-------------|
| `g` | Greek (Gregos) |
| `e` | Egyptian (Egípcios) |
| `n` | Norse (Nórdicos) |
| `a` | Atlantean (Atlantes — presente em textures2) |
| `x` | XML/generico (efeitos compartilhados) |

Exemplos:
- `archer g toxotes` — arqueiro grego (toxotes)
- `archer e slinger` — atirador de funda egípcio
- `archer n throwing axeman` — lançador de machado nórdico
- `building g fortress` — fortaleza grega
- `building e fortress` — fortaleza egípcia
- `building n hillfort` — forte nórdico

---

## 6. Pipeline para Godot 4.x

1. **Conversão de formato:** `.ddt` e `.bti` não são nativos do Godot. Converter para PNG/WebP/CompressedTexture2D usando ferramentas como GIMP, Photoshop, ou scripts personalizados que entendam o cabeçalho DDS/DDT.
2. **Importação:** Importar como `Texture2D` no Godot 4.x, configurar com `CompressedTexture2D` para otimização mobile.
3. **Mapeamento por unidade:** Cada textura `map.ddt` corresponde a um `Albedo` no `StandardMaterial3D` ou `ShaderMaterial` do Godot.
4. **Texturas de sombra:** `.ddt` com sufixo `shadow` mapeiam para `Shadow` ou `AO` (Ambient Occlusion) no material.
5. **Troca por idade:** Texturas com sufixos `bronze`, `copper`, `iron` representam a mesma unidade em idades diferentes. No Godot, isso pode ser implementado como `Texture2D` array ou troca de `albedo_texture` no `material_override`.
6. **Atlases de UI:** Texturas `.bti` de ícones, escudos e bandeiras são candidatos a `AtlasTexture` ou `Texture2D` em `Button`/`TextureRect` do Godot.

---

## 7. Checklist de Implementação

- [ ] Conversão de `.ddt` → formato nativo Godot (PNG/WebP/CompressedTexture2D)
- [ ] Conversão de `.bti` → formato nativo Godot
- [ ] Mapeamento de cada unidade para sua textura `map.ddt` correspondente
- [ ] Sistema de troca de textura por idade (Standard → Copper → Bronze → Iron)
- [ ] Suporte a texturas de sombra/AO
- [ ] Organização por civilização (Greek, Egyptian, Norse, Atlantean)
- [ ] Texturas de efeito (blood, fire, lightning, etc.) como partículas ou shaders
- [ ] Texturas de UI (ícones, banners, flags) como TextureRect/Button

---

## 8. Fontes e Referências no Skill

- `aom-especialista-completo/references/anim_sistema_completo.md` — animações `_anim.txt` que referenciam estas texturas
- `aom-especialista-completo/references/data_sistema.md` — prototypes que referenciam ícones e texturas
- `aom-especialista-completo/references/godpowers_sistema.md` — god powers que usam texturas de efeito
- `aom-especialista-completo/references/proto_sistema.md` — campos `icon`, `portraiticon` que apontam para estas texturas

---

*Documento gerado a partir de inspeção de `/sdcard/Extraido/textures` (2.873 arquivos) e `/sdcard/Extraido/textures2` (666 arquivos). Formatos detectados: `.ddt` e `.bti`, ambos binários.*

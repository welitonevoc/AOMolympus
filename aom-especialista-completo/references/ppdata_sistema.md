# Localização e Idiomas — Pasta `ppdata/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos de localização extraídos de `/sdcard/Extraido/ppdata`. São arquivos `.xmb` (XML Binary da Ensemble Studios) que contêm dados de idioma, mapeamento de locais, informações de país e prefixos postais para suporte multilíngue do jogo.
>
> **Atenção:** Documento de consulta de dados do jogo original. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos | Formato | Conteúdo |
|-------|-------------------|---------|----------|
| `ppdata` | **33** | `.xmb` (binário ES XML) | Idiomas, países, locais, prefixos postais |

---

## 2. Inventário Completo dos 33 Arquivos

### Arquivos de idioma (30 arquivos):

| Arquivo | Idioma / Local | Código LCID provável |
|---------|---------------|----------------------|
| `ar.xmb` | Árabe | 0x0401 |
| `br.xmb` | Português do Brasil | 0x0416 |
| `cn.xmb` | Chinês | 0x0804 / 0x0004 |
| `cs.xmb` | Tcheco | 0x0405 |
| `da.xmb` | Dinamarquês | 0x0406 |
| `de.xmb` | Alemão | 0x0407 |
| `el.xmb` | Grego | 0x0408 |
| `en.xmb` | Inglês | 0x0409 |
| `es.xmb` | Espanhol | 0x040A (ou 0x0C0A para MX) |
| `fi.xmb` | Finlandês | 0x040B |
| `fr.xmb` | Francês | 0x040C |
| `he.xmb` | Hebraico | 0x040D |
| `hu.xmb` | Húngaro | 0x040E |
| `it.xmb` | Italiano | 0x0410 |
| `ja.xmb` | Japonês | 0x0411 |
| `ko.xmb` | Coreano | 0x0412 |
| `nl.xmb` | Holandês | 0x0413 |
| `no.xmb` | Norueguês | 0x0414 |
| `pl.xmb` | Polonês | 0x0415 |
| `pt.xmb` | Português (Portugal) | 0x0816 |
| `pt-br.xmb` | Português do Brasil | 0x0416 |
| `ru.xmb` | Russo | 0x0419 |
| `sk.xmb` | Eslovaco | 0x041B |
| `sl.xmb` | Esloveno | 0x0424 |
| `sv.xmb` | Sueco | 0x041D |
| `th.xmb` | Tailandês | 0x041E |
| `tr.xmb` | Turco | 0x041F |
| `tw.xmb` | Chinês Tradicional (Taiwan) | 0x0404 |
| `zh-cn.xmb` | Chinês Simplificado | 0x0804 |
| `zh-tw.xmb` | Chinês Tradicional | 0x0404 |

> **Nota:** Há duplicidade de nomenclatura sugerindo pacotes de origem/versão diferente:
> - `cn.xmb` e `zh-cn.xmb` (ambos chinês)
> - `tw.xmb` e `zh-tw.xmb` (ambos chinês tradicional)
> - `br.xmb` e `pt-br.xmb` (ambos português do Brasil)

### Arquivos auxiliares (3 arquivos):

| Arquivo | Conteúdo provável |
|---------|-------------------|
| `countryinfo.xmb` | Informações de países (nomes, códigos, moedas, formatos de data/hora) |
| `lcidmap.xmb` | Mapeamento de LCID (Locale ID) para códigos de idioma |
| `postalcodeprefixes.xmb` | Prefixos de códigos postais por país |

---

## 3. Formato dos Arquivos `.xmb`

Todos os 33 arquivos usam o formato **ES XML binário da Ensemble Studios**:

```
[Header 8 bytes]
  0-3: Magic "l33t" (hipótese, não verificado por bytes neste ambiente)
  4-7: Versão (uint32 little-endian)
[Zlib compressed data]
  Offset 8+: stream zlib
[Decompressed: UTF-16LE ES XML]
  Dados de tradução, mapeamento de locais, strings de UI, etc.
```

> **Limitação:** Não foi possível descomprimir os arquivos neste ambiente (sem `zlib`/shell disponível). O conteúdo interno é desconhecido byte-por-byte, mas a estrutura segue o padrão ES XML do AoM.

---

## 4. Tamanhos Confirmados (representativos)

| Arquivo | Tamanho (bytes) |
|---------|-----------------|
| `en.xmb` | 37.306 |
| `countryinfo.xmb` | 3.018 |
| `lcidmap.xmb` | 334 |

---

## 5. Pipeline para Godot 4.x

1. **Descompressão dos `.xmb`:** Ler header, descomprimir zlib do offset 8, parsear ES XML UTF-16LE.
2. **Sistema de i18n no Godot:** Usar `Translation` ou `Localization` do Godot 4.x com arquivos `.csv` ou `.po` gerados a partir dos dados extraídos.
3. **Mapeamento de LCID:** Usar `lcidmap.xmb` para associar código de idioma do sistema ao idioma do jogo.
4. **Seleção de idioma:** Menu de opções com lista de idiomas disponíveis (baseado nos 30 arquivos de `ppdata`).
5. **Strings de UI:** Substituir IDs de string (`$$XXXX$$` ou `displaynameid`) pelo texto traduzido correspondente.
6. **Formatos regionais:** Usar `countryinfo.xmb` para formatos de data, moeda, número por região.

---

## 6. Checklist de Implementação

- [ ] Parser de `.xmb` para extrair strings traduzidas
- [ ] Conversão para formato de tradução Godot (`.csv` ou `.po`)
- [ ] Sistema de seleção de idioma com suporte a 30+ idiomas
- [ ] Mapeamento LCID → idioma do jogo
- [ ] Substituição de IDs de string por texto traduzido em UI
- [ ] Formatos regionais (data, moeda, número)

---

## 7. Referências no Skill

- `aom-especialista-completo/references/data_sistema.md` — `displaynameid` e `editornameid` que referenciam strings traduzidas
- `aom-especialista-completo/references/godpowers_sistema.md` — nomes de god powers traduzidos
- `aom-especialista-completo/references/anim_sistema_completo.md` — strings de animação localizadas

---

*Documento baseado na inspeção de `/sdcard/Extraido/ppdata` (33 arquivos `.xmb`). Formato: ES XML binário da Ensemble Studios (hipótese de header `l33t` + zlib offset 8, não verificado por leitura de bytes neste ambiente).*

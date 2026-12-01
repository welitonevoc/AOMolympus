# Cenários — Pastas `scenarios/` e `scenarios2/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos de cenário extraídos de `/sdcard/Extraido/scenarios` e `/sdcard/Extraido/scenarios2`. São arquivos binários que definem mapas, campanhas, triggers, jogadores, objetos, tiles e condições de vitória do jogo.
>
> **Atenção:** Documento de consulta de dados do jogo original. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos | Extensões |
|-------|-------------------|-----------|
| `scenarios` | **3** | `.cam` (1), `.scn` (2) |
| `scenarios2` | **10** | `.scx` (10) |
| **Total geral** | **13** | |

---

## 2. Inventário Completo

### Pasta `scenarios` (3 arquivos)

| Nome exato | Extensão | Tamanho | Tipo |
|------------|----------|---------|------|
| `supascreen.cam` | `.cam` | 190 bytes | Campanha / tela de apresentação |
| `~aom_pgs_water.scn` | `.scn` | 37.285 bytes | Cenário single-player (água) |
| `~ui_norse.scn` | `.scn` | 31.700 bytes | Cenário / UI nórdica |

### Pasta `scenarios2` (10 arquivos)

| Nome exato | Extensão | Tamanho | Tipo |
|------------|----------|---------|------|
| `~aom_pgs_atlantis.scx` | `.scx` | 32.898 bytes | Cenário — Atlantis |
| `~aom_pgs_atlantis2.scx` | `.scx` | 41.313 bytes | Cenário — Atlantis 2 |
| `~aom_pgs_egypt.scx` | `.scx` | 45.658 bytes | Cenário — Egypt |
| `~aom_pgs_greece.scx` | `.scx` | 35.412 bytes | Cenário — Greece |
| `~aom_pgs_midgard.scx` | `.scx` | 39.207 bytes | Cenário — Midgard |
| `~aom_pgs_olympus.scx` | `.scx` | 17.802 bytes | Cenário — Olympus |
| `~aom_pgs_swamp.scx` | `.scx` | 17.793 bytes | Cenário — Swamp |
| `~aom_pgs_tundra.scx` | `.scx` | 17.798 bytes | Cenário — Tundra |
| `~aom_pgs_underworld.scx` | `.scx` | 25.051 bytes | Cenário — Underworld |
| `~aom_pgs_water.scx` | `.scx` | 31.811 bytes | Cenário — Water |

---

## 3. Formatos Detectados

| Extensão | Formato | Texto ou binário? | Uso provável |
|----------|---------|-------------------|--------------|
| `.scn` | Age of Mythology Scenario (Ensemble Studios) | **Binário** | Cenário de jogo single-player |
| `.scx` | Age of Mythology Scenario Expanded (Xpack/Titans) | **Binário** | Cenário de mapa com dados expandidos (Titans) |
| `.cam` | Age of Mythology Campaign screen | **Binário** | Tela de campanha / apresentação |

> **Todos os 13 arquivos são binários.** Não é possível ler o conteúdo como texto com as ferramentas atuais. Seria necessário `strings`, `xxd` ou um parser específico do formato Ensemble Studios para extrair dados internos (tiles, triggers, objetos, players, victory conditions).

---

## 4. Padrão de Nomenclatura

### `scenarios2` (padronizado):
```
~aom_pgs_<NOME_DO_MAPA>.scx
```

O tilde `~` e o prefixo `~aom_pgs_` estão presentes em todos os 10 arquivos. Os nomes de mapa são: `atlantis`, `atlantis2`, `egypt`, `greece`, `midgard`, `olympus`, `swamp`, `tundra`, `underworld`, `water`.

### `scenarios` (não padronizado):
- `supascreen.cam` — sem tilde, extensão `.cam` (campanha/tela)
- `~aom_pgs_water.scn` — com tilde, extensão `.scn` (cenário)
- `~ui_norse.scn` — com tilde, prefixo `~ui_`, extensão `.scn` (UI/cenário nórdico)

---

## 5. Conteúdo Esperado (conhecimento do formato AoM)

Embora não tenha sido possível ler os bytes dos arquivos (todos bloqueados como binário), o formato `.scn`/`.scx` do Age of Mythology tipicamente contém:

- **Mapa/Terrain:** grade de tiles, tipos de terreno, elevação, água, cliffs
- **Jogadores:** posições iniciais, civilizações, cores, times
- **Objetos:** unidades, edifícios, animais, recursos colocados no mapa
- **Triggers:** condições e efeitos (XS/XML), timers, diálogos
- **Objetivos:** victory conditions, condições de missão
- **Iluminação:** light set, hora do dia, céu
- **Minimap:** dados para renderização do minimapa

---

## 6. Diferenças entre `scenarios` e `scenarios2`

| Aspecto | `scenarios` | `scenarios2` |
|---------|-------------|--------------|
| Quantidade | 3 | 10 |
| Extensões | `.cam`, `.scn` | `.scx` apenas |
| Padronização | Não padronizado | Padronizado (`~aom_pgs_*.scx`) |
| Conteúdo | 1 campanha + 2 cenários | 10 mapas de cenário |
| Nome em comum | `water` (`.scn`) | `water` (`.scx`) |

> `scenarios2` é a versão expandida com mapas de The Titans (Atlantis, Midgard, Underworld, Olympus, etc.).

---

## 7. Pipeline para Godot 4.x

1. **Conversão de cenário:** `.scn`/`.scx` não são nativos do Godot. Requerem parser customizado ou conversão manual para cenas Godot (`.tscn`).
2. **TileMap:** Converter grade de tiles do cenário para `TileMapLayer` do Godot 4.x.
3. **Objetos:** Instanciar cenas de unidade/edifício nas posições definidas no cenário.
4. **Triggers:** Converter triggers XS/XML para scripts GDScript ou nós de lógica visual.
5. **Campanha:** Mapear `.cam` para telas de campanha no Godot (`Control` com `TextureRect` para backgrounds).
6. **Vitória:** Implementar condições de vitória/derrota baseadas nos objetivos do cenário.

---

## 8. Checklist de Implementação

- [ ] Parser ou conversão de `.scn`/`.scx` para dados legíveis
- [ ] Criação de `TileMapLayer` para terreno do cenário
- [ ] Instanciação de unidades/edifícios nas posições do cenário
- [ ] Sistema de triggers (condições + efeitos) equivalente ao XS do AoM
- [ ] Tela de campanha a partir de `.cam`
- [ ] Condições de vitória/derrota por cenário
- [ ] Minimap a partir dos dados do cenário

---

## 9. Referências no Skill

- `aom-especialista-completo/references/trigger_sistema.md` — sistema de triggers (XS/XML) usado em cenários
- `aom-especialista-completo/references/rms_sistema.md` — mapas aleatórios (relacionado a terreno/tiles)
- `aom-especialista-completo/templates/scenario_template.xs` — template de cenário XS

---

*Documento baseado na inspeção de `/sdcard/Extraido/scenarios` (3 arquivos) e `/sdcard/Extraido/scenarios2` (10 arquivos). Todos os 13 arquivos são binários (`.scn`, `.scx`, `.cam`).*

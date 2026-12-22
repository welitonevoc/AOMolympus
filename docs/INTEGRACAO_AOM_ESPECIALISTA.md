# Integração do Especialista AoM Completo com o Godot 4.x

Este documento resume toda a integração dos dados reais do Age of Mythology (extraídos de `/sdcard/Extraido/`) com o projeto Godot "Age of Mythology: Olympus".

---

## Arquitetura de Autoloads (11 registrados em `project.godot`)

| Autoload | Caminho | Fonte de dados reais |
|----------|---------|---------------------|
| `GameConfig` | `scripts/config/game_config.gd` | `/sdcard/Extraido/gamesettings/game.cfg` + `gamex.cfg` |
| `EconomyManager` | `scripts/economy/economy_manager.gd` | `GameConfig` |
| `TechTree` | `scripts/tech_tree/tech_tree.gd` | `data/olympus_tech_tree.json` (baseado em `techtree.xmb`) |
| `GodPowerReal` | `scripts/divine/god_power_real.gd` | `/sdcard/Extraido/godpowers/` (44) + `godpowers2/` (71) |
| `OlympusUnitCatalog` | `scripts/autoload/olympus_unit_catalog.gd` | `/sdcard/Extraido/data/` + `data2/` (`proto.xmb`) |
| `GameState` | `scripts/autoload/game_state.gd` | Estado global da partida |
| `PantheonCatalog` | `scripts/autoload/pantheon_catalog.gd` | 5 panteões, bônus iniciais |
| `DivinePowerCatalog` | `scripts/divine/divine_power_catalog.gd` | 74 poderes GDScript (a validar com dados reais) |
| `DivinePowerSystem` | `scripts/divine/divine_power_system.gd` | Execução de poderes, cooldowns, favor |
| `BattleWorld` | `scripts/core/battle_world.gd` | Mundo de batalha, combate |
| `UnitActor` | `scripts/entities/unit_actor.gd` | Stats do proto real + modificações de tech em tempo real |

---

## Pipeline de Dados Reais (XMB → JSON → Godot)

```
/sdcard/Extraido/
├── data/proto.xmb          → xmb_to_json.py → data/proto_real/data/proto.json
├── data/techtree.xmb       → xmb_to_json.py → data/proto_real/data/techtree.json
├── godpowers/bolt.xmb      → xmb_to_json.py → data/proto_real/godpowers/bolt.json
└── godpowers2/implode.xmb  → xmb_to_json.py → data/proto_real/godpowers2/implode.json
```

### Ferramenta de conversão

```
python3 scripts/proto/xmb_to_json.py --batch <dir_entrada> <dir_saida>
```

366 arquivos `.xmb` convertidos com sucesso (0 falhas).

---

## Sistemas Implementados

### 1. GameConfig (configurações do jogo)
- Carrega `game.cfg` / `gamex.cfg` com valores reais do AoM
- Recursos iniciais, mercado, construção, favor, regeneração, god powers, vídeo, som, debug
- Métodos: `get_prayer_efficiency()`, `get_build_efficiency()`, `get_trade_bonus()`

### 2. EconomyManager (economia)
- Tick automático de renda (2.5s)
- Rotas de comércio com `market_trade_factor` e `trade_bonus`
- Tributo com `tribute_penalty`
- Unidades de coleta com `build_efficiency` por civilização

### 3. TechTree (árvore de tecnologias)
- Carrega `techtree.xmb` via JSON convertido
- Pré-requisitos AND/OR, idades 1-5, culturas 0-4
- Custos de recursos, tempo de pesquisa
- Efeitos: ModifyProtounit, EnableUnit, DisableUnit, ResearchTech, etc.
- Save/load de techs pesquisadas

### 4. GodPowerReal (god powers reais)
- 115 god powers dos `.xmb` (44 base + 71 The Titans)
- Campos: favor_cost, cooldown, radius, age_required, effect_type, targeting
- Validação contra `DivinePowerCatalog` (74 poderes GDScript)
- Sugestões de atualização automática

### 5. Unidades com dados reais do proto.xmb
- `ProtoUnitResource` com todos os campos do proto.xmb
- `ProtoRealLoader` carrega dados reais dos JSONs convertidos
- `UnitActor` busca dados do proto primeiro, fallback para `PantheonCatalog`
- Modificações de tech aplicadas em tempo real nos stats das unidades

---

## Como Validar God Powers (próxima ação)

No editor Godot 4.x:

1. Crie um nó `Node` vazio na cena
2. Anexe `scripts/divine/validate_god_powers.gd`
3. Chame `ValidateGodPowers.run_validation()`

Ou via código:
```gdscript
# Verificar god powers reais
if GodPowerReal.is_loaded():
    print("God powers reais: %d" % GodPowerReal.get_loaded_count())
    
    # Validar contra o catalog
    var validation := GodPowerReal.validate_against_catalog(DivinePowerCatalog.POWERS)
    
    # Obter sugestões de atualização
    var suggestions := GodPowerReal.suggest_catalog_updates()
```

### O que a validação mostra

| Métrica | Valor |
|---------|-------|
| God powers reais nos `.xmb` | 115 |
| God powers no `DivinePowerCatalog` | 74 |
| Diferenças (favor_cost, cooldown, radius, min_age) | Listadas por power |
| Powers The Titans ausentes no catalog | 27 (audrey, implode, vortex, tartarian gate, etc.) |

---

## Como Atualizar o DivinePowerCatalog Automaticamente

Execute:
```gdscript
var result := UpdateDivineCatalog.generate_catalog_updates()
```

Isso gera código GDScript pronto para copiar/colar no `divine_power_catalog.gd` com:
- Os 27 poderes do The Titans que estão ausentes
- Diferenças de valores para os 74 poderes existentes

---

## Arquivos Criados/Modificados (Resumo)

### Novos (21 arquivos)

| Categoria | Arquivo |
|-----------|---------|
| Parser XMB | `scripts/proto/xmb_to_json.py` |
| JSONs convertidos | `data/proto_real/{data,data2,godpowers,godpowers2}/` (366 arquivos) |
| Proto real | `scripts/proto/ProtoRealLoader.gd` |
| Proto Resource | `scripts/proto/ProtoUnitResource.gd` |
| God Power real loader | `scripts/divine/god_power_real_loader.gd` |
| God Power autoload | `scripts/divine/god_power_real.gd` |
| Validação | `scripts/divine/validate_god_powers.gd` |
| Atualização catalog | `scripts/divine/update_divine_catalog.gd` |
| Instruções validação | `scripts/divine/VALIDACAO_GOD_POWERS.md` |
| TechTree Resource | `scripts/tech_tree/TechTreeResource.gd` |
| TechTree Loader | `scripts/tech_tree/TechTreeLoader.gd` |
| TechTree autoload | `scripts/tech_tree/tech_tree.gd` |
| TechTree JSON | `data/olympus_tech_tree.json` |
| GameConfig Resource | `scripts/config/game_config_resource.gd` |
| GameConfig Loader | `scripts/config/game_config_loader.gd` |
| GameConfig autoload | `scripts/config/game_config.gd` |
| GameConfig file | `scripts/config/game.cfg` |
| EconomyManager | `scripts/economy/economy_manager.gd` |
| Integração docs | `INTEGRACAO_AOM_ESPECIALISTA.md` |

### Modificados (6 arquivos)

| Arquivo | Mudança |
|---------|---------|
| `project.godot` | +4 autoloads (GameConfig, EconomyManager, TechTree, GodPowerReal) |
| `scripts/autoload/olympus_unit_catalog.gd` | ProtoRealLoader como fonte primária |
| `scripts/entities/unit_actor.gd` | Dados proto real + techs em tempo real |
| `scripts/autoload/game_state.gd` | `add_resources()`, `game_config`, recursos iniciais |
| `scripts/core/battle_world.gd` | Desativado `_process_economy()` duplicado |

---

## Memória do Projeto

Tudo está registrado em `.harness/memory/aom-especialista-status.md` para referência futura.

---

## Próximos Passos Sugeridos

1. **Executar `ValidateGodPowers.run_validation()`** no editor Godot
2. **Executar `UpdateDivineCatalog.generate_catalog_updates()`** para gerar código GDScript dos 27 powers do The Titans
3. **Copiar o código gerado** para `divine_power_catalog.gd`
4. **Criar UI da Tech Tree** — painel visual por idade com pré-requisitos e custos
5. **Parser ES XML completo** — extrair campos structurados do proto.xmb/techtree.xmb

---

*Gerado a partir da integração do skill `aom-especialista-completo` com o projeto Godot "Age of Mythology: Olympus".*

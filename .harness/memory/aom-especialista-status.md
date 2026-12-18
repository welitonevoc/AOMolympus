# Status do Especialista aom-especialista-completo

## Referências criadas/atualizadas com dados reais de /sdcard/Extraido/

1. `references/anim_sistema_completo.md` — Animações _anim.txt: anim (876) + anim2 (1068). Formato completo: import, define, anim, SetSelector, TechLogic, set hotspot, version, Visual, VisualGranny, connect, ReplaceTexture, tag (Attack, Footstep, GenericSound, SpecificSoundSet). Exemplos: hoplite, ajax, katapeltes. Fluxo de execução detalhado.

2. `references/data_sistema.md` — Dados: data (126) + data2 (135). Formato .xmb (header l33t + zlib offset 8 → UTF-16LE ES XML). proto.xmb descomprimido com campos reais: dbid, displaynameid, icon, initialhitpoints, maxhitpoints, movementtype, cost, armor, trainpoints, populationcount, allowedage, allowedculture, etc. Tabelas: culturas (0-4), idades (1-5), recursos (0-4), flags lógicas, effect types.

3. `references/textures_sistema.md` — Texturas: textures (2.873) + textures2 (666). Formatos .ddt e .bti. Padrão de nomenclatura: <categoria> <nome> <variante>. Sufixos: map, shadow, head, bronze/copper/iron/standard, corpse bodya/skeletona, shield, sword/axe/bow/spear/trident, quiver, helmet, flag, wonder. Organização por civilização (g/e/n/a/x).

4. `references/sounds_sistema.md` — Sons: sounds (1.772) + sounds2 (654). Formatos .wav (RIFF/WAVE PCM), .xmb, .xml. Padrão: <unidade>_<ação>[_<índice>]. Bancos *_snds.xmb + *_snds.xml. Categorias: select, move, attack, die, grunt, building, ageadvance.

5. `references/scenarios_sistema.md` — Cenários: scenarios (3: .cam/.scn) + scenarios2 (10: .scx). Padrão: ~aom_pgs_<mapa>.scx. Mapas: atlantis, atlantis2, egypt, greece, midgard, olympus, swamp, tundra, underworld, water. Todos binários.

6. `references/godpowers_sistema.md` — God powers: godpowers (44) + godpowers2 (71). Todos .xmb. 27 exclusivos de godpowers2 (audrey, change*, chaos, gaia forest, heroize, hesperides, implode, reverse*, seed of gaia, spclightning, spiders, tartarian gate, titangate, tornado xp05, traitors, tremor, volcano, vortex). Campos típicos: name, favorcost, cooldown, targeting, range, aoe, duration, damage, effect type, age required, god required, culture, particle effect, sound, animation.

7. `references/gamesettings_sistema.md` — Configurações: gamesettings (game.cfg, production.cfg) + gamesettings2 (gamex.cfg, production.cfg). Campos reais: recursos iniciais (wood 300, food 250, gold 100), marketTradeFactor, tributePenalty, buildEfficiency (0.30 / 0.375 egípcio), PrayerEfficiency (gregos), RegenerationRate, HeroDeathRecoverTime, LUSH (Gaia), UNBUILD (Kronos), Titan camera shake, debug flags.

8. `references/ppdata_sistema.md` — Localização: ppdata (33 arquivos). 30 idiomas (ar, br, cn, cs, da, de, el, en, es, fi, fr, he, hu, it, ja, ko, nl, no, pl, pt, pt-br, ru, sk, sl, sv, th, tr, tw, zh-cn, zh-tw) + countryinfo.xmb, lcidmap.xmb, postalcodeprefixes.xmb.

## SKILL.md atualizado
- Fontes de verdade apontam para /sdcard/Extraido/ com todas as 13 pastas listadas
- Tabela de referências expandida com todos os 13 reference files
- Descrição do skill atualizada

## Próximos passos possíveis
- Descomprimir .xmb reais com Python zlib para extrair dados concretos de proto, tech tree, god powers
- Criar parser ES XML para ler schema e dados dos .xmb
- Mapear sistemas para Godot 4.x (AnimationPlayer, AudioStreamPlayer3D, TileMapLayer, Resource, Translation)

# Status do Especialista aom-especialista-completo — Atualizado

## Todos os sistemas integrados ao Godot (11 autoloads)

| Autoload | Caminho | Fonte de dados reais |
|----------|---------|---------------------|
| GameConfig | scripts/config/game_config.gd | /sdcard/Extraido/gamesettings/ |
| EconomyManager | scripts/economy/economy_manager.gd | GameConfig |
| TechTree | scripts/tech_tree/tech_tree.gd | data/olympus_tech_tree.json |
| GodPowerReal | scripts/divine/god_power_real.gd | /sdcard/Extraido/godpowers/ + godpowers2/ |
| OlympusUnitCatalog | scripts/autoload/olympus_unit_catalog.gd | /sdcard/Extraido/data/ + data2/ (proto.xmb) |
| GameState | scripts/autoload/game_state.gd | — |
| PantheonCatalog | scripts/autoload/pantheon_catalog.gd | — |
| DivinePowerCatalog | scripts/divine/divine_power_catalog.gd | 74 poderes GDScript |
| DivinePowerSystem | scripts/divine/divine_power_system.gd | Execução de poderes |
| BattleWorld | scripts/core/battle_world.gd | Mundo de batalha |
| UnitActor | scripts/entities/unit_actor.gd | Stats do proto real + techs |

## Parser XMB real (Python)

- scripts/proto/xmb_to_json.py — Converte .xmb (header l33t + zlib offset 8 → UTF-16LE ES XML) para JSON
- 366 JSONs convertidos: 121 data + 130 data2 + 44 godpowers + 71 godpowers2
- Copiados para data/proto_real/{data,data2,godpowers,godpowers2}/

## Validação de God Powers (pendente de execução no Godot)

- scripts/divine/god_power_real_loader.gd — Carrega 115 god powers reais
- scripts/divine/god_power_real.gd — Autoload GodPowerReal
- scripts/divine/validate_god_powers.gd — Script de validação (DivinePowerCatalog vs dados reais)
- scripts/divine/VALIDACAO_GOD_POWERS.md — Instruções de execução

## Como rodar a validação

No editor Godot:
1. Criar nó, anexar scripts/divine/validate_god_powers.gd
2. Chamar ValidateGodPowers.run_validation()
3. Ou anexar GodPowerReal autoload e chamar GodPowerReal.suggest_catalog_updates()

## Próximos passos sugeridos

1. Executar ValidateGodPowers.run_validation() no Godot editor
2. Atualizar DivinePowerCatalog com valores reais dos .xmb (27 powers do The Titans ausentes)
3. Criar UI da Tech Tree (painel visual por idade com pré-requisitos e custos)
4. Parser ES XML completo (extrair campos structurados, não apenas strings soltas)

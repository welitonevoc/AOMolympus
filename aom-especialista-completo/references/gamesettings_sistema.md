# Configurações do Jogo — Pastas `gamesettings/` e `gamesettings2/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos de configuração extraídos de `/sdcard/Extraido/gamesettings` e `/sdcard/Extraido/gamesettings2`. São arquivos `.cfg` de texto que controlam parâmetros de gameplay, economia, rede, gráficos, som, IA, debug e balance do jogo.
>
> **Atenção:** Documento de consulta de dados do jogo original. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos | Arquivos | Formato |
|-------|-------------------|----------|---------|
| `gamesettings` | **2** | `game.cfg`, `production.cfg` | Texto (`.cfg`) |
| `gamesettings2` | **2** | `gamex.cfg`, `production.cfg` | Texto (`.cfg`) |

> `gamesettings2` é a versão expandida (Xpack/Titans/Olympus) com configurações adicionais para Atlantes, Titanes, Gaia, Kronos, etc.

---

## 2. Diferenças entre `gamesettings` e `gamesettings2`

| Aspecto | `gamesettings/game.cfg` | `gamesettings2/gamex.cfg` |
|---------|------------------------|---------------------------|
| Cenário atrativo 0 | `~AoM_pgs_Water` | `~AoM_pgs_atlantis.scx` |
| Trade bonus aliado | 1.2 | 1.0 |
| Trade bonus inimigo | 2.0 | 1.0 |
| Trade bonus neutro | 2.0 | 1.0 |
| Prayer Efficiency Linear Penalty (gregos) | 0.15 | 0.015 |
| Regeneration Rate Gaia | (não existe) | 1.0 |
| ESO Config URL | `ConfigUS.aspx` | `ConfigXpack.aspx` |
| Healable Death Recover Time | (não existe) | 45 |
| Titan camera shake | (não existe) | Sim (move, attack, radius) |
| GP Recharge Speed Multiplier | (não existe) | 1.0 |
| Super Predator Wander Radius | (não existe) | 20.0 |
| autoLOS Flare/Queue Duration | (não existe) | 4 / 5 |
| Lightning Mode GP Recharge | (não existe) | 1.3 |
| LUSH (Gaia) | (não existe) | Sim (size, growth, decay, max radius) |
| UNBUILD (Kronos) | (não existe) | Sim (factor, costs, favor) |
| checkForRetailDB | (não existe) | Sim |
| LUA | (não existe) | Sim |

### `production.cfg` — diferenças entre as pastas:

| Item | `gamesettings/production.cfg` | `gamesettings2/production.cfg` |
|------|------------------------------|-------------------------------|
| autoPatchURL | `"aom.zone.com"` | (ausente) |
| RequiredBuildVersion | 2 | 2 |
| debugRandomMaps | Sim | Sim |
| NoDatabaseInSaveGames | Sim | Sim |
| notexfilefirst | Sim | Sim |
| ESO Config URL | `ConfigUS.aspx` | `ConfigUSXpack.aspx` |
| disableTriggerEcho | (não existe) | Sim |

---

## 3. Conteúdo de `game.cfg` — Campos por Categoria

### 3.1. Rede / ESO / Multiplayer
```
useESOnline
esoprovider="dotnet"
esoconfigurl="http://esdev/developer.xml"
allMPConnectionTypes
defaultMPConnectionType=0
autoPatchURL="aom.zone.com"       (apenas production.cfg)
internetAddressServer="devserver.ensemblestudios.com"
RequiredBuildVersion=2
```

### 3.2. Vídeo / Resolução / Janela
```
xres=1024
primary
copyUpDirectory="u:\RTS3Logs"
limitPitch=45
maxZoom=100
minZoom=50
waterColorRed=255
waterColorGreen=255
waterColorBlue=255
brushSoftness=0.99
brushBias=0.5
```

### 3.3. Recursos Iniciais
```
wood 300
food 250
gold 100
```

### 3.4. Som / Música
```
newSoundSystem
soundOn="1"
MusicVol=0.50
musicOn="1"
```

### 3.5. Economia / Mercado / Tributo
```
marketTradeFactor 0.30
marketCostDeltaBuy 2
marketCostDeltaSell 2
marketCostMin 26
marketCostMax 200
tributePenalty=0.10
tradeBonusAlly 1.2        (1.0 em gamex.cfg)
tradeBonusEnemy 2.0       (1.0 em gamex.cfg)
tradeBonusNeutral 2.0     (1.0 em gamex.cfg)
minTradeDistance 30
buildEfficiency 0.30
buildEfficiency-egyptian 0.375
```

### 3.6. Construção / Reparo / Fundação
```
FoundationDamageFactor 1.8
upgradeDamageFactor 0.18
shipFoundationDamageFactor 0.2
RepairFactor 0.5
buildFoundationsUnderAttack
```

### 3.7. Morte e Recuperação de Heróis
```
HeroDeathRecoverTime 10.0
HeroDeathSearchRadius 12.0
HealableDeathRecoverTime=45        (apenas gamex.cfg)
```

### 3.8. Religião / Favor (Gregos)
```
PrayerEfficiencyLinearPenalty 0.15     (0.015 em gamex.cfg)
PrayerEfficiencyExpScale 0.005
PrayerEffeciencyExpBase 60
PrayerEfficiencyExponent 0.01
minPrayerEfficiency 0.30
```

Fórmula de eficiência de oração:
```
Efficiency = 1.0 - (A * N) - (B * C ^ (1.0 + (D * N)))
Onde: A = LinearPenalty, B = ExpScale, C = ExpBase, D = Exponent, N = número de rezadores
```

### 3.9. Regeneração (Odin / Gaia)
```
RegenerationRate 0.08
RegenerationRateGaia 1.0        (apenas gamex.cfg)
```

### 3.10. DeathMatch / God Power
```
DeathmatchBaseGPTime 120
DeathmatchAgeGPTime 80
GPShieldRadius 50.0
GPRechargeSpeedMultiplier=1.0   (apenas gamex.cfg)
```

### 3.11. Mecânicas Titans / Xpack (apenas gamex.cfg)
```
# Gaia - LUSH
LushSizeFactor=7
LushRadiusGrowthRate=8
LushRadiusDecayRate=4
LushMaxRadius=8

# Kronos - UNBUILD
UnbuildFactor=0.25
UnbuildFactorLinked=0.50
UnbuildFavorCost=0
UnbuildWoodCost=5
UnbuildGoldCost=0
UnbuildFoodCost=0
UnbuildFavorCost2=0
UnbuildWoodCost2=200
UnbuildGoldCost2=100
UnbuildFoodCost2=0

# Titan Camera Shake
TitanMoveCameraShakeStrength=0.05
TitanAttackCameraShakeStrength=0.15
TitanCameraShakeRadius=30.0

# Oracle / AutoLOS
autoLOSFlareDuration=4
autoLOSQueueDuration=5

# Lightning Mode
LightningModeGPRechargeSpeedMultiplier=1.3

# Outros
LUA
NoDatabaseInSaveGames
checkForRetailDB
```

### 3.12. Debug / Interface / Desenvolvimento
```
developer
experimentalUI
translucentUI
debugUIGadgets
showCommandQueue
validatechecksum
debugRandomMaps
defaultHintsONDiffLevel 0 1
```

---

## 4. Conteúdo de `production.cfg`

### `gamesettings/production.cfg` (12 linhas):
```
// production.cfg
autoPatchURL="aom.zone.com"
-screenshotHideUI
RequiredBuildVersion=2
-debugRandomMaps
NoDatabaseInSaveGames
notexfilefirst
ESOConfigURL="http://config.aom.eso.com/ConfigUS.aspx"
```

### `gamesettings2/production.cfg` (12 linhas):
```
// production.cfg
-screenshotHideUI
RequiredBuildVersion=2
-debugRandomMaps
NoDatabaseInSaveGames
notexfilefirst
ESOConfigURL="http://configx.aom.eso.com/ConfigUSXpack.aspx"
disableTriggerEcho
```

---

## 5. Pipeline para Godot 4.x

1. **Recurso de configuração:** Criar `GameConfigResource` no Godot com todos os campos acima (recursos iniciais, taxas de mercado, fatores de build, favor, regeneração, etc.).
2. **Carregamento:** Ler `.cfg` como texto simples, parsear chave=valor e blocos comentados.
3. **Balance por civilização:** Implementar `buildEfficiency` diferente por civilização (ex: egípcio 0.375 vs padrão 0.30).
4. **Sistema de favor:** Implementar fórmula de eficiência de oração para gregos, e regeneração para nórdicos (Odin) e gaianos.
5. **Mecânicas Titans:** Implementar `UNBUILD` (Kronos) e `LUSH` (Gaia) como habilidades especiais.
6. **UI de configuração:** Mapear opções de vídeo, som, controles para o menu de opções do Godot.
7. **Versão de build:** Usar `RequiredBuildVersion` para compatibilidade de saves/multiplayer.

---

## 6. Checklist de Implementação

- [ ] Recurso `GameConfigResource` com todos os campos de `game.cfg` e `gamex.cfg`
- [ ] Parser de `.cfg` para carregar configurações em tempo de execução
- [ ] Balance de economia (recursos iniciais, mercado, tributo, trade bonus)
- [ ] Sistema de construção (fatores de dano, reparo, eficiência por civ)
- [ ] Sistema de favor (oração gregos, regeneração nórdicos/gaianos)
- [ ] Mecânicas Titans (UNBUILD de Kronos, LUSH de Gaia, camera shake)
- [ ] Configurações de vídeo, som e interface no menu do Godot
- [ ] Controle de versão de build para saves

---

## 7. Referências no Skill

- `aom-especialista-completo/references/data_sistema.md` — prototypes que usam valores de balance
- `aom-especialista-completo/references/godpowers_sistema.md` — god powers afetados por cooldown/favor
- `aom-especialista-completo/references/ppdata_sistema.md` — idiomas e localização

---

*Documento baseado na inspeção completa de `/sdcard/Extraido/gamesettings/game.cfg` (428 linhas), `gamesettings/production.cfg` (12 linhas), `gamesettings2/gamex.cfg` (484 linhas) e `gamesettings2/production.cfg` (12 linhas).*

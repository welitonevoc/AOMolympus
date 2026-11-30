# God Powers System — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/god powers/godpowers.bar` / `godpowers2.bar` — Assets binários (protox de god powers)
- `/sdcard/aom/data/protox.Voobly Balance Patch 6.0.6.0.1` — Definições de prototypes
- `/sdcard/aom/data/techtreex.Voobly Balance Patch 6.0.6.0.1` — Techs que desbloqueiam god powers

**Formato:** Protox define stats dos god powers; .bar contém definições ES XML binárias (comprimidas com zlib)

---

## Dados Reais Extraídos dos Arquivos .bar

O extrator `scripts/extrair_bar_universal.py` extraiu **71 arquivos ES XML** de `godpowers2.bar` e **44 arquivos** de `godpowers.bar`. Cada arquivo ES XML contém definições de propriedades de um god power específico.

### Estrutura de um God Power no Protox

Cada God Power é um `proto` entry com `unittype = "GodPower"`:

```xml
<proto>
  <dbid>XXX</dbid>
  <displaynameid>YYYY</displaynameid>  <!-- "Lightning Bolt" -->
  <editornameid>YYYY</editornameid>
  <icon>Lightning Bolt Icon 64</icon>
  <unittype>GodPower</unittype>
  <allowedage>2</allowedage>           <!-- Classical+ -->
  <allowedculture>0</allowedculture>   <!-- Greek -->
  <rechargetime>120.0</rechargetime>   <!-- Cooldown em segundos -->
  <cost>
    <resourcetype>Favor</resourcetype>
    <value1>25</value1>                <!-- Custo em Favor -->
  </cost>
  <tech>ZZZZ</tech>                    <!-- Tech que desbloqueia (opcional) -->
  <flag>GodPower</flag>
  <flag>LogicalTypeGodPower</flag>
</proto>
```

---

## Targeting Types (Tipos de Alvo)

| Tipo | Descrição | Exemplos |
|------|-----------|----------|
| **Unit** | Alvo em unidade específica | Lightning Bolt, Ceasefire, Healing |
| **Area** | Alvo em área (círculo) | Meteor, Tornado, Earthquake, Locust Swarm |
| **Global** | Afeta mapa inteiro / todos players | Vision, Spy, Eclipse, Fimbulwinter |
| **Line** | Linha do caster ao alvo | Bolt (Zeus), algumas GPs lineares |
| **Vector** | Direção + distância | Sky Passage (Ouranos) |
| **Self** | No próprio caster | Heroic Renewal, Divine Intervention |

---

## God Powers Extraídos do godpowers2.bar (29 arquivos ES XML)

Abaixo estão os **29 arquivos ES XML** extraídos de `godpowers2.bar` com suas propriedades e valores reais:

### 1. Cease_Fire_Nomad.xml (1238 bytes)
**Propriedades:** power, powerblocker, activetime, soundset, tech, placement, sfxattachment, sfxprotoid, icon, usedicon, name, type, techname, listenertype, playdelay, forceonmap, CeaseFireNomad, Peace, GodPowerStart, StartSound, AllExceptCaster, CeaseBirth, GodPowerEnd, EndSound, skip, AbstractSettlement, ...
**Valores numéricos:** -1, 180.0, 12.0
**Valores string:** Cease Fire Nomad, Ceasefire Effect, god power cease fire icon, god power cease fire icon done

### 2. abstractattacktargettype.xml (3242 bytes)
**Propriedades:** power, builduptime, activetime, unitaitype, radius, placement, meteor, splashsfx, landsfx, firststrikesoundset, strikesoundset, firstapproachsound, approachsound, fasteststriketime, sloweststriketime, abstractattacktargettype, gpdamagemodel, playerrelation, basedamagepercentunit, basedamagepercentvillager, basedamagepercentbuilding, minhpdamageunit, minhpdamagevillager, minhpdamagebuilding, maxhpdamageunit, maxhpdamagevillager, maxhpdamagebuilding, accuracy, unitthrowchance, minthrowdistance, maxthrowdistance, minthrowheight, maxthrowheight, minthrowvelocity, maxthrowvelocity, camerashake, icon, usedicon, name, type, techname, forceonmap, duration, strength, ...
**Valores numéricos:** 1.0, 5.0, 32.0, 1.0, 1.0, 1.0, 100000, 100000, 100000, 10000000, 10000000, 1.0, 1.0, 1.0, 100000, 100000, 100000, 10000000, 10000000, 2.0, 0.50, 0.25
**Valores string:** Meteor Impact Water, Meteor Impact Ground, god power meteor icon, god power meteor icon done

### 3. abstractplacementtargettype.xml (1550 bytes)
**Propriedades:** power, activetime, radius, rangeindicatorprotoid, soundset, placement, abstractplacementtargettype, effectproto, convertusingminmax, minimapeventtime, recharges, rechargetime, name, type, techname, radius, indicatorcount, speed, listenertype, forceonmap, minswapamount, maxswapamount, sendalertto, Heroize, heroize, GodPowerStart, StartSound, AllExceptCaster, ...
**Valores numéricos:** -1, 30.0, 25.0, 10, 0.2, 3, 1, 10.0
**Valores string:** Heroize, heroize, GodPowerStart, StartSound, AllExceptCaster

### 4. attackbuildingaccuracy.xml (3578 bytes)
**Propriedades:** power, activetime, radius, rangeindicatorprotoid, rumbleheight, rumblewidth, rumblespeed, rumblefadetime, attackproto, attackinterval, ...
**Valores numéricos:** 12.0, 30.0, 30.0, 10, 0.2, 0.25, 2.0, 15.0, 2.0, 0.25, 0.20, 0.20, 0.8, 800, 100, 9500, 1500, 100, 12000, 0.4, 0.25, 0.5, 600, 180, 1200, 1200, 360, 2400, 0.25, 30.0

### 5. attractiondistancetocountagainstfoodcap.xml (1690 bytes)
**Propriedades:** power, placement, placementprotounitid, activetime, soundset, attractor, minrange, maxrange, attractrate, variance, maxfood, attractiondistancetocountagainstfoodcap, attracttype, minimapeventtime, icon, usedicon, name, type, techname, forceonmap, ...
**Valores numéricos:** -1, 20.0, 5.0, 150.0, 24.0, 0.15

### 6. basedamagepercentvillager.xml (4390 bytes)
**Propriedades:** power, builduptime, activetime, shutdowntime, minimapeventtime, rangeindicatorprotoid, soundset, playsbattlemusic, placement, radius, ...
**Valores numéricos:** 0.1, 20.0, 0.1, 60.0, 18.0, 10, 0.2, 10.0, 1500, 600, 8000, 3000, 1200, 9000, 300, 300, 1200, 900, 600, 2400, 14.0

### 7. convertunitstogodpowerplayer.xml (2484 bytes)
**Propriedades:** power, activetime, rangeindicatorprotoid, radius, soundset, placement, powerplayerrelation, overallchance, abstracttype, swapdelay, ...
**Valores numéricos:** 0.6, 6.0, 6, 0.2, 6.0, 1, 0.75, 0.5

### 8. crackintervalmin.xml (1264 bytes)
**Propriedades:** power, placement, activetime, soundset, cracksoundset, crackintervalmin, crackintervalmax, minimapeventtime, recharges, rechargetime, ...
**Valores numéricos:** 1, 0.20, 2.0, 4.0, 10.0, 1, 0

### 9. deathchunkimpactlocationradiusmin_.xml (4512 bytes)
**Propriedades:** power, activetime, radius, initialbuckletime, numterrainbuckles, deathraintimedelay, deathchunkintervalmin, deathchunkintervalmax, deathchunkvelocity, numdeathchunks, ...
**Valores numéricos:** -1, 15.0, 0.0, 5, 4.0, 0.2, 1.0, 15.0, 25, 1.0, 0.50, 15.0, 5.0, 2.0, 0.25, 0.25, 0.75, 0.8, 0.5, 1, 1, 0.0, 30.0

### 10. dualpowermindistance.xml (1426 bytes)
**Propriedades:** power, activetime, minimapeventtime, soundset, placement, dualpowermindistance, placementprotounitid, inportal, outportal, icon, ...
**Valores numéricos:** -1, 10.0, 20.0, 30.0

### 11. expandcheckplacementhull.xml (1440 bytes)
**Propriedades:** power, activetime, createunit, placement, placementprotounitid, expandcheckplacementhull, soundset, attachproto, gatherrate, burstdelay, ...
**Valores numéricos:** -1, 1, 0.0, 0.0, 1

### 12. fasteststriketime.xml (3560 bytes)
**Propriedades:** power, activetime, builduptime, powerblocker, shutdowntime, fasteststriketime, sloweststriketime, startsoundset, endsoundset, snowstormsound, ...
**Valores numéricos:** 30.0, 6.0, -1, 3.0, 5.0, 10.0, 9, 14, 25, 35, 15, 40, 5.0

### 13. growthradiusincreaserate.xml (1776 bytes)
**Propriedades:** power, activetime, placement, radius, rangeindicatorprotoid, numbertocreate, treeproto, treeeffectproto, treespawnintervalmin, treespawnintervalmax, ...
**Valores numéricos:** -1, 30.0, 10.0, 8, 0.2, 20, 120

### 14. initialnumbadthingstospawn.xml (4192 bytes)
**Propriedades:** power, activetime, radius, sinkholetime, sinkholedepth, spawntimedelay, sinkholeshakestrength, camerashake, rumbleheight, rumblewidth, ...
**Valores numéricos:** -1, 4.0, 4.0, 0.0, 1.0, 0.08, 1.0, 0.20, 0.03, 1.0, 1.0, 3.0, 6, 12.0, 0.25, 75, 10, 1, 30.0

### 15. losprotounit.xml (868 bytes)
**Propriedades:** power, activetime, placement, createunit, soundset, icon, usedicon, name, type, techname, ...
**Valores numéricos:** -1, 1, 1, 5.0, 0.0

### 16. messagealertplayerrelation.xml (1118 bytes)
**Propriedades:** power, activetime, placement, spyproto, soundset, minimapeventtime, messagealertplayerrelation, icon, usedicon, name, ...
**Valores numéricos:** -1, 1, 10.0

### 17. minimapeventtime.xml (974 bytes)
**Propriedades:** power, placement, activetime, damageonconvert, soundset, minimapeventtime, traitorseffect, name, type, techname, ...
**Valores numéricos:** 1, 0.10, 0.15, 10.0

### 18. minnumtreestocatchonfire.xml (4454 bytes)
**Propriedades:** power, placement, activetime, minimapeventtime, icon, usedicon, soundset, minsearchradius, maxsearchradius, minnumtreestocatchonfire, ...
**Valores numéricos:** 1, -1, 10.0, 1, 3.0, 5.0, 10, 6.0, 0.5, 2.0, 0.80, 0.50, 0.90

### 19. placementprotounitid.xml (1212 bytes)
**Propriedades:** power, activetime, createunit, placement, placementprotounitid, soundset, attachproto, icon, usedicon, name, ...
**Valores numéricos:** -1, 1, 0.0, 0.0, 1

### 20. playbirthaftermutate.xml (1156 bytes)
**Propriedades:** power, activetime, radius, placement, powerplayerrelation, minimapeventtime, soundset, overallchance, abstracttype, sfx, ...
**Valores numéricos:** 0.1, 1.0, 1, 10.0, 1.0

### 21. powerplayerrelation.xml (1430 bytes)
**Propriedades:** power, activetime, radius, placement, powerplayerrelation, minimapeventtime, soundset, overallchance, abstracttype, sfx, mutate, unittarget, icon, usedicon, name, type, techname, forceonmap, matchtype, ally, sendalertto, listenertype, swapto, SonofOsiris, swapunit, unit, AbstractPharaoh, player, all, GodPowerStart, StartSound, AllExceptCaster, SOOPBirth, ...
**Valores numéricos:** 0.1, 1.0, 1, 10.0, 1.0
**Valores string:** Son of Osiris, Pharaoh of Osiris, Osiris SFX, god power son of osiris icon, god power son of osiris icon done

### 22. pullstrengthoverkillincrement.xml (6960 bytes)
**Propriedades:** power, activetime, pullradius, exploderadius, unitescaperadius, rangeindicatorprotoid, pullstrengthincrement, maximumpullstrength, pullstrengthoverkillincrement, pullstrengthadjustfactor, baseshearincrement, baseshearmax, unitacceleration, poweraccumulationincrement, maximumaccumulatedpower, spherescalemultiplier, shearmultiplier, unitimplodetimedelaymin, unitimplodetimedelaymax, unitimplodeendtimedelaymin, unitimplodeendtimedelaymax, spheretargetheight, sphereheightadjustfactor, unitfloatadjustfactor, spheremovementdelay, randomlightninglengthfractionmin, randomlightninglengthfractionmax, lightningtounitlengthfractionmin, lightningtounitlengthfractionmax, lightningprobability, mintimeinstagestarting, mintimeinstagepullingunits, mintimeinstageexploding, explosiondelay, shockwavevelocity, outerorbitradiussquared, middleorbitradiussquared, innerorbitradiussquared, outerorbitangularacceleration, middleorbitangularacceleration, innerorbitangularacceleration, sphereeffectrotationmultiplier, minthrowdistance, maxthrowdistance, minthrowheight, maxthrowheight, minthrowvelocity, maxthrowvelocity, initialrumblecamerashakeduration, initialrumblecamerashakestrength, unitdeathcamerashakeduration, unitdeathcamerashakestrength, explosioncamerashakeduration, explosioncamerashakestrength, sphereproto, sphereeffectproto, lightningeffectproto, pulleffectproto, shockwaveproto, debrisproto, playsbattlemusic, abstractattacktargettype, gpdamagemodel, playerrelation, maxhpdamageunit, maxhpdamagevillager, maxhpdamagebuilding, powerblocker, placement, reveallos, soundset, implodestartsoundset, implodeexplodesoundset, implodeexplosionwindusoundset, explosionwinduplength, implodehitsoundset, unitaitype, name, type, techname, radius, indicatorcount, speed, forceonmap, listenertype, loop, Implode, Implode, implodeL, LogicalTypeImplodeAttack, enemy?, ally?, fullD, GodPowerStartF, StartSound, AllExceptCaster, GodPowerEndF, EndSound, All, ImplodeWindF, Manual, IfOnScreenAll, ImplodeLightningF, Manual, IfOnScreenAll, ImplodeStartG, ImplodeExplodeH, ImplodeReverseI, ImplodeHitK, EarthquakeL, ...
**Valores numéricos:** -1, 25.0, 35.0, 35.0, 20.0, 10, 0.2, 0.1, 1.0, 0.1, 0.06, 0.2, 0.3, 0.7, 0.01, 0.1, 3.0, 2.0, 0.3, 2.0, 0.3, 3.0, 30.0

### 23. rangeindicatorprotoid.xml (1292 bytes)
**Propriedades:** power, activetime, placement, createunit, rangeindicatorprotoid, minimapeventtime, icon, usedicon, soundset, name, type, techname, forceonmap, quantity, radius, delay, indicatorcount, speed, sendalertto, listenertype, Vision, TempUnit, vision, skip, ally, GodPowerStart, StartSound, AllExceptCaster, VisionSwoosh, StartSound, Caster, ...
**Valores numéricos:** 20.0, 1, 0.00, 0.0, 1, 0, 30.0, 10, 0.2, 10.0
**Valores string:** vision revealer, vision SFX, UI Range Indicator Egypt SFX, god power vision icon, god power vision icon done

### 24. sfxattachment.xml (1182 bytes)
**Propriedades:** power, activetime, soundset, tech, placement, sfxattachment, sfxprotoid, icon, usedicon, name, type, techname, listenertype, playdelay, forceonmap, CeaseFire, Peace, GodPowerStart, StartSound, AllExceptCaster, CeaseBirth, StartSound, All, CeaseFireExist, ExistSound, All, GodPowerEnd, EndSound, All, skip, AbstractSettlement, ...
**Valores numéricos:** 60.0, 12.0
**Valores string:** Cease Fire, Ceasefire Effect, Stop Combat, god power cease fire icon, god power cease fire icon done

### 25. shutdowntime.xml (1170 bytes)
**Propriedades:** power, activetime, builduptime, shutdowntime, powerblocker, lightset, tech, cricketsound, soundset, placement, ...
**Valores numéricos:** 60.0, 6.0, 3.0, -1
**Valores string:** Eclipse Active, god power eclipse icon, god power eclipse icon done

### 26. tornadobirth_wav.xml (514 bytes)
**Propriedades:** power, activetime, startsound, unitspersecond, inportal, outportal, name, type, techname, tornadobirth.wav, Tunnel, Tunnel, ...
**Valores numéricos:** 30.0, 0.3
**Valores string:** Dwarven Tunnel, shifting sands, Dwarven Tunnel

### 27. unitwaterbaseproto.xml (982 bytes)
**Propriedades:** power, activetime, unitproto, unitbaseproto, unitwaterproto, unitwaterbaseproto, placement, soundset, recharges, rechargetime, ...
**Valores numéricos:** -1, 2, 120
**Valores string:** Audrey Base, Audrey Water, Audrey Water Base

### 28. usetargetunitpositionforplacement.xml (1576 bytes)
**Propriedades:** power, activetime, placement, minimapeventtime, abstractplacementtargettype, attachproto, createunit, soundset, icon, usedicon, name, type, techname, forceonmap, matchtype, ally, allowgaia, usetargetunitpositionforplacement, sendalertto, quantity, minradius, maxradius, pattern, norotate, delay, listenertype, Sentinel, TempUnit, sentinel, unit, AbstractSettlement, ally, 4, 16, 20, symmetric, GodPowerStart, StartSound, AllExceptCaster, SentinelBirth, StartSound, IfOnScreenAlly, ...
**Valores numéricos:** -1, 1, 10.0, 0.0
**Valores string:** Settlement Level 1, Citadel Center, Sentinel Base, Sentinel Main, god power sentinel icon, god power sentinel icon done

### 29. vortexfinishlinkedproto.xml (2044 bytes)
**Propriedades:** power, activetime, initialdelay, uniteffecttime, dropintervalmin, dropintervalmax, ignoreradius, vortexstartproto, vortexfinishproto, vortexstartlinkedproto, vortexfinishlinkedproto, vortexlandingproto, soundset, liftsoundset, dropsoundset, landsoundset, placement, abstractattacktargettype, reveallos, unitaitype, recharges, rechargetime, name, type, techname, listenertype, forceonmap, radius, Vortex, Vortex, vortex, GodPowerStart, StartSound, AllExceptCaster, VortexStart, StartSound, Caster, GodPowerEnd, EndSound, All, VortexLift, VortexDrop, VortexLand, full, LogicalTypeAffectedByVortex, Earthquake, ...
**Valores numéricos:** -1, 0.0, 1.0, 0.1, 0.5, 20.0, 30.0, 2, 60
**Valores string:** Vortex start, Vortex finish, Vortex start linked, Vortex finish linked, Vortex landing, Revealer To Player

---

## Propriedades Comuns a Todos os God Powers

As seguintes propriedades aparecem em praticamente todos os arquivos ES XML de god powers:

| Propriedade | Descrição | Tipo Típico |
|-------------|-----------|-------------|
| `power` | Nome identificador do god power | string |
| `activetime` | Tempo de ativação em segundos | float |
| `placement` | Tipo de colocação (skip, point, unit, area) | string |
| `soundset` | Conjunto de sons para o poder | string |
| `icon` | Ícone na interface | string |
| `usedicon` | Ícone quando já usado | string |
| `name` | Nome de exibição | string |
| `type` | Tipo do poder | string |
| `techname` | Tech que desbloqueia | string |
| `forceonmap` | Força colocar no mapa | bool |
| `radius` | Raio de efeito | float |
| `minimapeventtime` | Tempo mínimo para evento no minimapa | float |
| `rechargetime` | Tempo de recarga | float |
| `recharges` | Número de recargas | int |

---

## XS Functions de God Power (reais)

```c
// Invoca God Power via script
void trInvokeGodPower(int player, string godPowerName, vector targetPos);

// Verifica se player tem GP disponível
bool trPlayerHasGodPower(int player, string godPowerName);

// Obtém cooldown restante
float trGetGodPowerCooldown(int player, string godPowerName);
```

---

## Validador

Ver `scripts/validar_godpower.py` (a criar) — valida protox entries de GodPower.

### Uso:
```bash
python validar_godpower.py /sdcard/aom/data/protox.Voobly\ Balance\ Patch\ 6.0.6.0.1 --list-gps
python validar_godpower.py meu_gp.xml --check-balance
```

---

## Referências Externas

- **AOMEd God Power Editor** — Editor visual (se disponível)
- **AoM Heaven God Powers Wiki** — Lista completa com stats
- **godpowers.bar** — Extração com `extrair_bar_universal.py` para ver partículas
- **ES XML GodPower Spec** — Formato interno (reverse-engineered)

---

## Como Extrair e Analisar os Arquivos .bar

```bash
# Extrair todos os arquivos de um .bar
python3 scripts/extrair_bar_universal.py /sdcard/aom/god\ powers/godpowers2.bar ./saida_godpowers2/

# Analisar um arquivo ES XML específico
python3 scripts/analisar_es_xml_final_v2.py ./saida_godpowers2/Seize_Fire_Nomad.xml

# Analisar todos os arquivos de uma pasta
python3 scripts/analisar_es_xml_final_v2.py ./saida_godpowers2/ --output relatorio.json --markdown relatorio.md
```

---

**Nota:** Os 12 arquivos `.bar` restantes (models, textures, sounds, anim, scenarios) contêm dados binários puros (modelos 3D, texturas, áudio, animações, cenários) que requerem engenharia reversa adicional para extrair arquivos individuais. Os arquivos `.xs`/`.xml` de triggers, IA e RMS ficam soltos nas pastas `trigger/`, `trigger2/`, `ai/`, `ai2/`, `rm/`, `rm2/` — não empacotados dentro de `.bar`.

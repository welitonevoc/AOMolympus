# data e data2 — /sdcard/Extraido — Especialista Completo

## Estatísticas
- data: 126 arquivos
- data2: 135 arquivos (9 a mais que data)
- data é subconjunto de data2 (100% dos arquivos de data existem em data2)

## Arquivos únicos do data2 (9 extras)
learn to play.xmb, main campaign.xmb, proto101x.xmb, protox.xmb, relics2.xmb, techtree101x.xmb, techtreex.xmb, test campaign.xmb, uiimagedialog.xmb, uistrategicmap.xmb, upmpsetupfinal.xmb

## Formato .xmb (ES XML binário Ensemble Studios)
- Header 8 bytes: "l33t" (4 bytes) + versão uint32 LE (4 bytes)
- Offset 8+: dados zlib (0x78 0x9C)
- Descomprimido: ES XML em UTF-16LE (schema + dados binários mistos)
- Descompressão Python: zlib.decompress(data[8:])

## Arquivos de texto legível
- moods.txt (data): Age 0, Population 0 10 -2 / Population 1 20 8 / Population 2 1000 18
- unitaitypes.txt (data): tipos de IA (Passive, Civilian, Scout, HandCombative, etc.)

## Arquivos .xmb principais
proto.xmb (132KB), techtree.xmb (44KB), majorgods.xmb, minorgods.xmb, resources.xmb (618 bytes), relics.xmb (938 bytes), armybanner.xmb, buttonsets.xmb, clifftypes.xmb, combatcomparison.xmb, commandpanel.xmb, corpsedecay.xmb, defaultkeymap.xmb, dialogtest.xmb, faketechtreecosts.xmb, forest.xmb, heronames.xmb, icons.xmb, lightning.xmb, meteor.xmb, objectives.xmb, playercolors.xmb, predefinedchats.xmb, skies.xmb, unittransform.xmb, waterbodies.xmb, + dezenas de ui*.xmb

## Imagens
minimapbackground.tga, terrain1.tga

## Campos principais do proto (extraídos de proto.xmb real)
dbid, displaynameid, editornameid, icon, portraiticon, initialhitpoints, maxhitpoints, los, obstructionradiusx/z, maxvelocity, movementtype, turnrate, bountyfactor, minimapcolor, heightbob, unittype, flag, action, param, deadreplacement, trainpoints, soundvariant, buildingworkrate, idletimeout, unitaitype, buildpoints, armor, rollovertextid, bounty, projectileprotounit, tech, maxcontained, contain, initialresource, buttonpos, command, cost, buildlimit, footprint, populationcount, allowedage, rechargetime, carrycapacity, train, allowedculture, populationcapaddition, deathmessage, socketprotounit, cultureicon, autoattackrange, version, name

## Culturas: 0=Greek, 1=Egyptian, 2=Norse, 3=Atlantean, 4=Chinese
## Idades: 1=Archaic, 2=Classical, 3=Heroic, 4=Mythic, 5=Titan
## Recursos: 0=Food, 1=Wood, 2=Gold, 3=Favor, 4=Population

## Reference no skill
Arquivo: aom-especialista-completo/references/data_sistema.md (19 KB, completo com inventário, formato, campos, pipeline Godot, armadilhas)

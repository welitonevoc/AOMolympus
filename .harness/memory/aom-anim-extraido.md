# anim e anim2 — /sdcard/Extraido

## Estatísticas
- anim: 876 arquivos _anim.txt
- anim2: 1068 arquivos _anim.txt
- anim2 contém 100% de anim + 192 arquivos extras (conteúdo The Titans: Atlantes, Titanes, efeitos de deus menor, estátuas, etc.)

## Formato dos arquivos _anim.txt
- `import X_anim.txt`: carrega defines compartilhados (escudos, armas, cabeças)
- `define Nome { ... }`: define uma parte/hotspot reutilizável com versões por idade/tech (TechLogic)
- `anim Nome { ... }`: define uma animação (Idle, Walk, Attack, Death, Flail, Bored, Recover, Gore, Cinematic)
- `SetSelector { }`: bloco de seleção lógica aninhável (CinematicLogic, ContainLogic, TechLogic)
- `set hotspot { version { Visual ... connect ... } }`: aplica visual e conecta partes (RightHand, LeftForearm, TopOfHead, FRONTABDOMEN)
- `VisualGranny Nome`: animação .gr2
- `tag Attack 0.49 true`, `tag FootstepLeft 0.00 true`, `tag GenericSound 0.40 true`, `tag SpecificSoundSet ...`: eventos temporais na animação
- `ReplaceTexture A/B`: troca de textura por idade (Standard → Copper/Bronze/Iron)

## Exemplos lidos
- hoplite_anim.txt (anim): Head com 4 versões, Attack A/B com tags, Death com MaleDeath
- ajax_anim.txt (anim): herói com efeitos de glowe alma, dezenas de animações cinemáticas nomeadas
- katapeltes_anim.txt (anim2): Ulfsark nórdico, importa Atlantis_Mace e Large_Norse_Shield

## Referência
Relatório completo salvo como artifact: cca05014-39f5-4185-9b42-f7ad68edbf8e

# anim e anim2 — /sdcard/Extraido — Especialista Completo

## Estatísticas
- anim: 876 arquivos _anim.txt
- anim2: 1068 arquivos _anim.txt
- anim2 contém 100% de anim + 192 arquivos extras (conteúdo The Titans: Atlantes, Titanes, efeitos de deus menor, estátuas, etc.)

## Formato dos arquivos _anim.txt (documentado em references/anim_sistema_completo.md)
- `import X_anim.txt`: carrega defines compartilhados
- `define Nome { ... }`: parte/hotspot reutilizável com versões por idade/tech (TechLogic)
- `anim Nome { ... }`: animação (Idle, Walk, Attack, Death, Flail, Bored, Recover, Gore, Cinematic)
- `SetSelector { }`: seleção lógica aninhável (CinematicLogic, ContainLogic, TechLogic)
- `set hotspot { version { Visual ... connect ... tag ... } }`: aplica visual, conecta partes, eventos
- `VisualGranny Nome`: animação .gr2; `Visual Caminho Nome`: modelo/textura estático
- `connect Parte hotspot`: conecta parte ao modelo (RightHand, LeftForearm, TopOfHead, FRONTABDOMEN)
- `tag Attack 0.49 true`, `tag FootstepLeft 0.00 true`, `tag GenericSound 0.40 true`, `tag SpecificSoundSet Nome`
- `ReplaceTexture A/B`: troca de textura por idade

## Fluxo de execução
1. Carrega _anim.txt da unidade (+ imports)
2. Resolve partes via define
3. Seleciona versão por TechLogic (idade/upgrade)
4. Toca animação Granny e aplica conexões connect
5. Dispara eventos tag nos tempos marcados
6. Monta partes hierarquicamente

## Exemplos lidos
- hoplite_anim.txt (anim): Head com 4 versões, Attack A/B com tags, Death com MaleDeath
- ajax_anim.txt (anim): herói com efeitos de glowe alma, dezenas de animações cinemáticas nomeadas
- katapeltes_anim.txt (anim2): Ulfsark nórdico, importa Atlantis_Mace e Large_Norse_Shield

## Diferenças anim vs anim2
anim2 adiciona 192 arquivos: Atlantes (barracks atlantean, fire ship atlantean, transport ship atlantean, villager atlantean...), Titanes (titan atlantean, titan kronos, titan gaia, titan prometheus, titan death...), efeitos de deus menor (implode, vortex, timeshift...), monstros (behemoth, dryad, nereid, phoenix...), estátuas de monstros, portões tartáreas, árvores de ambiente, UI atlanteana, etc.

## Reference no skill
Arquivo: aom-especialista-completo/references/anim_sistema_completo.md (24 KB, completo com todos os comandos, exemplos linha por linha, fluxo de execução, checklist de implementação e categorização completa)

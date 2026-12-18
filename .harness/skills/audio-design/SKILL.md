---
name: audio-design
description: Áudio do Olympus: AudioDirector, sons 3D, catálogo de sons e limites para mobile. Use ao adicionar ou ajustar sons.
---

# Design de Áudio

**Arquivos:** `scripts/audio/audio_director.gd` (Autoload `AudioDirector`), catálogo de sons em `data/` e `audio/`.

## Regras
- Toque sons pelo `AudioDirector` (por exemplo `AudioDirector.play_sfx_3d("unit_death", posição, pantheon_id)`), nunca criando `AudioStreamPlayer` solto em cada unidade.
- Sons 3D: `AudioStreamPlayer3D` com `max_distance` e atenuação definidos; sons de UI em 2D.
- **Limitar polifonia** por tipo de som (por exemplo, no máximo 4 "golpe" ao mesmo tempo) e usar *pool* de players.
- Barras (buses) separadas: Música, SFX, UI, Voz. O volume do jogador controla cada uma.
- Formato: OGG para música, WAV curto para efeitos. Mantenha arquivos pequenos (celular).
- Variar o tom (`pitch_scale` ±5%) em sons repetidos para não soar mecânico.
- Unidades grandes (titã, Colossus): som grave e curto de passo ligado à animação, volume proporcional ao tamanho.

## Dados originais
Nomes e bancos de som do AoM: `.harness/skills/aom-especialista-completo/references/sounds_sistema.md`.

## Checklist
- [ ] Som novo registrado no catálogo.
- [ ] Sem estouro de volume (clipping).
- [ ] Testado com muitas unidades atacando ao mesmo tempo.

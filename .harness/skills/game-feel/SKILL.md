---
name: game-feel
description: Sensação de jogo (game feel): feedback de impacto, câmera, tweens, hit-stop e partículas baratas para mobile.
---

# Game Feel

Objetivo: cada ação importante deve ser **vista, ouvida e sentida**, sem pesar no celular.

## Receitas baratas
- **Impacto:** escala rápida (1.0 → 1.08 → 1.0 em 0,12 s) com `create_tween()` + som curto.
- **Tremor de câmera:** amplitude proporcional ao tamanho da unidade (titã > soldado), 0,15–0,4 s, com decaimento.
- **Hit-stop:** pausa de 0,03–0,06 s na animação do atacante em golpes fortes. Não use `Engine.time_scale` global.
- **Flash de dano:** `emission` do material sobe e volta em 0,1 s (use `set_surface_override_material`).
- **Poeira/partículas:** `CPUParticles3D` curtas e com poucas partículas. Evite `GPUParticles3D` em massa.
- **Morte de unidade grande:** queda + tremor + poeira, depois afundar e remover (nunca `queue_free()` seco).

## Regras
- Nenhum efeito pode bloquear o gameplay nem alterar valores de combate.
- Todo efeito tem duração fixa e se remove sozinho.
- Teste no aparelho: se o FPS cair, reduza partículas antes de cortar o efeito.

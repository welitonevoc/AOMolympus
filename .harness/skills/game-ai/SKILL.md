---
name: game-ai
description: IA de inimigos do Olympus: máquina de estados, tomada de decisão em intervalos, uso de scripts/ai. Use ao mexer em comportamento de IA.
---

# IA de Jogo

**Arquivos:** `scripts/ai/enemy_ai_controller.gd`, `ai_economy_manager.gd`, `ai_military_manager.gd`, `ai_personality_profiles.gd`, `ai_god_power_evaluator.gd`.

## Princípios
- **Decidir em intervalos**, não todo frame: timer de 0,25–1,0 s por unidade/grupo, com deslocamento aleatório para não decidir todos juntos.
- Estados explícitos (`enum Estado`) com transição em um só lugar. Sem `if` aninhado espalhado.
- Separar: **o que fazer** (economia, militar, poderes) de **como fazer** (mover, atacar), que fica em `unit_actor.gd`.
- Personalidades por dados (`ai_personality_profiles.gd`), não por código duplicado.
- Orçamento por frame: limitar quantas decisões/buscas por quadro. Celular não aguenta varrer todas as unidades.
- Determinismo: use um gerador de números aleatórios com semente se for preciso reproduzir bugs.

## Dados do jogo original
Para custos, força e tempos, consulte `.harness/skills/aom-especialista-completo/` (IA em `references/ai_sistema.md`) antes de inventar números.

## Checklist
- [ ] Nenhuma busca em todos os nós por frame.
- [ ] Sem estado preso: toda saída de estado tem condição de fim.
- [ ] Testado com 50+ unidades no aparelho.

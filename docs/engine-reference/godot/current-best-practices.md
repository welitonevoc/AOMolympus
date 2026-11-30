# Boas práticas — Godot 4.8-beta4 (GDScript)

Regras de projeto. Itens marcados como "projeto" são decisões internas do Olympus, não recomendações da engine.

- Tipagem estática em variáveis, parâmetros e retornos (projeto).
- `await` para sinais, timers e tweens; `Callable` para conexões de sinal.
- `@export` com tipos e `@export_range` para valores ajustáveis por designers (projeto).
- Nós referenciados com `@onready` e nomes únicos `%Nome` (projeto).
- Resources (`.tres`) para dados em vez de dicionários (projeto).
- Cenas `.tscn` editadas preferencialmente pelo editor. A partir da 4.6, cenas gravam IDs únicos de nó: não copie blocos de nó com `unique_id` (ver `.claude/rules/scene-files.md`).
- Depois de editar cena ou resource à mão, rodar `godot --headless --path . --import` e abrir a cena uma vez.
- Em betas, fazer backup ou usar controle de versão antes de atualizar projetos (aviso oficial dos dev snapshots).

## Pendente

Convenções de cena, política de autoloads e ferramenta de testes do time. Ver `PENDENTE.md`.

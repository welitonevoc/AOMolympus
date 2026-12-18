---
name: godot-signals-groups
description: Sinais e grupos no Godot 4 para desacoplar unidades, UI e mundo. Use ao conectar sistemas ou notificar muitos nós.
---

# Sinais e Grupos

## Sinais
- Declare no emissor: `signal vida_mudou(atual: float, maximo: float)`.
- Conecte com Callable: `unit.vida_mudou.connect(_on_vida_mudou)`.
- Conecte uma vez só: `if not unit.vida_mudou.is_connected(_on_vida_mudou):`.
- Para nós que morrem, use `CONNECT_ONE_SHOT` ou desconecte em `_exit_tree()`.
- Quem emite não deve conhecer quem escuta. A UI escuta a unidade, nunca o contrário.

## Grupos
- `add_to_group("units")`, `is_in_group()`, `get_tree().call_group("selected", "refresh")`.
- Grupos usados no jogo devem ser constantes em um só lugar, não strings soltas.
- `get_nodes_in_group()` cria um array novo. Não chame todo frame: guarde o resultado e atualize por evento.

## Checklist
- [ ] Todo `connect` tem o `disconnect` ou vida curta equivalente.
- [ ] Nenhuma checagem de grupo dentro de `_process` sem necessidade.
- [ ] Sinal novo documentado com comentário `##`.

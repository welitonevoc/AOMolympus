---
name: godot-nodes-scenes
description: Organização de cenas e nós 3D no Godot 4 para o Olympus (Node3D, instanciamento, ciclo de vida, Autoloads).
---

# Nós e Cenas

## Estrutura do projeto
- Cenas em `scenes/`, scripts em `scripts/`. Mundo: `scripts/world/battle_world.gd`; entidades: `scripts/entities/unit_actor.gd`, `building_actor.gd`.
- Autoloads em `project.godot` (`ModelLibrary`, `GameState`, `PantheonCatalog`, `AudioDirector`, ...). Não crie `class_name` com esses nomes.

## Regras
- Composição: cena pequena por responsabilidade; filhos específicos em vez de um script gigante.
- Instanciar: `var n := cena.instantiate() as Node3D`, depois `add_child(n)` e só então definir `global_position`.
- Remover: `queue_free()`. Antes de usar nó guardado, `is_instance_valid(n)`.
- Não depender de caminho fixo longo (`$"../../X"`). Receba por `@export var alvo: Node3D` ou sinal.
- `_ready()` para configurar, `_process(delta)` só quando for realmente necessário (`set_process(false)` quando ocioso).
- Física: `CharacterBody3D` + `move_and_slide()`; colisão por camadas, não por nome.

## Mobile
- Menos nós por unidade. Evite `Light3D` e `GPUParticles3D` por unidade.
- Use LOD/visibilidade para unidades longe da câmera.

## Checklist
- [ ] Cena abre sem erro no editor.
- [ ] `.tscn` referencia só arquivos que existem (o verificador checa).

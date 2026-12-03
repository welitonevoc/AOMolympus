---
name: godot-gdscript
description: Padrões de GDScript 2.0 (Godot 4) do Olympus: tipagem, sintaxe correta, erros comuns de Godot 3 e desempenho mobile. Use em qualquer edição de .gd.
---

# GDScript 2.0 — Olympus

**Arquivos típicos:** `scripts/**/*.gd`. Validador: `python3 scripts/pipeline/verify_olympus.py`.

## Sempre
- Tipar variáveis, parâmetros e retornos: `var hp: float = 100.0`, `func hit(d: float) -> void:`.
- `@export`, `@onready`, `@tool` (nunca `export var`, `onready var`, `tool`).
- Sinais: `signal morreu` e `alvo.morreu.connect(_on_morreu)`.
- `await get_tree().create_timer(1.0).timeout` no lugar de `yield`.
- `scene.instantiate()`, `randf_range()` / `randi_range()`, `Time.get_ticks_msec()`.
- Enum: `valor as MeuEnum` (nunca `MeuEnum(valor)`).
- `String(node.name)` antes de métodos de String (`name` é StringName).
- Material de superfície: `mesh.surface_get_material(i)` ou `mi.get_surface_override_material(i)`.
- `class_name` nunca igual a um Autoload do `project.godot`.
- Após `await`, conferir `is_instance_valid(self)` antes de usar o nó.

## Errado → Certo
| Errado (Godot 3) | Certo (Godot 4) |
|---|---|
| `yield(get_tree(), "idle_frame")` | `await get_tree().process_frame` |
| `Scene.instance()` | `Scene.instantiate()` |
| `rand_range(a, b)` | `randf_range(a, b)` |
| `OS.get_ticks_msec()` | `Time.get_ticks_msec()` |
| `n.connect("x", self, "_f")` | `n.x.connect(_f)` |
| `KinematicBody` / `Spatial` | `CharacterBody3D` / `Node3D` |

## Desempenho (celular)
- Não criar arrays, strings ou nós a cada frame em `_process`/`_physics_process`.
- Guardar referências (`@onready`) em vez de `get_node()` repetido.
- Preferir sinais a verificar estado todo frame.

## Não fazer
- Editar arquivo fora dos listados no card.
- Usar API que você não tem certeza que existe no Godot 4. Confira a documentação.

# APIs depreciadas e formas corretas — Godot 4.8-beta4

## Padrões de Godot 3 que continuam proibidos (confirmados pela documentação de Godot 4)

| Não usar | Usar |
|----------|------|
| `yield(...)` | `await` |
| `connect("sinal", obj, "metodo")` (string) | `sinal.connect(callable)` |
| `export var x` | `@export var x` |
| `onready var x` | `@onready var x` |
| `tool` (linha única) | `@tool` |

## Herdadas da 4.6 (ainda não reconfirmadas na 4.8)

| Antes | Agora |
|-------|-------|
| `AnimationPlayer.current_animation: String` | `StringName` |
| `AnimationPlayer.autoplay: String` | `StringName` |
| `AnimationPlayer.get_queue(): PackedStringArray` | `StringName[]` |
| `SpringBoneSimulator3D.BoneDirection` | `SkeletonModifier3D.BoneDirection` |
| `SpringBoneSimulator3D.RotationAxis` | `SkeletonModifier3D.RotationAxis` |
| `FileAccess.create_temp(mode_flags: int)` | `mode_flags: FileAccess.ModeFlags` |

## Lista de depreciações da 4.8

Pendente. Ver `PENDENTE.md`.

---
name: godot-ui-control
description: Interface mobile em Control no Godot 4: âncoras, containers, toque, área segura e tema. Use em mobile_hud, battle_hud, menus.
---

# UI com Control (mobile)

**Arquivos típicos:** `scripts/ui/mobile_hud.gd`, `battle_hud.gd`, `command_panel.gd`, `main_menu.gd`, `scenes/*.tscn`, `themes/`.

## Regras
- Layout por **âncoras e Containers** (`VBoxContainer`, `MarginContainer`, `GridContainer`). Evite posição em pixels fixos.
- Área de toque mínima de **48 px** (ideal 56) em botões de comando.
- Respeitar a área segura (notch): `DisplayServer.get_display_safe_area()`.
- `mouse_filter = MOUSE_FILTER_IGNORE` em painéis decorativos, para não bloquear toque no mundo.
- Tema único em `themes/`. Não definir cor e fonte em cada botão.
- Atualize por sinal (`vida_mudou`, `recursos_mudaram`), não por polling todo frame.
- Texto curto. Ícone + número vence frase.

## Teste obrigatório
- Retrato e paisagem; tela pequena (celular) e grande (tablet).
- Toque com o polegar nas bordas: nada importante cobrido.

## Não fazer
- `get_node()` em cadeia para alcançar a UI de outro sistema. Use sinais.
- Criar/destruir dezenas de Controls por frame. Reaproveite (pool).

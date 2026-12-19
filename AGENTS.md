# Age of Mythology: Olympus — AGENTS.md

> Versão 3.0. Regra de ouro: **AgEnFK não trava o trabalho**. Se ele falhar, siga sem card.

RTS mitológico 3D em Godot 4 para Android (celular e tablet). Godot 4.x Mobile Renderer, GDScript 2.0 tipado, APK/AAB.

Workspace: `/storage/emulated/0/Documents/age of mythology olympus`
Código e identificadores em inglês; documentação, commits e respostas em português.

---

## 1. Fluxo

1. **Entenda** o pedido: objetivo, arquivos e restrições. Pedido vago → uma pergunta objetiva e declare a suposição.
2. **Skill**: para código ou dados, carregue a skill antes de planejar ou editar. Dúvida → `gamedev-router`. Se for código/dados e não houver skill, pare e avise.
3. **Planeje**: passos numerados, arquivos exatos, como validar. Máximo 3 arquivos.
4. **Edite** só esses arquivos.
5. **Valide** (seção 4) e commite (seção 5).

---

## 2. Regras

- Só `develop`. Nunca commit, push ou merge em `main`.
- Nunca `git add -A`, `--force` ou reescrever histórico enviado. Rollback = `git revert`.
- Máximo 3 arquivos por tarefa. Arquivo fora do escopo: não edite, avise.
- Nunca commite com `verify_olympus.py` falhando. Máximo 3 tentativas; na 4ª, pare.
- Não invente dados do AoM (seção 3). `/sdcard/aom` é somente leitura.
- Nunca dois agentes no mesmo arquivo ao mesmo tempo.
- Nunca commit `.env`, chaves de API ou segredos.
- O verificador é estático: para IA e combate, teste manual no aparelho ou use cena de teste.

### Regras de Godot 4 (o verificador cobre)

- `mesh.surface_get_material(i)` ou `get_surface_override_material(i)` — nunca `mesh.get_surface_material(i)`.
- `class_name` diferente de todo Autoload do `project.godot`.
- `x as MeuEnum` — nunca `MeuEnum(x)`.
- `String(node.name)` antes de métodos de `String` em `StringName`.
- Sempre tipar variáveis e retornos.

---

## 3. Dados do AoM

- Modelos: `/sdcard/aom/` (somente leitura). Dados originais: `/sdcard/aom/data/*.bar`.
- `/sdcard/age of mythology olympus/Extraido/` **não existe** hoje; não assuma que existe.
- Comece por `aom-especialista-completo` (skill e `references/`). O valor extraído do original prevalece sobre a skill; pastas `*2` (The Titans) prevalecem sobre a base.
- Caminho inexistente ou dado divergente: avise, não preencha de memória. Se a skill estiver errada, corrija em commit separado `docs(skill): ...`.

---

## 4. Validar

1. `python3 scripts/pipeline/verify_olympus.py` → **0 erros**. Estado atual: 0 erros e 2 avisos conhecidos (texturas do avatar de Zeus).
2. Se mexeu em `scripts/`, `scenes/` ou `models/civilizations/`: `bash sync-to-device.sh`.
3. Teste o que foi pedido no aparelho (UI, jogo ou build).
4. Performance (meta): 30 FPS estáveis em aparelho médio (25 mínimo), ≤ 300 draw calls, memória estável entre partidas. Degradação deve ser reportada no commit.

---

## 5. Commit e push

`git add <arquivos>` explícito. Formato:

```
feat(ui): ancorar botão construir em telas pequenas

- Botão usava posição fixa e saía da tela abaixo de 720p; agora usa anchors
- scripts/ui/mobile_hud.gd
- Testado: verificador 0 erros; celular pequeno e tablet
Card: nenhum (AgEnFK desativado)
```

Tipos: `feat`, `fix`, `refactor`, `docs`, `chore`, `perf`; área em minúsculo.

`git branch --show-current` deve mostrar `develop`, então `git push origin develop`.

- Conflito: não force; resolva ou avise.
- Commit ruim já enviado: `git revert <hash>`.
- O hook `commit-msg` exige a linha `Card:` — mantenha a acima.

---

## 6. AgEnFK (opcional)

- O que: gestão de cards/tarefas. Wrapper `./agenfk` na raiz; build em `/data/user/0/com.androidharness.app/files/linux/agenfk-src`; dashboard `http://localhost:3000`.
- Use **só** se o dono autorizar. Modo padrão: desativado, sem cards e sem gatekeeper.
- **Nunca bloqueia trabalho**: se a CLI ou um hook falhar, continue sem card e mencione isso no commit ou na resposta. Não pare por causa dele.
- Use apenas o CLI (`agenfk list`, `create`, `verify`). Não leia `.agenfk/db.sqlite` nem use `curl`.
- Antes de desativar ou desinstalar: `cp -r .agenfk .agenfk.bak`. Para desligar, desligue no próprio AgEnFK — não apague a pasta.
- Cards servem para trabalho grande ou multi-arquivo, e só se você pedir.

---

## 7. Skills

- `.harness/skills/<nome>/SKILL.md`, índice em `.harness/skills/README.md`.
- Carregue com `skill_view(name=...)` antes de planejar ou editar código. Referências: `file_path="references/..."`.
- Escolha pela intenção; a mais específica vence. Máximo 1 principal e 2 de apoio.
- Comuns: `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-ui-control`, `game-ui-ux`, `game-ai`, `game-feel`, `audio-design`, `aom-especialista-completo`, `balance-check`, `perf-profile`, `android-build`.

---

## 8. Hooks de git (já instalados)

- `pre-commit`: bloqueia commit em `main`.
- `commit-msg`: exige `tipo(área): resumo` + linha `Card:`.
- `pre-push`: bloqueia `main` e push não fast-forward.
- Reinstale com `bash scripts/hooks/install_hooks.sh`.
- Se um hook do AgEnFK bloquear sem necessidade, desative esse hook — não mude o commit para passar por ele. A regra de não usar `--force` continua.

---

## Changelog

- **3.0:** doc enxuto; AgEnFK opcional e não bloqueante; caminho correto `/sdcard/aom`; verificador validado (0 erros); hook `Card:` explicado.
- **2.2:** modo AgEnFK `desativado`; separação entre regras de jogo e de gestão.

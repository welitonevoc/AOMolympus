# Age of Mythology: Olympus — Governança CEO + AgEnFK

> **Versão:** 2.2 | **Atualizado:** 2026-12-06
> Se sua cópia não tem essa versão, releia o arquivo antes de agir.

> **MODO DO AGENFK: `desativado`** (troque para `ativo` aqui se o dono decidir voltar a usar o AgEnFK)
> - `ativo`: valem R3 e R4, cards e gatekeeper.
> - `desativado`: **ignore** cards, `agenfk` e gatekeeper (R3, R4, passos de card). Continuam valendo todas as outras regras (branch `develop`, commit no formato, `verify_olympus.py`, nada de `--force`). No commit, escreva `Card: nenhum (AgEnFK desativado)`.
> - Atenção: esta chave só muda o que as IAs fazem. Se o AgEnFK continuar instalado com hook/bloqueio, ele precisa ser desligado **nele mesmo** (seção 2.1).

RTS mitológico 3D nativo em Godot 4 para celulares e tablets Android.
Engine: Godot 4.x (Mobile Renderer) | Linguagem: GDScript 2.0 tipado | Plataforma: Android (APK/AAB via Termux/AGY)

---

## 0. Checklist Rápido (leia primeiro)

1. **ENTENDA** o pedido: leia todos os detalhes, a ideia, o objetivo, os arquivos e as restrições (seção 3).
2. **SELECIONE A SKILL** certa para o pedido e carregue com `skill_view` (seção 3). **Nada de plano ou edição antes disso.**
3. **DECLARE** a seleção no formato obrigatório (seção 3).
4. **PLANEJE** usando as instruções da skill carregada.
5. (Modo `ativo`) Garanta um card AgEnFK e rode `agenfk gatekeeper --intent "<resumo>" --item-id <id>` **antes de editar**.
6. **EXECUTE** seguindo a skill. Edite só os arquivos do card (máx. 3).
7. Rode `python3 scripts/pipeline/verify_olympus.py`. Precisa dar **0 erros**.
8. Se mexeu em `scripts/`, `scenes/` ou `models/civilizations/`: `bash sync-to-device.sh`.
9. `git add <arquivos do card>` → commit no formato da seção 9 → `git push origin develop`.
10. Dúvida crítica ou bloqueio: **pare e avise o CEO** (seção 2).

---

## 1. Regras Absolutas (valem para todos, sempre)

- **R1.** Nunca commitar, fazer push ou merge na `main`. Só `develop`. Confira com `git branch --show-current`.
- **R2.** Nunca usar `git add -A`, `git add .`, `--force` ou reescrever histórico enviado.
- **R3.** (modo `ativo`) Nunca editar **código do jogo** sem `agenfk gatekeeper` aprovado para o card. Se o gatekeeper bloquear, siga a seção 2.1; **não** contorne editando por outro caminho. Arquivos de documentação, skills (`.harness/skills/`), receitas (`recipes/`) e `work/` podem ser editados sem gatekeeper **apenas se o dono autorizar** nesta frase: _autorizado: não_ (troque para _sim_ para liberar).
- **R4.** AgEnFK **somente via CLI `agenfk`**. Nunca `curl`, nunca ler `.agenfk/db.sqlite`.
- **R5.** `/sdcard/age of mythology olympus/Extraido/` e `/sdcard/aom/` são **somente leitura**.
- **R6.** Nunca inventar valores do AoM original. Consulte a seção 10.
- **R7.** Nunca duas frentes no mesmo arquivo ao mesmo tempo.
- **R8.** Nunca commitar com `verify_olympus.py` falhando.
- **R9.** Nunca commitar assets originais do AoM em repositório público (seção 12).
- **R10.** **Nunca planejar, responder tecnicamente ou editar antes de selecionar e carregar a skill** (seção 3). Selecionar só pelo nome, sem ler o `SKILL.md`, não conta.

---

## 2. Quando Parar e Avisar o CEO

Pare, não edite mais nada e reporte quando:

- A skill necessária não existe ou não carrega com `skill_view`.
- Nenhuma skill do catálogo (seção 4) se aplica a um pedido de código ou de dados.
- Um caminho de `/sdcard/age of mythology olympus/Extraido/` ou `/sdcard/aom/` não existe.
- A tarefa exige mais de 3 arquivos ou um arquivo da outra frente.
- Você está em branch diferente de `develop`.
- `git pull` ou `git push` falha por conflito.
- `verify_olympus.py` continua falhando após 3 tentativas de correção.
- Falta informação crítica que nem uma pergunta objetiva resolve.

Formato do aviso:

```
BLOQUEIO: <motivo em 1 linha>
Card: <id ou "sem card">
Skill: <skill em uso ou "nenhuma">
Tentado: <o que você fez>
Preciso de: <decisão ou informação>
```

### 2.1 O gatekeeper bloqueou a edição

1. **Leia a mensagem de erro inteira** e copie para o dono. Não tente adivinhar.
2. Confira o básico, nesta ordem:
   - `agenfk list --project 6b54828f-77d9-4615-95d4-5e7d7f611697` mostra o card? Sem card, crie um mínimo (seção 3).
   - O gatekeeper foi rodado **por esta IA, nesta sessão**, com o `--item-id` do card? A aprovação de outra IA ou de outra sessão pode não valer. Rode: `agenfk gatekeeper --intent "<resumo>" --item-id <id>`.
   - O arquivo que você quer editar está nos **arquivos alvo** do card? Se não, o bloqueio é esperado: peça ao CEO para ajustar o card.
   - O comando `agenfk` roda nesta IA/terminal? Teste `agenfk --help`. Se der "comando não encontrado", o ambiente da IA não enxerga o CLI: avise o dono.
3. Se continuar bloqueado, **pare** (seção 2) com o formato de BLOQUEIO. Não use `curl`, não leia o `db.sqlite` e não edite por script para escapar do bloqueio.

**Para o dono (não é para as IAs):** se o AgEnFK atrapalha mais do que ajuda, em vez de apagar a pasta `.agenfk` (perde os cards):
1. Faça backup: `cp -r .agenfk .agenfk.bak`.
2. Veja `agenfk --help` e a documentação dele para **desativar o gatekeeper/hook** (não sei o comando exato da sua instalação).
3. Troque o `MODO DO AGENFK` no topo para `desativado`.
4. Se algum hook do git ou da IA (OpenCode, Kilo etc.) chamar o `agenfk`, remova só essa chamada.

---

## 3. PROTOCOLO OBRIGATÓRIO: Entender → Selecionar Skill → Planejar → Executar

**Este protocolo roda no início de TODO pedido**, antes de qualquer planejamento, resposta técnica ou ação. Vale para CEO e para frentes executoras.

### Passo 1. Entender o pedido

Antes de escolher qualquer coisa, extraia do pedido:

- **Objetivo:** o que o usuário quer no final?
- **Ideia / detalhes:** comportamento esperado, contexto, referências, restrições.
- **Área afetada:** gameplay, IA, UI, animação, áudio, dados do AoM, build, QA, release, gestão?
- **Arquivos prováveis** e tamanho (pequeno e claro ou grande e vago?).

Se o pedido estiver vago, o **CEO** pode usar `grill-me` (perguntas afiadas) ou `superpowers:brainstorming` para extrair requisitos. Uma frente executora faz **no máximo uma** pergunta objetiva e segue com a suposição declarada.

### Passo 2. Classificar

- **Orquestração:** pedido grande, vago ou multi-área. Quem recebe age como **CEO**, não edita código, cria 1 EPIC + TASKs (1 a 3 arquivos cada) e **seleciona a skill de cada TASK**.
- **Edição direta:** pedido pequeno e claro, arquivos conhecidos. Quem recebe age como **frente executora**.
- **Em dúvida:** trate como orquestração.

### Passo 3. Selecionar a skill

1. Carregue o roteador: `skill_view(name="gamedev-router")`.
2. Cruze o pedido com a **Tabela de Decisão por Intenção** (seção 4.1) e com o catálogo (seção 4.2).
3. Escolha **1 skill principal + até 2 de apoio** (máx. 3). Escolha só as que realmente se aplicam.
4. Se duas skills parecerem servir, prefira a mais específica (ex.: `godot-ui-control` em vez de `godot-gdscript` para um problema de âncora).
5. Carregue **cada** skill escolhida:
   ```
   skill_view(name="<skill>")
   skill_view(name="<skill>", file_path="references/<arquivo>.md")   # quando houver referência do sistema
   ```
6. Se nenhuma skill se aplicar: use `help` para procurar. Se ainda assim nada servir e o pedido for de código ou dados, **pare e avise o CEO**. Não improvise sem skill.

### Passo 4. Declarar a seleção (saída obrigatória, sempre a primeira coisa na resposta)

```
Entendimento: <objetivo em 1 linha>
Classificação: orquestração | edição direta
Motivo: <1 linha>
Skill principal: <nome> — <por que é a melhor>
Skills de apoio: <nomes ou "nenhuma">
Skills carregadas: sim
Arquivos prováveis: <caminhos>
Card: <id existente | será criado>
```

### Passo 5. Planejar

Só agora monte o plano, **seguindo as instruções da skill carregada** (padrões, checklists, comandos). Plano curto: passos numerados, arquivos de cada passo, como validar.

### Passo 6. Executar

Siga a seção 7. Executou, valide (seção 8) e entregue (seção 9).

### Re-seleção durante o trabalho

Repita o protocolo (passos 1 a 4) quando:

- o escopo mudar ou crescer (ex.: era bug de lógica e virou problema de UI);
- aparecer um erro de outra área (ex.: crash de Android durante uma tarefa de gameplay);
- a skill carregada não cobrir o que você precisa.

Declare a nova seleção antes de continuar. Se isso exigir arquivos fora do card, pare e avise o CEO.

### Edição direta sem card

O gatekeeper exige `--item-id`. Sem card, **crie um card mínimo** (TASK) pelo CLI `agenfk` (veja `agenfk --help` para a sintaxe), com arquivos alvo, skill e critério. Só então rode o gatekeeper. Sem exceção.

---

## 4. Catálogo de Skills

### 4.1 Tabela de Decisão por Intenção (consulta rápida)

| Se o pedido é sobre... | Skill principal | Apoio comum |
|---|---|---|
| Bug ou código GDScript, tipagem, erro de sintaxe | `godot-gdscript` | `systematic-debugging` |
| Cenas, nós 3D, instanciação | `godot-nodes-scenes` | `godot-gdscript` |
| Sinais, grupos, desacoplar sistemas | `godot-signals-groups` | `godot-nodes-scenes` |
| Animação, AnimationPlayer/Tree, blend | `godot-animation` | `aom-especialista-completo` (dados de anim) |
| UI mobile, âncoras, toque, safe area | `godot-ui-control` | `game-ui-ux` |
| UX do RTS mobile, seleção, comandos | `game-ui-ux` | `godot-ui-control` |
| IA de inimigos, state machine, alvos | `game-ai` | `godot-signals-groups` |
| Impacto, câmera, tweens, hit-stop, partículas | `game-feel` | `godot-skills:godot-shaders-vfx` |
| Dados do AoM (stats, custos, tech, poderes) | `aom-especialista-completo` | `balance-check` |
| Balanceamento de custo, HP, velocidade | `balance-check` | `aom-especialista-completo` |
| Sons, mixagem, áudio 3D | `audio-design` | `godot-skills:godot-audio` |
| Shaders, VFX, pós-processamento | `godot-skills:godot-shaders-vfx` | `perf-profile` |
| Performance, FPS, memória | `perf-profile` | `godot-skills:*performance*` |
| Mapas, RMS, geração, colocação de objetos | `map-systems` | `godot-nodes-scenes` |
| Especificação de assets de unidade/construção | `asset-spec` | `art-bible` |
| Estilo visual, referências 3D | `art-bible` | `asset-spec` |
| Auditoria de assets/conteúdo | `asset-audit` / `content-audit` | `aom-especialista-completo` |
| Crash, ANR, erro no Android | `android-crash` | `systematic-debugging` |
| Build APK/AAB | `android-build` | `project-settings` |
| Configurar `project.godot`, engine, Android | `project-settings` / `setup-engine` | `android-build` |
| Ambiente, paths, toolchain, diagnóstico | `androidharness-environment` / `linux-env` | `doctor` |
| Git: status, branch, commit, push | `git` | — |
| Docs/API atuais | `web-docs` | — |
| Criar EPIC / stories no AgEnFK | `create-epics` / `create-stories` | `gamedev-router` |
| Verificar se está pronto para o gatekeeper | `gate-check` | — |
| Sprint | `sprint-plan` / `sprint-status` | — |
| Iniciar tarefa / próximo passo | `start` / `next-step` | `gamedev-router` |
| Teste de fumaça / soak no aparelho | `smoke-check` / `soak-test` | — |
| Plano de QA, setup de testes, regressão | `qa-plan` / `test-setup` / `regression-suite` | `test-driven-development` |
| TDD | `test-driven-development` | `test-setup` |
| Bug crítico em produção, patch | `hotfix` / `day-one-patch` | `systematic-debugging` |
| Checklist de lançamento / release | `launch-checklist` / `release-checklist` | — |
| Review de código | `code-review` | `consistency-check` |
| Consistência entre cenas e scripts | `consistency-check` | `code-review` |
| Simplificar código | `simplify-code` | `code-review` |
| Investigar uma hipótese / protótipo | `spike` | — |
| Planejar uma feature | `plan` | `gamedev-router` |
| Depurar sem causa clara | `systematic-debugging` | skill da área |
| Dívida técnica | `tech-debt` | `code-review` |
| Documentar código sem docs | `reverse-document` | — |
| Traduções / idiomas | `localize` | `aom-especialista-completo` (ppdata) |
| Changelog / notas de patch | `write-changelog` / `patch-notes` | `git` |
| Onboarding | `onboard` | — |
| Marcos / retrospectiva | `milestone-review` / `retrospective` | — |
| Requisitos vagos | `grill-me` | `superpowers:brainstorming` |
| Correção mínima e rápida | `caveman-*` (investigate → patch → verify → commit) | `git` |

> Esta tabela é um **atalho**, não substitui ler a skill. Quando a tabela e o `gamedev-router` divergirem, vale o `gamedev-router`.

### 4.2 Catálogo completo

**Bundled (sistema)**

| Skill | Função |
|---|---|
| `caveman-*` | Commit, investigate, patch, review, verify: fluxo de correção minimalista |
| `android-build` / `android-compose` / `android-crash` | Build APK, Jetpack Compose, debug de crash/ANR |
| `grill-me` | Perguntas afiadas para extrair requisitos |
| `architecture-diagram` / `design-tokens` / `popular-web-designs` / `sketch` / `web-design` | Design visual, diagramas, tokens, referências |
| `androidharness-environment` / `linux-env` | Ambiente, paths, toolchain, diagnóstico |
| `git` | Status, branch, commit, push |
| `web-docs` | Busca docs/API atuais |
| `doctor` / `asstest` / `plan` / `review` / `simplify-code` / `spike` / `systematic-debugging` / `test-driven-development` | Workflow de desenvolvimento |

**Workspace (projeto Olympus)**

| Categoria | Skills |
|---|---|
| Core Godot/GDScript | `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-animation`, `godot-ui-control`, `godot-skills:godot-*` (18 sub-skills: architecture, audio, debugging, networking, performance, physics, shaders, state-management, UI, save-systems...) |
| Gameplay / RTS | `aom-especialista-completo` (**principal para dados do AoM**), `game-ai`, `game-feel`, `game-ui-ux`, `balance-check`, `asset-spec`, `map-systems` |
| Áudio / Visual | `audio-design`, `art-bible`, `godot-skills:godot-shaders-vfx`, `godot-skills:godot-audio` |
| Fluxo AgEnFK / Gestão | `gamedev-router` (**roteador**), `create-epics`, `create-stories`, `gate-check`, `sprint-plan`, `sprint-status`, `start`, `next-step`, `help` |
| QA / Release | `smoke-check`, `soak-test`, `qa-plan`, `test-setup`, `regression-suite`, `launch-checklist`, `release-checklist`, `hotfix`, `day-one-patch`, `perf-profile` |
| Times (sub-agentes) | `team-audio`, `team-combat`, `team-level`, `team-live-ops`, `team-narrative`, `team-polish`, `team-qa`, `team-release`, `team-ui` |
| Utilitários | `content-audit`, `asset-audit`, `code-review`, `consistency-check`, `reverse-document`, `tech-debt`, `localize`, `project-settings`, `setup-engine`, `write-changelog`, `patch-notes`, `onboard`, `milestone-review`, `retrospective` |

**Coleções**

- `claude-mem:*`: 20+ skills de memória entre sessões, planos, relatórios de custo, agentes de conhecimento.
- `superpowers:*`: 12 skills (brainstorming, debugging, TDD, code review, git worktrees, planos).
- `ui-ux-pro-max:*`: 6 skills (design system, branding, banners, slides, estilo de UI).

### 4.3 Quem pode usar o quê

| Tipo de skill | Quem usa |
|---|---|
| Skills de domínio da **Frente 1** (`godot-gdscript`, `godot-signals-groups`, `godot-nodes-scenes`, `game-ai`, `game-feel`) | Frente 1 e CEO |
| Skills de domínio da **Frente 2** (`godot-ui-control`, `game-ui-ux`, `godot-animation`, `audio-design`) | Frente 2 e CEO |
| Skills de **apoio e consulta** (`aom-especialista-completo`, `systematic-debugging`, `balance-check`, `git`, `web-docs`, `code-review`, `consistency-check`, `perf-profile`, `asset-spec`, `art-bible`) | Qualquer frente |
| Skills de **gestão** (`create-epics`, `create-stories`, `sprint-*`, `gate-check`, `milestone-review`, `retrospective`) | CEO |
| **Times** (`team-*`) e skills de **release** (`launch-checklist`, `release-checklist`, `hotfix`, `day-one-patch`) | CEO |
| Outras skills (build, QA, config, etc.) | Quem o card designar; sem designação, peça ao CEO |

Se a melhor skill para o pedido estiver fora do que você pode usar, **não a use por conta própria**: declare no Passo 4 e avise o CEO.

---

## 5. Papéis

### CEO (Orquestrador / Arquiteto)

1. **Clean start:** `git status`, `git branch --show-current`, `git pull`, `agenfk flow show --project 6b54828f-77d9-4615-95d4-5e7d7f611697 --json`.
2. **Protocolo da seção 3** para o pedido recebido.
3. **Cards cirúrgicos:** 1 EPIC + TASKs independentes. Toda TASK declara na descrição:
   - **Arquivos alvo** (caminhos exatos)
   - **Skill obrigatória** (já selecionada pelo protocolo, com apoio se houver)
   - **Critério objetivo:** `python3 scripts/pipeline/verify_olympus.py` verde (+ teste manual quando visual)
4. **Revisão final:** auditar `git diff`, validar `REVIEW → TEST → DONE`, rodar `bash sync-to-device.sh`, enviar `git push origin develop`.

### Frentes executoras (IAs free)

| Frente | Modelo | Skills de domínio |
|---|---|---|
| **1. Gameplay / Engine / IA** | `openrouter/qwen/qwen-2.5-coder-32b-instruct:free` | `godot-gdscript`, `godot-signals-groups`, `godot-nodes-scenes`, `game-ai`, `game-feel` |
| **2. UI / Visual / Mobile UX** | `kilo/~deepseek/deepseek-v4-flash-latest` | `godot-ui-control`, `game-ui-ux`, `godot-animation`, `audio-design` |

### Coordenação (não é frente executora)

`nvidia/deepseek-ai/deepseek-v4.1-flash` com `gamedev-router`. Só roteia e sugere skills; **não edita código**.

### Fallback de modelo

Modelo sem cota ou indisponível: a tarefa **não** muda de frente sozinha. Avise o CEO (seção 2), que decide se reatribui o card. Nunca duas frentes no mesmo card.

---

## 6. Stack e Arquitetura

- **Autoloads:** `ModelLibrary` (`scripts/autoload/model_library.gd`), `PantheonCatalog`, `GameState`, `OlympusAtmosphereDirector`, `OlympusGfxManager`
- **Mundo e entidades:** `scripts/world/battle_world.gd`, `scripts/entities/unit_actor.gd`, `scripts/entities/building_actor.gd`
- **UI mobile:** `scripts/ui/mobile_hud.gd`
- **Modelos 3D (AoM: The Titans):**
  - Fonte única: `/sdcard/aom/`, extraída por `scripts/pipeline/aom_titans_extractor.py`
  - Unidades: `models/civilizations/<panteao>/<unidade>/` com `<unidade>_base.glb`, `textures/`, `animations/`, `accessories/`, `manifest.json`
  - Construções: `models/civilizations/<panteao>/cidade/<construcao>/<construcao>_base.glb`
- **Validador (`verifyCommand`):** `python3 scripts/pipeline/verify_olympus.py` (Autoloads, APIs Godot 4, `.tscn`, 442 pacotes AoM)
- **AgEnFK:** projeto `6b54828f-77d9-4615-95d4-5e7d7f611697` (ver R4)
- **Idioma:** código e identificadores em **inglês**; documentação, commits e comunicação em **português**.
- **Local das skills:** `.harness/skills/<nome>/SKILL.md` (índice em `.harness/skills/README.md`). Skills novas entram nessa pasta, nunca na raiz.

---

## 7. Executar

### Comandos AgEnFK

```bash
# 1. Listar tarefas ativas / TODO
agenfk list --project 6b54828f-77d9-4615-95d4-5e7d7f611697

# 2. TODO -> IN_PROGRESS
agenfk verify <id> --evidence "Iniciando tarefa..."

# 3. Autorizar edição (OBRIGATÓRIO antes de editar)
agenfk gatekeeper --intent "<resumo>" --item-id <id>

# 4. IN_PROGRESS -> REVIEW -> TEST -> DONE (git add antes do último verify)
git add <arquivos_da_tarefa>
agenfk verify <id> --evidence "<evidência objetiva>"
```

### Regras de Ouro Godot 4.x (bloqueadas pelo `verify_olympus.py`)

- **Nunca** `mesh.get_surface_material(i)`. Use `mesh.surface_get_material(i)` ou `mi.get_surface_override_material(i)`.
- **Nunca** `class_name` com o mesmo nome de um Autoload de `project.godot`.
- **Nunca** chamar `enum` como função (`MeuEnum(x)`). Use `x as MeuEnum`.
- **Sempre** `String(node.name)` ao usar métodos de `String` em `StringName`.
- **Sempre** tipar variáveis e retornos em GDScript.

### Limites de escopo

- Máx. **3 arquivos** por card.
- Arquivo fora do card: **não edite**; avise o CEO (seção 2).

---

## 8. Validar

1. Rode `python3 scripts/pipeline/verify_olympus.py`.
2. **Se falhar:** leia o erro, corrija e rode de novo. Máx. **3 tentativas**; na 4ª, pare e avise o CEO. Nunca edite ou desative o verificador para passar. Se o erro for de uma área nova, refaça a seleção de skill (seção 3, re-seleção).
3. Teste o que foi pedido (no aparelho, quando visual ou de jogo) e confirme que funciona.
4. Se mudou `scripts/`, `scenes/` ou `models/civilizations/`: `bash sync-to-device.sh`.

### Orçamento de performance mobile (metas propostas: ajuste ao aparelho-alvo)

| Item | Meta |
|---|---|
| FPS | 30 estáveis em aparelho médio (mínimo aceitável: 25) |
| Draw calls | ≤ 300 em batalha típica |
| Unidades simultâneas | definir e medir; registrar no card |
| `.glb` por unidade | ≤ 2 MB (registrar exceções no card) |
| Memória | sem crescimento entre partidas (sem vazamento) |

Em dúvida de performance, use `perf-profile`. Mudança que degrade essas metas deve ser reportada no commit.

### Testes de gameplay

O verificador é estático. Para lógica de IA e combate, prefira cenas de teste em `scenes/tests/` e/ou testes GUT (skills `test-setup` e `test-driven-development`). Declare no commit como testou.

---

## 9. Commit e Envio

Só depois de resolvido e funcionando.

1. `git add <apenas arquivos do card>` (R2).
2. Commit neste formato:

```
tipo(área): resumo curto no imperativo

- O que mudou e por quê
- Arquivos principais alterados
- Skill usada: <nome(s)>
- Como foi testado (verificador + teste manual)
Card: <id do AgEnFK>
```

Tipos: `feat`, `fix`, `refactor`, `docs`, `chore`, `perf`. Áreas de exemplo: `anim`, `ui`, `ai`, `skill`.

3. `git branch --show-current` deve mostrar `develop`, então `git push origin develop`.

### Conflitos de git

`git pull` falhou ou há divergência: **não** use `--force` e **não** resolva às cegas. Pare e avise o CEO. A resolução é feita pelo CEO.

### Rollback

Para desfazer um commit ruim já enviado: `git revert <hash>` e push em `develop`. Nunca `reset --hard` + `push --force`.

### Exemplo completo

```
Pedido: "O botão de construir some em telas pequenas"

Entendimento: botão de construir sai da tela abaixo de certa resolução
Classificação: edição direta
Motivo: bug de UI pontual em arquivo conhecido
Skill principal: godot-ui-control — problema de âncoras e safe area em UI mobile
Skills de apoio: game-ui-ux
Skills carregadas: sim
Arquivos prováveis: scripts/ui/mobile_hud.gd
Card: será criado

1. skill_view(gamedev-router), skill_view(godot-ui-control), skill_view(game-ui-ux)
2. Plano (seguindo a skill): inspecionar anchors do botão -> trocar posição fixa por anchors/containers -> testar em 2 resoluções
3. Cria card mínimo (TASK) via agenfk.
4. agenfk gatekeeper --intent "Corrigir ancoragem do botão construir" --item-id <id>
5. Edita mobile_hud.gd. verify_olympus.py -> 0 erros.
6. Testa no aparelho. bash sync-to-device.sh
7. git add scripts/ui/mobile_hud.gd

fix(ui): ancorar botão construir em telas pequenas

- Botão usava posição fixa e saía da tela abaixo de 720p; agora usa anchors
- scripts/ui/mobile_hud.gd
- Skill usada: godot-ui-control, game-ui-ux
- verify_olympus.py 0 erros; testado em tablet e celular pequeno
Card: <id>

8. git push origin develop
```

---

## 10. Consulta de Dados Originais do AoM

> **Caminho oficial dos dados extraídos:** `/sdcard/age of mythology olympus/Extraido` (contém `anim`, `anim2`, `data`, `data2`, `godpowers`, `godpowers2`, `textures`, `textures2` etc.). O caminho tem **espaços: sempre use aspas** em comandos de shell. Não use outro caminho.

Use sempre que houver dúvida sobre dados do jogo original. **Nunca chute valores (R6).** A skill principal aqui é `aom-especialista-completo`.

### Ordem de consulta

1. **Skill:** `skill_view(name="aom-especialista-completo")` e depois só a referência do sistema (`file_path="references/<arquivo>.md"`).
2. **Arquivo original no aparelho**, se a referência não responder, estiver incompleta ou parecer errada: `/sdcard/age of mythology olympus/Extraido/` (dados) ou `/sdcard/aom/` (modelos).
3. **Caminho inexistente:** pare e avise o CEO. Não preencha de memória.

### Onde achar cada sistema

| Sistema | Pasta em `/sdcard/age of mythology olympus/Extraido/` | Referência na skill |
|---|---|---|
| Animações | `anim/`, `anim2/` (`*_anim.txt`) | `anim_sistema.md`, `anim_sistema_completo.md` |
| Unidades, custos, tecnologias | `data/`, `data2/` (`.xmb`) | `proto_sistema.md`, `tech_tree.md`, `data_sistema.md` |
| Poderes divinos | `godpowers/`, `godpowers2/` | `godpowers_sistema.md`, `god_powers.md` |
| Texturas | `textures/`, `textures2/` | `textures_sistema.md` |
| Sons | `sounds/`, `sounds2/` | `sounds_sistema.md` |
| Cenários e campanhas | `scenarios/`, `scenarios2/` | `scenarios_sistema.md`, `cenarios.md` |
| Configurações | `gamesettings/`, `gamesettings2/` | `gamesettings_sistema.md` |
| Textos e idiomas | `ppdata/` | `ppdata_sistema.md` |

Pastas terminadas em `2` incluem The Titans e **prevalecem** sobre as base.

### Regras

- Use os scripts de `.harness/skills/aom-especialista-completo/scripts/` (só biblioteca padrão). Não crie parsers novos se já existir um.
- O valor extraído do original **prevalece** sobre a skill. Divergência = skill errada.

### Atualização da skill (obrigatória ao achar divergência ou lacuna)

1. Corrija/complete o arquivo em `references/` com o valor correto.
2. Registre a **fonte** no trecho: arquivo original consultado + data.
3. Não apague conteúdo antigo sem motivo; se estava errado, substitua e anote "corrigido".
4. Commit **separado** do código: `docs(skill): <o que foi corrigido>`.
5. O card deve listar `.harness/skills/aom-especialista-completo/` nos arquivos alvo. Senão, não edite.
6. Existe **uma única** cópia da skill. Não recrie na raiz.
7. Se houver `_merge_pendente/`, funda o que falta nos oficiais conforme o `LEIA-ME.md` de lá e apague o arquivo fundido.

---

## 11. Como Usar Skills (referência de comandos)

```
skill_view(name="aom-especialista-completo")
skill_view(name="godot-gdscript")
skill_view(name="game-ai")
skill_view(name="aom-especialista-completo", file_path="references/proto_sistema.md")
```

Regra: **sempre** carregue a skill com `skill_view` antes de planejar ou editar código relacionado (R10). O `gamedev-router` decide a frente e a skill quando houver dúvida.

---

## 12. Direitos Autorais e Segurança

- Os pacotes em `models/civilizations/` são extraídos do jogo comercial Age of Mythology (propriedade de seus detentores).
- Mantenha o repositório **privado**. Não publique releases, APKs ou AABs públicos com esses assets sem autorização/licença.
- Nunca commite chaves de API (OpenRouter, Kilo, NVIDIA) nem arquivos de ambiente. Use variáveis de ambiente e `.gitignore`.

---

## 13. Automação das Regras (hooks)

Instale uma vez: `bash scripts/hooks/install_hooks.sh`. Os hooks bloqueiam commit/push na `main`, push não fast-forward (força) e commit fora do formato da seção 9.

---

## Changelog

- **2.2 (2026-12-06):** chave `MODO DO AGENFK` (ativo/desativado), R3 com exceção autorizável para docs/skills/receitas, seção 2.1 "gatekeeper bloqueou" com diagnóstico e como desligar sem perder cards.
- **2.1 (2026-12-06):** protocolo obrigatório Entender → Selecionar Skill → Planejar → Executar (seção 3, regra R10); tabela de decisão por intenção; catálogo completo de skills; matriz de quem pode usar cada skill; re-seleção durante o trabalho; `Skill usada` no commit; uso de `skill_view`.
- **2.0 (2026-12-06):** checklist rápido, regras absolutas, "quando parar", classificação estruturada, card mínimo, política de falha do verificador, conflitos/rollback, performance mobile, testes, direitos autorais, fallback de modelos, hooks.
- **1.0:** versão inicial.

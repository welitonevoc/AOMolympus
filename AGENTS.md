# Age of Mythology: Olympus — AGENTS.md

> Versão 4.3. Princípio central: **fidelidade ao AoM original (port Windows → Android) sem inventar nada**, e **regras protegem qualidade e segurança, não travam o trabalho**. Nenhuma burocracia opcional (AgEnFK, contagem rígida de arquivos ou falta de skill) deve impedir a conclusão da tarefa.

RTS mitológico 3D em Godot 4 para Android (celular e tablet). Godot 4.x Mobile Renderer, GDScript 2.0 tipado, APK/AAB.

- **Workspace:** `/storage/emulated/0/Documents/age of mythology olympus` (também acessível em `/sdcard/Documents/age of mythology olympus`).
- **Idioma:** código e identificadores em inglês; documentação, commits e respostas em português.

---

## 1. Fluxo de trabalho

1. **Entenda** o pedido: objetivo, arquivos envolvidos e restrições. Só pergunte se houver ambiguidade real que mude o resultado; em caso de detalhe menor, declare a suposição e avance.
2. **Contexto e Skills** *(quando útil)*: leia os arquivos relevantes e, se houver uma skill em `.harness/skills/<nome>/SKILL.md` que ajude na tarefa, consulte-a antes de editar. Se não houver skill específica, siga normalmente as convenções do projeto e do Godot 4 — **não pare por falta de skill**.
3. **Planeje** em passos curtos e diretos (arquivos que serão criados/alterados e como validar). **Não há limite fixo de arquivos por tarefa**: se a mudança exigir 1, 5, 12 ou mais arquivos (refatorações, UI multi-diálogo, sistemas integrados, etc.), execute todos os necessários dentro do escopo pedido. Para mudanças muito grandes, agrupe em etapas ou commits lógicos.
4. **Edite** mantendo o foco no que foi pedido. Se encontrar um bug crítico ou dependência necessária em outro arquivo para a tarefa funcionar corretamente, inclua-o e mencione no resumo. Evite apenas alterações cosméticas ou não relacionadas.
5. **Valide** (seção 4) e **commite** (seção 5) quando solicitado ou ao concluir a tarefa.

---

## 2. Regras essenciais

### Segurança e Git
- Trabalhe somente na branch `develop`. Nunca faça commit, push ou merge em `main`.
- Nunca use `git add -A` (adicione arquivos explicitamente), `git push --force` ou reescrita de histórico já enviado. Rollback = `git revert`.
- Nunca commite `.env`, chaves de API, segredos ou artefatos temporários de build/log.
- `AoM/` (cópia local do AoM original na raiz do projeto) e `/sdcard/aom` são **somente leitura** e **NÃO devem ser enviados para o GitHub** (`AoM/` e `AOM/` já estão no `.gitignore`). Nunca modifique ou apague arquivos originais.
- Em trabalho paralelo com múltiplos agentes, não edite o mesmo arquivo ao mesmo tempo.

### Escopo e autonomia
- **Sem limite artificial de arquivos:** tarefas podem tocar quantos arquivos forem necessários para entregar a solução completa e consistente.
- **Verificador antes do commit:** não commite com `verify_olympus.py` falhando. Se após 3 tentativas de correção o erro persistir, pare, mostre o erro exato e peça orientação.
- **Limitações de ambiente:** o verificador é estático. Se você não conseguir testar diretamente no aparelho/editor Godot, conclua o código, rode a validação estática e informe claramente o que ficou para teste manual no device.

### Regras de Godot 4 (cobradas pelo verificador)
- Use `mesh.surface_get_material(i)` ou `get_surface_override_material(i)` — nunca `mesh.get_surface_material(i)`.
- `class_name` deve ser diferente de todo Autoload registrado em `project.godot`.
- Use `x as MeuEnum` — nunca `MeuEnum(x)`.
- Converta `String(node.name)` antes de chamar métodos de `String` em `StringName`.
- Sempre tipar variáveis, parâmetros e retornos em GDScript 2.0.

---

## 3. Port Fiel & Dados do AoM (Regra Central)

Este projeto é um **port do Age of Mythology original (Windows) para Android (Godot 4)**. Tudo o que precisamos está no AoM original (`AoM/`). **É proibido inventar, imitar, simplificar arbitrariamente ou usar placeholders** para mecânicas, dados, fluxos, textos ou fórmulas que não venham do original.

### Fluxo obrigatório de port (antes de criar ou alterar sistemas)
1. **Analise `extraido/` primeiro:** procure se o arquivo, dado, script, config, fórmula ou asset **original extraído do AoM** já está em `extraido/` para consulta.
2. **Extraia de `AoM/` se faltar:** se ainda não estiver em `extraido/`, consulte/extraia o arquivo original de `AoM/` (incluindo análise de binários `.exe`/`.dll` quando necessário). **Arquivos originais crus extraídos do AoM** vão para `extraido/`; **arquivos convertidos/gerados para o game** vão para `data/`, `assets/`, `audio/`, `models/` ou `scripts/`. Se algum dado for realmente inacessível, avise explicitamente — nunca preencha de memória.
3. **Compare com o nosso código atual:** inspecione os arquivos do projeto (`scripts/`, `scenes/`, `data/`, `ui/`, etc.) para verificar se já existe um equivalente ao original, se está incompleto ou se diverge.
4. **Avise e porte fielmente:** ao encontrar algo do original que ainda não existe (ou diverge) dentro do escopo da tarefa, **avise claramente o que falta/diverge** e já **implemente o port fiel em GDScript 2.0** (mesma lógica, dados, fórmulas, estados, nomes e fluxos do original).

### Limite de adaptação para Android
- Mantenha regras, dados, fluxos, textos e estrutura visual o mais fiel possível ao AoM original.
- Adapte **somente o necessário** para rodar em Android/Godot 4: input touch, resolução/anchors, APIs do motor Godot 4 e otimizações para a meta de 30 FPS.

### Pastas e segurança
- **AoM original no projeto (`AoM/`):** os arquivos originais do Age of Mythology agora estão dentro da própria pasta do game em `AoM/` (e `/sdcard/aom/` como alternativa). Use `AoM/` **apenas para consulta e extração**, em modo **somente leitura**.
- **Proibido enviar para o GitHub:** nunca adicione, commite ou faça push de `AoM/` (já ignorado no `.gitignore` como `AoM/` e `AOM/`).
- **Separação rígida entre consulta e runtime do game:**
  - `extraido/` contém **somente arquivos originais extraídos do AoM** (possui `.gdignore` — **não faz parte do game** em runtime e serve **apenas para consulta**).
  - **Tudo o que o game usa ou que for criado por nós** deve ficar nas pastas do projeto: `scripts/` (código `.gd` e pipeline), `data/` (JSONs, catálogos, tabelas e `.xs`/`.xml` ativos), `assets/`, `audio/`, `models/`, `scenes/`, etc. **Nunca** referencie `res://extraido/` em scripts ou cenas do game.
- **Subpastas já existentes em `extraido/`:** `ai/`, `ai2/`, `anim/`, `anim2/`, `data/`, `data2/`, `gamesettings/`, `gamesettings2/`, `gfxconfig/`, `gfxconfig2/`, `godpowers/`, `godpowers2/`, `history/`, `history2/`, `json_convertido/`, `ppdata/`, `re_craft_anything/`, `rm/`, entre outras.
- **Precedência:** o valor extraído dos arquivos originais prevalece sobre documentação/skills; pastas `*2` (The Titans) prevalecem sobre a base. Consulte `.harness/skills/aom-especialista-completo/` apenas como apoio (e corrija divergências em commit separado `docs(skill): ...`).

---

## 4. Validar

1. **Verificação estática (obrigatória antes de commitar):**
   ```bash
   python3 scripts/pipeline/verify_olympus.py
   ```
   Meta: **0 erros** (avisos conhecidos de texturas do avatar de Zeus podem existir).
2. **Sincronização (`sync-to-device.sh`):**
   > **Cuidado:** `sync-to-device.sh` copia com `rsync --delete` de `/root/Documents/deepseek-harness/default-workspace/age of mythology olympus` para `/sdcard/Documents/age of mythology olympus`.
   - Se você **já está editando direto** em `/storage/emulated/0/Documents/age of mythology olympus` (ou `/sdcard/Documents/...`), **NÃO rode** `sync-to-device.sh` (pode falhar ou sobrescrever trabalho).
   - Rode apenas se estiver trabalhando no workspace espelhado de `deepseek-harness`.
3. **Teste funcional:** valide no aparelho/Godot o que foi alterado (UI, combate, IA ou build), ou informe o roteiro manual caso não tenha acesso ao device.
4. **Meta de performance (Android):** 30 FPS estáveis em aparelho médio (25 mínimo), ≤ 300 draw calls e memória estável entre partidas. Reporte qualquer degradação percebida no commit.

---

## 5. Commit e push

Adicione arquivos explicitamente com `git add <arquivo1> <arquivo2> ...` (use `git branch --show-current` para confirmar `develop`).

Formato exigido pelo hook `commit-msg`:

```
feat(ui): ancorar botão construir em telas pequenas

- Botão usava posição fixa e saía da tela abaixo de 720p; agora usa anchors
- scripts/ui/mobile_hud.gd
- Testado: verificador 0 erros; celular pequeno e tablet
Card: nenhum (AgEnFK desativado)
```

- **Tipos permitidos:** `feat`, `fix`, `refactor`, `docs`, `chore`, `perf` (área em minúsculo: `[a-z0-9_-]+`).
- **Linha `Card:`** é obrigatória pelo hook `commit-msg`. Use `Card: nenhum (AgEnFK desativado)` quando não houver card.
- **Push:** `git push origin develop`. Em caso de conflito, não force — resolva ou avise. Para desfazer commit enviado: `git revert <hash>`.

---

## 6. AgEnFK (opcional e desativado por padrão)

- Ferramenta opcional de gestão de cards (`./agenfk` na raiz; dashboard `http://localhost:3000`).
- **Modo padrão: desativado.** Só use se o usuário pedir explicitamente.
- **Nunca bloqueia o trabalho:** se a CLI ou um hook do AgEnFK falhar, siga sem card e mencione no commit ou na resposta.
- Quando ativo, use apenas o CLI (`agenfk list`, `create`, `verify`). Não leia `.agenfk/db.sqlite` diretamente nem use `curl`.
- Antes de desativar/desinstalar: `cp -r .agenfk .agenfk.bak`. Não apague a pasta `.agenfk` manualmente.

---

## 7. Skills (`.harness/skills/`)

- Índice: `.harness/skills/README.md`. Arquivos: `.harness/skills/<nome>/SKILL.md` (com referências em `references/`).
- Como carregar: use a ferramenta nativa de leitura de skill do seu harness (ex.: `skill_view`) ou leia diretamente o arquivo `.harness/skills/<nome>/SKILL.md` com a ferramenta de leitura de arquivos.
- **Sem limite rígido de skills:** escolha a mais específica e, se precisar, combine outras de apoio.
- Principais: `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-ui-control`, `game-ui-ux`, `game-ai`, `game-feel`, `audio-design`, `aom-especialista-completo`, `balance-check`, `perf-profile`, `android-build`.

---

## 8. Hooks de Git (`scripts/hooks/install_hooks.sh`)

- `pre-commit`: bloqueia commit direto em `main`.
- `commit-msg`: exige `tipo(área): resumo` + linha `Card: <valor>`.
- `pre-push`: bloqueia push para `main` e push não fast-forward.
- Reinstalação: `bash scripts/hooks/install_hooks.sh`.
- Se algum hook opcional do AgEnFK travar um commit válido sem motivo, informe e desative apenas esse hook (mantendo as regras de `develop` e sem `--force`).

---

## Changelog

- **4.3:** deixada explícita a separação entre `extraido/` (somente arquivos originais extraídos do AoM, com `.gdignore`, apenas consulta) e pastas do game (`data/`, `assets/`, `audio/`, `models/`, `scripts/`, `scenes/`); proibido referenciar `res://extraido/` em runtime.
- **4.2:** adicionada a regra central de **port fiel (Windows → Android)** na seção 3: proibido inventar/imitar/usar placeholders; fluxo obrigatório `extraido/` → `AoM/` (incluindo análise de binários se preciso) → comparar com o código do projeto → avisar lacunas e portar fielmente em GDScript 2.0, adaptando apenas o necessário para Android/Godot 4.
- **4.1:** documentado que o AoM original está agora em `AoM/` dentro do projeto (somente consulta/extração, proibido enviar ao GitHub, protegido no `.gitignore`) e que tudo o que for extraído deve ir para `extraido/`.
- **4.0:** removido o limite rígido de 3 arquivos por tarefa (permite 12+ arquivos em mudanças integradas/refatorações); removida a trava de parar por falta de skill; carregamento de skills agnóstico de harness; corrigida documentação de `extraido/` (agora existente); adicionado alerta de segurança sobre `sync-to-device.sh` (`rsync --delete`); fluxo de validação/autonomia mais claro para qualquer IA.
- **3.0:** doc enxuto; AgEnFK opcional e não bloqueante; caminho correto `/sdcard/aom`; verificador validado (0 erros); hook `Card:` explicado.
- **2.2:** modo AgEnFK `desativado`; separação entre regras de jogo e de gestão.

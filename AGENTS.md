# Age of Mythology: Olympus — Governança CEO + AgEnFK + Frentes Paralelas

Projeto: RTS mitológico 3D nativo em Godot 4 para celulares e tablets Android.
Engine: Godot 4.x | Linguagem: GDScript 2.0 | Plataforma: Android (APK/AAB via Termux/AGY)

## Stack & Arquitetura Oficial (AoM: The Titans Modular)

- **Engine**: Godot 4.x (Mobile Renderer, GDScript 2.0 tipado)
- **Autoloads principais**: `ModelLibrary` (`scripts/autoload/model_library.gd`), `PantheonCatalog`, `GameState`, `OlympusAtmosphereDirector`, `OlympusGfxManager`
- **Mundo & Entidades**: `scripts/world/battle_world.gd`, `scripts/entities/unit_actor.gd`, `scripts/entities/building_actor.gd`
- **UI Mobile**: `scripts/ui/mobile_hud.gd`
- **Modelos 3D Oficiais (AoM: The Titans)**:
  - Fonte única: `/sdcard/aom/` extraído via `scripts/pipeline/aom_titans_extractor.py`
  - Estrutura autocontida por civilização: `models/civilizations/<panteao>/<unidade>/` contendo `<unidade>_base.glb`, `textures/`, `animations/`, `accessories/` e `manifest.json`
  - Construções: `models/civilizations/<panteao>/cidade/<construcao>/<construcao>_base.glb`
- **Validador Automático (AgEnFK `verifyCommand`)**: `python3 scripts/pipeline/verify_olympus.py` (valida Autoloads, APIs Godot 4, cenas `.tscn` e 442 pacotes AoM em < 1s)
- **AgEnFK**: Projeto oficial `6b54828f-77d9-4615-95d4-5e7d7f611697` (**sempre via CLI `agenfk` — nunca via `curl` ou leitura direta de `.agenfk/db.sqlite`**)

---

## Fluxo de Trabalho CEO + IAs Free (2 Frentes Paralelas)

### Papel do CEO (Orquestrador / Arquiteto)
1. **Clean Start**: `git status`, `git branch --show-current`, `git pull` e `agenfk flow show --project 6b54828f-77d9-4615-95d4-5e7d7f611697 --json`.
2. **Quebrar em Cards Cirúrgicos**: Criar 1 `EPIC` + `TASK`s independentes (1 a 3 arquivos por card, nunca duas frentes tocando o mesmo arquivo).
   - Toda `TASK` criada no AgEnFK deve declarar na descrição:
     - **Arquivos alvo** (caminhos exatos)
     - **Skill obrigatória** (`godot-gdscript`, `godot-ui-control`, `game-ai`, etc.)
     - **Critério objetivo** (`python3 scripts/pipeline/verify_olympus.py` verde)
3. **Revisão Final do CEO**: Auditar o `git diff`, validar no `REVIEW → TEST → DONE`, sincronizar com `bash sync-to-device.sh` e enviar ao GitHub (`git push origin main`).

### Papel das Frentes Paralelas (IAs Free — OpenCode / Subagentes)
- **Frente 1 (Gameplay / Engine / IA)**: OpenRouter (`openrouter/qwen/qwen-2.5-coder-32b-instruct:free`)
  - *Skills*: `godot-gdscript`, `godot-signals-groups`, `godot-nodes-scenes`, `game-ai`, `game-feel`
- **Frente 2 (UI / Visual / Mobile UX)**: Kilo (`kilo/~deepseek/deepseek-v4-flash-latest`)
  - *Skills*: `godot-ui-control`, `game-ui-ux`, `godot-animation`, `audio-design`
- **Coordenação / Roteamento**: NVIDIA (`nvidia/deepseek-ai/deepseek-v4.1-flash`)
  - *Skill*: `gamedev-router`

### Comandos Obrigatórios do AgEnFK (CLI-Only)

```bash
# 1. Listar tarefas ativas / TODO
agenfk list --project 6b54828f-77d9-4615-95d4-5e7d7f611697

# 2. Avançar TODO -> IN_PROGRESS
agenfk verify <id> --evidence "Iniciando tarefa..."

# 3. Autorizar edição (OBRIGATÓRIO antes de editar qualquer arquivo)
agenfk gatekeeper --intent "<resumo>" --item-id <id>

# 4. Avançar IN_PROGRESS -> REVIEW -> TEST -> DONE (staging do index antes do último verify)
git add <arquivos_da_tarefa>
agenfk verify <id> --evidence "<evidencia objetiva>"
```

---

## Regras de Ouro Godot 4.x (Bloqueadas pelo `verify_olympus.py`)

- **Nunca** usar `mesh.get_surface_material(i)` — no Godot 4 é `mesh.surface_get_material(i)` (ou `mi.get_surface_override_material(i)`).
- **Nunca** declarar `class_name` com o mesmo nome de um Autoload registrado em `project.godot`.
- **Nunca** chamar `enum` como função (`MeuEnum(x)`) — use `x as MeuEnum`.
- **Sempre** usar `String(node.name)` ao aplicar métodos de `String` em `StringName`.
- **Sempre** manter `bash sync-to-device.sh` atualizado após alterações em `scripts/`, `scenes/` ou `models/civilizations/`.

---

## Consulta de Dados Originais do AoM (Skill + Fonte da Verdade)

Use esta seção sempre que houver **dúvida sobre dados do jogo original** (stats, custos, animações, texturas, sons, poderes divinos, árvore de tecnologia, cenários, configs). **Nunca invente ou "chute" valores.**

### Ordem de consulta
1. **Skill de consulta**: `.harness/skills/aom-especialista-completo/` (cópia única e oficial). Leia o `SKILL.md` e depois só a referência do sistema em `references/`.
2. **Arquivo original no dispositivo**, se a referência não responder, estiver incompleta ou parecer errada:
   - `/sdcard/Extraido/`: dados extraídos do jogo (tabela abaixo).
   - `/sdcard/aom/`: fonte dos modelos, lida por `scripts/pipeline/aom_titans_extractor.py`.
3. **Se o caminho não existir** no aparelho, pare e avise o CEO. Não preencha a lacuna de memória.

### Onde achar cada sistema

| Sistema | Pasta em `/sdcard/Extraido/` | Referência na skill |
|---------|------------------------------|---------------------|
| Animações | `anim/`, `anim2/` (`*_anim.txt`) | `anim_sistema.md`, `anim_sistema_completo.md` |
| Unidades, custos, tecnologias | `data/`, `data2/` (`.xmb`) | `proto_sistema.md`, `tech_tree.md`, `data_sistema.md` |
| Poderes divinos | `godpowers/`, `godpowers2/` | `godpowers_sistema.md`, `god_powers.md` |
| Texturas | `textures/`, `textures2/` | `textures_sistema.md` |
| Sons | `sounds/`, `sounds2/` | `sounds_sistema.md` |
| Cenários e campanhas | `scenarios/`, `scenarios2/` | `scenarios_sistema.md`, `cenarios.md` |
| Configurações | `gamesettings/`, `gamesettings2/` | `gamesettings_sistema.md` |
| Textos e idiomas | `ppdata/` | `ppdata_sistema.md` |

As pastas terminadas em `2` incluem o conteúdo de The Titans e prevalecem sobre as base.

### Regras
- Os arquivos em `/sdcard/Extraido/` e `/sdcard/aom/` são **somente leitura**. Nunca edite, mova ou apague.
- Use os scripts de `.harness/skills/aom-especialista-completo/scripts/` (apenas biblioteca padrão) para extrair e inspecionar. Não crie parsers novos se já existir um.
- O valor extraído do original **prevalece** sobre a skill. Se houver divergência, a skill está errada.

### Atualização da skill (obrigatória quando achar divergência ou lacuna)
1. Corrija ou complete o arquivo em `.harness/skills/aom-especialista-completo/references/` com o valor correto.
2. Registre a **fonte** no próprio trecho: arquivo original consultado e a data.
3. Não apague conteúdo antigo sem motivo. Se estava errado, substitua e anote "corrigido".
4. Faça o commit separado do código do jogo: `docs(skill): <o que foi corrigido>`.
5. O card deve listar `.harness/skills/aom-especialista-completo/` nos arquivos alvo. Sem isso, não edite a skill.
6. Existe **uma única** cópia da skill. Não recrie `aom-especialista-completo/` na raiz do projeto.
7. Se houver arquivos em `.harness/skills/aom-especialista-completo/_merge_pendente/`, junte o que falta nos arquivos oficiais, conforme o `LEIA-ME.md` de lá, e apague o arquivo já fundido.

---

## Skills (local padrão: `.harness/skills/`)

Todas as skills do projeto ficam em `.harness/skills/<nome>/SKILL.md`. Antes de editar, leia a skill citada no card. Skills novas entram nessa pasta, nunca na raiz. O índice está em `.harness/skills/README.md`.

Skills disponíveis: `godot-gdscript`, `godot-signals-groups`, `godot-nodes-scenes`, `godot-ui-control`, `game-ai`, `game-feel`, `game-ui-ux`, `godot-animation`, `audio-design`, `gamedev-router` e `aom-especialista-completo`.
Se o card citar uma skill que não existe aí, pare e avise o CEO.

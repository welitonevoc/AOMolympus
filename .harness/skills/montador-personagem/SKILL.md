---
name: montador-personagem
description: Entrevista o usuário, uma pergunta por vez, para montar um novo personagem do Age of Mythology Olympus (deus, titã, herói ou unidade, homem ou mulher) a partir do catálogo de /sdcard/age of mythology olympus/Extraido (anim2/textures2 prevalecem). Cada pergunta mostra só opções que existem no catálogo. No fim gera a receita (recipes/<id>.recipe.json) e aciona a modelagem-aom para fazer a textura nova. Usar sempre que o pedido for criar um novo personagem, deus ou variação a partir de partes existentes.
---

# Montador de Personagem (entrevista guiada pelo catálogo)

Objetivo: o usuário diz **o que quer**, o agente **mostra o que existe** e monta a receita. No fim, a skill `modelagem-aom` executa a montagem e a textura.

## 0. Pré-requisitos (checar antes de perguntar)

1. Catálogo existe? `ls .harness/skills/modelagem-aom/references/catalogo/catalog.json`
   - Não existe: `python3 scripts/modelagem/build_catalog.py --root "/sdcard/age of mythology olympus/Extraido" --anim-md .harness/skills/modelagem-aom/references/catalogo_animacoes_aom.md`
   - `/sdcard/age of mythology olympus/Extraido` não existe: **pare e avise o CEO** (AGENTS.md, seção 2).
2. Busca: `python3 scripts/modelagem/catalog_query.py --system <sistema> [--tag X] [--text Y] [--gender male|female] [--limit 8]`
3. **`*2` (Titans) já prevalece** no catálogo: o campo `origin` mostra `titans` ou `base`. Nunca ofereça a versão base quando existir a `2`.
4. **Nunca invente** opções. Se o catálogo não tiver, diga "não há no catálogo" e proponha rotular manualmente (`catalog_label.py`) ou escolher outra.
5. Os originais são somente leitura (R5). Todo trabalho acontece em `work/avatars/<id>/`.

## 1. Regras da entrevista

- **Uma pergunta por vez**, 2 a 4 opções curtas + "ver mais" + "outro". Use a ferramenta de opções tocáveis quando o ambiente tiver.
- As opções vêm **sempre de uma busca real** no catálogo (cite o `id`).
- Depois de cada resposta, grave em `work/avatars/<id>/interview.json` (permite retomar).
- Itens sem gênero no catálogo (`genero=?`): pergunte ao usuário e **rotule** com `catalog_label.py` para o próximo uso. O catálogo melhora a cada personagem criado.
- Escolha visual (rosto, armadura) é do usuário: mostre as imagens/nomes e deixe ele decidir. O agente não "adivinha beleza".
- Esta skill é a **principal**; apoio: `modelagem-aom` e `aom-especialista-completo` (limite de 3 do AGENTS.md).

## 2. Roteiro de perguntas

| # | Pergunta | Como buscar as opções |
|---|---|---|
| 1 | **Tipo:** deus, titã, herói ou unidade? | Fixo |
| 2 | **Gênero:** homem ou mulher? | Fixo |
| 3 | **Panteão/estilo:** grego, egípcio, nórdico, atlante? | `--tag` do panteão |
| 4 | **Nome e ideia** em uma frase (ex.: "Zeus, ancião, raios") | Livre |
| 5 | **Base de silhueta/esqueleto** (escala e animações) | `--system anim --tag titan` / `--tag hero` / `--tag god`; mostrar as animações de cada |
| 6 | **Rosto** (doador) | `--system textures --tag hero --gender <g>` e unidades `--system anim --tag hero`; mostrar `related_textures` |
| 7 | **Cabelo e barba:** cor/estilo (branco, castanho, sem barba...) | Do doador + recolorização |
| 8 | **Olhos:** cor e brilho | Livre (cor, emissivo sim/não) |
| 9 | **Armadura/roupa** | `--system textures --tag armor` ou heróis/deuses de aparência próxima |
| 10 | **Acessórios:** coroa, manto, arma, cajado, asas | `--tag crown/cape/weapon...`; se não houver no catálogo, indicar "gerar por script" |
| 11 | **Animações:** papéis idle, walk, attack/cast, birth, death | Lista da base escolhida (`animations`), comparar sem diferenciar maiúsculas |
| 12 | **Poderes/ataques** | `--system godpowers`, `--text lightning/bolt/...` e efeitos em `--system anim`; **confirmar era** em `godpowers_sistema.md` |
| 13 | **Orçamento:** deus/titã até 25k triângulos, comum até 15k | Informar, não perguntar |
| 14 | **Resumo:** mostrar todas as escolhas e pedir "confirmar?" | Gerado da entrevista |

## 3. Após confirmar

1. Gerar `recipes/<id>.recipe.json` (formato em `modelagem-aom`, seções 4, 4.1 e 4.2): `base`, `part_swaps`, `texture_workflow`, `accessories`, `animations`, `powers`, `budget`.
2. Criar o EPIC no AgEnFK com as TASKs do modelo em `modelagem-aom` (seção 10): cada TASK com 1 a 3 arquivos, skill e critério.
3. Seguir o fluxo de textura (`modelagem-aom`, 4.2): **copiar → compor → melhorar → salvar**, com o rosto escolhido.
4. Validar: `check_avatar.py`, `verify_olympus.py` (0 erros), `bash sync-to-device.sh` e **aceite visual** no aparelho (Arena spawner).

## 4. Modelo de pergunta (exemplo)

```
Pergunta 6/14: qual rosto você quer para o Zeus (homem)?
1) hero greek heracles  [titans]  tex 512x512
2) arkantos god         [titans]  tex 512x512
3) agamemnon            [base]    tex 256x256
4) ver mais opções
```

(Valores ilustrativos: use sempre o resultado real do `catalog_query.py`.)

## 5. Manutenção do catálogo

- Reconstruir após novas extrações: `build_catalog.py` (os rótulos em `catalog_overrides.json` são preservados).
- Rotular: `catalog_label.py "<id>" --gender male --tag face --label "..." --note "..."`.
- O campo `ddt?` em dimensões de textura é **best-effort**; confirme em `textures_sistema.md`.
- Tags automáticas vêm do **nome do arquivo**; nomes pouco descritivos precisam de rótulo manual.

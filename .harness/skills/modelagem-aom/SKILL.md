---
name: modelagem-aom
description: Cria Deuses, Titãs, Heróis e unidades do Age of Mythology Olympus por "retalhos" (kitbash): copia uma base do AoM (ex.: titan_gaia), troca partes de textura por região UV, adiciona acessórios em sockets (coroa, manto, armas), reaproveita animações do catálogo e liga poderes/efeitos originais (raio, tempestade). Usar quando o pedido for criar, variar ou melhorar um avatar, deus, titã, herói ou unidade 3D a partir de assets existentes do AoM. Exporta GLB mobile para Godot 4.
---

# Modelagem AoM por Retalhos (Kitbash)

> **Versão 2.0.** Princípio: **nenhum personagem novo nasce do zero**. Todo personagem é uma *receita* (JSON) que combina partes de personagens existentes, e um script monta o resultado. Assim o mesmo método serve para Zeus, Poseidon, Hades e qualquer unidade futura.

## 0. O que esta skill resolve e o que exige ferramenta

| Tipo de retalho | Dá para fazer só com receita + script? |
|---|---|
| Trocar cor/textura de uma região (cabelo branco, armadura) | Sim (Pillow/numpy sobre a textura + máscara de região UV) |
| Olhos emissivos | Sim (material emissivo ou região UV + emission map) |
| Acessório rígido (coroa de louros, arma, ombreira) | Sim, **mas a malha precisa existir**: reaproveitar de outra unidade (`accessories/`) ou gerar por script (anel de folhas) |
| Manto/capa | Sim, como malha estática ligada a `BACKCHEST` ou com poucos ossos. **Sem simulação de tecido** no mobile |
| Rosto de senhor barbudo | Sim, por **transplante de cabeça**: pegar a cabeça (malha + textura) de um herói/guerreiro masculino existente e encaixar na base (seção 4.1). Tudo já existe no jogo; não é preciso modelar |
| Poderes/efeitos (raio, tempestade) | Sim, reaproveitando efeitos originais do catálogo (seção 6) |

**Antes de qualquer trabalho**, rode `python3 scripts/modelagem/check_tools.py` e registre no card quais ferramentas existem no aparelho (python3, numpy, Pillow, trimesh/pygltflib, Godot headless, Blender). **Não assuma Blender no Termux.** Se faltar ferramenta, avise o CEO (AGENTS.md, seção 2).

## 1. Fontes e regras (valem sempre)

- Originais (`/sdcard/aom/`, `/sdcard/age of mythology olympus/Extraido/`) são **somente leitura** (R5). A base (ex.: Gaia) **nunca** é editada: sempre **copie** para a pasta nova e trabalhe na cópia.
- Dados do jogo (stats, custo, poder divino): consulte `aom-especialista-completo`. **Nunca invente** (R6).
- Catálogo de animações: `references/catalogo_animacoes_aom.md` (1.067 arquivos; `anim2` prevalece). Ele lista **nomes de animação por unidade**, e só isso. Ele **não** diz esqueleto, ossos, malhas, materiais, texturas nem poder→efeito. Esses dados vêm do `inspect_glb.py` (seção 3) e das referências da seção 9.
- Nomes de animação no catálogo variam de caixa (`Idle`/`idle`, `Death`/`death`, `rangedattack`/`RangedAttack`). Compare **sem diferenciar maiúsculas**.
- Texturas em `<Extraido>/textures/` (e `textures2/`) estão separadas por formato: `png` (usar para compor e embutir no GLB), `ddt` (original), `bti`, `xmb`, `xml`, `String`. O catálogo junta os formatos do mesmo nome em **um item** e prefere o `png`. Confirme no aparelho se o PNG convertido está com o V na orientação certa antes de compor (nunca inverter V no pipeline).
- Textura: padrão Direct3D/glTF, **nunca inverter V**. Embutir texturas no `.glb` (`*_base.glb` e `animations/*.glb`).
- Orientação glTF: Y para cima, frente em +Z. Escala canônica do aldeão = `1.45`.
- Pacote final autocontido: `models/civilizations/<panteao>/<unidade>/` com `<unidade>_base.glb`, `textures/`, `animations/`, `accessories/`, `manifest.json`.

## 2. Método: Entender → Receita → Montar → Validar → Ver no jogo

1. **Inspecionar a base:** `python3 scripts/modelagem/inspect_glb.py <base>_base.glb` → ossos, sockets, malhas, materiais, triângulos, ilhas UV, animações embutidas, tamanho.
2. **Escrever a receita** (`recipes/<id>.recipe.json`, formato na seção 4). Exemplo: `recipes/zeus_avatar.recipe.json`.
3. **Montar:** `python3 scripts/modelagem/build_avatar.py recipes/<id>.recipe.json` → copia a base, aplica retalhos de textura, anexa acessórios, vincula animações e poderes, gera `manifest.json` com **proveniência** (de quais unidades cada parte veio).
4. **Validar:** `python3 scripts/pipeline/verify_olympus.py` (0 erros) + checagens da seção 7.
5. **Ver no jogo:** `bash sync-to-device.sh`, abrir a Arena (spawner) e conferir o checklist visual da seção 8. Julgamento visual é **humano**; modelos free não enxergam o resultado.

## 3. Ferramentas do pipeline (devem existir em `scripts/modelagem/`)

| Script | Função |
|---|---|
| `check_tools.py` | Lista ferramentas disponíveis no aparelho |
| `inspect_glb.py` | Relatório da base: ossos, sockets, malhas, materiais, triângulos, ilhas UV, animações |
| `uv_regions.py` | Gera máscaras por região (cabeça, rosto, cabelo, torso, braços, pernas, manto) a partir das ilhas UV |
| `swap_part.py` | Transplanta uma parte (ex.: cabeça) de uma unidade doadora para a base: oculta a malha original, encaixa a do doador no osso certo, ajusta escala/posição e une materiais |
| `texture_patch.py` | Compõe regiões de texturas copiadas na pasta de trabalho (`work/avatars/<id>/`), com bordas suavizadas, recolorização e emissão, sem inverter V |
| `make_accessory.py` | Gera acessórios simples por código (ex.: coroa de louros = anel de folhas; manto = malha curva) |
| `build_avatar.py` | Lê a receita e produz o pacote final + `manifest.json` |
| `check_avatar.py` | Valida orçamento, sockets, animações e texturas do pacote |

Se algum script não existir, **crie primeiro** (card próprio) antes de montar personagens. Não improvise a montagem à mão.

## 4. Formato da receita (`*.recipe.json`)

Campos obrigatórios:

- `id`, `display_name`, `pantheon`, `kind` (`god` | `titan` | `hero` | `unit`)
- `base`: unidade copiada (`unit`, `path`) e a razão da escolha (silhueta/escala)
- `scale`: escala final
- `part_swaps[]`: `{ part, donor: {unit, mesh}, attach_bone, scale_to, offset, hide_base_mesh, notes }`
- `texture_workflow`: `{ work_dir, sources[], steps[], output }` (ver 4.2)
- `texture_patches[]`: `{ region, source: {unit|texture, region}, tint?, notes }`
- `accessories[]`: `{ name, socket, source: {unit|generate}, offset, scale, material }`
- `emissive[]`: `{ region, color, intensity }`
- `animations`: mapa `papel → animação de origem` (ex.: `cast → attack`), com `skeleton_compat`
- `powers[]`: `{ id, era, trigger, effects[], sound?, cast_point }`
- `budget`: `{ max_tris, max_materials, max_glb_mb }`
- `provenance`: preenchido pelo build

### 4.1 Transplante de partes (cabeça, armadura, ombreiras)

Regra do projeto: **tudo que o personagem precisa já existe no jogo**. Antes de pintar ou gerar algo, procure um doador.

1. **Escolher o doador** em `texture_catalog.md`/`parts_library.md` (ou inspecionando GLBs com `inspect_glb.py`): herói ou guerreiro masculino com rosto/barba/elmo/armadura adequados. Candidatos no catálogo para avaliar visualmente: `arkantos god`, `arkantos`, `agamemnon`, `hero greek heracles`, `hero greek theseus`, `hero greek jason`, `hero greek odysseus`, `hero greek ajax`, `chiron`. A escolha final é **humana** (comparar renders lado a lado).
2. **Cabeça:** encaixe como **peça rígida** no osso da cabeça da base (a cabeça se move como bloco, então não precisa refazer pesos). Esconda a malha de cabeça da base (`hide_base_mesh`), iguale a escala à altura da cabeça da base e alinhe no pescoço.
3. **Emenda do pescoço:** esconda com gola da armadura, barba ou cabelo. Não deixe fresta visível.
4. **Esqueletos diferentes:** a cabeça rígida dispensa retarget, mas armadura de tronco com skinning só funciona se o esqueleto for compatível (`skeleton_compat.md`). Se não for, use o doador de armadura **só como textura** (`texture_patches`) ou como acessório rígido em `FRONTCHEST`.
5. **Texturas:** unir a textura do doador à da base em um atlas, ou manter material separado (conta no limite de 5 materiais).
6. **Cabelo e barba brancos:** se o doador for escuro, recolorir só essas regiões (`tint`), ou usar um doador que já tenha barba.
7. **Proveniência:** o `manifest.json` registra de qual unidade veio cada parte.

### 4.2 Fluxo de textura: copiar → compor → melhorar → salvar

Depois que o rosto (doador) foi escolhido, a textura final é **nova**, criada em uma pasta de trabalho. Os originais nunca são tocados.

1. **Copiar para a pasta de trabalho:** `work/avatars/<id>/src/` recebe cópias da textura da base (ex.: Gaia) e da textura do doador (rosto, armadura). `work/` fica no `.gitignore`. Registre o caminho de origem de cada cópia em `work/avatars/<id>/sources.json`.
2. **Mapear regiões:** `uv_regions.py` gera máscaras (rosto, cabelo, barba, torso, braços, pernas, manto) para a base **e** para o doador. Sem máscara, não se mistura nada.
3. **Compor:** `texture_patch.py` leva a região do rosto do doador para o lugar certo da textura da base (ou da cabeça transplantada), com bordas suavizadas. Resultado em `work/avatars/<id>/build/`.
4. **Melhorar** (somente por operações de imagem, sem gerador de imagens):
   - cabelo e barba brancos por recolorização/tint e fios pintados por código;
   - harmonizar tom de pele, brilho e contraste entre o rosto do doador e o resto;
   - suavizar costuras e emendas (feather, correção de cor nas bordas);
   - olhos azul elétrico em máscara própria + mapa de emissão;
   - detalhes da armadura por mistura de regiões de texturas de heróis divinos.
5. **Salvar como textura nova:** `models/civilizations/<panteao>/<id>/textures/<id>_albedo.png` (e `_emission.png`), com a **mesma UV** da base e **sem inverter V**. Embutir no `.glb`. Versionar: `_v1`, `_v2`.
6. **Registrar proveniência** no `manifest.json`: de qual textura/unidade veio cada região.
7. **Conferir:** render lado a lado (original × novo) no aparelho. Se houver costura, esticamento ou cor destoante, volte ao passo 3 ou 4. Qualidade visual é decisão **humana**.

Limite honesto: o agente melhora por **composição e correção de cor/pintura procedural**. Ele não "redesenha" um rosto novo; por isso a qualidade final depende de o doador escolhido já ser bom.

Sockets disponíveis (confirmar com `inspect_glb.py`): `LEFTHAND`, `RIGHTHAND`, `TOPOFHEAD`, `FRONTCHEST`, `BACKCHEST`.

## 5. Animações: regras de reaproveitamento

1. **Mesmo esqueleto = reuso direto** por nome. Esqueletos diferentes = **não copiar** animação sem retarget; prefira escolher a base certa.
2. Avatar/Deus precisa, no mínimo: `Idle`, `Birth`, `Death`, `Walk` (se anda), e um papel de **conjuração** (`cast`).
3. O Titã de Gaia no catálogo tem: `Idle, Death, Walk, Bored, Attack, Birth, Cinematic`. **Não tem `CastAttack`.** Para o papel `cast`, use `Attack` ou escolha outra base que tenha `CastAttack` (ex.: `hero greek`, `hero with god powers`; confirmar esqueleto).
4. Poder divino **não é animação do personagem**: é efeito no mundo disparado no `cast_point` (frame/instante) da animação de conjuração.
5. Toda animação usada vai em `animations/*.glb` e deve ser listada no `manifest.json`.

## 6. Poderes e efeitos originais

Regra: o poder usa **o mesmo efeito do AoM original** (modelo/partículas/som), não uma recriação.

Procedimento:
1. `skill_view(aom-especialista-completo)` → `references/godpowers_sistema.md` e `god_powers.md` para achar o poder, **a era em que libera**, o efeito e o som. **Confirmar a era** em vez de assumir.
2. Achar os efeitos no catálogo (candidatos abaixo) e extrair os assets (modelo, textura, partículas, som).
3. Registrar na receita: `effects[]` com os nomes dos efeitos e `cast_point`.
4. Converter para Godot (billboards/partículas/malha animada) e ligar ao evento de conjuração.

Candidatos encontrados no catálogo (**confirmar em `godpowers/` antes de usar**):

| Poder (intenção) | Efeitos candidatos no catálogo |
|---|---|
| Raio (poder de raio simples) | `bolt strike`, `bolt scorch`, `lightning strike`, `lightning scorch`, `lightning sparks`, `lightning sparks ground` |
| Chuva/tempestade de raios | `lightning storm`, `summon lightning storm`, `lightning cloud`, `lightning strike`, `lightning scorch` |
| Raio de outras unidades (referência) | `osiris lightning`, `statue of lightning`, `implode lightning effect`, `lampades bolt` |

Os efeitos são entradas `*_anim.txt` com animação `Idle` (são objetos/partículas, não personagens). O catálogo **não** diz quais malhas/texturas eles usam: isso sai da extração.

## 7. Orçamento mobile e validação

- Unidade comum: 6–15k triângulos, ≤ 5 materiais, `.glb` ≤ 2 MB.
- Herói / Deus / Titã: até **25k triângulos** (acessórios entram na conta).
- `check_avatar.py` deve falhar se: triângulos/materiais/tamanho estourarem; socket citado não existir; animação citada não existir; textura sem UV válida; `manifest.json` sem proveniência.
- Sempre `python3 scripts/pipeline/verify_olympus.py` (0 erros) e `bash sync-to-device.sh`.
- O verificador atual valida 442 pacotes; **atualize-o** para aceitar/checar pacotes de avatar customizados.

## 8. Aceite visual (humano, no aparelho)

Spawnar na Arena (Deus + lado + quantidade) e conferir:

- Silhueta legível a distância de RTS (cabeça, coroa e manto distinguíveis).
- Sem esticamento/costuras visíveis nas regiões retexturizadas.
- Olhos brilham sem estourar; manto não atravessa o corpo na `Idle`/`Walk`/`Attack`.
- Acessórios seguem o osso certo em todas as animações.
- Poder dispara no `cast_point` e usa o efeito original.
- FPS não cai em relação à base.

## 9. Skills de apoio (consulta pontual) e como respeitar o limite de 3 skills

O AGENTS.md permite 1 principal + até 2 de apoio **por TASK**. Criar um personagem completo ultrapassa isso, então o **CEO divide em TASKs** (seção 10) e cada TASK usa no máximo 3 skills.

| Necessidade | Skill |
|---|---|
| Rosto/anatomia/roupa de humanos | `character-artist` |
| Criaturas, formas orgânicas | `creature-artist` |
| Edição de malha, modifiers (se Blender existir) | `blender-modeler` |
| Esqueleto, skinning | `rigging` |
| Princípios e técnica de animação | `animation` |
| Direção de arte | `stylized-style` + `hand-painted-style` + `lowpoly-style` (o AoM é estilizado low-poly com textura pintada) |
| Dados e referências do AoM | `aom-especialista-completo` |
| Efeitos, brilho, partículas | `godot-skills:godot-shaders-vfx`, `game-feel` |

`chibi-style`, `anime-style`, `cartoon-style`, `realistic-style`, `hd-2d-style` **não** combinam com o estilo do AoM: não usar, a menos que o card peça.

Estas skills devem estar registradas no catálogo do AGENTS.md (seção 4) para o agente poder selecioná-las.

## 10. Modelo de EPIC para um personagem (para o CEO)

1. TASK Inspeção: `inspect_glb.py` na base + `check_tools.py` → relatório em `references/`.
2. TASK Ferramentas: criar/ajustar scripts ausentes da seção 3.
3. TASK Receita: escrever `recipes/<id>.recipe.json`.
4. TASK Textura: regiões (rosto, cabelo, barba, armadura) via `texture_patch.py`.
5. TASK Acessórios: coroa, manto, ombreiras (`make_accessory.py`).
6. TASK Animações: mapa de papéis e `cast_point`.
7. TASK Poderes: efeitos originais ligados à conjuração.
8. TASK Validação: `check_avatar.py`, `verify_olympus.py`, aceite visual no aparelho.

Cada TASK declara arquivos alvo (1 a 3), skill e critério objetivo.

## 11. Referências a criar (lacunas conhecidas)

Sem estes arquivos o método não escala. Gerá-los a partir da extração, com fonte e data:

- `references/skeleton_compat.md`: unidade → esqueleto → quem compartilha esqueleto → ossos/sockets.
- `references/uv_regions.md`: base → regiões UV (coordenadas/máscaras).
- `references/texture_catalog.md`: textura → unidade/parte → uso (ex.: texturas de herói divino para armaduras).
- `references/power_effects.md`: poder divino → era → efeitos (malha, textura, partículas, som).
- `references/parts_library.md`: acessórios reaproveitáveis (coroas, mantos, armas) com origem e triângulos.

## 12. Direitos autorais

Os assets são do jogo comercial. Mantenha o repositório **privado** e não publique pacotes com esses assets (AGENTS.md, seção 12).

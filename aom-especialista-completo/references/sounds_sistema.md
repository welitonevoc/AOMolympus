# Sons — Pastas `sounds/` e `sounds2/` — Age of Mythology

> **Contexto:** Este documento descreve os arquivos de áudio extraídos de `/sdcard/Extraido/sounds` e `/sdcard/Extraido/sounds2`. São os arquivos de som do jogo: efeitos de combate, economia, UI, vozes de unidades, animais, ambientes e god powers.
>
> **Atenção:** Documento de consulta de dados do jogo original. Não gera código Godot/GDScript do projeto Olympus. Para implementação em Godot, use as skills `godot-gdscript`, `godot-ui-control` ou `game-ai`.

---

## 1. Estatísticas Gerais

| Pasta | Total de arquivos |
|-------|-------------------|
| `sounds` | **1.772** |
| `sounds2` | **654** |
| **Total geral** | **2.426** |

> `sounds` é a pasta base com sons do jogo original (EE/Retold). `sounds2` adiciona 654 arquivos extras, principalmente conteúdo da expansão **The Titans**.

---

## 2. Formatos Detectados

| Extensão | Quantidade (sounds) | Quantidade (sounds2) | Formato | Descrição |
|----------|---------------------|----------------------|---------|-----------|
| `.wav` | maioria | maioria | **RIFF/WAVE PCM** | Áudio PCM não comprimido, padrão do AoM para efeitos e vozes |
| `.xmb` | minoria | minoria | **XML Binary (Ensemble Studios)** | Contêiner binário com dados de áudio ou definições de som |
| `.xml` | minoria | minoria | **XML de texto** | Definições de bancos de som, eventos de áudio, mappings |

> Os arquivos `.wav` são binários (RIFF/WAVE). Os `.xmb` seguem o formato ES XML binário (header `l33t` + zlib offset 8). Os `.xml` são texto legível.

---

## 3. Padrão de Nomenclatura (exemplos reais de `sounds`)

Os arquivos seguem o padrão:

```
<unidade>_<ação>[_<índice>].<ext>
```

ou

```
<unidade>_snds.xmb
```

ou

```
<efeito>.wav
```

### Exemplos reais encontrados (inventário parcial de `sounds`):

**Vozes de unidades (exemplo real lido):**
```
agamemnonattack1.wav
agamemnonattack2.wav
agamemnondie.wav
agamemnongrunt1.wav
agamemnongrunt2.wav
agamemnonmove1.wav
agamemnonmove2.wav
agamemnonmove3.wav
agamemnonmove4.wav
agamemnonselect1.wav
agamemnonselect2.wav
agamemnonselect3.wav
agamemnonselect4.wav
```

**Efeitos de unidades/edifícios:**
```
academy.wav
ageadvance.wav
ajax_snds.xmb
ajax_snds.xml
```

**Bancos de som:**
```
*.snds.xmb   — banco de som de uma unidade/edifício
*.snds.xml   — definição XML do banco de som
```

---

## 4. Categorias de Áudio (inferidas pelos nomes de arquivo)

| Categoria | Exemplos de arquivos | Uso no jogo |
|-----------|---------------------|-------------|
| **Seleção de unidade** | `*select1.wav`, `*select2.wav`, `*select3.wav`, `*select4.wav` | Usuário clica na unidade |
| **Movimento** | `*move1.wav`, `*move2.wav`, `*move3.wav`, `*move4.wav` | Unidade recebe ordem de mover |
| **Ataque** | `*attack1.wav`, `*attack2.wav` | Unidade ataca |
| **Morte** | `*die.wav` | Unidade morre |
| **Grunido/dano** | `*grunt1.wav`, `*grunt2.wav` | Unidade recebe dano |
| **Edifício** | `academy.wav` | Som ambiente/interação do edifício |
| **Idade** | `ageadvance.wav` | Avanço de idade |
| **Banco de som** | `*_snds.xmb`, `*_snds.xml` | Definição completa de áudio da unidade |

---

## 5. Estrutura de um Banco de Som (`*_snds.xmb` / `*_snds.xml`)

O arquivo `.snds.xmb` é um contêiner `.xmb` binário (header `l33t` + zlib offset 8 → ES XML). O arquivo `.snds.xml` correspondente é a versão de texto do mesmo banco.

Espera-se que contenha mapeamentos como:
- `<Sound name="attack1" file="unit_attack1.wav" volume="1.0" pitch="1.0"/>`
- `<Sound name="select1" file="unit_select1.wav" .../>`
- Eventos de áudio disparados pelas tags do `_anim.txt` (ex: `tag GenericSound 0.40 true`)

---

## 6. Diferenças entre `sounds` e `sounds2`

| Aspecto | `sounds` | `sounds2` |
|---------|----------|-----------|
| Total de arquivos | 1.772 | 654 |
| Conteúdo | Base do jogo (EE/Retold) | Expansão The Titans + extras |
| Arquivos exclusivos | — | Sons de Atlantes, Titanes, efeitos de deus menor, etc. |

> `sounds2` é um complemento/expansão de `sounds`. Para um jogo baseado em AoM completo, ambos devem ser importados.

---

## 7. Pipeline para Godot 4.x

1. **Importação de `.wav`:** Godot 4.x suporta WAV nativamente. Importar como `AudioStream` (WAV PCM).
2. **Bus de áudio:** Criar buses separados para SFX, música, vozes, ambiente (master → SFX, Music, Voice, Ambient).
3. **AudioStreamPlayer2D/3D:** Usar `AudioStreamPlayer2D` para sons 2D (UI) e `AudioStreamPlayer3D` para sons posicionais (unidades, edifícios, passos).
4. **Mapeamento por evento:** Associar cada arquivo `.wav` ao evento correspondente:
   - `select` → `AudioStreamPlayer` ao selecionar unidade
   - `move` → ao dar ordem de movimento
   - `attack` → no instante de golpe (equivalente à `tag Attack` do `_anim.txt`)
   - `die` → na animação de morte
5. **Vozes por civilização:** Organizar vozes em pastas por cultura (greek, egyptian, norse, atlantean) e selecionar conforme a civilização do jogador.
6. **Bancos de som (`.snds.xmb`):** Converter para recurso Godot (`AudioStream` + dicionário de eventos) ou usar `AudioStreamPlayer` com múltiplos streams.

---

## 8. Checklist de Implementação

- [ ] Importar todos os `.wav` de `sounds` e `sounds2` como `AudioStream` no Godot
- [ ] Criar buses de áudio (SFX, Voice, Music, Ambient)
- [ ] Implementar `AudioStreamPlayer3D` para sons posicionais de unidades
- [ ] Implementar `AudioStreamPlayer2D` para sons de UI
- [ ] Mapear eventos de animação (`tag Attack`, `tag FootstepLeft/Right`, `tag GenericSound`) para disparo de áudio
- [ ] Organizar vozes por civilização e unidade
- [ ] Implementar sistema de seleção aleatória de variação (select1-4, move1-4, attack1-2)
- [ ] Converter bancos `.snds.xmb` para recurso Godot se necessário

---

## 9. Referências no Skill

- `aom-especialista-completo/references/anim_sistema_completo.md` — tags de som no `_anim.txt` (GenericSound, SpecificSoundSet)
- `aom-especialista-completo/references/data_sistema.md` — prototypes que podem referenciar sons
- `aom-especialista-completo/references/godpowers_sistema.md` — god powers com sons de ativação

---

*Documento baseado na inspeção de `/sdcard/Extraido/sounds` (1.772 arquivos) e `/sdcard/Extraido/sounds2` (654 arquivos). Formatos: `.wav` (RIFF/WAVE PCM), `.xmb` (ES XML binário), `.xml` (texto).*

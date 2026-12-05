# Sistema de Texturas do AoM (.bti)

Referência do formato `.bti` usado no **Age of Mythology** original para especificar metadados de textura (bits de alpha e formato de compressão).

> Fonte: especificação fornecida pelo usuário em 2026-12-05.

---

## Regra Geral do `.bti`

O arquivo `.bti` deve especificar a quantidade de bits de alpha (`alpha`) e o formato (`fmt`). Exemplo:

```text
alpha=1 fmt=BC3
```

> **Atenção:** Evite usar `alpha` maior que `1` a menos que você queira que o jogo renderize modelos parcialmente transparentes, o que é computacionalmente mais caro.

---

## Formatos Suportados

| Formato (`fmt`) | Alpha (`alpha`) | Descrição |
| --- | --- | --- |
| `BC1` | `0` | RGB 565 sem alpha. Cores usam paleta de 4 elementos por bloco 4x4. |
| `BC1` | `1` | RGB 565 com alpha 1. Cores usam paleta de 3 elementos por bloco 4x4 quando o bloco tem alpha, e 4 quando não tem. Alpha é ligado ou desligado (binário). |
| `BC2` | `4` | RGB 565 com alpha 4. Cores usam paleta de 4 elementos por bloco 4x4. Alpha usa paleta de 16 elementos por bloco 4x4. Valor de alpha é 4 bits (16 níveis). |
| `BC3` | `1` | RGB 565 com alpha 1. Cores usam paleta de 4 elementos por bloco 4x4. Use quando quiser cores mais precisas que `BC1, Alpha 1` ao custo de dobrar o tamanho do arquivo. |
| `BC3` | `8` | RGB 565 com alpha 8. Cores usam paleta de 4 elementos por bloco 4x4. Alpha usa paleta de 8 elementos por bloco 4x4. Valor de alpha é 8 bits (256 níveis). Normalmente preferível a `BC2`. |
| `DeflatedRGB8` | `0` | RGB 888 sem alpha. Cada componente de cor do pixel tem 8 bits (256 níveis). Imagem comprimida com o algoritmo Deflate. Serve como versão de maior qualidade do `BC1, Alpha 0`. |
| `DeflatedRGBA8` | `0` | RGB 888 com alpha 0. Cada componente de cor (incluindo alpha) tem 8 bits (256 níveis). Imagem comprimida com Deflate. A versão `Alpha 0` descarta efetivamente o canal alpha — prefira `DeflatedRGB8` no lugar. |
| `DeflatedRGBA8` | `1` | RGB 888 com alpha 1. Cada componente de cor (incluindo alpha) tem 8 bits (256 níveis). Imagem comprimida com Deflate. Serve como versão de maior qualidade de `BC1`/`BC3` `Alpha 1`. |
| `DeflatedRGBA8` | `8` | RGB 888 com alpha 8. Cada componente de cor (incluindo alpha) tem 8 bits (256 níveis). Imagem comprimida com Deflate. Serve como versão de maior qualidade de `BC2`/`BC3` `Alpha > 1`. |

---

## Notas para o Pipeline Godot 4 (Age of Mythology: Olympus)

- O Godot 4 consome as texturas já convertidas para `.png` em `models/civilizations/<panteao>/<unidade>/textures/`.
- Ao converter texturas originais do AoM para `.png`, o extrator deve respeitar `alpha=0` (opaco), `alpha=1` (máscara binária / cut-out) e `alpha=4/8` (transparência parcial).

---

## Conversão DDT / BMP e Prioridade de Arquivos (AOMEd)

> Fonte: documentação do *AOM Data File Converter (AOMEd)* por Ykkrosh (Philip Taylor, 2003), fornecida pelo usuário em 2026-12-05.

- **DDT <-> BMP:** Ao converter `.ddt` para `.bmp`, o conversor informa o formato usado e a quantidade de níveis de *mip-map*; como entrada, apenas **BMPs 24-bit não comprimidos** são aceitos.
- **Arquivos soltos vs `.bar`:** O AoM original carrega arquivos colocados diretamente na mesma pasta do `.bar` antes de ler de dentro do `.bar` (ex.: `anim/unidade_anim.txt` sobrescreve o do `anim.bar`).
- **XML vs XMB:** O AoM frequentemente procura `.xml` antes de `.xmb`, não sendo sempre necessário reconverter para `.xmb`.

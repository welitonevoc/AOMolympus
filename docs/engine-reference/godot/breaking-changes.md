# Breaking changes — Godot 4.8-beta4

## Status

Não há lista verificada de quebras de API para a 4.8 nesta pasta. O guia oficial de upgrade 4.8 não foi localizado nas fontes consultadas. Nada abaixo deve ser tratado como verificado.

## Mudanças de 4.6 e 4.7 (herdadas)

Um projeto que veio da 4.6 também precisa das mudanças de 4.7 (guia oficial "Upgrading from Godot 4.6 to Godot 4.7"). O conteúdo desse guia ainda não foi lido por completo nesta pasta. Os trechos que apareceram em buscas incluem, entre outros:

- `RichTextLabel.add_image` e `update_image`: parâmetros de largura e altura mudam de `int`/`bool` para `float`/`RichTextLabel.ImageUnit`.
- `Image.save_exr` ganhou parâmetros opcionais.
- Jolt Physics: `WorldBoundaryShape3D.plane.d` interpretado com sinal oposto; `SoftBody3D` com massa e rigidez alteradas.
- `AnimationNodeBlendSpace1D` e `2D`: novo enum `SyncMode` substitui a propriedade booleana `sync`. Animações podem não transitar corretamente até o valor ser ajustado.

Tudo isso precisa ser conferido no guia oficial antes de ser considerado correto.

## Observações da 4.8 (não verificadas nas notas oficiais)

- Builds C# podem exigir .NET 10 (fonte secundária).
- Janela de jogo acoplada ao editor por padrão apenas em projetos novos; projetos existentes precisam ativar manualmente (notas oficiais do dev snapshot 1).

## Pendente

Ver `PENDENTE.md`.

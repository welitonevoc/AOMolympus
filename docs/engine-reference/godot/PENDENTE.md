# Pendências da documentação Godot

Este arquivo lista o que ainda não foi verificado para o pin 4.8-beta4. Os agentes devem tratar estes itens como não verificados até a pendência ser fechada.

## Fontes que faltam

1. Guia oficial de upgrade 4.6 → 4.7 (corpo completo, com quebras e mudanças de comportamento).
2. Guia oficial de upgrade 4.7 → 4.8, quando existir. Hoje não foi localizado.
3. Notas de versão oficiais do 4.8-beta4 (lista de quebras, depreciações e mudanças de comportamento).

## Quando a 4.8 estável sair

- Trocar o pin em `VERSION.md`.
- Revisar `breaking-changes.md`, `deprecated-apis.md` e `modules/rendering.md` com base no guia oficial.
- Confirmar se o projeto precisa de upgrade de arquivos (Project → Tools → Upgrade Project Files).

## Projeto

- Confirmar se o projeto veio da 4.6, da 4.7 ou já foi criado na 4.8-beta4 (define quais guias de upgrade aplicam).
- Confirmar se o Olympus usa C#. Builds C# da 4.8 podem exigir .NET 10 (informação não verificada).

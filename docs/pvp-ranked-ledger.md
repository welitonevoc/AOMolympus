# PvP Ranked Ledger — Protótipo Local v1

Este módulo é um livro local append-only encadeado por SHA-256. Ele não é uma blockchain pública, não substitui um servidor autoritativo e não prova que um cliente foi honesto.

## Eventos

`MATCH_PROVISIONAL` registra as declarações e o hash do replay. `MATCH_DISPUTED` abre uma contestação. `MATCH_ABANDONED` registra abandono após uma janela de reconexão de 60 segundos. `MATCH_RESOLVED` registra a decisão autorizada e os deltas de ELO. `MATCH_VOID` invalida a partida sem alterar ELO.

## Regras

O primeiro hash usa 64 zeros como `prev_hash`. Cada evento usa `v1|seq|prev_hash|type|payload`. O livro é append-only, verifica a cadeia inteira, exige autoridade para resolução e recalcula o ELO durante a auditoria. O rating inicial é 1000, o fator K é 32 e a tabela de probabilidade é congelada no código.

## Limites

O protótipo ainda precisa de servidor autoritativo, assinaturas Ed25519, validadores independentes, replay determinístico, prevenção contra contas falsas e armazenamento redundante. O ledger local serve para testar integridade e regras antes da infraestrutura pública.

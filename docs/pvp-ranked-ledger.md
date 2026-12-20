# Olympus Ranked Ledger

## Objetivo

Registrar partidas ranqueadas de forma verificável, sem colocar senhas, dados pessoais ou o replay completo no livro público.

## Regras da partida

1. Cada partida recebe `match_id`, versão do jogo, versão das regras, mapa, semente, modo e lista de jogadores.
2. O host autoritativo registra os comandos em ordem e gera um hash do replay.
3. Cada jogador envia uma declaração assinada do resultado e do último hash conhecido.
4. O resultado só pode alterar o ELO depois da confirmação ou da decisão de uma disputa.
5. Os jogadores devem usar a mesma versão de jogo, regras, mapa e semente. Divergência invalida a partida para ranqueada.

## Estados

- `created`: partida criada, sem resultado.
- `running`: partida em andamento.
- `provisional`: declarações compatíveis, aguardando janela curta de contestação.
- `disputed`: declarações divergentes, replay ausente ou desconexão contestada.
- `finalized`: resultado aceito e ELO aplicado.
- `void`: partida inválida, sem alteração de ELO.

## Confirmação e disputa

- Resultado idêntico enviado por todos os jogadores humanos entra em `provisional`.
- Uma contestação deve incluir motivo, último hash conhecido e evidência disponível.
- Durante a disputa, nenhum ELO é alterado.
- O árbitro deve comparar comandos, eventos, replay e assinaturas.
- A decisão gera um novo registro vinculado ao registro disputado; registros antigos nunca são apagados.

## Abandono e conexão

- Desconexão antes do início: `void`, sem ELO.
- Desconexão depois do início, sem retorno dentro do prazo: derrota por abandono, salvo disputa aceita.
- Falha comprovada do host ou do serviço: `void`, sem ELO.
- Duas declarações incompatíveis nunca são resolvidas automaticamente a favor de um jogador.

## ELO

- Rating inicial: `1000`.
- Fator K: `32` no protótipo.
- O ELO só é aplicado no estado `finalized`.
- Vitórias, derrotas, abandono e decisões do árbitro devem registrar rating anterior, variação e rating posterior.

## Livro verificável

Cada entrada contém `index`, `previous_hash`, `timestamp`, `event_type` e `payload`. O hash da entrada é calculado sobre o conteúdo canônico. Qualquer alteração em uma entrada quebra o encadeamento e deve ser detectada por `verify_chain()`.

## Limites do protótipo

O livro local não é consenso distribuído, não impede um cliente de mentir e não substitui um servidor autoritativo. Antes de uma rede pública, precisamos definir validadores independentes, assinaturas de jogadores, armazenamento redundante, janela de contestação e política contra contas falsas.

# 0022 — Respawn no lugar da morte

- **Data**: 2026-12
- **Status**: aceita

## Contexto
No V1, morrer recarregava a fase atual: inimigos de volta, player no início. O MVP V3 pede outro
fluxo: tela de morte, o player deitado, ele levanta, os inimigos em volta ficam atordoados e o
jogo continua.

## Decisão
- O player revive **onde caiu**, com vida cheia, e a fase não recomeça: inimigos mortos continuam
  mortos, os vivos continuam onde estão e a saída fica como estava.
- A `LevelSequence` conduz o fluxo: acalma o encontro, mostra a `DeathScreen` (frase pelo número
  da morte), revive o player por baixo do preto (`Player.revive`), tira o preto, manda levantar
  (`Player.stand_up`) e, em `Player.stood_up`, chama `Level.resume_after_respawn`, que atordoa os
  inimigos no raio e devolve o player como alvo a quem lutava (`Encounter.resume`).
- Deitar e levantar ficam num componente próprio (`RecoveryComponent`), lido pelo animador
  (clipes `Lie_Idle` e `Lie_StandUp`).

## Alternativas descartadas
- **Recarregar a fase atrás da tela de morte**: perde o progresso da luta, e o atordoar dos
  inimigos próximos não teria sentido com todos de volta ao spawn.
- **Voltar no início da fase, sem recarregar**: obriga a atravessar de novo um caminho já limpo.

## Consequências
Morrer não tem custo além do tempo da tela de morte e do atordoamento ser só dos próximos. A
contagem de mortes vive na `LevelSequence` e escolhe a frase; o save precisa guardá-la. A arena de
teste continua recarregando ao morrer.

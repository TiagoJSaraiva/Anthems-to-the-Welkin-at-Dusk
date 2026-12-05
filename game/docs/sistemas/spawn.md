# Spawn

## Propósito
Colocar inimigos na cena a partir de marcadores e decidir quando eles ficam agressivos.

## Componentes
- `spawn/spawn_point.gd` (`SpawnPoint`, Marker3D): onde e qual inimigo spawnar (`enemy_scene`) e quando ele fica agressivo (`aggro_on_spawn`, `aggro_radius`).
- `spawn/encounter.gd` (`Encounter`, Node3D): spawna um inimigo em cada `SpawnPoint` filho, cuida da agressão por proximidade, conta os vivos e, no respawn do player, atordoa os próximos e retoma a luta. Os inimigos e os projéteis deles ficam como filhos do encontro.
- `spawn/respawn_rules.gd` (`RespawnRules`): regra pura de quem está no raio em volta de um ponto, no chão.
- As duas funções essenciais de uma unidade ficam no `Enemy`: `spawn(transform)` (coloca parada no lugar, sem alvo) e `aggro(target)` (define o alvo e liga a IA).

## Regras
- `spawn_all()`: para cada `SpawnPoint` com cena, instancia o inimigo (nomeado `<ponto>Enemy`), coloca-o parado na posição e na direção (-Z) do ponto e registra o raio de agressão.
- **Agressão**: na hora, se `aggro_on_spawn`; quando o alvo entra em `aggro_radius` (0 desliga); ou quando o inimigo é atingido (contra quem bateu, regra do `Enemy`).
- `respawn_all()`: remove inimigos e projéteis e spawna de novo. Nas fases e na arena, tecla F5 (`debug_respawn_enemies`).
- `calm_all()`: todos largam o alvo e a agressão por proximidade é desligada (o alvo vira nulo). O encontro lembra quem estava em combate.
- `resume(target)`: depois do `calm_all`, devolve o alvo, religa a agressão por proximidade e deixa agressivos de novo os vivos que estavam em combate (um atordoado só luta quando o atordoamento acaba).
- `stun_within(center, radius, seconds)`: atordoa os vivos a até `radius` metros de `center` no chão (`Enemy.stun`).
- `capture_states()` e `restore(states)`: estado de cada inimigo pelo nome do `SpawnPoint`, para o save (ver `save.md`).
- `all_enemies_died` é emitido quando morre o último inimigo vivo (remover com `clear` não conta).
- Fases (`levels/level_0N.tscn`): inimigos ao longo do caminho, virados para o oeste (de onde o player vem); ver `fases.md`.
- Arena de teste (`arena/arena.tscn`): três capangas (raio 10 m) e dois ladrões (raio 15 m), todos virados para o centro, onde o player começa.

## Sinais
- `Encounter.enemy_spawned(enemy)`, `all_enemies_died`.
- `Enemy.died` → `Encounter._on_enemy_died`.

## Testes
- `test/unit/respawn_rules_test.gd`: raio no chão, borda incluída, lista vazia e raio negativo.
- `test/scenes/encounter_test.gd`: spawn parado em cada ponto, agressão pela proximidade, reaparição, atordoar no raio e retomar a luta.

# Save

## Propósito
Guardar o jogo num ponto e voltar a ele depois: a fase, a contagem de mortes, o player, os
inimigos da fase e os pensamentos já vistos. Um save só. Decisão 0023.

## Componentes
- `save/character_state.gd` (`CharacterState`): estado estável de um personagem: vivo, posição, rotação (`yaw`), vida, medidor de vulnerabilidade, vida do escudo (`NO_GUARD` sem escudo) e se estava em combate.
- `save/save_data.gd` (`SaveData`): `VERSION`, `level_index`, `death_count`, `player`, `enemies` (por nome do `SpawnPoint`) e `fired_thoughts` (caminhos dos `ThoughtTrigger` relativos à fase). `to_dict()` e `from_dict()` (devolve `null` para versão diferente, campo ausente ou tipo errado).
- **Captura e restauração**, cada nó com o próprio estado:
  - `Player` e `Enemy`: `capture_state()` devolve um `CharacterState`; `apply_state(state)` põe no lugar e na direção, parado, com a vida e os medidores (`HealthComponent.set_current`, `VulnerabilityComponent.set_meter`, `GuardComponent.set_health`, sem emitir sinais).
  - `Encounter`: `capture_states()` dá o estado por nome de `SpawnPoint` (morto vira `alive` desligado); `restore(states)` limpa e spawna só os vivos, com o estado salvo, e devolve o alvo aos que estavam em combate.
  - `Level`: `get_fired_thoughts()` dá os caminhos dos `ThoughtTrigger` de uma vez já disparados; `start(player, save)` os marca com `ThoughtTrigger.mark_fired()` antes do marco `level_started` e restaura os inimigos.
  - `LevelSequence`: `capture()` monta o `SaveData`; `save_game()` grava; `can_save()` diz se dá para salvar (fase carregada, sem troca de fase nem morte em curso); `pending_save`, atribuído antes de a cena entrar na árvore, faz o `_ready` abrir a fase do save; `load_level(index, save)` aplica o save.
- `save/save_store.gd` (`SaveStore`): `exists`, `write` e `read` em JSON, em `user://save.json` (o caminho é parâmetro, para os testes). Arquivo ilegível ou inválido é ignorado com aviso.

## Regras
- Salva-se pela pausa ("Save"); o menu inicial carrega com "Continue".
- **Estado estável:** não guarda o meio de uma ação (golpe, investida, timers da IA, flechas no ar). Ao carregar, cada inimigo recomeça do estado base.
- Um `SpawnPoint` que não está no save (acrescentado à fase depois) spawna como numa fase nova.
- O JSON não tem `Vector3`: posição vira lista de três números.
- Mudou um campo do formato: suba `SaveData.VERSION`. Um save de outra versão é ignorado (o menu age como se não houvesse save).

## Testes
- `test/unit/save_data_test.gd`: ida e volta pelo JSON e recusa de versão, campo ausente e tipo errado.
- `test/unit/save_store_test.gd`: gravar e ler, arquivo ausente e corrompido.
- `test/scenes/save_load_test.gd`: o estado capturado no meio da fase 1 volta igual (posição e vida do player, inimigo morto ausente, vida de um inimigo ferido, pensamento de início sem repetir) e um `pending_save` abre a fase dele.

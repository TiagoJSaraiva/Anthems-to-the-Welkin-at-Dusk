# Save

## Propósito
Guardar o jogo num ponto e voltar a ele depois: a fase, a contagem de mortes, o player, os
inimigos da fase e os pensamentos já vistos. Um save só. Decisão 0023.

## Componentes
- `save/character_state.gd` (`CharacterState`): estado estável de um personagem: vivo, posição, rotação (`yaw`), vida, medidor de vulnerabilidade, vida do escudo (`NO_GUARD` sem escudo) e se estava em combate.
- `save/save_data.gd` (`SaveData`): `VERSION`, `level_index`, `death_count`, `player`, `enemies` (por nome do `SpawnPoint`) e `fired_thoughts` (caminhos dos `ThoughtTrigger` relativos à fase). `to_dict()` e `from_dict()` (devolve `null` para versão diferente, campo ausente ou tipo errado).
- `save/save_store.gd` (`SaveStore`): `exists`, `write` e `read` em JSON, em `user://save.json` (o caminho é parâmetro, para os testes). Arquivo ilegível ou inválido é ignorado com aviso.

## Regras
- **Estado estável:** não guarda o meio de uma ação (golpe, investida, timers da IA, flechas no ar). Ao carregar, cada inimigo recomeça do estado base.
- O JSON não tem `Vector3`: posição vira lista de três números.
- Mudou um campo do formato: suba `SaveData.VERSION`. Um save de outra versão é ignorado (o menu age como se não houvesse save).

## Testes
- `test/unit/save_data_test.gd`: ida e volta pelo JSON e recusa de versão, campo ausente e tipo errado.
- `test/unit/save_store_test.gd`: gravar e ler, arquivo ausente e corrompido.

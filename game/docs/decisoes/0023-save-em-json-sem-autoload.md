# 0023 — Save em JSON, sem autoload, com estado estável

- **Data**: 2026-12
- **Status**: aceita

## Contexto
O MVP V3 pede salvar pela pausa e voltar da posição exata, com o estado do player e dos
inimigos, e um "Continue" no menu inicial. O menu e o jogo são cenas separadas (decisão 0021),
então o save lido no menu precisa chegar à `LevelSequence`.

## Decisão
- **Formato:** JSON em `user://save.json`, montado por classes puras (`SaveData`,
  `CharacterState`) com `to_dict`/`from_dict` e um número de versão. `SaveStore` só grava e lê.
- **Sem autoload:** o menu lê o save, instancia a `LevelSequence`, entrega o save a ela
  (`pending_save`) antes de ela entrar na árvore e troca a cena com `change_scene_to_node`.
- **Cada nó guarda o próprio estado:** `Player` e `Enemy` capturam e aplicam um
  `CharacterState`; o `Encounter` junta os inimigos pelo nome do `SpawnPoint`; o `Level` junta os
  pensamentos já disparados; a `LevelSequence` monta o `SaveData`.
- **Estado estável:** guarda posição, rotação, vida, medidores e agressão, não o meio de uma ação.
  Ao carregar, a IA recomeça do estado base e as flechas no ar somem.

## Alternativas descartadas
- **Autoload `SaveManager`**: estado global só para levar o save do menu ao jogo, coisa que
  entregar o nó já preparado resolve.
- **`.tres` com `ResourceSaver`**: carregar um recurso de `user://` pode executar script embutido,
  e o arquivo fica preso aos nomes das classes. O JSON é legível, tem versão e se testa como dado.
- **Estado exato, quadro a quadro**: exigiria capturar timers e estados de todos os componentes e
  estados da IA, por um ganho pequeno.

## Consequências
Mudar o formato pede subir `SaveData.VERSION` (o save antigo é ignorado). Componente novo que
importa para o save precisa entrar no `capture`/`apply` do dono. Salvar no meio de uma investida
e carregar põe o capanga de volta na cautela; o ladrão com a faca volta ao arco.

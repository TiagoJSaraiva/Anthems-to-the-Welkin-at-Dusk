# Pensamentos e interação

## Propósito
Dar voz ao player: frases curtas que aparecem na tela, centralizadas na horizontal e um pouco
abaixo do meio, sem pausar o jogo. Disparadas por marcos da fase, ao entrar num lugar ou ao
examinar um objeto com a tecla de interação (E).

## Componentes
- `ui/thought/thought_display.tscn` + `ui/thought/thought_display.gd` (`ThoughtDisplay`,
  CanvasLayer na camada 5: acima do filtro de tela, abaixo do `ScreenFade`): `show_thought(text)`
  mostra o texto com fade e `clear()` o tira na hora. Instanciado na `LevelSequence`.
- `components/thought/thought_timing.gd` (`ThoughtTiming`): regra pura do tempo de leitura.
- `components/thought/thought_trigger.gd` (`ThoughtTrigger`, Node): um pensamento (`text`) e quando
  ele vale (`milestone`, `once`, `delay`). `fire()` emite `thought_requested(text)`; `mark_fired()` marca como já disparado (ao carregar
  um save). Entra no grupo `thought_triggers`.
- `components/thought/thought_zone.tscn` + `components/thought/thought_zone.gd` (`ThoughtZone`,
  Area3D com máscara `player`): dispara o `ThoughtTrigger` filho quando o player entra. Na fase,
  ligue "Editable Children" para editar o texto e o formato.
- `levels/level.gd` (`Level`): junta os `ThoughtTrigger` que estão dentro da fase, repassa os
  pedidos deles em `thought_requested` e dispara os marcados com um marco.
- `levels/level_sequence.gd` (`LevelSequence`): liga `Level.thought_requested` ao `ThoughtDisplay`
  e `Player.interaction_focus_changed` ao `InteractionPrompt`.
- `components/interaction/interactable.gd` (`Interactable`, Area3D na camada `interactables`): um
  objeto usável. `interact()` emite `interacted`; `prompt_height` diz onde a tecla aparece.
- `components/interaction/interactor.gd` (`Interactor`, Area3D com máscara `interactables`, filho
  do player): acompanha os objetos ao alcance, dá foco ao mais próximo e emite `focus_changed`.
  `try_interact()` usa o objeto em foco; `set_active(false)` (na morte) tira o foco.
- `components/interaction/interaction_rules.gd` (`InteractionRules`): regra pura do mais próximo.
- `ui/interaction/interaction_prompt.tscn` + `ui/interaction/interaction_prompt.gd`
  (`InteractionPrompt`, CanvasLayer na camada 5): selo com "E" sobre o objeto em foco, projetado
  pela câmera a cada quadro. É UI, então fica acima do filtro de tela.
- `levels/props/inspectable.tscn` + `levels/props/inspectable.gd` (`Inspectable`): prop provisório
  (marco de pedra) com `Interactable` e `ThoughtTrigger` (`once` desligado); examinar faz pensar.
  Na fase, ligue "Editable Children" para trocar o texto.
- `player/player.gd` (`Player`): com a ação `interact`, chama `Interactor.try_interact()`.

## Regras
- O texto fica entre 60% e 68% da altura da tela e entre 15% e 85% da largura, com quebra de
  linha.
- Surge em `fade_in_time` (0,3 s), fica o tempo de leitura e some em `fade_out_time` (0,5 s).
- Tempo de leitura: `base_hold_time` (1,5 s) + `hold_time_per_character` (0,05 s) por caractere,
  entre `min_hold_time` (2 s) e `max_hold_time` (7 s). Todos `@export` do `ThoughtDisplay`.
- Sem fila: um pensamento novo substitui o atual na hora.
- A troca de fase tira o pensamento da tela.
- **Marcos da fase** (`milestone` do `ThoughtTrigger`): `level_started` (a fase começou; use
  `delay` para passar o clarear da tela, 0,4 s) e `encounter_cleared` (o último inimigo morreu).
  Uma fase sem inimigos não chega a `encounter_cleared`.
- **Zona:** pensa quando o player entra na área.
- `once` (padrão): cada gatilho pensa uma vez por carga da fase. Morrer não recarrega a fase
  (respawn no lugar), então os pensamentos já vistos não voltam; um save guarda quais já
  dispararam, e eles não se repetem ao carregar. Entrar de novo na fase (depois da última, a
  sequência volta à primeira) os faz valer outra vez.
- **Interação:** o alcance é a soma das áreas (esfera de 0,8 m no player, 1,5 m no marco de
  pedra). Com vários objetos ao alcance, o foco fica no mais próximo no chão. A tecla vale só com o
  player podendo agir (vivo, de pé e fora da vulnerabilidade). O marco de pedra pode ser examinado de
  novo.

## Conteúdo de validação (fase 1)
Textos provisórios em inglês, em `levels/level_01.tscn` > `Thoughts`:
- `StartThought` (`level_started`, `delay` 1 s) e `ClearedThought` (`encounter_cleared`, 0,5 s).
- `FootprintsZone`: faixa de 2×6 m atravessando a estrada em x = -13, antes do primeiro capanga.
- `Milestone` (`Inspectable`): marco de pedra ao norte da estrada, em (-16, -3,5).

## Sinais
- `ThoughtTrigger.thought_requested` → `Level.thought_requested` (repasse) →
  `ThoughtDisplay.show_thought`, ligado pela `LevelSequence` a cada fase carregada.
- `ThoughtZone.body_entered` → `ThoughtZone._on_body_entered` → `ThoughtTrigger.fire()`.
- `Interactor.focus_changed` → `Player.interaction_focus_changed` (repasse) →
  `InteractionPrompt.set_target`, ligado pela `LevelSequence`.
- `Interactable.interacted` → `Inspectable._on_interactable_interacted` → `ThoughtTrigger.fire()`.

## Testes
- `test/unit/thought_timing_test.gd`: mínimo, crescimento com o texto e máximo.
- `test/unit/thought_trigger_test.gd`: emite o texto, `once`, repetível e `delay`.
- `test/unit/interaction_rules_test.gd`: mais próximo no chão, lista vazia e empate.
- `test/scenes/thought_flow_test.gd`: na fase 1, o pensamento do início aparece, a tecla de
  interação vai para o marco com o player perto e a ação `interact` mostra o texto dele.
- A posição da tecla na tela e a leitura dos textos não são testáveis: valide jogando.

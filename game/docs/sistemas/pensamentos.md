# Pensamentos

## Propósito
Dar voz ao player: frases curtas que aparecem na tela, centralizadas na horizontal e um pouco
abaixo do meio, sem pausar o jogo.

## Componentes
- `ui/thought/thought_display.tscn` + `ui/thought/thought_display.gd` (`ThoughtDisplay`,
  CanvasLayer na camada 5: acima do filtro de tela, abaixo do `ScreenFade`): `show_thought(text)`
  mostra o texto com fade e `clear()` o tira na hora. Instanciado na `LevelSequence`.
- `components/thought/thought_timing.gd` (`ThoughtTiming`): regra pura do tempo de leitura.

## Regras
- O texto fica entre 60% e 68% da altura da tela e entre 15% e 85% da largura, com quebra de
  linha.
- Surge em `fade_in_time` (0,3 s), fica o tempo de leitura e some em `fade_out_time` (0,5 s).
- Tempo de leitura: `base_hold_time` (1,5 s) + `hold_time_per_character` (0,05 s) por caractere,
  entre `min_hold_time` (2 s) e `max_hold_time` (7 s). Todos `@export` do `ThoughtDisplay`.
- Sem fila: um pensamento novo substitui o atual na hora.
- A troca de fase tira o pensamento da tela.

## Sinais
Nenhum.

## Testes
- `test/unit/thought_timing_test.gd`: mínimo, crescimento com o texto e máximo.

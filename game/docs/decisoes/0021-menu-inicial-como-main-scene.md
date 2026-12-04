# 0021 — Menu inicial como Main Scene

- **Data**: 2026-12
- **Status**: aceita

## Contexto
O MVP V3 pede um menu inicial (título, "Play" e "Quit"), sem o filtro de tela do jogo. A decisão
0017 fez da `LevelSequence` a Main Scene.

## Decisão
- A Main Scene passa a ser `ui/main_menu/main_menu.tscn` (`MainMenu`), uma cena à parte, sem o
  `ScreenFilter`.
- "Play" troca a cena inteira pela `LevelSequence` com `change_scene_to_packed`; a cena do jogo é
  um `@export` do menu. O resto da 0017 continua valendo: dentro do jogo, as fases seguem como
  cenas filhas da `LevelSequence`.
- Substitui só o ponto da 0017 que fazia da `LevelSequence` a Main Scene.

## Alternativas descartadas
- **Menu como sobreposição dentro da `LevelSequence`**: mistura menu e jogo, e exigiria esconder o
  filtro e pausar a fase enquanto o menu está aberto.
- **Autoload para trocar de cena com fade**: um singleton só para uma troca; a troca seca do menu
  para o jogo basta por enquanto, e a `LevelSequence` já começa preta e clareia.

## Consequências
O menu não depende de nada do jogo. Voltar ao menu de dentro do jogo (pausa, fim) vai exigir a
`LevelSequence` conhecer a cena do menu ou um caminho comum de troca de cena.

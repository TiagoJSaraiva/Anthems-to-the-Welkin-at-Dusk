# Menu

## Propósito
Tela de entrada do jogo: o título e os botões "Play" e "Quit", sem o filtro de tela. Decisão 0021.

## Componentes
- `ui/main_menu/main_menu.tscn` + `ui/main_menu/main_menu.gd` (`MainMenu`, Control, **Main Scene**):
  fundo escuro, título e os dois botões centralizados. A cena do jogo é o `@export game_scene`
  (`levels/level_sequence.tscn`).

## Regras
- "Play" troca a cena inteira pela `game_scene` (`change_scene_to_packed`); "Quit" fecha o jogo.
- O foco começa em "Play": Enter/Espaço jogam sem o mouse.
- Textos em inglês.
- Ainda não há volta ao menu de dentro do jogo.

## Sinais
- `PlayButton.pressed` → `MainMenu._on_play_button_pressed`; `QuitButton.pressed` →
  `MainMenu._on_quit_button_pressed`.

## Testes
- `test/scenes/main_menu_test.gd`: título, botões, foco em "Play" e nenhum `CanvasLayer` (filtro).

# Menu

## Propósito
Tela de entrada do jogo: o título e os botões "Play", "Config" e "Quit", sem o filtro de tela. Decisão 0021. Também a tela de configurações (volumes e lista de controles), usada pelo menu e pela pausa.

## Componentes
- `ui/main_menu/main_menu.tscn` + `ui/main_menu/main_menu.gd` (`MainMenu`, Control, **Main Scene**):
  fundo escuro, título e os botões centralizados, e a `SettingsMenu` escondida por cima. A cena do
  jogo é o `@export game_scene` (`levels/level_sequence.tscn`).
- `ui/settings/settings_menu.tscn` + `ui/settings/settings_menu.gd` (`SettingsMenu`, Control): fundo quase opaco, um slider de 0 a 100 por barramento ("Overall", "Music", "Effects"), a lista dos controles lida do input map (`CONTROL_LABELS`; ação que não existe fica de fora) e "Back". `open()` lê o arquivo e mostra; `close()` esconde e emite `closed`.

- `ui/settings/game_settings.gd` (`GameSettings`, RefCounted): volume de 0 a 100 de cada barramento de `BUSES` (`Master`, `Music`, `SFX`), gravado em `user://settings.cfg` (`ConfigFile`) e aplicado no `AudioServer` com `apply()`.
- `default_bus_layout.tres`: barramentos `Master`, `Music` e `SFX` (os dois últimos enviam para o `Master`).

## Regras
- "Play" troca a cena inteira pela `game_scene` (`change_scene_to_packed`); "Config" esconde os botões e abre a `SettingsMenu`; "Quit" fecha o jogo.
- As configurações gravadas são aplicadas ao abrir o menu e ao abrir a `LevelSequence` (o jogo pode ser aberto direto por ela).
- Na `SettingsMenu`, cada mudança de volume vale e é gravada na hora; "Back" ou Esc (`ui_cancel`) fecham, e o foco volta para quem abriu.
- Controles só para ver: mudar as teclas fica para depois.
- O foco começa em "Play": Enter/Espaço jogam sem o mouse.
- Textos em inglês.
- Ainda não há volta ao menu de dentro do jogo.
- **Volume:** escala linear de 0 a 100 convertida para dB (`linear_to_db`); 100 é 0 dB, 0 deixa o barramento mudo (-80 dB). Arquivo ausente ou ilegível vale volume máximo. O jogo ainda não tem som: os volumes valem para quando ele entrar (música no `Music`, efeitos no `SFX`).

## Sinais
- `PlayButton.pressed` → `MainMenu._on_play_button_pressed`; `ConfigButton.pressed` →
  `MainMenu._on_config_button_pressed`; `QuitButton.pressed` → `MainMenu._on_quit_button_pressed`.
- `SettingsMenu.closed` → `MainMenu._on_settings_menu_closed`: botões de volta, foco em "Config".

## Testes
- `test/unit/game_settings_test.gd`: conversão para dB, limites, gravação e leitura, aplicação nos barramentos.
- `test/scenes/main_menu_test.gd`: título, botões, foco em "Play", nenhum `CanvasLayer` (filtro) e "Config" abrindo e "Back" fechando as configurações.

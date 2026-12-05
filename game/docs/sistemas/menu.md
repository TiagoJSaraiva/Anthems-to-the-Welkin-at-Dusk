# Menu

## Propósito
Tela de entrada do jogo: o título e os botões "Continue" (só com save), "New Game", "Config" e "Quit", sem o filtro de tela. Decisão 0021. Também a tela de configurações (volumes e lista de controles), usada pelo menu e pela pausa, e a pausa do jogo (Esc).

## Componentes
- `ui/main_menu/main_menu.tscn` + `ui/main_menu/main_menu.gd` (`MainMenu`, Control, **Main Scene**):
  fundo escuro, título e os botões centralizados, e a `SettingsMenu` escondida por cima. A cena do
  jogo é o `@export game_scene` (`levels/level_sequence.tscn`).
- `ui/settings/settings_menu.tscn` + `ui/settings/settings_menu.gd` (`SettingsMenu`, Control): fundo quase opaco, um slider de 0 a 100 por barramento ("Overall", "Music", "Effects"), a lista dos controles lida do input map (`CONTROL_LABELS`; ação que não existe fica de fora) e "Back". `open()` lê o arquivo e mostra; `close()` esconde e emite `closed`.

- `ui/settings/game_settings.gd` (`GameSettings`, RefCounted): volume de 0 a 100 de cada barramento de `BUSES` (`Master`, `Music`, `SFX`), gravado em `user://settings.cfg` (`ConfigFile`) e aplicado no `AudioServer` com `apply()`.
- `default_bus_layout.tres`: barramentos `Master`, `Music` e `SFX` (os dois últimos enviam para o `Master`).

- `ui/pause_menu/pause_menu.tscn` + `ui/pause_menu/pause_menu.gd` (`PauseMenu`, CanvasLayer na camada 20, `process_mode` Always): "Resume", "Config", "Save" e "Quit", uma linha com o resultado do save, a pergunta de saída ("Save and quit", "Quit without saving", "Cancel") e uma `SettingsMenu`. Instanciada na `LevelSequence`.

## Regras
- "Continue" só aparece com um save válido em `save_path` (`SaveStore.read`, lido ao abrir o menu): instancia a `game_scene`, entrega o save em `pending_save` e troca a cena com `change_scene_to_node` (decisão 0023).
- "New Game" troca a cena inteira pela `game_scene` (`change_scene_to_packed`), do zero; o save não é apagado, só substituído no próximo "Save".
- "Config" esconde os botões e abre a `SettingsMenu`; "Quit" fecha o jogo.
- As configurações gravadas são aplicadas ao abrir o menu e ao abrir a `LevelSequence` (o jogo pode ser aberto direto por ela).
- Na `SettingsMenu`, cada mudança de volume vale e é gravada na hora; "Back" ou Esc (`ui_cancel`) fecham, e o foco volta para quem abriu.
- Controles só para ver: mudar as teclas fica para depois.
- O foco começa no primeiro botão ("Continue" com save, senão "New Game"): Enter/Espaço jogam sem o mouse.
- Textos em inglês.
- **Pausa:** Esc (`pause`) abre, pela `LevelSequence`, só quando daria para salvar (fora da troca de fase e da morte). Aberta, pausa a árvore (`get_tree().paused`); fechar retoma. Esc dentro dela fecha as configurações ou a pergunta de saída, e sem nada por cima retoma o jogo.
- "Save" grava o save (`LevelSequence.save_game`, em `save_path`) e mostra "Saved." ou "Could not save.".
- "Quit" volta ao menu inicial (`menu_scene_path`, `change_scene_to_file`). Se não salvou desde que a pausa abriu, pergunta antes: "Save and quit" salva e sai (se a gravação falhar, fica na pausa com o aviso), "Quit without saving" sai, "Cancel" volta aos botões.
- Os timers de jogo que esperam (`ThoughtTrigger.delay`, a espera da tela de morte) respeitam a pausa (`create_timer(..., false)`).
- **Volume:** escala linear de 0 a 100 convertida para dB (`linear_to_db`); 100 é 0 dB, 0 deixa o barramento mudo (-80 dB). Arquivo ausente ou ilegível vale volume máximo. O jogo ainda não tem som: os volumes valem para quando ele entrar (música no `Music`, efeitos no `SFX`).

## Sinais
- `ContinueButton.pressed` → `MainMenu._on_continue_button_pressed`; `NewGameButton.pressed` →
  `MainMenu._on_new_game_button_pressed`; `ConfigButton.pressed` →
  `MainMenu._on_config_button_pressed`; `QuitButton.pressed` → `MainMenu._on_quit_button_pressed`.
- `SettingsMenu.closed` → `MainMenu._on_settings_menu_closed`: botões de volta, foco em "Config" (igual na pausa, `PauseMenu._on_settings_menu_closed`).
- `PauseMenu.save_requested` → `LevelSequence._on_pause_menu_save_requested`: grava e responde com `PauseMenu.show_save_result(ok)`.
- `PauseMenu.quit_requested` → `LevelSequence._on_pause_menu_quit_requested`: fecha a pausa e troca o jogo pelo menu inicial.

## Testes
- `test/scenes/pause_menu_test.gd`: Esc pausa e retoma (enviado pela viewport), "Save" grava num caminho de teste, sair sem salvar pergunta e sair depois de salvar não pergunta.
- `test/unit/game_settings_test.gd`: conversão para dB, limites, gravação e leitura, aplicação nos barramentos.
- `test/scenes/main_menu_test.gd` (lê o save de um caminho de teste): título e botões, "Continue" escondido sem save e com o foco quando há save, nenhum `CanvasLayer` (filtro) e "Config" abrindo e "Back" fechando as configurações.

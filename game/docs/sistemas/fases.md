# Fases

## Propósito
Encadear cenas jogáveis: o player entra por um lado (oeste), segue o caminho enfrentando os
inimigos posicionados e sai pelo outro (leste). A saída só abre sem inimigos vivos. A troca de
fase escurece e clareia a tela. Ao morrer, o player revive onde caiu, sem recomeçar a fase.
Decisões 0017 e 0022.

## Componentes
- `levels/level_sequence.gd` + `.tscn` (`LevelSequence`, cena do jogo, aberta pelo menu; decisão 0021): carrega as fases da lista `levels` em ordem, cria o player no início de cada uma, enquadra a `FixedCamera` em `view_bounds` da fase, liga o painel de debug e cuida da morte e do respawn do player. Monta e aplica o save (`capture`, `save_game`, `pending_save`; ver `save.md`). Trata o F5 (reaparecer os inimigos da fase atual).
- `levels/level.gd` (`Level`): raiz de cada fase. `start(player)` dá o alvo ao encontro e spawna; `get_player_start()`; `respawn_enemies()`; `calm()`; `resume_after_respawn(player, radius, seconds)`; com um save, `start(player, save)` restaura inimigos e pensamentos (ver `save.md`). Abre a saída quando o encontro emite `all_enemies_died` (ou na hora, se não houver inimigos). Dispara os marcos de pensamento `level_started` e `encounter_cleared` e repassa os pedidos de pensamento da fase (ver `pensamentos.md`).
- `levels/level_exit.gd` + `.tscn` (`LevelExit`): barreira vermelha translúcida (StaticBody3D na camada `world`) com `opening_width` metros ao longo de Z local e, logo depois dela em +X local, uma área que detecta só o player (máscara `player`). `open()` tira a barreira; com ela aberta, a entrada do player emite `player_entered`.
- `ui/transition/screen_fade.gd` + `.tscn` (`ScreenFade`): CanvasLayer (camada 10) com um ColorRect preto; `fade_out()` e `fade_in()` podem ser aguardados (`fade_out_time` e `fade_in_time`, 0,4 s cada).
- `ui/death_screen/death_screen.gd` + `.tscn` (`DeathScreen`): CanvasLayer (camada 11, acima do `ScreenFade`) com um preto e uma frase centralizada. `play(death_number)` cobre o jogo (`cover_fade_in_time`, 1 s), mostra a frase (surge em 0,8 s, fica `text_hold_time` = 3 s, some em 0,8 s) e termina com a tela ainda preta; `lift()` tira o preto (1 s).
- `ui/death_screen/death_texts.gd` (`DeathTexts`, Resource) + `death_texts.tres`: frases por número da morte (a primeira morte mostra a primeira frase; passada a última, ela se repete). Frases provisórias em inglês.
- `levels/props/tree.tscn` e `rock.tscn`: props placeholder com colisão na camada `world` (barram corpos e flechas). Árvore: tronco (cilindro) e copa (esfera); pedra: caixa.

## Fases
Todas com chão de 44×24 m (de -22 a 22 em X, de -12 a 12 em Z), bordas, o player começando a 2 m da borda oeste olhando para leste e a saída (6 m de abertura) na borda leste.

| Cena | Caminho | Inimigos |
|---|---|---|
| `level_01.tscn` | Estrada reta pela floresta (z = 0); pensamentos de validação e um marco de pedra para examinar (`pensamentos.md`) | 2 capangas, 1 ladrão |
| `level_02.tscn` | Caminho em S entre pedras (entra em z = 6, passa por z = -6, sai em z = 6) | 2 capangas, 2 ladrões |
| `level_03.tscn` | Estrada até uma clareira com quatro pedras e saída do outro lado | 3 capangas, 2 ladrões |

Os props foram espalhados por um gerador fora do projeto; daqui em diante, as cenas são editadas no editor. As árvores ficam a mais de ~2,5 m ao sul do caminho, para a copa não cobrir o caminho na tela (a câmera vem do sul).

## Regras
- **Saída:** fechada enquanto houver inimigo vivo na fase; abre quando o último morre. O F5 reaparece os inimigos e fecha a saída de novo.
- **Troca de fase:** com o player na área da saída aberta, ele para, a tela escurece, a fase é trocada pela próxima (depois da última, volta à primeira) e a tela clareia.
- **Morte do player e respawn** (decisão 0022): os inimigos o largam e o encontro lembra quem lutava; depois de `death_screen_delay` (1 s), a `DeathScreen` cobre o jogo e mostra a frase da morte número `death_count`. Por baixo do preto, o player revive deitado onde caiu (vida cheia). A tela sai, ele levanta (`stand_up_time`, 2 s), os inimigos vivos a até `respawn_stun_radius` (6 m) dele ficam atordoados por `respawn_stun_time` (2 s) e quem lutava volta a ter o player como alvo. A fase não recomeça: inimigos mortos continuam mortos e a saída fica como estava.
- Durante a morte não há troca de fase, e vice-versa (uma espera a outra terminar).
- O player é recriado a cada fase, com vida cheia. A contagem de mortes (`death_count`) segue entre as fases.
- Inimigos sem navmesh: vão em linha reta e deslizam nos props (`move_and_slide`).

## Sinais
- `Encounter.all_enemies_died` → `Level._on_encounter_all_enemies_died`: abre a saída e dispara o marco de pensamento `encounter_cleared`.
- `LevelExit.player_entered` → `Level._on_exit_player_entered` → `Level.exit_reached` → `LevelSequence._on_level_exit_reached`: próxima fase.
- `Player.died` → `LevelSequence._on_player_died`: tela de morte e respawn; `Player.stood_up` encerra o fluxo e chama `Level.resume_after_respawn`.
- `Level.thought_requested(text)` → `ThoughtDisplay.show_thought`: pensamento da fase (ligado pela `LevelSequence`).
- `LevelSequence.level_loaded(index)`: fase carregada (para testes e, no futuro, HUD).

## Testes
- `test/unit/death_texts_test.gd`: frase por morte, repetição da última, lista vazia.
- `test/scenes/respawn_flow_test.gd`: o player revive onde caiu com vida cheia, o inimigo já morto continua morto, o próximo fica atordoado e os longe não.
- `test/scenes/level_flow_test.gd`: a saída começa fechada, abre depois de matar os inimigos e o player nela leva à fase seguinte.

# Status

## Onde paramos
- **MVP V1 (combate e jogabilidade) implementado** e ajustado para um jogo mais rápido. Escopo no Notion (página MVP, seção v1).
- **MVP V3 implementado** (escopo no Notion, página MVP, seção v3): pensamentos, respawn, tela de morte, menus (inicial, pausa, config), save e inventário protótipo. Falta validar jogando.
- **Menu inicial** (Main Scene `ui/main_menu/main_menu.tscn`, decisão 0021): "Continue" (só com save válido), "New Game", "Config" e "Quit", em inglês, sem o filtro de tela. Ver `docs/sistemas/menu.md`.
- **Respawn** (decisão 0022, `docs/sistemas/fases.md`): morrer mostra a tela de morte (preto, frase pelo número da morte, `death_texts.tres` provisório) e o player revive deitado onde caiu, com vida cheia; ao levantar (2 s), os inimigos a até 6 m ficam atordoados por 2 s e quem lutava volta à luta. A fase não recarrega (a arena de teste ainda recarrega).
- **Pausa** (Esc): "Resume", "Config", "Save" e "Quit"; sair sem ter salvado nessa pausa pergunta antes e volta ao menu inicial. **Config**: volumes geral, música e efeitos (barramentos `Master`, `Music`, `SFX`, em `user://settings.cfg`; o jogo ainda não tem som) e lista de controles só para ver.
- **Save** (decisão 0023, `docs/sistemas/save.md`): um save em JSON (`user://save.json`) com fase, mortes, player, inimigos por `SpawnPoint` e pensamentos já vistos. Estado estável: a IA recomeça do estado base e flechas no ar somem.
- **Inventário** (I, `docs/sistemas/inventario.md`): lista à esquerda e prévia 3D girando à direita, com três itens provisórios sem uso (espada, flecha, livro).
- **Pensamentos e interação** (`docs/sistemas/pensamentos.md`): texto do player centralizado um pouco abaixo do meio da tela (UI, acima do filtro), com fade e tempo de leitura pelo tamanho do texto; sem fila, o novo substitui o atual. Gatilhos: marcos da fase (`level_started`, `encounter_cleared`), zonas (`ThoughtZone`) e objetos examinados com E (`Interactable` + `Interactor` no player); a tecla "E" aparece na UI sobre o objeto em foco. A fase 1 tem textos provisórios em inglês e um marco de pedra para examinar.
- **Fluxo em fases** (`levels/level_sequence.tscn`, aberta pelo menu; decisão 0017): três cenas encadeadas com props placeholder (árvores e pedras de primitivas). O player entra pelo oeste, vence os inimigos e sai pelo leste; a saída só abre sem inimigos vivos; a troca escurece e clareia a tela; morrer recomeça a fase atual. Detalhes em `docs/sistemas/fases.md`. A arena plana ficou como cena de teste (`arena/arena.tscn`).
- **Controles:** WASD move e o player olha para onde anda; J ataca na direção em que ele está virado; K segura o escudo (o olhar trava, para recuar defendendo). Velocidade igual em qualquer direção.
- **Ritmo:** ataque do player a cada 0,6 s (2 ataques/s pedem 0,5 s, mas o golpe dura 0,6 s); investida do capanga depois de 0,8 s de cautela (ladrão com adaga, 0,6 s), com preparo de 0,6 s (ladrão, 0,45 s), que é o tempo para reagir. Golpes corpo a corpo têm knockback leve (metade no escudo; nada no parry, no choque e nas flechas).
- **Câmera fixa** de frente, inclinada a 45°, enquadrando a cena inteira e refazendo o zoom quando a janela muda. Janela base 1920×1080, aberta maximizada e redimensionável.
- Onde ajustar cada número: tabela em `docs/sistemas/combate.md` ("Onde ajustar os números"). Todo número fictício está em `.tres` ou `@export`.
- Visual provisório com personagens animados do KayKit Adventurers 1.0 (CC0).
- **Animação em camadas** (decisão 0018): o `CharacterAnimator` monta em código uma `AnimationTree` com o corpo inteiro embaixo e a guarda só do tronco para cima. Inimigos na cautela e o player com o escudo andam com as pernas em vez de deslizar. Ao circular com a guarda, o `UpperBodyTwist` desfaz no tronco o giro de 60° do clipe de correr de lado: as pernas correm de lado e o tronco fica virado para o alvo (decisão 0024). Detalhes em `docs/sistemas/visual.md`.
- **Auditoria por fluxo** (decisão 0019): o `/revisar` dispara um subagente `revisor-fluxo` por fluxo tocado (comentário que não bate, nota desatualizada, duplicação, código morto); `tudo` audita o jogo inteiro. Primeira rodada feita: `##` corrigidos, funções sem uso removidas e a regra de histerese de distância dos inimigos unificada em `DistanceHysteresis`.
- Texturas do KayKit reimportadas pelo Godot com compressão de vídeo e mipmaps (conversão automática ao detectar uso em 3D).
- MCP `godot` conferido: roda o projeto certo mesmo com outros editores abertos (recebe o caminho a cada chamada).
- **Filtro de tela** (contribuição #1, `docs/sistemas/filtro-de-tela.md`): dithering pixelado de 3 px em cinzas quentes, com realce vermelho/laranja, e filme de rolo antigo por cima, na sequência de fases e na arena; a UI fica sem filtro.
- **Escudo e intervalo do ataque:** ao abaixar o escudo o intervalo recomeça em `guard_lowered_cooldown_scale` (0,5, em `player_config.tres`); o parry perfeito usa `perfect_parry_cooldown_scale` (0,2); reerguer o escudo espera `release_lockout` de 0,2 s.
- **Sem elementos de debug e avisos provisórios na tela:** saíram o painel de balanceamento (F3), o texto sobre os inimigos, as cores de aviso (preparo, vulnerável, morto) e o quadrado do golpe (`CombatVisual`). A leitura do combate fica só nas animações. O F5 (reaparecer inimigos) continua.
- Check completo: 188 testes.

## Próximo passo
- Validar jogando a leitura do combate sem as cores e o quadrado do golpe: dá para reagir à investida só pela animação de preparo (que ainda desliza), perceber o inimigo atordoado e o alcance da própria espada.
- Validar jogando a cautela e a investida mais rápida: a torção da cintura ao circular (pernas na diagonal, tronco de frente; se ficar torcido demais, compensar só uma fração); se o impacto do clipe de golpe ainda bate com o dano (até ~0,1 s de atraso com o preparo menor); se ainda dá para defender ou fugir da investida, sobretudo a do ladrão.
- Validar jogando o V3:
  - Morte e respawn: tempo da tela de morte (~6,6 s no total) e leitura das frases; o levantar (`stand_up_time` 2 s contra 2,33 s do `Lie_StandUp`) e se a pose final emenda bem no `Idle`; raio (6 m) e tempo (2 s) do atordoamento (`@export` da `LevelSequence`).
  - Save: salvar no meio da luta, sair, "Continue": inimigos na posição, com vida e agressão.
  - Pausa e inventário: Esc nas configurações e na pergunta de saída, foco pelo teclado, enquadramento e luz dos três itens na prévia.
- Validar jogando o menu (Continue/New Game/Config/Quit com mouse e Enter) e os pensamentos da fase 1: posição do "E" sobre o marco de pedra, inclusive com a janela redimensionada (projeção pela câmera); leitura e tempo dos textos (`@export` do `ThoughtDisplay`); alcance da interação (~2,3 m).
- Textos definitivos dos pensamentos e das frases da tela de morte.
- MVP V4 (Notion): passar as plantas para cenas e substituir os menus provisórios pelos definitivos.
- Validar jogando o intervalo menor do ataque depois de soltar o escudo (ajustar `guard_lowered_cooldown_scale` se ficar agressivo).
- Validar o filtro de tela jogando: leitura dos personagens com o pixel de 3 px; FPS com os dois passes (Compatibility); riscos e tremulação não cansam (`streak_strength`, `flicker_strength`); vinheta e desfoque de borda não atrapalham (`vignette_strength`, `edge_blur_radius`).
- O desenvolvedor valida as camadas jogando: passos na cautela (avançar, recuar, circular) e com o escudo; circular usa `Running_Strafe` a ~0,3× e pode parecer câmera lenta (criar `strafe_reference_speed` se precisar); postura do tronco sobre o quadril (trocar `upper_body_root` para `chest` no `.tres` se inclinar estranho); defesa em movimento só no tronco.
- Olhar as texturas dos personagens e das armas em busca de manchas da compressão de vídeo (se houver, marcar como Lossless na importação).
- O desenvolvedor joga as três cenas e valida: girar para onde anda ao mirar o golpe, olhar travado com o escudo, força do knockback, ritmo mais rápido, leitura dos personagens com a câmera afastada.
- Trocar os props placeholder aos poucos, testando a jogabilidade.
- Plano separado para navegação dos inimigos (navmesh): hoje vão em linha reta e podem enroscar nos props.
- Receber o escopo do MVP v2 (no Notion: fluidez dos controles, um inimigo com IA realista, shader, props no mapa).

## Bloqueios
- Nenhum.

## Pendências
- Balanceamento: os capangas investem sincronizados (mesmo `time_to_lunge`); uma variação aleatória resolveria se ficar agressivo demais.
- Visual: o preparo da investida desliza (avança com o clipe de golpe no corpo inteiro; dá para pôr o golpe na camada de cima); o capanga toca a defesa de escudo (`Block_Hit`) ao refletir golpes; o ladrão atordoado mostra a besta mesmo na luta de faca.
- Arco: o ladrão usa besta; o arco existe no KayKit Adventurers 2.0 (download manual no itch.io).
- Jogo embutido na aba Game do editor: o tamanho é o da aba, não o da janela configurada.
- Os testes de cena que seguram o escudo reafirmam a ação a cada quadro e contam as quedas na mensagem de falha (houve uma falha intermitente, provável perda de foco da janela); se voltar a falhar, investigar com essa contagem.

# Status

## Onde paramos
- **MVP V1 (combate e jogabilidade) implementado** e ajustado para um jogo mais rápido. Escopo no Notion (página MVP, seção v1).
- **MVP V3 começado** (escopo ainda aberto): menu inicial e mecânica de pensamento com interação.
- **Menu inicial** (Main Scene `ui/main_menu/main_menu.tscn`, decisão 0021): título, "Play" e "Quit", em inglês, sem o filtro de tela. "Play" troca a cena pela sequência de fases. Ainda não há volta ao menu de dentro do jogo. Ver `docs/sistemas/menu.md`.
- **Pensamentos e interação** (`docs/sistemas/pensamentos.md`): texto do player centralizado um pouco abaixo do meio da tela (UI, acima do filtro), com fade e tempo de leitura pelo tamanho do texto; sem fila, o novo substitui o atual. Gatilhos: marcos da fase (`level_started`, `encounter_cleared`), zonas (`ThoughtZone`) e objetos examinados com E (`Interactable` + `Interactor` no player); a tecla "E" aparece na UI sobre o objeto em foco. A fase 1 tem textos provisórios em inglês e um marco de pedra para examinar.
- **Fluxo em fases** (`levels/level_sequence.tscn`, aberta pelo menu; decisão 0017): três cenas encadeadas com props placeholder (árvores e pedras de primitivas). O player entra pelo oeste, vence os inimigos e sai pelo leste; a saída só abre sem inimigos vivos; a troca escurece e clareia a tela; morrer recomeça a fase atual. Detalhes em `docs/sistemas/fases.md`. A arena plana ficou como cena de teste (`arena/arena.tscn`).
- **Controles:** WASD move e o player olha para onde anda; J ataca na direção em que ele está virado; K segura o escudo (o olhar trava, para recuar defendendo). Velocidade igual em qualquer direção.
- **Ritmo:** ataque do player a cada 0,6 s (2 ataques/s pedem 0,5 s, mas o golpe dura 0,6 s); investida do capanga depois de 0,8 s de cautela (ladrão com adaga, 0,6 s). Golpes corpo a corpo têm knockback leve (metade no escudo; nada no parry, no choque e nas flechas).
- **Câmera fixa** de frente, inclinada a 45°, enquadrando a cena inteira e refazendo o zoom quando a janela muda. Janela base 1920×1080, aberta maximizada e redimensionável.
- Onde ajustar cada número: tabela em `docs/sistemas/combate.md` ("Onde ajustar os números"). Todo número fictício está em `.tres` ou `@export`.
- Visual provisório com personagens animados do KayKit Adventurers 1.0 (CC0).
- **Animação em camadas** (decisão 0018): o `CharacterAnimator` monta em código uma `AnimationTree` com o corpo inteiro embaixo e a guarda só do tronco para cima. Inimigos na cautela e o player com o escudo andam com as pernas em vez de deslizar. Detalhes em `docs/sistemas/visual.md`.
- **Auditoria por fluxo** (decisão 0019): o `/revisar` dispara um subagente `revisor-fluxo` por fluxo tocado (comentário que não bate, nota desatualizada, duplicação, código morto); `tudo` audita o jogo inteiro. Primeira rodada feita: `##` corrigidos, funções sem uso removidas e a regra de histerese de distância dos inimigos unificada em `DistanceHysteresis`.
- Texturas do KayKit reimportadas pelo Godot com compressão de vídeo e mipmaps (conversão automática ao detectar uso em 3D).
- MCP `godot` conferido: roda o projeto certo mesmo com outros editores abertos (recebe o caminho a cada chamada).
- **Filtro de tela** (contribuição #1, `docs/sistemas/filtro-de-tela.md`): dithering pixelado de 3 px em cinzas quentes, com realce vermelho/laranja, e filme de rolo antigo por cima, na sequência de fases e na arena; a UI fica sem filtro.
- **Escudo e intervalo do ataque:** ao abaixar o escudo o intervalo recomeça em `guard_lowered_cooldown_scale` (0,5, em `player_config.tres`); o parry perfeito usa `perfect_parry_cooldown_scale` (0,2); reerguer o escudo espera `release_lockout` de 0,2 s.
- Check completo: 141 testes.

## Próximo passo
- Validar jogando o menu (Play/Quit com mouse e Enter) e os pensamentos da fase 1: posição do "E" sobre o marco de pedra, inclusive com a janela redimensionada (projeção pela câmera); leitura e tempo dos textos (`@export` do `ThoughtDisplay`); alcance da interação (~2,3 m).
- Definir o resto do escopo do MVP V3 (volta ao menu, textos definitivos dos pensamentos).
- Validar jogando o intervalo menor do ataque depois de soltar o escudo (ajustar `guard_lowered_cooldown_scale` se ficar agressivo).
- Validar o filtro de tela jogando: leitura dos personagens com o pixel de 3 px; o laranja do preparo da investida segue colorido e o amarelo da vulnerabilidade (vira cinza claro) ainda se lê; FPS com os dois passes (Compatibility); riscos e tremulação não cansam (`streak_strength`, `flicker_strength`); vinheta e desfoque de borda não atrapalham (`vignette_strength`, `edge_blur_radius`).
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

class_name LevelSequence
extends Node3D
## Cena principal: carrega as fases em ordem. Põe o player no início de cada uma, enquadra a
## câmera nela e liga o painel de debug. Quando o player sai pela saída aberta, escurece a tela,
## troca para a próxima fase (depois da última, volta à primeira) e clareia. Quando o player morre,
## mostra a tela de morte, revive o player deitado onde caiu e, quando ele levanta, atordoa os
## inimigos próximos e a luta continua; a fase não recomeça. Esc abre a pausa, por onde se salva e
## se volta ao menu inicial; I abre o inventário.

signal level_loaded(index: int)

## Fases, na ordem em que são jogadas.
@export var levels: Array[PackedScene] = []
## Cena do player, instanciada de novo a cada fase (com vida cheia).
@export var player_scene: PackedScene
## Índice da fase em que o jogo começa.
@export var start_index: int = 0
## Segundos entre a morte do player e a tela de morte.
@export var death_screen_delay: float = 1.0
## Metros em volta do player, quando ele levanta, em que os inimigos ficam atordoados.
@export var respawn_stun_radius: float = 6.0
## Segundos de atordoamento dos inimigos próximos quando o player levanta.
@export var respawn_stun_time: float = 2.0
## Menu inicial, aberto ao sair pela pausa. Caminho, e não PackedScene: o menu já referencia esta
## cena, e as duas se carregariam em ciclo.
@export_file("*.tscn") var menu_scene_path: String = "res://ui/main_menu/main_menu.tscn"

var current_level: Level
var current_index: int = -1
var player: Player
## Quantas vezes o player morreu no jogo; escolhe a frase da tela de morte.
var death_count: int = 0
## Save a carregar em vez de começar do zero; atribua antes de a cena entrar na árvore.
var pending_save: SaveData
## Onde a pausa grava o save (outro caminho nos testes).
var save_path: String = SaveStore.PATH

# Impede começar uma troca de fase ou uma morte no meio de outra.
var _busy: bool = false

@onready var camera: FixedCamera = $FixedCamera
@onready var fade: ScreenFade = $ScreenFade
@onready var death_screen: DeathScreen = $DeathScreen
@onready var debug_overlay: DebugOverlay = $DebugOverlay
@onready var thought_display: ThoughtDisplay = $ThoughtDisplay
@onready var interaction_prompt: InteractionPrompt = $InteractionPrompt
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var inventory_menu: InventoryMenu = $InventoryMenu
@onready var _level_slot: Node3D = $LevelSlot


## Aplica as configurações gravadas (o jogo também abre direto por esta cena), liga a pausa, dá a
## câmera à tecla de interação, começa com a tela preta, carrega a fase inicial (ou a de
## `pending_save`, no estado salvo) e clareia.
func _ready() -> void:
	GameSettings.load_from().apply()
	pause_menu.save_requested.connect(_on_pause_menu_save_requested)
	pause_menu.quit_requested.connect(_on_pause_menu_quit_requested)
	if levels.is_empty() or player_scene == null:
		push_warning("%s: LevelSequence sem fases ou sem player_scene." % get_path())
		return
	interaction_prompt.camera = camera
	fade.set_black()
	if pending_save != null:
		death_count = pending_save.death_count
		load_level(pending_save.level_index, pending_save)
		pending_save = null
	else:
		load_level(start_index)
	await fade.fade_in()


## Esc (`pause`) abre a pausa, e I (`inventory`), o inventário, se nenhum dos dois estiver aberto
## e desse para salvar (fora da troca de fase e da morte). F5 (`debug_respawn_enemies`) reaparece
## os inimigos da fase atual e fecha a saída dela. Com o jogo pausado, este nó não recebe input;
## quem trata as teclas é o menu aberto.
func _unhandled_input(event: InputEvent) -> void:
	var menus_closed: bool = not pause_menu.is_open() and not inventory_menu.is_open()
	if event.is_action_pressed("pause") and menus_closed and can_save():
		get_viewport().set_input_as_handled()
		pause_menu.open()
	elif event.is_action_pressed("inventory") and menus_closed and can_save():
		get_viewport().set_input_as_handled()
		inventory_menu.open()
	elif event.is_action_pressed("debug_respawn_enemies") and current_level != null:
		current_level.respawn_enemies()


## Troca na hora a fase atual pela de índice `index` (dá a volta na lista), com um player novo no
## início dela, e emite `level_loaded`. Com `save`, o player, os inimigos e os pensamentos já vistos
## ficam como no save. O pensamento e a tecla de interação da fase anterior saem da tela; os
## pensamentos da nova vão para o `ThoughtDisplay`, e o foco de interação do player, para o
## `InteractionPrompt`.
func load_level(index: int, save: SaveData = null) -> void:
	if current_level != null:
		_level_slot.remove_child(current_level)
		current_level.queue_free()
	thought_display.clear()
	interaction_prompt.set_target(null)
	current_index = wrapi(index, 0, levels.size())
	current_level = levels[current_index].instantiate() as Level
	_level_slot.add_child(current_level)
	player = player_scene.instantiate() as Player
	current_level.add_child(player)
	player.global_transform = current_level.get_player_start()
	if save != null:
		player.apply_state(save.player)
	player.camera = camera
	player.died.connect(_on_player_died)
	player.interaction_focus_changed.connect(interaction_prompt.set_target)
	current_level.exit_reached.connect(_on_level_exit_reached)
	current_level.thought_requested.connect(thought_display.show_thought)
	current_level.start(player, save)
	camera.frame(current_level.view_bounds)
	debug_overlay.player = player
	debug_overlay.encounter = current_level.encounter
	level_loaded.emit(current_index)


## Devolve se dá para salvar agora: com uma fase carregada, sem troca de fase nem morte em curso.
func can_save() -> bool:
	return current_level != null and not _busy and not player.health.is_dead()


## Devolve o save do momento: fase, mortes, player, inimigos e pensamentos já vistos.
func capture() -> SaveData:
	var save: SaveData = SaveData.new()
	save.level_index = current_index
	save.death_count = death_count
	save.player = player.capture_state()
	save.enemies = current_level.encounter.capture_states()
	save.fired_thoughts = current_level.get_fired_thoughts()
	return save


## Grava o save do momento em `path`; devolve o erro (`OK` se gravou).
func save_game(path: String = SaveStore.PATH) -> Error:
	return SaveStore.write(capture(), path)


## Escurece, troca para a fase `index` e clareia. Ignorado se já houver uma troca ou uma morte em
## curso.
func _transition_to(index: int) -> void:
	if _busy:
		return
	_busy = true
	player.set_physics_process(false)
	await fade.fade_out()
	load_level(index)
	await fade.fade_in()
	_busy = false


## A pausa pediu para salvar: grava em `save_path` e mostra o resultado nela.
func _on_pause_menu_save_requested() -> void:
	pause_menu.show_save_result(save_game(save_path) == OK)


## A pausa confirmou a saída: retoma a árvore e troca o jogo pelo menu inicial.
func _on_pause_menu_quit_requested() -> void:
	pause_menu.close()
	get_tree().change_scene_to_file(menu_scene_path)


## O player saiu pela saída aberta: vai para a próxima fase.
func _on_level_exit_reached() -> void:
	_transition_to(current_index + 1)


## O player morreu: os inimigos o largam e, depois de `death_screen_delay`, a tela de morte cobre
## o jogo. Por baixo do preto, o player revive deitado onde caiu; a tela sai, ele levanta, os
## inimigos a até `respawn_stun_radius` ficam atordoados e quem lutava volta à luta.
func _on_player_died() -> void:
	_busy = true
	death_count += 1
	current_level.calm()
	# O timer respeita a pausa (process_always = false), como o resto do jogo.
	await get_tree().create_timer(death_screen_delay, false).timeout
	await death_screen.play(death_count)
	thought_display.clear()
	player.revive()
	await death_screen.lift()
	player.stand_up()
	await player.stood_up
	current_level.resume_after_respawn(player, respawn_stun_radius, respawn_stun_time)
	_busy = false

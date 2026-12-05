class_name Level
extends Node3D
## Uma fase: o player entra por um lado, passa pelos inimigos do encontro e sai pelo outro. A
## saída só abre quando não sobra inimigo vivo. Quem carrega a fase (`LevelSequence`) põe o player
## no início, chama `start` e ouve `exit_reached` e `thought_requested`. Os `ThoughtTrigger` da fase
## pensam pelos marcos `level_started` (em `start`) e `encounter_cleared` (último inimigo morto).

signal exit_reached
## Um `ThoughtTrigger` da fase pediu que o player pense `text`.
signal thought_requested(text: String)

const MILESTONE_LEVEL_STARTED: StringName = &"level_started"
const MILESTONE_ENCOUNTER_CLEARED: StringName = &"encounter_cleared"

## Área do mundo que a câmera fixa enquadra.
@export var view_bounds: AABB = AABB(Vector3(-22.0, 0.0, -12.0), Vector3(44.0, 2.0, 24.0))

var _thought_triggers: Array[ThoughtTrigger] = []

@onready var encounter: Encounter = $Encounter
@onready var exit: LevelExit = $Exit
@onready var _player_start: Marker3D = $PlayerStart


## Liga a abertura da saída ao fim dos inimigos, repassa a chegada do player à saída e os pedidos
## de pensamento dos `ThoughtTrigger` que estão dentro da fase.
func _ready() -> void:
	encounter.all_enemies_died.connect(_on_encounter_all_enemies_died)
	exit.player_entered.connect(_on_exit_player_entered)
	for node: Node in get_tree().get_nodes_in_group(ThoughtTrigger.GROUP):
		var trigger: ThoughtTrigger = node as ThoughtTrigger
		if trigger != null and is_ancestor_of(trigger):
			_thought_triggers.append(trigger)
			trigger.thought_requested.connect(thought_requested.emit)


## Começa a fase contra `player`: dá o alvo ao encontro, spawna os inimigos, abre a saída se não
## houver nenhum e dispara os pensamentos do marco `level_started`. Com `save`, os inimigos e os
## pensamentos já disparados vêm dele (um pensamento de uma vez já visto não volta).
func start(player: Player, save: SaveData = null) -> void:
	encounter.target = player
	if save == null:
		encounter.spawn_all()
	else:
		_restore_fired_thoughts(save.fired_thoughts)
		encounter.restore(save.enemies)
	_sync_exit()
	_reach_milestone(MILESTONE_LEVEL_STARTED)


## Devolve os caminhos, relativos à fase, dos `ThoughtTrigger` de uma vez que já dispararam.
func get_fired_thoughts() -> Array[String]:
	var paths: Array[String] = []
	for trigger: ThoughtTrigger in _thought_triggers:
		if trigger.once and trigger.has_fired():
			paths.append(String(get_path_to(trigger)))
	return paths


## Devolve onde o player começa a fase (posição e direção).
func get_player_start() -> Transform3D:
	return _player_start.global_transform


## Remove os inimigos, spawna de novo e fecha a saída (o F5 de teste).
func respawn_enemies() -> void:
	encounter.respawn_all()
	_sync_exit()


## Faz os inimigos largarem o player (na morte dele).
func calm() -> void:
	encounter.calm_all()


## Retoma a luta depois que o player revive e levanta: atordoa por `stun_time` segundos os
## inimigos a até `stun_radius` metros dele e devolve o player como alvo a quem lutava.
func resume_after_respawn(player: Player, stun_radius: float, stun_time: float) -> void:
	encounter.stun_within(player.global_position, stun_radius, stun_time)
	encounter.resume(player)


## Marca como disparados os `ThoughtTrigger` da fase nos caminhos `paths` (relativos à fase).
func _restore_fired_thoughts(paths: Array[String]) -> void:
	for trigger: ThoughtTrigger in _thought_triggers:
		if paths.has(String(get_path_to(trigger))):
			trigger.mark_fired()


## Abre a saída sem inimigos vivos; fecha com algum.
func _sync_exit() -> void:
	if encounter.get_alive_count() == 0:
		exit.open()
	else:
		exit.close()


## Dispara os `ThoughtTrigger` da fase marcados com `milestone`.
func _reach_milestone(milestone: StringName) -> void:
	for trigger: ThoughtTrigger in _thought_triggers:
		if trigger.milestone == milestone:
			trigger.fire()


## O último inimigo morreu: abre a saída e dispara os pensamentos do marco `encounter_cleared`.
func _on_encounter_all_enemies_died() -> void:
	exit.open()
	_reach_milestone(MILESTONE_ENCOUNTER_CLEARED)


## O player chegou à saída aberta: avisa quem carregou a fase.
func _on_exit_player_entered() -> void:
	exit_reached.emit()

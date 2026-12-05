extends GdUnitTestSuite
## Respawn: o player morre, a tela de morte passa, ele revive deitado onde caiu e levanta; os
## inimigos perto dele ficam atordoados, os longe não, e o inimigo já morto continua morto.

const SEQUENCE_SCENE: String = "res://levels/level_sequence.tscn"
## Tempo curto para cada etapa da tela de morte e do levantar, para o teste andar rápido.
const SHORT_TIME: float = 0.05
## Folga para todo o fluxo terminar, em quadros de física.
const FLOW_PHYSICS_FRAMES: int = 240


## Encurta as esperas da morte, da tela de morte e do levantar.
func _shorten_times(sequence: LevelSequence) -> void:
	sequence.death_screen_delay = SHORT_TIME
	var screen: DeathScreen = sequence.death_screen
	screen.cover_fade_in_time = SHORT_TIME
	screen.text_fade_in_time = SHORT_TIME
	screen.text_hold_time = SHORT_TIME
	screen.text_fade_out_time = SHORT_TIME
	screen.cover_fade_out_time = SHORT_TIME
	sequence.player.recovery.stand_up_time = SHORT_TIME


## Devolve os inimigos vivos do encontro de `level`.
func _alive_enemies(level: Level) -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	for child: Node in level.encounter.get_children():
		var enemy: Enemy = child as Enemy
		if enemy != null and not enemy.is_queued_for_deletion():
			enemies.append(enemy)
	return enemies


func test_player_revives_where_he_fell_and_stuns_nearby_enemies() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SEQUENCE_SCENE)
	var sequence: LevelSequence = runner.scene() as LevelSequence
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	_shorten_times(sequence)
	var level: Level = sequence.current_level
	var enemies: Array[Enemy] = _alive_enemies(level)
	assert_int(enemies.size()).is_greater_equal(3)
	enemies[0].health.damage(enemies[0].health.max_health)
	var near: Enemy = enemies[1]
	var death_position: Vector3 = near.global_position + Vector3(2.0, 0.0, 0.0)
	sequence.player.global_position = death_position
	sequence.player.health.damage(sequence.player.health.max_health)
	var stood: Array[bool] = [false]
	sequence.player.stood_up.connect(func() -> void: stood[0] = true)
	for frame: int in FLOW_PHYSICS_FRAMES:
		if stood[0]:
			break
		await get_tree().physics_frame
	assert_bool(stood[0]).is_true()
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	var player: Player = sequence.player
	assert_int(sequence.current_index).is_equal(0)
	assert_int(sequence.death_count).is_equal(1)
	assert_bool(sequence.death_screen.is_covering()).is_false()
	assert_bool(player.can_act()).is_true()
	assert_float(player.health.current_health).is_equal(player.health.max_health)
	assert_float(player.global_position.distance_to(death_position)).is_less(0.5)
	assert_int(level.encounter.get_alive_count()).is_equal(enemies.size() - 1)
	assert_bool(near.vulnerability.is_vulnerable()).is_true()
	for enemy: Enemy in _alive_enemies(level):
		var distance: float = (
			CombatGeometry.flatten(enemy.global_position - player.global_position).length()
		)
		if distance > sequence.respawn_stun_radius + 1.0:
			assert_bool(enemy.vulnerability.is_vulnerable()).is_false()

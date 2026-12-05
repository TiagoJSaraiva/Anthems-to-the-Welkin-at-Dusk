extends GdUnitTestSuite
## Save: o estado capturado no meio da fase volta igual ao carregar (player, inimigo morto, vida
## de inimigo, pensamento já visto) e um save entregue antes de a cena entrar na árvore abre a fase
## dele.

const SEQUENCE_SCENE: String = "res://levels/level_sequence.tscn"
## Mais que o atraso do pensamento de início da fase 1 (1 s) e o surgir dele, em quadros de física.
const THOUGHT_PHYSICS_FRAMES: int = 100


## Devolve os inimigos vivos do encontro de `level`, na ordem da árvore.
func _alive_enemies(level: Level) -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	for child: Node in level.encounter.get_children():
		var enemy: Enemy = child as Enemy
		if enemy != null and not enemy.is_queued_for_deletion():
			enemies.append(enemy)
	return enemies


## Devolve `save` depois de passar pelo JSON, como no arquivo.
func _through_json(save: SaveData) -> SaveData:
	var text: String = JSON.stringify(save.to_dict())
	return SaveData.from_dict(JSON.parse_string(text) as Dictionary)


func test_captured_state_comes_back_on_load() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SEQUENCE_SCENE)
	var sequence: LevelSequence = runner.scene() as LevelSequence
	await CombatTestArena.await_physics_frames(get_tree(), THOUGHT_PHYSICS_FRAMES)
	var enemies: Array[Enemy] = _alive_enemies(sequence.current_level)
	enemies[0].health.damage(enemies[0].health.max_health)
	enemies[1].health.damage(10.0)
	var wounded_health: float = enemies[1].health.current_health
	var wounded_point: String = String(enemies[1].name).trim_suffix("Enemy")
	sequence.player.global_position = Vector3(-10.0, 0.0, 3.0)
	sequence.player.health.damage(30.0)
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	var player_position: Vector3 = sequence.player.global_position
	assert_bool(sequence.can_save()).is_true()
	var save: SaveData = _through_json(sequence.capture())
	assert_object(save).is_not_null()
	assert_array(save.fired_thoughts).is_not_empty()
	sequence.load_level(save.level_index, save)
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	var player: Player = sequence.player
	assert_float(player.global_position.distance_to(player_position)).is_less(0.3)
	assert_float(player.health.current_health).is_equal_approx(70.0, 0.01)
	assert_int(sequence.current_level.encounter.get_alive_count()).is_equal(enemies.size() - 1)
	var restored: Enemy = (
		sequence.current_level.encounter.get_node("%sEnemy" % wounded_point) as Enemy
	)
	assert_float(restored.health.current_health).is_equal_approx(wounded_health, 0.01)
	await CombatTestArena.await_physics_frames(get_tree(), THOUGHT_PHYSICS_FRAMES)
	assert_str(sequence.thought_display.get_current_text()).is_empty()


func test_pending_save_opens_its_level() -> void:
	var save: SaveData = SaveData.new()
	save.level_index = 1
	save.death_count = 2
	save.player.position = Vector3(0.0, 0.0, 0.0)
	save.player.health = 50.0
	save.player.guard_health = 100.0
	var sequence: LevelSequence = auto_free((load(SEQUENCE_SCENE) as PackedScene).instantiate())
	sequence.pending_save = save
	var runner: GdUnitSceneRunner = scene_runner(sequence)
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	assert_int(sequence.current_index).is_equal(1)
	assert_int(sequence.death_count).is_equal(2)
	assert_float(sequence.player.health.current_health).is_equal_approx(50.0, 0.01)
	assert_object(sequence.pending_save).is_null()
	assert_object(runner).is_not_null()

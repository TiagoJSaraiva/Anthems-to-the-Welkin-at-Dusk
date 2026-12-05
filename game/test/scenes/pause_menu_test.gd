extends GdUnitTestSuite
## Pausa: Esc pausa e retoma o jogo, "Save" grava o save, e sair sem ter salvado pergunta antes.

const SEQUENCE_SCENE: String = "res://levels/level_sequence.tscn"
const PAUSE_SCENE: String = "res://ui/pause_menu/pause_menu.tscn"
const TEST_SAVE_PATH: String = "user://test_pause_save.json"


func after_test() -> void:
	get_tree().paused = false
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(TEST_SAVE_PATH)


## Aperta e solta Esc pela viewport, como no jogo: o evento passa por todos os nós (o
## `simulate_action_pressed` do runner só chama a raiz da cena).
func _press_pause() -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = &"pause"
		event.pressed = pressed
		get_tree().root.push_input(event)
	await get_tree().process_frame


func test_escape_pauses_and_resumes_and_save_writes_the_file() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SEQUENCE_SCENE)
	var sequence: LevelSequence = runner.scene() as LevelSequence
	sequence.save_path = TEST_SAVE_PATH
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	await _press_pause()
	assert_bool(get_tree().paused).is_true()
	assert_bool(sequence.pause_menu.is_open()).is_true()
	assert_bool(sequence.pause_menu.resume_button.has_focus()).is_true()
	sequence.pause_menu.save_button.pressed.emit()
	assert_bool(SaveStore.exists(TEST_SAVE_PATH)).is_true()
	assert_str(sequence.pause_menu.save_status.text).is_equal(PauseMenu.SAVED_TEXT)
	await _press_pause()
	assert_bool(get_tree().paused).is_false()
	assert_bool(sequence.pause_menu.is_open()).is_false()


func test_quit_without_saving_asks_first() -> void:
	var runner: GdUnitSceneRunner = scene_runner(PAUSE_SCENE)
	var menu: PauseMenu = runner.scene() as PauseMenu
	var quits: Array[int] = [0]
	menu.quit_requested.connect(func() -> void: quits[0] += 1)
	menu.save_requested.connect(func() -> void: menu.show_save_result(true))
	menu.open()
	menu.quit_button.pressed.emit()
	assert_bool(menu.is_confirming_quit()).is_true()
	assert_int(quits[0]).is_equal(0)
	menu.cancel_quit_button.pressed.emit()
	assert_bool(menu.is_confirming_quit()).is_false()
	menu.quit_button.pressed.emit()
	menu.quit_without_saving_button.pressed.emit()
	assert_int(quits[0]).is_equal(1)


func test_quit_after_saving_does_not_ask() -> void:
	var runner: GdUnitSceneRunner = scene_runner(PAUSE_SCENE)
	var menu: PauseMenu = runner.scene() as PauseMenu
	var quits: Array[int] = [0]
	menu.quit_requested.connect(func() -> void: quits[0] += 1)
	menu.save_requested.connect(func() -> void: menu.show_save_result(true))
	menu.open()
	menu.save_button.pressed.emit()
	menu.quit_button.pressed.emit()
	assert_bool(menu.is_confirming_quit()).is_false()
	assert_int(quits[0]).is_equal(1)

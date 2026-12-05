extends GdUnitTestSuite
## Inventário: I abre e pausa o jogo com o primeiro item na prévia, selecionar troca o item e o
## modelo, e I fecha e retoma.

const SEQUENCE_SCENE: String = "res://levels/level_sequence.tscn"


func after_test() -> void:
	get_tree().paused = false


## Aperta e solta I pela viewport, como no jogo (o runner só chamaria a raiz da cena).
func _press_inventory() -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = &"inventory"
		event.pressed = pressed
		get_tree().root.push_input(event)
	await get_tree().process_frame


func test_inventory_opens_shows_items_and_closes() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SEQUENCE_SCENE)
	var sequence: LevelSequence = runner.scene() as LevelSequence
	var menu: InventoryMenu = sequence.inventory_menu
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	await _press_inventory()
	assert_bool(get_tree().paused).is_true()
	assert_bool(menu.is_open()).is_true()
	assert_int(menu.item_list.item_count).is_equal(3)
	assert_int(menu.get_selected()).is_equal(0)
	assert_str(menu.item_name.text).is_equal(menu.items[0].display_name)
	var first_model: Node3D = menu.get_preview_model()
	assert_object(first_model).is_not_null()
	menu.item_list.select(2)
	menu.item_list.item_selected.emit(2)
	await get_tree().process_frame
	assert_str(menu.item_name.text).is_equal(menu.items[2].display_name)
	assert_str(menu.item_description.text).is_not_empty()
	assert_object(menu.get_preview_model()).is_not_same(first_model)
	await _press_inventory()
	assert_bool(get_tree().paused).is_false()
	assert_bool(menu.is_open()).is_false()

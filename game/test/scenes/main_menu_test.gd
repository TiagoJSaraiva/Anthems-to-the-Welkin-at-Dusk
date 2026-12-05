extends GdUnitTestSuite
## Menu inicial: título e botões, "Continue" só com save e foco no primeiro botão, nenhum filtro de
## tela e configurações que abrem e fecham por cima.

const MENU_SCENE: String = "res://ui/main_menu/main_menu.tscn"
const TEST_SAVE_PATH: String = "user://test_menu_save.json"


func after_test() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(TEST_SAVE_PATH)


## Abre o menu lendo o save de `TEST_SAVE_PATH` (nunca o save de verdade) e devolve-o pronto.
func _open_menu() -> MainMenu:
	var menu: MainMenu = auto_free((load(MENU_SCENE) as PackedScene).instantiate())
	menu.save_path = TEST_SAVE_PATH
	scene_runner(menu)
	await get_tree().process_frame
	return menu


func test_menu_without_save_hides_continue() -> void:
	var menu: MainMenu = await _open_menu()
	var title: Label = menu.get_node("%Title") as Label
	assert_str(title.text).is_equal("Anthems to the Welkin at Dusk")
	assert_bool(menu.continue_button.visible).is_false()
	assert_str(menu.new_game_button.text).is_equal("New Game")
	assert_str(menu.config_button.text).is_equal("Config")
	assert_str(menu.quit_button.text).is_equal("Quit")
	assert_bool(menu.new_game_button.has_focus()).is_true()
	assert_object(menu.game_scene).is_not_null()
	assert_array(menu.find_children("*", "CanvasLayer", true, false)).is_empty()


func test_menu_with_save_shows_continue_first() -> void:
	SaveStore.write(SaveData.new(), TEST_SAVE_PATH)
	var menu: MainMenu = await _open_menu()
	assert_bool(menu.continue_button.visible).is_true()
	assert_str(menu.continue_button.text).is_equal("Continue")
	assert_bool(menu.continue_button.has_focus()).is_true()


func test_config_opens_settings_and_back_returns_to_buttons() -> void:
	var menu: MainMenu = await _open_menu()
	assert_bool(menu.settings_menu.visible).is_false()
	menu.config_button.pressed.emit()
	await get_tree().process_frame
	assert_bool(menu.settings_menu.visible).is_true()
	assert_bool(menu.new_game_button.is_visible_in_tree()).is_false()
	assert_object(menu.settings_menu.get_slider(&"Music")).is_not_null()
	assert_bool(menu.settings_menu.get_slider(&"Master").has_focus()).is_true()
	menu.settings_menu.back_button.pressed.emit()
	await get_tree().process_frame
	assert_bool(menu.settings_menu.visible).is_false()
	assert_bool(menu.config_button.has_focus()).is_true()

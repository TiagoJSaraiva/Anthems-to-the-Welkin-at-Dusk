extends GdUnitTestSuite
## Menu inicial: título e botões, foco em "Play", nenhum filtro de tela e configurações que abrem e
## fecham por cima.

const MENU_SCENE: String = "res://ui/main_menu/main_menu.tscn"


func test_menu_shows_title_and_buttons_without_screen_filter() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU_SCENE)
	var menu: MainMenu = runner.scene() as MainMenu
	await get_tree().process_frame
	var title: Label = menu.get_node("%Title") as Label
	assert_str(title.text).is_equal("Anthems to the Welkin at Dusk")
	assert_str(menu.play_button.text).is_equal("Play")
	assert_str(menu.config_button.text).is_equal("Config")
	assert_str(menu.quit_button.text).is_equal("Quit")
	assert_bool(menu.play_button.has_focus()).is_true()
	assert_object(menu.game_scene).is_not_null()
	assert_array(menu.find_children("*", "CanvasLayer", true, false)).is_empty()


func test_config_opens_settings_and_back_returns_to_buttons() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU_SCENE)
	var menu: MainMenu = runner.scene() as MainMenu
	await get_tree().process_frame
	assert_bool(menu.settings_menu.visible).is_false()
	menu.config_button.pressed.emit()
	await get_tree().process_frame
	assert_bool(menu.settings_menu.visible).is_true()
	assert_bool(menu.play_button.is_visible_in_tree()).is_false()
	assert_object(menu.settings_menu.get_slider(&"Music")).is_not_null()
	assert_bool(menu.settings_menu.get_slider(&"Master").has_focus()).is_true()
	menu.settings_menu.back_button.pressed.emit()
	await get_tree().process_frame
	assert_bool(menu.settings_menu.visible).is_false()
	assert_bool(menu.config_button.has_focus()).is_true()

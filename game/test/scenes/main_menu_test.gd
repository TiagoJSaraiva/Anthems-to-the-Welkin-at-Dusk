extends GdUnitTestSuite
## Menu inicial: título e os dois botões, foco em "Play" e nenhum filtro de tela.

const MENU_SCENE: String = "res://ui/main_menu/main_menu.tscn"


func test_menu_shows_title_and_buttons_without_screen_filter() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MENU_SCENE)
	var menu: MainMenu = runner.scene() as MainMenu
	await get_tree().process_frame
	var title: Label = menu.get_node("%Title") as Label
	assert_str(title.text).is_equal("Anthems to the Welkin at Dusk")
	assert_str(menu.play_button.text).is_equal("Play")
	assert_str(menu.quit_button.text).is_equal("Quit")
	assert_bool(menu.play_button.has_focus()).is_true()
	assert_object(menu.game_scene).is_not_null()
	assert_array(menu.find_children("*", "CanvasLayer", true, false)).is_empty()

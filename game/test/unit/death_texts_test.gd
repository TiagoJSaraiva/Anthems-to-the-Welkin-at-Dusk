extends GdUnitTestSuite
## Frases da tela de morte: uma por morte, a última se repete.


func _texts() -> DeathTexts:
	var texts: DeathTexts = DeathTexts.new()
	texts.texts = ["first", "second", "third"]
	return texts


func test_each_death_shows_its_text() -> void:
	var texts: DeathTexts = _texts()
	assert_str(texts.text_for(1)).is_equal("first")
	assert_str(texts.text_for(2)).is_equal("second")
	assert_str(texts.text_for(3)).is_equal("third")


func test_last_text_repeats_after_the_list() -> void:
	assert_str(_texts().text_for(9)).is_equal("third")


func test_number_below_one_shows_the_first() -> void:
	assert_str(_texts().text_for(0)).is_equal("first")


func test_empty_list_shows_nothing() -> void:
	assert_str(DeathTexts.new().text_for(1)).is_equal("")

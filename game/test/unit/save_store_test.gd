extends GdUnitTestSuite
## Gravação do save: ida e volta pelo arquivo, arquivo ausente e arquivo corrompido.

const TEST_PATH: String = "user://test_save.json"


func after_test() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)


func test_write_then_read_returns_the_save() -> void:
	var save: SaveData = SaveData.new()
	save.level_index = 1
	save.death_count = 4
	assert_int(SaveStore.write(save, TEST_PATH)).is_equal(OK)
	assert_bool(SaveStore.exists(TEST_PATH)).is_true()
	var loaded: SaveData = SaveStore.read(TEST_PATH)
	assert_object(loaded).is_not_null()
	assert_int(loaded.level_index).is_equal(1)
	assert_int(loaded.death_count).is_equal(4)


func test_missing_file_reads_null() -> void:
	assert_bool(SaveStore.exists(TEST_PATH)).is_false()
	assert_object(SaveStore.read(TEST_PATH)).is_null()


func test_corrupted_file_reads_null() -> void:
	var file: FileAccess = FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string("{ not json")
	file.close()
	assert_object(SaveStore.read(TEST_PATH)).is_null()

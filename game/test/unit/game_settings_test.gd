extends GdUnitTestSuite
## Configurações do jogador: conversão de volume, gravação e aplicação nos barramentos.

const TEST_PATH: String = "user://test_settings.cfg"


func after_test() -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)


func test_volume_to_db_maps_full_half_and_zero() -> void:
	assert_float(GameSettings.volume_to_db(100.0)).is_equal_approx(0.0, 0.001)
	assert_float(GameSettings.volume_to_db(50.0)).is_equal_approx(-6.02, 0.01)
	assert_float(GameSettings.volume_to_db(0.0)).is_equal(GameSettings.SILENT_DB)
	assert_float(GameSettings.volume_to_db(150.0)).is_equal_approx(0.0, 0.001)


func test_defaults_are_full_volume() -> void:
	var settings: GameSettings = GameSettings.new()
	for bus: StringName in GameSettings.BUSES:
		assert_float(settings.get_volume(bus)).is_equal(GameSettings.MAX_VOLUME)


func test_set_volume_clamps_and_ignores_unknown_bus() -> void:
	var settings: GameSettings = GameSettings.new()
	settings.set_volume(&"Music", 140.0)
	settings.set_volume(&"SFX", -5.0)
	settings.set_volume(&"Voice", 10.0)
	assert_float(settings.get_volume(&"Music")).is_equal(100.0)
	assert_float(settings.get_volume(&"SFX")).is_equal(0.0)
	assert_bool(settings.volumes.has(&"Voice")).is_false()


func test_save_and_load_round_trip() -> void:
	var settings: GameSettings = GameSettings.new()
	settings.set_volume(&"Master", 70.0)
	settings.set_volume(&"Music", 25.0)
	settings.set_volume(&"SFX", 0.0)
	assert_int(settings.save_to(TEST_PATH)).is_equal(OK)
	var loaded: GameSettings = GameSettings.load_from(TEST_PATH)
	assert_float(loaded.get_volume(&"Master")).is_equal(70.0)
	assert_float(loaded.get_volume(&"Music")).is_equal(25.0)
	assert_float(loaded.get_volume(&"SFX")).is_equal(0.0)


func test_missing_file_loads_defaults() -> void:
	var loaded: GameSettings = GameSettings.load_from("user://no_such_settings.cfg")
	assert_float(loaded.get_volume(&"Master")).is_equal(GameSettings.MAX_VOLUME)


func test_apply_sets_bus_volume_and_mute() -> void:
	var settings: GameSettings = GameSettings.new()
	settings.set_volume(&"Music", 50.0)
	settings.set_volume(&"SFX", 0.0)
	settings.apply()
	var music: int = AudioServer.get_bus_index(&"Music")
	var sfx: int = AudioServer.get_bus_index(&"SFX")
	assert_int(music).is_greater(0)
	assert_float(AudioServer.get_bus_volume_db(music)).is_equal_approx(-6.02, 0.01)
	assert_bool(AudioServer.is_bus_mute(sfx)).is_true()
	GameSettings.new().apply()
	assert_bool(AudioServer.is_bus_mute(sfx)).is_false()

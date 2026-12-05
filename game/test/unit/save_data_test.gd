extends GdUnitTestSuite
## Dados do save: ida e volta pelo dicionário e recusa de versão, campo ausente ou tipo errado.


func _sample() -> SaveData:
	var save: SaveData = SaveData.new()
	save.level_index = 2
	save.death_count = 3
	save.player.position = Vector3(1.5, 0.0, -4.0)
	save.player.yaw = 1.2
	save.player.health = 60.0
	save.player.vulnerability_meter = 25.0
	save.player.guard_health = 80.0
	var dead: CharacterState = CharacterState.new()
	dead.alive = false
	save.enemies["SpawnA"] = dead
	var fighting: CharacterState = CharacterState.new()
	fighting.position = Vector3(-3.0, 0.0, 2.0)
	fighting.health = 40.0
	fighting.aggressive = true
	save.enemies["SpawnB"] = fighting
	save.fired_thoughts = ["Thoughts/Start", "Stone/Interactable/ThoughtTrigger"]
	return save


## Devolve `data` depois de passar pelo texto do JSON, como no arquivo.
func _through_json(data: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(data)) as Dictionary


func test_round_trip_through_json_keeps_everything() -> void:
	var loaded: SaveData = SaveData.from_dict(_through_json(_sample().to_dict()))
	assert_object(loaded).is_not_null()
	assert_int(loaded.level_index).is_equal(2)
	assert_int(loaded.death_count).is_equal(3)
	assert_vector(loaded.player.position).is_equal_approx(
		Vector3(1.5, 0.0, -4.0), Vector3.ONE * 0.001
	)
	assert_float(loaded.player.yaw).is_equal_approx(1.2, 0.001)
	assert_float(loaded.player.health).is_equal(60.0)
	assert_float(loaded.player.vulnerability_meter).is_equal(25.0)
	assert_float(loaded.player.guard_health).is_equal(80.0)
	assert_bool(loaded.enemies["SpawnA"].alive).is_false()
	assert_bool(loaded.enemies["SpawnB"].aggressive).is_true()
	assert_float(loaded.enemies["SpawnB"].health).is_equal(40.0)
	assert_array(loaded.fired_thoughts).is_equal(
		["Thoughts/Start", "Stone/Interactable/ThoughtTrigger"]
	)


func test_other_version_is_rejected() -> void:
	var data: Dictionary = _sample().to_dict()
	data["version"] = SaveData.VERSION + 1
	assert_object(SaveData.from_dict(data)).is_null()


func test_missing_field_is_rejected() -> void:
	var data: Dictionary = _sample().to_dict()
	data.erase("fired_thoughts")
	assert_object(SaveData.from_dict(data)).is_null()


func test_wrong_type_in_character_is_rejected() -> void:
	var data: Dictionary = _sample().to_dict()
	(data["player"] as Dictionary)["position"] = [1.0, "x", 2.0]
	assert_object(SaveData.from_dict(data)).is_null()
	data = _sample().to_dict()
	((data["enemies"] as Dictionary)["SpawnA"] as Dictionary)["alive"] = "no"
	assert_object(SaveData.from_dict(data)).is_null()

extends GdUnitTestSuite
## Objeto mais próximo: medido no chão, -1 sem objetos, empate fica com o primeiro.


func test_empty_list_has_no_nearest() -> void:
	var positions: Array[Vector3] = []
	assert_int(InteractionRules.nearest_index(Vector3.ZERO, positions)).is_equal(-1)


func test_picks_the_closest_on_the_ground() -> void:
	var positions: Array[Vector3] = [Vector3(3.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0)]
	assert_int(InteractionRules.nearest_index(Vector3.ZERO, positions)).is_equal(1)


func test_height_is_ignored() -> void:
	# O segundo está mais perto no chão, embora mais longe em 3D.
	var positions: Array[Vector3] = [Vector3(1.5, 0.0, 0.0), Vector3(1.0, 5.0, 0.0)]
	assert_int(InteractionRules.nearest_index(Vector3.ZERO, positions)).is_equal(1)


func test_tie_keeps_the_first() -> void:
	var positions: Array[Vector3] = [Vector3(1.0, 0.0, 0.0), Vector3(-1.0, 0.0, 0.0)]
	assert_int(InteractionRules.nearest_index(Vector3.ZERO, positions)).is_equal(0)

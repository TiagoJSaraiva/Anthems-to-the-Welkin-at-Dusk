extends GdUnitTestSuite
## Regras do respawn: quem está no raio em volta do player que levanta.


func test_picks_positions_inside_radius_in_order() -> void:
	var positions: Array[Vector3] = [
		Vector3(3.0, 0.0, 0.0), Vector3(10.0, 0.0, 0.0), Vector3(0.0, 0.0, -2.0)
	]
	var found: Array[int] = RespawnRules.indices_within(Vector3.ZERO, positions, 5.0)
	assert_array(found).is_equal([0, 2])


func test_ignores_height_and_includes_the_edge() -> void:
	var positions: Array[Vector3] = [Vector3(5.0, 20.0, 0.0)]
	var found: Array[int] = RespawnRules.indices_within(Vector3.ZERO, positions, 5.0)
	assert_array(found).is_equal([0])


func test_empty_list_and_negative_radius_find_nothing() -> void:
	var empty: Array[Vector3] = []
	assert_array(RespawnRules.indices_within(Vector3.ZERO, empty, 5.0)).is_empty()
	var positions: Array[Vector3] = [Vector3.ZERO]
	assert_array(RespawnRules.indices_within(Vector3.ZERO, positions, -1.0)).is_empty()

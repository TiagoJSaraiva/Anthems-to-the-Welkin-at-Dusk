extends GdUnitTestSuite
## Prévia de item: escala pelo maior lado e centro na origem.


func test_fit_scale_uses_the_longest_side() -> void:
	var bounds: AABB = AABB(Vector3.ZERO, Vector3(0.5, 2.0, 1.0))
	assert_float(ItemPreviewRules.fit_scale(bounds, 1.0)).is_equal_approx(0.5, 0.001)


func test_fit_scale_of_empty_bounds_is_one() -> void:
	assert_float(ItemPreviewRules.fit_scale(AABB(), 1.0)).is_equal(1.0)


func test_centering_offset_moves_scaled_center_to_origin() -> void:
	var bounds: AABB = AABB(Vector3(1.0, 0.0, -2.0), Vector3(2.0, 2.0, 2.0))
	var offset: Vector3 = ItemPreviewRules.centering_offset(bounds, 0.5)
	assert_vector(offset).is_equal_approx(Vector3(-1.0, -0.5, 0.5), Vector3.ONE * 0.001)
	assert_vector(bounds.get_center() * 0.5 + offset).is_equal_approx(
		Vector3.ZERO, Vector3.ONE * 0.001
	)

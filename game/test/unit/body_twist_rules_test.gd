extends GdUnitTestSuite
## Torção do tronco: medida do giro vertical e rotação que o desfaz.

const TOLERANCE_DEGREES: float = 0.5


func test_yaw_offset_measures_turn_around_up_axis() -> void:
	var turned: Basis = Basis(Vector3.UP, deg_to_rad(60.0))
	var yaw: float = rad_to_deg(BodyTwistRules.yaw_offset(Basis.IDENTITY, turned))
	assert_float(yaw).is_equal_approx(60.0, TOLERANCE_DEGREES)


func test_yaw_offset_ignores_tilt() -> void:
	var tilted: Basis = (
		Basis(Vector3.UP, deg_to_rad(-30.0)) * Basis(Vector3.RIGHT, deg_to_rad(11.0))
	)
	var yaw: float = rad_to_deg(BodyTwistRules.yaw_offset(Basis.IDENTITY, tilted))
	assert_float(yaw).is_equal_approx(-30.0, TOLERANCE_DEGREES)


func test_yaw_offset_is_relative_to_rest() -> void:
	var rest: Basis = Basis(Vector3.UP, deg_to_rad(180.0))
	var pose: Basis = Basis(Vector3.UP, deg_to_rad(200.0))
	var yaw: float = rad_to_deg(BodyTwistRules.yaw_offset(rest, pose))
	assert_float(yaw).is_equal_approx(20.0, TOLERANCE_DEGREES)


func test_counter_rotation_cancels_parent_yaw_and_keeps_tilt() -> void:
	var tilt: Basis = Basis(Vector3.RIGHT, deg_to_rad(11.0))
	var parent: Basis = Basis(Vector3.UP, deg_to_rad(60.0)) * tilt
	var yaw: float = BodyTwistRules.yaw_offset(Basis.IDENTITY, parent)
	var parent_q: Quaternion = parent.get_rotation_quaternion()
	var local: Quaternion = BodyTwistRules.counter_rotation(parent_q, Quaternion.IDENTITY, yaw)
	var result: Basis = Basis(parent_q * local)
	var remaining: float = rad_to_deg(BodyTwistRules.yaw_offset(Basis.IDENTITY, result))
	assert_float(remaining).is_equal_approx(0.0, TOLERANCE_DEGREES)
	assert_bool(result.is_equal_approx(tilt)).is_true()


func test_counter_rotation_without_yaw_keeps_local_pose() -> void:
	var parent_q: Quaternion = Basis(Vector3.RIGHT, deg_to_rad(15.0)).get_rotation_quaternion()
	var local: Quaternion = Basis(Vector3.UP, deg_to_rad(-15.0)).get_rotation_quaternion()
	var result: Quaternion = BodyTwistRules.counter_rotation(parent_q, local, 0.0)
	assert_bool(result.is_equal_approx(local)).is_true()

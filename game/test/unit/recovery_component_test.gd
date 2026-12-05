extends GdUnitTestSuite
## Volta do chão: deitado até pedir para levantar, levantar dura `stand_up_time` e avisa uma vez.


func _make_recovery(stand_up_time: float) -> RecoveryComponent:
	var recovery: RecoveryComponent = auto_free(RecoveryComponent.new())
	recovery.stand_up_time = stand_up_time
	return recovery


func test_starts_up() -> void:
	var recovery: RecoveryComponent = _make_recovery(1.0)
	assert_bool(recovery.is_down()).is_false()
	assert_int(recovery.get_phase()).is_equal(RecoveryComponent.Phase.UP)


func test_lying_waits_for_stand_up() -> void:
	var recovery: RecoveryComponent = _make_recovery(1.0)
	recovery.lie_down()
	recovery._physics_process(5.0)
	assert_int(recovery.get_phase()).is_equal(RecoveryComponent.Phase.LYING)
	assert_bool(recovery.is_down()).is_true()


func test_standing_up_takes_stand_up_time_and_emits_once() -> void:
	var recovery: RecoveryComponent = _make_recovery(1.0)
	var count: Array[int] = [0]
	recovery.stood_up.connect(func() -> void: count[0] += 1)
	recovery.lie_down()
	recovery.stand_up()
	recovery._physics_process(0.6)
	assert_int(recovery.get_phase()).is_equal(RecoveryComponent.Phase.STANDING_UP)
	assert_int(count[0]).is_equal(0)
	recovery._physics_process(0.6)
	recovery._physics_process(0.6)
	assert_bool(recovery.is_down()).is_false()
	assert_int(count[0]).is_equal(1)


func test_stand_up_is_ignored_when_not_lying() -> void:
	var recovery: RecoveryComponent = _make_recovery(1.0)
	var count: Array[int] = [0]
	recovery.stood_up.connect(func() -> void: count[0] += 1)
	recovery.stand_up()
	assert_int(recovery.get_phase()).is_equal(RecoveryComponent.Phase.UP)
	assert_int(count[0]).is_equal(0)


func test_zero_stand_up_time_stands_at_once() -> void:
	var recovery: RecoveryComponent = _make_recovery(0.0)
	var count: Array[int] = [0]
	recovery.stood_up.connect(func() -> void: count[0] += 1)
	recovery.lie_down()
	recovery.stand_up()
	assert_bool(recovery.is_down()).is_false()
	assert_int(count[0]).is_equal(1)

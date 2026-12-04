extends GdUnitTestSuite
## Tempo de leitura de um pensamento: cresce com o texto, entre o mínimo e o máximo.

const BASE: float = 1.0
const PER_CHARACTER: float = 0.1
const MIN_TIME: float = 2.0
const MAX_TIME: float = 5.0


func _hold(text: String) -> float:
	return ThoughtTiming.hold_time(text, BASE, PER_CHARACTER, MIN_TIME, MAX_TIME)


func test_short_text_uses_min_time() -> void:
	assert_float(_hold("")).is_equal_approx(MIN_TIME, 0.0001)
	assert_float(_hold("Hm.")).is_equal_approx(MIN_TIME, 0.0001)


func test_time_grows_with_text_length() -> void:
	# 20 caracteres: 1 + 20 × 0,1 = 3 s.
	assert_float(_hold("12345678901234567890")).is_equal_approx(3.0, 0.0001)
	assert_float(_hold("1234567890123456789012345")).is_greater(_hold("12345678901234567890"))


func test_long_text_is_capped_at_max_time() -> void:
	assert_float(_hold("x".repeat(200))).is_equal_approx(MAX_TIME, 0.0001)

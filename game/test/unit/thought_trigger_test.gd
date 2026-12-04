extends GdUnitTestSuite
## Gatilho de pensamento: emite o texto, só uma vez com `once` e depois de `delay`.

const TEXT: String = "The woods are too quiet."

var _received: Array[String] = []


func before_test() -> void:
	_received.clear()


func _make_trigger(once: bool, delay: float) -> ThoughtTrigger:
	var trigger: ThoughtTrigger = auto_free(ThoughtTrigger.new()) as ThoughtTrigger
	trigger.text = TEXT
	trigger.once = once
	trigger.delay = delay
	trigger.thought_requested.connect(_on_thought_requested)
	add_child(trigger)
	return trigger


func _on_thought_requested(text: String) -> void:
	_received.append(text)


func test_fire_emits_text_and_joins_group() -> void:
	var trigger: ThoughtTrigger = _make_trigger(true, 0.0)
	assert_bool(trigger.is_in_group(ThoughtTrigger.GROUP)).is_true()
	trigger.fire()
	assert_array(_received).contains_exactly([TEXT])
	assert_bool(trigger.has_fired()).is_true()


func test_once_ignores_later_fires() -> void:
	var trigger: ThoughtTrigger = _make_trigger(true, 0.0)
	trigger.fire()
	trigger.fire()
	assert_int(_received.size()).is_equal(1)


func test_repeatable_fires_every_time() -> void:
	var trigger: ThoughtTrigger = _make_trigger(false, 0.0)
	trigger.fire()
	trigger.fire()
	assert_int(_received.size()).is_equal(2)


func test_delay_postpones_the_thought() -> void:
	var trigger: ThoughtTrigger = _make_trigger(true, 0.1)
	trigger.fire()
	assert_array(_received).is_empty()
	await get_tree().create_timer(0.2).timeout
	assert_array(_received).contains_exactly([TEXT])

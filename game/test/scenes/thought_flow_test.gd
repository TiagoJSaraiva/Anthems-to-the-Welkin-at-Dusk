extends GdUnitTestSuite
## Pensamentos na fase 1: o do início aparece sozinho, e examinar o marco de pedra com E mostra o
## texto dele, com a tecla de interação sobre o marco.

const SEQUENCE_SCENE: String = "res://levels/level_sequence.tscn"
## Mais que o clarear (0,4 s) e o `delay` do pensamento do início (1 s), em quadros de física.
const START_THOUGHT_PHYSICS_FRAMES: int = 120


func test_start_thought_appears_and_milestone_can_be_examined() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SEQUENCE_SCENE)
	var sequence: LevelSequence = runner.scene() as LevelSequence
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	var level: Level = sequence.current_level
	var start_thought: ThoughtTrigger = level.get_node("Thoughts/StartThought") as ThoughtTrigger
	for frame: int in START_THOUGHT_PHYSICS_FRAMES:
		if not sequence.thought_display.get_current_text().is_empty():
			break
		await get_tree().physics_frame
	assert_str(sequence.thought_display.get_current_text()).is_equal(start_thought.text)

	var milestone: Inspectable = level.get_node("Thoughts/Milestone") as Inspectable
	var milestone_thought: ThoughtTrigger = milestone.get_node("ThoughtTrigger") as ThoughtTrigger
	# Na estrada, logo ao sul do marco: dentro do alcance, fora da pedra.
	sequence.player.global_position = milestone.global_position + Vector3(0.0, 0.0, 1.2)
	await CombatTestArena.await_physics_frames(get_tree(), 4)
	assert_object(sequence.interaction_prompt.get_target()).is_same(
		milestone.get_node("Interactable")
	)
	runner.simulate_action_press("interact")
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	runner.simulate_action_release("interact")
	assert_str(sequence.thought_display.get_current_text()).is_equal(milestone_thought.text)

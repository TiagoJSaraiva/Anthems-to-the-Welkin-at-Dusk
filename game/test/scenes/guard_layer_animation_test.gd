extends GdUnitTestSuite
## Animação em camadas: o capanga na cautela anda com as pernas (locomoção na camada de baixo) e
## mantém a guarda no tronco (camada de cima), de frente mesmo correndo de lado.

const HENCHMAN_SCENE: String = "res://enemies/henchman/henchman.tscn"
## Dentro de X (6 m) e além de Y + tolerância (3,25 m): entra na cautela e avança.
const START_DISTANCE: float = 5.0
## 0,75 s: já na cautela e em movimento, antes de completar `time_to_lunge` perto do alvo.
const WAIT_PHYSICS_FRAMES: int = 45
## Entre Y (2,5 m) e Y + tolerância (3,25 m): a cautela já começa circulando.
const ORBIT_DISTANCE: float = 2.9
## 0,5 s: circulando há tempo de a guarda cobrir o tronco, antes de `time_to_lunge` (0,8 s).
const ORBIT_PHYSICS_FRAMES: int = 30
## A pose da guarda gira o tronco uns 15°; sem a compensação, correr de lado soma uns 60°.
const MAX_CHEST_YAW_DEGREES: float = 25.0
const STRAFE_CLIPS: Array[AnimationRules.Clip] = [
	AnimationRules.Clip.STRAFE_LEFT,
	AnimationRules.Clip.STRAFE_RIGHT,
]
const LOCOMOTION_CLIPS: Array[AnimationRules.Clip] = [
	AnimationRules.Clip.WALK,
	AnimationRules.Clip.WALK_BACKWARD,
	AnimationRules.Clip.RUN,
	AnimationRules.Clip.STRAFE_LEFT,
	AnimationRules.Clip.STRAFE_RIGHT,
]


func test_cautious_henchman_walks_with_guard_on_upper_body() -> void:
	var root: Node3D = auto_free(
		CombatTestArena.build(HENCHMAN_SCENE, Vector3(0.0, 0.0, -START_DISTANCE))
	)
	scene_runner(root)
	var player: Player = root.get_child(0) as Player
	var enemy: Enemy = root.get_child(1) as Enemy
	var animator: CharacterAnimator = enemy.get_node("Animator") as CharacterAnimator
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	enemy.aggro(player)
	await CombatTestArena.await_physics_frames(get_tree(), WAIT_PHYSICS_FRAMES)
	assert_str(str(enemy.brain.get_state_name())).is_equal("Caution")
	assert_float(CombatGeometry.flatten(enemy.velocity).length()).is_greater(0.5)
	assert_array(LOCOMOTION_CLIPS).contains([animator.get_base_clip()])
	assert_int(animator.get_overlay_clip()).is_equal(AnimationRules.Clip.GUARD)
	assert_float(animator.get_overlay_weight()).is_between(0.9, 1.0)


func test_strafing_henchman_keeps_chest_facing_forward() -> void:
	var root: Node3D = auto_free(
		CombatTestArena.build(HENCHMAN_SCENE, Vector3(0.0, 0.0, -ORBIT_DISTANCE))
	)
	scene_runner(root)
	var player: Player = root.get_child(0) as Player
	var enemy: Enemy = root.get_child(1) as Enemy
	var animator: CharacterAnimator = enemy.get_node("Animator") as CharacterAnimator
	var skeleton: Skeleton3D = enemy.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	await CombatTestArena.await_physics_frames(get_tree(), 2)
	enemy.aggro(player)
	await CombatTestArena.await_physics_frames(get_tree(), ORBIT_PHYSICS_FRAMES)
	# A pose com os modifiers aplicados só vale no `skeleton_updated`; depois o Skeleton3D a desfaz.
	await skeleton.skeleton_updated
	assert_str(str(enemy.brain.get_state_name())).is_equal("Caution")
	assert_array(STRAFE_CLIPS).contains([animator.get_base_clip()])
	var chest: int = skeleton.find_bone("chest")
	var rest: Basis = skeleton.get_bone_global_rest(chest).basis
	var pose: Basis = skeleton.get_bone_global_pose(chest).basis
	var yaw: float = absf(rad_to_deg(BodyTwistRules.yaw_offset(rest, pose)))
	assert_float(yaw).is_less_equal(MAX_CHEST_YAW_DEGREES)

class_name UpperBodyTwist
extends SkeletonModifier3D
## Depois da animação, gira o osso `bone_name` (o começo do tronco) ao contrário do giro vertical
## do osso pai (o quadril), para o tronco ficar de frente mesmo quando o clipe vira o quadril. A
## intensidade é a `influence` (0 a 1), que o Skeleton3D mistura sozinho.
## Os clipes de correr de lado do KayKit giram a raiz 60° para onde o personagem anda; com a guarda
## na parte de cima, sem esta compensação, o personagem todo parece olhar para o lado.

## Osso cujo giro é compensado; ele e os descendentes ficam de frente.
@export var bone_name: StringName = &"spine"


## Desfaz no osso `bone_name` o giro vertical que o pai dele tem em relação ao repouso.
func _process_modification_with_delta(_delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	if skeleton == null:
		return
	var bone: int = skeleton.find_bone(bone_name)
	if bone < 0:
		return
	var parent: int = skeleton.get_bone_parent(bone)
	if parent < 0:
		return
	var parent_pose: Basis = skeleton.get_bone_global_pose(parent).basis
	var parent_rest: Basis = skeleton.get_bone_global_rest(parent).basis
	var yaw: float = BodyTwistRules.yaw_offset(parent_rest, parent_pose)
	var twisted: Quaternion = BodyTwistRules.counter_rotation(
		parent_pose.get_rotation_quaternion(), skeleton.get_bone_pose_rotation(bone), yaw
	)
	skeleton.set_bone_pose_rotation(bone, twisted)

class_name BodyTwistRules
extends RefCounted
## Regras puras da torção do tronco: quanto um osso girou em torno do eixo vertical em relação ao
## repouso e a rotação local que desfaz esse giro num osso filho. Tudo no espaço do esqueleto
## (Y para cima).


## Devolve, em radianos, quanto `pose` girou em torno do eixo vertical em relação a `rest`
## (positivo no sentido anti-horário visto de cima). Inclinações para os lados e para a frente não
## contam.
static func yaw_offset(rest: Basis, pose: Basis) -> float:
	var delta: Basis = pose.orthonormalized() * rest.orthonormalized().inverse()
	var turned: Vector3 = delta * Vector3.BACK
	if Vector2(turned.x, turned.z).is_zero_approx():
		return 0.0
	return atan2(turned.x, turned.z)


## Devolve a rotação local de um osso cujo pai está em `parent_global` (espaço do esqueleto) e cuja
## rotação local é `local`, depois de girar o osso `-yaw` em torno do eixo vertical, sem mudar mais
## nada da pose.
static func counter_rotation(
	parent_global: Quaternion, local: Quaternion, yaw: float
) -> Quaternion:
	var turn: Quaternion = Quaternion(Vector3.UP, -yaw)
	return (parent_global.inverse() * turn * parent_global * local).normalized()

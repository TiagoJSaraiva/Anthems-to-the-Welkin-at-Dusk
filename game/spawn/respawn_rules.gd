class_name RespawnRules
extends RefCounted
## Regras do respawn do player, sem dependência da árvore de cena.


## Devolve os índices das posições de `positions` a até `radius` metros de `origin` no chão
## (ignora a altura), na ordem da lista. Raio negativo não pega nenhuma.
static func indices_within(origin: Vector3, positions: Array[Vector3], radius: float) -> Array[int]:
	var found: Array[int] = []
	if radius < 0.0:
		return found
	for index: int in positions.size():
		var offset: Vector3 = positions[index] - origin
		offset.y = 0.0
		if offset.length_squared() <= radius * radius:
			found.append(index)
	return found

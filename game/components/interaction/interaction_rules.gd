class_name InteractionRules
extends RefCounted
## Regras da interação com objetos, sem dependência da árvore de cena.


## Devolve o índice da posição em `positions` mais próxima de `origin` no chão (ignora a altura),
## ou -1 se a lista estiver vazia. Empate fica com a primeira.
static func nearest_index(origin: Vector3, positions: Array[Vector3]) -> int:
	var best_index: int = -1
	var best_distance: float = INF
	for index: int in positions.size():
		var offset: Vector3 = positions[index] - origin
		offset.y = 0.0
		var distance: float = offset.length_squared()
		if distance < best_distance:
			best_distance = distance
			best_index = index
	return best_index

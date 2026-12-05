class_name ItemPreviewRules
extends RefCounted
## Regras da prévia de item, sem dependência da árvore de cena: enquadrar modelos de tamanhos
## diferentes no mesmo espaço.


## Devolve a escala que faz o maior lado de `bounds` medir `target_size` metros (1 se `bounds`
## não tiver tamanho).
static func fit_scale(bounds: AABB, target_size: float) -> float:
	var longest: float = bounds.size[bounds.size.max_axis_index()]
	if longest <= 0.0:
		return 1.0
	return target_size / longest


## Devolve o deslocamento que põe o centro de `bounds`, já escalado por `scale`, na origem.
static func centering_offset(bounds: AABB, scale: float) -> Vector3:
	return -bounds.get_center() * scale

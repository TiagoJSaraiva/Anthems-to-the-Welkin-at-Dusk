class_name CharacterState
extends RefCounted
## Estado estável de um personagem (player ou inimigo) num save: onde está, para onde olha e os
## medidores. Não guarda o que acontece no meio de uma ação (golpe, investida, timers da IA).

## Valor de `guard_health` de quem não tem escudo.
const NO_GUARD: float = -1.0

var alive: bool = true
var position: Vector3 = Vector3.ZERO
## Rotação em torno do eixo vertical, em radianos.
var yaw: float = 0.0
var health: float = 0.0
var vulnerability_meter: float = 0.0
var guard_health: float = NO_GUARD
## Estava em combate (só inimigos).
var aggressive: bool = false


## Devolve o estado como dicionário de tipos do JSON (vetor vira lista de três números).
func to_dict() -> Dictionary:
	return {
		"alive": alive,
		"position": [position.x, position.y, position.z],
		"yaw": yaw,
		"health": health,
		"vulnerability_meter": vulnerability_meter,
		"guard_health": guard_health,
		"aggressive": aggressive,
	}


## Devolve o estado lido de `data` (o formato de `to_dict`), ou `null` se faltar campo ou algum
## tiver o tipo errado.
static func from_dict(data: Dictionary) -> CharacterState:
	var state: CharacterState = CharacterState.new()
	var position_value: Variant = data.get("position")
	if not position_value is Array or (position_value as Array).size() != 3:
		return null
	for key: String in ["yaw", "health", "vulnerability_meter", "guard_health"]:
		if not _is_number(data.get(key)):
			return null
	for key: String in ["alive", "aggressive"]:
		if not data.get(key) is bool:
			return null
	var coordinates: Array = position_value as Array
	for coordinate: Variant in coordinates:
		if not _is_number(coordinate):
			return null
	state.alive = data["alive"]
	state.position = Vector3(coordinates[0], coordinates[1], coordinates[2])
	state.yaw = data["yaw"]
	state.health = data["health"]
	state.vulnerability_meter = data["vulnerability_meter"]
	state.guard_health = data["guard_health"]
	state.aggressive = data["aggressive"]
	return state


## Devolve se `value` é um número (o JSON lê todo número como float).
static func _is_number(value: Variant) -> bool:
	return value is float or value is int

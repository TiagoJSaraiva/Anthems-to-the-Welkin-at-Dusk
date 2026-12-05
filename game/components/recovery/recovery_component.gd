class_name RecoveryComponent
extends Node
## Volta do chão depois de reviver: a entidade fica deitada até `stand_up()` e então levanta em
## `stand_up_time` segundos. Enquanto está no chão (`is_down`), quem a controla não a deixa agir.

## A entidade terminou de levantar.
signal stood_up

enum Phase { UP, LYING, STANDING_UP }

## Segundos para levantar do chão; o clipe de levantar é ajustado a eles.
@export var stand_up_time: float = 2.0

var _phase: Phase = Phase.UP
var _stand_up_left: float = 0.0


## Conta o tempo de levantar e emite `stood_up` quando ele acaba.
func _physics_process(delta: float) -> void:
	if _phase != Phase.STANDING_UP:
		return
	_stand_up_left = maxf(_stand_up_left - delta, 0.0)
	if _stand_up_left <= 0.0:
		_finish()


## Deita a entidade no chão, onde fica até `stand_up()`.
func lie_down() -> void:
	_phase = Phase.LYING
	_stand_up_left = 0.0


## Começa a levantar, se estiver deitada; ao fim de `stand_up_time` (na hora, se não for
## positivo), emite `stood_up`. Ignorado em pé ou já levantando.
func stand_up() -> void:
	if _phase != Phase.LYING:
		return
	_phase = Phase.STANDING_UP
	_stand_up_left = stand_up_time
	if _stand_up_left <= 0.0:
		_finish()


## Devolve se a entidade está no chão: deitada ou levantando.
func is_down() -> bool:
	return _phase != Phase.UP


## Devolve a fase atual (`Phase`).
func get_phase() -> Phase:
	return _phase


## Põe a entidade de pé e avisa com `stood_up`.
func _finish() -> void:
	_phase = Phase.UP
	stood_up.emit()

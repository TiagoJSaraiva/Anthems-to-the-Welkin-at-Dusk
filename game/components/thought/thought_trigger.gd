class_name ThoughtTrigger
extends Node
## Um pensamento do player e quando ele vale. `fire()` pede o texto com `thought_requested`,
## depois de `delay`, e por padrão só na primeira vez. Com `milestone` preenchido, a fase que o
## contém o dispara ao chegar ao marco de mesmo nome (ver `Level`); sem ele, quem dispara é o pai
## (zona, objeto). Fica no grupo `thought_triggers`, por onde a fase o encontra.

signal thought_requested(text: String)

const GROUP: StringName = &"thought_triggers"

## Texto que o player pensa.
@export_multiline var text: String = ""
## Marco da fase que dispara este pensamento (`level_started`, `encounter_cleared`); vazio quando
## quem dispara é o pai.
@export var milestone: StringName = &""
## Se ligado, só pensa na primeira vez; as chamadas seguintes de `fire()` são ignoradas.
@export var once: bool = true
## Segundos entre o disparo e o pensamento aparecer.
@export var delay: float = 0.0

var _fired: bool = false


## Entra no grupo antes do `_ready` da fase, para ela já o encontrar.
func _enter_tree() -> void:
	add_to_group(GROUP)


## Pede o pensamento com `thought_requested`, depois de `delay` (que não corre com o jogo
## pausado). Com `once`, só vale a primeira chamada.
func fire() -> void:
	if once and _fired:
		return
	_fired = true
	if delay > 0.0:
		# Ligado ao timer, e não com await: se a fase for trocada antes, a conexão some com o nó.
		# O timer respeita a pausa (process_always = false): pausado, o pensamento espera.
		get_tree().create_timer(delay, false).timeout.connect(_request_thought)
	else:
		_request_thought()


## Marca como já disparado, sem pedir o pensamento (ao carregar um save).
func mark_fired() -> void:
	_fired = true


## Devolve se já foi disparado alguma vez.
func has_fired() -> bool:
	return _fired


## Emite `thought_requested` com o texto.
func _request_thought() -> void:
	thought_requested.emit(text)

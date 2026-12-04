class_name InteractionPrompt
extends CanvasLayer
## Mostra a tecla de interação ("E") na tela, sobre o objeto em foco. É UI, acima do filtro de
## tela, mas acompanha o objeto: projeta o ponto dele pela câmera a cada quadro.

## Câmera que filma o objeto; atribuída por quem tem a cena.
var camera: Camera3D

var _target: Interactable

@onready var _badge: Control = $Badge


## Começa escondido.
func _ready() -> void:
	_badge.visible = false


## Põe o selo sobre o objeto em foco, centrado no ponto dele na tela; esconde sem objeto ou câmera.
func _process(_delta: float) -> void:
	if _target == null or not is_instance_valid(_target) or camera == null:
		_badge.visible = false
		return
	var world_position: Vector3 = _target.get_prompt_position()
	if camera.is_position_behind(world_position):
		_badge.visible = false
		return
	_badge.position = camera.unproject_position(world_position) - _badge.size * 0.5
	_badge.visible = true


## Passa a mostrar a tecla sobre `target` (`null` esconde).
func set_target(target: Interactable) -> void:
	_target = target


## Devolve o objeto sobre o qual a tecla aparece, ou `null`.
func get_target() -> Interactable:
	return _target

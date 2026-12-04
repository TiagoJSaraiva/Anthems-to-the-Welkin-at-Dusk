class_name Interactable
extends Area3D
## Objeto com que o player pode interagir: a área dele (camada `interactables`) é vista pelo
## `Interactor` do player. Quem usa o objeto ouve `interacted`. O formato é o `CollisionShape3D`
## filho e define o alcance.

signal interacted

## Altura, em metros acima da origem, onde a tecla de interação aparece na tela.
@export var prompt_height: float = 2.0


## Devolve o ponto do mundo sobre o qual a tecla de interação aparece.
func get_prompt_position() -> Vector3:
	return global_position + Vector3.UP * prompt_height


## Usa o objeto: emite `interacted`.
func interact() -> void:
	interacted.emit()

class_name Inspectable
extends Node3D
## Objeto que o player examina com a tecla de interação: ao examinar, pensa o texto do
## `ThoughtTrigger` filho (na fase, ligue "Editable Children" para trocar o texto).

@onready var _interactable: Interactable = $Interactable
@onready var _thought: ThoughtTrigger = $ThoughtTrigger


## Liga o exame ao pensamento.
func _ready() -> void:
	_interactable.interacted.connect(_on_interactable_interacted)


## O player examinou o objeto: pensa.
func _on_interactable_interacted() -> void:
	_thought.fire()

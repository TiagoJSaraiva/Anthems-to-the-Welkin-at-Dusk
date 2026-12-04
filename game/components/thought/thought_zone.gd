class_name ThoughtZone
extends Area3D
## Lugar da fase que faz o player pensar: quando o player entra na área, dispara o
## `ThoughtTrigger` filho (o texto e as opções ficam nele). O formato é o `CollisionShape3D` filho;
## a máscara vê só a camada `player`.

@onready var _trigger: ThoughtTrigger = $ThoughtTrigger


## Passa a ouvir quem entra na área.
func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Dispara o pensamento quando quem entrou é o player.
func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		_trigger.fire()

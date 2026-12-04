class_name Interactor
extends Area3D
## Alcance de interação de um personagem: acompanha os `Interactable` que estão dentro da área
## (máscara `interactables`) e dá foco ao mais próximo. Emite `focus_changed` quando o foco muda
## (com `null` quando não sobra nenhum). Quem lê o input chama `try_interact()`.

signal focus_changed(interactable: Interactable)

var _in_range: Array[Interactable] = []
var _focused: Interactable
var _active: bool = true


## Passa a ouvir os objetos que entram e saem do alcance.
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


## Recalcula o foco a cada quadro, porque o personagem anda entre objetos que seguem ao alcance.
func _physics_process(_delta: float) -> void:
	_refresh_focus()


## Interage com o objeto em foco. Devolve se havia um.
func try_interact() -> bool:
	if not _active or _focused == null:
		return false
	_focused.interact()
	return true


## Devolve o objeto em foco, ou `null`.
func get_focused() -> Interactable:
	return _focused


## Liga ou desliga a interação (por exemplo, na morte). Desligada, tira o foco e não pega outro.
func set_active(active: bool) -> void:
	_active = active
	_refresh_focus()


## Põe o foco no objeto ao alcance mais próximo (nenhum, se desligado) e avisa se mudou.
func _refresh_focus() -> void:
	var nearest: Interactable = null
	if _active:
		var positions: Array[Vector3] = []
		for interactable: Interactable in _in_range:
			positions.append(interactable.global_position)
		var index: int = InteractionRules.nearest_index(global_position, positions)
		if index >= 0:
			nearest = _in_range[index]
	if nearest != _focused:
		_focused = nearest
		focus_changed.emit(_focused)


## Um objeto entrou no alcance.
func _on_area_entered(area: Area3D) -> void:
	var interactable: Interactable = area as Interactable
	if interactable != null and not _in_range.has(interactable):
		_in_range.append(interactable)


## Um objeto saiu do alcance (ou foi removido da fase).
func _on_area_exited(area: Area3D) -> void:
	var interactable: Interactable = area as Interactable
	if interactable != null:
		_in_range.erase(interactable)

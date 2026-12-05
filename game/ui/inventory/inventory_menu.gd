class_name InventoryMenu
extends CanvasLayer
## Inventário protótipo, no estilo de lista com prévia: os itens numa lista vertical à esquerda e,
## à direita, o modelo do item selecionado girando, com o nome e a descrição. Aberto, pausa a
## árvore (ele mesmo segue rodando). I (`inventory`) ou Esc (`pause`) fecham. Os itens são só de
## ver: não têm uso.

## Itens mostrados, na ordem da lista.
@export var items: Array[ItemData] = []
## Velocidade de giro do modelo na prévia, em radianos por segundo.
@export var spin_speed: float = 0.8
## Tamanho, em metros, do maior lado do modelo na prévia (a câmera enquadra esse espaço).
@export var preview_size: float = 1.6

var _selected: int = -1

@onready var item_list: ItemList = %ItemList
@onready var item_name: Label = %ItemName
@onready var item_description: Label = %ItemDescription
@onready var _root: Control = %Root
@onready var _pivot: Node3D = %Pivot


## Enche a lista com os itens, escuta a seleção e começa fechado.
func _ready() -> void:
	for item: ItemData in items:
		item_list.add_item(item.display_name)
	item_list.item_selected.connect(_on_item_list_item_selected)
	_root.hide()


## Aberto, gira o modelo da prévia.
func _process(delta: float) -> void:
	if is_open():
		_pivot.rotate_y(spin_speed * delta)


## Aberto, I (`inventory`) ou Esc (`pause`) fecham e retomam o jogo.
func _unhandled_input(event: InputEvent) -> void:
	if not is_open():
		return
	if event.is_action_pressed("inventory") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


## Pausa o jogo e mostra o inventário, com o primeiro item selecionado e o foco na lista.
func open() -> void:
	get_tree().paused = true
	_root.show()
	if not items.is_empty():
		item_list.select(0)
		select_item(0)
	item_list.grab_focus()


## Esconde o inventário e retoma o jogo.
func close() -> void:
	_root.hide()
	get_tree().paused = false


## Devolve se o inventário está aberto.
func is_open() -> bool:
	return _root.visible


## Mostra o item de índice `index`: nome, descrição e o modelo enquadrado na prévia. Índice fora
## da lista é ignorado.
func select_item(index: int) -> void:
	if index < 0 or index >= items.size():
		return
	_selected = index
	var item: ItemData = items[index]
	item_name.text = item.display_name
	item_description.text = item.description
	_show_model(item.preview_scene)


## Devolve o índice do item mostrado, ou -1 antes do primeiro.
func get_selected() -> int:
	return _selected


## Devolve o modelo na prévia, ou `null` sem nenhum.
func get_preview_model() -> Node3D:
	for child: Node in _pivot.get_children():
		if not child.is_queued_for_deletion():
			return child as Node3D
	return null


## Troca o modelo da prévia por uma instância de `scene`, escalada para o maior lado medir
## `preview_size` e centrada no pivô, que recomeça o giro.
func _show_model(scene: PackedScene) -> void:
	for child: Node in _pivot.get_children():
		child.queue_free()
	_pivot.rotation = Vector3.ZERO
	if scene == null:
		return
	var model: Node3D = scene.instantiate() as Node3D
	if model == null:
		push_warning("%s: a prévia do item não tem Node3D na raiz." % get_path())
		return
	_pivot.add_child(model)
	var bounds: AABB = _model_bounds(model)
	var model_scale: float = ItemPreviewRules.fit_scale(bounds, preview_size)
	model.scale = Vector3.ONE * model_scale
	model.position = ItemPreviewRules.centering_offset(bounds, model_scale)


## Devolve a caixa que contém todas as malhas de `model`, no espaço dele.
func _model_bounds(model: Node3D) -> AABB:
	var bounds: AABB = AABB()
	var first: bool = true
	var to_model: Transform3D = model.global_transform.affine_inverse()
	for found: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = found as MeshInstance3D
		var mesh_bounds: AABB = (to_model * mesh.global_transform) * mesh.get_aabb()
		bounds = mesh_bounds if first else bounds.merge(mesh_bounds)
		first = false
	return bounds


## A seleção da lista mudou (mouse ou setas): mostra o item.
func _on_item_list_item_selected(index: int) -> void:
	select_item(index)

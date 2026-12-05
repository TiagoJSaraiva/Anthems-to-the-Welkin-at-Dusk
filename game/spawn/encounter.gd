class_name Encounter
extends Node3D
## Encontro de inimigos: spawna um inimigo em cada `SpawnPoint` filho, deixa-o agressivo contra o
## alvo (ao aparecer, por proximidade ou ao ser atingido) e conta os vivos. Os inimigos e os
## projéteis deles ficam como filhos deste nó.

signal enemy_spawned(enemy: Enemy)
signal all_enemies_died

## Alvo dos inimigos (o player); atribuído pela cena que usa o encontro. Nulo desliga a agressão
## por proximidade.
@export var target: Node3D

var _alive: Array[Enemy] = []
var _aggro_radius: Dictionary[Enemy, float] = {}
# Nome do `SpawnPoint` de onde cada inimigo vivo saiu; identifica o inimigo no save.
var _point_names: Dictionary[Enemy, String] = {}
# Inimigos que estavam em combate no último `calm_all`, para `resume` devolver o alvo a eles.
var _calmed: Array[Enemy] = []


## Deixa agressivo o inimigo parado cujo alvo entrou no raio de agressão do ponto dele.
func _physics_process(_delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	for enemy: Enemy in _alive:
		var radius: float = _aggro_radius.get(enemy, 0.0)
		if enemy.is_aggressive() or radius <= 0.0:
			continue
		var distance: float = (
			CombatGeometry.flatten(target.global_position - enemy.global_position).length()
		)
		if distance <= radius:
			enemy.aggro(target)


## Spawna um inimigo em cada `SpawnPoint` filho que tenha cena.
func spawn_all() -> void:
	for point: SpawnPoint in _spawn_points():
		_spawn(point, true)


## Devolve o estado de cada `SpawnPoint` com cena, pelo nome do ponto: o do inimigo vivo que saiu
## dele ou, se ele morreu, um estado com `alive` desligado.
func capture_states() -> Dictionary[String, CharacterState]:
	var states: Dictionary[String, CharacterState] = {}
	for point: SpawnPoint in _spawn_points():
		var dead: CharacterState = CharacterState.new()
		dead.alive = false
		states[String(point.name)] = dead
	for enemy: Enemy in _alive:
		states[_point_names[enemy]] = enemy.capture_state()
	return states


## Troca os inimigos pelos de `states` (o formato de `capture_states`): remove tudo e spawna só os
## pontos cujo inimigo estava vivo, com o estado salvo; os que estavam em combate voltam a lutar
## contra `target`. Ponto ausente de `states` (novo na fase) spawna como em `spawn_all`.
func restore(states: Dictionary[String, CharacterState]) -> void:
	clear()
	for point: SpawnPoint in _spawn_points():
		var state: CharacterState = states.get(String(point.name))
		if state == null:
			_spawn(point, true)
			continue
		if not state.alive:
			continue
		var enemy: Enemy = _spawn(point, false)
		if enemy == null:
			continue
		enemy.apply_state(state)
		if state.aggressive and target != null:
			enemy.aggro(target)


## Remove todos os inimigos e projéteis do encontro (sem emitir `all_enemies_died`).
func clear() -> void:
	for child: Node in get_children():
		if not child is SpawnPoint:
			child.queue_free()
	_alive.clear()
	_aggro_radius.clear()
	_point_names.clear()
	_calmed.clear()


## Remove tudo e spawna de novo (o reinício do encontro para testes de balanceamento).
func respawn_all() -> void:
	clear()
	spawn_all()


## Faz todos os inimigos largarem o alvo e desliga a agressão por proximidade. Lembra quem estava
## em combate, para `resume`.
func calm_all() -> void:
	target = null
	_calmed.clear()
	for enemy: Enemy in _alive:
		if enemy.is_aggressive():
			_calmed.append(enemy)
		enemy.calm()


## Volta a lutar contra `new_target` depois de `calm_all`: religa a agressão por proximidade e
## devolve o alvo aos inimigos vivos que estavam em combate. Um inimigo atordoado só começa a lutar
## quando o atordoamento acaba.
func resume(new_target: Node3D) -> void:
	target = new_target
	for enemy: Enemy in _calmed:
		if _alive.has(enemy):
			enemy.aggro(target)
	_calmed.clear()


## Atordoa por `seconds` os inimigos vivos a até `radius` metros de `center`, no chão.
func stun_within(center: Vector3, radius: float, seconds: float) -> void:
	var positions: Array[Vector3] = []
	for enemy: Enemy in _alive:
		positions.append(enemy.global_position)
	for index: int in RespawnRules.indices_within(center, positions, radius):
		_alive[index].stun(seconds)


## Devolve quantos inimigos do encontro estão vivos.
func get_alive_count() -> int:
	return _alive.size()


## Devolve os `SpawnPoint` filhos que têm cena de inimigo, na ordem da árvore.
func _spawn_points() -> Array[SpawnPoint]:
	var points: Array[SpawnPoint] = []
	for child: Node in get_children():
		var point: SpawnPoint = child as SpawnPoint
		if point != null and point.enemy_scene != null:
			points.append(point)
	return points


## Instancia o inimigo de `point` (nomeado `<ponto>Enemy`), coloca-o parado no lugar e na
## direção do ponto e registra o raio de agressão e o ponto de origem. Com `allow_spawn_aggro`,
## fica agressivo na hora se o ponto pedir. Devolve o inimigo, ou `null` se a cena não tiver um.
func _spawn(point: SpawnPoint, allow_spawn_aggro: bool) -> Enemy:
	var enemy: Enemy = point.enemy_scene.instantiate() as Enemy
	if enemy == null:
		push_warning("%s: a cena do SpawnPoint não tem Enemy na raiz." % point.get_path())
		return null
	# O nome do ponto identifica o inimigo no painel de debug e na árvore remota.
	enemy.name = "%sEnemy" % point.name
	add_child(enemy, true)
	var facing: Basis = Basis(Vector3.UP, point.global_rotation.y)
	enemy.spawn(Transform3D(facing, point.global_position))
	enemy.set_projectile_parent(self)
	enemy.died.connect(_on_enemy_died)
	_alive.append(enemy)
	_aggro_radius[enemy] = point.aggro_radius
	_point_names[enemy] = String(point.name)
	enemy_spawned.emit(enemy)
	if allow_spawn_aggro and point.aggro_on_spawn and target != null:
		enemy.aggro(target)
	return enemy


## Tira o inimigo morto da contagem e avisa quando não sobra nenhum.
func _on_enemy_died(enemy: Enemy) -> void:
	_alive.erase(enemy)
	_aggro_radius.erase(enemy)
	_point_names.erase(enemy)
	_calmed.erase(enemy)
	if _alive.is_empty():
		all_enemies_died.emit()

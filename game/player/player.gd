class_name Player
extends CharacterBody3D
## Player controlado pelo teclado: WASD (movimento), J (ataque), K (escudo) e E (interagir).
## Olha para onde anda; golpe e escudo valem na direção em que está virado. Lê o input e orquestra
## os componentes; as regras ficam neles e em `MovementRules`.

signal died
## Terminou de levantar do chão depois de `revive` e `stand_up`.
signal stood_up
## O objeto em foco para interação mudou (`null`: nenhum ao alcance).
signal interaction_focus_changed(interactable: Interactable)

@export var config: PlayerConfig

## Câmera usada no movimento relativo à tela; atribuída pela cena que tem o player. Sem câmera,
## "para frente" é -Z.
var camera: FixedCamera

# Depois de o escudo quebrar ou ser interrompido, só ergue de novo apertando o botão outra vez:
# segurar não reergue sozinho quando a espera acaba (evita um parry perfeito sem intenção).
var _needs_block_repress: bool = false

@onready var locomotion: LocomotionComponent = $Locomotion
@onready var health: HealthComponent = $Health
@onready var vulnerability: VulnerabilityComponent = $Vulnerability
@onready var guard: GuardComponent = $Guard
@onready var sword: MeleeAttackComponent = $Sword
@onready var hurt_box: HurtBox = $HurtBox
@onready var interactor: Interactor = $Interactor
@onready var recovery: RecoveryComponent = $Recovery


## Liga as reações aos componentes e repassa o foco da interação. Sem `config` atribuído, avisa e
## usa os valores padrão.
func _ready() -> void:
	if config == null:
		push_warning("%s: Player sem config; usando valores padrão." % get_path())
		config = PlayerConfig.new()
	vulnerability.vulnerable_started.connect(_on_vulnerability_vulnerable_started)
	guard.lowered.connect(_on_guard_lowered)
	health.died.connect(_on_health_died)
	recovery.stood_up.connect(_on_recovery_stood_up)
	interactor.focus_changed.connect(interaction_focus_changed.emit)


## Vulnerável, morto ou no chão, só freia. Senão, atualiza interação, escudo, ataque, olhar e
## movimento, nessa ordem.
func _physics_process(delta: float) -> void:
	if not can_act():
		locomotion.move(Vector3.ZERO, delta)
		return
	_update_interaction()
	_update_guard()
	_update_attack()
	var direction: Vector3 = _input_direction()
	_update_facing(direction, delta)
	_update_movement(direction, delta)


## Devolve se o player pode agir: vivo, de pé e fora da vulnerabilidade.
func can_act() -> bool:
	return not health.is_dead() and not vulnerability.is_vulnerable() and not recovery.is_down()


## Devolve o estado estável do player para o save: posição, rotação, vida e medidores.
func capture_state() -> CharacterState:
	var state: CharacterState = CharacterState.new()
	state.position = global_position
	state.yaw = global_rotation.y
	state.health = health.current_health
	state.vulnerability_meter = vulnerability.get_meter()
	state.guard_health = guard.get_health()
	return state


## Põe o player no lugar, na direção e com a vida e os medidores de `state` (ao carregar um save),
## parado.
func apply_state(state: CharacterState) -> void:
	global_position = state.position
	global_rotation = Vector3(0.0, state.yaw, 0.0)
	velocity = Vector3.ZERO
	health.set_current(state.health)
	vulnerability.set_meter(state.vulnerability_meter)
	guard.set_health(state.guard_health)


## Volta à vida deitado no chão, onde está: vida cheia e medidor de vulnerabilidade zerado. Fica
## sem agir, sem receber golpes e sem interagir até `stand_up` terminar.
func revive() -> void:
	health.reset()
	vulnerability.reset()
	velocity = Vector3.ZERO
	recovery.lie_down()


## Levanta do chão depois de `revive`; emite `stood_up` ao terminar.
func stand_up() -> void:
	recovery.stand_up()


## Interage com o objeto em foco ao apertar o botão.
func _update_interaction() -> void:
	if Input.is_action_just_pressed("interact"):
		interactor.try_interact()


## Ergue o escudo com o botão segurado, fora de um ataque; abaixa ao soltar.
func _update_guard() -> void:
	var wants_block: bool = Input.is_action_pressed("block")
	if not wants_block:
		_needs_block_repress = false
		if guard.is_raised():
			guard.lower(GuardModel.LowerReason.RELEASED)
		return
	if not guard.is_raised() and not sword.is_attacking() and not _needs_block_repress:
		guard.raise()


## Ataca ao apertar o botão, se o escudo não estiver erguido e o intervalo já tiver passado.
func _update_attack() -> void:
	if Input.is_action_just_pressed("attack") and not guard.is_raised():
		sword.try_attack()


## Devolve a direção do input de movimento no chão, relativa à câmera, com comprimento até 1.
func _input_direction() -> Vector3:
	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var camera_yaw: float = camera.get_yaw() if camera != null else 0.0
	return MovementRules.camera_relative_direction(input, camera_yaw)


## Gira o player para `direction` (para onde anda). Não gira parado, nem com o olhar travado
## durante um ataque ou com o escudo erguido (ver `PlayerConfig`).
func _update_facing(direction: Vector3, delta: float) -> void:
	if sword.is_attacking() and config.lock_facing_while_attacking:
		return
	if guard.is_raised() and config.lock_facing_while_blocking:
		return
	locomotion.face_direction(direction, delta)


## Move em `direction` a `move_speed`, reduzida com o escudo erguido e durante um ataque.
func _update_movement(direction: Vector3, delta: float) -> void:
	var multiplier: float = 1.0
	if guard.is_raised():
		multiplier *= config.blocking_multiplier
	if sword.is_attacking():
		multiplier *= config.attacking_multiplier
	locomotion.move(direction * config.move_speed * multiplier, delta)


## Ao ficar vulnerável, interrompe o ataque e abaixa o escudo.
func _on_vulnerability_vulnerable_started() -> void:
	sword.cancel()
	guard.lower(GuardModel.LowerReason.INTERRUPTED)


## Ao abaixar o escudo, por qualquer motivo, recomeça o intervalo do ataque, multiplicado por
## `guard_lowered_cooldown_scale` (ou por `perfect_parry_cooldown_scale` se houve parry perfeito).
## Quebra e interrupção exigem apertar o botão de novo para erguer outra vez.
func _on_guard_lowered(reason: int, after_perfect_parry: bool) -> void:
	var cooldown_scale: float = (
		config.perfect_parry_cooldown_scale
		if after_perfect_parry
		else config.guard_lowered_cooldown_scale
	)
	sword.restart_cooldown(cooldown_scale)
	if reason != GuardModel.LowerReason.RELEASED:
		_needs_block_repress = true


## Ao morrer, para de lutar e de interagir, deixa de receber golpes e emite `died`.
func _on_health_died() -> void:
	sword.cancel()
	guard.lower(GuardModel.LowerReason.INTERRUPTED)
	hurt_box.set_deferred("monitorable", false)
	interactor.set_active(false)
	died.emit()


## De pé de novo: volta a receber golpes e a interagir e avisa com `stood_up`.
func _on_recovery_stood_up() -> void:
	hurt_box.set_deferred("monitorable", true)
	interactor.set_active(true)
	stood_up.emit()

class_name MainMenu
extends Control
## Menu inicial: título, "Continue" (só com um save válido: carrega o jogo salvo), "New Game"
## (começa do zero, sem apagar o save), "Config" (configurações) e "Quit" (fecha). É uma cena à
## parte, sem o filtro de tela do jogo. Ao abrir, aplica as configurações gravadas.

## Cena do jogo (`LevelSequence`), carregada por "Continue" e "New Game".
@export var game_scene: PackedScene

## De onde "Continue" lê o save (outro caminho nos testes); atribua antes de a cena entrar na
## árvore.
var save_path: String = SaveStore.PATH

var _save: SaveData

@onready var continue_button: Button = %ContinueButton
@onready var new_game_button: Button = %NewGameButton
@onready var config_button: Button = %ConfigButton
@onready var quit_button: Button = %QuitButton
@onready var settings_menu: SettingsMenu = %SettingsMenu
@onready var _items: Control = %Items


## Aplica as configurações gravadas, lê o save (sem ele, ou inválido, esconde "Continue"), liga
## os botões e põe o foco no primeiro deles, para jogar também pelo teclado.
func _ready() -> void:
	GameSettings.load_from().apply()
	_save = SaveStore.read(save_path)
	continue_button.visible = _save != null
	continue_button.pressed.connect(_on_continue_button_pressed)
	new_game_button.pressed.connect(_on_new_game_button_pressed)
	config_button.pressed.connect(_on_config_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	settings_menu.closed.connect(_on_settings_menu_closed)
	_first_button().grab_focus()


## Devolve o primeiro botão do menu: "Continue" se houver save, senão "New Game".
func _first_button() -> Button:
	return continue_button if continue_button.visible else new_game_button


## Troca o menu pela cena do jogo, entregando o save a ela antes de ela entrar na árvore.
func _on_continue_button_pressed() -> void:
	var game: LevelSequence = game_scene.instantiate() as LevelSequence
	game.pending_save = _save
	get_tree().change_scene_to_node(game)


## Troca o menu pela cena do jogo, do zero; o save continua gravado até o próximo "Save".
func _on_new_game_button_pressed() -> void:
	get_tree().change_scene_to_packed(game_scene)


## Abre as configurações por cima do menu, escondendo os botões (o foco não escapa para eles).
func _on_config_button_pressed() -> void:
	_items.hide()
	settings_menu.open()


## As configurações fecharam: os botões voltam, com o foco em "Config".
func _on_settings_menu_closed() -> void:
	_items.show()
	config_button.grab_focus()


## Fecha o jogo.
func _on_quit_button_pressed() -> void:
	get_tree().quit()

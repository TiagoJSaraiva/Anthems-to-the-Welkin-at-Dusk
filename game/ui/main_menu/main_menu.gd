class_name MainMenu
extends Control
## Menu inicial: título, "Play" (começa o jogo), "Config" (configurações) e "Quit" (fecha). É uma
## cena à parte, sem o filtro de tela do jogo. Ao abrir, aplica as configurações gravadas.

## Cena carregada ao apertar "Play".
@export var game_scene: PackedScene

@onready var play_button: Button = %PlayButton
@onready var config_button: Button = %ConfigButton
@onready var quit_button: Button = %QuitButton
@onready var settings_menu: SettingsMenu = %SettingsMenu
@onready var _items: Control = %Items


## Aplica as configurações gravadas, liga os botões e põe o foco em "Play", para jogar também
## pelo teclado.
func _ready() -> void:
	GameSettings.load_from().apply()
	play_button.pressed.connect(_on_play_button_pressed)
	config_button.pressed.connect(_on_config_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	settings_menu.closed.connect(_on_settings_menu_closed)
	play_button.grab_focus()


## Troca o menu pela cena do jogo (`game_scene`).
func _on_play_button_pressed() -> void:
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

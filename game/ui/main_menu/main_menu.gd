class_name MainMenu
extends Control
## Menu inicial: título, "Play" (começa o jogo) e "Quit" (fecha). É uma cena à parte, sem o
## filtro de tela do jogo.

## Cena carregada ao apertar "Play".
@export var game_scene: PackedScene

@onready var play_button: Button = %PlayButton
@onready var quit_button: Button = %QuitButton


## Liga os botões e põe o foco em "Play", para jogar também pelo teclado.
func _ready() -> void:
	play_button.pressed.connect(_on_play_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	play_button.grab_focus()


## Troca o menu pela cena do jogo (`game_scene`).
func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_packed(game_scene)


## Fecha o jogo.
func _on_quit_button_pressed() -> void:
	get_tree().quit()

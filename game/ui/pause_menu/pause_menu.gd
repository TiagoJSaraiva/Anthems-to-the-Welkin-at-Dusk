class_name PauseMenu
extends CanvasLayer
## Pausa do jogo: "Resume", "Config", "Save" e "Quit". Aberta, pausa a árvore (ela mesma segue
## rodando). Quem a usa abre com `open()`, salva em `save_requested` (e responde com
## `show_save_result`) e sai em `quit_requested`. Sair sem ter salvado desde que a pausa abriu
## pergunta antes: salvar e sair, sair sem salvar ou cancelar. Esc fecha o que estiver por cima
## (configurações, pergunta) ou, sem nada, retoma o jogo.

## O jogador pediu para salvar; responda com `show_save_result`.
signal save_requested
## O jogador confirmou que quer sair do jogo.
signal quit_requested

const SAVED_TEXT: String = "Saved."
const SAVE_FAILED_TEXT: String = "Could not save."

var _saved_since_open: bool = false

@onready var resume_button: Button = %ResumeButton
@onready var config_button: Button = %ConfigButton
@onready var save_button: Button = %SaveButton
@onready var quit_button: Button = %QuitButton
@onready var save_and_quit_button: Button = %SaveAndQuitButton
@onready var quit_without_saving_button: Button = %QuitWithoutSavingButton
@onready var cancel_quit_button: Button = %CancelQuitButton
@onready var settings_menu: SettingsMenu = %SettingsMenu
@onready var save_status: Label = %SaveStatus
@onready var _root: Control = %Root
@onready var _main_items: Control = %MainItems
@onready var _confirm_quit: Control = %ConfirmQuit


## Liga os botões e começa fechada.
func _ready() -> void:
	resume_button.pressed.connect(close)
	config_button.pressed.connect(_on_config_button_pressed)
	save_button.pressed.connect(_on_save_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	save_and_quit_button.pressed.connect(_on_save_and_quit_button_pressed)
	quit_without_saving_button.pressed.connect(quit_requested.emit)
	cancel_quit_button.pressed.connect(_show_main_items)
	settings_menu.closed.connect(_on_settings_menu_closed)
	_root.hide()


## Aberta, Esc (`pause`) fecha a pergunta de saída ou retoma o jogo. As configurações tratam o
## próprio Esc antes.
func _unhandled_input(event: InputEvent) -> void:
	if not is_open() or not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if _confirm_quit.visible:
		_show_main_items()
	else:
		close()


## Pausa o jogo e mostra os botões, com o foco em "Resume".
func open() -> void:
	_saved_since_open = false
	save_status.text = ""
	get_tree().paused = true
	_root.show()
	_show_main_items()


## Fecha tudo e retoma o jogo.
func close() -> void:
	settings_menu.hide()
	_root.hide()
	get_tree().paused = false


## Devolve se a pausa está aberta.
func is_open() -> bool:
	return _root.visible


## Mostra o resultado de salvar (`ok`: gravou) e lembra que salvou, para sair sem perguntar.
func show_save_result(ok: bool) -> void:
	_saved_since_open = _saved_since_open or ok
	save_status.text = SAVED_TEXT if ok else SAVE_FAILED_TEXT


## Devolve se a pergunta "salvar antes de sair?" está na tela.
func is_confirming_quit() -> bool:
	return _confirm_quit.visible


## Mostra os botões principais, com o foco em "Resume", e esconde a pergunta de saída.
func _show_main_items() -> void:
	_confirm_quit.hide()
	_main_items.show()
	resume_button.grab_focus()


## Abre as configurações no lugar dos botões.
func _on_config_button_pressed() -> void:
	_main_items.hide()
	settings_menu.open()


## As configurações fecharam: os botões voltam, com o foco em "Config".
func _on_settings_menu_closed() -> void:
	_main_items.show()
	config_button.grab_focus()


## Pede para salvar; o resultado chega por `show_save_result`.
func _on_save_button_pressed() -> void:
	save_requested.emit()
	save_button.grab_focus()


## Sai direto se já salvou nesta pausa; senão, pergunta antes.
func _on_quit_button_pressed() -> void:
	if _saved_since_open:
		quit_requested.emit()
		return
	_main_items.hide()
	_confirm_quit.show()
	save_and_quit_button.grab_focus()


## Salva e, se gravou, sai; se falhou, volta aos botões com o aviso.
func _on_save_and_quit_button_pressed() -> void:
	save_requested.emit()
	if _saved_since_open:
		quit_requested.emit()
	else:
		_show_main_items()

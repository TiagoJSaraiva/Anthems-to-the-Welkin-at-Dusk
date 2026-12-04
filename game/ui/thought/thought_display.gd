class_name ThoughtDisplay
extends CanvasLayer
## Mostra os pensamentos do player: texto centralizado, um pouco abaixo do meio da tela, que
## surge, fica o tempo de leitura (`ThoughtTiming`) e some. Um pensamento novo substitui o atual
## na hora. Fica acima do filtro de tela e não pausa o jogo.

## Segundos para o texto surgir.
@export var fade_in_time: float = 0.3
## Segundos para o texto sumir.
@export var fade_out_time: float = 0.5
## Segundos de leitura de um texto vazio, antes de somar o tempo por caractere.
@export var base_hold_time: float = 1.5
## Segundos de leitura acrescentados por caractere.
@export var hold_time_per_character: float = 0.05
## Menor tempo de leitura, em segundos.
@export var min_hold_time: float = 2.0
## Maior tempo de leitura, em segundos.
@export var max_hold_time: float = 7.0

var _tween: Tween

@onready var _text: Label = $Text


## Começa sem pensamento na tela.
func _ready() -> void:
	clear()


## Mostra `text` no lugar do pensamento atual: surge, fica o tempo de leitura e some.
func show_thought(text: String) -> void:
	_kill_tween()
	_text.text = text
	_text.modulate.a = 0.0
	var hold: float = ThoughtTiming.hold_time(
		text, base_hold_time, hold_time_per_character, min_hold_time, max_hold_time
	)
	_tween = create_tween()
	_tween.tween_property(_text, "modulate:a", 1.0, fade_in_time)
	_tween.tween_interval(hold)
	_tween.tween_property(_text, "modulate:a", 0.0, fade_out_time)
	_tween.tween_callback(_on_thought_faded_out)


## Tira o pensamento da tela na hora (por exemplo, na troca de fase).
func clear() -> void:
	_kill_tween()
	_on_thought_faded_out()


## Devolve o texto do pensamento na tela, ou "" sem nenhum.
func get_current_text() -> String:
	return _text.text


## Interrompe o surgir/sumir em curso, se houver.
func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


## Esvazia o texto depois que ele sumiu.
func _on_thought_faded_out() -> void:
	_text.text = ""
	_text.modulate.a = 0.0

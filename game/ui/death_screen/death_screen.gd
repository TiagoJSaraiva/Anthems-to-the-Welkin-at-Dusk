class_name DeathScreen
extends CanvasLayer
## Tela de morte: o preto cobre o jogo, a frase da morte surge, fica um tempo e some, e a tela
## continua preta até `lift()`. Quem a usa revive o player por baixo do preto, entre `play` e
## `lift`. As duas chamadas podem ser aguardadas.

## Frases por número da morte.
@export var texts: DeathTexts
## Segundos para o preto cobrir o jogo.
@export var cover_fade_in_time: float = 1.0
## Segundos para a frase surgir.
@export var text_fade_in_time: float = 0.8
## Segundos com a frase na tela.
@export var text_hold_time: float = 3.0
## Segundos para a frase sumir.
@export var text_fade_out_time: float = 0.8
## Segundos para o preto sair de cima do jogo.
@export var cover_fade_out_time: float = 1.0

@onready var _cover: ColorRect = $Cover
@onready var _text: Label = $Text


## Começa invisível.
func _ready() -> void:
	_cover.modulate.a = 0.0
	_text.modulate.a = 0.0
	_text.text = ""


## Cobre o jogo de preto e mostra a frase da morte de número `death_number` (a primeira é 1);
## termina com a frase já sumida e a tela ainda preta.
func play(death_number: int) -> void:
	_text.text = texts.text_for(death_number) if texts != null else ""
	await _tween_alpha(_cover, 1.0, cover_fade_in_time)
	await _tween_alpha(_text, 1.0, text_fade_in_time)
	await get_tree().create_timer(text_hold_time, false).timeout
	await _tween_alpha(_text, 0.0, text_fade_out_time)


## Tira o preto de cima do jogo; termina quando o jogo aparece inteiro.
func lift() -> void:
	await _tween_alpha(_cover, 0.0, cover_fade_out_time)


## Devolve a frase mostrada na última `play`.
func get_text() -> String:
	return _text.text


## Devolve se o preto cobre o jogo, mesmo em parte.
func is_covering() -> bool:
	return _cover.modulate.a > 0.0


## Leva a opacidade de `item` até `alpha` em `duration` segundos.
func _tween_alpha(item: CanvasItem, alpha: float, duration: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(item, "modulate:a", alpha, maxf(duration, 0.001))
	await tween.finished

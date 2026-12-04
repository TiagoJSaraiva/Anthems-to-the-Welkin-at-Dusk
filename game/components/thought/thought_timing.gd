class_name ThoughtTiming
extends RefCounted
## Regra de quanto tempo um pensamento fica na tela: cresce com o tamanho do texto, entre um
## mínimo e um máximo, para dar tempo de ler sem prender um texto longo para sempre.


## Devolve os segundos em que `text` fica inteiro na tela, sem contar os fades: `base` mais
## `per_character` por caractere, limitado a [`min_time`, `max_time`].
static func hold_time(
	text: String, base: float, per_character: float, min_time: float, max_time: float
) -> float:
	return clampf(base + per_character * text.length(), min_time, max_time)

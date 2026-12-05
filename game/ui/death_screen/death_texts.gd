class_name DeathTexts
extends Resource
## Frases da tela de morte, uma por morte: a primeira morte mostra a primeira frase, a segunda, a
## segunda, e assim por diante; passada a última, ela se repete.

## Frases em ordem de morte.
@export var texts: Array[String] = []


## Devolve a frase da morte de número `death_number` (a primeira é 1). Número menor que 1 conta
## como a primeira; maior que a lista, fica com a última. Lista vazia devolve "".
func text_for(death_number: int) -> String:
	if texts.is_empty():
		return ""
	return texts[clampi(death_number - 1, 0, texts.size() - 1)]

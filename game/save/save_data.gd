class_name SaveData
extends RefCounted
## Tudo o que um save guarda: a fase, a contagem de mortes, o player, cada inimigo da fase (pelo
## nome do `SpawnPoint`) e os pensamentos já disparados (caminho relativo à fase). A IA não é
## guardada: ao carregar, cada inimigo recomeça do estado base.

## Versão do formato. Mudou um campo: suba o número; saves de outra versão são ignorados.
const VERSION: int = 1

var level_index: int = 0
var death_count: int = 0
var player: CharacterState = CharacterState.new()
## Estado de cada inimigo da fase, pelo nome do `SpawnPoint` de onde ele saiu.
var enemies: Dictionary[String, CharacterState] = {}
## Caminhos, relativos à fase, dos `ThoughtTrigger` de uma vez que já dispararam.
var fired_thoughts: Array[String] = []


## Devolve o save como dicionário pronto para o JSON, com a versão do formato.
func to_dict() -> Dictionary:
	var enemy_data: Dictionary = {}
	for point_name: String in enemies:
		enemy_data[point_name] = enemies[point_name].to_dict()
	return {
		"version": VERSION,
		"level_index": level_index,
		"death_count": death_count,
		"player": player.to_dict(),
		"enemies": enemy_data,
		"fired_thoughts": fired_thoughts.duplicate(),
	}


## Devolve o save lido de `data` (o formato de `to_dict`), ou `null` se a versão for outra, faltar
## campo ou algum tiver o tipo errado.
static func from_dict(data: Dictionary) -> SaveData:
	var version: Variant = data.get("version")
	if not (version is float or version is int) or int(version) != VERSION:
		return null
	for key: String in ["level_index", "death_count"]:
		if not (data.get(key) is float or data.get(key) is int):
			return null
	if not data.get("player") is Dictionary or not data.get("enemies") is Dictionary:
		return null
	if not data.get("fired_thoughts") is Array:
		return null
	var save: SaveData = SaveData.new()
	save.level_index = int(data["level_index"])
	save.death_count = int(data["death_count"])
	save.player = CharacterState.from_dict(data["player"])
	if save.player == null:
		return null
	var enemy_data: Dictionary = data["enemies"]
	for point_name: Variant in enemy_data:
		var value: Variant = enemy_data[point_name]
		if not value is Dictionary:
			return null
		var state: CharacterState = CharacterState.from_dict(value)
		if state == null:
			return null
		save.enemies[str(point_name)] = state
	for path: Variant in data["fired_thoughts"]:
		if not path is String:
			return null
		save.fired_thoughts.append(path)
	return save

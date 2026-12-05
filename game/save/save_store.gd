class_name SaveStore
extends RefCounted
## Grava e lê o save do jogo (um só) em JSON. O caminho pode ser outro nos testes.

const PATH: String = "user://save.json"


## Devolve se existe um save em `path`.
static func exists(path: String = PATH) -> bool:
	return FileAccess.file_exists(path)


## Grava `data` em `path`, substituindo o save anterior; devolve o erro (`OK` se gravou).
static func write(data: SaveData, path: String = PATH) -> Error:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data.to_dict(), "\t"))
	file.close()
	return OK


## Devolve o save gravado em `path`, ou `null` se não houver. Arquivo ilegível, de outra versão ou
## com campos errados também devolve `null`, com aviso.
static func read(path: String = PATH) -> SaveData:
	if not exists(path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	var save: SaveData = null
	if parsed is Dictionary:
		save = SaveData.from_dict(parsed)
	if save == null:
		push_warning("SaveStore: save inválido ou de outra versão em %s; ignorado." % path)
	return save

class_name ItemData
extends Resource
## Um item do inventário: nome, descrição e o modelo mostrado na prévia. Um `.tres` por item.

## Nome na lista e sobre a prévia.
@export var display_name: String = ""
## Texto sob a prévia.
@export_multiline var description: String = ""
## Modelo 3D da prévia; é enquadrado e girado pela tela do inventário.
@export var preview_scene: PackedScene

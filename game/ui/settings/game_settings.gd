class_name GameSettings
extends RefCounted
## Configurações do jogador que valem entre sessões: o volume (0 a 100) de cada barramento de
## áudio de `BUSES`. Ficam num `ConfigFile` (`PATH`) e valem no jogo depois de `apply()`.

const PATH: String = "user://settings.cfg"
## Barramentos com volume ajustável, na ordem da tela de configurações.
const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const MAX_VOLUME: float = 100.0
## Volume em dB usado no lugar de -inf quando o volume é zero (o barramento também fica mudo).
const SILENT_DB: float = -80.0
const AUDIO_SECTION: String = "audio"

## Volume de 0 a 100 por barramento de `BUSES`.
var volumes: Dictionary[StringName, float] = {}


## Começa com todos os barramentos no volume máximo.
func _init() -> void:
	for bus: StringName in BUSES:
		volumes[bus] = MAX_VOLUME


## Devolve as configurações gravadas em `path`. Arquivo ausente ou ilegível devolve os padrões;
## valores fora de 0 a 100 são limitados.
static func load_from(path: String = PATH) -> GameSettings:
	var settings: GameSettings = GameSettings.new()
	var file: ConfigFile = ConfigFile.new()
	if file.load(path) != OK:
		return settings
	for bus: StringName in BUSES:
		var stored: Variant = file.get_value(AUDIO_SECTION, String(bus), MAX_VOLUME)
		if stored is float or stored is int:
			settings.set_volume(bus, float(stored))
	return settings


## Devolve o volume em dB de `volume` (0 a 100, escala linear): 100 é 0 dB e 0 é `SILENT_DB`.
static func volume_to_db(volume: float) -> float:
	var linear: float = clampf(volume, 0.0, MAX_VOLUME) / MAX_VOLUME
	if linear <= 0.0:
		return SILENT_DB
	return maxf(linear_to_db(linear), SILENT_DB)


## Devolve o volume de `bus` (0 a 100); barramento desconhecido devolve 0.
func get_volume(bus: StringName) -> float:
	return volumes.get(bus, 0.0)


## Muda o volume de `bus` para `volume`, limitado a 0 a 100. Ignora barramento fora de `BUSES`.
func set_volume(bus: StringName, volume: float) -> void:
	if not BUSES.has(bus):
		return
	volumes[bus] = clampf(volume, 0.0, MAX_VOLUME)


## Grava as configurações em `path`; devolve o erro do `ConfigFile` (`OK` se gravou).
func save_to(path: String = PATH) -> Error:
	var file: ConfigFile = ConfigFile.new()
	for bus: StringName in BUSES:
		file.set_value(AUDIO_SECTION, String(bus), get_volume(bus))
	return file.save(path)


## Aplica os volumes nos barramentos do `AudioServer`; volume zero deixa o barramento mudo. Avisa
## e pula barramento que não existe no layout.
func apply() -> void:
	for bus: StringName in BUSES:
		var index: int = AudioServer.get_bus_index(bus)
		if index < 0:
			push_warning('GameSettings: barramento de áudio "%s" não existe.' % bus)
			continue
		var volume: float = get_volume(bus)
		AudioServer.set_bus_volume_db(index, volume_to_db(volume))
		AudioServer.set_bus_mute(index, volume <= 0.0)

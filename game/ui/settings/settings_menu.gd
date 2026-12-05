class_name SettingsMenu
extends Control
## Tela de configurações, usada pelo menu inicial e pela pausa: um slider de volume por
## barramento de `GameSettings.BUSES` e a lista dos controles (só para ver). Cada mudança de volume
## vale e é gravada na hora. "Back" ou Esc (`ui_cancel`) fecham e emitem `closed`.

signal closed

## Nome na tela de cada barramento de volume.
const BUS_LABELS: Dictionary[StringName, String] = {
	&"Master": "Overall",
	&"Music": "Music",
	&"SFX": "Effects",
}
## Ações mostradas na lista de controles, na ordem, com o nome na tela. Ação que não existe no
## input map fica de fora.
const CONTROL_LABELS: Dictionary[StringName, String] = {
	&"move_forward": "Move up",
	&"move_back": "Move down",
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"attack": "Attack",
	&"block": "Block (hold)",
	&"interact": "Examine",
	&"inventory": "Inventory",
	&"pause": "Pause",
}
const VOLUME_STEP: float = 1.0
const SLIDER_MIN_WIDTH: float = 320.0
const FONT_SIZE: int = 26

var _settings: GameSettings
var _sliders: Dictionary[StringName, HSlider] = {}
var _value_labels: Dictionary[StringName, Label] = {}

@onready var back_button: Button = %BackButton
@onready var _volumes: GridContainer = %Volumes
@onready var _controls: GridContainer = %Controls


## Monta as linhas de volume e de controles, liga o "Back" e começa escondida.
func _ready() -> void:
	_build_volume_rows()
	_build_control_rows()
	back_button.pressed.connect(close)
	hide()


## Esc (`ui_cancel`) fecha a tela quando ela está aberta.
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Lê as configurações gravadas, põe os sliders nelas, mostra a tela e dá o foco ao primeiro
## slider.
func open() -> void:
	_settings = GameSettings.load_from()
	for bus: StringName in GameSettings.BUSES:
		_sliders[bus].set_value_no_signal(_settings.get_volume(bus))
		_update_value_label(bus)
	show()
	_sliders[GameSettings.BUSES[0]].grab_focus()


## Esconde a tela e emite `closed`.
func close() -> void:
	hide()
	closed.emit()


## Devolve o slider de volume de `bus` (para testes e foco).
func get_slider(bus: StringName) -> HSlider:
	return _sliders.get(bus)


## Cria, para cada barramento, o nome, o slider de 0 a 100 e o valor em número.
func _build_volume_rows() -> void:
	for bus: StringName in GameSettings.BUSES:
		_volumes.add_child(_make_label(BUS_LABELS.get(bus, String(bus))))
		var slider: HSlider = HSlider.new()
		slider.min_value = 0.0
		slider.max_value = GameSettings.MAX_VOLUME
		slider.step = VOLUME_STEP
		slider.custom_minimum_size.x = SLIDER_MIN_WIDTH
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.value_changed.connect(_on_volume_slider_value_changed.bind(bus))
		_volumes.add_child(slider)
		_sliders[bus] = slider
		var value_label: Label = _make_label("")
		_volumes.add_child(value_label)
		_value_labels[bus] = value_label


## Cria uma linha por ação de `CONTROL_LABELS` que existe no input map: o nome e as teclas.
func _build_control_rows() -> void:
	for action: StringName in CONTROL_LABELS:
		if not InputMap.has_action(action):
			continue
		_controls.add_child(_make_label(CONTROL_LABELS[action]))
		_controls.add_child(_make_label(_keys_text(action)))


## Devolve as teclas de `action`, separadas por " / ".
func _keys_text(action: StringName) -> String:
	var names: PackedStringArray = []
	for event: InputEvent in InputMap.action_get_events(action):
		var key: InputEventKey = event as InputEventKey
		if key == null:
			names.append(event.as_text())
			continue
		# As ações de jogo usam a tecla física (keycode 0); a física dá o nome no layout QWERTY.
		var code: Key = key.keycode if key.keycode != KEY_NONE else key.physical_keycode
		names.append(OS.get_keycode_string(code))
	return " / ".join(names)


## Devolve um rótulo com `text` no tamanho de fonte da tela.
func _make_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	return label


## Mostra o volume atual de `bus` em número.
func _update_value_label(bus: StringName) -> void:
	_value_labels[bus].text = str(roundi(_settings.get_volume(bus)))


## Um slider mudou: o volume de `bus` vale na hora e é gravado.
func _on_volume_slider_value_changed(value: float, bus: StringName) -> void:
	if _settings == null:
		_settings = GameSettings.load_from()
	_settings.set_volume(bus, value)
	_settings.apply()
	_settings.save_to()
	_update_value_label(bus)

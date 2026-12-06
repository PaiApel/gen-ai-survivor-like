class_name AudioSettings
extends Node
## Holds the player's volume for each audio bus, applies it and keeps it between
## sessions in a settings file. Screens reach it through the group "audio_settings".

## Where the choices are stored. user:// survives game updates and exported builds.
const SETTINGS_PATH: String = "user://settings.cfg"
const SECTION: String = "audio"
## The buses the player can change, each with its starting volume (1.0 is full).
const DEFAULT_VOLUMES: Dictionary = {
	&"Master": 1.0,
	&"Music": 1.0,
	&"SFX": 1.0,
}
## Volume below which a bus is muted outright, since decibels never reach silence.
const MUTE_THRESHOLD: float = 0.001

var _volumes: Dictionary[StringName, float] = {}


func _ready() -> void:
	_load()
	for bus_name: StringName in _volumes:
		_apply(bus_name)


## Returns the volume of [param bus_name] from 0.0 (silent) to 1.0 (full).
func get_volume(bus_name: StringName) -> float:
	var volume: float = 1.0
	if _volumes.has(bus_name):
		volume = _volumes[bus_name]
	else:
		push_error("AudioSettings has no volume for bus '%s'." % bus_name)
	return volume


## Sets and applies the volume of [param bus_name], from 0.0 to 1.0. It is not
## written to disk until [method save] is called, so a slider can change it
## every frame while it is dragged.
func set_volume(bus_name: StringName, volume: float) -> void:
	if _volumes.has(bus_name):
		_volumes[bus_name] = clampf(volume, 0.0, 1.0)
		_apply(bus_name)
	else:
		push_error("AudioSettings has no volume for bus '%s'." % bus_name)


## Writes every volume to the settings file.
func save() -> void:
	var config: ConfigFile = ConfigFile.new()
	# Loaded first so any other setting kept in the same file is not wiped.
	config.load(SETTINGS_PATH)
	for bus_name: StringName in _volumes:
		config.set_value(SECTION, bus_name, _volumes[bus_name])
	var error: Error = config.save(SETTINGS_PATH)
	if error != OK:
		push_error("AudioSettings could not save '%s' (error %d)." % [SETTINGS_PATH, error])


func _load() -> void:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(SETTINGS_PATH)
	# No file is normal on the first launch, so the defaults are used without a warning.
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("AudioSettings could not read '%s' (error %d). Using defaults." % [
				SETTINGS_PATH, error
		])
	for bus_name: StringName in DEFAULT_VOLUMES:
		var default_volume: float = DEFAULT_VOLUMES[bus_name]
		var saved_value: Variant = config.get_value(SECTION, bus_name, default_volume)
		# A hand-edited or damaged file could hold anything, so only numbers are trusted.
		if saved_value is float or saved_value is int:
			_volumes[bus_name] = clampf(saved_value, 0.0, 1.0)
		else:
			_volumes[bus_name] = default_volume


func _apply(bus_name: StringName) -> void:
	var bus_index: int = AudioServer.get_bus_index(bus_name)
	if bus_index == -1:
		push_warning("AudioSettings found no audio bus named '%s'." % bus_name)
	else:
		var volume: float = _volumes[bus_name]
		AudioServer.set_bus_mute(bus_index, volume < MUTE_THRESHOLD)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, MUTE_THRESHOLD)))

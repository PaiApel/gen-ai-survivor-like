class_name SfxPlayer
extends Node
## Plays sound effects through a fixed pool of voices, so a busy moment can never
## start more sounds than the pool holds. A cue that repeats faster than its
## [member SfxCue.min_interval_seconds] is dropped.

## How many sounds can play at once. A sound that finds every voice busy is dropped.
@export var voice_count: int = 12
## The audio bus every sound plays on.
@export var bus_name: StringName = &"SFX"

## When each cue last played, in milliseconds since the engine started.
var _last_play_msec: Dictionary[SfxCue, int] = {}
var _voices: Array[AudioStreamPlayer] = []


func _ready() -> void:
	# The pool is built in code because its size is a setting, not a fixed layout.
	for _i: int in voice_count:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = bus_name
		add_child(voice)
		_voices.append(voice)


## Plays [param cue] on a free voice. Does nothing when the cue has no sound, when it
## repeats before its minimum interval is up, or when every voice is busy. A cue
## without a sound is reported once at setup by its owner, not on every play.
func play(cue: SfxCue) -> void:
	if cue == null or cue.stream == null or not _is_off_cooldown(cue):
		return
	var voice: AudioStreamPlayer = _find_free_voice()
	if voice == null:
		return
	_last_play_msec[cue] = Time.get_ticks_msec()
	voice.stream = cue.stream
	voice.volume_db = cue.volume_db
	voice.pitch_scale = 1.0 + randf_range(-cue.pitch_variation, cue.pitch_variation)
	voice.play()


func _is_off_cooldown(cue: SfxCue) -> bool:
	var last_msec: int = _last_play_msec.get(cue, -1_000_000)
	return Time.get_ticks_msec() - last_msec >= roundi(cue.min_interval_seconds * 1000.0)


func _find_free_voice() -> AudioStreamPlayer:
	for voice: AudioStreamPlayer in _voices:
		if not voice.playing:
			return voice
	return null

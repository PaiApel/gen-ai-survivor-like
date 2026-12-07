class_name MusicPlayer
extends Node
## Plays the menu music and the gameplay music. The gameplay music is three looping
## stems of the same length played together: the bass and pad from the start, then
## the arpeggio and the rhythm fade in as the run passes its mid and late stages.
## Screens ask for a track through the group "music_player".

## Volume that counts as silent when fading, in decibels.
const SILENT_DB: float = -60.0
## How many stems the gameplay music is made of.
const STEM_COUNT: int = 3

## Run progress (0 to 1) at which the second stem fades in. One third is the start
## of the mid stage in a 15 minute run.
@export_range(0.0, 1.0, 0.01) var mid_stage_progress: float = 0.33
## Run progress at which the third stem fades in. Two thirds is the start of the
## late stage in a 15 minute run.
@export_range(0.0, 1.0, 0.01) var late_stage_progress: float = 0.67
## Seconds a stem takes to fade in.
@export var stem_fade_seconds: float = 3.0
## Seconds the gameplay music takes to fade out when the run ends.
@export var run_end_fade_seconds: float = 1.5
## Seconds the menu music takes to fade out when the game starts.
@export var menu_fade_seconds: float = 0.4
## How loud the menu music plays, in decibels. Tune it by ear.
@export var menu_volume_db: float = -8.0
## How loud the gameplay music plays, in decibels. Tune it by ear.
@export var gameplay_volume_db: float = -4.0

var _run_clock: RunClock
## How many stems are playing or fading in. The first always plays.
var _stems_playing: int = 1
var _stem_tweens: Array[Tween] = []
var _menu_tween: Tween
var _gameplay_tween: Tween

@onready var _menu_player: AudioStreamPlayer = $MenuPlayer
@onready var _gameplay_player: AudioStreamPlayer = $GameplayPlayer


func _ready() -> void:
	# Only the gameplay music needs the per-frame stage check, so it is switched on then.
	set_process(false)
	if _get_stems() == null:
		push_error("MusicPlayer's GameplayPlayer needs an AudioStreamSynchronized stream.")
	GameEvents.player_died.connect(_on_run_ended)
	GameEvents.run_won.connect(_on_run_ended)


func _process(_delta: float) -> void:
	var progress: float = _run_clock.get_progress()
	if _stems_playing < 2 and progress >= mid_stage_progress:
		_fade_in_stem(1)
	if _stems_playing < 3 and progress >= late_stage_progress:
		_fade_in_stem(2)


## Starts the menu music, or lets it carry on if it is already playing.
func play_menu() -> void:
	_stop_gameplay_music()
	_kill_tween(_menu_tween)
	_menu_player.volume_db = menu_volume_db
	if not _menu_player.playing:
		_menu_player.play()


## Starts the gameplay music from the beginning with only the first stem, and adds
## the others as the run clock passes the mid and late stages.
func play_gameplay() -> void:
	_kill_tween(_gameplay_tween)
	if _menu_player.playing:
		_kill_tween(_menu_tween)
		_menu_tween = _fade_out(_menu_player, menu_fade_seconds)
	_reset_stems()
	_run_clock = get_tree().get_first_node_in_group("run_clock") as RunClock
	if _run_clock == null:
		push_warning("MusicPlayer found no run clock, so only the first stem will play.")
	_gameplay_player.volume_db = gameplay_volume_db
	_gameplay_player.play()
	set_process(_run_clock != null and _get_stems() != null)


## The gameplay music's stems, or null when the player holds some other stream.
func _get_stems() -> AudioStreamSynchronized:
	return _gameplay_player.stream as AudioStreamSynchronized


## Puts the first stem at full volume and silences the rest, ready for a new run.
func _reset_stems() -> void:
	for tween: Tween in _stem_tweens:
		_kill_tween(tween)
	_stem_tweens.clear()
	_stems_playing = 1
	var stems: AudioStreamSynchronized = _get_stems()
	if stems != null:
		for stem_index: int in STEM_COUNT:
			stems.set_sync_stream_volume(stem_index, 0.0 if stem_index == 0 else SILENT_DB)


func _fade_in_stem(stem_index: int) -> void:
	var stems: AudioStreamSynchronized = _get_stems()
	var tween: Tween = create_tween()
	tween.tween_method(
			func(volume_db: float) -> void: stems.set_sync_stream_volume(stem_index, volume_db),
			SILENT_DB, 0.0, stem_fade_seconds
	)
	_stem_tweens.append(tween)
	_stems_playing = stem_index + 1


## Fades [param player] to silence over [param seconds] and then stops it.
func _fade_out(player: AudioStreamPlayer, seconds: float) -> Tween:
	var tween: Tween = create_tween()
	tween.tween_property(player, "volume_db", SILENT_DB, seconds)
	tween.tween_callback(player.stop)
	return tween


func _kill_tween(tween: Tween) -> void:
	if tween != null and tween.is_valid():
		tween.kill()


## Cuts the gameplay music at once, for when the menu takes over.
func _stop_gameplay_music() -> void:
	_kill_tween(_gameplay_tween)
	_gameplay_player.stop()
	_run_clock = null
	set_process(false)


func _on_run_ended() -> void:
	set_process(false)
	if _gameplay_player.playing:
		_kill_tween(_gameplay_tween)
		_gameplay_tween = _fade_out(_gameplay_player, run_end_fade_seconds)

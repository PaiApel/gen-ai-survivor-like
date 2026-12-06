class_name SfxCue
extends Resource
## One sound effect and how it is played: which sound, how loud, how much its
## pitch varies and how often it may repeat. Cues are filled in on the Audio scene.

## The sound to play.
@export var stream: AudioStream
## Loudness offset in decibels. 0 plays the file as it is. Tune it by ear.
@export var volume_db: float = 0.0
## Each play shifts the pitch up or down by up to this fraction (0.1 is 10%), so a
## sound heard hundreds of times doesn't feel like one repeated sample.
@export_range(0.0, 0.5, 0.01) var pitch_variation: float = 0.0
## Shortest time between two plays of this cue, in seconds. A play that comes sooner
## is dropped, so a swarm dying in the same moment doesn't pile up into noise.
## 0 never drops a play.
@export var min_interval_seconds: float = 0.0

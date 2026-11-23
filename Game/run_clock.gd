class_name RunClock
extends Node
## Counts the run's time and ends the run in a win when it is up. It only ticks
## while the game runs, so a level-up or game over screen doesn't use up the run.
## Spawners and the HUD find it through the group "run_clock".

## Length of a run in seconds.
@export var duration_seconds: float = 900.0

var elapsed_seconds: float = 0.0


func _process(delta: float) -> void:
	elapsed_seconds += delta
	if elapsed_seconds >= duration_seconds:
		elapsed_seconds = duration_seconds
		set_process(false)
		GameEvents.run_won.emit()


## How far through the run we are, from 0 at the start to 1 at the end.
func get_progress() -> float:
	return clampf(elapsed_seconds / maxf(duration_seconds, 0.001), 0.0, 1.0)


func get_remaining_seconds() -> float:
	return duration_seconds - elapsed_seconds

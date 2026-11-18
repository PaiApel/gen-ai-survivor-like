class_name SpawnPhase
extends Resource
## One step in an enemy's spawn schedule. From [member start_time] on, the enemy
## spawns every [member spawn_interval] seconds, until the next phase begins.
## An interval of 0 means the enemy doesn't spawn, which is how a schedule stops it.

## Shortest wait between spawns, so a typo can't flood the arena.
const MIN_INTERVAL_SECONDS: float = 0.1

## Seconds into the run when this phase begins.
@export var start_time: float = 0.0
## Seconds between spawns during this phase. 0 means no spawns.
@export var spawn_interval: float = 2.0


## Whether anything spawns during this phase.
func is_spawning() -> bool:
	return spawn_interval > 0.0


## The interval to actually use, never below [constant MIN_INTERVAL_SECONDS].
func get_safe_interval() -> float:
	return maxf(spawn_interval, MIN_INTERVAL_SECONDS)

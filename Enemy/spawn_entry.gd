class_name SpawnEntry
extends Resource
## One enemy type in a spawner's list, with its spawn schedule. A new entry is a
## new .tres, and the same entry can sit in any number of spawners.

@export var enemy_data: EnemyData
## The schedule, as a list of [SpawnPhase]. The order doesn't matter. Before the
## first phase starts the enemy doesn't spawn, so the earliest phase is also the
## start time.
@export var phases: Array[SpawnPhase] = []


## The phase in effect at [param run_time]: the one with the latest start time
## that has already begun. Returns null before the first phase starts.
func get_phase_at(run_time: float) -> SpawnPhase:
	var current: SpawnPhase = null
	for phase: SpawnPhase in phases:
		var has_begun: bool = phase.start_time <= run_time
		var is_later: bool = current == null or phase.start_time > current.start_time
		if has_begun and is_later:
			current = phase
	return current

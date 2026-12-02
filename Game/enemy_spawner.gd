class_name EnemySpawner
extends Area2D
## Spawns enemies at random points inside its SpawnArea rectangle. It holds a
## list of [SpawnEntry] resources, and each entry follows its own schedule of
## phases on the shared run clock, so one spawner can spawn several kinds of
## enemy, each at its own pace. A spawner dedicated to one enemy is a spawner
## with one entry. Place several in a level and resize each in the editor.
## Enemies are added to the node in group "enemy_container".

## Fallback for entries whose [EnemyData] has no scene of its own.
@export var enemy_scene: PackedScene
@export var entries: Array[SpawnEntry] = []
## No spawn happens while this many enemies are alive. The count covers every
## spawner, since they all add to the same container.
@export var max_enemies: int = 150

var _spawn_rectangle: RectangleShape2D
var _run_clock: RunClock
var _enemy_container: Node
## The phase each entry was in last frame, in the same order as [member entries].
## A change means a new phase just began.
var _current_phases: Array[SpawnPhase] = []
## Run time at which each entry spawns next, in the same order as [member entries].
var _next_spawn_times: Array[float] = []

@onready var _spawn_area: CollisionShape2D = $SpawnArea


func _ready() -> void:
	_spawn_rectangle = _spawn_area.shape as RectangleShape2D
	_run_clock = get_tree().get_first_node_in_group("run_clock") as RunClock
	_enemy_container = get_tree().get_first_node_in_group("enemy_container")
	var problem: String = _find_problem()
	if problem.is_empty():
		for entry: SpawnEntry in entries:
			_current_phases.append(null)
			_next_spawn_times.append(0.0)
	else:
		push_error("EnemySpawner '%s' needs %s." % [name, problem])
		set_process(false)


func _process(_delta: float) -> void:
	var elapsed: float = _run_clock.elapsed_seconds
	for i: int in entries.size():
		var phase: SpawnPhase = entries[i].get_phase_at(elapsed)
		if phase != _current_phases[i]:
			# A new phase spawns right away, then keeps its own pace.
			_current_phases[i] = phase
			_next_spawn_times[i] = 0.0 if phase == null else phase.start_time
		if phase != null and phase.is_spawning():
			var interval: float = phase.get_safe_interval()
			# A loop, so a long frame catches up on the spawns it missed.
			while elapsed >= _next_spawn_times[i]:
				_spawn(entries[i])
				_next_spawn_times[i] += interval


## Describes what is missing, or returns an empty string when the spawner is ready.
func _find_problem() -> String:
	if enemy_scene == null:
		return "an enemy scene"
	if _spawn_rectangle == null:
		return "a RectangleShape2D in SpawnArea"
	if _run_clock == null:
		return "a node in group 'run_clock'"
	if _enemy_container == null:
		return "a node in group 'enemy_container'"
	if entries.is_empty():
		return "at least one spawn entry"
	for entry: SpawnEntry in entries:
		if entry == null or entry.enemy_data == null:
			return "every spawn entry to have enemy data"
		if entry.phases.is_empty() or entry.phases.has(null):
			return "every spawn entry to have phases, with no empty slots"
	return ""


func _spawn(entry: SpawnEntry) -> void:
	# At the cap the spawn is skipped, not postponed, so the schedule keeps its pace.
	if _enemy_container.get_child_count() < max_enemies:
		var scene_to_spawn: PackedScene = enemy_scene
		if entry.enemy_data.scene != null:
			scene_to_spawn = entry.enemy_data.scene
		var enemy: Enemy = scene_to_spawn.instantiate()
		enemy.data = entry.enemy_data
		_enemy_container.add_child(enemy)
		enemy.global_position = _random_spawn_position()


func _random_spawn_position() -> Vector2:
	var half_size: Vector2 = _spawn_rectangle.size / 2.0
	var local_point: Vector2 = Vector2(
			randf_range(-half_size.x, half_size.x),
			randf_range(-half_size.y, half_size.y)
	)
	# Going through the shape's transform respects any move, rotate or scale
	# applied to the spawner or the rectangle in the editor.
	return _spawn_area.global_transform * local_point

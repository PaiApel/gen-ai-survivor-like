class_name EnemySpawner
extends Area2D
## Spawns one enemy type at a fixed interval, at a random point inside its
## SpawnArea rectangle. Place several in a level and resize each in the editor.
## Enemies are added to the node in group "enemy_container".

@export var enemy_scene: PackedScene
@export var enemy_data: EnemyData
## Seconds between spawns.
@export var spawn_interval: float = 1.0

var _spawn_rectangle: RectangleShape2D

@onready var _spawn_area: CollisionShape2D = $SpawnArea
@onready var _spawn_timer: Timer = $SpawnTimer


func _ready() -> void:
	_spawn_rectangle = _spawn_area.shape as RectangleShape2D
	if enemy_scene == null or enemy_data == null or _spawn_rectangle == null:
		push_error(
				"EnemySpawner '%s' needs an enemy scene, enemy data and a RectangleShape2D."
				% name
		)
		return
	_spawn_timer.wait_time = spawn_interval
	_spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	_spawn_timer.start()


func _random_spawn_position() -> Vector2:
	var half_size: Vector2 = _spawn_rectangle.size / 2.0
	var local_point: Vector2 = Vector2(
			randf_range(-half_size.x, half_size.x),
			randf_range(-half_size.y, half_size.y)
	)
	# Going through the shape's transform respects any move, rotate or scale
	# applied to the spawner or the rectangle in the editor.
	return _spawn_area.global_transform * local_point


func _on_spawn_timer_timeout() -> void:
	var container: Node = get_tree().get_first_node_in_group("enemy_container")
	if container == null:
		push_error("No node in group 'enemy_container'. Stopping spawner '%s'." % name)
		_spawn_timer.stop()
		return
	var enemy: Enemy = enemy_scene.instantiate()
	enemy.data = enemy_data
	container.add_child(enemy)
	enemy.global_position = _random_spawn_position()

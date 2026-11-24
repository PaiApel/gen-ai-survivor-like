class_name RunStats
extends Node
## Counts what happened during one run, for the end screen. It lives in the run's
## scene and not in an autoload, so a new run always starts from zero. Found through
## the group "run_stats".

## Every enemy killed this run, of any type.
var total_kills: int = 0

var _kills_by_enemy: Dictionary[EnemyData, int] = {}


func _ready() -> void:
	GameEvents.enemy_killed.connect(_on_enemy_killed)


## The enemy types killed at least once, the most killed first.
func get_killed_types() -> Array[EnemyData]:
	var types: Array[EnemyData] = []
	types.assign(_kills_by_enemy.keys())
	types.sort_custom(_has_more_kills)
	return types


## How many of [param data] were killed this run.
func get_kills(data: EnemyData) -> int:
	return _kills_by_enemy.get(data, 0)


func _has_more_kills(a: EnemyData, b: EnemyData) -> bool:
	return _kills_by_enemy[a] > _kills_by_enemy[b]


func _on_enemy_killed(_death_position: Vector2, data: EnemyData) -> void:
	total_kills += 1
	_kills_by_enemy[data] = get_kills(data) + 1

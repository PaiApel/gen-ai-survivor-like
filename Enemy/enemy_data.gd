class_name EnemyData
extends Resource
## Stats and look of one enemy type. A new enemy is a new .tres of this resource.

@export var max_health: float = 20.0
@export var move_speed: float = 90.0
@export var contact_damage: float = 10.0
@export var xp_value: int = 1
## Placeholder tint until enemies get real sprites.
@export var color: Color = Color.WHITE

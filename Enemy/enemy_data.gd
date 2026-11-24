class_name EnemyData
extends Resource
## Stats and look of one enemy type. A new enemy is a new .tres of this resource.

## Shown on the end screen's kills breakdown.
@export var display_name: String = ""
@export var max_health: float = 20.0
@export var move_speed: float = 90.0
@export var contact_damage: float = 10.0
@export var xp_value: int = 1
## Scales the enemy's body and hit areas. 1.0 is the Slime's size.
@export var size_scale: float = 1.0
## Placeholder tint until enemies get real sprites.
@export var color: Color = Color.WHITE

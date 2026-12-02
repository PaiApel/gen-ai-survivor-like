class_name EnemyData
extends Resource
## Stats and look of one enemy type. A new enemy is a new .tres of this resource plus
## an inherited scene of enemy.tscn for its sprite and hitbox.

## Shown on the end screen's kills breakdown.
@export var display_name: String = ""
## The scene this enemy spawns as: an inherited scene of enemy.tscn with its own
## sprite, hitbox and effects. Stats stay in this resource.
@export var scene: PackedScene
@export var max_health: float = 20.0
@export var move_speed: float = 90.0
@export var contact_damage: float = 10.0
@export var xp_value: int = 1
## Scales the enemy's body and hit areas. 1.0 is the Slime's size.
@export var size_scale: float = 1.0
## Unused since the sprites arrived. Safe to delete, with the color line in each .tres.
@export var color: Color = Color.WHITE

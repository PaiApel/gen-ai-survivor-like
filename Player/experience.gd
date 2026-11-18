class_name Experience
extends Node
## Tracks the player's XP and level. Shards add XP, and each full bar is a level.
## It only reports level-ups through a signal and leaves what they mean to others.

signal xp_changed(current_xp: int, xp_required: int)
signal leveled_up(new_level: int)

## XP needed to go from level 1 to level 2.
@export var base_xp: int = 8
## How much more XP each level needs than the one before it.
@export var xp_per_level_step: int = 4

var level: int = 1
var current_xp: int = 0


func _ready() -> void:
	GameEvents.shard_collected.connect(_on_shard_collected)


## XP needed to finish the current level.
func get_xp_required() -> int:
	# Never below 1, or the level-up loop would never end with zeroed exports.
	return maxi(base_xp + xp_per_level_step * (level - 1), 1)


func _on_shard_collected(xp_value: int) -> void:
	current_xp += xp_value
	var xp_required: int = get_xp_required()
	# A loop, so one big pickup can grant several levels.
	while current_xp >= xp_required:
		current_xp -= xp_required
		level += 1
		leveled_up.emit(level)
		GameEvents.player_leveled_up.emit(level)
		xp_required = get_xp_required()
	xp_changed.emit(current_xp, xp_required)

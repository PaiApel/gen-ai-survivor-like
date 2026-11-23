class_name Experience
extends Node
## Tracks the player's XP and level. Shards add XP, and each full bar is a level.
## It only reports level-ups through a signal and leaves what they mean to others.

signal xp_changed(current_xp: int, xp_required: int)
signal leveled_up(new_level: int)

## XP needed to go from level 1 to level 2.
@export var base_xp: int = 15
## How much more XP each level needs than the one before it, as a flat amount.
@export var xp_per_level_step: int = 3
## Extra XP that grows with the square of the levels gained, so late levels get
## much steeper than early ones. 0 gives a straight line.
@export var xp_step_growth: float = 0.6

var level: int = 1
var current_xp: int = 0


func _ready() -> void:
	GameEvents.shard_collected.connect(_on_shard_collected)


## XP needed to finish the current level.
func get_xp_required() -> int:
	var levels_gained: int = level - 1
	var required: float = (
			base_xp
			+ xp_per_level_step * levels_gained
			+ xp_step_growth * levels_gained * levels_gained
	)
	# Never below 1, or the level-up loop would never end with zeroed exports.
	return maxi(roundi(required), 1)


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

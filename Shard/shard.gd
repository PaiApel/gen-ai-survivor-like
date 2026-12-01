class_name Shard
extends Node2D
## An arcane shard dropped by a dead enemy. It waits until the player comes
## within pickup range, then flies to them, speeding up as it goes, and gives
## its XP on arrival.
## It is a plain Node2D with no collision on purpose: enemies die inside physics
## callbacks, where adding physics nodes is not allowed, and a distance check
## is cheaper than an Area2D per shard.

## Speed when the shard first starts flying to the player. Keep it above the
## player's move speed so the shard can always catch up.
@export var start_speed: float = 300.0
## How much the speed grows each second while flying.
@export var acceleration: float = 1200.0
## Distance to the player at which the shard counts as collected.
@export var collect_distance: float = 14.0

## Sprite scale for the smallest and the largest shard.
const MIN_SPRITE_SCALE: float = 0.3
const MAX_SPRITE_SCALE: float = 0.8
## XP value at which a shard reaches MAX_SPRITE_SCALE.
const XP_FOR_MAX_SCALE: float = 30.0

var _xp_value: int = 1
var _current_speed: float = 0.0
var _is_attracted: bool = false
var _player: Player

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	# setup() runs before the shard enters the tree, so the XP value is already set here.
	_sprite.scale = Vector2.ONE * _scale_for_xp(_xp_value)
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		push_warning("Shard found no node in group 'player'.")
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	var distance: float = global_position.distance_to(_player.global_position)
	if not _is_attracted and distance <= _player.stats.pickup_range:
		_is_attracted = true
		_current_speed = start_speed
	if _is_attracted:
		_current_speed += acceleration * delta
		# move_toward never overshoots, so a fast shard can't jitter past the player.
		global_position = global_position.move_toward(
				_player.global_position, _current_speed * delta
		)
		if global_position.distance_to(_player.global_position) <= collect_distance:
			_collect()


## Sets how much XP this shard gives. Call before adding it to the tree.
func setup(xp_value: int) -> void:
	_xp_value = xp_value


func _scale_for_xp(xp: int) -> float:
	return lerpf(MIN_SPRITE_SCALE, MAX_SPRITE_SCALE, clampf(xp / XP_FOR_MAX_SCALE, 0.0, 1.0))


func _collect() -> void:
	# Stops processing right away, since queue_free only takes effect at the end of the frame.
	set_physics_process(false)
	GameEvents.shard_collected.emit(_xp_value)
	queue_free()

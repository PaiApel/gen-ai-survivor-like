class_name SpellBehaviorFallout
extends SpellBehaviorZone
## A pool that travels: the Zone behavior of Mana Spill, plus the Travels trait from
## Arcane Bolt. Instead of staying where it was cast, the pool drifts away in a straight
## line for as long as it lasts, hurting everything it crosses. Like Spill it needs no
## target and casts every time. It is aimed at the nearest enemy, or in a random
## direction when there is none to aim at. The duration growth of the parent also makes
## it travel further on each level.

@export_group("Travel")
## Pixels per second the pool travels. Over its 4 second duration that is a lane about
## 400 pixels long.
@export var travel_speed: float = 100.0
## An enemy closer than this to the caster is too close to give a direction, so the pool
## goes in a random one instead. In pixels, about the size of an enemy touching the caster.
@export var min_aim_distance: float = 24.0


func _on_pool_spawned(pool: ManaPool) -> void:
	pool.set_drift(_pick_direction(pool) * travel_speed)


## The direction to the nearest enemy, or a random one when there is no enemy, or the
## nearest one is on top of the caster. The pool has just been placed at the caster.
func _pick_direction(pool: ManaPool) -> Vector2:
	var direction: Vector2 = Vector2.from_angle(randf() * TAU)
	var nearest: Node2D = _find_nearest_enemy(pool.global_position, pool.get_tree())
	if nearest != null:
		var offset: Vector2 = nearest.global_position - pool.global_position
		if offset.length_squared() >= min_aim_distance * min_aim_distance:
			direction = offset.normalized()
	return direction

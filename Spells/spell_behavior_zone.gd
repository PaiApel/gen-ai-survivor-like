class_name SpellBehaviorZone
extends SpellBehavior
## Pools mana at the caster's feet. The pool stays where it was cast and hurts every
## enemy inside it on a steady tick, so a moving caster leaves a trail of pools. It
## needs no target, so it casts every time.

const MANA_POOL_SCENE: PackedScene = preload("res://Spells/mana_pool.tscn")

## In pixels, before the spell's and the player's area multipliers.
@export var radius: float = 70.0
## Seconds the pool lasts.
@export var duration: float = 3.0
## Seconds between damage ticks. The first tick happens as soon as the pool lands.
@export var tick_seconds: float = 0.5

@export_group("Level Scaling")
## Seconds added to the duration for each level above 1.
@export var duration_growth_seconds_per_level: float = 0.5


func fire(data: SpellData, caster: Node2D, stats: PlayerStats) -> bool:
	var container: Node = caster.get_tree().get_first_node_in_group("projectile_container")
	if container == null:
		push_error("No node in group 'projectile_container'. The spell can't fire.")
		return false
	var pool: ManaPool = MANA_POOL_SCENE.instantiate()
	pool.setup(
			data.damage * stats.get_damage_multiplier(),
			radius * data.area * stats.get_area_multiplier(),
			duration,
			tick_seconds,
			data.color
	)
	container.add_child(pool)
	# Set after add_child so the position is global, whatever the container's offset.
	pool.global_position = caster.global_position
	_on_pool_spawned(pool)
	return true


func get_scaled(level: int) -> SpellBehavior:
	var scaled: SpellBehaviorZone = duplicate() as SpellBehaviorZone
	scaled.duration = duration + duration_growth_seconds_per_level * maxi(level - 1, 0)
	return scaled


func describe_level_gain(_to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = []
	if duration_growth_seconds_per_level > 0.0:
		parts.append("+%.1fs duration" % duration_growth_seconds_per_level)
	return parts


## Called for each pool right after it is added to the tree and positioned. Does
## nothing here. A subclass overrides it to change how the pool behaves.
func _on_pool_spawned(_pool: ManaPool) -> void:
	pass

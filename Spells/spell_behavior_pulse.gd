class_name SpellBehaviorPulse
extends SpellBehavior
## Sends a ring of mana outward from the caster. The ring stays where it was cast
## and hurts each enemy once, as its edge reaches them. It needs no target, so it
## casts every time.

const PULSE_RING_SCENE: PackedScene = preload("res://Spells/pulse_ring.tscn")

## In pixels, before the spell's and the player's area multipliers.
@export var radius: float = 180.0
## Seconds the ring takes to grow from the caster to its full radius.
@export var expand_seconds: float = 0.5

@export_group("Level Scaling")
## Fraction of the base radius added for each level above 1 (0.1 is +10% per level).
@export var radius_growth_per_level: float = 0.1


func fire(data: SpellData, caster: Node2D, stats: PlayerStats) -> bool:
	var container: Node = caster.get_tree().get_first_node_in_group("projectile_container")
	if container == null:
		push_error("No node in group 'projectile_container'. The spell can't fire.")
		return false
	var ring: PulseRing = PULSE_RING_SCENE.instantiate()
	ring.setup(
			data.damage * stats.get_damage_multiplier(),
			radius * data.area * stats.get_area_multiplier(),
			expand_seconds,
			data.color
	)
	container.add_child(ring)
	# Set after add_child so the position is global, whatever the container's offset.
	ring.global_position = caster.global_position
	_on_ring_spawned(ring)
	return true


func get_scaled(level: int) -> SpellBehavior:
	var scaled: SpellBehaviorPulse = duplicate() as SpellBehaviorPulse
	scaled.radius = radius * (1.0 + radius_growth_per_level * maxi(level - 1, 0))
	return scaled


func describe_level_gain(_to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = []
	if radius_growth_per_level > 0.0:
		parts.append("+%d%% radius" % roundi(radius_growth_per_level * 100.0))
	return parts


## Called for each ring right after it is added to the tree and positioned. Does
## nothing here. A subclass overrides it to change the ring.
func _on_ring_spawned(_ring: PulseRing) -> void:
	pass

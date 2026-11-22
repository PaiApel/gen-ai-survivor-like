class_name SpellBehaviorSpiralBurst
extends SpellBehaviorPulse
## A ring of blades: the Pulse behavior of Overflow, plus the Cleaves trait from Rending
## Arc. Instead of one full ring, wide blades burst outward from the caster while they
## turn, so the sweep covers the gaps between them. An enemy is hurt once by each blade
## that turns over it, so the blades rake the enemies they pass: about two hits near
## the caster, fewer toward the outer edge, where the blades have little time left to
## turn. Like Overflow it needs no target and casts every time.

@export_group("Blades")
## How many blades the burst is made of, evenly spaced around the caster.
@export var blade_count: int = 4
## Width of one blade in degrees.
@export var blade_degrees: float = 40.0
## How far the blades turn while they expand, in degrees. With 4 blades 90 degrees
## apart, turning more than 50 degrees closes the gaps between them in the middle.
@export var spin_degrees: float = 180.0

@export_group("Blade Level Scaling")
## Degrees added to each blade's width for each level above 1. A blade never grows past
## its share of the circle, so the blades never overlap.
@export var blade_growth_degrees_per_level: float = 5.0


func get_scaled(level: int) -> SpellBehavior:
	# The parent duplicates this behavior, so the copy is a SpellBehaviorSpiralBurst.
	var scaled: SpellBehaviorSpiralBurst = super.get_scaled(level) as SpellBehaviorSpiralBurst
	scaled.blade_degrees = minf(
			blade_degrees + blade_growth_degrees_per_level * maxi(level - 1, 0),
			360.0 / maxi(blade_count, 1)
	)
	return scaled


func describe_level_gain(to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = super.describe_level_gain(to_level)
	if blade_growth_degrees_per_level > 0.0:
		parts.append("+%d° blades" % roundi(blade_growth_degrees_per_level))
	return parts


func _on_ring_spawned(ring: PulseRing) -> void:
	ring.setup_blades(blade_count, blade_degrees, spin_degrees)

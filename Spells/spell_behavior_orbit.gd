class_name SpellBehaviorOrbit
extends SpellBehavior
## Keeps wisps of mana circling the caster for as long as the spell is held. It has no
## casts and no cooldown: the spell builds one [OrbitRing] when it is created and
## updates it on each level-up. The ring is kept under the spell node, so it is freed
## with the spell.

const ORBIT_RING_SCENE: PackedScene = preload("res://Spells/orbit_ring.tscn")

## Distance from the caster to the wisps, in pixels, before area multipliers.
@export var orbit_radius: float = 70.0
## Size of a wisp's inner core, in pixels, before area multipliers.
@export var wisp_radius: float = 12.0
## How close an enemy's center must be to a wisp's center to be hurt, before area
## multipliers. It is drawn as the wisp's outer circle, so keep it larger than
## [member wisp_radius], by about half an enemy's size so touching its body counts.
@export var hit_radius: float = 26.0
@export var spin_degrees_per_second: float = 180.0
## Seconds before the same enemy can be hurt by the wisps again.
@export var hit_interval_seconds: float = 0.5

@export_group("Level Scaling")
## Fraction of the base spin speed added for each level above 1 (0.15 is +15% per level).
@export var spin_growth_per_level: float = 0.15


func is_continuous() -> bool:
	return true


func sync_continuous(spell: Spell, caster: Node2D, stats: PlayerStats) -> void:
	var ring: OrbitRing = _find_ring(spell)
	if ring == null:
		ring = ORBIT_RING_SCENE.instantiate()
		spell.add_child(ring)
	ring.configure(
			caster,
			stats,
			spell.data,
			orbit_radius,
			wisp_radius,
			hit_radius,
			spin_degrees_per_second,
			hit_interval_seconds
	)


func get_count_label() -> String:
	return "wisp"


func get_scaled(level: int) -> SpellBehavior:
	var scaled: SpellBehaviorOrbit = duplicate() as SpellBehaviorOrbit
	scaled.spin_degrees_per_second = spin_degrees_per_second * (
			1.0 + spin_growth_per_level * maxi(level - 1, 0)
	)
	return scaled


func describe_level_gain(_to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = []
	if spin_growth_per_level > 0.0:
		parts.append("+%d%% speed" % roundi(spin_growth_per_level * 100.0))
	return parts


func _find_ring(spell: Spell) -> OrbitRing:
	for child: Node in spell.get_children():
		if child is OrbitRing:
			return child
	return null

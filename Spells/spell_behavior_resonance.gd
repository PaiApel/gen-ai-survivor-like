class_name SpellBehaviorResonance
extends SpellBehaviorOrbit
## Wisps that also pulse: the Orbit behavior of Mana Wisps, plus the trait from
## Overflow. Every few seconds each wisp rings out a pulse from where it floats, so
## the rings appear offset around the caster. A pulse stays where it was made and
## hurts each enemy once as its edge passes. The pulses are not casts, so they never
## feed effects that listen for [signal GameEvents.spell_fired].

@export_group("Pulses")
## Seconds between the pulses each wisp rings out. The Cooldown stat shortens it.
@export var pulse_interval_seconds: float = 3.0
## Radius of each pulse in pixels, before area multipliers. Larger than the orbit
## radius, so the pulses overlap around the caster instead of ringing the wisps.
@export var pulse_radius: float = 130.0
## Seconds a pulse takes to grow to its full radius.
@export var pulse_expand_seconds: float = 0.5
## Fraction of the spell's damage that one pulse deals to each enemy it passes.
@export var pulse_damage_fraction: float = 1.0

@export_group("Pulse Level Scaling")
## Fraction of the base pulse radius added for each level above 1 (0.1 is +10% per level).
@export var pulse_radius_growth_per_level: float = 0.1


func sync_continuous(spell: Spell, caster: Node2D, stats: PlayerStats) -> void:
	super.sync_continuous(spell, caster, stats)
	# The ring exists now, whether the call above just made it or found it.
	var ring: OrbitRing = _find_ring(spell)
	ring.configure_pulses(
			pulse_interval_seconds,
			pulse_radius,
			pulse_expand_seconds,
			pulse_damage_fraction
	)


func get_scaled(level: int) -> SpellBehavior:
	# The parent duplicates this behavior, so the copy is a SpellBehaviorResonance.
	var scaled: SpellBehaviorResonance = super.get_scaled(level) as SpellBehaviorResonance
	scaled.pulse_radius = pulse_radius * (
			1.0 + pulse_radius_growth_per_level * maxi(level - 1, 0)
	)
	return scaled


func describe_level_gain(to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = super.describe_level_gain(to_level)
	if pulse_radius_growth_per_level > 0.0:
		parts.append("+%d%% pulse size" % roundi(pulse_radius_growth_per_level * 100.0))
	return parts

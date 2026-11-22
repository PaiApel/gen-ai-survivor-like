class_name SpellBehaviorRiftTear
extends SpellBehaviorSwing
## A cut that lingers: the Swing behavior of Rending Arc, plus the Lingers trait from
## Mana Spill. After the blade sweeps, the wedge stays where it was cut as a scar, and
## every enemy inside it takes damage on a steady tick until the scar fades. Scars
## stay where they were made, so standing in the middle of a swarm or circling it
## makes new ones across the old, and overlapping scars stack, as Spill pools do.

@export_group("Scar")
## Seconds the wedge lingers after the sweep.
@export var scar_seconds: float = 2.0
## Seconds between the scar's damage ticks.
@export var scar_tick_seconds: float = 0.5
## Fraction of the spell's damage that one scar tick deals. The cut itself deals the
## full damage, once per enemy.
@export var scar_damage_fraction: float = 0.2

@export_group("Scar Level Scaling")
## Seconds added to the scar's lifetime for each level above 1.
@export var scar_growth_seconds_per_level: float = 0.25


func get_scaled(level: int) -> SpellBehavior:
	# The parent duplicates this behavior, so the copy is a SpellBehaviorRiftTear.
	var scaled: SpellBehaviorRiftTear = super.get_scaled(level) as SpellBehaviorRiftTear
	scaled.scar_seconds = scar_seconds + scar_growth_seconds_per_level * maxi(level - 1, 0)
	return scaled


func describe_level_gain(to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = super.describe_level_gain(to_level)
	if scar_growth_seconds_per_level > 0.0:
		parts.append("+%.2fs scar" % scar_growth_seconds_per_level)
	return parts


func _on_swing_created(swing: SwingArc, data: SpellData, stats: PlayerStats) -> void:
	swing.setup_scar(
			scar_seconds,
			scar_tick_seconds,
			data.damage * scar_damage_fraction * stats.get_damage_multiplier()
	)

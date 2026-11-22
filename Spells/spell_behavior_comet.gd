class_name SpellBehaviorComet
extends SpellBehaviorProjectile
## A bolt with wisps circling it: the Projectile behavior of Arcane Bolt, plus the
## Bodies trait from Mana Wisps. Each bolt gets its own [OrbitRing], which follows the
## bolt and frees itself when the bolt is gone. The satellites hurt enemies the bolt
## passes near, so the bolt cuts a wider path than it hits directly.

const ORBIT_RING_SCENE: PackedScene = preload("res://Spells/orbit_ring.tscn")

@export_group("Satellites")
## How many wisps circle each bolt.
@export var satellite_count: int = 2
## Distance from the bolt to a wisp, in pixels, before area multipliers.
@export var satellite_orbit_radius: float = 38.0
## Size of a wisp's inner core, in pixels, before area multipliers.
@export var satellite_wisp_radius: float = 6.0
## How close an enemy's center must be to a wisp's center to be hurt, before area
## multipliers. Keep it larger than [member satellite_wisp_radius].
@export var satellite_hit_radius: float = 16.0
## A bolt only lives a couple of seconds, so the wisps spin fast.
@export var satellite_spin_degrees_per_second: float = 540.0
## Seconds before the same enemy can be hurt by one bolt's wisps again.
@export var satellite_hit_interval_seconds: float = 0.5
## Fraction of the spell's damage that a wisp deals on a hit. The bolt itself deals
## the full damage.
@export var satellite_damage_fraction: float = 0.5

@export_group("Satellite Level Scaling")
## Levels that add one more wisp to each bolt, for example [4].
@export var bonus_satellite_levels: PackedInt32Array = [4]


func get_scaled(level: int) -> SpellBehavior:
	# The parent duplicates this behavior, so the copy is a SpellBehaviorComet.
	var scaled: SpellBehaviorComet = super.get_scaled(level) as SpellBehaviorComet
	scaled.satellite_count = (
			satellite_count + SpellData.count_levels_up_to(bonus_satellite_levels, level)
	)
	return scaled


func describe_level_gain(to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = super.describe_level_gain(to_level)
	if bonus_satellite_levels.has(to_level):
		parts.append("+1 satellite")
	return parts


func _on_projectile_spawned(
		projectile: Projectile, data: SpellData, stats: PlayerStats
) -> void:
	# The ring reads damage, wisp count, color and area from a SpellData. The bolt's
	# own SpellData has the bolt's count and full damage, so the ring gets a copy with
	# the satellites' values instead.
	var satellite_data: SpellData = data.duplicate() as SpellData
	satellite_data.count = satellite_count
	satellite_data.damage = data.damage * satellite_damage_fraction
	var ring: OrbitRing = ORBIT_RING_SCENE.instantiate()
	# In the container beside the bolt, not under it: a child would inherit the bolt's
	# scale and tint, applying the area multiplier and the color twice.
	projectile.get_parent().add_child(ring)
	ring.configure(
			projectile,
			stats,
			satellite_data,
			satellite_orbit_radius,
			satellite_wisp_radius,
			satellite_hit_radius,
			satellite_spin_degrees_per_second,
			satellite_hit_interval_seconds
	)

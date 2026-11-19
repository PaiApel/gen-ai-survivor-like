class_name SpellData
extends Resource
## Stats and behavior of one spell. A new spell is a new .tres of this resource.
## The stats here are the level 1 values. [method get_scaled] gives the stats of a higher level.

## Lowest a spell's cooldown can fall to through levels, as a fraction of its base cooldown.
const MIN_LEVEL_COOLDOWN_FRACTION: float = 0.25

@export var display_name: String = ""
@export_multiline var description: String = ""
## What the spell does when it fires. Pick a SpellBehavior resource here.
@export var behavior: SpellBehavior
@export var damage: float = 10.0
## Seconds between shots.
@export var cooldown: float = 1.0
@export var projectile_count: int = 1
## Size multiplier for what the spell spawns.
@export var area: float = 1.0
@export var projectile_speed: float = 400.0
## How many enemies a projectile passes through before disappearing.
## Projectiles only. 0 means it disappears on the first hit.
@export var pierce: int = 0
@export var max_level: int = 5
## Placeholder tint until spells get real art.
@export var color: Color = Color.WHITE

@export_group("Level Scaling")
## Fraction of the base damage added for each level above 1 (0.2 is +20% per level).
@export var damage_growth_per_level: float = 0.2
## Fraction cut from the base cooldown for each level above 1 (0.05 is 5% per level).
@export var cooldown_reduction_per_level: float = 0.05
## Levels that add one more projectile (or orb), for example [3, 5].
@export var bonus_count_levels: PackedInt32Array = []


## Returns a copy of this spell with the stats of [param level]. This resource is
## never changed itself: it is shared and cached, so changing it would carry a
## spell's level over into the next run. The copy shares the same behavior resource,
## which is safe because behaviors keep no state.
func get_scaled(level: int) -> SpellData:
	var scaled: SpellData = duplicate() as SpellData
	var levels_gained: int = maxi(level - 1, 0)
	scaled.damage = damage * (1.0 + damage_growth_per_level * levels_gained)
	scaled.cooldown = cooldown * maxf(
			1.0 - cooldown_reduction_per_level * levels_gained,
			MIN_LEVEL_COOLDOWN_FRACTION
	)
	scaled.projectile_count = projectile_count + _count_bonus_levels_up_to(level)
	return scaled


func _count_bonus_levels_up_to(level: int) -> int:
	var count: int = 0
	for bonus_level: int in bonus_count_levels:
		if bonus_level <= level:
			count += 1
	return count

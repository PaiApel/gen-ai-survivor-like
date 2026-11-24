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
## How many projectiles, wisps or other units one cast makes.
@export var count: int = 1
## Size multiplier for what the spell spawns.
@export var area: float = 1.0
@export var max_level: int = 5
## Placeholder tint until spells get real art.
@export var color: Color = Color.WHITE
## Shown in the HUD spell strip. The name is shown while this is null.
@export var icon: Texture2D

@export_group("Level Scaling")
## Fraction of the base damage added for each level above 1 (0.2 is +20% per level).
@export var damage_growth_per_level: float = 0.2
## Fraction cut from the base cooldown for each level above 1 (0.05 is 5% per level).
@export var cooldown_reduction_per_level: float = 0.05
## Levels that add one more to [member count], for example [3, 5].
@export var bonus_count_levels: PackedInt32Array = []


## How many of [param levels] are at or below [param level]. Used for the "levels that
## add one" lists, here and on behaviors.
static func count_levels_up_to(levels: PackedInt32Array, level: int) -> int:
	var matched: int = 0
	for bonus_level: int in levels:
		if bonus_level <= level:
			matched += 1
	return matched


## Returns a copy of this spell with the stats of [param level]. This resource is
## never changed itself: it is shared and cached, so changing it would carry a
## spell's level over into the next run. The behavior's own stats are scaled by
## [method SpellBehavior.get_scaled], so the copy gets its own behavior and the
## one in the .tres stays at level 1.
func get_scaled(level: int) -> SpellData:
	var scaled: SpellData = duplicate() as SpellData
	var levels_gained: int = maxi(level - 1, 0)
	scaled.damage = damage * (1.0 + damage_growth_per_level * levels_gained)
	scaled.cooldown = cooldown * maxf(
			1.0 - cooldown_reduction_per_level * levels_gained,
			MIN_LEVEL_COOLDOWN_FRACTION
	)
	scaled.count = count + count_levels_up_to(bonus_count_levels, level)
	if behavior != null:
		scaled.behavior = behavior.get_scaled(level)
	return scaled

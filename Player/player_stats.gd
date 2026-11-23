class_name PlayerStats
extends Node
## The player's tunable stats. Level-up cards and effects change them through
## [method add_to_stat], so other systems read stats from here instead of keeping copies.
## Bonuses are stored additively and read back as multipliers, so a temporary
## effect can add a bonus and later remove it by adding the negative amount.

## Emitted after [method add_to_stat]. [param amount] is the change just applied.
signal stat_changed(stat: Stat, amount: float)

enum Stat { MAX_HEALTH, MOVE_SPEED, PICKUP_RANGE, HEALTH_REGEN, DAMAGE, COOLDOWN, AREA }

## Lowest the cooldown multiplier can reach, so stacked cooldown cards never hit zero.
const MIN_COOLDOWN_MULTIPLIER: float = 0.25

## How close the player must be for shards to start flying to them, in pixels.
@export var pickup_range: float = 120.0
## Fraction of max health restored per second, so 0.01 is 1%. A fraction, not a
## flat amount, so a max health card also makes every regen card heal more.
@export var health_regen: float = 0.0

var _move_speed_bonus: float = 0.0
var _damage_bonus: float = 0.0
var _cooldown_reduction: float = 0.0
var _area_bonus: float = 0.0


## Changes [param stat] by [param amount]. Bonus stats take fractions (0.15 is 15%).
## For [constant Stat.COOLDOWN] a positive amount shortens cooldowns.
func add_to_stat(stat: Stat, amount: float) -> void:
	match stat:
		Stat.MAX_HEALTH:
			# Max health lives in HealthComponent, so only listeners of
			# stat_changed apply it. Nothing to store here.
			pass
		Stat.MOVE_SPEED:
			_move_speed_bonus += amount
		Stat.PICKUP_RANGE:
			pickup_range += amount
		Stat.HEALTH_REGEN:
			health_regen += amount
		Stat.DAMAGE:
			_damage_bonus += amount
		Stat.COOLDOWN:
			_cooldown_reduction += amount
		Stat.AREA:
			_area_bonus += amount
	stat_changed.emit(stat, amount)


func get_move_speed_multiplier() -> float:
	return 1.0 + _move_speed_bonus


## Applies to every spell's damage.
func get_damage_multiplier() -> float:
	return 1.0 + _damage_bonus


## Multiplies every spell's cooldown, so lower is faster. Never below [constant MIN_COOLDOWN_MULTIPLIER].
func get_cooldown_multiplier() -> float:
	# The floor is applied when read, not when stored, so a temporary effect
	# that adds and later removes a bonus never leaves drift behind.
	return maxf(1.0 - _cooldown_reduction, MIN_COOLDOWN_MULTIPLIER)


## Applies to the size of everything a spell spawns.
func get_area_multiplier() -> float:
	return 1.0 + _area_bonus

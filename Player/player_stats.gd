class_name PlayerStats
extends Node
## The player's tunable stats. Level-up cards change these values, so other
## systems read them from here instead of keeping their own copies.
## Only pickup range exists so far. The rest arrive with the level-up cards.

## How close the player must be for shards to start flying to them, in pixels.
@export var pickup_range: float = 120.0

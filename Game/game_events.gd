extends Node
## Global signal bus for gameplay events. Systems emit here and listen here, so
## shards, effects and UI never need references to the player, enemies or each other.

## An enemy died at [param death_position]. [param data] holds its stats.
signal enemy_killed(death_position: Vector2, data: EnemyData)
## The player picked up a shard worth [param xp_value] XP.
signal shard_collected(xp_value: int)

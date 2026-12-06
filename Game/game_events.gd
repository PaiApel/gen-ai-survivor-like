extends Node
## Global signal bus for gameplay events. Systems emit here and listen here, so
## shards, effects and UI never need references to the player, enemies or each other.

## An enemy died at [param death_position]. [param data] holds its stats.
signal enemy_killed(death_position: Vector2, data: EnemyData)
## The player picked up a shard worth [param xp_value] XP.
signal shard_collected(xp_value: int)
## The player reached [param new_level]. Emitted once per level, so a big pickup
## that grants several levels emits it several times.
signal player_leveled_up(new_level: int)
## The player took a hit worth [param amount] damage.
signal player_damaged(amount: float)
## The player's health ran out.
signal player_died
## [param spell] just fired on its own cooldown. Casts that found nothing to do
## (a projectile spell with no target) and extra casts made by effects do not
## emit this, so an effect that listens to it can't trigger itself.
signal spell_fired(spell: Spell)
## Two held spells were fused into [param result], which replaces both.
signal spell_fused(result: SpellData)
## The run clock ran out with the player still alive.
signal run_won

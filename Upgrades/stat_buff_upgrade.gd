class_name StatBuffUpgrade
extends UpgradeData
## A card that raises one player stat by a fixed amount. Stat buffs can be taken
## repeatedly, so they are always available. A new one is a new .tres of this resource.

@export var stat: PlayerStats.Stat = PlayerStats.Stat.MAX_HEALTH
## Added to the stat. Bonus stats take fractions (0.15 is 15%). For cooldown a
## positive amount shortens cooldowns.
@export var amount: float = 0.0


func apply(player: Player) -> void:
	player.stats.add_to_stat(stat, amount)

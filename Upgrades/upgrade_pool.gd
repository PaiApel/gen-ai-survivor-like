class_name UpgradePool
extends Node
## Holds every card the game can offer and draws the ones shown at a level-up.
## Add a new card by creating its .tres and dragging it into [member upgrades].

@export var upgrades: Array[UpgradeData] = []
## How many different cards a level-up offers.
@export var cards_per_level_up: int = 3


## Returns up to [member cards_per_level_up] different cards that are available
## to [param player]. Returns fewer when fewer qualify, and none if nothing does.
func draw(player: Player) -> Array[UpgradeData]:
	var candidates: Array[UpgradeData] = []
	for upgrade: UpgradeData in upgrades:
		if upgrade.is_available(player):
			candidates.append(upgrade)
	candidates.shuffle()
	var offers: Array[UpgradeData] = []
	for i: int in mini(cards_per_level_up, candidates.size()):
		offers.append(candidates[i])
	return offers

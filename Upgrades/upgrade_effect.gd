class_name UpgradeEffect
extends Node
## Base for a unique effect. When its card is picked, the card creates one of
## these under the player. The effect listens to [GameEvents] in [method _ready]
## and reaches the player through [member player]. Because it is a child of the
## player, it and its connections disappear with the player on a restart.

## The player this effect belongs to. Set by [method setup] before [method _ready].
var player: Player
## The card that created this effect. The card uses it to tell whether it was taken.
var upgrade: UpgradeData


## Call before adding the effect to the tree.
func setup(new_player: Player, source_upgrade: UpgradeData) -> void:
	player = new_player
	upgrade = source_upgrade

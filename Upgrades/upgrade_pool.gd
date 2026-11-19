class_name UpgradePool
extends Node
## Holds every card the game can offer and draws the ones shown at a level-up.
## Add a fixed card (stat buff, unique effect) by creating its .tres and dragging
## it into [member upgrades]. Spell cards are not listed: they are built on every
## draw from what the player holds and from [member spells].

@export var upgrades: Array[UpgradeData] = []
## Base spells that can be offered as "new spell" cards. Add a spell here once its
## .tres exists. The starting spell and fused spells don't belong here.
@export var spells: Array[SpellData] = []
## How many different cards a level-up offers.
@export var cards_per_level_up: int = 3


## Returns up to [member cards_per_level_up] different cards that are available
## to [param player]. Returns fewer when fewer qualify, and none if nothing does.
func draw(player: Player) -> Array[UpgradeData]:
	var all_cards: Array[UpgradeData] = []
	all_cards.append_array(upgrades)
	all_cards.append_array(_build_spell_cards(player))
	var candidates: Array[UpgradeData] = []
	for card: UpgradeData in all_cards:
		if card.is_available(player):
			candidates.append(card)
	candidates.shuffle()
	var offers: Array[UpgradeData] = []
	for i: int in mini(cards_per_level_up, candidates.size()):
		offers.append(candidates[i])
	return offers


## Spell cards depend on what the player holds, so they are rebuilt on every draw:
## a level-up card for each held spell and a new-spell card for each spell on offer.
## The cards' own availability checks drop the ones that don't apply.
func _build_spell_cards(player: Player) -> Array[UpgradeData]:
	var cards: Array[UpgradeData] = []
	for spell: Spell in player.spell_holder.get_spells():
		cards.append(SpellLevelUpgrade.create(spell))
	for spell_data: SpellData in spells:
		cards.append(NewSpellUpgrade.create(spell_data))
	return cards

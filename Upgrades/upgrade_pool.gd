class_name UpgradePool
extends Node
## Holds every card the game can offer and draws the ones shown at a level-up.
## Add a fixed card (stat buff, unique effect) by creating its .tres and dragging
## it into [member upgrades]. Spell cards are not listed: they are built on every
## draw from what the player holds and from [member spells].

@export var upgrades: Array[UpgradeData] = []
## Base spells that can be offered as "new spell" cards. Add a spell here once its
## .tres exists. The starting spell belongs here too, so it can be offered again once
## fused away (its card stays unavailable while it is held). Fused spells don't belong
## here, since they only come from fusing.
@export var spells: Array[SpellData] = []
## Every pair of spells that can fuse. A Fuse card is built for each one.
@export var fusion_recipes: Array[FusionRecipe] = []
## Level both spells of a pair must have reached before its Fuse card is offered.
## Lower it to reach fusion quickly when testing.
@export var fusion_min_level: int = 3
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
## a level-up card for each held spell, a new-spell card for each spell on offer and
## a Fuse card for each recipe. The cards' own availability checks drop the ones that
## don't apply.
func _build_spell_cards(player: Player) -> Array[UpgradeData]:
	var cards: Array[UpgradeData] = []
	for spell: Spell in player.spell_holder.get_spells():
		cards.append(SpellLevelUpgrade.create(spell, _get_fusion_hint(spell.base_data)))
	for spell_data: SpellData in spells:
		cards.append(NewSpellUpgrade.create(spell_data, _get_fusion_hint(spell_data)))
	for recipe: FusionRecipe in fusion_recipes:
		cards.append(FuseUpgrade.create(recipe, fusion_min_level))
	return cards


## "Can fuse with X, Y" for [param data], or an empty string if no recipe uses it.
func _get_fusion_hint(data: SpellData) -> String:
	var partner_names: PackedStringArray = []
	for recipe: FusionRecipe in fusion_recipes:
		var partner: SpellData = recipe.get_partner(data)
		if partner != null:
			partner_names.append(partner.display_name)
	var hint: String = ""
	if not partner_names.is_empty():
		hint = "Can fuse with %s (both at level %d)" % [
				", ".join(partner_names), fusion_min_level
		]
	return hint

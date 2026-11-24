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
## Draw weight of the Level Up card of a held spell. Weights work as on
## [member UpgradeData.draw_weight]; spell cards are built at draw time, so theirs
## are set here instead of on a .tres.
@export var spell_level_weight: float = 3.0
## Draw weight of a New Spell card.
@export var new_spell_weight: float = 3.0
## Draw weight of a Fuse card. High, so a fusion the player has earned is very
## likely to be seen, though not guaranteed.
@export var fuse_weight: float = 15.0


## Returns up to [member cards_per_level_up] different cards that are available
## to [param player], picked by [member UpgradeData.draw_weight]. Returns fewer when
## fewer qualify, and none if nothing does.
func draw(player: Player) -> Array[UpgradeData]:
	var all_cards: Array[UpgradeData] = []
	all_cards.append_array(upgrades)
	all_cards.append_array(_build_spell_cards(player))
	var candidates: Array[UpgradeData] = []
	for card: UpgradeData in all_cards:
		if card.draw_weight > 0.0 and card.is_available(player):
			candidates.append(card)
	var offers: Array[UpgradeData] = []
	for i: int in mini(cards_per_level_up, candidates.size()):
		var picked: UpgradeData = _pick_weighted(candidates)
		offers.append(picked)
		candidates.erase(picked)
	return offers


## Every recipe the player could fuse right now: both inputs held at
## [member fusion_min_level] and the result not held. It reuses [FuseUpgrade]'s own
## availability rule, so that rule lives in one place.
func get_ready_fusions(player: Player) -> Array[FusionRecipe]:
	var ready: Array[FusionRecipe] = []
	for recipe: FusionRecipe in fusion_recipes:
		if FuseUpgrade.create(recipe, fusion_min_level).is_available(player):
			ready.append(recipe)
	return ready


## Picks one of [param candidates], each in proportion to its draw weight.
func _pick_weighted(candidates: Array[UpgradeData]) -> UpgradeData:
	var total_weight: float = 0.0
	for card: UpgradeData in candidates:
		total_weight += card.draw_weight
	var roll: float = randf() * total_weight
	for card: UpgradeData in candidates:
		roll -= card.draw_weight
		if roll < 0.0:
			return card
	# Only reached through float rounding at the very top of the range.
	return candidates[candidates.size() - 1]


## Spell cards depend on what the player holds, so they are rebuilt on every draw:
## a level-up card for each held spell, a new-spell card for each spell on offer and
## a Fuse card for each recipe. The cards' own availability checks drop the ones that
## don't apply.
func _build_spell_cards(player: Player) -> Array[UpgradeData]:
	var cards: Array[UpgradeData] = []
	for spell: Spell in player.spell_holder.get_spells():
		var level_card: SpellLevelUpgrade = SpellLevelUpgrade.create(
				spell, _get_fusion_hint(spell.base_data)
		)
		level_card.draw_weight = spell_level_weight
		cards.append(level_card)
	for spell_data: SpellData in spells:
		var new_card: NewSpellUpgrade = NewSpellUpgrade.create(
				spell_data, _get_fusion_hint(spell_data)
		)
		new_card.draw_weight = new_spell_weight
		cards.append(new_card)
	for recipe: FusionRecipe in fusion_recipes:
		var fuse_card: FuseUpgrade = FuseUpgrade.create(recipe, fusion_min_level)
		fuse_card.draw_weight = fuse_weight
		cards.append(fuse_card)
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

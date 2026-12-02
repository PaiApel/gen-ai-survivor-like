class_name NewSpellUpgrade
extends UpgradeData
## A card that gives the player a spell they don't have yet. The pool builds it at
## draw time with [method create] from each spell in its list.

## The spell this card adds.
var spell_data: SpellData


## Builds the card for [param data]. [param fusion_hint], if given, is added to the
## card's text.
static func create(data: SpellData, fusion_hint: String = "") -> NewSpellUpgrade:
	var card: NewSpellUpgrade = NewSpellUpgrade.new()
	card.spell_data = data
	card.icon = data.icon
	card.display_name = "New spell: %s" % data.display_name
	card.description = data.description
	if not fusion_hint.is_empty():
		card.description += "\n%s" % fusion_hint
	return card


## Only offered while there is a free slot and the player doesn't hold the spell.
func is_available(player: Player) -> bool:
	return player.spell_holder.has_free_slot() and not player.spell_holder.has_spell(spell_data)


func apply(player: Player) -> void:
	player.spell_holder.add_spell(spell_data)

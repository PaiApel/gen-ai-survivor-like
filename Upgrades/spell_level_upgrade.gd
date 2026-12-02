class_name SpellLevelUpgrade
extends UpgradeData
## A card that raises a held spell by one level. The pool builds it at draw time
## for each held spell with [method create], because its text shows the spell's
## current level and what the next one gives.

## The spell this card levels up. Looked up in the player's holder when applied.
var spell_data: SpellData


## Builds the card for [param spell], with text for its next level. [param fusion_hint],
## if given, is added to the card's text.
static func create(spell: Spell, fusion_hint: String = "") -> SpellLevelUpgrade:
	var card: SpellLevelUpgrade = SpellLevelUpgrade.new()
	card.spell_data = spell.base_data
	card.icon = spell.base_data.icon
	var next_level: int = spell.level + 1
	card.display_name = "Upgrade %s" % spell.base_data.display_name
	card.description = "Level %d to %d\n%s" % [
			spell.level, next_level, _describe_gain(spell.base_data, next_level)
	]
	if not fusion_hint.is_empty():
		card.description += "\n%s" % fusion_hint
	return card


static func _describe_gain(data: SpellData, to_level: int) -> String:
	var parts: PackedStringArray = []
	if data.damage_growth_per_level > 0.0:
		parts.append("+%d%% damage" % roundi(data.damage_growth_per_level * 100.0))
	if data.cooldown_reduction_per_level > 0.0:
		parts.append("-%d%% cooldown" % roundi(data.cooldown_reduction_per_level * 100.0))
	if data.bonus_count_levels.has(to_level):
		parts.append("+1 %s" % data.behavior.get_count_label())
	parts.append_array(data.behavior.describe_level_gain(to_level))
	return ", ".join(parts)


func is_available(player: Player) -> bool:
	var spell: Spell = player.spell_holder.get_spell(spell_data)
	return spell != null and spell.can_level_up()


func apply(player: Player) -> void:
	var spell: Spell = player.spell_holder.get_spell(spell_data)
	if spell == null:
		push_error("Player does not hold '%s'." % spell_data.display_name)
		return
	spell.level_up()

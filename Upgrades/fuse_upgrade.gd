class_name FuseUpgrade
extends UpgradeData
## A card that fuses two held spells into one. The pool builds it at draw time with
## [method create] for each recipe, because it is only offered while the player holds
## both inputs at the minimum level, and its text names the spells involved.

## The recipe this card fuses.
var recipe: FusionRecipe
## Level both input spells must have reached.
var min_level: int = 3


## Builds the card for [param fusion_recipe]. [param min_spell_level] is the level
## both inputs need, so it comes from one tunable value on [UpgradePool].
static func create(fusion_recipe: FusionRecipe, min_spell_level: int) -> FuseUpgrade:
	var card: FuseUpgrade = FuseUpgrade.new()
	card.recipe = fusion_recipe
	card.min_level = min_spell_level
	card.icon = fusion_recipe.result.icon
	card.display_name = "Fuse: %s" % fusion_recipe.result.display_name
	card.description = "%s + %s\n%s" % [
			fusion_recipe.spell_a.display_name,
			fusion_recipe.spell_b.display_name,
			fusion_recipe.result.description,
	]
	return card


## Only offered while both inputs are held at the minimum level, and the player
## doesn't already hold the result (spells are unique).
func is_available(player: Player) -> bool:
	var holder: SpellHolder = player.spell_holder
	var spell_a: Spell = holder.get_spell(recipe.spell_a)
	var spell_b: Spell = holder.get_spell(recipe.spell_b)
	return (
			spell_a != null
			and spell_b != null
			and spell_a.level >= min_level
			and spell_b.level >= min_level
			and not holder.has_spell(recipe.result)
	)


func apply(player: Player) -> void:
	player.spell_holder.fuse(recipe)

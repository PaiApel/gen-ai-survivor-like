class_name FusionRecipe
extends Resource
## Two spells that fuse into a third. Recipes are listed on [UpgradePool], not on
## [SpellData], because a spell listing its recipes while each recipe points back at
## the spell would be a resource reference loop. The order of the two inputs doesn't
## matter.

@export var spell_a: SpellData
@export var spell_b: SpellData
## The fused spell. It is a normal [SpellData], and is never an input of a recipe.
@export var result: SpellData


## Whether [param data] is one of the two input spells.
func has_input(data: SpellData) -> bool:
	return data == spell_a or data == spell_b


## The other input spell, or null if [param data] is not an input of this recipe.
func get_partner(data: SpellData) -> SpellData:
	var partner: SpellData = null
	if data == spell_a:
		partner = spell_b
	elif data == spell_b:
		partner = spell_a
	return partner

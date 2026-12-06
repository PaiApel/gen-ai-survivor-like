class_name SpellHolder
extends Node
## Owns the caster's spell slots and creates a [Spell] for each occupied slot.
## Must be a child of the Node2D that casts (the player).

## Emitted when a spell is added or removed, and when a held spell levels up, so
## displays (the HUD spell strip) refresh only when something changed.
signal spells_changed

@export var max_slots: int = 3
@export var starting_spell: SpellData
## Supplies the damage, cooldown and area multipliers every spell here uses.
@export var stats: PlayerStats

var _spells: Array[Spell] = []

@onready var _caster: Node2D = get_parent() as Node2D


func _ready() -> void:
	assert(_caster != null, "SpellHolder must be a child of a Node2D.")
	assert(stats != null, "SpellHolder needs a PlayerStats assigned.")
	if starting_spell == null:
		push_warning("SpellHolder has no starting spell.")
	else:
		add_spell(starting_spell)


## Puts [param data] in a free slot. Returns false if every slot is taken.
func add_spell(data: SpellData) -> bool:
	if not has_free_slot():
		push_warning("SpellHolder is full. '%s' was not added." % data.display_name)
		return false
	var spell: Spell = Spell.new()
	spell.setup(data, _caster, stats)
	add_child(spell)
	_spells.append(spell)
	# Passing emit as the callable forwards the spell's level-up as a holder change.
	spell.leveled_up.connect(spells_changed.emit)
	spells_changed.emit()
	return true


## Replaces the two input spells of [param recipe] with its result, which starts at
## level 1. Returns false and changes nothing if an input isn't held or the result
## already is. The minimum level is checked by the card ([FuseUpgrade]), not here.
func fuse(recipe: FusionRecipe) -> bool:
	var spell_a: Spell = get_spell(recipe.spell_a)
	var spell_b: Spell = get_spell(recipe.spell_b)
	if spell_a == null or spell_b == null:
		push_error("Can't fuse '%s': an input spell isn't held." % recipe.result.display_name)
		return false
	if has_spell(recipe.result):
		push_error("Can't fuse '%s': it is already held." % recipe.result.display_name)
		return false
	_remove_spell(spell_a)
	_remove_spell(spell_b)
	var was_added: bool = add_spell(recipe.result)
	if was_added:
		GameEvents.spell_fused.emit(recipe.result)
	return was_added


## Every spell currently held, one per occupied slot.
func get_spells() -> Array[Spell]:
	return _spells.duplicate()


## Returns the held spell made from [param base_data], or null if there is none.
func get_spell(base_data: SpellData) -> Spell:
	for spell: Spell in _spells:
		if spell.base_data == base_data:
			return spell
	return null


func has_spell(base_data: SpellData) -> bool:
	return get_spell(base_data) != null


func has_free_slot() -> bool:
	return _spells.size() < max_slots


## Shortens the wait for every spell's next cast by [param seconds].
func reduce_cooldowns(seconds: float) -> void:
	for spell: Spell in _spells:
		spell.reduce_cooldown(seconds)


func _remove_spell(spell: Spell) -> void:
	_spells.erase(spell)
	# Taken out of the tree now, not only queued for freeing, so a continuous spell's
	# nodes (the wisp ring) stop hurting enemies this frame.
	remove_child(spell)
	spell.queue_free()
	spells_changed.emit()

class_name SpellHolder
extends Node
## Owns the caster's spell slots and creates a [Spell] for each occupied slot.
## Must be a child of the Node2D that casts (the player).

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
	return true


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

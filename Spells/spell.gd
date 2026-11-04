class_name Spell
extends Node
## Runs one spell: counts down its cooldown, then triggers its behavior.
## Created at runtime by [SpellHolder], one per occupied slot.

var data: SpellData

var _caster: Node2D
var _cooldown_remaining: float = 0.0


func _process(delta: float) -> void:
	_cooldown_remaining -= delta
	if _cooldown_remaining <= 0.0:
		data.behavior.fire(data, _caster)
		# Adding (not resetting) keeps the firing rhythm steady across frames.
		_cooldown_remaining += data.cooldown


## Call before adding the spell to the tree.
func setup(spell_data: SpellData, caster: Node2D) -> void:
	data = spell_data
	_caster = caster
	_cooldown_remaining = data.cooldown
	if data.behavior == null:
		push_error("Spell '%s' has no behavior assigned." % data.display_name)
		set_process(false)

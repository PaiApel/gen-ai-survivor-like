class_name Spell
extends Node
## Runs one spell: counts down its cooldown, then triggers its behavior. A continuous
## behavior (Orbit) has no casts, so it has no cooldown: the spell builds it once when
## created and updates it on each level-up.
## Created at runtime by [SpellHolder], one per occupied slot. The level lives
## here, not on the shared [SpellData] resource, so it resets with every run.

## Emitted after the spell gains a level, once [member data] has been rebuilt.
signal leveled_up

## The spell with the stats of its current level. Behaviors read this.
var data: SpellData
## The .tres this spell was made from. Never changed.
var base_data: SpellData
var level: int = 1

var _caster: Node2D
var _stats: PlayerStats
var _cooldown_remaining: float = 0.0


func _ready() -> void:
	if _is_continuous():
		set_process(false)
		data.behavior.sync_continuous(self, _caster, _stats)


func _process(delta: float) -> void:
	_cooldown_remaining -= delta
	if _cooldown_remaining <= 0.0:
		var did_fire: bool = data.behavior.fire(data, _caster, _stats)
		if did_fire:
			# Adding (not resetting) keeps the firing rhythm steady across frames.
			_cooldown_remaining += data.cooldown * _stats.get_cooldown_multiplier()
			GameEvents.spell_fired.emit(self)
		else:
			# Nothing to do yet (no target in reach). Stay ready and try again next
			# frame, without piling up negative time that would cause a burst later.
			_cooldown_remaining = 0.0


## Call before adding the spell to the tree.
func setup(spell_data: SpellData, caster: Node2D, stats: PlayerStats) -> void:
	base_data = spell_data
	data = base_data.get_scaled(level)
	_caster = caster
	_stats = stats
	_cooldown_remaining = data.cooldown * _stats.get_cooldown_multiplier()
	if data.behavior == null:
		push_error("Spell '%s' has no behavior assigned." % data.display_name)
		set_process(false)


## Whether the spell has a level left to gain.
func can_level_up() -> bool:
	return level < base_data.max_level


## Raises the level by one and rebuilds [member data] with the new stats. The
## running cooldown is kept, so a level-up never delays or skips a cast. The new
## cooldown applies from the next cast on.
func level_up() -> void:
	if not can_level_up():
		push_warning("Spell '%s' is already at its max level." % base_data.display_name)
		return
	level += 1
	data = base_data.get_scaled(level)
	if _is_continuous():
		data.behavior.sync_continuous(self, _caster, _stats)
	leveled_up.emit()


## Shortens the wait for the next cast by [param seconds]. It can make the spell
## ready, but never banks extra time beyond that.
func reduce_cooldown(seconds: float) -> void:
	_cooldown_remaining = maxf(_cooldown_remaining - seconds, 0.0)


## Casts once more without touching the cooldown. It emits no [signal GameEvents.spell_fired],
## so effects that listen for casts (Echo) can't trigger themselves with it.
func repeat_cast() -> void:
	data.behavior.fire(data, _caster, _stats)


func _is_continuous() -> bool:
	return data.behavior != null and data.behavior.is_continuous()

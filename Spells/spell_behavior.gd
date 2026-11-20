class_name SpellBehavior
extends Resource
## Base class for what a spell does when it fires. Each behavior (Projectile,
## Swing, Orbit, Pulse, Zone) is a small subclass that overrides [method fire], or,
## for a behavior with no casts, [method is_continuous] and [method sync_continuous].


## Called by a Spell each time its cooldown finishes. [param stats] carries the
## caster's damage and area multipliers. Subclasses override this. Returns true if
## the cast really happened (it found a target and spawned its effect), and false
## if it did nothing, so effects that listen for casts don't count empty ones.
func fire(_data: SpellData, _caster: Node2D, _stats: PlayerStats) -> bool:
	push_warning("%s does not override fire()." % get_script().resource_path)
	return false


## True for a behavior that has no casts and no cooldown, like Orbit's wisps. It builds
## what it needs once, when the spell is created, and updates it on each level-up
## through [method sync_continuous]. Its spell never emits [signal GameEvents.spell_fired].
func is_continuous() -> bool:
	return false


## Called by a Spell with a continuous behavior, when the spell is created and after
## each level-up. [param spell] is the node to keep the behavior's lasting nodes under,
## so they are freed with the spell, and [member Spell.data] has the current level's
## stats. Subclasses that are continuous override this.
func sync_continuous(_spell: Spell, _caster: Node2D, _stats: PlayerStats) -> void:
	push_warning("%s does not override sync_continuous()." % get_script().resource_path)


## What one unit of [member SpellData.count] is called on level-up cards, for example
## "projectile" or "wisp". Behaviors whose count can grow override this.
func get_count_label() -> String:
	return "cast"


## Returns a copy of this behavior with its own stats at [param level]. Subclasses
## that have stats which grow with level override this, usually with [method Resource.duplicate]
## and then adjusting the copy. Only called on the level 1 behavior from the spell's
## .tres, never on a copy, so growth never compounds. Behaviors with nothing that
## grows can keep this default, which returns the behavior itself.
func get_scaled(_level: int) -> SpellBehavior:
	return self


## Level-up card text for what reaching [param to_level] adds to this behavior's own
## stats, for example ["+1 pierce"]. Damage, cooldown and count are described by the
## card itself. Override together with [method get_scaled].
func describe_level_gain(_to_level: int) -> PackedStringArray:
	return PackedStringArray()


## The enemy closest to [param origin], or null if there are none. Shared by every
## behavior that aims or places something at the nearest enemy.
func _find_nearest_enemy(origin: Vector2, tree: SceneTree) -> Node2D:
	var nearest: Node2D = null
	var nearest_distance_squared: float = INF
	for enemy: Node2D in tree.get_nodes_in_group("enemy"):
		var distance_squared: float = origin.distance_squared_to(enemy.global_position)
		if distance_squared < nearest_distance_squared:
			nearest = enemy
			nearest_distance_squared = distance_squared
	return nearest

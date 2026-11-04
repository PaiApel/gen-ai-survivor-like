class_name SpellBehavior
extends Resource
## Base class for what a spell does when it fires. Each behavior (Projectile,
## Swing, Orbit, Pulse, Zone) is a small subclass that overrides [method fire].


## Called by a Spell each time its cooldown finishes. Subclasses override this.
func fire(_data: SpellData, _caster: Node2D) -> void:
	push_warning("%s does not override fire()." % get_script().resource_path)

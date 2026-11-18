class_name EchoEffect
extends UpgradeEffect
## Every Nth cast, across all the player's spells, repeats once for free, a
## moment later so it reads as a separate cast. The repeat doesn't announce
## itself as a cast, so it can't count toward the next echo.

@export var casts_per_echo: int = 5
## Wait before the repeat, so it doesn't overlap the original cast.
@export var echo_delay_seconds: float = 0.25

var _cast_count: int = 0


func _ready() -> void:
	GameEvents.spell_fired.connect(_on_spell_fired)


func _on_spell_fired(spell: Spell) -> void:
	_cast_count += 1
	if _cast_count >= casts_per_echo:
		_cast_count = 0
		# Not process_always, so a level-up pause holds the echo instead of firing it.
		get_tree().create_timer(echo_delay_seconds, false).timeout.connect(spell.repeat_cast)

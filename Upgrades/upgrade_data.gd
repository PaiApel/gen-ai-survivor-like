class_name UpgradeData
extends Resource
## Base class for a level-up card. Each kind of card (stat buff now, unique
## effect, new spell and fuse later) is a small subclass that overrides
## [method apply], and [method is_available] when it has rules for being offered.

@export var display_name: String = ""
@export_multiline var description: String = ""
## Shown next to the name where a card is listed (the level-up screen's effect row).
## The name is shown while this is null.
@export var icon: Texture2D
## How likely this card is to be offered compared to the others. 1.0 is normal, 2.0
## is twice as likely, and 0 means it is never offered.
@export var draw_weight: float = 1.0


## Whether this card may be offered to [param player] right now. The pool only
## draws cards that return true, so a card never shows up if it can't apply.
func is_available(_player: Player) -> bool:
	return true


## Applies the card to [param player]. Subclasses override this.
func apply(_player: Player) -> void:
	push_error("%s does not override apply()." % get_script().resource_path)

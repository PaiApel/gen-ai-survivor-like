class_name EffectUpgrade
extends UpgradeData
## A card that gives the player a unique effect. Picking it adds a copy of
## [member effect_scene] to the player. Each effect can be taken only once.
## A new effect is a script, a small scene and a .tres of this resource.

## Scene whose root has a script extending [UpgradeEffect].
@export var effect_scene: PackedScene


## Not offered again once the player already has this effect.
func is_available(player: Player) -> bool:
	for child: Node in player.get_children():
		var effect: UpgradeEffect = child as UpgradeEffect
		if effect != null and effect.upgrade == self:
			return false
	return true


func apply(player: Player) -> void:
	var effect: UpgradeEffect = null
	if effect_scene != null:
		effect = effect_scene.instantiate() as UpgradeEffect
	if effect == null:
		push_error("EffectUpgrade '%s' needs an effect scene whose root extends UpgradeEffect." % display_name)
	else:
		effect.setup(player, self)
		player.add_child(effect)

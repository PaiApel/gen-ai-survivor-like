class_name SpellBehaviorSwing
extends SpellBehavior
## Sweeps a wedge of mana at the nearest enemy, but only when one is within reach. The
## wedge hurts each enemy once as its leading edge passes. With nothing in reach it
## does not cast, so the spell stays ready and swings as soon as an enemy gets close.

const SWING_ARC_SCENE: PackedScene = preload("res://Spells/swing_arc.tscn")
const MAX_ARC_DEGREES: float = 360.0

## In pixels from the caster, before the spell's and the player's area multipliers.
@export var reach: float = 130.0
## Width of the swing in degrees, centered on the nearest enemy.
@export var arc_degrees: float = 110.0
## Seconds the wedge takes to sweep from one side of the arc to the other.
@export var swing_seconds: float = 0.15

@export_group("Level Scaling")
## Degrees added to the arc for each level above 1.
@export var arc_growth_degrees_per_level: float = 10.0


func fire(data: SpellData, caster: Node2D, stats: PlayerStats) -> bool:
	var tree: SceneTree = caster.get_tree()
	var target: Node2D = _find_nearest_enemy(caster.global_position, tree)
	if target == null:
		return false
	var world_reach: float = reach * data.area * stats.get_area_multiplier()
	if caster.global_position.distance_to(target.global_position) > world_reach:
		return false
	var container: Node = tree.get_first_node_in_group("projectile_container")
	if container == null:
		push_error("No node in group 'projectile_container'. The spell can't fire.")
		return false
	var swing: SwingArc = SWING_ARC_SCENE.instantiate()
	swing.setup(
			data.damage * stats.get_damage_multiplier(),
			world_reach,
			arc_degrees,
			swing_seconds,
			data.color
	)
	_on_swing_created(swing, data, stats)
	container.add_child(swing)
	# Set after add_child so the transform is global, whatever the container's offset.
	swing.global_position = caster.global_position
	swing.global_rotation = caster.global_position.direction_to(
			target.global_position
	).angle()
	return true


func get_scaled(level: int) -> SpellBehavior:
	var scaled: SpellBehaviorSwing = duplicate() as SpellBehaviorSwing
	scaled.arc_degrees = minf(
			arc_degrees + arc_growth_degrees_per_level * maxi(level - 1, 0),
			MAX_ARC_DEGREES
	)
	return scaled


func describe_level_gain(_to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = []
	if arc_growth_degrees_per_level > 0.0:
		parts.append("+%d° arc" % roundi(arc_growth_degrees_per_level))
	return parts


## Called for each swing after its setup and before it is added to the tree, since a
## swing builds its lifetime when it enters the tree. Does nothing here. A subclass
## overrides it to add something to the swing.
func _on_swing_created(_swing: SwingArc, _data: SpellData, _stats: PlayerStats) -> void:
	pass

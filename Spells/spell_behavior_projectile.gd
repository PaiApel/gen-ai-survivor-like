class_name SpellBehaviorProjectile
extends SpellBehavior
## Fires projectiles at the nearest enemy. Several projectiles fan out slightly
## around the line to the target.

const PROJECTILE_SCENE: PackedScene = preload("res://Spells/projectile.tscn")
const FAN_ANGLE_DEGREES: float = 12.0

@export var projectile_speed: float = 400.0
## How many enemies a projectile passes through before disappearing.
## 0 means it disappears on the first hit.
@export var pierce: int = 0

@export_group("Level Scaling")
## Levels that add one more pierce, for example [4].
@export var bonus_pierce_levels: PackedInt32Array = []


func fire(data: SpellData, caster: Node2D, stats: PlayerStats) -> bool:
	var tree: SceneTree = caster.get_tree()
	var target: Node2D = _find_nearest_enemy(caster.global_position, tree)
	if target == null:
		return false
	var container: Node = tree.get_first_node_in_group("projectile_container")
	if container == null:
		push_error("No node in group 'projectile_container'. The spell can't fire.")
		return false
	var base_direction: Vector2 = caster.global_position.direction_to(
			target.global_position
	)
	for i: int in data.count:
		var fan_steps: float = i - (data.count - 1) / 2.0
		var angle: float = deg_to_rad(FAN_ANGLE_DEGREES) * fan_steps
		var projectile: Projectile = PROJECTILE_SCENE.instantiate()
		projectile.setup(
				data, base_direction.rotated(angle), projectile_speed, pierce, stats
		)
		container.add_child(projectile)
		# Set after add_child so the position is global, whatever the container's offset.
		projectile.global_position = caster.global_position
		_on_projectile_spawned(projectile, data, stats)
	return true


func get_count_label() -> String:
	return "projectile"


func get_scaled(level: int) -> SpellBehavior:
	var scaled: SpellBehaviorProjectile = duplicate() as SpellBehaviorProjectile
	scaled.pierce = pierce + SpellData.count_levels_up_to(bonus_pierce_levels, level)
	return scaled


func describe_level_gain(to_level: int) -> PackedStringArray:
	var parts: PackedStringArray = []
	if bonus_pierce_levels.has(to_level):
		parts.append("+1 pierce")
	return parts


## Called for each projectile right after it is added to the tree and positioned. Does
## nothing here. A subclass overrides it to attach something to the projectile.
func _on_projectile_spawned(
		_projectile: Projectile, _data: SpellData, _stats: PlayerStats
) -> void:
	pass

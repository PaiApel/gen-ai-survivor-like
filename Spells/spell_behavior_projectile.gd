class_name SpellBehaviorProjectile
extends SpellBehavior
## Fires projectiles at the nearest enemy. Several projectiles fan out slightly
## around the line to the target.

const PROJECTILE_SCENE: PackedScene = preload("res://Spells/projectile.tscn")
const FAN_ANGLE_DEGREES: float = 12.0


func fire(data: SpellData, caster: Node2D, stats: PlayerStats) -> void:
	var tree: SceneTree = caster.get_tree()
	var target: Node2D = _find_nearest_enemy(caster.global_position, tree)
	if target == null:
		return
	var container: Node = tree.get_first_node_in_group("projectile_container")
	if container == null:
		push_error("No node in group 'projectile_container'. The spell can't fire.")
		return
	var base_direction: Vector2 = caster.global_position.direction_to(
			target.global_position
	)
	for i: int in data.projectile_count:
		var fan_steps: float = i - (data.projectile_count - 1) / 2.0
		var angle: float = deg_to_rad(FAN_ANGLE_DEGREES) * fan_steps
		var projectile: Projectile = PROJECTILE_SCENE.instantiate()
		projectile.setup(data, base_direction.rotated(angle), stats)
		container.add_child(projectile)
		# Set after add_child so the position is global, whatever the container's offset.
		projectile.global_position = caster.global_position


func _find_nearest_enemy(origin: Vector2, tree: SceneTree) -> Node2D:
	var nearest: Node2D = null
	var nearest_distance_squared: float = INF
	for enemy: Node2D in tree.get_nodes_in_group("enemy"):
		var distance_squared: float = origin.distance_squared_to(enemy.global_position)
		if distance_squared < nearest_distance_squared:
			nearest = enemy
			nearest_distance_squared = distance_squared
	return nearest

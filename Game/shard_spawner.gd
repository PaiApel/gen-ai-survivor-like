class_name ShardSpawner
extends Node
## Drops an arcane shard where an enemy dies. Shards are added to the node in
## group "shard_container". Enemies only report their death, so this is the one
## place that decides what a kill leaves behind.

const SHARD_SCENE: PackedScene = preload("res://Shard/shard.tscn")


func _ready() -> void:
	GameEvents.enemy_killed.connect(_on_enemy_killed)


func _on_enemy_killed(death_position: Vector2, data: EnemyData) -> void:
	var container: Node = get_tree().get_first_node_in_group("shard_container")
	if container == null:
		push_error("No node in group 'shard_container'. No shard was dropped.")
	else:
		var shard: Shard = SHARD_SCENE.instantiate()
		shard.setup(data.xp_value)
		container.add_child(shard)
		# Set after add_child so the position is global, whatever the container's offset.
		shard.global_position = death_position

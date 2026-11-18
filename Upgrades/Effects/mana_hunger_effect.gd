class_name ManaHungerEffect
extends UpgradeEffect
## Each shard the player collects shaves a little time off every spell's
## cooldown, so grabbing a cluster of shards gives a burst of faster casting.

@export var cooldown_shave_seconds: float = 0.15


func _ready() -> void:
	GameEvents.shard_collected.connect(_on_shard_collected)


func _on_shard_collected(_xp_value: int) -> void:
	player.spell_holder.reduce_cooldowns(cooldown_shave_seconds)

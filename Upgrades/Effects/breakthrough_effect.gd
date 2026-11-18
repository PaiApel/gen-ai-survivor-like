class_name BreakthroughEffect
extends UpgradeEffect
## Every level-up restores part of the player's max health, so a failing run
## has a way to recover.

## Fraction of max health restored, so 0.25 is 25%.
@export_range(0.0, 1.0) var heal_fraction: float = 0.25


func _ready() -> void:
	GameEvents.player_leveled_up.connect(_on_player_leveled_up)


func _on_player_leveled_up(_new_level: int) -> void:
	var health: HealthComponent = player.health_component
	health.heal(health.max_health * heal_fraction)

class_name HealthComponent
extends Node
## Holds health for an entity. It only reports damage and depletion through
## signals, so the owner decides what those events mean (flash, die, drop loot).

signal damaged(amount: float)
signal health_depleted

@export var max_health: float = 100.0

var current_health: float


func _ready() -> void:
	current_health = max_health


## Subtracts [param amount] from health. Does nothing once health is depleted,
## so a swarm hitting in the same frame can't emit [signal health_depleted] twice.
func take_damage(amount: float) -> void:
	if current_health <= 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	damaged.emit(amount)
	if current_health <= 0.0:
		health_depleted.emit()

class_name HealthComponent
extends Node
## Holds health for an entity. It only reports damage and depletion through
## signals, so the owner decides what those events mean (flash, die, drop loot).

signal damaged(amount: float)
signal health_depleted
## Emitted whenever current or max health changes, so a health bar needs no polling.
signal health_changed(current_health: float, max_health: float)

@export var max_health: float = 100.0
## Seconds after a hit during which further damage is ignored. 0 disables it.
@export var invulnerability_time: float = 0.0

var current_health: float

var _invulnerability_remaining: float = 0.0


func _ready() -> void:
	current_health = max_health
	# Only ticks while an invulnerability window is open, so entities that
	# never use one (enemies) pay no per-frame cost.
	set_process(false)


func _process(delta: float) -> void:
	_invulnerability_remaining -= delta
	if _invulnerability_remaining <= 0.0:
		set_process(false)


## Sets max health and refills current health. Child nodes run [method _ready]
## before their parent, so an owner that applies its own stats in its [method _ready]
## calls this to override the defaults.
func initialize(new_max_health: float) -> void:
	max_health = new_max_health
	current_health = new_max_health
	health_changed.emit(current_health, max_health)


## Subtracts [param amount] from health. Does nothing once health is depleted
## or while invulnerable, so a swarm hitting in the same frame can't stack damage
## or emit [signal health_depleted] twice.
func take_damage(amount: float) -> void:
	if current_health <= 0.0 or _invulnerability_remaining > 0.0:
		return
	current_health = maxf(current_health - amount, 0.0)
	damaged.emit(amount)
	health_changed.emit(current_health, max_health)
	if current_health <= 0.0:
		health_depleted.emit()
	elif invulnerability_time > 0.0:
		_invulnerability_remaining = invulnerability_time
		set_process(true)


## Restores up to [param amount] health, never above max health. Does nothing
## once health is depleted.
func heal(amount: float) -> void:
	if current_health <= 0.0 or amount <= 0.0 or current_health >= max_health:
		return
	current_health = minf(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


## Raises max health by [param amount] and gives the same amount as current health,
## so a max health upgrade is felt right away.
func increase_max_health(amount: float) -> void:
	max_health += amount
	current_health += amount
	health_changed.emit(current_health, max_health)

class_name Projectile
extends Area2D
## Flies in a straight line and damages enemies it touches. Disappears after
## passing through its allowed number of enemies, or when its lifetime runs out.

@export var lifetime_seconds: float = 2.0

var _damage: float = 0.0
var _speed: float = 0.0
var _direction: Vector2 = Vector2.RIGHT
var _hits_remaining: int = 1
var _lifetime_remaining: float = 0.0


func _ready() -> void:
	_lifetime_remaining = lifetime_seconds
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += _direction * _speed * delta
	_lifetime_remaining -= delta
	if _lifetime_remaining <= 0.0:
		queue_free()


## Applies the spell's stats and the caster's multipliers. Call before adding
## the projectile to the tree. Speed and pierce come from the projectile behavior,
## since no other behavior has them.
func setup(
		data: SpellData,
		direction: Vector2,
		projectile_speed: float,
		pierce: int,
		stats: PlayerStats
) -> void:
	_damage = data.damage * stats.get_damage_multiplier()
	_speed = projectile_speed
	_direction = direction
	# Pierce counts enemies passed through, so the final hit is one more.
	_hits_remaining = pierce + 1
	rotation = direction.angle()
	scale = Vector2.ONE * data.area * stats.get_area_multiplier()
	modulate = data.color


func _on_body_entered(body: Node2D) -> void:
	var enemy: Enemy = body as Enemy
	# Several enemies can enter in the same frame, and queue_free is deferred,
	# so a spent projectile must stop hitting right away.
	if enemy == null or _hits_remaining <= 0:
		return
	enemy.health_component.take_damage(_damage)
	_hits_remaining -= 1
	if _hits_remaining <= 0:
		queue_free()

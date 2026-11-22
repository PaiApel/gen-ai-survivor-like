class_name ManaPool
extends Node2D
## A pool of mana that hurts every enemy inside it on a steady tick for as long as it
## lasts. Created by [SpellBehaviorZone]. It stays where it was cast, so a moving
## caster leaves a trail of pools, unless it is given a drift, which makes it travel in
## a straight line. It removes itself after fading out.

const FADE_SECONDS: float = 0.3
const RING_SEGMENTS: int = 48
const OUTLINE_WIDTH: float = 3.0
const FILL_ALPHA: float = 0.2
const OUTLINE_ALPHA: float = 0.6

var _damage: float = 0.0
var _radius: float = 0.0
var _duration: float = 3.0
var _tick_seconds: float = 0.5
## Pixels per second the pool travels, in a straight line. Zero keeps it where it landed.
var _drift: Vector2 = Vector2.ZERO
var _color: Color = Color.WHITE
var _elapsed: float = 0.0
## Seconds since the pool landed at which the next tick happens. The first tick is
## immediate.
var _next_tick_at: float = 0.0


func _ready() -> void:
	# The pool lasts for its duration, then fades out.
	var tween: Tween = create_tween()
	tween.tween_interval(_duration)
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	_elapsed += delta
	if _drift != Vector2.ZERO and _elapsed < _duration:
		global_position += _drift * delta
	# A loop, so one long frame can't skip ticks.
	while _next_tick_at <= _elapsed and _next_tick_at <= _duration:
		_damage_enemies_inside()
		_next_tick_at += _tick_seconds
	# Not before the duration is over, so a drifting pool keeps moving until it fades.
	if _elapsed >= _duration:
		set_process(false)


func _draw() -> void:
	draw_circle(Vector2.ZERO, _radius, Color(_color, FILL_ALPHA))
	draw_arc(
			Vector2.ZERO, _radius, 0.0, TAU, RING_SEGMENTS,
			Color(_color, OUTLINE_ALPHA), OUTLINE_WIDTH, true
	)


## Sets the pool's stats. Call before adding the pool to the tree. The damage (per
## tick) and radius should already include the caster's multipliers.
func setup(
		damage: float,
		radius: float,
		duration: float,
		tick_seconds: float,
		color: Color
) -> void:
	_damage = damage
	_radius = radius
	_duration = duration
	_tick_seconds = maxf(tick_seconds, 0.05)
	_color = color


## Makes the pool travel in a straight line at [param velocity] pixels per second for
## as long as it lasts. A zero velocity keeps it where it landed.
func set_drift(velocity: Vector2) -> void:
	_drift = velocity


func _damage_enemies_inside() -> void:
	var radius_squared: float = _radius * _radius
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		if global_position.distance_squared_to(enemy.global_position) > radius_squared:
			continue
		enemy.health_component.take_damage(_damage)

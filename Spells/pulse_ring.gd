class_name PulseRing
extends Node2D
## An expanding ring of mana that hurts each enemy once, as its edge reaches them.
## Created by [SpellBehaviorPulse]. It stays where it was cast and removes itself
## after fading out.

const FADE_SECONDS: float = 0.2
const RING_WIDTH: float = 6.0
const RING_SEGMENTS: int = 64
const FILL_ALPHA: float = 0.12

var _damage: float = 0.0
var _max_radius: float = 0.0
var _expand_seconds: float = 0.5
var _color: Color = Color.WHITE
var _elapsed: float = 0.0
var _radius: float = 0.0
## Instance ids of the enemies already hurt by this ring.
var _hit_ids: Dictionary[int, bool] = {}


func _ready() -> void:
	# The ring stops growing after the expand time, then fades out.
	var tween: Tween = create_tween()
	tween.tween_interval(_expand_seconds)
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	_elapsed += delta
	var progress: float = clampf(_elapsed / _expand_seconds, 0.0, 1.0)
	# Ease out, so the ring bursts out fast and slows toward its edge.
	_radius = _max_radius * (1.0 - (1.0 - progress) * (1.0 - progress))
	_damage_enemies_in_reach()
	queue_redraw()
	if progress >= 1.0:
		set_process(false)


func _draw() -> void:
	if _radius <= 0.0:
		return
	draw_circle(Vector2.ZERO, _radius, Color(_color, FILL_ALPHA))
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, RING_SEGMENTS, _color, RING_WIDTH, true)


## Sets the ring's stats. Call before adding the ring to the tree. The damage and
## radius should already include the caster's multipliers.
func setup(damage: float, radius: float, expand_seconds: float, color: Color) -> void:
	_damage = damage
	_max_radius = radius
	_expand_seconds = maxf(expand_seconds, 0.01)
	_color = color


func _damage_enemies_in_reach() -> void:
	var radius_squared: float = _radius * _radius
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		var id: int = enemy.get_instance_id()
		if _hit_ids.has(id):
			continue
		if global_position.distance_squared_to(enemy.global_position) > radius_squared:
			continue
		_hit_ids[id] = true
		enemy.health_component.take_damage(_damage)

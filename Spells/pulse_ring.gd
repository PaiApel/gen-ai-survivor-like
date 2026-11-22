class_name PulseRing
extends Node2D
## An expanding ring of mana that hurts each enemy once, as its edge reaches them.
## Created by [SpellBehaviorPulse]. It stays where it was cast and removes itself
## after fading out. If given blades with [method setup_blades], it is drawn as wide
## blades that turn while they expand, and an enemy is hurt once by each blade that
## turns over it while it is inside the radius.

const FADE_SECONDS: float = 0.2
const RING_WIDTH: float = 6.0
const RING_SEGMENTS: int = 64
const FILL_ALPHA: float = 0.12
const BLADE_SEGMENTS: int = 12
## Opacity at the outer edge of a blade. It fades to nothing at the caster.
const BLADE_ALPHA: float = 0.7

var _damage: float = 0.0
var _max_radius: float = 0.0
var _expand_seconds: float = 0.5
var _color: Color = Color.WHITE
var _elapsed: float = 0.0
var _radius: float = 0.0
## Instance ids of the enemies already hurt by this ring.
var _hit_ids: Dictionary[int, bool] = {}
## How many blades the ring is made of. 0 means a plain ring.
var _blade_count: int = 0
## Width of one blade in radians.
var _blade_arc: float = 0.0
## How far the blades turn over the expand time, in radians.
var _blade_spin: float = 0.0
## Where the blades started, and where the first blade points right now, in radians.
var _blade_start: float = 0.0
var _blade_rotation: float = 0.0
## For each enemy, which blades have already hurt it, as one bit per blade.
var _blade_hits: Dictionary[int, int] = {}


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
	_blade_rotation = _blade_start + _blade_spin * progress
	if _blade_count > 0:
		_damage_enemies_under_blades()
	else:
		_damage_enemies_in_reach()
	queue_redraw()
	if progress >= 1.0:
		set_process(false)


func _draw() -> void:
	if _radius <= 0.0:
		return
	if _blade_count > 0:
		_draw_blades()
	else:
		draw_circle(Vector2.ZERO, _radius, Color(_color, FILL_ALPHA))
		draw_arc(Vector2.ZERO, _radius, 0.0, TAU, RING_SEGMENTS, _color, RING_WIDTH, true)


## Sets the ring's stats. Call before adding the ring to the tree. The damage and
## radius should already include the caster's multipliers.
func setup(damage: float, radius: float, expand_seconds: float, color: Color) -> void:
	_damage = damage
	_max_radius = radius
	_expand_seconds = maxf(expand_seconds, 0.01)
	_color = color


## Turns the ring into [param count] evenly spaced blades, each [param blade_degrees]
## wide, that turn by [param spin_degrees] over the expand time. The first blade starts
## in a random direction. Call before adding the ring to the tree, after [method setup].
func setup_blades(count: int, blade_degrees: float, spin_degrees: float) -> void:
	_blade_count = maxi(count, 0)
	_blade_arc = deg_to_rad(maxf(blade_degrees, 0.0))
	_blade_spin = deg_to_rad(spin_degrees)
	_blade_start = randf() * TAU
	_blade_rotation = _blade_start


## Draws each blade as a wedge out to the current radius, fading toward the caster, with
## a bright outer edge.
func _draw_blades() -> void:
	var half_arc: float = _blade_arc / 2.0
	var outer_color: Color = Color(_color, BLADE_ALPHA)
	for i: int in _blade_count:
		var center: float = _blade_rotation + TAU * i / _blade_count
		var points: PackedVector2Array = [Vector2.ZERO]
		var colors: PackedColorArray = [Color(_color, 0.0)]
		for step: int in BLADE_SEGMENTS + 1:
			var angle: float = center - half_arc + _blade_arc * float(step) / BLADE_SEGMENTS
			points.append(Vector2.from_angle(angle) * _radius)
			colors.append(outer_color)
		draw_polygon(points, colors)
		draw_arc(
				Vector2.ZERO, _radius, center - half_arc, center + half_arc,
				BLADE_SEGMENTS, _color, RING_WIDTH, true
		)


## Hurts each enemy inside the radius once for every blade that turns over it. An
## enemy no blade has reached yet is hurt later, and a second blade that turns over it
## hurts it again, so the blades rake the enemies they pass.
func _damage_enemies_under_blades() -> void:
	var radius_squared: float = _radius * _radius
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length_squared() > radius_squared:
			continue
		var blade: int = _get_blade_over(offset)
		if blade < 0:
			continue
		var id: int = enemy.get_instance_id()
		var blades_that_hit: int = _blade_hits.get(id, 0)
		var blade_bit: int = 1 << blade
		if blades_that_hit & blade_bit != 0:
			continue
		_blade_hits[id] = blades_that_hit | blade_bit
		enemy.health_component.take_damage(_damage)


## The index of the blade over [param offset], an enemy's position from the ring's
## center, or -1 if no blade is over it.
func _get_blade_over(offset: Vector2) -> int:
	var spacing: float = TAU / _blade_count
	# The angle from the first blade in blade spacings, so the nearest whole number is
	# the nearest blade, and what is left over is how far off its center the enemy is.
	var spacings_from_first: float = (offset.angle() - _blade_rotation) / spacing
	var nearest: int = roundi(spacings_from_first)
	if absf(spacings_from_first - nearest) * spacing > _blade_arc / 2.0:
		return -1
	return posmod(nearest, _blade_count)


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

class_name SwingArc
extends Node2D
## A wedge of mana that sweeps across an arc and hurts each enemy once, as its
## leading edge passes. It is drawn as the same shape the hit check uses: straight
## sides from the caster out to the reach, so what you see is what gets hit. Created
## by [SpellBehaviorSwing]. Rotate it to face the center of the swing. It stays where
## it was cast and removes itself after fading out. If given a scar with
## [method setup_scar], the wedge also lingers after the sweep, dimmer, and hurts
## every enemy inside it on a steady tick.

const FADE_SECONDS: float = 0.15
const ARC_SEGMENTS: int = 32
## Opacity at the outer edge of the wedge. It fades to nothing at the caster.
const OUTER_ALPHA: float = 0.8
## Below this sweep angle in radians there is nothing worth drawing.
const MIN_DRAWN_SWEEP: float = 0.01
## Opacity at the outer edge of a lingering scar, dimmer than the cutting edge.
const SCAR_ALPHA: float = 0.35

var _damage: float = 0.0
var _reach: float = 0.0
## Width of the whole swing in radians.
var _arc: float = 1.0
var _swing_seconds: float = 0.15
var _color: Color = Color.WHITE
var _elapsed: float = 0.0
## How far the wedge has swept from the start edge of the arc, in radians.
var _swept: float = 0.0
## Instance ids of the enemies already hurt by this swing.
var _hit_ids: Dictionary[int, bool] = {}
## Whether the blade has finished sweeping. After that only scar ticks hurt enemies.
var _sweep_done: bool = false
## Seconds the wedge lingers after the sweep, hurting everything inside it. 0 means no scar.
var _scar_seconds: float = 0.0
var _scar_tick_seconds: float = 0.5
## Damage of one scar tick, with the caster's multipliers already included.
var _scar_damage: float = 0.0
## Seconds since the swing began at which the next scar tick happens.
var _next_scar_tick_at: float = 0.0


func _ready() -> void:
	# The wedge stops growing after the swing time, lingers as a scar if it has one,
	# then fades out.
	_next_scar_tick_at = _swing_seconds + _scar_tick_seconds
	var tween: Tween = create_tween()
	tween.tween_interval(_swing_seconds + _scar_seconds)
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	_elapsed += delta
	# The cut only hurts while the blade sweeps, so an enemy that walks into the
	# lingering wedge afterwards takes scar ticks, never the cut.
	if not _sweep_done:
		var progress: float = clampf(_elapsed / _swing_seconds, 0.0, 1.0)
		_swept = _arc * progress
		_damage_enemies_in_reach()
		_sweep_done = progress >= 1.0
		queue_redraw()
	_tick_scar()
	if _sweep_done and _elapsed >= _swing_seconds + _scar_seconds:
		set_process(false)


func _draw() -> void:
	if _swept < MIN_DRAWN_SWEEP:
		return
	var half_arc: float = _arc / 2.0
	var steps: int = maxi(ceili(ARC_SEGMENTS * _swept / _arc), 1)
	# A fan from the caster out along the swept part of the arc. Vertex colors make
	# it fade toward the caster, so the bright outer edge reads as the cutting edge.
	var points: PackedVector2Array = [Vector2.ZERO]
	var colors: PackedColorArray = [Color(_color, 0.0)]
	var alpha: float = SCAR_ALPHA if _sweep_done and _scar_seconds > 0.0 else OUTER_ALPHA
	var outer_color: Color = Color(_color, alpha)
	for i: int in steps + 1:
		var angle: float = -half_arc + _swept * float(i) / steps
		points.append(Vector2.from_angle(angle) * _reach)
		colors.append(outer_color)
	draw_polygon(points, colors)


## Sets the swing's stats. Call before adding the swing to the tree. The damage and
## reach should already include the caster's multipliers.
func setup(
		damage: float,
		reach: float,
		arc_degrees: float,
		swing_seconds: float,
		color: Color
) -> void:
	_damage = damage
	_reach = reach
	_arc = maxf(deg_to_rad(arc_degrees), 0.01)
	_swing_seconds = maxf(swing_seconds, 0.01)
	_color = color


## Makes the wedge linger after the sweep for [param seconds], hurting every enemy inside
## it for [param damage] on each tick of [param tick_seconds]. Call before adding the
## swing to the tree, after [method setup]. The damage should already include the
## caster's multipliers.
func setup_scar(seconds: float, tick_seconds: float, damage: float) -> void:
	_scar_seconds = maxf(seconds, 0.0)
	_scar_tick_seconds = maxf(tick_seconds, 0.05)
	_scar_damage = damage


## Hurts everything inside the scar on each tick that is due. A loop, so one long frame
## can't skip ticks.
func _tick_scar() -> void:
	var scar_end: float = _swing_seconds + _scar_seconds
	while _next_scar_tick_at <= _elapsed and _next_scar_tick_at <= scar_end:
		_damage_enemies_in_wedge(_scar_damage)
		_next_scar_tick_at += _scar_tick_seconds


## Hurts every enemy inside the whole wedge, however far the blade has swept.
func _damage_enemies_in_wedge(damage: float) -> void:
	var reach_squared: float = _reach * _reach
	var half_arc: float = _arc / 2.0
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length_squared() > reach_squared:
			continue
		if absf(angle_difference(global_rotation, offset.angle())) <= half_arc:
			enemy.health_component.take_damage(damage)


func _damage_enemies_in_reach() -> void:
	var reach_squared: float = _reach * _reach
	var half_arc: float = _arc / 2.0
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		var id: int = enemy.get_instance_id()
		if _hit_ids.has(id):
			continue
		var offset: Vector2 = enemy.global_position - global_position
		if offset.length_squared() > reach_squared:
			continue
		# Angle from the center line of the swing. The blade starts on the negative
		# side, so an enemy is hit once the blade has swept past its angle.
		var from_center: float = angle_difference(global_rotation, offset.angle())
		if from_center < -half_arc or from_center > -half_arc + _swept:
			continue
		_hit_ids[id] = true
		enemy.health_component.take_damage(_damage)

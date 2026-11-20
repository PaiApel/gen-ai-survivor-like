class_name OrbitRing
extends Node2D
## A ring of mana wisps circling the caster for as long as its spell exists. Created
## and updated by [SpellBehaviorOrbit]. It follows the caster, spins, and hurts every
## enemy a wisp touches, at most once per hit interval. The damage and area
## multipliers are read live, so cards that change them apply immediately. Area
## scales how far the wisps orbit, their size and their hit reach.

## Opacity of the filled outer circle, which is the hit radius.
const OUTER_FILL_ALPHA: float = 0.2
const OUTER_OUTLINE_ALPHA: float = 0.5
const OUTER_OUTLINE_WIDTH: float = 1.5
const OUTER_OUTLINE_SEGMENTS: int = 32
## Opacity of the inner core, which is the wisp radius.
const CORE_ALPHA: float = 0.9
## Seconds between clean-ups of the hit timers of enemies that no longer matter.
const PRUNE_SECONDS: float = 5.0

var _caster: Node2D
var _stats: PlayerStats
var _damage: float = 0.0
var _area: float = 1.0
var _wisp_count: int = 1
var _color: Color = Color.WHITE
var _orbit_radius: float = 70.0
var _wisp_radius: float = 12.0
var _hit_radius: float = 26.0
## Radians per second.
var _spin: float = 0.0
var _hit_interval: float = 0.5
var _elapsed: float = 0.0
var _next_prune_at: float = PRUNE_SECONDS
## When each enemy (by instance id) can be hurt again.
var _next_hit_at: Dictionary[int, float] = {}
## The size multiplier the wisps were last drawn at.
var _drawn_scale: float = 1.0


func _process(delta: float) -> void:
	_elapsed += delta
	rotation = fposmod(rotation + _spin * delta, TAU)
	global_position = _caster.global_position
	var size_scale: float = _area * _stats.get_area_multiplier()
	if not is_equal_approx(size_scale, _drawn_scale):
		_drawn_scale = size_scale
		queue_redraw()
	_damage_touched_enemies(size_scale)
	if _elapsed >= _next_prune_at:
		_next_prune_at += PRUNE_SECONDS
		_prune_expired_hits()


func _draw() -> void:
	var orbit_radius: float = _orbit_radius * _drawn_scale
	var wisp_radius: float = _wisp_radius * _drawn_scale
	var hit_radius: float = _hit_radius * _drawn_scale
	for i: int in _wisp_count:
		var center: Vector2 = Vector2.from_angle(TAU * i / _wisp_count) * orbit_radius
		# The outer circle is the hit radius, the same one the damage check uses. The
		# inner core is the wisp itself.
		draw_circle(center, hit_radius, Color(_color, OUTER_FILL_ALPHA))
		draw_arc(
				center, hit_radius, 0.0, TAU, OUTER_OUTLINE_SEGMENTS,
				Color(_color, OUTER_OUTLINE_ALPHA), OUTER_OUTLINE_WIDTH, true
		)
		draw_circle(center, wisp_radius, Color(_color, CORE_ALPHA))


## Sets or updates the ring's stats. Call right after adding the ring to the tree, and
## again on each level-up. The ring keeps its spin angle, so an update never jumps.
## [param data] supplies damage, wisp count, color and area.
func configure(
		caster: Node2D,
		stats: PlayerStats,
		data: SpellData,
		orbit_radius: float,
		wisp_radius: float,
		hit_radius: float,
		spin_degrees_per_second: float,
		hit_interval: float
) -> void:
	_caster = caster
	_stats = stats
	_damage = data.damage
	_area = data.area
	_wisp_count = maxi(data.count, 1)
	_color = data.color
	_orbit_radius = orbit_radius
	_wisp_radius = wisp_radius
	_hit_radius = hit_radius
	_spin = deg_to_rad(spin_degrees_per_second)
	_hit_interval = hit_interval
	global_position = caster.global_position
	_drawn_scale = _area * _stats.get_area_multiplier()
	queue_redraw()


func _damage_touched_enemies(size_scale: float) -> void:
	var orbit_radius: float = _orbit_radius * size_scale
	var reach: float = _hit_radius * size_scale
	var reach_squared: float = reach * reach
	var wisp_positions: PackedVector2Array = []
	for i: int in _wisp_count:
		var angle: float = global_rotation + TAU * i / _wisp_count
		wisp_positions.append(global_position + Vector2.from_angle(angle) * orbit_radius)
	var damage: float = _damage * _stats.get_damage_multiplier()
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		var id: int = enemy.get_instance_id()
		if _next_hit_at.get(id, 0.0) > _elapsed:
			continue
		for wisp_position: Vector2 in wisp_positions:
			if wisp_position.distance_squared_to(enemy.global_position) <= reach_squared:
				_next_hit_at[id] = _elapsed + _hit_interval
				enemy.health_component.take_damage(damage)
				break


## Forgets timers that have run out, since an expired timer is the same as none. It
## stops the table from growing with every enemy that ever died near the wisps.
func _prune_expired_hits() -> void:
	for id: int in _next_hit_at.keys():
		if _next_hit_at[id] <= _elapsed:
			_next_hit_at.erase(id)

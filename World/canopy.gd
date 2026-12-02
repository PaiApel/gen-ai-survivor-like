class_name Canopy
extends Node2D
## Draws the tree canopy around the arena: an opaque ring of interior tiles
## with a scalloped, outlined edge along the side that faces the open ground.
## The arena is the rectangle from (0, 0) to [member arena_size], so keep it
## equal to the walls in the main scene. The ring is generated from that size,
## so a bigger arena only needs a new value here.
##
## The art is drawn at 2x, so every piece is scaled by [constant ART_SCALE].
## The edge and corner pieces must line up where they meet, so each side is a
## whole number of edge tiles. The tiles are stretched slightly along their
## length so the margin comes out the same on all four sides.
## [member boundary_offset] is a target, and the real margin is the closest one
## that [member max_stretch] allows.

## Brings the 2x art down to its on-screen size.
const ART_SCALE: float = 0.5
## Distance in art pixels from the canopy side of an edge or corner piece to the
## boundary line, where the interior tiles end and the scallops begin.
const BOUNDARY_LINE_ART: float = 100.0
## Penalty per 1.0 of stretch beyond [member max_stretch]. It is large enough that a
## layout inside the limit always beats one outside it.
const OVERSHOOT_PENALTY: float = 1000000.0

## Size of the arena the canopy surrounds. Keep it equal to the walls.
@export var arena_size: Vector2 = Vector2(1920.0, 1080.0)
## Target distance in pixels from the arena edge to the boundary line. The real
## margin is the same on all four sides and lands as close to this as the tile
## counts and [member max_stretch] allow. The scallops hang about 50 px into the
## open ground past that line.
@export var boundary_offset: float = 230.0
## How much the edge tiles may be stretched or squashed along their length
## (0.05 = 5%). A higher limit gets closer to the target but distorts the
## scallops more.
@export_range(0.0, 0.2, 0.005) var max_stretch: float = 0.05
## How far in pixels the trees reach past the boundary line. It has to cover
## everything the camera can show.
@export var depth: float = 700.0
@export var interior_texture: Texture2D
@export var edge_texture: Texture2D
@export var corner_texture: Texture2D


func _ready() -> void:
	var problem: String = _find_problem()
	if problem.is_empty():
		var layout: EdgeLayout = _solve_layout()
		var offset: Vector2 = Vector2.ONE * layout.margin
		# The rectangle the interior tiles stop at. The scallops sit on its edge.
		var inner: Rect2 = Rect2(-offset, arena_size + offset * 2.0)
		_add_interior(inner)
		_add_edges(inner, layout)
		_add_corners(inner)
	else:
		push_error("Canopy '%s' needs %s." % [name, problem])


## Describes what is missing, or returns an empty string when the canopy is ready.
func _find_problem() -> String:
	if interior_texture == null:
		return "an interior texture"
	if edge_texture == null:
		return "an edge texture"
	if corner_texture == null:
		return "a corner texture"
	return ""


func _edge_tile_width() -> float:
	return edge_texture.get_width() * ART_SCALE


## Length along one side that the two corner pieces take up together.
func _corner_arms_length() -> float:
	return 2.0 * (corner_texture.get_width() - BOUNDARY_LINE_ART) * ART_SCALE


## Tries every pair of tile counts and keeps the one whose shared margin is
## closest to [member boundary_offset] without stretching past [member max_stretch].
func _solve_layout() -> EdgeLayout:
	var tile: float = _edge_tile_width()
	var arms: float = _corner_arms_length()
	var size_gap: float = arena_size.x - arena_size.y
	var most_tiles: int = ceili(
			(maxf(arena_size.x, arena_size.y) + 2.0 * (boundary_offset + tile)) / tile
	)
	var best: EdgeLayout = null
	var best_cost: float = INF
	for tiles_x: int in range(1, most_tiles + 1):
		for tiles_y: int in range(1, most_tiles + 1):
			var length_x: float = tiles_x * tile
			var length_y: float = tiles_y * tile
			# Stretch x by +a and y by -a so both sides end up with the same margin.
			var a: float = (size_gap - (length_x - length_y)) / (length_x + length_y)
			var margin: float = (length_x * (1.0 + a) + arms - arena_size.x) / 2.0
			if margin <= 0.0:
				continue
			var cost: float = (
					absf(margin - boundary_offset)
					+ maxf(0.0, absf(a) - max_stretch) * OVERSHOOT_PENALTY
			)
			if cost < best_cost:
				best_cost = cost
				best = EdgeLayout.new()
				best.tiles = Vector2i(tiles_x, tiles_y)
				best.stretch = Vector2(1.0 + a, 1.0 - a)
				best.margin = margin
	return best


func _add_interior(inner: Rect2) -> void:
	var outer: Rect2 = inner.grow(depth)
	# Four bands that cover the ring exactly. The top and bottom bands include the corners.
	var bands: Array[Rect2] = [
		Rect2(outer.position, Vector2(outer.size.x, depth)),
		Rect2(Vector2(outer.position.x, inner.end.y), Vector2(outer.size.x, depth)),
		Rect2(Vector2(outer.position.x, inner.position.y), Vector2(depth, inner.size.y)),
		Rect2(Vector2(inner.end.x, inner.position.y), Vector2(depth, inner.size.y)),
	]
	for band: Rect2 in bands:
		var sprite: Sprite2D = _make_sprite(interior_texture, true)
		sprite.centered = false
		sprite.position = band.position
		sprite.region_enabled = true
		# The region starts at the band's own position, so all four bands continue
		# one shared pattern and no seam shows where they meet.
		sprite.region_rect = Rect2(band.position / ART_SCALE, band.size / ART_SCALE)


func _add_edges(inner: Rect2, layout: EdgeLayout) -> void:
	# A piece is centred a little off the boundary line, since the line sits 100 art
	# pixels down a 224 pixel tall piece and not in its middle.
	var shift: float = (
			edge_texture.get_height() / 2.0 - BOUNDARY_LINE_ART
	) * ART_SCALE
	var middle: Vector2 = inner.get_center()
	var tiles: Vector2i = layout.tiles
	var stretch: Vector2 = layout.stretch
	# The art has the canopy on top and the open ground below. Each side turns it.
	_add_edge(Vector2(middle.x, inner.position.y + shift), tiles.x, stretch.x, 0.0)
	_add_edge(Vector2(middle.x, inner.end.y - shift), tiles.x, stretch.x, 180.0)
	_add_edge(Vector2(inner.position.x + shift, middle.y), tiles.y, stretch.y, -90.0)
	_add_edge(Vector2(inner.end.x - shift, middle.y), tiles.y, stretch.y, 90.0)


func _add_edge(center: Vector2, tiles: int, stretch: float, angle_degrees: float) -> void:
	var sprite: Sprite2D = _make_sprite(edge_texture, true)
	sprite.position = center
	sprite.rotation_degrees = angle_degrees
	# Only the length is stretched. The thickness stays as drawn.
	sprite.scale.x *= stretch
	sprite.region_enabled = true
	# The region is a whole number of tiles, so the scallop pattern still repeats cleanly.
	sprite.region_rect = Rect2(
			Vector2.ZERO,
			Vector2(tiles * edge_texture.get_width(), edge_texture.get_height())
	)


func _add_corners(inner: Rect2) -> void:
	# The corner art has its canopy on the top left. The other three are flipped.
	var overhang: float = BOUNDARY_LINE_ART * ART_SCALE
	var size: Vector2 = corner_texture.get_size() * ART_SCALE
	var start: Vector2 = inner.position - Vector2(overhang, overhang)
	var end: Vector2 = inner.end + Vector2(overhang, overhang)
	_add_corner(start, false, false)
	_add_corner(Vector2(end.x - size.x, start.y), true, false)
	_add_corner(Vector2(start.x, end.y - size.y), false, true)
	_add_corner(end - size, true, true)


func _add_corner(top_left: Vector2, flipped_h: bool, flipped_v: bool) -> void:
	var sprite: Sprite2D = _make_sprite(corner_texture, false)
	sprite.centered = false
	sprite.position = top_left
	sprite.flip_h = flipped_h
	sprite.flip_v = flipped_v


func _make_sprite(texture: Texture2D, tiled: bool) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2.ONE * ART_SCALE
	if tiled:
		sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(sprite)
	return sprite


## One way to fit whole edge tiles along both axes.
class EdgeLayout:
	## Number of edge tiles along the horizontal (x) and vertical (y) sides.
	var tiles: Vector2i = Vector2i.ONE
	## Length scale of the horizontal (x) and vertical (y) edges.
	var stretch: Vector2 = Vector2.ONE
	## The margin shared by all four sides.
	var margin: float = 0.0

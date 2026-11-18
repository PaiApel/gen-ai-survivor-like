class_name ExplosionFlash
extends Node2D
## A quick expanding disc that shows where an explosion hit. Purely visual, and
## it removes itself when the fade ends.

const FADE_SECONDS: float = 0.25

var _radius: float = 50.0


func _ready() -> void:
	scale = Vector2.ONE * 0.4
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(self, "scale", Vector2.ONE, FADE_SECONDS)
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	draw_circle(Vector2.ZERO, _radius, Color(0.55, 0.4, 1.0, 0.5))


## Sets the radius to draw. Call before adding the flash to the tree.
func setup(radius: float) -> void:
	_radius = radius

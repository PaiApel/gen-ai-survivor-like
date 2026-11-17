class_name Player
extends CharacterBody2D
## The mage. Moves in eight directions from the move_* input actions.
## Spells fire on their own, so movement is the only player input.

signal died

@export var move_speed: float = 250.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var stats: PlayerStats = $PlayerStats
@onready var experience: Experience = $Experience


func _ready() -> void:
	health_component.health_depleted.connect(_on_health_depleted)


func _physics_process(_delta: float) -> void:
	var direction: Vector2 = Input.get_vector(
			"move_left", "move_right", "move_up", "move_down"
	)
	velocity = direction * move_speed
	move_and_slide()


func _on_health_depleted() -> void:
	died.emit()

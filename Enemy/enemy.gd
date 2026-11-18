class_name Enemy
extends CharacterBody2D
## Chases the player in a straight line and hurts them on contact.
## Stats come from an [EnemyData] resource, so a new enemy needs no code.

## Assign before the enemy enters the tree (the spawner does this).
@export var data: EnemyData

var _player: Player
var _is_touching_player: bool = false

@onready var health_component: HealthComponent = $HealthComponent
@onready var contact_area: Area2D = $ContactArea
@onready var body_polygon: Polygon2D = $Body
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	if data == null:
		push_error("Enemy '%s' has no EnemyData assigned." % name)
		set_physics_process(false)
		return
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		push_warning("Enemy '%s' found no node in group 'player'." % name)
	health_component.initialize(data.max_health)
	health_component.health_depleted.connect(_on_health_depleted)
	contact_area.body_entered.connect(_on_contact_area_body_entered)
	contact_area.body_exited.connect(_on_contact_area_body_exited)
	body_polygon.color = data.color
	# The children are scaled, not the body itself, since scaling a physics body is unreliable.
	var body_scale: Vector2 = Vector2.ONE * data.size_scale
	body_polygon.scale = body_scale
	collision_shape.scale = body_scale
	contact_area.scale = body_scale


func _physics_process(_delta: float) -> void:
	if _player == null:
		return
	var direction: Vector2 = global_position.direction_to(_player.global_position)
	velocity = direction * data.move_speed
	move_and_slide()
	if _is_touching_player:
		# Called every frame on purpose: the player's HealthComponent decides
		# when damage lands through its invulnerability window.
		_player.health_component.take_damage(data.contact_damage)


func _on_health_depleted() -> void:
	GameEvents.enemy_killed.emit(global_position, data)
	queue_free()


func _on_contact_area_body_entered(body: Node2D) -> void:
	if body == _player:
		_is_touching_player = true


func _on_contact_area_body_exited(body: Node2D) -> void:
	if body == _player:
		_is_touching_player = false

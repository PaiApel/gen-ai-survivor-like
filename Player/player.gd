class_name Player
extends CharacterBody2D
## The mage. Moves in eight directions from the move_* input actions.
## Spells fire on their own, so movement is the only player input.

signal died

@export var move_speed: float = 250.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var stats: PlayerStats = $PlayerStats
@onready var experience: Experience = $Experience
@onready var spell_holder: SpellHolder = $SpellHolder
@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	health_component.health_depleted.connect(_on_health_depleted)
	health_component.damaged.connect(_on_damaged)
	stats.stat_changed.connect(_on_stat_changed)


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(
			"move_left", "move_right", "move_up", "move_down"
	)
	velocity = direction * move_speed * stats.get_move_speed_multiplier()
	move_and_slide()
	_update_animation(direction)
	health_component.heal(stats.health_regen * health_component.max_health * delta)


func _update_animation(direction: Vector2) -> void:
	# The mage faces right. He keeps his last facing while standing still.
	if direction.x != 0.0:
		sprite.flip_h = direction.x < 0.0
	var animation: StringName = &"walk" if direction != Vector2.ZERO else &"idle"
	if sprite.animation != animation:
		sprite.play(animation)


## Plays the death animation and returns when it ends. Call it while the tree is
## paused: the sprite is set to keep animating through the pause.
func play_death() -> void:
	sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	sprite.play(&"death")
	await sprite.animation_finished


func _on_health_depleted() -> void:
	died.emit()
	GameEvents.player_died.emit()


func _on_damaged(amount: float) -> void:
	GameEvents.player_damaged.emit(amount)


func _on_stat_changed(stat: PlayerStats.Stat, amount: float) -> void:
	# Max health is the one stat stored outside PlayerStats, in HealthComponent.
	if stat == PlayerStats.Stat.MAX_HEALTH:
		health_component.increase_max_health(amount)

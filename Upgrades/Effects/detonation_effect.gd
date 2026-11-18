class_name DetonationEffect
extends UpgradeEffect
## Every Nth kill, the slain enemy bursts into a mana explosion that hurts the
## enemies around it. Kills caused by an explosion count toward the next one, so
## dense crowds can chain.

const EXPLOSION_FLASH_SCENE: PackedScene = preload("res://Upgrades/Effects/explosion_flash.tscn")

@export var kills_per_explosion: int = 10
@export var explosion_damage: float = 25.0
## In pixels, before the player's area multiplier.
@export var explosion_radius: float = 90.0

var _kill_count: int = 0


func _ready() -> void:
	GameEvents.enemy_killed.connect(_on_enemy_killed)


func _explode(center: Vector2) -> void:
	var radius: float = explosion_radius * player.stats.get_area_multiplier()
	var radius_squared: float = radius * radius
	var damage: float = explosion_damage * player.stats.get_damage_multiplier()
	# A distance check instead of an Area2D: enemies die inside physics callbacks,
	# where adding a physics node is not allowed. HealthComponent ignores hits on
	# enemies that are already dead, including the one that triggered this.
	for enemy: Enemy in get_tree().get_nodes_in_group("enemy"):
		if center.distance_squared_to(enemy.global_position) <= radius_squared:
			enemy.health_component.take_damage(damage)
	var flash: ExplosionFlash = EXPLOSION_FLASH_SCENE.instantiate()
	flash.setup(radius)
	add_child(flash)
	flash.global_position = center


func _on_enemy_killed(death_position: Vector2, _data: EnemyData) -> void:
	_kill_count += 1
	if _kill_count >= kills_per_explosion:
		# Reset first, because the kills the explosion causes arrive here too.
		_kill_count = 0
		_explode(death_position)

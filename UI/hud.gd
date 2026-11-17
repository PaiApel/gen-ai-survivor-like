class_name Hud
extends Control
## Shows the player's health, XP and level. It only reads from the player's
## components and never changes them.

@onready var _health_bar: ProgressBar = $Margin/Rows/HealthBar
@onready var _xp_bar: ProgressBar = $Margin/Rows/XpRow/XpBar
@onready var _level_label: Label = $Margin/Rows/XpRow/LevelLabel


func _ready() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player == null:
		push_error("Hud found no node in group 'player'. The bars will stay empty.")
	else:
		var health: HealthComponent = player.health_component
		var experience: Experience = player.experience
		health.health_changed.connect(_on_health_changed)
		experience.xp_changed.connect(_on_xp_changed)
		experience.leveled_up.connect(_on_leveled_up)
		# Signals only fire on change, so show the starting values by hand.
		_on_health_changed(health.current_health, health.max_health)
		_on_xp_changed(experience.current_xp, experience.get_xp_required())
		_on_leveled_up(experience.level)


func _on_health_changed(current_health: float, max_health: float) -> void:
	_health_bar.max_value = max_health
	_health_bar.value = current_health


func _on_xp_changed(current_xp: int, xp_required: int) -> void:
	_xp_bar.max_value = xp_required
	_xp_bar.value = current_xp


func _on_leveled_up(new_level: int) -> void:
	_level_label.text = "Lv %d" % new_level

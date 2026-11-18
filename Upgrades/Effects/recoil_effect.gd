class_name RecoilEffect
extends UpgradeEffect
## Taking a hit overcharges the player's spells: bonus damage for a short time.
## A hit during the bonus restarts the timer instead of stacking another bonus.

## Added to the damage bonus, so 0.3 is +30%.
@export var damage_bonus: float = 0.3
@export var duration_seconds: float = 3.0

var _is_active: bool = false

@onready var _timer: Timer = $Timer


func _ready() -> void:
	_timer.timeout.connect(_on_timer_timeout)
	GameEvents.player_damaged.connect(_on_player_damaged)


func _on_player_damaged(_amount: float) -> void:
	if not _is_active:
		_is_active = true
		player.stats.add_to_stat(PlayerStats.Stat.DAMAGE, damage_bonus)
	_timer.start(duration_seconds)


func _on_timer_timeout() -> void:
	_is_active = false
	player.stats.add_to_stat(PlayerStats.Stat.DAMAGE, -damage_bonus)

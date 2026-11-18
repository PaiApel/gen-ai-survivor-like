class_name LevelUpController
extends Node
## Runs the level-up flow: pauses the game, offers cards from the pool, applies
## the chosen card and resumes. Level-ups that arrive together are queued and
## shown one screen at a time.

@export var upgrade_pool: UpgradePool
@export var level_up_screen: LevelUpScreen

var _player: Player
var _pending_level_ups: int = 0
var _is_player_dead: bool = false


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		push_error("LevelUpController found no node in group 'player'.")
	elif upgrade_pool == null:
		push_error("LevelUpController needs an UpgradePool assigned.")
	elif level_up_screen == null:
		push_error("LevelUpController needs a LevelUpScreen assigned.")
	else:
		GameEvents.player_leveled_up.connect(_on_player_leveled_up)
		level_up_screen.upgrade_chosen.connect(_on_upgrade_chosen)
		_player.died.connect(_on_player_died)


func _show_next_offer() -> void:
	var offers: Array[UpgradeData] = upgrade_pool.draw(_player)
	if offers.is_empty():
		push_warning("UpgradePool had no available cards. Skipping this level-up.")
		_finish_current_level_up()
	else:
		get_tree().paused = true
		level_up_screen.open(offers)


func _finish_current_level_up() -> void:
	_pending_level_ups -= 1
	if _pending_level_ups > 0:
		_show_next_offer()
	else:
		level_up_screen.close()
		get_tree().paused = false


func _on_player_leveled_up(_new_level: int) -> void:
	if _is_player_dead:
		return
	_pending_level_ups += 1
	# Only the first level-up opens the screen. Later ones wait their turn.
	if _pending_level_ups == 1:
		_show_next_offer()


func _on_upgrade_chosen(upgrade: UpgradeData) -> void:
	upgrade.apply(_player)
	_finish_current_level_up()


func _on_player_died() -> void:
	# Main pauses the game and shows game over, so only clean up here.
	_is_player_dead = true
	_pending_level_ups = 0
	level_up_screen.close()

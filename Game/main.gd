extends Node2D
## Runs one play session: ends it when the player dies and handles restart.
## The run timer and win condition come in Milestone 2.

@onready var _game_over_screen: GameOverScreen = $UI/GameOverScreen


func _ready() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player == null:
		push_error("Main found no node in group 'player'. Game over will not trigger.")
	else:
		player.died.connect(_on_player_died)
	_game_over_screen.restart_requested.connect(_on_restart_requested)


func _on_player_died() -> void:
	get_tree().paused = true
	_game_over_screen.open()


func _on_restart_requested() -> void:
	get_tree().paused = false
	# A full reload gives a clean run without resetting each system by hand.
	get_tree().reload_current_scene()

extends Node2D
## Runs one play session: ends it when the player dies or the run clock runs
## out, and handles restart and the return to the main menu.

## UID of the main menu scene. A UID survives the file being moved or renamed. It is
## a string and not a PackedScene because the menu already holds this scene, and two
## scenes holding each other is a reference loop Godot rejects.
const MAIN_MENU_SCENE_UID: String = "uid://y1k1bfnon7n4"

@onready var _game_over_screen: GameOverScreen = $UI/GameOverScreen


func _ready() -> void:
	var player: Player = get_tree().get_first_node_in_group("player") as Player
	if player == null:
		push_error("Main found no node in group 'player'. Game over will not trigger.")
	else:
		player.died.connect(_on_player_died)
	GameEvents.run_won.connect(_on_run_won)
	_game_over_screen.restart_requested.connect(_on_restart_requested)
	_game_over_screen.menu_requested.connect(_on_menu_requested)


func _end_run(title_text: String) -> void:
	get_tree().paused = true
	_game_over_screen.open(title_text)


func _on_player_died() -> void:
	_end_run("You Died")


func _on_run_won() -> void:
	_end_run("You Survived")


func _on_restart_requested() -> void:
	get_tree().paused = false
	# A full reload gives a clean run without resetting each system by hand.
	get_tree().reload_current_scene()


func _on_menu_requested() -> void:
	# The end screen paused the tree. Unpause first, or the menu would load frozen.
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE_UID)

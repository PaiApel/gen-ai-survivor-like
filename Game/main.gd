extends Node2D
## Runs one play session: ends it when the player dies or the run clock runs
## out, handles restart and the return to the main menu, hides the mouse cursor
## except while a screen that needs it is open, and starts the gameplay music.

## UID of the main menu scene. A UID survives the file being moved or renamed. It is
## a string and not a PackedScene because the menu already holds this scene, and two
## scenes holding each other is a reference loop Godot rejects.
const MAIN_MENU_SCENE_UID: String = "uid://y1k1bfnon7n4"

## Set once the run ends, so a second ending in the same moment (the mage dying as
## the clock runs out, or two hits landing together) cannot open the screen twice.
var _is_run_over: bool = false
var _player: Player

@onready var _game_over_screen: GameOverScreen = $UI/GameOverScreen
@onready var _level_up_screen: LevelUpScreen = $UI/LevelUpScreen


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		push_error("Main found no node in group 'player'. Game over will not trigger.")
	else:
		_player.died.connect(_on_player_died)
	GameEvents.run_won.connect(_on_run_won)
	_game_over_screen.restart_requested.connect(_on_restart_requested)
	_game_over_screen.menu_requested.connect(_on_menu_requested)
	_level_up_screen.visibility_changed.connect(_update_cursor)
	_game_over_screen.visibility_changed.connect(_update_cursor)
	_update_cursor()
	var music: MusicPlayer = get_tree().get_first_node_in_group("music_player") as MusicPlayer
	if music == null:
		push_warning("Main found no node in group 'music_player', so there is no music.")
	else:
		music.play_gameplay()


func _exit_tree() -> void:
	# The main menu and any later scene need the cursor, so give it back on the way out.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Stops the world for the end screen. Returns false when the run already ended.
func _stop_run() -> bool:
	if _is_run_over:
		return false
	_is_run_over = true
	get_tree().paused = true
	return true


## Shows the mouse cursor only while the level-up cards or the end screen are open,
## and hides it during play. Hidden, not captured, so it still moves freely.
func _update_cursor() -> void:
	var needs_cursor: bool = _level_up_screen.visible or _game_over_screen.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if needs_cursor else Input.MOUSE_MODE_HIDDEN


func _on_player_died() -> void:
	if _stop_run():
		# The world is frozen, but the mage still plays his death before the screen opens.
		await _player.play_death()
		_game_over_screen.open("You Died")


func _on_run_won() -> void:
	if _stop_run():
		_game_over_screen.open("You Survived")


func _on_restart_requested() -> void:
	get_tree().paused = false
	# A full reload gives a clean run without resetting each system by hand.
	get_tree().reload_current_scene()


func _on_menu_requested() -> void:
	# The end screen paused the tree. Unpause first, or the menu would load frozen.
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE_UID)

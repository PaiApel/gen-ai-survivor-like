class_name MainMenu
extends Control
## The first screen of the game. Starts a run, shows how to play, or quits.

## The scene loaded when Play is pressed.
@export var game_scene: PackedScene

@onready var _menu_page: Control = $MenuPage
@onready var _how_to_play_page: Control = $HowToPlayPage
@onready var _play_button: Button = $MenuPage/Content/PlayButton
@onready var _how_to_play_button: Button = $MenuPage/Content/HowToPlayButton
@onready var _exit_button: Button = $MenuPage/Content/ExitButton
@onready var _back_button: Button = $HowToPlayPage/Content/BackButton
@onready var _settings_page: Control = $SettingsPage
@onready var _settings_button: Button = $MenuPage/Content/SettingsButton
@onready var _settings_back_button: Button = $SettingsPage/Content/BackButton
@onready var _master_volume_row: VolumeSliderRow = $SettingsPage/Content/Rows/MasterRow


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_how_to_play_button.pressed.connect(_on_how_to_play_button_pressed)
	_exit_button.pressed.connect(_on_exit_button_pressed)
	_back_button.pressed.connect(_on_back_button_pressed)
	_settings_button.pressed.connect(_on_settings_button_pressed)
	_settings_back_button.pressed.connect(_on_settings_back_button_pressed)
	_show_menu_page()
	var music: MusicPlayer = get_tree().get_first_node_in_group("music_player") as MusicPlayer
	if music == null:
		push_warning("MainMenu found no node in group 'music_player', so there is no menu music.")
	else:
		music.play_menu()


## Shows the button list and focuses Play, so Enter or Space starts a run.
func _show_menu_page() -> void:
	_how_to_play_page.hide()
	_settings_page.hide()
	_menu_page.show()
	_play_button.grab_focus()


func _show_how_to_play_page() -> void:
	_menu_page.hide()
	_how_to_play_page.show()
	_back_button.grab_focus()


## Shows the volume sliders and focuses the first, so the arrow keys work at once.
func _show_settings_page() -> void:
	_menu_page.hide()
	_settings_page.show()
	_master_volume_row.grab_slider_focus()


func _on_play_button_pressed() -> void:
	if game_scene == null:
		push_error("MainMenu has no game_scene set. Assign it in the Inspector.")
		return
	get_tree().change_scene_to_packed(game_scene)


func _on_how_to_play_button_pressed() -> void:
	_show_how_to_play_page()


func _on_exit_button_pressed() -> void:
	get_tree().quit()


func _on_back_button_pressed() -> void:
	_show_menu_page()


func _on_settings_button_pressed() -> void:
	_show_settings_page()


func _on_settings_back_button_pressed() -> void:
	_show_menu_page()

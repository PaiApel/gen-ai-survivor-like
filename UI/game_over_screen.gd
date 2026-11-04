class_name GameOverScreen
extends Control
## Shown when the player dies. It only asks for a restart through a signal and
## leaves what a restart means to its owner.

signal restart_requested

@onready var _restart_button: Button = $Center/Content/RestartButton


func _ready() -> void:
	_restart_button.pressed.connect(_on_restart_button_pressed)


## Shows the screen and focuses Restart, so Enter or Space works too.
func open() -> void:
	show()
	_restart_button.grab_focus()


func _on_restart_button_pressed() -> void:
	restart_requested.emit()

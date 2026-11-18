class_name GameOverScreen
extends Control
## Shown when a run ends, whether the player died or survived. It only asks for
## a restart through a signal and leaves what a restart means to its owner.

signal restart_requested

@onready var _title_label: Label = $Center/Content/TitleLabel
@onready var _restart_button: Button = $Center/Content/RestartButton


func _ready() -> void:
	_restart_button.pressed.connect(_on_restart_button_pressed)


## Shows the screen with [param title_text] as its heading and focuses Restart,
## so Enter or Space works too.
func open(title_text: String) -> void:
	_title_label.text = title_text
	show()
	_restart_button.grab_focus()


func _on_restart_button_pressed() -> void:
	restart_requested.emit()

class_name GameOverScreen
extends Control
## Shown when a run ends, whether the player died or survived. It shows the run's
## numbers and the final build, and only asks for a restart or a return to the main
## menu through signals, leaving what those mean to its owner.

signal restart_requested
signal menu_requested

@onready var _title_label: Label = $Center/Content/TitleLabel
@onready var _run_summary: RunSummary = $Center/Content/Panels/RunSummary
@onready var _build_summary: BuildSummary = $Center/Content/Panels/BuildSummary
@onready var _restart_button: Button = $Center/Content/Buttons/RestartButton
@onready var _main_menu_button: Button = $Center/Content/Buttons/MainMenuButton


func _ready() -> void:
	_restart_button.pressed.connect(_on_restart_button_pressed)
	_main_menu_button.pressed.connect(_on_main_menu_button_pressed)


## Shows the screen with [param title_text] as its heading and the run's numbers,
## and focuses Restart, so Enter or Space works too.
func open(title_text: String) -> void:
	_title_label.text = title_text
	_run_summary.refresh()
	_build_summary.refresh()
	show()
	_restart_button.grab_focus()


func _on_restart_button_pressed() -> void:
	restart_requested.emit()


func _on_main_menu_button_pressed() -> void:
	menu_requested.emit()

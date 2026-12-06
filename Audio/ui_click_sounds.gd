class_name UiClickSounds
extends Node
## Plays a click whenever any button in the game is pressed. It listens for every
## node that enters the scene tree and connects the buttons it finds, so no menu or
## screen needs click wiring of its own, and buttons added later are covered too.

@export var sfx_player: SfxPlayer
@export var click_cue: SfxCue


func _ready() -> void:
	if sfx_player == null:
		push_error("UiClickSounds needs an SfxPlayer assigned. Buttons will be silent.")
	else:
		get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		var button: BaseButton = node
		# A node that is moved to a new parent enters the tree again.
		if not button.pressed.is_connected(_on_button_pressed):
			button.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	sfx_player.play(click_cue)

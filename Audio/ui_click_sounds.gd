class_name UiClickSounds
extends Node
## Plays a click whenever any button in the game is pressed. It connects the buttons
## already in the scene tree, then listens for every node that enters it, so no menu
## or screen needs click wiring of its own and buttons added later are covered too.

@export var sfx_player: SfxPlayer
@export var click_cue: SfxCue


func _ready() -> void:
	if sfx_player == null:
		push_error("UiClickSounds needs an SfxPlayer assigned. Buttons will be silent.")
	else:
		get_tree().node_added.connect(_on_node_added)
		# The first scene (the main menu) can already be in the tree when this node starts
		# listening, and node_added only reports nodes that enter after that.
		for existing_node: Node in get_tree().root.find_children("*", "BaseButton", true, false):
			_connect_button(existing_node as BaseButton)


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_connect_button(node as BaseButton)


func _connect_button(button: BaseButton) -> void:
	# A node that is moved to a new parent enters the tree again, and a button found
	# by the first scan can also be reported by node_added, so never connect twice.
	if not button.pressed.is_connected(_on_button_pressed):
		button.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	sfx_player.play(click_cue)

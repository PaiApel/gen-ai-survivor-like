class_name VolumeSliderRow
extends HBoxContainer
## One row of the settings page: a bus's name, a slider and its percentage. It
## changes the bus volume through [AudioSettings] while the slider moves, and has
## it saved when the player lets go or leaves the slider.

## The audio bus this row controls. It must be one [AudioSettings] knows.
@export var bus_name: StringName = &"Master"
## The name shown on the row.
@export var title: String = "Master"

var _audio_settings: AudioSettings

@onready var _name_label: Label = $NameLabel
@onready var _slider: HSlider = $Slider
@onready var _percent_label: Label = $PercentLabel


func _ready() -> void:
	_name_label.text = title
	_audio_settings = get_tree().get_first_node_in_group("audio_settings") as AudioSettings
	if _audio_settings == null:
		push_error("VolumeSliderRow found no node in group 'audio_settings'. Slider disabled.")
		_slider.editable = false
	else:
		# The value is set before connecting, so showing the saved volume doesn't set it again.
		_slider.value = _audio_settings.get_volume(bus_name)
		_update_percent_label(_slider.value)
		_slider.value_changed.connect(_on_slider_value_changed)
		_slider.drag_ended.connect(_on_slider_drag_ended)
		# Keyboard changes never end a drag, so leaving the slider saves them.
		_slider.focus_exited.connect(_audio_settings.save)


## Puts keyboard focus on the slider, so the arrow keys work as soon as its page opens.
func grab_slider_focus() -> void:
	_slider.grab_focus()


func _update_percent_label(volume: float) -> void:
	_percent_label.text = "%d%%" % roundi(volume * 100.0)


func _on_slider_value_changed(value: float) -> void:
	_audio_settings.set_volume(bus_name, value)
	_update_percent_label(value)


func _on_slider_drag_ended(_value_changed: bool) -> void:
	_audio_settings.save()

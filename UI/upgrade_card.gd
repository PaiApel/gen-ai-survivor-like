class_name UpgradeCard
extends Button
## One selectable card on the level-up screen. It shows an upgrade and reports
## when it is pressed.

signal chosen(upgrade: UpgradeData)

var _upgrade: UpgradeData

@onready var _name_label: Label = $Margin/Rows/NameLabel
@onready var _description_label: Label = $Margin/Rows/DescriptionLabel


func _ready() -> void:
	pressed.connect(_on_pressed)


## Fills the card with [param upgrade]'s name and description.
func show_upgrade(upgrade: UpgradeData) -> void:
	_upgrade = upgrade
	_name_label.text = upgrade.display_name
	_description_label.text = upgrade.description


func _on_pressed() -> void:
	chosen.emit(_upgrade)

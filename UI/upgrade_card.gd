class_name UpgradeCard
extends Button
## One selectable card on the level-up screen. It shows an upgrade and reports
## when it is pressed.

signal chosen(upgrade: UpgradeData)

var _upgrade: UpgradeData

@onready var _icon: TextureRect = get_node_or_null("Margin/Rows/Icon") as TextureRect
@onready var _name_label: Label = $Margin/Rows/NameLabel
@onready var _description_label: Label = $Margin/Rows/DescriptionLabel


func _ready() -> void:
	if _icon == null:
		push_warning("UpgradeCard has no 'Margin/Rows/Icon' TextureRect. Cards will show no icon.")
	pressed.connect(_on_pressed)


## Fills the card with [param upgrade]'s icon, name and description. The icon is
## hidden while the upgrade has none.
func show_upgrade(upgrade: UpgradeData) -> void:
	_upgrade = upgrade
	if _icon != null:
		_icon.texture = upgrade.icon
		_icon.visible = upgrade.icon != null
	_name_label.text = upgrade.display_name
	_description_label.text = upgrade.description


func _on_pressed() -> void:
	chosen.emit(_upgrade)

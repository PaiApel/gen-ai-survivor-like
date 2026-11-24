class_name LevelUpScreen
extends Control
## Shows the cards offered at a level-up and reports which one was picked. It
## leaves pausing, drawing cards and applying the pick to its owner.

signal upgrade_chosen(upgrade: UpgradeData)

@onready var _card_row: HBoxContainer = $Center/Content/Cards
@onready var _build_summary: BuildSummary = $Center/Content/BuildSummary


func _ready() -> void:
	for card: UpgradeCard in _card_row.get_children():
		card.chosen.connect(_on_card_chosen)


## Shows one card per entry in [param offers] and focuses the first, so the
## arrow keys and Enter work. Unused cards stay hidden. The build summary is
## refreshed, so it shows the player's build as it is before the pick.
func open(offers: Array[UpgradeData]) -> void:
	var cards: Array[Node] = _card_row.get_children()
	for i: int in cards.size():
		var card: UpgradeCard = cards[i] as UpgradeCard
		card.visible = i < offers.size()
		if card.visible:
			card.show_upgrade(offers[i])
	_build_summary.refresh()
	show()
	(cards[0] as UpgradeCard).grab_focus()


func close() -> void:
	hide()


func _on_card_chosen(upgrade: UpgradeData) -> void:
	upgrade_chosen.emit(upgrade)

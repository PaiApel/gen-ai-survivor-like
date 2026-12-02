class_name SpellStrip
extends VBoxContainer
## The HUD's spell display: one slot for each of the player's spell slots, and under
## them a chip for every fusion the player could do right now. A chip names the two
## spells, not the result. It only reads from other nodes, and refreshes when the
## player's spells change.

var _player: Player
var _upgrade_pool: UpgradePool

@onready var _slots: HBoxContainer = $Slots
@onready var _fuse_row: HBoxContainer = $FuseRow
@onready var _fuse_chips: HBoxContainer = $FuseRow/Chips


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	_upgrade_pool = get_tree().get_first_node_in_group("upgrade_pool") as UpgradePool
	if _player == null:
		push_error("SpellStrip found no node in group 'player'. The slots will stay empty.")
	else:
		if _upgrade_pool == null:
			push_error(
					"SpellStrip found no node in group 'upgrade_pool'. "
					+ "Ready fusions won't be shown."
			)
		if _player.spell_holder.max_slots != _slots.get_child_count():
			push_warning("SpellStrip has %d slots but the SpellHolder has %d." % [
					_slots.get_child_count(), _player.spell_holder.max_slots
			])
		_player.spell_holder.spells_changed.connect(_refresh)
		# The signal only fires on change, and the holder adds the starting spell
		# before this node exists, so show the starting state by hand.
		_refresh()


func _refresh() -> void:
	var spells: Array[Spell] = _player.spell_holder.get_spells()
	var slots: Array[Node] = _slots.get_children()
	for i: int in slots.size():
		var spell: Spell = null
		if i < spells.size():
			spell = spells[i]
		(slots[i] as SpellSlot).show_spell(spell)
	_refresh_fusions()


## Rebuilds the chips, one for each fusion that is ready, and hides the row when
## there are none.
func _refresh_fusions() -> void:
	for chip: Node in _fuse_chips.get_children():
		_fuse_chips.remove_child(chip)
		chip.queue_free()
	var ready: Array[FusionRecipe] = []
	if _upgrade_pool != null:
		ready = _upgrade_pool.get_ready_fusions(_player)
	_fuse_row.visible = not ready.is_empty()
	for recipe: FusionRecipe in ready:
		_fuse_chips.add_child(_build_chip("%s + %s" % [
				recipe.spell_a.display_name, recipe.spell_b.display_name
		]))


## The number of chips changes at runtime, so they are built here and not in the scene.
func _build_chip(text: String) -> PanelContainer:
	var chip: PanelContainer = PanelContainer.new()
	chip.theme_type_variation = &"ChipPanel"
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label: Label = Label.new()
	label.text = text
	chip.add_child(label)
	return chip

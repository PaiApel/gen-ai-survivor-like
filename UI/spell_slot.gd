class_name SpellSlot
extends PanelContainer
## One slot of the HUD spell strip. Shows the spell it holds (its icon, or its name
## while it has none, with a color bar and level pips), or a dimmed "Empty" look.
## It only displays.

const PIP_FILLED_COLOR: Color = Color(0.95, 0.95, 0.95, 1.0)
const PIP_EMPTY_COLOR: Color = Color(0.95, 0.95, 0.95, 0.25)
const EMPTY_ALPHA: float = 0.35

@onready var _color_bar: ColorRect = $Margin/Rows/ColorBar
@onready var _icon: TextureRect = $Margin/Rows/Icon
@onready var _name_label: Label = $Margin/Rows/NameLabel
@onready var _pips: HBoxContainer = $Margin/Rows/Pips


## Shows [param spell] in this slot, or the empty look when it is null.
func show_spell(spell: Spell) -> void:
	if spell == null:
		_show_empty()
	else:
		_show_held(spell)


func _show_empty() -> void:
	modulate.a = EMPTY_ALPHA
	_color_bar.color = Color.TRANSPARENT
	_icon.hide()
	_name_label.show()
	_name_label.text = "Empty"
	# Faded instead of hidden, so an empty slot keeps the height of a held one.
	_pips.modulate.a = 0.0


func _show_held(spell: Spell) -> void:
	var data: SpellData = spell.base_data
	modulate.a = 1.0
	_pips.modulate.a = 1.0
	_color_bar.color = data.color
	_icon.texture = data.icon
	_icon.visible = data.icon != null
	_name_label.visible = data.icon == null
	_name_label.text = data.display_name
	_show_level(spell.level, data.max_level)


## Fills one pip per level reached and shows an empty pip for each level left.
func _show_level(level: int, max_level: int) -> void:
	var pips: Array[Node] = _pips.get_children()
	if max_level > pips.size():
		push_warning("SpellSlot has %d pips but a spell has max level %d." % [
				pips.size(), max_level
		])
	for i: int in pips.size():
		var pip: ColorRect = pips[i] as ColorRect
		pip.visible = i < max_level
		pip.color = PIP_FILLED_COLOR if i < level else PIP_EMPTY_COLOR

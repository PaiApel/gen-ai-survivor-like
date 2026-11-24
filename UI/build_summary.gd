class_name BuildSummary
extends PanelContainer
## The level-up screen's view of the player's build: the current stat totals and the
## unique effects taken so far, each showing its description on hover. It only reads
## from the player. Call [method refresh] each time the screen opens.

var _player: Player

@onready var _max_health_value: Label = $Margin/Columns/StatsColumn/Grid/MaxHealthValue
@onready var _regen_value: Label = $Margin/Columns/StatsColumn/Grid/RegenValue
@onready var _move_speed_value: Label = $Margin/Columns/StatsColumn/Grid/MoveSpeedValue
@onready var _pickup_range_value: Label = $Margin/Columns/StatsColumn/Grid/PickupRangeValue
@onready var _damage_value: Label = $Margin/Columns/StatsColumn/Grid/DamageValue
@onready var _cooldown_value: Label = $Margin/Columns/StatsColumn/Grid/CooldownValue
@onready var _area_value: Label = $Margin/Columns/StatsColumn/Grid/AreaValue
@onready var _effects_list: HBoxContainer = $Margin/Columns/EffectsColumn/EffectsList
@onready var _no_effects_label: Label = $Margin/Columns/EffectsColumn/NoEffectsLabel


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		push_error("BuildSummary found no node in group 'player'. It will stay empty.")


## Reads the player's current stats and effects into the panel.
func refresh() -> void:
	if _player != null:
		_refresh_stats()
		_refresh_effects()


func _refresh_stats() -> void:
	var stats: PlayerStats = _player.stats
	_max_health_value.text = "%d" % roundi(_player.health_component.max_health)
	_regen_value.text = "%.1f%% / s" % (stats.health_regen * 100.0)
	_move_speed_value.text = _format_bonus(stats.get_move_speed_multiplier())
	_pickup_range_value.text = "%d" % roundi(stats.pickup_range)
	_damage_value.text = _format_bonus(stats.get_damage_multiplier())
	_cooldown_value.text = _format_cooldown(stats.get_cooldown_multiplier())
	_area_value.text = _format_bonus(stats.get_area_multiplier())


## Lists the effects the player has, in the order they were taken.
func _refresh_effects() -> void:
	for entry: Node in _effects_list.get_children():
		_effects_list.remove_child(entry)
		entry.queue_free()
	var effect_count: int = 0
	for child: Node in _player.get_children():
		var effect: UpgradeEffect = child as UpgradeEffect
		if effect != null and effect.upgrade != null:
			_effects_list.add_child(_build_effect_entry(effect.upgrade))
			effect_count += 1
	_no_effects_label.visible = effect_count == 0


## One effect: its icon (or its name while it has none), with its description as the
## hover tooltip. The effects taken change at runtime, so entries are built here and
## not in the scene.
func _build_effect_entry(upgrade: UpgradeData) -> PanelContainer:
	var entry: PanelContainer = PanelContainer.new()
	var content: Control
	if upgrade.icon != null:
		var icon: TextureRect = TextureRect.new()
		icon.texture = upgrade.icon
		icon.custom_minimum_size = Vector2(32.0, 32.0)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		content = icon
		# With only an icon showing, the tooltip also has to name the effect.
		entry.tooltip_text = "%s\n%s" % [upgrade.display_name, upgrade.description]
	else:
		var label: Label = Label.new()
		label.text = upgrade.display_name
		content = label
		entry.tooltip_text = upgrade.description
	# The entry itself catches the mouse, so the tooltip shows over its whole area.
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entry.add_child(content)
	return entry


## "+35%" for a multiplier of 1.35 and "-10%" for 0.9.
func _format_bonus(multiplier: float) -> String:
	return "%+d%%" % roundi((multiplier - 1.0) * 100.0)


## The cooldown cut and its cap, such as "-40% (max -75%)".
func _format_cooldown(multiplier: float) -> String:
	var cut: int = roundi((1.0 - multiplier) * 100.0)
	var max_cut: int = roundi((1.0 - PlayerStats.MIN_COOLDOWN_MULTIPLIER) * 100.0)
	return "-%d%% (max -%d%%)" % [cut, max_cut]

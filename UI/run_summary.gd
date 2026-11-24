class_name RunSummary
extends PanelContainer
## The end screen's numbers for the run: time survived, level reached, enemies killed
## (with a breakdown by type the player can open) and the spells they ended with.
## It only reads. Call [method refresh] each time the screen opens.

var _player: Player
var _run_clock: RunClock
var _run_stats: RunStats

@onready var _time_value: Label = $Margin/Content/Grid/TimeValue
@onready var _level_value: Label = $Margin/Content/Grid/LevelValue
@onready var _kills_value: Label = $Margin/Content/Grid/KillsValue
@onready var _kills_toggle: Button = $Margin/Content/KillsToggle
@onready var _kills_list: GridContainer = $Margin/Content/KillsList
@onready var _spells_list: VBoxContainer = $Margin/Content/SpellsList


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	_run_clock = get_tree().get_first_node_in_group("run_clock") as RunClock
	_run_stats = get_tree().get_first_node_in_group("run_stats") as RunStats
	if _player == null:
		push_error("RunSummary found no node in group 'player'. It will stay empty.")
	if _run_clock == null:
		push_error("RunSummary found no node in group 'run_clock'. It will stay empty.")
	if _run_stats == null:
		push_error("RunSummary found no node in group 'run_stats'. It will stay empty.")
	_kills_toggle.toggled.connect(_on_kills_toggle_toggled)


## Reads the run's numbers into the panel. The kills breakdown starts closed.
func refresh() -> void:
	if _player == null or _run_clock == null or _run_stats == null:
		return
	_time_value.text = "%s / %s" % [
			_format_time(_run_clock.elapsed_seconds),
			_format_time(_run_clock.duration_seconds),
	]
	_level_value.text = "%d" % _player.experience.level
	_kills_value.text = "%d" % _run_stats.total_kills
	_refresh_kills_list()
	_refresh_spells()


## One row per enemy type that was killed. The rows are built here and not in the
## scene, since which types were killed changes every run.
func _refresh_kills_list() -> void:
	_clear_children(_kills_list)
	var killed_types: Array[EnemyData] = _run_stats.get_killed_types()
	for data: EnemyData in killed_types:
		var name_label: Label = Label.new()
		name_label.text = _get_enemy_name(data)
		_kills_list.add_child(name_label)
		var count_label: Label = Label.new()
		count_label.text = "%d" % _run_stats.get_kills(data)
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_kills_list.add_child(count_label)
	# Nothing to open when nothing was killed.
	_kills_toggle.disabled = killed_types.is_empty()
	_kills_toggle.set_pressed_no_signal(false)
	_set_breakdown_shown(false)


## The spells in the player's slots with their levels. Built here since the number
## of spells changes.
func _refresh_spells() -> void:
	_clear_children(_spells_list)
	for spell: Spell in _player.spell_holder.get_spells():
		var label: Label = Label.new()
		label.text = "%s  Lv %d" % [spell.base_data.display_name, spell.level]
		_spells_list.add_child(label)


func _set_breakdown_shown(is_shown: bool) -> void:
	_kills_list.visible = is_shown
	_kills_toggle.text = "Hide kills by enemy" if is_shown else "Show kills by enemy"


func _get_enemy_name(data: EnemyData) -> String:
	if data.display_name.is_empty():
		push_warning("An EnemyData has no display_name. Set it in its .tres.")
		return "Unnamed enemy"
	return data.display_name


## Removed from the tree first, so the old rows are gone before the new ones are
## added in the same frame.
func _clear_children(container: Container) -> void:
	for child: Node in container.get_children():
		container.remove_child(child)
		child.queue_free()


## "8:42" for 522.7 seconds.
func _format_time(seconds: float) -> String:
	var whole_seconds: int = floori(seconds)
	return "%d:%02d" % [floori(whole_seconds / 60.0), whole_seconds % 60]


func _on_kills_toggle_toggled(is_pressed: bool) -> void:
	_set_breakdown_shown(is_pressed)

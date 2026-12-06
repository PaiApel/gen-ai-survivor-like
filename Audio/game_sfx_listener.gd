class_name GameSfxListener
extends Node
## Plays a sound effect for each gameplay event announced on [GameEvents], so the
## systems that cause those events never need to know about sound.

@export var sfx_player: SfxPlayer

@export_group("Cues")
@export var shard_pickup_cue: SfxCue
@export var enemy_kill_cue: SfxCue
@export var player_hurt_cue: SfxCue
@export var level_up_cue: SfxCue
@export var fuse_cue: SfxCue
@export var death_cue: SfxCue
@export var win_cue: SfxCue


func _ready() -> void:
	if sfx_player == null:
		push_error("GameSfxListener needs an SfxPlayer assigned. No game sounds will play.")
	else:
		_warn_about_missing_cues()
		GameEvents.shard_collected.connect(_on_shard_collected)
		GameEvents.enemy_killed.connect(_on_enemy_killed)
		GameEvents.player_damaged.connect(_on_player_damaged)
		GameEvents.player_leveled_up.connect(_on_player_leveled_up)
		GameEvents.spell_fused.connect(_on_spell_fused)
		GameEvents.player_died.connect(_on_player_died)
		GameEvents.run_won.connect(_on_run_won)


## Reports every cue that has no sound once at start, because [method SfxPlayer.play]
## skips such a cue quietly and would otherwise hide a setup mistake.
func _warn_about_missing_cues() -> void:
	var cues: Dictionary[StringName, SfxCue] = {
		&"shard_pickup_cue": shard_pickup_cue,
		&"enemy_kill_cue": enemy_kill_cue,
		&"player_hurt_cue": player_hurt_cue,
		&"level_up_cue": level_up_cue,
		&"fuse_cue": fuse_cue,
		&"death_cue": death_cue,
		&"win_cue": win_cue,
	}
	for cue_name: StringName in cues:
		var cue: SfxCue = cues[cue_name]
		if cue == null or cue.stream == null:
			push_warning("GameSfxListener has no sound for '%s'." % cue_name)


func _on_shard_collected(_xp_value: int) -> void:
	sfx_player.play(shard_pickup_cue)


func _on_enemy_killed(_death_position: Vector2, _data: EnemyData) -> void:
	sfx_player.play(enemy_kill_cue)


func _on_player_damaged(_amount: float) -> void:
	sfx_player.play(player_hurt_cue)


func _on_player_leveled_up(_new_level: int) -> void:
	sfx_player.play(level_up_cue)


func _on_spell_fused(_result: SpellData) -> void:
	sfx_player.play(fuse_cue)


func _on_player_died() -> void:
	sfx_player.play(death_cue)


func _on_run_won() -> void:
	sfx_player.play(win_cue)

class_name SpellData
extends Resource
## Stats and behavior of one spell. A new spell is a new .tres of this resource.

@export var display_name: String = ""
## What the spell does when it fires. Pick a SpellBehavior resource here.
@export var behavior: SpellBehavior
@export var damage: float = 10.0
## Seconds between shots.
@export var cooldown: float = 1.0
@export var projectile_count: int = 1
## Size multiplier for what the spell spawns.
@export var area: float = 1.0
@export var projectile_speed: float = 400.0
## How many enemies a projectile passes through before disappearing.
## Projectiles only. 0 means it disappears on the first hit.
@export var pierce: int = 0
@export var max_level: int = 5
## Placeholder tint until spells get real art.
@export var color: Color = Color.WHITE

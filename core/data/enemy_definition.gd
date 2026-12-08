class_name EnemyDefinition
extends Resource
## Data description of one enemy kind.

@export var id: StringName = &""
@export var display_name: String = ""
@export var max_health: int = 30
@export var speed: float = 60.0
@export var damage: int = 8
@export var attack_interval: float = 1.2
@export var is_undead: bool = true

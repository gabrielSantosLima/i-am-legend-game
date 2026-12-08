class_name ResearchDefinition
extends Resource
## Data description of one research step. Instances live in res://data/research.

@export var id: StringName = &""
@export var title: String = ""
@export_multiline var description: String = ""
@export var day_minutes: int = 60
@export var book_speed_bonus: float = 0.25
@export var requires: Array[StringName] = []
@export var unlocks: Array[StringName] = []

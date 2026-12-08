class_name Health
extends Node
## Reusable health component. Any actor that can be damaged owns one.

signal changed(current: int, maximum: int)
signal damaged(amount: int, source: Node)
signal died

@export var max_health: int = 100

var current: int = 0


func _ready() -> void:
	current = max_health
	changed.emit(current, max_health)


func take_damage(amount: int, source: Node = null) -> int:
	if amount <= 0 or is_dead():
		return 0
	var applied := mini(amount, current)
	current -= applied
	damaged.emit(applied, source)
	changed.emit(current, max_health)
	if current <= 0:
		died.emit()
	return applied


func heal(amount: int) -> int:
	if amount <= 0 or is_dead():
		return 0
	var before := current
	current = mini(current + amount, max_health)
	changed.emit(current, max_health)
	return current - before


func is_dead() -> bool:
	return current <= 0


func ratio() -> float:
	if max_health <= 0:
		return 0.0
	return float(current) / float(max_health)

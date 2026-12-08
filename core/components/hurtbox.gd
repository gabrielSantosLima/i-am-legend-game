class_name Hurtbox
extends Area2D
## Receives hits and forwards them to a Health component.

signal hit_received(amount: int, source: Node)

@export var health_path: NodePath

var _health: Health


func _ready() -> void:
	if health_path != NodePath():
		_health = get_node_or_null(health_path) as Health
	if _health == null and owner != null:
		_health = owner.get_node_or_null("Health") as Health


func receive_hit(amount: int, source: Node = null) -> void:
	hit_received.emit(amount, source)
	if _health != null:
		_health.take_damage(amount, source)

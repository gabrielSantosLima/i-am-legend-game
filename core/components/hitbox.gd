class_name Hitbox
extends Area2D
## Deals damage to Hurtbox areas when strike() is called. A single strike hits
## each hurtbox at most once.

@export var damage: int = 10


func strike(source: Node = null) -> int:
	var hits := 0
	for area: Area2D in get_overlapping_areas():
		if area is Hurtbox:
			(area as Hurtbox).receive_hit(damage, source)
			hits += 1
	return hits

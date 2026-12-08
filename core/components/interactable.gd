class_name Interactable
extends Area2D
## Marks a world object as interactable. Interaction logic stays with the actor.

signal interacted(by: Node)

@export var prompt: String = "Interact"


func interact(by: Node = null) -> void:
	interacted.emit(by)

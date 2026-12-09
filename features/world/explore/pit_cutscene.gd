extends Node2D
## Narrative beat after the library: the great pit of the dead.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		Router.goto("res://features/world/explore/hill.tscn")

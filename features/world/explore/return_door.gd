extends Area2D
## Edge of a region that leads to another region.

const DOOR_TEXTURE := preload("res://assets/environment/openings/door_wood.png")

@export var target_scene := "res://features/tutorial/tutorial.tscn"
@export var prompt := "E  Return to the street"
@export var requires_key := false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var sprite := Sprite2D.new()
	sprite.texture = DOOR_TEXTURE
	sprite.centered = false
	sprite.position = Vector2(-16, -64)
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 90)
	shape.shape = rect
	shape.position = Vector2(0, -45)
	add_child(shape)
	if requires_key:
		prompt = "Locked - find the library key"


func interact(by: Node) -> void:
	if requires_key and not GameState.is_researched("library_key"):
		Events.interaction_prompt_changed.emit("The library is locked. Study the key first.")
		return
	var back: bool = get_meta("back", false)
	GameState.remember_exit_x(
		get_tree().current_scene.scene_file_path, (by as Node2D).global_position.x
	)
	GameState.set_flag("region_entry", "right" if back else "left")
	Router.goto(target_scene)

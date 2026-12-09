extends Area2D
## Door that enters an interior with W. The prompt is read by the player.

@export var target_scene := "res://features/world/explore/market.tscn"
@export var prompt := "W  Enter"
@export var requires_key := false


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(56, 90)
	shape.shape = rect
	shape.position = Vector2(0, -45)
	add_child(shape)
	if requires_key:
		prompt = "W  Enter the library"


func interact(_by: Node) -> void:
	if requires_key and not GameState.is_researched("library_key"):
		Events.interaction_prompt_changed.emit("The library is locked. Study the key first.")
		return
	GameState.set_flag("region_entry", "left")
	Router.goto(target_scene)

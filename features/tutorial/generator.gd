extends Area2D
## Fuel generator. Press E to add one fuel can and keep the barricades powered.

var prompt := "E  Add fuel (1)"


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/environment/props/generator.png")
	sprite.centered = false
	sprite.position = Vector2(-16, -40)
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 44)
	shape.shape = rect
	add_child(shape)


func interact(_by: Node) -> void:
	if GameState.resource_amount("fuel") <= 0:
		return
	GameState.spend_resources({"fuel": 1})
	GameState.set_flag("generator_time", float(GameState.get_flag("generator_time", 0.0)) + 90.0)
	Events.power_changed.emit(true)

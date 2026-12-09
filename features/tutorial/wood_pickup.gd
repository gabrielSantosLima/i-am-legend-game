extends Area2D
## Generic world pickup. Press E to collect the configured resource.

@export var resource_id := "wood"
@export var amount := 2
@export var texture_path := "res://assets/environment/props/wood_pile.png"

var prompt := "E  Collect"


func _ready() -> void:
	prompt = "E  Collect %s" % resource_id
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var texture: Texture2D = load(texture_path)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.position = Vector2(-texture.get_width() / 2.0, -texture.get_height())
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(maxf(texture.get_width(), 24), maxf(texture.get_height(), 24))
	shape.shape = rect
	shape.position = Vector2(0, -rect.size.y / 2.0)
	add_child(shape)


func interact(_by: Node) -> void:
	GameState.add_resource(resource_id, amount)
	AudioManager.play_effect("pickup")
	queue_free()

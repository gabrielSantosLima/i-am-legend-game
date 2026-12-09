extends Area2D
## A downed vampire in the first market. Staking it teaches the stake.

const TEXTURE := preload("res://assets/characters/vampire/vampire_burn_03.png")

var prompt := ""


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	var sprite := Sprite2D.new()
	sprite.texture = TEXTURE
	sprite.centered = false
	sprite.position = Vector2(-TEXTURE.get_width() / 2.0, -TEXTURE.get_height())
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(48, 24)
	shape.shape = rect
	shape.position = Vector2(0, -12)
	add_child(shape)


func _process(_delta: float) -> void:
	prompt = "E  Stake the vampire" if GameState.resource_amount("stakes") > 0 else "Find a stake"


func interact(_by: Node) -> void:
	if not GameState.spend_resources({"stakes": 1}):
		Events.interaction_prompt_changed.emit("You need a stake.")
		return
	AudioManager.play_effect("swing")
	Events.objective_changed.emit("The vampire is dead. A stake ends it.")
	queue_free()

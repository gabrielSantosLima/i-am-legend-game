extends Area2D
## Fuel generator. Press E to add one fuel can and keep the barricades powered.
## Vampires can destroy it; when it falls, the house is lost.

signal destroyed

const MAX_HEALTH := 100.0
const BAR_WIDTH := 32.0

var prompt := "E  Add fuel (1)"
var health := MAX_HEALTH
var _bar_fill: ColorRect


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
	var bar_back := ColorRect.new()
	bar_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_back.position = Vector2(-16, -48)
	bar_back.size = Vector2(BAR_WIDTH, 4)
	bar_back.color = Color("1a1f2a")
	add_child(bar_back)
	_bar_fill = ColorRect.new()
	_bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_fill.position = Vector2(-16, -48)
	_bar_fill.size = Vector2(BAR_WIDTH, 4)
	_bar_fill.color = Color("6fbf73")
	add_child(_bar_fill)


func interact(_by: Node) -> void:
	if GameState.resource_amount("fuel") <= 0:
		Events.objective_changed.emit("The generator needs fuel. Find a fuel can.")
		return
	GameState.spend_resources({"fuel": 1})
	GameState.set_flag("generator_time", float(GameState.get_flag("generator_time", 0.0)) + 90.0)
	Events.power_changed.emit(true)
	Events.objective_changed.emit("Generator refueled: 90 seconds of power.")


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = maxf(health - amount, 0.0)
	_bar_fill.size.x = BAR_WIDTH * health / MAX_HEALTH
	AudioManager.play_effect("generator_hit")
	if health <= 0.0:
		destroyed.emit()

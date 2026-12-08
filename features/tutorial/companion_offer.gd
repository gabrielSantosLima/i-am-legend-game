extends Area2D
## A future ally waiting on the street. Press E to recruit.

@export var kind := "dog"

var prompt := "E  Pet the dog"
var _sprite: Sprite2D
var _player: Node2D


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	prompt = "E  Talk to Ruth" if kind == "ruth" else "E  Pet the dog"
	var path := (
		"res://assets/characters/ruth/ruth_idle_00.png"
		if kind == "ruth"
		else "res://assets/characters/dog/dog_idle_00.png"
	)
	_sprite = Sprite2D.new()
	_sprite.texture = load(path)
	_sprite.position = Vector2(0, -32 if kind == "dog" else -48)
	add_child(_sprite)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 64)
	shape.shape = rect
	shape.position = Vector2(0, -32)
	add_child(shape)


func setup(target: Node2D) -> void:
	_player = target


func interact(_by: Node) -> void:
	var flag := "has_ruth" if kind == "ruth" else "has_dog"
	GameState.set_flag(flag, true)
	if kind == "ruth":
		GameState.set_flag("ruth_day", GameClock.cycle.day_index)
	var parent := get_parent()
	var ally := Node2D.new()
	ally.set_script(load("res://features/tutorial/ally.gd"))
	ally.kind = kind
	ally.setup(_player)
	parent.add_child(ally)
	ally.position = position
	Events.objective_changed.emit("Ruth joined you." if kind == "ruth" else "The dog follows you.")
	queue_free()

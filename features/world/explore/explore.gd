extends Node2D
## Lightweight explorable location: market, library or cremation pit.

const PICKUP_SCRIPT := preload("res://features/tutorial/wood_pickup.gd")
const RETURN_SCRIPT := preload("res://features/world/explore/return_door.gd")

@export var kind := "market"


func _ready() -> void:
	_build_background()
	_build_props()
	_build_pickups()
	_build_return()
	var player: CharacterBody2D = $Player
	player.position = Vector2(120, 300)
	player.get_node("Camera2D").limit_left = 0
	player.get_node("Camera2D").limit_top = 0
	player.get_node("Camera2D").limit_right = 640
	player.get_node("Camera2D").limit_bottom = 360
	Events.phase_changed.connect(_on_phase_changed)
	_on_phase_changed(int(GameClock.cycle.phase()))


func _on_phase_changed(phase: int) -> void:
	var night := phase == DayCycle.Phase.NIGHT
	var target := Color(0.38, 0.42, 0.56) if night else Color.WHITE
	var tween := create_tween()
	tween.tween_property($CanvasModulate, "color", target, 1.5)


func _build_background() -> void:
	if kind == "pit":
		_add_sprite("res://assets/environment/scenes/forest_day.png", Vector2.ZERO, -20)
		_add_tile("res://assets/environment/tiles/tile_pit_ground_01.png", Rect2(0, 300, 640, 60))
	else:
		var wall := "tile_market_wall_01" if kind == "market" else "tile_library_wall_01"
		var floor_name := "tile_market_floor_01" if kind == "market" else "tile_library_floor_01"
		_add_tile("res://assets/environment/tiles/%s.png" % wall, Rect2(0, 60, 640, 240))
		_add_tile("res://assets/environment/tiles/%s.png" % floor_name, Rect2(0, 300, 640, 60))
		_add_sprite("res://assets/environment/tiles/tile_house_ceiling_01.png", Vector2.ZERO, -20)
	_add_collision(Rect2(0, 300, 640, 60))
	_add_collision(Rect2(-20, 0, 20, 360))
	_add_collision(Rect2(640, 0, 20, 360))


func _build_props() -> void:
	if kind == "market":
		for x in [220.0, 330.0, 440.0]:
			_add_sprite("res://assets/environment/props/market_shelf.png", Vector2(x, 252), -5)
		_add_sprite("res://assets/environment/props/market_counter.png", Vector2(180, 276), -5)
		_add_sprite("res://assets/environment/props/register.png", Vector2(200, 260), -5)
		_add_sprite("res://assets/environment/props/cart.png", Vector2(520, 276), -5)
		_add_sprite("res://assets/environment/props/crate.png", Vector2(560, 268), -5)
	elif kind == "library":
		for x in [120.0, 220.0, 320.0, 420.0]:
			_add_sprite("res://assets/environment/props/bookshelf.png", Vector2(x, 252), -5)
		_add_sprite("res://assets/environment/props/ladder.png", Vector2(500, 236), -5)
		_add_sprite("res://assets/environment/props/library_table.png", Vector2(300, 276), -5)
		_add_sprite("res://assets/environment/props/catalog.png", Vector2(380, 268), -5)
		_add_sprite("res://assets/environment/props/newspaper.png", Vector2(250, 284), -5)
	else:
		_add_sprite("res://assets/environment/props/ash_mound.png", Vector2(120, 284), -6)
		_add_sprite("res://assets/environment/props/ash_mound.png", Vector2(420, 284), -6)
		_add_sprite("res://assets/environment/props/bones.png", Vector2(300, 292), -6)
		_add_sprite("res://assets/environment/props/crane.png", Vector2(500, 236), -6)


func _build_pickups() -> void:
	if kind == "market":
		_create_pickup(Vector2(260, 300), "wood", 4, "res://assets/environment/props/wood_pile.png")
		_create_pickup(Vector2(380, 300), "fuel", 2, "res://assets/environment/props/fuel_can.png")
		_create_pickup(Vector2(520, 300), "stone", 4, "res://assets/ui/icons/icon_stone.png")
	elif kind == "library":
		_create_pickup(Vector2(250, 300), "book", 1, "res://assets/ui/icons/icon_book.png")
		_create_pickup(Vector2(350, 300), "book", 1, "res://assets/ui/icons/icon_book.png")
	else:
		_create_pickup(Vector2(200, 300), "stone", 5, "res://assets/ui/icons/icon_stone.png")
		_create_pickup(Vector2(340, 300), "iron", 5, "res://assets/ui/icons/icon_iron.png")
		_create_pickup(Vector2(470, 300), "fuel", 2, "res://assets/environment/props/fuel_can.png")


func _build_return() -> void:
	var door := Area2D.new()
	door.set_script(RETURN_SCRIPT)
	door.position = Vector2(40, 300)
	add_child(door)


func _create_pickup(
	position: Vector2, resource_id: String, amount: int, texture_path: String
) -> void:
	var pickup := Area2D.new()
	pickup.set_script(PICKUP_SCRIPT)
	pickup.resource_id = resource_id
	pickup.amount = amount
	pickup.texture_path = texture_path
	pickup.position = position
	add_child(pickup)


func _add_sprite(path: String, position: Vector2, z: int = 0) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.centered = false
	sprite.position = position
	sprite.z_index = z
	add_child(sprite)


func _add_tile(path: String, rect: Rect2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, rect.size.x, rect.size.y)
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.position = rect.position
	sprite.z_index = -10
	add_child(sprite)


func _add_collision(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = rect.position + rect.size * 0.5
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	body.add_child(shape)
	add_child(body)

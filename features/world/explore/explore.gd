extends Node2D
## Explorable region: market, library or the hill that leads to the crater.

const PICKUP_SCRIPT := preload("res://features/tutorial/wood_pickup.gd")
const DOOR_SCRIPT := preload("res://features/world/explore/return_door.gd")
const ENTRANCE_SCRIPT := preload("res://features/world/explore/entrance_door.gd")
const GROUND_Y := 300.0

const REGIONS := {
	"market_street":
	{
		"width": 1280.0,
		"height": 360.0,
		"title": "Inglewood Market",
		"objective": "Search the market for supplies.",
		"back": "res://features/tutorial/tutorial.tscn",
		"next": "res://features/world/explore/library_street.tscn",
		"next_prompt": "E  Follow the road to the library",
	},
	"library_street":
	{
		"width": 1280.0,
		"height": 360.0,
		"title": "Los Angeles Public Library",
		"objective": "The library is locked. Study the key first.",
		"back": "res://features/world/explore/market_street.tscn",
		"next": "res://features/world/explore/pit.tscn",
		"next_prompt": "E  Follow the road to the great pit",
	},
	"market":
	{
		"width": 1280.0,
		"height": 360.0,
		"title": "Market",
		"objective": "Search the market for supplies.",
		"back": "res://features/world/explore/market_street.tscn",
		"next": "",
		"next_prompt": "",
	},
	"library":
	{
		"width": 960.0,
		"height": 360.0,
		"title": "Library",
		"objective": "Find the records about the outbreak.",
		"back": "res://features/world/explore/library_street.tscn",
		"next": "",
		"next_prompt": "",
	},
	"hill":
	{
		"width": 1840.0,
		"height": 720.0,
		"title": "The Great Pit",
		"objective": "Climb to the pit.",
		"back": "res://features/world/explore/library_street.tscn",
		"next": "",
		"next_prompt": "",
	},
}

@export var kind := "market"

var _region: Dictionary
var _ground_y := GROUND_Y


func _ready() -> void:
	_region = REGIONS.get(kind, REGIONS["market"])
	_ground_y = float(_region.get("ground_y", _ground_y))
	_build_background()
	_build_props()
	_build_pickups()
	_build_exits()
	_build_bounds()
	_place_player()
	_show_title()
	Events.phase_changed.connect(_on_phase_changed)
	_on_phase_changed(int(GameClock.cycle.phase()))


func world_width() -> float:
	return float(_region["width"])


func world_height() -> float:
	return float(_region["height"])


func _place_player() -> void:
	var player: CharacterBody2D = $Player
	var from_right: bool = GameState.get_flag("region_entry", "left") == "right"
	var spawn_x := world_width() - 140.0 if from_right else 140.0
	if kind == "market" or kind == "library":
		spawn_x = 80.0
	if kind == "hill":
		player.position = Vector2(spawn_x, _ground_at(spawn_x) - 4.0)
	else:
		player.position = Vector2(spawn_x, _ground_y - 4.0)
	GameState.set_flag("region_entry", "left")
	var camera: Camera2D = player.get_node("Camera2D")
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(world_width())
	camera.limit_bottom = int(world_height())


func _on_phase_changed(phase: int) -> void:
	var night := phase == DayCycle.Phase.NIGHT
	var target := Color(0.34, 0.38, 0.52) if night else Color(1.12, 1.1, 1.05)
	var tween := create_tween()
	tween.tween_property($CanvasModulate, "color", target, 1.5)


func _show_title() -> void:
	var objective := String(_region["objective"])
	if kind == "library_street" and GameState.is_researched("library_key"):
		objective = "Enter the library."
	Events.objective_changed.emit(objective)
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	label.position = Vector2(16, 60)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color("efc9a3"))
	label.text = String(_region["title"])
	layer.add_child(label)
	var tween := create_tween()
	tween.tween_interval(2.5)
	tween.tween_property(label, "modulate:a", 0.0, 1.5)


func _build_background() -> void:
	if kind == "market_street":
		_add_sprite("res://assets/environment/street/city2_pale.png", Vector2(0, 0), -30)
		_add_sprite("res://assets/environment/street/city2_pale.png", Vector2(640, 0), -30)
	elif kind == "library_street":
		_add_sprite("res://assets/environment/street/city3_pale.png", Vector2(0, 0), -30)
		_add_sprite("res://assets/environment/street/city3_pale.png", Vector2(640, 0), -30)
	elif kind == "market":
		_add_tile(
			"res://assets/environment/tiles/tile_market_wall_01.png",
			Rect2(0, 40, world_width(), 260)
		)
		_add_tile(
			"res://assets/environment/tiles/tile_market_floor_01.png",
			Rect2(0, 300, world_width(), 60)
		)
		_add_tile(
			"res://assets/environment/tiles/tile_house_ceiling_01.png",
			Rect2(0, 0, world_width(), 40)
		)
		for x in range(0, int(world_width()), 96):
			_add_sprite("res://assets/environment/street/sign.png", Vector2(x + 40, 44), -14)
	elif kind == "library":
		_add_tile(
			"res://assets/environment/tiles/tile_library_wall_01.png",
			Rect2(0, 40, world_width(), 260)
		)
		_add_tile(
			"res://assets/environment/tiles/tile_library_floor_01.png",
			Rect2(0, 300, world_width(), 60)
		)
		_add_tile(
			"res://assets/environment/tiles/tile_house_ceiling_01.png",
			Rect2(0, 0, world_width(), 40)
		)
		_add_sprite("res://assets/environment/openings/window_wood.png", Vector2(520, 110), -12)
	else:
		for x in [0, 640, 1280]:
			for y in [0, 360]:
				var backdrop := _add_sprite(
					"res://assets/environment/street/pit_abandoned.png", Vector2(x, y), -30
				)
				backdrop.modulate = Color(1.35, 1.35, 1.4)


func _build_props() -> void:
	if kind == "market_street":
		pass
	elif kind == "library_street":
		_add_prop("res://assets/environment/street/dead_tree.png", 200, _ground_y, -8, 1.5)
		_add_prop("res://assets/environment/street/car_burnt.png", 1040, _ground_y, -7, 2.0)
	elif kind == "market":
		for x in [220.0, 330.0, 440.0, 820.0, 930.0, 1040.0]:
			_add_prop("res://assets/environment/props/market_shelf.png", x, _ground_y, -5, 1.5)
		for x in [280.0, 880.0, 1060.0]:
			_add_prop(
				"res://assets/environment/props/market_awning.png", x, _ground_y - 76, -6, 1.5
			)
			_add_prop("res://assets/environment/props/market_sign.png", x + 24, _ground_y - 100, -6)
		_add_prop("res://assets/environment/props/market_counter.png", 140, _ground_y, -5, 1.5)
		_add_prop("res://assets/environment/props/market_goods.png", 196, _ground_y - 24, -4)
		_add_prop("res://assets/environment/props/register.png", 210, _ground_y - 24, -4)
		_add_prop("res://assets/environment/props/cart.png", 560, _ground_y, -5, 1.5)
		_add_prop("res://assets/environment/props/crate_stack.png", 660, _ground_y, -5, 1.5)
		_add_prop("res://assets/environment/props/crate_stack.png", 1160, _ground_y, -5, 1.5)
		_add_prop("res://assets/environment/props/market_sign.png", 760, 120, -4)
		_add_light(Vector2(400, 180), Color(1.0, 0.78, 0.5), 2.2, 0.8)
		_add_light(Vector2(1000, 180), Color(1.0, 0.78, 0.5), 2.2, 0.8)
	elif kind == "library":
		for x in [120.0, 200.0, 280.0, 360.0, 700.0, 780.0]:
			_add_prop("res://assets/environment/props/bookshelf.png", x, _ground_y, -5, 2.0)
		_add_prop("res://assets/environment/props/poster.png", 520, 150, -6)
		_add_prop("res://assets/environment/props/clock.png", 600, 140, -6)
		_add_prop("res://assets/environment/props/catalog.png", 860, _ground_y, -5)
		_add_prop("res://assets/environment/props/library_table.png", 480, _ground_y, -5, 1.5)
		_add_prop("res://assets/environment/props/catalog.png", 400, _ground_y - 2, -5)
		_add_prop("res://assets/environment/props/newspaper.png", 260, _ground_y - 8, -5)
		_add_prop("res://assets/environment/props/ladder.png", 600, _ground_y, -5, 2.0)
		_add_light(Vector2(300, 160), Color(1.0, 0.8, 0.55), 2.4, 0.9)
	else:
		_build_hill()
	_build_entrance_visuals()


func _build_entrance_visuals() -> void:
	if kind == "market_street" or kind == "library_street":
		_add_rect(
			Vector2(0, _ground_y + 16),
			Vector2(world_width(), 360 - _ground_y - 16),
			Color("1a1f2a"),
			-6
		)
	if kind == "market_street":
		_add_tile(
			"res://assets/environment/tiles/tile_street_sidewalk_01.png",
			Rect2(0, _ground_y, world_width(), 16),
			-5
		)
		_add_prop("res://assets/environment/openings/door_wood.png", 624, _ground_y, -4, 1.0)
		_add_world_label("MARKET", Vector2(612, 218), 12)
		_add_entrance(
			Vector2(640, _ground_y),
			"W  Enter the market",
			"res://features/world/explore/market.tscn"
		)
		_add_prop("res://assets/environment/props/market_awning.png", 560, _ground_y - 70, -5, 1.0)
		_add_rect(Vector2(556, 230), Vector2(4, 70), Color("3d2a1c"), -4)
		_add_rect(Vector2(620, 230), Vector2(4, 70), Color("3d2a1c"), -4)
	elif kind == "library_street":
		_add_tile(
			"res://assets/environment/tiles/tile_street_sidewalk_01.png",
			Rect2(0, _ground_y, world_width(), 16),
			-5
		)
		_add_prop("res://assets/environment/openings/door_wood.png", 624, _ground_y, -4, 1.0)
		_add_world_label("LIBRARY", Vector2(600, 218), 12)
		_add_entrance(
			Vector2(640, _ground_y),
			"W  Enter the library",
			"res://features/world/explore/library.tscn",
			true
		)


func _build_hill() -> void:
	var steps := [
		Vector2(0, 680),
		Vector2(340, 640),
		Vector2(680, 600),
		Vector2(1020, 560),
		Vector2(1360, 520),
		Vector2(1700, 480),
	]
	for index in range(steps.size()):
		var start: Vector2 = steps[index]
		var end_x: float = steps[index + 1].x if index + 1 < steps.size() else 1800.0
		var tile := Rect2(start.x, start.y, end_x - start.x + 40, world_height() - start.y)
		_add_tile("res://assets/environment/tiles/tile_pit_ground_01.png", tile)
		_add_rect(tile.position, Vector2(tile.size.x, 6), Color("9aa1ad"), -9)
		_add_collision(tile)
		for x in range(int(start.x) + 60, int(end_x), 120):
			_add_prop("res://assets/environment/props/bones.png", x, start.y + 6.0, -7)
	var rim := Rect2(1800, 440, world_width() - 1800, world_height() - 440)
	_add_tile("res://assets/environment/tiles/tile_pit_ground_01.png", rim)
	_add_collision(rim)
	var lip := ColorRect.new()
	lip.position = Vector2(1800, 436)
	lip.size = Vector2(world_width() - 1800, 4)
	lip.color = Color("9aa1ad")
	lip.z_index = -4
	add_child(lip)
	for x in [1600.0, 1700.0]:
		_add_prop("res://assets/environment/props/bones.png", x + 40, 440, -7)
		_add_prop("res://assets/environment/props/bone_pile.png", x + 40, 440, -7, 1.0)
	for x in [260.0, 760.0, 1180.0]:
		_add_prop("res://assets/environment/street/dead_tree.png", x, _ground_at(x), -8, 2.0)
	_build_crater_trigger()


func _build_crater_trigger() -> void:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(40, 260)
	shape.shape = rectangle
	shape.position = Vector2(1820, 320)
	area.add_child(shape)
	area.body_entered.connect(_on_crater_reached)
	add_child(area)


func _on_crater_reached(_body: Node2D) -> void:
	GameClock.stop()
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var black := ColorRect.new()
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.color = Color(0.02, 0.02, 0.03, 1.0)
	black.modulate.a = 0.0
	layer.add_child(black)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.modulate.a = 0.0
	label.add_theme_color_override("font_color", Color("efc9a3"))
	label.text = (
		"The crater is full of the dead."
		+ String.chr(10)
		+ "They were here before the plague."
		+ String.chr(10)
		+ "Something answers from the dark."
	)
	layer.add_child(label)
	var tween := create_tween()
	tween.tween_property(black, "modulate:a", 1.0, 2.0)
	tween.tween_property(label, "modulate:a", 1.0, 1.0)
	await get_tree().create_timer(6.0).timeout
	Router.goto("res://features/ending/ending.tscn")


func _ground_at(x: float) -> float:
	if kind != "hill":
		return _ground_y
	var floor := 680.0
	for step in [340.0, 680.0, 1020.0, 1360.0, 1700.0, 1800.0]:
		if x >= step:
			floor -= 40.0
	return floor


func _build_pickups() -> void:
	if kind == "market_street":
		_create_pickup(
			Vector2(300, _ground_y), "wood", 4, "res://assets/environment/props/wood_pile.png"
		)
		_create_pickup(
			Vector2(500, _ground_y), "fuel", 2, "res://assets/environment/props/fuel_can.png"
		)
		_create_pickup(Vector2(900, _ground_y), "stone", 4, "res://assets/ui/icons/icon_stone.png")
	elif kind == "library_street":
		_create_pickup(
			Vector2(900, _ground_y), "fuel", 1, "res://assets/environment/props/fuel_can.png"
		)
	elif kind == "market":
		_create_pickup(
			Vector2(300, _ground_y), "wood", 4, "res://assets/environment/props/wood_pile.png"
		)
		_create_pickup(
			Vector2(470, _ground_y), "fuel", 2, "res://assets/environment/props/fuel_can.png"
		)
		_create_pickup(Vector2(700, _ground_y), "stone", 4, "res://assets/ui/icons/icon_stone.png")
		_create_pickup(Vector2(1120, _ground_y), "iron", 3, "res://assets/ui/icons/icon_iron.png")
	elif kind == "library":
		_create_pickup(Vector2(250, _ground_y), "book", 1, "res://assets/ui/icons/icon_book.png")
		_create_pickup(Vector2(430, _ground_y), "book", 1, "res://assets/ui/icons/icon_book.png")
		_create_pickup(
			Vector2(760, _ground_y), "fuel", 1, "res://assets/environment/props/fuel_can.png"
		)


func _build_exits() -> void:
	var back := String(_region["back"])
	_add_door(Vector2(40, _exit_ground(40)), "E  Go back", back, true)
	var next := String(_region["next"])
	if next != "":
		var x := world_width() - 48.0
		_add_door(Vector2(x, _exit_ground(x)), String(_region["next_prompt"]), next)


func _exit_ground(x: float) -> float:
	if kind == "hill":
		return _ground_at(x)
	return _ground_y


func _add_door(position: Vector2, prompt: String, target: String, back: bool = false) -> void:
	var door := Area2D.new()
	door.set_script(DOOR_SCRIPT)
	door.position = position
	door.prompt = prompt
	door.target_scene = target
	door.set_meta("back", back)
	add_child(door)


func _add_entrance(
	position: Vector2, prompt: String, target: String, requires_key: bool = false
) -> void:
	var door := Area2D.new()
	door.set_script(ENTRANCE_SCRIPT)
	door.position = position
	door.prompt = prompt
	door.target_scene = target
	door.requires_key = requires_key
	add_child(door)


func _add_rect(position: Vector2, size: Vector2, color: Color, z: int = 0) -> void:
	var rect := ColorRect.new()
	rect.position = position
	rect.size = size
	rect.color = color
	rect.z_index = z
	add_child(rect)


func _add_world_label(text: String, position: Vector2, size: int = 10) -> void:
	var label := Label.new()
	label.text = text
	label.position = position
	label.z_index = -4
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color("efc9a3"))
	add_child(label)


func _build_bounds() -> void:
	_add_collision(Rect2(-20, 0, 20, world_height()))
	_add_collision(Rect2(world_width(), 0, 20, world_height()))
	if kind != "hill":
		_add_collision(Rect2(0, _ground_y, world_width(), 60))
	_add_occluder(Rect2(-20, 0, 20, world_height()))
	_add_occluder(Rect2(world_width(), 0, 20, world_height()))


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


func _add_prop(path: String, x: float, base_y: float, z: int = 0, factor: float = 1.0) -> Sprite2D:
	var sprite := _add_sprite(path, Vector2.ZERO, z)
	sprite.scale = Vector2(factor, factor)
	sprite.position = Vector2(x, base_y - sprite.texture.get_height() * factor)
	return sprite


func _add_sprite(path: String, position: Vector2, z: int = 0) -> Sprite2D:
	var sprite := Sprite2D.new()
	var texture: Texture2D = load(path)
	var normal_path := path.replace(".png", "_n.png")
	if ResourceLoader.exists(normal_path):
		var canvas := CanvasTexture.new()
		canvas.diffuse_texture = texture
		canvas.normal_texture = load(normal_path)
		sprite.texture = canvas
	else:
		sprite.texture = texture
	sprite.centered = false
	sprite.position = position
	sprite.z_index = z
	add_child(sprite)
	return sprite


func _add_tile(path: String, rect: Rect2, z: int = -10) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load(path)
	sprite.centered = false
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, rect.size.x, rect.size.y)
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.position = rect.position
	sprite.z_index = z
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


func _add_occluder(rect: Rect2) -> void:
	var occluder := LightOccluder2D.new()
	var polygon := OccluderPolygon2D.new()
	polygon.polygon = PackedVector2Array(
		[
			Vector2(0, 0),
			Vector2(rect.size.x, 0),
			Vector2(rect.size.x, rect.size.y),
			Vector2(0, rect.size.y),
		]
	)
	occluder.occluder = polygon
	occluder.position = rect.position
	add_child(occluder)


func _add_light(position: Vector2, color: Color, texture_scale: float, energy: float) -> void:
	var light := PointLight2D.new()
	light.texture = load("res://assets/lighting/light_radial_soft.png")
	light.position = position
	light.color = color
	light.texture_scale = texture_scale
	light.energy = energy
	light.height = 60.0
	add_child(light)

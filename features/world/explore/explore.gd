extends Node2D
## Explorable region: market, library or the cliff edge of the great pit.

const PICKUP_SCRIPT := preload("res://features/tutorial/wood_pickup.gd")
const DOOR_SCRIPT := preload("res://features/world/explore/return_door.gd")
const ENTRANCE_SCRIPT := preload("res://features/world/explore/entrance_door.gd")
const FALLEN_VAMPIRE_SCRIPT := preload("res://features/world/explore/fallen_vampire.gd")
const GROUND_Y := 300.0
const HILL_EDGE_X := 1180.0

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
		"next": "res://features/world/explore/hill.tscn",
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
		"ground_y": 236.0,
		"title": "The Great Pit",
		"objective": "The pit is full of the dead. They were here before the plague.",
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
	var exit_x := GameState.exit_x(scene_file_path)
	if from_right and exit_x >= 0.0:
		spawn_x = exit_x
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
		_add_fallen_vampire(Vector2(1010, _ground_y))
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
		_add_world_label("LIBRARY", Vector2(600, 218), 12)
		_add_entrance(
			Vector2(640, _ground_y),
			"W  Enter the library",
			"res://features/world/explore/library.tscn",
			true
		)


func _build_hill() -> void:
	_add_tile(
		"res://assets/environment/tiles/tile_pit_ground_01.png",
		Rect2(0, _ground_y, HILL_EDGE_X, world_height() - _ground_y)
	)
	_add_rect(Vector2(0, _ground_y), Vector2(HILL_EDGE_X, 6), Color("9aa1ad"), -9)
	_add_collision(Rect2(0, _ground_y, HILL_EDGE_X, 60))
	var pit_width := world_width() - HILL_EDGE_X
	var strata := [
		[_ground_y, 10.0, Color("2b3242")],
		[_ground_y + 10.0, 14.0, Color("1d2330")],
		[_ground_y + 24.0, 16.0, Color("141922")],
		[_ground_y + 40.0, world_height() - _ground_y - 40.0, Color("07090d")],
	]
	for band: Array in strata:
		_add_rect(Vector2(HILL_EDGE_X, band[0]), Vector2(pit_width, band[1]), band[2] as Color, -9)
	for x in [1184.0, 1198.0, 1214.0, 1232.0, 1248.0, 1266.0]:
		_add_rect(Vector2(x, _ground_y + 3.0 + fmod(x, 5.0)), Vector2(10, 5), Color("3a4150"), -8)
	_add_collision(Rect2(HILL_EDGE_X - 16, 0, 16, world_height()))
	for x in [260.0, 640.0, 920.0, 1080.0]:
		_add_prop("res://assets/environment/props/bones.png", x, _ground_y + 6.0, -7)
	for x in [1196.0, 1218.0, 1240.0, 1262.0]:
		_add_prop("res://assets/environment/props/bones.png", x, _ground_y + 40.0, -7)
	for x in [1206.0, 1250.0]:
		_add_prop("res://assets/environment/props/bone_pile.png", x, _ground_y + 56.0, -7)
	_add_prop("res://assets/environment/street/dead_tree.png", 420, _ground_y, -8, 2.0)
	_add_prop("res://assets/environment/street/dead_tree.png", 800, _ground_y, -8, 2.0)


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
		if GameState.resource_amount("stakes") == 0:
			_create_pickup(
				Vector2(1060, _ground_y), "stakes", 1, "res://assets/ui/icons/icon_stake.png"
			)
	elif kind == "library":
		_create_pickup(Vector2(250, _ground_y), "book", 1, "res://assets/ui/icons/icon_book.png")
		_create_pickup(Vector2(430, _ground_y), "book", 1, "res://assets/ui/icons/icon_book.png")
		_create_pickup(
			Vector2(760, _ground_y), "fuel", 1, "res://assets/environment/props/fuel_can.png"
		)


func _build_exits() -> void:
	var back := String(_region["back"])
	_add_door(Vector2(40, _ground_y), "E  Go back", back, true)
	var next := String(_region["next"])
	if next != "":
		var x := world_width() - 48.0
		_add_door(Vector2(x, _ground_y), String(_region["next_prompt"]), next)


func _add_fallen_vampire(position: Vector2) -> void:
	var vampire := Area2D.new()
	vampire.set_script(FALLEN_VAMPIRE_SCRIPT)
	vampire.position = position
	add_child(vampire)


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
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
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

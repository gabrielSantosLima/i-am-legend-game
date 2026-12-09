extends Node2D
## M2 tutorial day: gather wood, board the window, survive the first night.

enum Stage { GATHER, REPAIR, READY }

const PICKUP_SCRIPT := preload("res://features/tutorial/wood_pickup.gd")
const BARRICADE_SCRIPT := preload("res://features/tutorial/barricade.gd")
const GENERATOR_SCRIPT := preload("res://features/tutorial/generator.gd")
const RESEARCH_SCRIPT := preload("res://features/tutorial/research_station.gd")
const ENEMY_SCENE := preload("res://features/tutorial/vampire_placeholder.tscn")
const OFFER_SCRIPT := preload("res://features/tutorial/companion_offer.gd")
const DOOR_SCRIPT := preload("res://features/world/explore/return_door.gd")
const MAIN_MENU_SCENE := "res://features/ui/main_menu/main_menu.tscn"
const ENDING_SCENE := "res://features/ending/ending.tscn"

const WORLD_WIDTH := 2400.0
const GROUND_Y := 300.0
const MAX_ENEMIES := 20
const WAVE_X := [1300.0, 1450.0, 1340.0, 1500.0, 1290.0, 1420.0]

var _stage := Stage.GATHER
var _horde_spawned := false
var _night := false
var _wave_timer := 0.0
var _night_seconds := 0.0
var _generator: Area2D
var _front_door: Area2D
var _power_timer := 0.0
var _barricades: Array[Area2D] = []

@onready var _enemies: Node2D = $Enemies
@onready var _ambient: CanvasModulate = $CanvasModulate


func _ready() -> void:
	if not GameState.get_flag("in_run", false):
		GameState.new_game()
		GameState.set_flag("in_run", true)
		GameClock.start(1)
	elif not GameClock.running:
		GameClock.running = true
	_build_world()
	_build_lights()
	_create_barricade("window_left", "window", Vector2(200, 250))
	_create_barricade("window_right", "window", Vector2(500, 250))
	_create_barricade("front_door", "door", Vector2(780, 268))
	_create_generator(Vector2(660, 300))
	var station := Area2D.new()
	station.set_script(RESEARCH_SCRIPT)
	station.position = Vector2(70, 300)
	add_child(station)
	Events.ability_unlocked.connect(_on_ability_unlocked)
	for x in [900.0, 1160.0, 1290.0]:
		_create_pickup(Vector2(x, 300), "wood", 2, "res://assets/environment/props/wood_pile.png")
	for x in [1020.0, 1380.0]:
		_create_pickup(Vector2(x, 300), "stone", 3, "res://assets/ui/icons/icon_stone.png")
	_create_pickup(Vector2(1230.0, 300), "fuel", 1, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(1470.0, 300), "fuel", 1, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(1560.0, 300), "iron", 3, "res://assets/ui/icons/icon_iron.png")
	for x in [1680.0, 1800.0]:
		_create_pickup(Vector2(x, 300), "wood", 3, "res://assets/environment/props/wood_pile.png")
	_create_pickup(Vector2(1860.0, 300), "fuel", 1, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(2160.0, 300), "stone", 4, "res://assets/ui/icons/icon_stone.png")
	_create_pickup(Vector2(2250.0, 300), "iron", 4, "res://assets/ui/icons/icon_iron.png")
	_create_pickup(Vector2(2320.0, 300), "fuel", 2, "res://assets/environment/props/fuel_can.png")
	$Player.died.connect(_on_player_died)
	if GameState.get_flag("region_entry", "left") == "right":
		var exit_x := GameState.exit_x(scene_file_path)
		if exit_x >= 0.0:
			$Player.position.x = exit_x
	GameState.set_flag("region_entry", "left")
	Events.phase_changed.connect(_on_phase_changed)
	Events.night_survived.connect(_on_night_survived)
	Events.resource_changed.connect(_on_resource_changed)
	if GameState.get_flag("has_ruth", false):
		_spawn_ally("ruth")
	elif GameState.get_flag("has_dog", false):
		_spawn_ally("dog")
	Events.objective_changed.emit("Leave the house and gather wood outside.")
	if GameClock.is_night():
		_on_phase_changed(DayCycle.Phase.NIGHT)


func _build_world() -> void:
	var background := ColorRect.new()
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.position = Vector2.ZERO
	background.size = Vector2(760, 360)
	background.color = Color("0e1118")
	background.z_index = -20
	add_child(background)

	_add_sprite("res://assets/environment/street/city1_pale.png", Vector2(760, 0), -20)
	_add_sprite("res://assets/environment/street/city1_pale.png", Vector2(1400, 0), -20)
	_add_sprite("res://assets/environment/street/city1_pale.png", Vector2(2040, 0), -20)
	_add_tile("res://assets/environment/tiles/tile_house_wall_02.png", Rect2(0, 60, 760, 240))
	_add_tile("res://assets/environment/tiles/tile_house_floor_01.png", Rect2(0, 300, 760, 60))
	_add_tile("res://assets/environment/tiles/tile_house_ceiling_01.png", Rect2(0, 0, 760, 60))
	_add_tile(
		"res://assets/environment/tiles/tile_street_sidewalk_01.png", Rect2(760, 292, 1640, 68)
	)
	_add_tile("res://assets/environment/tiles/tile_house_wall_01.png", Rect2(760, 60, 40, 176))

	var doorway := ColorRect.new()
	doorway.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doorway.position = Vector2(764, 236)
	doorway.size = Vector2(32, 64)
	doorway.color = Color("07080c")
	doorway.z_index = -6
	add_child(doorway)
	for x in [762.0, 796.0]:
		var frame := ColorRect.new()
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.position = Vector2(x, 234)
		frame.size = Vector2(2, 66)
		frame.color = Color("5a3d26")
		frame.z_index = -5
		add_child(frame)

	_add_prop("res://assets/environment/house/facade.png", 800, 300, -12, 2.0)
	_add_prop("res://assets/environment/house/fence.png", 960, 300, -8)
	_add_prop("res://assets/environment/house/fence.png", 992, 300, -8)
	_add_prop("res://assets/environment/street/street_lamp.png", 1080, 300, -8, 2.0)
	_add_prop("res://assets/environment/street/sign.png", 1120, 300, -7)
	_add_prop("res://assets/environment/street/car_burnt.png", 1120, 300, -7, 2.0)
	_add_prop("res://assets/environment/street/debris_01.png", 1270, 300, -7)
	_add_prop("res://assets/environment/street/bush_dead.png", 1310, 300, -7)
	_add_prop("res://assets/environment/street/burnt_house.png", 1380, 300, -12, 2.0)
	_add_prop("res://assets/environment/street/dead_tree.png", 1620, 300, -8, 1.5)
	_add_prop("res://assets/environment/street/street_lamp.png", 1700, 300, -8, 2.0)
	_add_prop("res://assets/environment/street/car_burnt.png", 1780, 300, -7, 2.0)
	_add_prop("res://assets/environment/street/bush_dead.png", 1930, 300, -7)
	_add_prop("res://assets/environment/street/burnt_house.png", 2000, 300, -12, 2.0)
	_add_prop("res://assets/environment/street/dead_tree.png", 2220, 300, -8, 1.5)
	_add_prop("res://assets/environment/house/fence.png", 2300, 300, -8)
	_add_prop("res://assets/environment/street/sign.png", 2340, 300, -7)
	_create_door(
		Vector2(WORLD_WIDTH - 40, 300),
		"E  Follow the road to the market",
		"res://features/world/explore/market_street.tscn"
	)

	_add_prop("res://assets/environment/props/sofa.png", 200, 302, -5, 1.0)
	_add_prop("res://assets/environment/props/rug.png", 190, 300, -7)
	_add_prop("res://assets/environment/props/table.png", 120, 300, -5)
	_add_prop("res://assets/environment/props/tv.png", 330, 300, -4)
	_add_prop("res://assets/environment/props/fireplace.png", 300, 300, -5)
	_add_prop("res://assets/environment/props/lamp.png", 410, 300, -5)
	_add_prop("res://assets/environment/props/bookshelf.png", 620, 300, -5)
	_add_prop("res://assets/environment/props/crate.png", 668, 300, -5)
	_add_prop("res://assets/environment/props/poster.png", 96, 214, -6)
	_add_prop("res://assets/environment/props/clock.png", 150, 196, -6)
	_add_prop("res://assets/environment/props/mirror.png", 704, 218, -6)
	_add_prop("res://assets/environment/props/armchair.png", 560, 300, -5)

	_add_collision(Rect2(0, 300, WORLD_WIDTH, 60))
	_add_collision(Rect2(-20, 0, 20, 360))
	_add_collision(Rect2(WORLD_WIDTH, 0, 20, 360))
	_add_collision(Rect2(760, 60, 40, 140))
	_add_occluder(Rect2(760, 60, 40, 140))
	_add_occluder(Rect2(0, 0, 20, 360))
	_add_occluder(Rect2(WORLD_WIDTH - 20, 0, 20, 360))


func _build_lights() -> void:
	_add_light(Vector2(324, 250), Color(1.0, 0.72, 0.38), 2.4, 1.1)
	_add_light(Vector2(396, 240), Color(1.0, 0.72, 0.38), 2.0, 0.9)
	_add_light(Vector2(500, 210), Color(0.58, 0.7, 0.85), 1.6, 0.35)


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


func _add_prop(path: String, x: float, base_y: float, z: int = 0, factor: float = 1.0) -> Sprite2D:
	var sprite := _add_sprite(path, Vector2.ZERO, z)
	sprite.scale = Vector2(factor, factor)
	sprite.position = Vector2(x, base_y - sprite.texture.get_height() * factor)
	return sprite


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


func _add_light(position: Vector2, color: Color, texture_scale: float, energy: float) -> void:
	var light := PointLight2D.new()
	light.texture = load("res://assets/lighting/light_radial_soft.png")
	light.position = position
	light.color = color
	light.texture_scale = texture_scale
	light.energy = energy
	light.height = 60.0
	add_child(light)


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


func _create_barricade(opening_id: String, kind: String, position: Vector2) -> void:
	if kind == "window":
		var glass := Sprite2D.new()
		glass.texture = load("res://assets/environment/openings/window_glass.png")
		glass.position = position
		glass.z_index = -10
		add_child(glass)

	var barricade := Area2D.new()
	barricade.z_index = -4
	barricade.set_script(BARRICADE_SCRIPT)
	barricade.opening_id = opening_id
	barricade.kind = kind
	barricade.position = position
	barricade.connect("repaired", _on_barricade_repaired)
	if opening_id == "front_door":
		_front_door = barricade
	add_child(barricade)
	_barricades.append(barricade)


func _create_door(
	position: Vector2, prompt: String, target: String, requires_key: bool = false
) -> void:
	var door := Area2D.new()
	door.set_script(DOOR_SCRIPT)
	door.position = position
	door.prompt = prompt
	door.target_scene = target
	door.requires_key = requires_key
	add_child(door)


func _create_generator(position: Vector2) -> void:
	_generator = Area2D.new()
	_generator.set_script(GENERATOR_SCRIPT)
	_generator.position = position
	_generator.destroyed.connect(_on_generator_destroyed)
	add_child(_generator)


func _on_resource_changed(resource_id: String, amount: int) -> void:
	if resource_id == "wood" and amount >= 5 and _stage == Stage.GATHER:
		_stage = Stage.REPAIR
		Events.objective_changed.emit("Return inside and repair the window with F.")


func _on_barricade_repaired() -> void:
	if _stage != Stage.READY:
		_stage = Stage.READY
		Events.objective_changed.emit("Fortify all openings before 18:00.")


func _on_phase_changed(phase: int) -> void:
	if phase == DayCycle.Phase.NIGHT:
		if (
			GameState.get_flag("has_ruth", false)
			and GameClock.cycle.day_index >= int(GameState.get_flag("ruth_day", 1)) + 3
		):
			_start_betrayal()
			return
		_night = true
		_wave_timer = 0.0
		_night_seconds = 0.0
		Events.objective_changed.emit("Survive until 4:00.")
		_tween_ambient(Color(0.38, 0.42, 0.56), 2.0)
		if float(GameState.get_flag("generator_time", 0.0)) <= 0.0:
			Events.power_changed.emit(false)
		if not _horde_spawned:
			_horde_spawned = true
			_spawn_horde()
		SaveService.save_game(1)
	else:
		_night = false
		_tween_ambient(Color(1.12, 1.1, 1.05), 1.0)


func _on_night_survived(day: int) -> void:
	_horde_spawned = false
	SaveService.save_game(1)
	Events.objective_changed.emit("You survived. Day %d begins." % (day + 1))
	for enemy: Node in _enemies.get_children():
		if enemy.has_method("burn"):
			enemy.burn()
	if day >= 2 and not GameState.get_flag("has_dog", false):
		_spawn_offer(Vector2(1100, 300), "dog")
	if day >= 4 and not GameState.get_flag("has_ruth", false):
		_spawn_offer(Vector2(1400, 300), "ruth")


func _spawn_ally(kind: String) -> void:
	var ally := Node2D.new()
	ally.set_script(load("res://features/tutorial/ally.gd"))
	ally.kind = kind
	ally.setup($Player)
	add_child(ally)
	ally.position = $Player.position + Vector2(40, 0)


func _spawn_offer(position: Vector2, kind: String) -> void:
	var offer := Area2D.new()
	offer.set_script(OFFER_SCRIPT)
	offer.kind = kind
	offer.setup($Player)
	offer.position = position
	add_child(offer)


func _start_betrayal() -> void:
	GameClock.stop()
	_night = false
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var black := ColorRect.new()
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.color = Color(0.02, 0.02, 0.03, 1.0)
	black.modulate.a = 0.0
	layer.add_child(black)
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color("efc9a3"))
	label.text = (
		"Ruth opens the door."
		+ String.chr(10)
		+ "The horde pours in."
		+ String.chr(10)
		+ "Everything goes dark."
	)
	layer.add_child(label)
	var tween := create_tween()
	tween.tween_property(black, "modulate:a", 1.0, 2.0)
	await get_tree().create_timer(4.5).timeout
	Router.goto(ENDING_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and OS.is_debug_build()):
		return
	if event.keycode == KEY_F10:
		GameClock.cycle.minutes += 60.0
	elif event.keycode == KEY_F9:
		for resource in ["wood", "stone", "iron", "fuel"]:
			GameState.add_resource(resource, 10)


func _process(delta: float) -> void:
	if not _night:
		return
	var generator_time := float(GameState.get_flag("generator_time", 0.0))
	if generator_time > 0.0:
		generator_time = maxf(generator_time - delta, 0.0)
		GameState.set_flag("generator_time", generator_time)
		if generator_time <= 0.0:
			Events.power_changed.emit(false)
			Events.objective_changed.emit("The generator is out of fuel!")
	else:
		_power_timer += delta
		if _power_timer >= 1.0:
			_power_timer = 0.0
			for barricade: Area2D in _barricades:
				barricade.take_damage(2.0)
	_wave_timer += delta
	_night_seconds += delta
	if _wave_timer >= _wave_interval():
		_wave_timer = 0.0
		_spawn_wave()


func _spawn_horde() -> void:
	for x in [980.0, 1120.0, 1260.0, 1400.0]:
		_spawn_enemy(x)


func _wave_interval() -> float:
	return maxf(8.0, 20.0 - _night_seconds / 30.0)


func _spawn_wave() -> void:
	if _enemies.get_child_count() >= MAX_ENEMIES:
		return
	var count := mini(2 + int(_night_seconds / 60.0), WAVE_X.size())
	for index in range(count):
		_spawn_enemy(WAVE_X[index])


func _spawn_enemy(x: float) -> void:
	var enemy := ENEMY_SCENE.instantiate()
	enemy.position = Vector2(x, GROUND_Y)
	var target_barricade: Area2D = _barricades[randi_range(0, _barricades.size() - 1)]
	enemy.setup($Player, target_barricade, _generator, _front_door)
	_enemies.add_child(enemy)


func _on_ability_unlocked(research_id: String) -> void:
	Events.objective_changed.emit("%s unlocked. Use the number keys." % research_id.capitalize())


func _on_generator_destroyed() -> void:
	GameClock.stop()
	Events.objective_changed.emit("The generator is destroyed. The house is lost.")
	await get_tree().create_timer(3.0).timeout
	Router.goto(MAIN_MENU_SCENE)


func _on_player_died() -> void:
	GameClock.stop()
	Events.objective_changed.emit("You died. Returning to the menu...")
	await get_tree().create_timer(3.0).timeout
	Router.goto(MAIN_MENU_SCENE)


func _tween_ambient(color: Color, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(_ambient, "color", color, seconds)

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

var _stage := Stage.GATHER
var _horde_spawned := false
var _night := false
var _wave_timer := 0.0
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
	station.position = Vector2(380, 300)
	add_child(station)
	Events.ability_unlocked.connect(_on_ability_unlocked)
	for x in [900.0, 1160.0, 1300.0]:
		_create_pickup(Vector2(x, 300), "wood", 2, "res://assets/environment/props/wood_pile.png")
	for x in [1020.0, 1340.0]:
		_create_pickup(Vector2(x, 300), "stone", 3, "res://assets/ui/icons/icon_stone.png")
	_create_pickup(Vector2(1230.0, 300), "fuel", 1, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(1470.0, 300), "fuel", 1, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(1560.0, 300), "iron", 3, "res://assets/ui/icons/icon_iron.png")
	for x in [1680.0, 1800.0]:
		_create_pickup(Vector2(x, 300), "wood", 3, "res://assets/environment/props/wood_pile.png")
	_create_pickup(Vector2(1860.0, 300), "fuel", 1, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(2200.0, 300), "stone", 4, "res://assets/ui/icons/icon_stone.png")
	_create_pickup(Vector2(2320.0, 300), "fuel", 2, "res://assets/environment/props/fuel_can.png")
	_create_pickup(Vector2(2360.0, 300), "iron", 4, "res://assets/ui/icons/icon_iron.png")
	$Player.died.connect(_on_player_died)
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
	background.position = Vector2.ZERO
	background.size = Vector2(760, 360)
	background.color = Color("0e1118")
	background.z_index = -20
	add_child(background)

	_add_sprite("res://assets/environment/scenes/forest_day.png", Vector2(760, 0), -20)
	_add_sprite("res://assets/environment/scenes/forest_day.png", Vector2(1400, 0), -20)
	_add_sprite("res://assets/environment/scenes/forest_day.png", Vector2(2040, 0), -20)
	_add_tile("res://assets/environment/tiles/tile_house_wall_02.png", Rect2(0, 60, 760, 240))
	_add_tile("res://assets/environment/tiles/tile_house_floor_01.png", Rect2(0, 300, 760, 60))
	_add_tile("res://assets/environment/tiles/tile_house_ceiling_01.png", Rect2(0, 0, 760, 60))
	_add_tile(
		"res://assets/environment/tiles/tile_street_sidewalk_01.png", Rect2(760, 300, 840, 60)
	)
	_add_tile("res://assets/environment/tiles/tile_house_wall_01.png", Rect2(760, 60, 40, 140))

	var doorway := ColorRect.new()
	doorway.position = Vector2(760, 200)
	doorway.size = Vector2(40, 100)
	doorway.color = Color("07080c")
	doorway.z_index = -6
	add_child(doorway)
	for x in [758.0, 798.0]:
		var frame := ColorRect.new()
		frame.position = Vector2(x, 198)
		frame.size = Vector2(2, 102)
		frame.color = Color("5a3d26")
		frame.z_index = -5
		add_child(frame)

	_add_sprite("res://assets/environment/house/facade.png", Vector2(800, 236), -12)
	_add_sprite("res://assets/environment/street/burnt_house.png", Vector2(1040, 236), -12)
	_add_sprite("res://assets/environment/street/dead_tree.png", Vector2(1450, 236), -8)
	_add_sprite("res://assets/environment/house/fence.png", Vector2(820, 268), -8)
	_add_sprite("res://assets/environment/house/fence.png", Vector2(860, 268), -8)
	_add_sprite("res://assets/environment/street/street_lamp.png", Vector2(930, 236), -8)
	_add_sprite("res://assets/environment/street/street_lamp.png", Vector2(1500, 236), -8)
	_add_sprite("res://assets/environment/street/car_burnt.png", Vector2(1080, 268), -7)
	_add_sprite("res://assets/environment/street/bush_dead.png", Vector2(1220, 284), -7)
	_add_sprite("res://assets/environment/street/bush_dead.png", Vector2(1560, 284), -7)
	_add_sprite("res://assets/environment/street/sign.png", Vector2(960, 276), -7)
	_add_sprite("res://assets/environment/street/debris_01.png", Vector2(1200, 284), -7)
	# Market district.
	_add_sprite("res://assets/environment/props/market_shelf.png", Vector2(1640, 252), -8)
	_add_sprite("res://assets/environment/props/market_shelf.png", Vector2(1740, 252), -8)
	_add_sprite("res://assets/environment/props/market_counter.png", Vector2(1680, 276), -7)
	_add_sprite("res://assets/environment/props/register.png", Vector2(1700, 260), -7)
	_add_sprite("res://assets/environment/props/cart.png", Vector2(1840, 276), -7)
	_add_sprite("res://assets/environment/props/crate.png", Vector2(1900, 268), -7)
	_add_sprite("res://assets/environment/street/sign.png", Vector2(1580, 276), -7)
	# Library.
	_add_sprite("res://assets/environment/library/library_facade.png", Vector2(2020, 236), -12)
	_add_sprite("res://assets/environment/openings/library_gate.png", Vector2(2050, 268), -7)
	_add_sprite("res://assets/environment/street/sign.png", Vector2(1980, 276), -7)
	# Cremation pit.
	_add_sprite("res://assets/environment/props/ash_mound.png", Vector2(2200, 284), -8)
	_add_sprite("res://assets/environment/props/ash_mound.png", Vector2(2300, 284), -8)
	_add_sprite("res://assets/environment/props/bones.png", Vector2(2260, 292), -7)
	_add_sprite("res://assets/environment/props/crane.png", Vector2(2300, 236), -7)
	_add_sprite("res://assets/environment/street/sign.png", Vector2(2160, 276), -7)
	_create_door(
		Vector2(1580, 300), "E  Enter the market", "res://features/world/explore/market.tscn"
	)
	_create_door(
		Vector2(1980, 300),
		"E  Enter the library",
		"res://features/world/explore/library.tscn",
		true
	)
	_create_door(
		Vector2(2160, 300), "E  Enter the cremation pit", "res://features/world/explore/pit.tscn"
	)

	_add_sprite("res://assets/environment/props/sofa.png", Vector2(40, 276), -5)
	_add_sprite("res://assets/environment/props/rug.png", Vector2(50, 300), -7)
	_add_sprite("res://assets/environment/props/table.png", Vector2(160, 280), -5)
	_add_sprite("res://assets/environment/props/tv.png", Vector2(230, 276), -5)
	_add_sprite("res://assets/environment/props/fireplace.png", Vector2(300, 268), -5)
	_add_sprite("res://assets/environment/props/lamp.png", Vector2(388, 252), -5)
	_add_sprite("res://assets/environment/props/bookshelf.png", Vector2(620, 252), -5)
	_add_sprite("res://assets/environment/props/crate.png", Vector2(668, 268), -5)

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
	var barricade := Area2D.new()
	barricade.set_script(BARRICADE_SCRIPT)
	barricade.opening_id = opening_id
	barricade.kind = kind
	barricade.position = position
	barricade.connect("repaired", _on_barricade_repaired)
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
	var generator := Area2D.new()
	generator.set_script(GENERATOR_SCRIPT)
	generator.position = position
	add_child(generator)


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
		_tween_ambient(Color.WHITE, 1.0)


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
	ally.position = Vector2(180, 300)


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
	if _wave_timer >= 20.0:
		_wave_timer = 0.0
		_spawn_wave()


func _spawn_horde() -> void:
	for x in [980.0, 1120.0, 1260.0, 1400.0]:
		_spawn_enemy(x)


func _spawn_wave() -> void:
	if _enemies.get_child_count() >= 12:
		return
	for x in [1300.0, 1450.0]:
		_spawn_enemy(x)


func _spawn_enemy(x: float) -> void:
	var enemy := ENEMY_SCENE.instantiate()
	enemy.position = Vector2(x, GROUND_Y)
	var target_barricade: Area2D = _barricades[randi_range(0, _barricades.size() - 1)]
	enemy.setup($Player, target_barricade)
	_enemies.add_child(enemy)


func _on_ability_unlocked(research_id: String) -> void:
	Events.objective_changed.emit("%s unlocked. Use the number keys." % research_id.capitalize())


func _on_player_died() -> void:
	GameClock.stop()
	Events.objective_changed.emit("You died. Returning to the menu...")
	await get_tree().create_timer(3.0).timeout
	Router.goto(MAIN_MENU_SCENE)


func _tween_ambient(color: Color, seconds: float) -> void:
	var tween := create_tween()
	tween.tween_property(_ambient, "color", color, seconds)

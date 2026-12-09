extends SceneTree
## End-to-end playthrough: death first, then a full run from the house to the
## ending. Covers gathering, fortification, research, night hordes, allies,
## the explorable regions, the cliff edge, the betrayal and the ending.
## Run with: godot --headless --path . --script res://tests/playthrough/full_run.gd

const TUTORIAL := "res://features/tutorial/tutorial.tscn"
const MARKET_STREET := "res://features/world/explore/market_street.tscn"
const MARKET := "res://features/world/explore/market.tscn"
const LIBRARY_STREET := "res://features/world/explore/library_street.tscn"
const LIBRARY := "res://features/world/explore/library.tscn"
const HILL := "res://features/world/explore/hill.tscn"
const ENDING := "res://features/ending/ending.tscn"
const MAIN_MENU := "res://features/ui/main_menu/main_menu.tscn"

const ALLY_PATH := "res://features/tutorial/ally.gd"
const BARRICADE_PATH := "res://features/tutorial/barricade.gd"
const GENERATOR_PATH := "res://features/tutorial/generator.gd"
const OFFER_PATH := "res://features/tutorial/companion_offer.gd"
const RESEARCH_PATH := "res://features/tutorial/research_station.gd"
const ENTRANCE_PATH := "res://features/world/explore/entrance_door.gd"
const RETURN_PATH := "res://features/world/explore/return_door.gd"

const WORLD_WIDTH := 2400.0
const RESEARCH_ORDER := ["cross", "garlic", "library_key", "vampiris"]

var _checks := 0
var _failures: Array[String] = []
var _targets: Array[float] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await _wait(0.5)
	root.get_node("Events").objective_target_changed.connect(
		func(x: float) -> void: _targets.append(x)
	)
	await _test_death()
	await _test_full_run()
	print("PLAYTHROUGH %d checks, %d failures" % [_checks, _failures.size()])
	quit(0 if _failures.is_empty() else 1)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("ok: %s" % message)
	else:
		_failures.append(message)
		printerr("FAIL: %s" % message)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _new_run() -> void:
	var state := root.get_node("GameState")
	state.new_game()
	state.set_flag("in_run", true)
	root.get_node("GameClock").start(1)


func _goto(path: String) -> void:
	root.get_node("Router").goto(path)
	await _wait(1.0)


func _has_script(node: Node, path: String) -> bool:
	var script: Script = node.get_script()
	return script != null and script.resource_path == path


func _find(parent: Node, script: String) -> Node:
	for child in parent.get_children():
		if _has_script(child, script):
			return child
	return null


func _find_all(parent: Node, script: String) -> Array[Node]:
	var found: Array[Node] = []
	for child in parent.get_children():
		if _has_script(child, script):
			found.append(child)
	return found


func _door_at(scene: Node, script: String, x: float) -> Node:
	for child in scene.get_children():
		if _has_script(child, script) and absf(child.position.x - x) < 90.0:
			return child
	return null


func _use_door(scene: Node, script: String, x: float) -> void:
	var door := _door_at(scene, script, x)
	_check(door != null, "door at x=%d exists in %s" % [x, scene.scene_file_path])
	if door == null:
		return
	door.interact(scene.get_node("Player"))
	await _wait(1.2)


func _advance_to_night(clock: Node) -> void:
	clock.cycle.minutes = 18.0 * 60.0
	clock._after_advance(int(DayCycle.Phase.DAY), false)
	await _wait(0.5)


func _advance_to_dawn(clock: Node) -> void:
	clock.cycle.day_index += 1
	clock.cycle.minutes = 4.0 * 60.0 + 1.0
	clock._after_advance(int(DayCycle.Phase.NIGHT), true)
	await _wait(1.5)


func _test_death() -> void:
	_new_run()
	await _goto(TUTORIAL)
	var player: Node2D = current_scene.get_node("Player")
	player.take_damage(1000)
	await _wait(0.3)
	_check(not root.get_node("GameClock").running, "death stops the clock")
	await _wait(4.0)
	_check(current_scene.scene_file_path == MAIN_MENU, "death returns to the main menu")


func _test_full_run() -> void:
	_new_run()
	var state := root.get_node("GameState")
	var clock := root.get_node("GameClock")
	await _goto(TUTORIAL)
	var house: Node = current_scene
	var player: Node2D = house.get_node("Player")
	_check(_targets.has(WORLD_WIDTH - 40.0), "arrow points to the house exit at the start")

	for resource in ["wood", "stone", "iron", "fuel"]:
		state.add_resource(resource, 60)
	var wood_before: int = state.resource_amount("wood")
	for barricade: Node in _find_all(house, BARRICADE_PATH):
		for step in 3:
			barricade.set_repairing(true)
			await _wait(2.4)
			barricade.set_repairing(false)
		_check(
			barricade.tier == Fortification.MAX_TIER,
			"%s reaches the top tier" % barricade.opening_id
		)
	_check(state.resource_amount("wood") < wood_before, "fortification spends wood")

	var station := _find(house, RESEARCH_PATH)
	player.position = Vector2(70, 296)
	for research in RESEARCH_ORDER:
		station.interact(player)
		await _wait(21.0)
		_check(state.is_researched(research), "research %s completes" % research)

	var generator := _find(house, GENERATOR_PATH)
	player.position.x = generator.position.x
	generator.interact(player)
	_check(float(state.get_flag("generator_time", 0.0)) > 0.0, "generator takes fuel and runs")

	player.position.x = WORLD_WIDTH - 60.0
	await _use_door(house, RETURN_PATH, WORLD_WIDTH - 40.0)
	_check(current_scene.scene_file_path == MARKET_STREET, "house exit leads to the market")
	_check(_targets.has(640.0), "arrow points to the market entrance")
	var street: Node = current_scene
	street.get_node("Player").position.x = 640.0
	await _use_door(street, ENTRANCE_PATH, 640.0)
	_check(current_scene.scene_file_path == MARKET, "market entrance opens the market")
	var market: Node = current_scene
	market.get_node("Player").position.x = 40.0
	await _use_door(market, RETURN_PATH, 40.0)
	street = current_scene
	player = street.get_node("Player")
	_check(absf(player.position.x - 640.0) < 4.0, "returns to the market door it left")

	player.position.x = 1230.0
	await _use_door(street, RETURN_PATH, 1232.0)
	_check(current_scene.scene_file_path == LIBRARY_STREET, "road leads to the library street")
	var library_street: Node = current_scene
	library_street.get_node("Player").position.x = 640.0
	await _use_door(library_street, ENTRANCE_PATH, 640.0)
	_check(current_scene.scene_file_path == LIBRARY, "library opens after the key")
	var library: Node = current_scene
	library.get_node("Player").position.x = 40.0
	await _use_door(library, RETURN_PATH, 40.0)
	library_street = current_scene
	library_street.get_node("Player").position.x = 1230.0
	await _use_door(library_street, RETURN_PATH, 1232.0)
	_check(current_scene.scene_file_path == HILL, "road leads to the cliff above the pit")
	var hill: Node = current_scene
	var hill_player: Node2D = hill.get_node("Player")
	hill_player.position = Vector2(300.0, 296.0)
	await _wait(0.4)
	Input.action_press("move_right")
	await _wait(9.0)
	Input.action_release("move_right")
	_check(
		hill_player.position.x > 1100.0 and hill_player.position.x < 1180.0,
		"the cliff blocks the way right at the pit"
	)

	await _use_door(hill, RETURN_PATH, 40.0)
	_check(current_scene.scene_file_path == LIBRARY_STREET, "back from the cliff to the library")
	_check(current_scene.get_node("Player").position.x > 1100.0, "back lands on the right door")
	library_street = current_scene
	library_street.get_node("Player").position.x = 40.0
	await _use_door(library_street, RETURN_PATH, 40.0)
	_check(current_scene.scene_file_path == MARKET_STREET, "back to the market street")
	street = current_scene
	street.get_node("Player").position.x = 40.0
	await _use_door(street, RETURN_PATH, 40.0)
	_check(current_scene.scene_file_path == TUTORIAL, "back to the house")
	house = current_scene
	player = house.get_node("Player")
	_check(player.position.x > 2000.0, "house lands on the street door it left")

	await _night_one(house, player, clock)
	await _allies_and_days(house, player, clock)
	await _betrayal_ending(clock)


func _night_one(house: Node, player: Node2D, clock: Node) -> void:
	player.health = player.max_health
	await _advance_to_night(clock)
	var enemies: Node = house.get("_enemies")
	_check(enemies.get_child_count() >= 4, "night horde spawns")
	player.position.x = 1180.0
	var before := enemies.get_child_count()
	player._use_ability("vampiris")
	await _wait(1.5)
	_check(enemies.get_child_count() < before, "vampiris destroys enemies around the player")
	await _advance_to_dawn(clock)
	_check(clock.cycle.day_index == 2, "dawn starts day 2")


func _allies_and_days(house: Node, player: Node2D, clock: Node) -> void:
	await _advance_to_night(clock)
	await _advance_to_dawn(clock)
	var offer := _find_offer(house, "dog")
	_check(offer != null, "dog offer appears after the second night")
	if offer != null:
		player.position.x = offer.position.x - 20.0
		offer.interact(player)
		await _wait(0.5)
	var dog := _find_ally(house, "dog")
	_check(dog != null, "dog joins as an ally")
	if dog != null:
		var start_x: float = dog.position.x
		player.position.x = 800.0
		await _wait(3.0)
		_check(absf(dog.position.x - start_x) > 5.0, "dog follows the player")

	await _advance_to_night(clock)
	await _advance_to_dawn(clock)
	await _advance_to_night(clock)
	await _advance_to_dawn(clock)
	var ruth_offer := _find_offer(house, "ruth")
	_check(ruth_offer != null, "Ruth offer appears after the fourth night")
	if ruth_offer != null:
		player.position.x = ruth_offer.position.x - 20.0
		ruth_offer.interact(player)
		await _wait(0.5)
	_check(_find_ally(house, "ruth") != null, "Ruth joins as an ally")
	_check(
		int(state_flag("ruth_day")) == clock.cycle.day_index, "Ruth is recruited on the current day"
	)


func _betrayal_ending(clock: Node) -> void:
	clock.cycle.day_index = int(state_flag("ruth_day")) + 3
	await _advance_to_night(clock)
	await _wait(8.0)
	_check(current_scene.scene_file_path == ENDING, "betrayal ends in the prison ending")


func state_flag(flag_id: String) -> Variant:
	return root.get_node("GameState").get_flag(flag_id, 0)


func _find_offer(house: Node, kind: String) -> Node:
	for child in house.get_children():
		if _has_script(child, OFFER_PATH) and child.get("kind") == kind:
			return child
	return null


func _find_ally(house: Node, kind: String) -> Node:
	for child in house.get_children():
		if _has_script(child, ALLY_PATH) and child.get("kind") == kind:
			return child
	return null

extends TestCase
## Run state: resources, spending and serialization.

const GameStateScript := preload("res://core/autoload/game_state.gd")


func _fresh() -> Node:
	var state: Node = GameStateScript.new()
	state.new_game()
	return state


func test_new_game_starts_empty() -> void:
	var state := _fresh()
	assert_eq(state.day, 1, "day starts at one")
	assert_eq(state.resource_amount("wood"), 0, "no wood at start")
	assert_eq(state.fortification_tier("window_left"), 0, "openings start unprotected")
	state.free()


func test_add_and_spend_resources() -> void:
	var state := _fresh()
	state.add_resource("wood", 10)
	assert_eq(state.resource_amount("wood"), 10, "wood added")
	assert_true(state.spend_resources({"wood": 4}), "spend succeeds")
	assert_eq(state.resource_amount("wood"), 6, "wood deducted")
	assert_false(state.spend_resources({"wood": 100}), "overspend fails")
	assert_eq(state.resource_amount("wood"), 6, "failed spend changes nothing")
	state.add_resource("wood", -10)
	assert_eq(state.resource_amount("wood"), 0, "resources never go negative")
	state.free()


func test_snapshot_round_trip_through_json() -> void:
	var state := _fresh()
	state.add_resource("stone", 7)
	state.set_fortification("window_left", 2)
	state.complete_research("cross")
	state.set_flag("has_dog", true)
	state.day = 4
	var encoded: String = state.to_json()
	var restored := _fresh()
	assert_true(restored.from_json(encoded), "restore succeeds")
	assert_eq(restored.day, 4, "day restored")
	assert_eq(restored.resource_amount("stone"), 7, "resources restored")
	assert_eq(restored.fortification_tier("window_left"), 2, "fortification restored")
	assert_true(restored.is_researched("cross"), "research restored")
	assert_eq(restored.get_flag("has_dog"), true, "flags restored")
	state.free()
	restored.free()


func test_restore_rejects_empty_payload() -> void:
	var state := _fresh()
	assert_false(state.restore({}), "empty payload rejected")
	state.free()

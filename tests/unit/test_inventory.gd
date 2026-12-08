extends TestCase
## Inventory counting and clamping.


func test_add_and_count() -> void:
	var inventory := Inventory.new()
	inventory.add(&"wood", 3)
	inventory.add(&"wood", 2)
	assert_eq(inventory.count(&"wood"), 5, "counts accumulate")


func test_remove_requires_enough() -> void:
	var inventory := Inventory.new()
	inventory.add(&"stake", 2)
	assert_false(inventory.remove(&"stake", 3), "cannot remove more than held")
	assert_true(inventory.remove(&"stake", 2), "removes held amount")
	assert_eq(inventory.count(&"stake"), 0, "empty after removal")


func test_snapshot_round_trip() -> void:
	var inventory := Inventory.new()
	inventory.add(&"fuel", 4)
	var copy := Inventory.new()
	copy.restore(inventory.snapshot())
	assert_eq(copy.count(&"fuel"), 4, "snapshot restores counts")

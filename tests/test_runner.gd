extends Node
## Headless test runner. Run with:
## godot --headless --path . res://tests/test_runner.tscn

const UNIT_DIR := "res://tests/unit"


func _ready() -> void:
	var files := DirAccess.get_files_at(UNIT_DIR)
	var total_assertions := 0
	var total_failures := 0
	var suites := 0
	for file: String in files:
		if not file.ends_with(".gd"):
			continue
		var script: GDScript = load(UNIT_DIR + "/" + file)
		if script == null:
			printerr("FAIL %s: could not load suite" % file)
			total_failures += 1
			continue
		var instance: Variant = script.new()
		if not instance is TestCase:
			continue
		suites += 1
		var suite: TestCase = instance
		suite.run()
		total_assertions += suite.assertions
		if suite.failures.is_empty():
			print("PASS %s (%d assertions)" % [file, suite.assertions])
		else:
			for failure: String in suite.failures:
				printerr("FAIL %s: %s" % [file, failure])
			total_failures += suite.failures.size()
	print("%d suites, %d assertions, %d failures" % [suites, total_assertions, total_failures])
	get_tree().quit(0 if total_failures == 0 else 1)

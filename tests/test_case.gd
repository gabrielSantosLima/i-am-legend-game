class_name TestCase
extends RefCounted
## Minimal assertion base for the headless test runner.

var failures: Array[String] = []
var assertions: int = 0


func run() -> void:
	var names: Array[String] = []
	for method: Dictionary in get_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with("test_") and not names.has(method_name):
			names.append(method_name)
	names.sort()
	for method_name: String in names:
		call(method_name)


func assert_true(condition: bool, message: String) -> void:
	assertions += 1
	if not condition:
		failures.append("%s: expected true" % message)


func assert_false(condition: bool, message: String) -> void:
	assertions += 1
	if condition:
		failures.append("%s: expected false" % message)


func assert_eq(actual: Variant, expected: Variant, message: String) -> void:
	assertions += 1
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])


func assert_almost_eq(
	actual: float, expected: float, message: String, epsilon: float = 0.001
) -> void:
	assertions += 1
	if absf(actual - expected) > epsilon:
		failures.append("%s: expected %f, got %f" % [message, expected, actual])

extends RefCounted
## Minimal headless assertion collector for the Step 4 test runner.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []
var current_test: String = ""


func begin_test(test_name: String) -> void:
	current_test = test_name


func fail(message: String) -> void:
	failed += 1
	failures.append("%s: %s" % [current_test, message])


func check_true(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		fail(message)


func check_false(condition: bool, message: String) -> void:
	if not condition:
		passed += 1
	else:
		fail(message)


func check_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual == expected:
		passed += 1
	else:
		fail("%s (expected %s, got %s)" % [message, str(expected), str(actual)])


func check_null(value: Variant, message: String) -> void:
	if value == null:
		passed += 1
	else:
		fail("%s (got %s)" % [message, str(value)])


func check_not_null(value: Variant, message: String) -> void:
	if value != null:
		passed += 1
	else:
		fail(message)


func check_vec(actual: Vector2i, expected: Vector2i, message: String) -> void:
	if actual == expected:
		passed += 1
	else:
		fail("%s (expected %s, got %s)" % [message, str(expected), str(actual)])

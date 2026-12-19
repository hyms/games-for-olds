extends SceneTree
## Headless GDScript test runner for Step 4 pure rules. Exits non-zero on failure.

const TestAssertScript = preload("res://tests/unit/TestAssert.gd")

const TEST_SCRIPTS: Array[String] = [
	"res://tests/unit/WordPathTest.gd",
	"res://tests/unit/DragSelectionTest.gd",
	"res://tests/unit/DifficultyCatalogTest.gd",
	"res://tests/unit/ShuffleBagSystemTest.gd",
	"res://tests/unit/WordBankTest.gd",
	"res://tests/unit/WordSelectionTest.gd",
	"res://tests/unit/WordSearchGeneratorTest.gd",
	"res://tests/unit/HintSystemTest.gd",
	"res://tests/unit/WordSearchRunTest.gd",
	"res://tests/unit/ParityVectorsTest.gd",
]


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var reporter: TestAssertScript = TestAssertScript.new()
	for path: String in TEST_SCRIPTS:
		var script: Script = load(path) as Script
		if script == null:
			reporter.begin_test(path)
			reporter.fail("could not load test script")
			continue
		var suite: RefCounted = script.new() as RefCounted
		if suite == null or not suite.has_method("run"):
			reporter.begin_test(path)
			reporter.fail("test script has no run() method")
			continue
		suite.call("run", reporter)
	print("STEP4_TESTS passed=%d failed=%d" % [reporter.passed, reporter.failed])
	for failure: String in reporter.failures:
		print("FAIL: %s" % failure)
	quit(0 if reporter.failed == 0 else 1)

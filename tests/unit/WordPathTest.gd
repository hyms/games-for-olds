extends RefCounted
## Reference parity vectors for WordPath.

const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")


func run(t: AssertScript) -> void:
	_test_unit_directions(t)
	_test_direction(t)
	_test_steps_and_build(t)
	_test_build_from(t)
	_test_direction_collections(t)


func _test_unit_directions(t: AssertScript) -> void:
	t.begin_test("WordPath: unit directions")
	for dir: Vector2i in WordPathScript.ALL_DIRECTIONS:
		t.check_true(WordPathScript.is_unit_direction(dir), "unit direction %s" % str(dir))
	t.check_false(WordPathScript.is_unit_direction(Vector2i.ZERO), "zero is not unit")
	t.check_false(WordPathScript.is_unit_direction(Vector2i(2, 0)), "(2,0) is not unit")
	t.check_false(WordPathScript.is_unit_direction(Vector2i(1, 2)), "(1,2) is not unit")


func _test_direction(t: AssertScript) -> void:
	t.begin_test("WordPath: direction")
	t.check_vec(WordPathScript.direction(Vector2i(0, 0), Vector2i(3, 0)), Vector2i(1, 0), "east")
	t.check_vec(WordPathScript.direction(Vector2i(3, 0), Vector2i(0, 0)), Vector2i(-1, 0), "west")
	t.check_vec(WordPathScript.direction(Vector2i(0, 0), Vector2i(0, 4)), Vector2i(0, 1), "south")
	t.check_vec(WordPathScript.direction(Vector2i(0, 4), Vector2i(0, 1)), Vector2i(0, -1), "north")
	t.check_vec(WordPathScript.direction(Vector2i(1, 1), Vector2i(4, 4)), Vector2i(1, 1), "diag down")
	t.check_vec(WordPathScript.direction(Vector2i(4, 4), Vector2i(1, 1)), Vector2i(-1, -1), "diag up")
	t.check_vec(WordPathScript.direction(Vector2i(0, 3), Vector2i(3, 0)), Vector2i(1, -1), "anti diag")
	t.check_vec(WordPathScript.direction(Vector2i(2, 2), Vector2i(2, 2)), Vector2i.ZERO, "same cell")
	t.check_vec(WordPathScript.direction(Vector2i(0, 0), Vector2i(2, 1)), Vector2i.ZERO, "unaligned")


func _test_steps_and_build(t: AssertScript) -> void:
	t.begin_test("WordPath: steps and build")
	t.check_equal(WordPathScript.steps(Vector2i(0, 0), Vector2i(3, 0)), 3, "horizontal steps")
	t.check_equal(WordPathScript.steps(Vector2i(0, 0), Vector2i(2, 1)), 0, "unaligned steps")
	var path: Array[Vector2i] = WordPathScript.build_path(Vector2i(1, 1), Vector2i(1, 4))
	t.check_equal(path.size(), 4, "vertical path size")
	t.check_vec(path[0], Vector2i(1, 1), "path start")
	t.check_vec(path[3], Vector2i(1, 4), "path end")
	var diag: Array[Vector2i] = WordPathScript.build_path(Vector2i(0, 0), Vector2i(-1, -1))
	t.check_equal(diag.size(), 2, "diag path size")
	t.check_vec(diag[0], Vector2i(0, 0), "diag start")
	t.check_vec(diag[1], Vector2i(-1, -1), "diag end")
	t.check_equal(WordPathScript.build_path(Vector2i(2, 2), Vector2i(2, 2)).size(), 0, "same cell path empty")
	t.check_equal(WordPathScript.build_path(Vector2i(0, 0), Vector2i(2, 1)).size(), 0, "invalid path empty")


func _test_build_from(t: AssertScript) -> void:
	t.begin_test("WordPath: build from start/direction/length")
	var path: Array[Vector2i] = WordPathScript.build_from(Vector2i(2, 2), Vector2i(1, -1), 3)
	t.check_equal(path.size(), 3, "path size")
	t.check_vec(path[0], Vector2i(2, 2), "cell 0")
	t.check_vec(path[1], Vector2i(3, 1), "cell 1")
	t.check_vec(path[2], Vector2i(4, 0), "cell 2")
	t.check_equal(WordPathScript.build_from(Vector2i(0, 0), Vector2i(1, 0), 0).size(), 0, "zero length empty")


func _test_direction_collections(t: AssertScript) -> void:
	t.begin_test("WordPath: direction collections")
	t.check_equal(WordPathScript.ALL_DIRECTIONS.size(), 8, "all directions count")
	t.check_equal(WordPathScript.ORTHOGONAL_FORWARD.size(), 2, "orthogonal count")
	t.check_true(WordPathScript.ORTHOGONAL_FORWARD.has(Vector2i(1, 0)), "orthogonal east")
	t.check_true(WordPathScript.ORTHOGONAL_FORWARD.has(Vector2i(0, 1)), "orthogonal south")

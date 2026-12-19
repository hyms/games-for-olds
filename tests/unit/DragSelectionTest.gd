extends RefCounted
## Reference parity vectors for DragSelection.

const DragSelectionScript = preload("res://minigames/word_search/DragSelection.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")


func run(t: AssertScript) -> void:
	_test_horizontal(t)
	_test_diagonal(t)
	_test_snap_to_dominant_line(t)
	_test_direction_lock(t)
	_test_board_clipping(t)
	_test_single_cell_invalid(t)
	_test_cancel(t)
	_test_snap_all_directions(t)


func _test_horizontal(t: AssertScript) -> void:
	t.begin_test("DragSelection: horizontal")
	var drag: DragSelectionScript = DragSelectionScript.new()
	t.check_true(drag.begin(Vector2i(0, 0)), "begin")
	t.check_true(drag.update(Vector2i(3, 0), 8, 8), "update")
	var result: Dictionary = drag.try_complete()
	t.check_true(bool(result["valid"]), "valid")
	t.check_vec(result["start"] as Vector2i, Vector2i(0, 0), "start")
	t.check_vec(result["end"] as Vector2i, Vector2i(3, 0), "end")
	t.check_vec(drag.direction, Vector2i.ZERO, "direction cleared after complete")


func _test_diagonal(t: AssertScript) -> void:
	t.begin_test("DragSelection: diagonal")
	var drag: DragSelectionScript = DragSelectionScript.new()
	drag.begin(Vector2i(1, 1))
	drag.update(Vector2i(4, 4), 8, 8)
	var result: Dictionary = drag.try_complete()
	t.check_true(bool(result["valid"]), "valid")
	t.check_vec(result["end"] as Vector2i, Vector2i(4, 4), "end")


func _test_snap_to_dominant_line(t: AssertScript) -> void:
	t.begin_test("DragSelection: snap dominant")
	var drag: DragSelectionScript = DragSelectionScript.new()
	drag.begin(Vector2i(0, 0))
	drag.update(Vector2i(1, 3), 8, 8)
	var vertical: Dictionary = drag.try_complete()
	t.check_vec(vertical["end"] as Vector2i, Vector2i(0, 3), "near vertical")

	var other: DragSelectionScript = DragSelectionScript.new()
	other.begin(Vector2i(0, 0))
	other.update(Vector2i(3, 1), 8, 8)
	var horizontal: Dictionary = other.try_complete()
	t.check_vec(horizontal["end"] as Vector2i, Vector2i(3, 0), "near horizontal")

	var diagonal: DragSelectionScript = DragSelectionScript.new()
	diagonal.begin(Vector2i(0, 0))
	diagonal.update(Vector2i(3, 2), 8, 8)
	var diag_result: Dictionary = diagonal.try_complete()
	t.check_vec(diag_result["end"] as Vector2i, Vector2i(3, 3), "diagonal zone")


func _test_direction_lock(t: AssertScript) -> void:
	t.begin_test("DragSelection: direction lock")
	var drag: DragSelectionScript = DragSelectionScript.new()
	drag.begin(Vector2i(0, 0))
	drag.update(Vector2i(0, 2), 8, 8)
	drag.update(Vector2i(5, 2), 8, 8)
	var result: Dictionary = drag.try_complete()
	t.check_true(bool(result["valid"]), "valid")
	t.check_vec(result["end"] as Vector2i, Vector2i(0, 2), "locked vertical")


func _test_board_clipping(t: AssertScript) -> void:
	t.begin_test("DragSelection: board clipping")
	var drag: DragSelectionScript = DragSelectionScript.new()
	drag.begin(Vector2i(6, 6))
	drag.update(Vector2i(9, 9), 8, 8)
	var result: Dictionary = drag.try_complete()
	t.check_true(bool(result["valid"]), "valid")
	t.check_vec(result["end"] as Vector2i, Vector2i(7, 7), "clipped to board edge")
	t.check_equal(DragSelectionScript.max_steps(Vector2i(0, 0), Vector2i(-1, 0), 8, 8), 0, "max steps left edge")
	t.check_equal(DragSelectionScript.max_steps(Vector2i(6, 6), Vector2i(1, 1), 8, 8), 1, "max steps corner")


func _test_single_cell_invalid(t: AssertScript) -> void:
	t.begin_test("DragSelection: single cell invalid")
	var drag: DragSelectionScript = DragSelectionScript.new()
	drag.begin(Vector2i(2, 2))
	drag.update(Vector2i(2, 2), 8, 8)
	var result: Dictionary = drag.try_complete()
	t.check_false(bool(result["valid"]), "single cell invalid")


func _test_cancel(t: AssertScript) -> void:
	t.begin_test("DragSelection: cancel")
	var drag: DragSelectionScript = DragSelectionScript.new()
	drag.begin(Vector2i(0, 0))
	drag.update(Vector2i(0, 4), 8, 8)
	drag.cancel()
	t.check_false(drag.is_active, "inactive after cancel")
	t.check_false(bool(drag.try_complete()["valid"]), "complete invalid after cancel")


func _test_snap_all_directions(t: AssertScript) -> void:
	t.begin_test("DragSelection: snap all eight directions")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(4, 0)), Vector2i(1, 0), "east")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(-4, 0)), Vector2i(-1, 0), "west")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(0, 4)), Vector2i(0, 1), "south")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(0, -4)), Vector2i(0, -1), "north")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(3, 3)), Vector2i(1, 1), "diag down")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(-3, 3)), Vector2i(-1, 1), "diag left down")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(-3, -3)), Vector2i(-1, -1), "diag up left")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i(3, -3)), Vector2i(1, -1), "diag up right")
	t.check_vec(DragSelectionScript.snap_direction(Vector2i.ZERO), Vector2i.ZERO, "zero")

extends RefCounted
## Reference parity vectors for HintSystem.

const HintSystemScript = preload("res://minigames/word_search/HintSystem.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")


func run(t: AssertScript) -> void:
	t.begin_test("HintSystem: hints by level and limits")
	for level_id: String in ["facil", "medio", "dificil", "maestro"]:
		t.check_equal(HintSystemScript.get_hint_count(level_id), 3, "hint count %s" % level_id)
	t.check_equal(HintSystemScript.get_hint_count(""), 0, "empty level count")
	t.check_equal(HintSystemScript.get_hint_count("desconocido"), 0, "unknown level count")

	var hints: Array[String] = HintSystemScript.get_hints("facil")
	t.check_equal(hints.size(), 3, "facil hints size")
	t.check_true(not hints[0].strip_edges().is_empty(), "first hint not blank")
	t.check_equal(HintSystemScript.get_hint("facil", 0), hints[0], "hint 0 matches list")
	t.check_equal(HintSystemScript.get_hint("facil", 99), "Pista no disponible en este nivel.", "out of range hint")
	t.check_equal(HintSystemScript.get_hint("", 0), "Sin pista disponible.", "empty level hint")
	t.check_equal(HintSystemScript.get_hint("desconocido", 0), "Pista no disponible en este nivel.", "unknown level hint")

	var none: Array[String] = HintSystemScript.get_hints("desconocido")
	t.check_equal(none.size(), 1, "unknown hints returns fallback")
	t.check_equal(none[0], "Sin pistas disponibles.", "fallback text")
	var empty_hints: Array[String] = HintSystemScript.get_hints("")
	t.check_equal(empty_hints.size(), 1, "empty hints returns fallback")
	t.check_equal(empty_hints[0], "Sin pistas disponibles.", "empty fallback text")

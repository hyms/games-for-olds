extends RefCounted
## UT-WS-06 and Reference parity vectors for ShuffleBagSystem.

const ShuffleBagSystemScript = preload("res://minigames/word_search/ShuffleBagSystem.gd")
const WordBankScript = preload("res://resources/themes/WordBank.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")

const GROUP_IDS: Array[String] = [
	"animales", "plantas", "frutas_verduras", "objetos", "profesiones",
	"paises_ciudades", "comidas", "instrumentos", "herramientas", "ropa",
]


func run(t: AssertScript) -> void:
	_test_twenty_games(t)
	_test_forty_games(t)
	_test_refill_only_when_empty(t)
	_test_same_seed_same_sequence(t)
	_test_serializable_state(t)


func _test_twenty_games(t: AssertScript) -> void:
	t.begin_test("ShuffleBag: 20 games")
	var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(GROUP_IDS, 42)
	var counts: Dictionary = {}
	for _i: int in range(20):
		var group: String = bag.next_group()
		counts[group] = int(counts.get(group, 0)) + 1
	t.check_equal(counts.size(), GROUP_IDS.size(), "all groups drawn")
	for id: String in GROUP_IDS:
		t.check_equal(int(counts.get(id, 0)), 2, "%s appears twice" % id)


func _test_forty_games(t: AssertScript) -> void:
	t.begin_test("ShuffleBag: 40 games")
	var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(GROUP_IDS, 7)
	var counts: Dictionary = {}
	for _i: int in range(40):
		var group: String = bag.next_group()
		counts[group] = int(counts.get(group, 0)) + 1
	t.check_equal(bag.refill_count, 2, "refill count after 40 draws")
	for id: String in GROUP_IDS:
		t.check_equal(int(counts.get(id, 0)), 4, "%s appears four times" % id)


func _test_refill_only_when_empty(t: AssertScript) -> void:
	t.begin_test("ShuffleBag: refill only when empty")
	var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(GROUP_IDS, 3)
	t.check_equal(bag.refill_count, 1, "initial fill")
	for _i: int in range(18):
		bag.next_group()
	t.check_equal(bag.refill_count, 1, "no early refill")
	t.check_equal(bag.remaining(), 2, "two remain after 18")
	bag.next_group()
	t.check_equal(bag.remaining(), 1, "one remains after 19")
	bag.next_group()
	t.check_equal(bag.refill_count, 1, "no refill on 20th draw")
	t.check_equal(bag.remaining(), 0, "bag empty after 20")
	bag.next_group()
	t.check_equal(bag.refill_count, 2, "refill on 21st draw")
	t.check_equal(bag.remaining(), 19, "nineteen remain after refill draw")


func _test_same_seed_same_sequence(t: AssertScript) -> void:
	t.begin_test("ShuffleBag: same seed sequence")
	var a: ShuffleBagSystemScript = ShuffleBagSystemScript.new(GROUP_IDS, 1234)
	var b: ShuffleBagSystemScript = ShuffleBagSystemScript.new(GROUP_IDS, 1234)
	for _i: int in range(20):
		t.check_equal(a.next_group(), b.next_group(), "same draw")


func _test_serializable_state(t: AssertScript) -> void:
	t.begin_test("ShuffleBag: state serialization")
	var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(GROUP_IDS, 99)
	for _i: int in range(7):
		bag.next_group()
	var raw: RefCounted = ShuffleBagSystemScript.from_dictionary(bag.to_dictionary())
	var restored: ShuffleBagSystemScript = raw as ShuffleBagSystemScript
	t.check_not_null(restored, "restored bag exists")
	if restored == null:
		return
	t.check_equal(restored.remaining(), bag.remaining(), "remaining restored")
	t.check_equal(restored.refill_count, bag.refill_count, "refill count restored")
	for _i: int in range(10):
		t.check_equal(restored.next_group(), bag.next_group(), "continuation draw")
	t.check_equal(WordBankScript.ids(), GROUP_IDS, "word bank ids match spec order")

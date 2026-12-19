extends RefCounted
## Persistable shuffle bag of thematic group ids (two copies per group).

const UtilsScript = preload("res://core/Utils.gd")

const COPIES_PER_GROUP: int = 2
const DICTIONARY_VERSION: int = 1

var refill_count: int = 0

var _bag: Array[String] = []
var _group_ids: Array[String] = []
var _rng: RandomNumberGenerator = null


func _init(group_ids: Array[String] = [], seed_value: int = -1) -> void:
	if group_ids != null:
		_group_ids.assign(group_ids)
	_rng = UtilsScript.create_rng(seed_value)
	if not _group_ids.is_empty():
		_refill()


func next_group() -> String:
	if _group_ids.is_empty():
		push_warning("[ShuffleBag] sin grupos: no se puede sortear nada")
		return ""
	if _bag.is_empty():
		_refill()
	var index: int = _rng.randi_range(0, _bag.size() - 1)
	var group: String = _bag[index]
	_bag.remove_at(index)
	return group


func remaining() -> int:
	return _bag.size()


func known_groups() -> Array[String]:
	var result: Array[String] = []
	result.assign(_group_ids)
	return result


func to_dictionary() -> Dictionary:
	var ids: Array[String] = []
	ids.assign(_group_ids)
	var bag_copy: Array[String] = []
	bag_copy.assign(_bag)
	return {
		"version": DICTIONARY_VERSION,
		"group_ids": ids,
		"bag": bag_copy,
		"refill_count": refill_count,
		"rng_state": _rng.state,
	}


static func from_dictionary(data: Dictionary) -> RefCounted:
	var version: int = int(data.get("version", 0))
	if version != DICTIONARY_VERSION:
		push_warning("[ShuffleBag] versión de estado desconocida: %d" % version)
	var ids: Array[String] = []
	var raw_ids: Variant = data.get("group_ids", [])
	if raw_ids is Array:
		for item: Variant in raw_ids as Array:
			ids.append(str(item))
	var restored: RefCounted = new(ids, 0)
	restored.call("_load_state", data)
	return restored


func _load_state(data: Dictionary) -> void:
	_bag.clear()
	var raw_bag: Variant = data.get("bag", [])
	if raw_bag is Array:
		for item: Variant in raw_bag as Array:
			_bag.append(str(item))
	refill_count = int(data.get("refill_count", 0))
	if data.has("rng_state"):
		_rng.state = int(data["rng_state"])


func _refill() -> void:
	_bag.clear()
	for id: String in _group_ids:
		for _copy: int in range(COPIES_PER_GROUP):
			_bag.append(id)
	UtilsScript.shuffle_strings(_bag, _rng)
	refill_count += 1

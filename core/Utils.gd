extends RefCounted
## Pure helpers shared by rules: seeded RNG creation and Fisher-Yates shuffle.

static func create_rng(seed_value: int = -1) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	seed_rng(rng, seed_value)
	return rng


static func seed_rng(rng: RandomNumberGenerator, seed_value: int) -> void:
	if rng == null:
		return
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()


static func shuffle_strings(items: Array[String], rng: RandomNumberGenerator) -> void:
	if items == null or rng == null:
		return
	for i: int in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var temp: String = items[i]
		items[i] = items[j]
		items[j] = temp

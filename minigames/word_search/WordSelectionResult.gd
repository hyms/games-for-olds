extends RefCounted
## Result of picking words and categories for one game.

var words: Array[String] = []
var category_ids: Array[String] = []


func _init(p_words: Array[String] = [], p_category_ids: Array[String] = []) -> void:
	words.assign(p_words)
	category_ids.assign(p_category_ids)

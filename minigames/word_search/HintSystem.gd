extends RefCounted
## Hints for each word search difficulty level. Three fixed hints per level.

const HINTS_BY_LEVEL: Dictionary = {
	"facil": [
		"Empieza con las letras de la palabra en el tablero.",
		"Busca una palabra corta (4-6 letras) en horizontal o vertical.",
		"La primera pista suele aparecer doble por la izquierda o arriba.",
	],
	"medio": [
		"Cada palabra tiene al menos dos letras en común con su categoria.",
		"Busca una palabra de 7-8 letras en diagonal o horizontal.",
		"La pista puede estar invertida (de derecha a izquierda).",
	],
	"dificil": [
		"Une dos palabras que comparten una letra clave.",
		"Una palabra sale de la esquina opuesta a la actual.",
		"La pista suele seguir un camino que no es recto (diagonal).",
	],
	"maestro": [
		"Las palabras mas complejas suelen doblarse dentro del tablero.",
		"Será mas facil si buscas palabras de 10-12 letras.",
		"Recuerda que el tablero puede tener espacios vacios o sobrerellenos.",
	],
}


static func get_hint(level_id: String, hint_index: int) -> String:
	if level_id.is_empty():
		return "Sin pista disponible."
	if not HINTS_BY_LEVEL.has(level_id):
		return "Pista no disponible en este nivel."
	var hints: Array = HINTS_BY_LEVEL[level_id] as Array
	if hint_index < 0 or hint_index >= hints.size():
		return "Pista no disponible en este nivel."
	return str(hints[hint_index])


static func get_hint_count(level_id: String) -> int:
	if level_id.is_empty() or not HINTS_BY_LEVEL.has(level_id):
		return 0
	var hints: Array = HINTS_BY_LEVEL[level_id] as Array
	return hints.size()


static func get_hints(level_id: String) -> Array[String]:
	return _get_hints_internal(level_id, 3)


static func _get_hints_internal(level_id: String, count: int) -> Array[String]:
	var result: Array[String] = []
	if level_id.is_empty() or not HINTS_BY_LEVEL.has(level_id):
		result.append("Sin pistas disponibles.")
		return result
	var all_hints: Array = HINTS_BY_LEVEL[level_id] as Array
	if all_hints.is_empty():
		result.append("Sin pistas disponibles.")
		return result
	var take: int = clampi(count, 1, all_hints.size())
	for index: int in range(take):
		result.append(str(all_hints[index]))
	return result

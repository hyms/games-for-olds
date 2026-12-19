extends Resource
## Thematic word bank category loaded from resources/themes/themes/*.tres.

const MIN_WORDS: int = 60
const MIN_BANK_WORD_LENGTH: int = 4
const MAX_WORD_LENGTH: int = 15

const ACCENT_REPLACEMENTS: Dictionary = {
	"Á": "A",
	"É": "E",
	"Í": "I",
	"Ó": "O",
	"Ú": "U",
	"Ü": "U",
	"Ñ": "N",
}

@export var category_id: String = ""
@export var theme_name: String = "General"
@export_multiline var description: String = ""
@export var words: Array[String] = []


static func normalize_word(word: String) -> String:
	var upper: String = word.strip_edges().to_upper()
	var cleaned: String = ""
	for index: int in range(upper.length()):
		var character: String = upper[index]
		var base_char: String = character
		if ACCENT_REPLACEMENTS.has(character):
			base_char = str(ACCENT_REPLACEMENTS[character])
		if base_char >= "A" and base_char <= "Z":
			cleaned += base_char
	return cleaned


func validate() -> Array[String]:
	var errors: Array[String] = []
	if category_id.strip_edges().is_empty():
		errors.append("falta category_id")
	if theme_name.strip_edges().is_empty():
		errors.append("falta theme_name")
	if words.size() < MIN_WORDS:
		errors.append("solo %d palabras, mínimo %d" % [words.size(), MIN_WORDS])
	var seen: Dictionary = {}
	for word: String in words:
		var normalized: String = normalize_word(word)
		if normalized.length() == 0:
			errors.append("palabra sin letras válidas: '%s'" % word)
			continue
		if normalized != word:
			errors.append("palabra sin normalizar: '%s' (debe ir como %s)" % [word, normalized])
		if normalized.length() < MIN_BANK_WORD_LENGTH or normalized.length() > MAX_WORD_LENGTH:
			errors.append("longitud %d fuera de %d–%d: '%s'" % [normalized.length(), MIN_BANK_WORD_LENGTH, MAX_WORD_LENGTH, word])
		if seen.has(normalized):
			errors.append("palabra duplicada: '%s'" % normalized)
		else:
			seen[normalized] = true
	if seen.is_empty():
		errors.append("categoría vacía tras el filtro")
	return errors

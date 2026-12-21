extends Control
## Static Sopa de Letras board preview drawn with Palette tokens only.

const PaletteScript = preload("res://autoloads/Palette.gd")

const LETTERS: Array[Array] = [
	["X", "J", "Q", "S", "N", "U"],
	["P", "A", "M", "U", "S", "G"],
	["O", "Z", "Z", "Y", "X", "D"],
	["L", "M", "A", "S", "E", "R"],
	["P", "I", "I", "G", "P", "K"],
	["E", "N", "T", "M", "U", "J"],
	["N", "X", "C", "E", "N", "H"],
]
const CELL: int = 28
const GAP: int = 3
const BORDER: float = 2.0
const FONT_SIZE: int = 18

var _font: Font = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = load("res://assets/fonts/PixelOperator.ttf") as Font
	queue_redraw()


func _draw() -> void:
	var cols: int = LETTERS[0].size() as int
	var rows: int = LETTERS.size()
	var total_w: int = cols * CELL + (cols - 1) * GAP
	var total_h: int = rows * CELL + (rows - 1) * GAP
	var origin: Vector2 = Vector2(floorf((size.x - float(total_w)) / 2.0), floorf((size.y - float(total_h)) / 2.0))
	var cell_fill: Color = PaletteScript.color_of(&"ws_celda", &"word_search")
	var cell_border: Color = PaletteScript.color_of(&"ws_madera_borde", &"word_search")
	var found_fill: Color = PaletteScript.color_of(&"ws_acento", &"word_search")
	var found_border: Color = PaletteScript.color_of(&"ws_encontrado_borde", &"word_search")
	var ink: Color = PaletteScript.color_of(&"text_dark")
	for row: int in range(rows):
		for col: int in range(cols):
			var found: bool = col == 0 and row >= 1
			var rect: Rect2 = Rect2(origin + Vector2(col * (CELL + GAP), row * (CELL + GAP)), Vector2(CELL, CELL))
			draw_rect(rect, found_fill if found else cell_fill, true)
			draw_rect(rect, found_border if found else cell_border, false, BORDER)
			if _font != null:
				var letter: String = str(LETTERS[row][col])
				var ascent: float = _font.get_ascent(FONT_SIZE)
				var descent: float = _font.get_descent(FONT_SIZE)
				var baseline: float = rect.position.y + (CELL - (ascent + descent)) / 2.0 + ascent
				draw_string(_font, Vector2(rect.position.x, baseline), letter, HORIZONTAL_ALIGNMENT_CENTER, float(CELL), FONT_SIZE, ink)

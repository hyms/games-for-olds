extends Control
## Word Search board view: fit layout, drag selection, found cells, invalid
## flash and 3-second hint highlight. Pure state helpers live in Step 4 rules.

signal word_selected(start: Vector2i, end: Vector2i)

const PaletteScript = preload("res://autoloads/Palette.gd")
const StyleFactoryScript = preload("res://core/theme/style_factory.gd")
const DragSelectionScript = preload("res://minigames/word_search/DragSelection.gd")
const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const GenerationResultScript = preload("res://minigames/word_search/GenerationResult.gd")
const WordPlacementScript = preload("res://minigames/word_search/WordPlacement.gd")

const STATE_NORMAL: String = "normal"
const STATE_SELECTED: String = "selected"
const STATE_FOUND: String = "found"
const STATE_HINT: String = "hint"
const MIN_ZOOM: float = 1.0
const MAX_ZOOM: float = 2.5
const ZOOM_STEP: float = 0.25
const INVALID_FLASH_SECONDS: float = 0.5
const HINT_FLASH_SECONDS: float = 3.0
const MIN_CELL_FONT: int = 10
const MAX_CELL_FONT: int = 30

var rows: int = 0
var columns: int = 0
var cell_size: float = 0.0
var gap: float = 0.0
var zoom: float = MIN_ZOOM
var input_enabled: bool = true

var _result: GenerationResultScript = null
var _selection: DragSelectionScript = DragSelectionScript.new()
var _origin: Vector2 = Vector2.ZERO
var _preview: Array[Vector2i] = []
var _invalid_cells: Array[Vector2i] = []
var _invalid_time_left: float = 0.0
var _found_words: Dictionary = {}
var _hint_word: String = ""
var _hint_time_left: float = 0.0
var _cell_font: Font = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	var base_font: FontFile = load("res://assets/fonts/PixelOperator.ttf") as FontFile
	if base_font != null:
		var crisp_font: FontFile = base_font.duplicate() as FontFile
		if crisp_font != null:
			crisp_font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			var bold_font: FontVariation = FontVariation.new()
			bold_font.base_font = crisp_font
			bold_font.variation_embolden = 0.65
			_cell_font = bold_font
		else:
			_cell_font = base_font
	set_process(true)
	resized.connect(_on_resized)


func setup(result: GenerationResultScript) -> void:
	_result = result
	rows = result.rows if result != null else 0
	columns = result.columns if result != null else 0
	zoom = MIN_ZOOM
	scale = Vector2.ONE
	_found_words.clear()
	_invalid_cells.clear()
	_invalid_time_left = 0.0
	_hint_word = ""
	_hint_time_left = 0.0
	_selection = DragSelectionScript.new()
	_preview.clear()
	_compute_layout()
	pivot_offset = size / 2.0
	scale = Vector2(zoom, zoom)
	queue_redraw()


func _process(delta: float) -> void:
	var changed: bool = false
	if _invalid_time_left > 0.0:
		_invalid_time_left = maxf(0.0, _invalid_time_left - delta)
		if _invalid_time_left == 0.0:
			_invalid_cells.clear()
			changed = true
	if _hint_time_left > 0.0:
		_hint_time_left = maxf(0.0, _hint_time_left - delta)
		if _hint_time_left == 0.0:
			_hint_word = ""
			changed = true
	if changed:
		queue_redraw()


func _on_resized() -> void:
	_compute_layout()
	pivot_offset = size / 2.0
	queue_redraw()


func _compute_layout() -> void:
	if rows <= 0 or columns <= 0 or size.x <= 0.0 or size.y <= 0.0:
		cell_size = 0.0
		gap = 0.0
		_origin = Vector2.ZERO
		return
	var grid_size: int = maxi(rows, columns)
	if grid_size <= 8:
		gap = 4.0
	elif grid_size <= 10:
		gap = 3.0
	elif grid_size <= 12:
		gap = 2.0
	else:
		gap = 1.0
	var available_w: float = maxf(1.0, size.x - 2.0)
	var available_h: float = maxf(1.0, size.y - 2.0)
	var fit_w: float = (available_w - gap * float(columns - 1)) / float(columns)
	var fit_h: float = (available_h - gap * float(rows - 1)) / float(rows)
	cell_size = floorf(maxf(1.0, minf(fit_w, fit_h)))
	var total_w: float = cell_size * float(columns) + gap * float(columns - 1)
	var total_h: float = cell_size * float(rows) + gap * float(rows - 1)
	_origin = Vector2(floorf((size.x - total_w) / 2.0), floorf((size.y - total_h) / 2.0))


func set_input_enabled(enabled: bool) -> void:
	input_enabled = enabled
	if not enabled:
		cancel_selection()


func set_zoom(factor: float) -> void:
	zoom = clampf(factor, MIN_ZOOM, MAX_ZOOM)
	pivot_offset = size / 2.0
	scale = Vector2(zoom, zoom)


func zoom_in() -> void:
	set_zoom(zoom + ZOOM_STEP)


func zoom_out() -> void:
	set_zoom(zoom - ZOOM_STEP)


func reset_zoom() -> void:
	set_zoom(MIN_ZOOM)


func get_cell_center(coord: Vector2i) -> Vector2:
	var step: float = cell_size + gap
	return _origin + Vector2(coord.x * step + cell_size / 2.0, coord.y * step + cell_size / 2.0)


func try_get_cell(local_position: Vector2) -> Dictionary:
	if _result == null or cell_size <= 0.0:
		return {"valid": false, "coord": Vector2i.ZERO}
	var point: Vector2 = local_position - _origin
	if point.x < 0.0 or point.y < 0.0:
		return {"valid": false, "coord": Vector2i.ZERO}
	var step: float = cell_size + gap
	var column: int = int(floor(point.x / step))
	var row: int = int(floor(point.y / step))
	if column < 0 or row < 0 or column >= columns or row >= rows:
		return {"valid": false, "coord": Vector2i.ZERO}
	return {"valid": true, "coord": Vector2i(column, row)}


func is_valid_cell(coord: Vector2i) -> bool:
	return _result != null and coord.x >= 0 and coord.y >= 0 and coord.x < columns and coord.y < rows


func begin_selection_at(coord: Vector2i) -> void:
	if not input_enabled or not is_valid_cell(coord):
		return
	_clear_invalid()
	if _selection.is_active:
		_selection.cancel()
	_selection.begin(coord)
	_refresh_preview()


func update_selection_at(coord: Vector2i) -> void:
	if not _selection.is_active:
		return
	_selection.update(coord, rows, columns)
	_refresh_preview()


func end_selection() -> void:
	if not _selection.is_active:
		return
	var completed: Dictionary = _selection.try_complete()
	_preview.clear()
	queue_redraw()
	if bool(completed.get("valid", false)):
		word_selected.emit(completed.get("start", Vector2i.ZERO) as Vector2i, completed.get("end", Vector2i.ZERO) as Vector2i)


func end_selection_at(local_position: Vector2) -> void:
	if not _selection.is_active:
		return
	var hit: Dictionary = try_get_cell(local_position)
	if not bool(hit.get("valid", false)):
		cancel_selection()
		return
	end_selection()


func cancel_selection() -> void:
	_selection.cancel()
	_preview.clear()
	queue_redraw()


func begin_selection(local_position: Vector2) -> void:
	var hit: Dictionary = try_get_cell(local_position)
	if bool(hit.get("valid", false)):
		begin_selection_at(hit.get("coord", Vector2i.ZERO) as Vector2i)


func update_selection(local_position: Vector2) -> void:
	if not _selection.is_active:
		return
	var hit: Dictionary = try_get_cell(local_position)
	if not bool(hit.get("valid", false)):
		cancel_selection()
		return
	update_selection_at(hit.get("coord", Vector2i.ZERO) as Vector2i)


func _refresh_preview() -> void:
	_preview.clear()
	if not _selection.is_active:
		queue_redraw()
		return
	if _selection.is_direction_locked:
		_preview.assign(WordPathScript.build_path(_selection.start, _selection.end))
	else:
		_preview.append(_selection.start)
	queue_redraw()


func flash_invalid(path: Array[Vector2i]) -> void:
	_clear_invalid()
	if path.is_empty():
		return
	_invalid_cells.assign(path)
	_invalid_time_left = INVALID_FLASH_SECONDS
	queue_redraw()


func mark_found(word: String) -> void:
	var placement: WordPlacementScript = _find_placement(word)
	if placement == null:
		return
	_found_words[placement.word] = true
	if _hint_word == placement.word:
		_hint_word = ""
		_hint_time_left = 0.0
	queue_redraw()


func flash_hint(word: String) -> void:
	var placement: WordPlacementScript = _find_placement(word)
	if placement == null:
		return
	_hint_word = placement.word
	_hint_time_left = HINT_FLASH_SECONDS
	queue_redraw()


func get_hint_remaining_time() -> float:
	return _hint_time_left


func get_cell_state(coord: Vector2i) -> String:
	if _result == null:
		return STATE_NORMAL
	for found: String in _found_words.keys():
		var placement: WordPlacementScript = _find_placement(found)
		if placement != null and placement.cells.has(coord):
			return STATE_FOUND
	if not _hint_word.is_empty() and _hint_time_left > 0.0:
		var hint_placement: WordPlacementScript = _find_placement(_hint_word)
		if hint_placement != null and hint_placement.cells.has(coord):
			return STATE_HINT
	if _preview.has(coord) or _invalid_cells.has(coord):
		return STATE_SELECTED
	return STATE_NORMAL


func _clear_invalid() -> void:
	_invalid_cells.clear()
	_invalid_time_left = 0.0


func _find_placement(word: String) -> WordPlacementScript:
	if _result == null:
		return null
	for placement: WordPlacementScript in _result.placements:
		if placement.word == word:
			return placement
	return null


func _gui_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			begin_selection(touch.position)
		else:
			end_selection_at(touch.position)
		accept_event()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		update_selection(drag.position)
		accept_event()
	elif event is InputEventMouseButton:
		var button: InputEventMouseButton = event as InputEventMouseButton
		if button.button_index == MOUSE_BUTTON_LEFT:
			if button.pressed:
				begin_selection(button.position)
			else:
				end_selection_at(button.position)
			accept_event()
	elif event is InputEventMouseMotion:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		if _selection.is_active:
			update_selection(motion.position)
			accept_event()


func _tile_band_inset(distance: int, radius: int) -> int:
	if radius <= 0 or distance >= radius:
		return 0
	return maxi(radius - (distance / StyleFactoryScript.CELL_CORNER_STEP) * StyleFactoryScript.CELL_CORNER_STEP, 0)


func _tile_row_inset(row: int, height: int, radius: int) -> int:
	return maxi(_tile_band_inset(row, radius), _tile_band_inset(height - 1 - row, radius))


func _draw_tile(rect: Rect2, fill: Color, lip: Color, lip_width: int) -> void:
	# Flat pixel tile with a crisp stepped bottom/right lip: two solid layers,
	# no shadow blur, bevel, gradient or anti-aliasing.
	var x: int = int(round(rect.position.x))
	var y: int = int(round(rect.position.y))
	var width: int = int(round(rect.size.x))
	var height: int = int(round(rect.size.y))
	if width <= 0 or height <= 0:
		return
	var radius: int = StyleFactoryScript.cell_corner_radius(width, height)
	if lip_width > 0:
		var lx: int = x + lip_width
		var ly: int = y + lip_width
		for row: int in range(height):
			var inset: int = _tile_row_inset(row, height, radius)
			var row_width: int = width - inset * 2
			if row_width > 0:
				draw_rect(Rect2(float(lx + inset), float(ly + row), float(row_width), 1.0), lip, true)
	for row: int in range(height):
		var inset: int = _tile_row_inset(row, height, radius)
		var row_width: int = width - inset * 2
		if row_width > 0:
			draw_rect(Rect2(float(x + inset), float(y + row), float(row_width), 1.0), fill, true)


func _draw() -> void:
	if _result == null or cell_size <= 0.0:
		return
	var dark: Color = PaletteScript.color_of(&"text_dark")
	var idle_fill: Color = PaletteScript.color_of(&"ws_celda")
	var selected_fill: Color = PaletteScript.color_of(&"celda_seleccion")
	var found_fill: Color = PaletteScript.color_of(&"ws_acento")
	var hint_fill: Color = PaletteScript.color_of(&"pista_acento")
	var invalid_fill: Color = PaletteScript.color_of(&"ws_celda_aviso")
	var step: float = cell_size + gap
	var lip_width: int = clampi(int(gap) - 1, 1, 2)
	var font_size: int = clampi(int(roundf(cell_size * 0.82)), MIN_CELL_FONT, MAX_CELL_FONT)
	for y: int in range(rows):
		for x: int in range(columns):
			var coord: Vector2i = Vector2i(x, y)
			var pos: Vector2 = _origin + Vector2(x * step, y * step)
			var rect: Rect2 = Rect2(pos, Vector2(cell_size, cell_size))
			var state: String = get_cell_state(coord)
			var fill: Color = idle_fill
			var lip_state: StringName = &"normal"
			if state == STATE_FOUND:
				fill = found_fill
				lip_state = &"found"
			elif state == STATE_HINT:
				fill = hint_fill
				lip_state = &"hint"
			elif state == STATE_SELECTED:
				fill = selected_fill
				lip_state = &"selected"
			if _invalid_cells.has(coord) and state != STATE_FOUND and state != STATE_HINT:
				fill = invalid_fill
				lip_state = &"invalid"
			var lip: Color = PaletteScript.color_of(StyleFactoryScript.cell_lip_token(lip_state), &"word_search")
			_draw_tile(rect, fill, lip, lip_width)
			if _cell_font != null:
				var letter: String = _result.get_letter(coord)
				var text_size: Vector2 = _cell_font.get_string_size(letter, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
				var text_pos: Vector2 = pos + Vector2(
					(cell_size - text_size.x) / 2.0,
					(cell_size + text_size.y) / 2.0 - _cell_font.get_descent(font_size)
				)
				draw_string(_cell_font, text_pos, letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, dark)
	if _selection.is_active and _selection.is_direction_locked and _selection.end != _selection.start:
		var from: Vector2 = get_cell_center(_selection.start)
		var to: Vector2 = get_cell_center(_selection.end)
		draw_line(from, to, found_fill, 4.0)
		draw_circle(from, 4.0, found_fill)
		draw_circle(to, 4.0, found_fill)

extends MinigameBase
## Word Search screen. Rules stay in pure scripts; this node owns presentation,
## drag wiring, hints, timer and score, and emits results to GameHost.

const ScenePath: String = "res://minigames/word_search/WordSearchMain.tscn"
const StyleFactoryScript = preload("res://core/theme/style_factory.gd")
const PaletteScript = preload("res://autoloads/Palette.gd")
const WordSearchRunScript = preload("res://minigames/word_search/WordSearchRun.gd")
const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const WordSearchGeneratorScript = preload("res://minigames/word_search/WordSearchGenerator.gd")
const GenerationResultScript = preload("res://minigames/word_search/GenerationResult.gd")
const WordPlacementScript = preload("res://minigames/word_search/WordPlacement.gd")
const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const WordSelectionResultScript = preload("res://minigames/word_search/WordSelectionResult.gd")
const BoardScript = preload("res://minigames/word_search/WordSearchBoard.gd")
const GAME_ID: String = "word_search"
const MAX_HINTS: int = 3

@onready var hud: TopHud = %TopHud
@onready var board_frame: PanelContainer = %BoardFrame
@onready var board: BoardScript = %Board
@onready var words_panel: PanelContainer = %WordsPanel
@onready var word_list: RichTextLabel = %WordList
@onready var btn_hint: Button = %BtnHint
@onready var btn_reset: Button = %BtnReset
@onready var btn_zoom_out: Button = %BtnZoomOut
@onready var btn_zoom_in: Button = %BtnZoomIn

var run: WordSearchRunScript = WordSearchRunScript.new()
var config: DifficultyConfigScript = null
var result: GenerationResultScript = null

var _order: Array[String] = []
var _found_order: Array[String] = []
var _pending: Dictionary = {}
var _hints_left: int = MAX_HINTS
var _invalid_selections: int = 0
var _elapsed_seconds: float = 0.0
var _running: bool = false
var _paused: bool = false
var _completed: bool = false
var _wired: bool = false
var _seed: int = -1


func _ready() -> void:
	board_frame.add_theme_stylebox_override("panel", StyleFactoryScript.board_frame())
	words_panel.add_theme_stylebox_override("panel", StyleFactoryScript.word_panel())
	word_list.add_theme_color_override("default_color", PaletteScript.color_of(&"text_dark"))
	_wire()
	set_process(true)


func _wire() -> void:
	if _wired:
		return
	_wired = true
	if hud != null:
		hud.pause_pressed.connect(_on_pause_pressed)
		hud.back_pressed.connect(_on_back_pressed)
	if board != null:
		board.word_selected.connect(_on_word_selected)
	if btn_hint != null:
		btn_hint.pressed.connect(_on_hint_pressed)
	if btn_reset != null:
		btn_reset.pressed.connect(_on_reset_pressed)
	if btn_zoom_in != null:
		btn_zoom_in.pressed.connect(_on_zoom_in_pressed)
	if btn_zoom_out != null:
		btn_zoom_out.pressed.connect(_on_zoom_out_pressed)


func setup(config_data: Dictionary) -> void:
	super.setup(config_data)
	var difficulty_id: String = str(config_data.get("difficulty_id", config_data.get("level_id", "facil")))
	if difficulty_id.is_empty():
		difficulty_id = "facil"
	var loaded: DifficultyConfigScript = DifficultyCatalogScript.load_by_id(difficulty_id)
	if loaded == null:
		loaded = DifficultyCatalogScript.first()
	run = WordSearchRunScript.new()
	run.select(loaded)
	_seed = int(config_data.get("seed", -1))
	if _seed >= 0:
		run.reset_bag(_seed)


func start_game() -> void:
	_wire()
	config = run.resolve_difficulty()
	if config == null:
		push_error("[WordSearchMain] no hay dificultad cargada")
		return
	var selection: WordSelectionResultScript = run.pick_words(_seed)
	var generator: WordSearchGeneratorScript = WordSearchGeneratorScript.new()
	result = generator.generate(config, selection.words, _seed)
	_order.clear()
	_found_order.clear()
	_pending.clear()
	for placement: WordPlacementScript in result.placements:
		if not _pending.has(placement.word):
			_pending[placement.word] = true
			_order.append(placement.word)
	_hints_left = MAX_HINTS
	_invalid_selections = 0
	_elapsed_seconds = 0.0
	_running = true
	_paused = false
	_completed = false
	if board != null:
		board.set_input_enabled(true)
		board.setup(result)
	_render_hud()
	_update_hint_button()
	board.queue_redraw()


func set_paused(active: bool) -> void:
	_paused = active
	if board != null:
		board.set_input_enabled(not active)


func get_hints_remaining() -> int:
	return _hints_left


func get_pause_message() -> String:
	return "La partida está en pausa. Pistas: %d/%d" % [_hints_left, MAX_HINTS]


func is_completed() -> bool:
	return _completed


func get_elapsed_seconds() -> int:
	return int(ceil(maxf(0.0, _elapsed_seconds)))


func get_total_words() -> int:
	return _order.size()


func get_found_words() -> Array[String]:
	return _found_order.duplicate()


func get_pending_word_count() -> int:
	return _pending.size()


func complete_word_for_test(word: String) -> bool:
	if not _pending.has(word):
		return false
	var placement: WordPlacementScript = _find_placement(word)
	if placement == null:
		return false
	_accept_word(word, placement.cells)
	return true


func _process(delta: float) -> void:
	if _running and not _paused and not _completed:
		_elapsed_seconds += delta
		if hud != null:
			hud.set_time(_format_time(get_elapsed_seconds()))


func _on_word_selected(start: Vector2i, end: Vector2i) -> void:
	if _completed or _paused or result == null:
		return
	var path: Array[Vector2i] = WordPathScript.build_path(start, end)
	var word: String = result.read_path(start, end)
	if path.size() < 2 or word.is_empty():
		_invalid_selections += 1
		board.flash_invalid(path)
		return
	if _found_order.has(word):
		board.flash_invalid(path)
		return
	if not _pending.has(word):
		_invalid_selections += 1
		board.flash_invalid(path)
		return
	_accept_word(word, path)


func _accept_word(word: String, cells: Array[Vector2i]) -> void:
	_pending.erase(word)
	_found_order.append(word)
	board.mark_found(word)
	_render_hud()
	if _pending.is_empty():
		_complete_game()


func _complete_game() -> void:
	if _completed:
		return
	_completed = true
	_running = false
	if board != null:
		board.set_input_enabled(false)
	var seconds: int = get_elapsed_seconds()
	var score: int = _calculate_score(seconds)
	var stats_progress: Dictionary = {
		"found": _found_order.size(),
		"total": _order.size(),
		"hints_used": MAX_HINTS - _hints_left,
	}
	finished.emit({
		"game_id": GAME_ID,
		"level_id": config.id,
		"won": true,
		"time_seconds": float(seconds),
		"score": score,
		"progress": stats_progress,
	})


func _calculate_score(seconds_elapsed: int) -> int:
	var multiplier: float = 1.0
	match config.id:
		"medio":
			multiplier = 1.25
		"dificil":
			multiplier = 1.5
		"maestro":
			multiplier = 2.0
	var hints_used: int = MAX_HINTS - _hints_left
	var base_score: float = float(_found_order.size() * 100 + maxi(0, config.par_seconds - seconds_elapsed) - hints_used * 50)
	return maxi(0, int(roundf(base_score * multiplier)))


func _on_hint_pressed() -> void:
	if _hints_left <= 0 or _pending.is_empty() or _completed or _paused:
		return
	var target: String = ""
	for word: String in _order:
		if _pending.has(word):
			target = word
			break
	if target.is_empty():
		return
	_hints_left -= 1
	_update_hint_button()
	board.flash_hint(target)


func _on_reset_pressed() -> void:
	if _paused:
		return
	setup(game_config)
	start_game()


func _on_zoom_in_pressed() -> void:
	if board != null:
		board.zoom_in()


func _on_zoom_out_pressed() -> void:
	if board != null:
		board.zoom_out()


func _on_pause_pressed() -> void:
	if _completed:
		return
	paused_requested.emit()


func _on_back_pressed() -> void:
	back_requested.emit()


func _update_hint_button() -> void:
	if btn_hint == null:
		return
	btn_hint.text = "Pista (%d)" % _hints_left if _hints_left > 0 else "Sin pistas"
	btn_hint.disabled = _hints_left <= 0 or _completed


func _render_hud() -> void:
	if hud != null and config != null:
		var level_number: int = DifficultyCatalogScript.level_number_for(config.id)
		hud.setup("SOPA DE LETRAS", "%s · NIVEL %d" % [config.display_name.to_upper(), level_number], _format_time(get_elapsed_seconds()), "%d/%d Palabras" % [_found_order.size(), _order.size()])
	_update_word_list()


func _update_word_list() -> void:
	if word_list == null:
		return
	var parts: Array[String] = []
	for word: String in _order:
		if _pending.has(word):
			parts.append(word)
	var found_color: String = PaletteScript.color_of(&"ws_tachado").to_html(false)
	for word: String in _found_order:
		parts.append("[color=#%s][s]%s[/s][/color]" % [found_color, word])
	word_list.text = " | ".join(parts)


func _find_placement(word: String) -> WordPlacementScript:
	if result == null:
		return null
	for placement: WordPlacementScript in result.placements:
		if placement.word == word:
			return placement
	return null


func _format_time(total_seconds: int) -> String:
	var safe: int = maxi(0, total_seconds)
	return "%02d:%02d" % [safe / 60, safe % 60]

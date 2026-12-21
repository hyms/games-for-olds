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
const ZOOM_MIN_PERCENT: int = 100
const ZOOM_MAX_PERCENT: int = 250

@onready var hud: TopHud = %TopHud
@onready var board_frame: PanelContainer = %BoardFrame
@onready var board: BoardScript = %Board
@onready var words_panel: PanelContainer = %WordsPanel
@onready var word_list: RichTextLabel = %WordList
@onready var zoom_readout: PanelContainer = %ZoomReadout
@onready var zoom_label: Label = %ZoomLabel
@onready var btn_zoom_out: Button = %BtnZoomOut
@onready var btn_zoom_in: Button = %BtnZoomIn
@onready var confirm_overlay: Control = %ConfirmOverlay
@onready var confirm_card: PanelContainer = %Card
@onready var confirm_title: Label = %ConfirmTitle
@onready var confirm_message: Label = %ConfirmMessage
@onready var btn_confirm_cancel: Button = %BtnConfirmCancel
@onready var btn_confirm_accept: Button = %BtnConfirmAccept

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
var _last_time_text: String = ""
var _confirming: bool = false
var _confirmation_action: String = ""
var _confirmation_origin: Control = null


func _ready() -> void:
	board_frame.add_theme_stylebox_override("panel", StyleFactoryScript.board_frame())
	words_panel.add_theme_stylebox_override("panel", StyleFactoryScript.word_panel())
	word_list.add_theme_color_override("default_color", PaletteScript.color_of(&"text_dark"))
	_wire()
	_update_zoom_controls()
	var theme_manager: Node = get_node_or_null("/root/ThemeManager") as Node
	if theme_manager != null and theme_manager.has_signal("text_size_changed"):
		var callback: Callable = Callable(self, "_on_text_size_changed")
		if not theme_manager.is_connected("text_size_changed", callback):
			theme_manager.connect("text_size_changed", callback)
	var size_id: String = "normal"
	if theme_manager != null:
		size_id = str(theme_manager.get("current_text_size"))
	_apply_text_size(size_id)
	set_process(true)


func _wire() -> void:
	if _wired:
		return
	_wired = true
	if hud != null:
		hud.pause_pressed.connect(_on_pause_pressed)
		hud.back_pressed.connect(_on_back_pressed)
		if hud.back_button != null:
			hud.back_button.tooltip_text = "Atrás"
			hud.back_button.accessibility_name = "Atrás"
			hud.back_button.accessibility_description = "Salir de la partida"
		if hud.pause_button != null:
			hud.pause_button.tooltip_text = "Pausa"
			hud.pause_button.accessibility_name = "Pausa"
			hud.pause_button.accessibility_description = "Pausar la partida"
	if board != null:
		board.word_selected.connect(_on_word_selected)
	if btn_zoom_in != null:
		btn_zoom_in.pressed.connect(_on_zoom_in_pressed)
	if btn_zoom_out != null:
		btn_zoom_out.pressed.connect(_on_zoom_out_pressed)
	if btn_confirm_cancel != null:
		btn_confirm_cancel.pressed.connect(_on_confirmation_cancel)
	if btn_confirm_accept != null:
		btn_confirm_accept.pressed.connect(_on_confirmation_accept)
	_configure_focus_order()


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
	if _confirming:
		_close_confirmation(false)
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
	_last_time_text = ""
	_running = true
	_paused = false
	_completed = false
	if board != null:
		board.set_input_enabled(true)
		board.setup(result)
	_render_hud()
	_update_zoom_controls()
	board.queue_redraw()


func set_paused(active: bool) -> void:
	if active and _confirming:
		_close_confirmation(false)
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
	if _running and not _paused and not _completed and not _confirming:
		_elapsed_seconds += delta
		if hud != null:
			var time_text: String = _format_time(get_elapsed_seconds())
			if time_text != _last_time_text:
				_last_time_text = time_text
				hud.set_time(time_text)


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
	board.flash_hint(target)


func _on_reset_pressed() -> void:
	if _paused or _completed or _confirming:
		return
	if _has_progress():
		_open_confirmation("reset")
	else:
		_perform_reset()


func _perform_reset() -> void:
	setup(game_config)
	start_game()


func _on_zoom_in_pressed() -> void:
	if _paused or _completed or _confirming:
		return
	if board != null:
		board.zoom_in()
		_update_zoom_controls()


func _on_zoom_out_pressed() -> void:
	if _paused or _completed or _confirming:
		return
	if board != null:
		board.zoom_out()
		_update_zoom_controls()


func _on_pause_pressed() -> void:
	if _completed or _confirming:
		return
	paused_requested.emit()


func _on_back_pressed() -> void:
	_request_back()


func _request_back() -> void:
	if _paused or _completed or _confirming:
		return
	if _has_progress():
		_open_confirmation("back")
	else:
		back_requested.emit()


func _has_progress() -> bool:
	return not _found_order.is_empty() or _elapsed_seconds > 0.0


func get_hint_label() -> String:
	return "Pista (%d)" % _hints_left if _hints_left > 0 else "Sin pistas"


func use_hint() -> void:
	_on_hint_pressed()


func _update_zoom_controls() -> void:
	if zoom_label == null:
		return
	var zoom_value: float = 1.0
	if board != null:
		zoom_value = float(board.zoom)
	var percent: int = clampi(int(roundf(zoom_value * 100.0)), ZOOM_MIN_PERCENT, ZOOM_MAX_PERCENT)
	var at_min: bool = percent <= ZOOM_MIN_PERCENT
	var at_max: bool = percent >= ZOOM_MAX_PERCENT
	zoom_label.text = "Zoom: %d%%" % percent
	zoom_label.accessibility_name = "Zoom actual: %d por ciento" % percent
	if btn_zoom_out != null:
		btn_zoom_out.disabled = at_min
		btn_zoom_out.tooltip_text = "Reducir zoom (mínimo 100%)" if at_min else "Reducir zoom"
		btn_zoom_out.accessibility_description = (
			"Zoom actual: %d por ciento. Límite mínimo alcanzado." % percent
			if at_min
			else "Zoom actual: %d por ciento." % percent
		)
	if btn_zoom_in != null:
		btn_zoom_in.disabled = at_max
		btn_zoom_in.tooltip_text = "Ampliar zoom (máximo 250%)" if at_max else "Ampliar zoom"
		btn_zoom_in.accessibility_description = (
			"Zoom actual: %d por ciento. Límite máximo alcanzado." % percent
			if at_max
			else "Zoom actual: %d por ciento." % percent
		)


func _render_hud() -> void:
	if hud != null and config != null:
		var level_number: int = DifficultyCatalogScript.level_number_for(config.id)
		var time_text: String = _format_time(get_elapsed_seconds())
		_last_time_text = time_text
		hud.setup("SOPA DE LETRAS", "%s · NIVEL %d" % [config.display_name.to_upper(), level_number], time_text, "%d/%d Palabras" % [_found_order.size(), _order.size()])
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


func _on_text_size_changed(size_id: String) -> void:
	_apply_text_size(size_id)


func _apply_text_size(size_id: String) -> void:
	var readout_size: int = 20
	var dialog_size: int = 20
	match size_id:
		"large":
			readout_size = 24
			dialog_size = 24
		"xlarge":
			readout_size = 28
			dialog_size = 28
	if zoom_label != null:
		zoom_label.add_theme_font_size_override(&"font_size", readout_size)
	if btn_zoom_out != null:
		btn_zoom_out.add_theme_font_size_override(&"font_size", readout_size)
	if btn_zoom_in != null:
		btn_zoom_in.add_theme_font_size_override(&"font_size", readout_size)
	if confirm_title != null:
		confirm_title.add_theme_font_size_override(&"font_size", dialog_size)
	if confirm_message != null:
		confirm_message.add_theme_font_size_override(&"font_size", dialog_size)
	if btn_confirm_cancel != null:
		btn_confirm_cancel.add_theme_font_size_override(&"font_size", dialog_size)
	if btn_confirm_accept != null:
		btn_confirm_accept.add_theme_font_size_override(&"font_size", dialog_size)


func _configure_focus_order() -> void:
	var chain: Array[Control] = []
	if hud != null:
		if hud.back_button != null:
			chain.append(hud.back_button)
		if hud.pause_button != null:
			chain.append(hud.pause_button)
	for control: Control in [btn_zoom_out, btn_zoom_in]:
		if control != null:
			chain.append(control)
	var count: int = chain.size()
	for index: int in range(count):
		var current: Control = chain[index]
		var previous: Control = chain[(index + count - 1) % count]
		var next: Control = chain[(index + 1) % count]
		current.focus_previous = current.get_path_to(previous)
		current.focus_next = current.get_path_to(next)
	if btn_confirm_cancel != null and btn_confirm_accept != null:
		btn_confirm_cancel.focus_previous = btn_confirm_cancel.get_path_to(btn_confirm_accept)
		btn_confirm_cancel.focus_next = btn_confirm_cancel.get_path_to(btn_confirm_accept)
		btn_confirm_accept.focus_previous = btn_confirm_accept.get_path_to(btn_confirm_cancel)
		btn_confirm_accept.focus_next = btn_confirm_accept.get_path_to(btn_confirm_cancel)


func _set_background_focus_enabled(enabled: bool) -> void:
	var controls: Array[Control] = []
	if hud != null:
		if hud.back_button != null:
			controls.append(hud.back_button)
		if hud.pause_button != null:
			controls.append(hud.pause_button)
	for control: Control in [btn_zoom_out, btn_zoom_in]:
		if control != null:
			controls.append(control)
	for control: Control in controls:
		control.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func _open_confirmation(action: String) -> void:
	if confirm_overlay == null or _paused or _completed or _confirming:
		return
	_confirming = true
	_confirmation_action = action
	_confirmation_origin = hud.back_button if hud != null else null
	var title_text: String = "¿REINICIAR PARTIDA?"
	var message_text: String = "Se borrarán el tiempo, las pistas y las palabras encontradas."
	var cancel_text: String = "Cancelar"
	var cancel_tooltip: String = "Cancelar"
	var cancel_accessible: String = "Cancelar"
	var accept_text: String = "Reiniciar"
	var accept_tooltip: String = "Reiniciar partida"
	var accept_accessible: String = "Reiniciar partida"
	if action == "back":
		title_text = "¿SALIR DE LA PARTIDA?"
		message_text = "Se perderá el progreso de esta partida."
		cancel_text = "Continuar"
		cancel_tooltip = "Continuar la partida"
		cancel_accessible = "Continuar la partida"
		accept_text = "Salir"
		accept_tooltip = "Salir de la partida"
		accept_accessible = "Salir de la partida"
	if confirm_title != null:
		confirm_title.text = title_text
		confirm_title.accessibility_name = title_text
	if confirm_message != null:
		confirm_message.text = message_text
		confirm_message.accessibility_name = message_text
	if btn_confirm_cancel != null:
		btn_confirm_cancel.text = cancel_text
		btn_confirm_cancel.tooltip_text = cancel_tooltip
		btn_confirm_cancel.accessibility_name = cancel_accessible
	if btn_confirm_accept != null:
		btn_confirm_accept.text = accept_text
		btn_confirm_accept.tooltip_text = accept_tooltip
		btn_confirm_accept.accessibility_name = accept_accessible
	confirm_overlay.accessibility_name = title_text
	if confirm_card != null:
		confirm_card.accessibility_name = title_text
	confirm_overlay.visible = true
	if board != null:
		board.set_input_enabled(false)
	_set_background_focus_enabled(false)
	if btn_confirm_cancel != null:
		btn_confirm_cancel.grab_focus.call_deferred()


func _close_confirmation(restore_focus: bool = true) -> void:
	_confirming = false
	if confirm_overlay != null:
		confirm_overlay.visible = false
	_set_background_focus_enabled(true)
	if board != null and not _paused and not _completed:
		board.set_input_enabled(true)
	var origin: Control = _confirmation_origin
	_confirmation_origin = null
	_confirmation_action = ""
	if restore_focus and origin != null and is_instance_valid(origin) and origin.visible:
		origin.grab_focus.call_deferred()


func _on_confirmation_cancel() -> void:
	if not _confirming:
		return
	_close_confirmation(true)


func _on_confirmation_accept() -> void:
	if not _confirming:
		return
	var action: String = _confirmation_action
	if action == "reset":
		_close_confirmation(false)
		_perform_reset()
	elif action == "back":
		_close_confirmation(false)
		back_requested.emit()
	else:
		_close_confirmation(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _handle_back_request():
			get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		_handle_back_request()


func _handle_back_request() -> bool:
	if _paused or _completed:
		return false
	if _confirming:
		_on_confirmation_cancel()
		return true
	_request_back()
	return true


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

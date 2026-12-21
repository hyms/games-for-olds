extends SceneTree
## Headless Step 5 smoke: menu -> selector -> game -> pause -> resume/exit ->
## drag/win -> save -> menu, repeated 20 times with leak/state checks.

const MAIN_MENU_PATH: String = "res://ui/main_menu/MainMenu.tscn"
const SELECTOR_PATH: String = "res://ui/difficulty_selector/DifficultySelector.tscn"
const HOST_PATH: String = "res://scenes/game/GameHost.tscn"
const CYCLES: int = 20
const SMOKE_SAVE: String = "/tmp/opencode/step5_smoke_save.json"
const SMOKE_BACKUP: String = "/tmp/opencode/step5_smoke_save.json.bak"

var _failed: int = 0
var _checks: int = 0
var _scene_manager: Node = null
var _save_manager: Node = null


func _init() -> void:
	call_deferred("_run")


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failed += 1
		print("SMOKE_FAIL: %s" % label)


func _run() -> void:
	_scene_manager = get_root().get_node_or_null("SceneManager")
	_save_manager = get_root().get_node_or_null("SaveManager")
	_check(_scene_manager != null, "SceneManager autoload exists")
	_check(_save_manager != null, "SaveManager autoload exists")
	if _scene_manager == null or _save_manager == null:
		quit(1)
		return
	_cleanup_files()
	_save_manager.call("set_save_paths", SMOKE_SAVE, SMOKE_BACKUP)
	_save_manager.call("load_data")

	_scene_manager.set("current_scene_path", "res://scenes/boot/Boot.tscn")
	await _go_main_menu()
	var baseline_orphans: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var max_orphans: int = baseline_orphans
	for cycle: int in range(CYCLES):
		await _run_cycle(cycle)
		await process_frame
		await process_frame
		_check(not paused, "cycle %d tree unpaused after menu return" % cycle)
		_check((_scene_manager.call("take_pending_game_config") as Dictionary).is_empty(), "cycle %d pending config cleared" % cycle)
		var orphans: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		max_orphans = maxi(max_orphans, orphans)
		_check(orphans <= baseline_orphans + 2, "cycle %d orphan nodes stable (%d vs %d)" % [cycle, orphans, baseline_orphans])

	var stats: Dictionary = _save_manager.call("get_stats", "word_search") as Dictionary
	_check(int(stats.get("Wins", 0)) == CYCLES, "20 wins persisted (got %d)" % int(stats.get("Wins", 0)))
	_check(int(stats.get("Plays", 0)) == CYCLES, "20 plays persisted (got %d)" % int(stats.get("Plays", 0)))
	_check(FileAccess.file_exists(SMOKE_SAVE), "save file persisted")
	var saved_text: String = FileAccess.get_file_as_string(SMOKE_SAVE)
	_check(saved_text.contains("\"Wins\":20") or saved_text.contains("\"Wins\": 20"), "saved JSON has 20 wins")
	_check(current_scene != null and current_scene.scene_file_path == MAIN_MENU_PATH, "ends on MainMenu")
	var root_children: int = get_root().get_child_count()
	print("STEP5_SMOKE checks=%d failed=%d cycles=%d wins=%d orphans_baseline=%d orphans_max=%d root_children=%d" % [
		_checks, _failed, CYCLES, int(stats.get("Wins", 0)), baseline_orphans, max_orphans, root_children
	])
	_cleanup_files()
	quit(0 if _failed == 0 else 1)


func _run_cycle(cycle: int) -> void:
	var menu: Node = current_scene
	_check(menu != null and menu.scene_file_path == MAIN_MENU_PATH, "cycle %d starts on menu" % cycle)
	var card: Button = menu.find_child("GameCardWordSearch", true, false) as Button
	_check(card != null and not card.disabled, "cycle %d word search card enabled" % cycle)
	card.emit_signal("pressed")
	await _scene_manager.scene_changed
	_check(current_scene.scene_file_path == SELECTOR_PATH, "cycle %d selector opened" % cycle)

	var selector: Node = current_scene
	var level_button: Button = selector.find_child("Btn_facil", true, false) as Button
	_check(level_button != null, "cycle %d facil button exists" % cycle)
	level_button.emit_signal("pressed")
	await _scene_manager.scene_changed
	_check(current_scene.scene_file_path == HOST_PATH, "cycle %d GameHost opened" % cycle)

	var host: Node = current_scene
	var game: Node = host.get("minigame") as Node
	_check(game != null, "cycle %d minigame spawned" % cycle)
	if game == null:
		return
	_check(game.has_method("setup") and game.has_method("start_game") and game.has_method("set_paused"), "cycle %d MinigameBase contract" % cycle)
	_check(game.get("result") != null, "cycle %d board generated" % cycle)

	# Real pause -> resume.
	await _press_pause(host, game)
	_check(paused, "cycle %d tree paused" % cycle)
	var modal: Control = host.get("result_modal") as Control
	_check(modal != null and modal.visible, "cycle %d pause modal visible" % cycle)
	if modal != null:
		_check(modal.process_mode == Node.PROCESS_MODE_WHEN_PAUSED, "cycle %d modal WHEN_PAUSED" % cycle)
		var title_label: Label = modal.find_child("Title", true, false) as Label
		_check(title_label != null and title_label.text == "PAUSA", "cycle %d pause title PAUSA" % cycle)
	await _press_modal_action(modal, "resume")
	await process_frame
	_check(not paused, "cycle %d tree resumed" % cycle)
	_check(modal != null and not modal.visible, "cycle %d pause modal hidden" % cycle)
	_check(not bool(game.call("is_completed")), "cycle %d game still running after resume" % cycle)

	# On first cycle also verify pause -> exit returns cleanly to menu, then re-enter.
	if cycle == 0:
		await _press_pause(host, game)
		_check(paused, "exit path tree paused")
		await _press_modal_action(modal, "exit")
		await _scene_manager.scene_changed
		_check(current_scene != null and current_scene.scene_file_path == MAIN_MENU_PATH, "pause exit returns to menu")
		_check(not paused, "pause exit unpauses tree")
		# Re-enter for the actual win cycle.
		var menu_again: Node = current_scene
		var card_again: Button = menu_again.find_child("GameCardWordSearch", true, false) as Button
		card_again.emit_signal("pressed")
		await _scene_manager.scene_changed
		var selector_again: Node = current_scene
		var level_again: Button = selector_again.find_child("Btn_facil", true, false) as Button
		level_again.emit_signal("pressed")
		await _scene_manager.scene_changed
		host = current_scene
		game = host.get("minigame") as Node
		modal = host.get("result_modal") as Control

	# Hints: exactly 3 available in pause modal and decrement with 3 s highlight.
	_check(int(game.call("get_hints_remaining")) == 3, "cycle %d starts with 3 hints" % cycle)
	_check(game.find_child("BtnHint", true, false) == null, "cycle %d hint moved out of footer" % cycle)
	_check(game.find_child("BtnReset", true, false) == null, "cycle %d reset moved out of footer" % cycle)
	await _press_pause(host, game)
	var hint_button: Button = modal.find_child("Action_hint", true, false) as Button
	_check(hint_button != null and hint_button.text == "Pista (3)", "cycle %d pause modal hint Spanish" % cycle)
	if hint_button != null:
		hint_button.emit_signal("pressed")
	else:
		modal.emit_signal("action_selected", "hint")
	await process_frame
	await process_frame
	_check(not paused, "cycle %d hint action resumes game" % cycle)
	_check(int(game.call("get_hints_remaining")) == 2, "cycle %d hint decremented" % cycle)
	var board: Node = game.find_child("Board", true, false) as Node
	_check(board != null and float(board.call("get_hint_remaining_time")) > 2.9, "cycle %d hint flash ~3s" % cycle)
	await _press_pause(host, game)
	var hint_button_after: Button = modal.find_child("Action_hint", true, false) as Button
	_check(hint_button_after != null and hint_button_after.text == "Pista (2)", "cycle %d pause modal hint updates Spanish" % cycle)
	await _press_modal_action(modal, "resume")
	await process_frame

	# Drag first word through the real board selection path.
	var result: Variant = game.get("result")
	var placements: Array = result.get("placements") as Array
	_check(not placements.is_empty(), "cycle %d has placements" % cycle)
	if not placements.is_empty():
		var first_placement: Variant = placements[0]
		var word: String = str(first_placement.get("word"))
		var cells: Array = first_placement.get("cells") as Array
		var start_cell: Vector2i = first_placement.get("start") as Vector2i
		var end_cell: Vector2i = cells[cells.size() - 1] as Vector2i
		board.call("begin_selection_at", start_cell)
		board.call("update_selection_at", end_cell)
		board.call("end_selection")
		var found_after_drag: Array = game.call("get_found_words") as Array
		_check(found_after_drag.has(word), "cycle %d drag found %s" % [cycle, word])
		# Complete the rest through the public gameplay helper.
		for index: int in range(1, placements.size()):
			var next_word: String = str((placements[index] as Variant).get("word"))
			game.call("complete_word_for_test", next_word)
	_check(bool(game.call("is_completed")), "cycle %d board completed" % cycle)
	await process_frame
	_check(modal != null and modal.visible, "cycle %d victory modal visible" % cycle)
	var victory_title: Label = modal.find_child("Title", true, false) as Label if modal != null else null
	_check(victory_title != null and victory_title.text == "FELICIDADES", "cycle %d victory title FELICIDADES" % cycle)
	await _press_modal_action(modal, "exit")
	await _scene_manager.scene_changed
	_check(current_scene != null and current_scene.scene_file_path == MAIN_MENU_PATH, "cycle %d victory exit returns to menu" % cycle)


func _press_pause(host: Node, game: Node) -> void:
	var pause_button: Button = game.find_child("BtnPause", true, false) as Button
	_check(pause_button != null, "pause button exists")
	if pause_button != null:
		pause_button.emit_signal("pressed")
	else:
		game.emit_signal("paused_requested")
	await process_frame
	await process_frame


func _press_modal_action(modal: Control, action_id: String) -> void:
	if modal == null:
		_check(false, "modal exists for action %s" % action_id)
		return
	var button: Button = modal.find_child("Action_%s" % action_id, true, false) as Button
	if button != null:
		button.emit_signal("pressed")
	else:
		modal.emit_signal("action_selected", action_id)
	await process_frame


func _go_main_menu() -> void:
	_scene_manager.call("go_to_main_menu")
	await _scene_manager.scene_changed


func _cleanup_files() -> void:
	for path: String in [SMOKE_SAVE, SMOKE_BACKUP, SMOKE_SAVE + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

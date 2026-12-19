extends Node
## Autoload: persistence, statistics, progress and user settings.
## Save schema stays compatible with previous PascalCase JSON saves.

const SAVE_VERSION: int = 1
const SAVE_FILE_NAME: String = "save_data.json"
const BACKUP_FILE_NAME: String = "save_data.json.bak"
const PROGRESS_FILE_NAME: String = "wordsearch_progress.json"
const DEFAULT_LEVEL_ID: String = "facil"
const WINS_TO_UNLOCK_NEXT_LEVEL: int = 20
const KNOWN_GAMES: Array[String] = ["word_search", "tangram", "blocks"]

var data: Dictionary = {}

var settings: Dictionary:
	get:
		var value: Variant = data.get("Settings", {})
		if value is Dictionary:
			return value as Dictionary
		return {}

var _save_path: String = ""
var _backup_path: String = ""
var _progress_path: String = ""


func _ready() -> void:
	_save_path = ProjectSettings.globalize_path("user://" + SAVE_FILE_NAME)
	_backup_path = ProjectSettings.globalize_path("user://" + BACKUP_FILE_NAME)
	_progress_path = ProjectSettings.globalize_path("user://" + PROGRESS_FILE_NAME)
	DirAccess.make_dir_recursive_absolute(_save_path.get_base_dir())
	load_data()


func set_save_paths(save_path: String, backup_path: String) -> void:
	_save_path = save_path
	_backup_path = backup_path


func _make_settings() -> Dictionary:
	return {
		"TextSize": "normal",
		"Theme": "default",
		"AudioEnabled": true,
		"MusicEnabled": true,
	}


func _make_stats() -> Dictionary:
	return {
		"CurrentLevelId": DEFAULT_LEVEL_ID,
		"Plays": 0,
		"Wins": 0,
		"BestTimeSeconds": null,
		"BestScore": 0,
	}


func _make_data() -> Dictionary:
	var stats_by_game: Dictionary = {}
	for game_id: String in KNOWN_GAMES:
		stats_by_game[game_id] = _make_stats()
	return {
		"Version": SAVE_VERSION,
		"Settings": _make_settings(),
		"Stats": stats_by_game,
	}


func _ensure_defaults() -> void:
	if not data.has("Version"):
		data["Version"] = SAVE_VERSION
	if not (data.get("Settings") is Dictionary):
		data["Settings"] = _make_settings()
	else:
		var loaded_settings: Dictionary = data["Settings"] as Dictionary
		var defaults: Dictionary = _make_settings()
		for key: String in defaults.keys():
			if not loaded_settings.has(key):
				loaded_settings[key] = defaults[key]
	if not (data.get("Stats") is Dictionary):
		data["Stats"] = {}
	var stats_by_game: Dictionary = data["Stats"] as Dictionary
	for game_id: String in KNOWN_GAMES:
		if not (stats_by_game.get(game_id) is Dictionary):
			stats_by_game[game_id] = _make_stats()
		else:
			var game_stats: Dictionary = stats_by_game[game_id] as Dictionary
			var defaults: Dictionary = _make_stats()
			for key: String in defaults.keys():
				if not game_stats.has(key):
					game_stats[key] = defaults[key]


func _migrate() -> void:
	var version: int = int(data.get("Version", 1))
	if version < SAVE_VERSION:
		data["Version"] = SAVE_VERSION
		print("[SaveManager] migrado a v%d" % SAVE_VERSION)


func _restore_from_backup_or_defaults() -> void:
	if not _backup_path.is_empty() and FileAccess.file_exists(_backup_path):
		var backup_file: FileAccess = FileAccess.open(_backup_path, FileAccess.READ)
		if backup_file != null:
			var backup_text: String = backup_file.get_as_text()
			backup_file.close()
			var parsed: Variant = JSON.parse_string(backup_text)
			if parsed is Dictionary:
				data = parsed as Dictionary
				_migrate()
				_ensure_defaults()
				save_to_file()
				return
	data = _make_data()
	save_to_file()


func load_data() -> void:
	data = _make_data()
	if _save_path.is_empty() or not FileAccess.file_exists(_save_path):
		save_to_file()
		return
	var file: FileAccess = FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		push_error("[SaveManager] no se pudo abrir el guardado: %s" % error_string(FileAccess.get_open_error()))
		_restore_from_backup_or_defaults()
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_error("[SaveManager] archivo corrupto, restaurando respaldo o por defecto")
		_restore_from_backup_or_defaults()
		return
	data = parsed as Dictionary
	_migrate()
	_ensure_defaults()
	var stats_count: int = (data.get("Stats", {}) as Dictionary).size()
	print("[SaveManager] cargado: v%d, %d juegos" % [int(data.get("Version", SAVE_VERSION)), stats_count])


func save_to_file() -> void:
	if data.is_empty() or _save_path.is_empty():
		return
	var tmp_path: String = _save_path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] error al guardar: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data))
	file.close()
	if FileAccess.file_exists(_save_path):
		DirAccess.copy_absolute(_save_path, _backup_path)
	var error: Error = DirAccess.rename_absolute(tmp_path, _save_path)
	if error != OK:
		push_error("[SaveManager] error al guardar: %s" % error_string(error))


func save_progress(level_id: String, completed_games: int) -> void:
	if _progress_path.is_empty():
		_progress_path = ProjectSettings.globalize_path("user://" + PROGRESS_FILE_NAME)
	var file: FileAccess = FileAccess.open(_progress_path, FileAccess.WRITE)
	if file == null:
		push_error("[SaveManager] error al guardar progreso")
		return
	file.store_string(JSON.stringify({"LevelId": level_id, "Completed": completed_games}))
	file.close()


func load_progress(level_id: String) -> int:
	if _progress_path.is_empty():
		_progress_path = ProjectSettings.globalize_path("user://" + PROGRESS_FILE_NAME)
	if not FileAccess.file_exists(_progress_path):
		return 0
	var file: FileAccess = FileAccess.open(_progress_path, FileAccess.READ)
	if file == null:
		return 0
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		var progress: Dictionary = parsed as Dictionary
		if str(progress.get("LevelId", "")) == level_id:
			return int(progress.get("Completed", 0))
	return 0


func _next_level_id(current_level_id: String) -> String:
	match current_level_id:
		"facil":
			return "medio"
		"medio":
			return "dificil"
		"dificil":
			return "maestro"
		_:
			return ""


func register_result(game_id: String, level_id: String, won: bool, time_seconds: float, score: int) -> void:
	if game_id.is_empty():
		return
	_ensure_defaults()
	var stats_by_game: Dictionary = data["Stats"] as Dictionary
	if not (stats_by_game.get(game_id) is Dictionary):
		stats_by_game[game_id] = _make_stats()
	var stats: Dictionary = stats_by_game[game_id] as Dictionary
	stats["Plays"] = int(stats.get("Plays", 0)) + 1
	if won:
		stats["Wins"] = int(stats.get("Wins", 0)) + 1
		var best_time: Variant = stats.get("BestTimeSeconds")
		if best_time == null or time_seconds < float(best_time):
			stats["BestTimeSeconds"] = time_seconds
		if score > int(stats.get("BestScore", 0)):
			stats["BestScore"] = score
		var next_id: String = _next_level_id(level_id)
		if not next_id.is_empty():
			stats["CurrentLevelId"] = next_id
		elif str(stats.get("CurrentLevelId", "")).is_empty():
			stats["CurrentLevelId"] = level_id
		if int(stats.get("Wins", 0)) >= WINS_TO_UNLOCK_NEXT_LEVEL and not next_id.is_empty():
			print("[SaveLevelUnlock] Nivel %s completado con %d+ victorias, desbloqueando %s" % [level_id, WINS_TO_UNLOCK_NEXT_LEVEL, next_id])
	else:
		if score > int(stats.get("BestScore", 0)):
			stats["BestScore"] = score
	save_to_file()


func reset_stats() -> void:
	data = _make_data()
	save_to_file()


func get_stats(game_id: String) -> Dictionary:
	if data.is_empty():
		data = _make_data()
	_ensure_defaults()
	var stats_by_game: Dictionary = data["Stats"] as Dictionary
	if stats_by_game.get(game_id) is Dictionary:
		return stats_by_game[game_id] as Dictionary
	return {}


func save_settings() -> void:
	save_to_file()

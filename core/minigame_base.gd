class_name MinigameBase
extends Control
## Shared contract for every minigame. Minigames emit; GameHost decides
## pause, persistence, modal flow and navigation.

signal finished(result: Dictionary)
signal paused_requested()
signal back_requested()

var game_config: Dictionary = {}


func setup(config: Dictionary) -> void:
	game_config = config.duplicate(true)


func start_game() -> void:
	pass


func set_paused(active: bool) -> void:
	pass

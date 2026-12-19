extends Control
## Main menu: game carousel, stats/settings navigation, quit and locked cards.

const DIFFICULTY_SCENE: String = "res://ui/difficulty_selector/DifficultySelector.tscn"
const STATS_SCENE: String = "res://ui/stats/StatsScreen.tscn"
const SETTINGS_SCENE: String = "res://ui/settings/SettingsScreen.tscn"

@onready var carousel: ScrollContainer = %Carousel
@onready var row: HBoxContainer = %Row
@onready var spacer_left: Control = %SpacerLeft
@onready var spacer_right: Control = %SpacerRight
@onready var card_word_search: Button = %GameCardWordSearch
@onready var card_tangram: Button = %GameCardTangram
@onready var card_blocks: Button = %GameCardBlocks
@onready var btn_stats: Button = %BtnStats
@onready var btn_settings: Button = %BtnSettings
@onready var btn_quit: Button = %BtnQuit

var _cards: Array[Button] = []


func _ready() -> void:
	_cards = [card_word_search, card_tangram, card_blocks]
	_configure_cards()
	_connect_buttons()
	if carousel != null:
		carousel.get_h_scroll_bar().visible = false
		carousel.get_v_scroll_bar().visible = false
		carousel.resized.connect(_layout_carousel)
	call_deferred("_layout_carousel")
	call_deferred("_focus_initial_card")


func _configure_cards() -> void:
	if card_word_search.has_method("configure"):
		card_word_search.call("configure", "word_search", "Sopa de Letras", "Jugar", load("res://assets/icons/magnifier.png") as Texture2D, false)
	if card_tangram.has_method("configure"):
		card_tangram.call("configure", "tangram", "Tangram / Puzles", "Próximamente", load("res://assets/icons/star.png") as Texture2D, true)
	if card_blocks.has_method("configure"):
		card_blocks.call("configure", "blocks", "Lógica de Bloques", "Próximamente", load("res://assets/icons/check.png") as Texture2D, true)


func _connect_buttons() -> void:
	card_word_search.pressed.connect(_on_word_search_pressed)
	card_word_search.focus_entered.connect(_center_on.bind(card_word_search))
	btn_stats.pressed.connect(_on_stats_pressed)
	btn_settings.pressed.connect(_on_settings_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)


func _focus_initial_card() -> void:
	if not card_word_search.disabled:
		card_word_search.grab_focus()
	_center_on(card_word_search)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		_move_focus(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_move_focus(1)
		get_viewport().set_input_as_handled()


func _move_focus(direction: int) -> void:
	if _cards.is_empty():
		return
	var current: Control = get_viewport().gui_get_focus_owner() as Control
	var index: int = _cards.find(current as Button)
	if index < 0:
		index = 0
	for step: int in range(1, _cards.size() + 1):
		var next_index: int = posmod(index + direction * step, _cards.size())
		var next_card: Button = _cards[next_index]
		if not next_card.disabled:
			next_card.grab_focus()
			return


func _layout_carousel() -> void:
	if carousel == null or row == null:
		return
	var card_width: float = 200.0
	var separation: float = 14.0
	var peek: float = maxf(0.0, (carousel.size.x - card_width) / 2.0 - separation)
	spacer_left.custom_minimum_size = Vector2(peek, 0)
	spacer_right.custom_minimum_size = Vector2(peek, 0)
	_center_on(card_word_search)


func _center_on(card: Button) -> void:
	if card == null or carousel == null or row == null or carousel.size.x <= 0.0:
		return
	var target: float = card.position.x + card.size.x / 2.0 - carousel.size.x / 2.0
	var max_scroll: float = maxf(0.0, row.size.x - carousel.size.x)
	carousel.scroll_horizontal = int(clampf(target, 0.0, max_scroll))


func _on_word_search_pressed() -> void:
	_go_to(DIFFICULTY_SCENE)


func _on_stats_pressed() -> void:
	_go_to(STATS_SCENE)


func _on_settings_pressed() -> void:
	_go_to(SETTINGS_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _go_to(path: String) -> void:
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null:
		scene_manager.call("go_to", path)
	else:
		get_tree().change_scene_to_file(path)

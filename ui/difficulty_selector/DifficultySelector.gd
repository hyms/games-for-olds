extends Control
## Difficulty selector for Sopa de Letras.
## Reference-warm submenu: standalone Atrás, title, four best-time cards and footer.

signal difficulty_selected(level_id: String)

const PaletteScript = preload("res://autoloads/Palette.gd")
const PixelButtonScene: PackedScene = preload("res://scenes/ui/components/PixelButton.tscn")
const GAME_HOST_SCENE: String = "res://scenes/game/GameHost.tscn"
const CARD_SIZE: Vector2 = Vector2(280, 74)
const LEVELS: Array[Dictionary] = [
	{"id": "facil", "name": "Fácil"},
	{"id": "medio", "name": "Medio"},
	{"id": "dificil", "name": "Difícil"},
	{"id": "maestro", "name": "Experto"},
]
const TROPHY_PATTERN: Array[String] = [
	"....dddd....",
	"...dghggd...",
	".dd.dggd.dd.",
	".dd.dggd.dd.",
	"..d.dggd.d..",
	"...dggggd...",
	"....dggd....",
	".....dd.....",
	"....dggd....",
	"...dggggd...",
	"..dddddddd..",
	"............",
]

@onready var btn_back: Button = %BtnBack
@onready var levels_box: VBoxContainer = %Levels
@onready var footer: HBoxContainer = %Footer
@onready var footer_label: Label = %FooterLabel
@onready var trophy_rect: TextureRect = %Trophy

var selected_level_id: String = "facil"
var _stats: Dictionary = {}


func _ready() -> void:
	resized.connect(queue_redraw)
	queue_redraw()
	if btn_back != null and not btn_back.pressed.is_connected(_on_back_pressed):
		btn_back.pressed.connect(_on_back_pressed)
	if trophy_rect != null:
		trophy_rect.texture = _make_trophy_texture()
	_load_best_times()
	_build_levels()
	_update_footer()


func _draw() -> void:
	var width: float = maxf(size.x, 1.0)
	var height: float = maxf(size.y, 1.0)
	draw_rect(Rect2(Vector2.ZERO, Vector2(width, height)), PaletteScript.color_of(&"ws_submenu_fondo", &"word_search"))
	var seam: Color = PaletteScript.with_alpha(PaletteScript.color_of(&"ws_madera_sombra", &"word_search"), 0.18)
	var highlight: Color = PaletteScript.with_alpha(PaletteScript.color_of(&"ws_crema_borde", &"word_search"), 0.10)
	var y: float = 52.0
	while y < height:
		draw_line(Vector2(0.0, y), Vector2(width, y), seam, 2.0)
		draw_line(Vector2(0.0, y + 2.0), Vector2(width, y + 2.0), highlight, 1.0)
		y += 72.0


func _load_best_times() -> void:
	_stats = {}
	var save: Node = get_node_or_null("/root/SaveManager") as Node
	if save != null and save.has_method("get_stats"):
		var loaded: Variant = save.call("get_stats", "word_search")
		if loaded is Dictionary:
			_stats = loaded as Dictionary


func _best_time_for_level(level_id: String) -> Variant:
	if _stats.is_empty():
		return null
	var per_level: Variant = _stats.get("BestTimesByLevel", null)
	if per_level is Dictionary and (per_level as Dictionary).has(level_id):
		return (per_level as Dictionary)[level_id]
	if level_id == selected_level_id:
		return _stats.get("BestTimeSeconds")
	return null


func _format_time(value: Variant) -> String:
	if value == null:
		return "--:--"
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return "--:--"
	var total: int = maxi(0, int(round(float(value))))
	return "%02d:%02d" % [total / 60, total % 60]


func _update_footer() -> void:
	if footer_label != null:
		footer_label.text = "Mejores tiempos globales"
	var global_best: Variant = null
	if not _stats.is_empty():
		global_best = _stats.get("BestTimeSeconds")
	var tip: String = "Sin tiempos guardados" if global_best == null else "Mejor tiempo global: %s" % _format_time(global_best)
	if footer != null:
		footer.tooltip_text = tip
	if footer_label != null:
		footer_label.tooltip_text = tip


func _build_levels() -> void:
	for child: Node in levels_box.get_children():
		levels_box.remove_child(child)
		child.queue_free()
	for level: Dictionary in LEVELS:
		levels_box.add_child(_create_card(level))


func _create_card(level: Dictionary) -> Button:
	var level_id: String = str(level.get("id", "facil"))
	var level_name: String = str(level.get("name", ""))
	var selected: bool = level_id == selected_level_id
	var button: Button = PixelButtonScene.instantiate() as Button
	button.name = "Btn_%s" % level_id
	button.text = ""
	button.custom_minimum_size = CARD_SIZE
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.tooltip_text = "Dificultad %s" % level_name
	if button.has_method("set_role"):
		button.call("set_role", &"DifficultyCardSelected" if selected else &"DifficultyCard")
	button.pressed.connect(_on_level_pressed.bind(level_id))
	var content: MarginContainer = MarginContainer.new()
	content.name = "Content"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("margin_left", 8)
	content.add_theme_constant_override("margin_top", 3)
	content.add_theme_constant_override("margin_right", 8)
	content.add_theme_constant_override("margin_bottom", 5)
	button.add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "VBox"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	content.add_child(box)
	var title_label: Label = Label.new()
	title_label.name = "TitleLabel"
	title_label.theme_type_variation = &"DifficultyCardTitle"
	title_label.text = level_name
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title_label)
	var band: PanelContainer = PanelContainer.new()
	band.name = "TimeBand"
	band.theme_type_variation = &"DifficultyBandSelected" if selected else &"DifficultyBandIdle"
	band.custom_minimum_size = Vector2(0, 28)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(band)
	var time_label: Label = Label.new()
	time_label.name = "TimeLabel"
	time_label.theme_type_variation = &"DifficultyBestTime" if selected else &"DifficultyBestTimeIdle"
	time_label.text = "Mejor tiempo: %s" % _format_time(_best_time_for_level(level_id))
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	time_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.add_child(time_label)
	return button


func _make_trophy_texture() -> ImageTexture:
	var logical_size: int = 12
	var scale: int = 2
	var image: Image = Image.create(logical_size * scale, logical_size * scale, false, Image.FORMAT_RGBA8)
	image.fill(PaletteScript.transparent())
	var colors: Dictionary = {
		"d": PaletteScript.color_of(&"ws_madera_sombra", &"word_search"),
		"g": PaletteScript.color_of(&"amarillo"),
		"h": PaletteScript.color_of(&"ws_crema_suave", &"word_search"),
	}
	for row: int in range(TROPHY_PATTERN.size()):
		var line: String = TROPHY_PATTERN[row]
		for col: int in range(line.length()):
			var key: String = line.substr(col, 1)
			if not colors.has(key):
				continue
			var color: Color = colors[key] as Color
			for dy: int in range(scale):
				for dx: int in range(scale):
					image.set_pixel(col * scale + dx, row * scale + dy, color)
	return ImageTexture.create_from_image(image)


func _on_level_pressed(level_id: String) -> void:
	selected_level_id = level_id
	difficulty_selected.emit(level_id)
	_refresh_cards()
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null and scene_manager.has_method("go_to_game"):
		scene_manager.call("go_to_game", GAME_HOST_SCENE, {
			"game_id": "word_search",
			"level_id": level_id,
			"difficulty_id": level_id,
			"seed": -1,
		})


func _refresh_cards() -> void:
	for level: Dictionary in LEVELS:
		var level_id: String = str(level.get("id", ""))
		var selected: bool = level_id == selected_level_id
		var button: Button = levels_box.get_node_or_null("Btn_%s" % level_id) as Button
		if button != null and button.has_method("set_role"):
			button.call("set_role", &"DifficultyCardSelected" if selected else &"DifficultyCard")
		if button == null:
			continue
		var band: PanelContainer = button.find_child("TimeBand", true, false) as PanelContainer
		if band != null:
			band.theme_type_variation = &"DifficultyBandSelected" if selected else &"DifficultyBandIdle"
		var time_label: Label = button.find_child("TimeLabel", true, false) as Label
		if time_label != null:
			time_label.theme_type_variation = &"DifficultyBestTime" if selected else &"DifficultyBestTimeIdle"


func _on_back_pressed() -> void:
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null:
		scene_manager.call("go_to_main_menu")

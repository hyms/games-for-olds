extends RefCounted
## Pixel-art style factory: builds StyleBoxFlat and the single runtime Theme
## from Palette.gd tokens. No color literals allowed in this file.

const PaletteScript = preload("res://autoloads/Palette.gd")
const RADIUS: int = 0
const BORDER_WIDTH: int = 3
const DISABLED_BORDER_WIDTH: int = 2
const HARD_SHADOW_SIZE: int = 1
const HARD_SHADOW_OFFSET: Vector2 = Vector2(3, 3)
const HOVER_SHADOW_OFFSET: Vector2 = Vector2(4, 4)
const BUTTON_HIGHLIGHT_TOKEN: StringName = &"ws_crema_suave"
const CORNER_RADIUS: int = 6
const CORNER_STEP: int = 2
const HIGHLIGHT_WIDTH: int = 2
const PRESS_SHIFT: int = 2
const CORNER_DETAIL: int = 2
const CELL_CORNER_RADIUS: int = 5
const CELL_CORNER_STEP: int = 2
const MIN_TOUCH: int = 56

## Cohesive three-color pixel button/plaque box: fill + dark outline/hard
## shadow + light top/left highlight, drawn once by the engine with integer
## stepped corners. Exposes the same inspection properties as StyleBoxFlat.
class PixelFrame extends StyleBox:
	var anti_aliasing: bool = false
	var corner_detail: int = 2
	var corner_step: int = 2
	var corner_radius_top_left: int = 0
	var corner_radius_top_right: int = 0
	var corner_radius_bottom_right: int = 0
	var corner_radius_bottom_left: int = 0
	var border_width_left: int = 0
	var border_width_top: int = 0
	var border_width_right: int = 0
	var border_width_bottom: int = 0
	var bg_color: Color
	var border_color: Color
	var highlight_color: Color
	var highlight_width: int = 0
	var shadow_color: Color
	var shadow_size: int = 0
	var shadow_offset: Vector2 = Vector2.ZERO
	var shadow_enabled: bool = false
	var draw_center: bool = true

	func set_border_width_all(width: int) -> void:
		border_width_left = width
		border_width_top = width
		border_width_right = width
		border_width_bottom = width

	func set_corner_radius_all(radius: int) -> void:
		corner_radius_top_left = radius
		corner_radius_top_right = radius
		corner_radius_bottom_right = radius
		corner_radius_bottom_left = radius

	func _get_minimum_size() -> Vector2:
		var left: float = content_margin_left if content_margin_left >= 0.0 else float(border_width_left)
		var top: float = content_margin_top if content_margin_top >= 0.0 else float(border_width_top)
		var right: float = content_margin_right if content_margin_right >= 0.0 else float(border_width_right)
		var bottom: float = content_margin_bottom if content_margin_bottom >= 0.0 else float(border_width_bottom)
		return Vector2(left + right, top + bottom)

	func _radius() -> int:
		return maxi(maxi(corner_radius_top_left, corner_radius_top_right), maxi(corner_radius_bottom_right, corner_radius_bottom_left))

	func _band_inset(distance: int, radius: int) -> int:
		if radius <= 0 or distance >= radius:
			return 0
		var step: int = maxi(1, corner_step)
		return maxi(radius - (distance / step) * step, 0)

	func _row_inset(row: int, height: int) -> int:
		var radius: int = _radius()
		var top: int = _band_inset(row, radius)
		var bottom: int = _band_inset(height - 1 - row, radius)
		return maxi(top, bottom)

	func _add_rect(ci: RID, x: int, y: int, width: int, height: int, color: Color) -> void:
		if width <= 0 or height <= 0:
			return
		RenderingServer.canvas_item_add_rect(ci, Rect2(float(x), float(y), float(width), float(height)), color)

	func _draw_solid_shape(ci: RID, x: int, y: int, width: int, height: int, color: Color) -> void:
		var run_y: int = -1
		var run_x: int = 0
		var run_w: int = 0
		for row: int in range(height):
			var inset: int = _row_inset(row, height)
			var left: int = x + inset
			var row_width: int = width - inset * 2
			if row_width <= 0:
				continue
			if run_y >= 0 and left == run_x and row_width == run_w:
				continue
			if run_y >= 0:
				_add_rect(ci, run_x, y + run_y, run_w, row - run_y, color)
			run_y = row
			run_x = left
			run_w = row_width
		if run_y >= 0:
			_add_rect(ci, run_x, y + run_y, run_w, height - run_y, color)

	func _draw_fill_shape(ci: RID, x: int, y: int, width: int, height: int, color: Color) -> void:
		var top_y: int = border_width_top
		var bottom_y: int = height - border_width_bottom
		var run_y: int = -1
		var run_x: int = 0
		var run_w: int = 0
		for row: int in range(top_y, bottom_y):
			var inset: int = _row_inset(row, height)
			var left: int = x + inset + border_width_left
			var row_width: int = width - inset * 2 - border_width_left - border_width_right
			if row_width <= 0:
				continue
			if run_y >= 0 and left == run_x and row_width == run_w:
				continue
			if run_y >= 0:
				_add_rect(ci, run_x, y + run_y, run_w, row - run_y, color)
			run_y = row
			run_x = left
			run_w = row_width
		if run_y >= 0:
			_add_rect(ci, run_x, y + run_y, run_w, bottom_y - run_y, color)

	func _draw_ring(ci: RID, x: int, y: int, width: int, height: int, color: Color) -> void:
		var run_y: int = -1
		var run_x: int = 0
		var run_w: int = 0
		for row: int in range(height):
			var inset: int = _row_inset(row, height)
			var left: int = x + inset
			var row_width: int = width - inset * 2
			if row_width <= 0:
				continue
			var full_band: bool = row < border_width_top or row >= height - border_width_bottom
			var spans: Array[Vector2i] = []
			if full_band:
				spans.append(Vector2i(left, row_width))
			else:
				spans.append(Vector2i(left, mini(border_width_left, row_width)))
				var right_width: int = mini(border_width_right, row_width - border_width_left)
				if right_width > 0:
					spans.append(Vector2i(left + row_width - right_width, right_width))
			for span: Vector2i in spans:
				if run_y >= 0 and span.x == run_x and span.y == run_w:
					continue
				if run_y >= 0:
					_add_rect(ci, run_x, y + run_y, run_w, row - run_y, color)
				run_y = row
				run_x = span.x
				run_w = span.y
		if run_y >= 0:
			_add_rect(ci, run_x, y + run_y, run_w, height - run_y, color)

	func _draw_highlight(ci: RID, x: int, y: int, width: int, height: int) -> void:
		if highlight_width <= 0:
			return
		var fill_top: int = border_width_top
		var fill_bottom: int = height - border_width_bottom
		if fill_top >= fill_bottom:
			return
		# Top highlight follows the stepped fill rows.
		for row: int in range(fill_top, mini(fill_top + highlight_width, fill_bottom)):
			var inset: int = _row_inset(row, height)
			var left: int = x + inset + border_width_left
			var row_width: int = width - inset * 2 - border_width_left - border_width_right
			_add_rect(ci, left, y + row, row_width, 1, highlight_color)
		# Left highlight follows the stepped left edge, stopping at the bottom border.
		var run_y: int = -1
		var run_x: int = 0
		for row: int in range(fill_top, fill_bottom):
			var inset: int = _row_inset(row, height)
			var left: int = x + inset + border_width_left
			var avail: int = width - inset * 2 - border_width_left - border_width_right
			var strip: int = mini(highlight_width, avail)
			if run_y >= 0 and left == run_x:
				continue
			if run_y >= 0:
				_add_rect(ci, run_x, y + run_y, strip, row - run_y, highlight_color)
			run_y = row
			run_x = left
		if run_y >= 0:
			_add_rect(ci, run_x, y + run_y, mini(highlight_width, width - _row_inset(fill_bottom - 1, height) * 2 - border_width_left - border_width_right), fill_bottom - run_y, highlight_color)

	func _draw(to_canvas_item: RID, rect: Rect2) -> void:
		var x: int = int(round(rect.position.x))
		var y: int = int(round(rect.position.y))
		var width: int = int(round(rect.size.x))
		var height: int = int(round(rect.size.y))
		if width <= 0 or height <= 0:
			return
		if shadow_enabled and shadow_size > 0:
			var expand: int = shadow_size
			var sx: int = x + int(round(shadow_offset.x)) - expand
			var sy: int = y + int(round(shadow_offset.y)) - expand
			_draw_solid_shape(to_canvas_item, sx, sy, width + expand * 2, height + expand * 2, shadow_color)
		if not draw_center:
			_draw_ring(to_canvas_item, x, y, width, height, border_color)
			return
		_draw_solid_shape(to_canvas_item, x, y, width, height, border_color)
		_draw_fill_shape(to_canvas_item, x, y, width, height, bg_color)
		_draw_highlight(to_canvas_item, x, y, width, height)

static func _c(token: StringName, scope: StringName = &"") -> Color:
	return PaletteScript.color_of(token, scope)

static func _font(path: String) -> Font:
	return load(path) as Font

static func _margins(box: StyleBoxFlat, left: float, top: float, right: float, bottom: float) -> StyleBoxFlat:
	box.content_margin_left = left
	box.content_margin_top = top
	box.content_margin_right = right
	box.content_margin_bottom = bottom
	return box

static func make_box(bg_token: StringName, border_token: StringName, border_width: int = BORDER_WIDTH, radius: int = RADIUS, shadow: bool = true, scope: StringName = &"", shadow_token: StringName = &"sombra") -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PaletteScript.opaque(_c(bg_token, scope))
	box.border_color = PaletteScript.opaque(_c(border_token, scope))
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	if shadow:
		box.shadow_size = 2
		box.shadow_color = PaletteScript.opaque(_c(shadow_token, scope))
		box.shadow_offset = Vector2(2, 2)
	return box

static func empty_box() -> StyleBoxEmpty:
	return StyleBoxEmpty.new()

static func _pixel_panel_frame(
	fill_token: StringName,
	border_token: StringName,
	highlight_token: StringName,
	border_width: int,
	highlight_width: int,
	margin_h: float,
	margin_v: float,
	shadow_offset: Vector2,
	scope: StringName
) -> PixelFrame:
	var box: PixelFrame = PixelFrame.new()
	box.bg_color = PaletteScript.opaque(_c(fill_token, scope))
	box.border_color = PaletteScript.opaque(_c(border_token, scope))
	box.highlight_color = PaletteScript.opaque(_c(highlight_token, scope))
	box.shadow_color = box.border_color
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.corner_step = CORNER_STEP
	box.set_corner_radius_all(CORNER_RADIUS)
	box.set_border_width_all(border_width)
	box.highlight_width = highlight_width
	box.shadow_size = HARD_SHADOW_SIZE
	box.shadow_offset = shadow_offset
	box.shadow_enabled = true
	box.draw_center = true
	box.content_margin_left = margin_h
	box.content_margin_top = margin_v
	box.content_margin_right = margin_h
	box.content_margin_bottom = margin_v
	return box

static func menu_action_plate() -> PixelFrame:
	return _pixel_panel_frame(
		&"ws_crema_borde",
		&"ws_madera_borde",
		BUTTON_HIGHLIGHT_TOKEN,
		BORDER_WIDTH,
		HIGHLIGHT_WIDTH,
		12.0,
		3.0,
		HARD_SHADOW_OFFSET,
		&"word_search"
	)

static func plate(scope: StringName = &"word_search") -> StyleBoxFlat:
	return _margins(make_box(&"crema_suave", &"madera_borde", 2, RADIUS, true, scope), 12.0, 4.0, 12.0, 4.0)

static func title_panel(scope: StringName = &"") -> PixelFrame:
	return _pixel_panel_frame(
		&"ws_crema_suave",
		&"ws_madera_borde",
		&"ws_crema",
		2,
		2,
		4.0,
		7.0,
		Vector2(2, 2),
		scope
	)

static func hud_title_band() -> PixelFrame:
	var box: PixelFrame = PixelFrame.new()
	box.bg_color = PaletteScript.opaque(_c(&"ws_crema_suave", &"word_search"))
	box.border_color = box.bg_color
	box.highlight_color = box.bg_color
	box.shadow_color = box.bg_color
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.corner_step = CORNER_STEP
	box.set_corner_radius_all(CORNER_RADIUS)
	box.set_border_width_all(0)
	box.highlight_width = 0
	box.shadow_size = 0
	box.shadow_offset = Vector2.ZERO
	box.shadow_enabled = false
	box.draw_center = true
	box.content_margin_left = 4.0
	box.content_margin_top = 6.0
	box.content_margin_right = 4.0
	box.content_margin_bottom = 4.0
	return box

static func hud_timer_box() -> PixelFrame:
	var box: PixelFrame = PixelFrame.new()
	box.bg_color = PaletteScript.opaque(_c(&"fondo"))
	box.border_color = box.bg_color
	box.highlight_color = box.bg_color
	box.shadow_color = box.bg_color
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.corner_step = CORNER_STEP
	box.set_corner_radius_all(CORNER_RADIUS)
	box.set_border_width_all(0)
	box.highlight_width = 0
	box.shadow_size = 0
	box.shadow_offset = Vector2.ZERO
	box.shadow_enabled = false
	box.draw_center = true
	box.content_margin_left = 8.0
	box.content_margin_top = 3.0
	box.content_margin_right = 8.0
	box.content_margin_bottom = 3.0
	return box

static func subtitle_panel(scope: StringName = &"") -> PixelFrame:
	return _pixel_panel_frame(
		&"ws_crema",
		&"ws_madera_borde",
		&"ws_crema_suave",
		2,
		1,
		8.0,
		4.0,
		Vector2(2, 2),
		scope
	)

static func hud_metric_badge() -> PixelFrame:
	return _pixel_panel_frame(
		&"ws_crema",
		&"ws_madera_borde",
		&"ws_crema_suave",
		2,
		1,
		4.0,
		2.0,
		Vector2(2, 2),
		&"word_search"
	)

static func confirm_card() -> PixelFrame:
	return _pixel_panel_frame(
		&"ws_crema_suave",
		&"ws_madera_borde",
		&"ws_crema",
		3,
		2,
		16.0,
		14.0,
		HARD_SHADOW_OFFSET,
		&"word_search"
	)

static func board_frame() -> PixelFrame:
	var box: PixelFrame = _pixel_panel_frame(
		&"ws_fondo",
		&"ws_madera_borde",
		&"ws_fondo",
		BORDER_WIDTH,
		0,
		6.0,
		6.0,
		Vector2.ZERO,
		&"word_search"
	)
	box.shadow_enabled = false
	box.shadow_size = 0
	return box

static func word_panel() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema_suave", &"ws_madera_borde", 3, RADIUS, true), 16.0, 12.0, 16.0, 12.0)

static func modal_card() -> StyleBoxFlat:
	return _margins(make_box(&"placa", &"tinta", 2, RADIUS, true), 18.0, 16.0, 18.0, 16.0)

static func metal_plate(scope: StringName = &"") -> StyleBoxFlat:
	return _margins(make_box(&"placa", &"tinta", 2, RADIUS, true, scope), 12.0, 10.0, 12.0, 10.0)

static func warm_card() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema_suave", &"ws_madera_borde", 2, RADIUS, true), 14.0, 12.0, 14.0, 12.0)

static func warm_title_plate() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema", &"ws_madera_borde", 2, RADIUS, true), 12.0, 8.0, 12.0, 8.0)

static func warm_badge() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema", &"ws_crema_borde", 2, RADIUS, false), 10.0, 4.0, 10.0, 4.0)

static func wood_backdrop() -> StyleBoxFlat:
	return make_box(&"ws_fondo", &"ws_madera_borde", 0, RADIUS, false)

static func modal_backdrop() -> StyleBoxFlat:
	var box: StyleBoxFlat = make_box(&"text_dark", &"borde", 0, 0, false)
	box.bg_color = PaletteScript.with_alpha(_c(&"text_dark"), 0.72)
	return box

static func _state_box(fill_token: StringName, border_token: StringName, state: StringName, draw_center: bool = true, highlight_token: StringName = BUTTON_HIGHLIGHT_TOKEN) -> PixelFrame:
	var border_width: int = DISABLED_BORDER_WIDTH if state == &"disabled" else BORDER_WIDTH
	var box: PixelFrame = PixelFrame.new()
	box.bg_color = PaletteScript.opaque(_c(fill_token, &"word_search"))
	box.border_color = PaletteScript.opaque(_c(border_token, &"word_search"))
	box.highlight_color = PaletteScript.opaque(_c(highlight_token, &"word_search"))
	box.shadow_color = box.border_color
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.corner_step = CORNER_STEP
	box.set_corner_radius_all(CORNER_RADIUS)
	box.set_border_width_all(border_width)
	box.draw_center = draw_center and state != &"focus"
	box.highlight_width = 0 if state == &"disabled" or state == &"focus" else HIGHLIGHT_WIDTH
	if state == &"normal" or state == &"hover":
		box.shadow_size = HARD_SHADOW_SIZE
		box.shadow_offset = HOVER_SHADOW_OFFSET if state == &"hover" else HARD_SHADOW_OFFSET
		box.shadow_enabled = true
	var shift: int = PRESS_SHIFT if state == &"pressed" else 0
	box.content_margin_left = 14.0
	box.content_margin_right = 14.0
	box.content_margin_top = float(8 + shift)
	box.content_margin_bottom = float(8 - shift)
	var cue: StringName = StringName("focus_ring") if state == &"focus" else StringName("relief_shift") if state == &"hover" else StringName("press_shift") if state == &"pressed" else StringName("flat") if state == &"disabled" else StringName("relief")
	box.set_meta(&"non_color_cue", cue)
	return box

static func _apply_button_role(theme: Theme, type_name: StringName, parent_name: StringName, tokens: Dictionary) -> void:
	theme.set_type_variation(type_name, parent_name)
	var highlight_token: StringName = tokens.get(&"highlight", BUTTON_HIGHLIGHT_TOKEN) as StringName
	var states: Array[StringName] = [&"normal", &"hover", &"pressed", &"focus", &"disabled"]
	for state: StringName in states:
		var fill_key: StringName = StringName("fill_" + str(state))
		if state == &"focus":
			fill_key = &"fill_normal"
		var text_key: StringName = StringName("text_" + str(state))
		var fill_token: StringName = tokens[fill_key] as StringName
		var border_token: StringName = tokens[&"border"] as StringName
		if state == &"focus" and tokens.has(&"focus_border"):
			border_token = tokens[&"focus_border"] as StringName
		if state == &"disabled" and tokens.has(&"disabled_border"):
			border_token = tokens[&"disabled_border"] as StringName
		var box: PixelFrame = _state_box(fill_token, border_token, state, true, highlight_token)
		theme.set_stylebox(state, type_name, box)
		if state == &"pressed":
			theme.set_stylebox(&"hover_pressed", type_name, box)
		var text_color: Color = tokens[text_key] as Color
		theme.set_color(_button_color_name(state), type_name, text_color)
		theme.set_color(_button_icon_name(state), type_name, text_color)

static func _button_color_name(state: StringName) -> StringName:
	match state:
		&"hover": return &"font_hover_color"
		&"pressed": return &"font_pressed_color"
		&"focus": return &"font_focus_color"
		&"disabled": return &"font_disabled_color"
		_: return &"font_color"

static func _button_icon_name(state: StringName) -> StringName:
	match state:
		&"hover": return &"icon_hover_color"
		&"pressed": return &"icon_pressed_color"
		&"focus": return &"icon_focus_color"
		&"disabled": return &"icon_disabled_color"
		_: return &"icon_normal_color"

func build_theme(theme_id: String = "classic", scope: String = "") -> Theme:
	var theme: Theme = Theme.new()
	var ui_font: Font = _font("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf")
	var bold_font: Font = _font("res://assets/fonts/AtkinsonHyperlegible-Bold.ttf")
	var display_font: Font = _font("res://assets/fonts/PressStart2P.ttf")
	var hud_font: Font = _font("res://assets/fonts/VCR_OSD_Mono.ttf")
	var cell_font: Font = _font("res://assets/fonts/PixelOperator.ttf")
	if ui_font != null:
		theme.default_font = ui_font
	theme.default_font_size = 20
	var dark: bool = theme_id == "dark_contrast"
	var bg_token: StringName = &"text_dark" if dark else &"fondo"
	var ink: Color = PaletteScript.text_color(_c(bg_token))
	theme.set_color(&"font_color", &"Label", ink)
	theme.set_font(&"font", &"Label", ui_font)
	theme.set_font_size(&"font_size", &"Label", 20)
	theme.set_color(&"default_color", &"RichTextLabel", ink)
	theme.set_stylebox(&"panel", &"PanelContainer", metal_plate())
	_setup_buttons(theme, hud_font)
	_setup_labels(theme, ui_font, bold_font, display_font, hud_font)
	_setup_panels(theme)
	_setup_cells(theme, cell_font)
	return theme

func _setup_buttons(theme: Theme, hud_font: Font) -> void:
	var dark_ink: Color = _c(&"text_dark")
	var light_ink: Color = _c(&"text_light")
	var ink: Color = _c(&"tinta")
	var card_ink: Color = _c(&"ws_submenu_texto_claro", &"word_search")
	var card_muted: Color = _c(&"ws_submenu_banda_texto", &"word_search")
	var secondary: Dictionary = {
		&"fill_normal": &"ws_fondo", &"fill_hover": &"ws_crema", &"fill_pressed": &"ws_crema_borde",
		&"fill_disabled": &"arena", &"border": &"ws_madera_borde",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
	}
	var primary: Dictionary = {
		&"fill_normal": &"ws_acento", &"fill_hover": &"ws_crema", &"fill_pressed": &"ws_crema_borde",
		&"fill_disabled": &"arena", &"border": &"ws_madera_borde",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
	}
	var danger: Dictionary = {
		&"fill_normal": &"ws_tachado", &"fill_hover": &"ws_encontrado_borde", &"fill_pressed": &"ws_tachado",
		&"fill_disabled": &"arena", &"border": &"ws_crema", &"disabled_border": &"tinta",
		&"text_normal": light_ink, &"text_hover": light_ink, &"text_pressed": light_ink,
		&"text_focus": light_ink, &"text_disabled": dark_ink, &"focus_border": &"text_light",
	}
	var card: Dictionary = {
		&"fill_normal": &"ws_submenu_inactivo", &"fill_hover": &"ws_fondo", &"fill_pressed": &"ws_submenu_inactivo_banda",
		&"fill_disabled": &"ws_submenu_inactivo_banda", &"border": &"ws_madera_borde", &"disabled_border": &"ws_madera_sombra",
		&"text_normal": card_ink, &"text_hover": card_ink, &"text_pressed": card_ink,
		&"text_focus": card_ink, &"text_disabled": card_muted, &"focus_border": &"ws_crema",
		&"shadow": &"ws_madera_sombra",
	}
	var submenu_back: Dictionary = {
		&"fill_normal": &"ws_submenu_boton", &"fill_hover": &"ws_crema", &"fill_pressed": &"ws_crema_borde",
		&"fill_disabled": &"arena", &"border": &"ws_madera_borde", &"disabled_border": &"tinta",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
		&"shadow": &"ws_madera_sombra",
	}
	var submenu_card: Dictionary = {
		&"fill_normal": &"ws_submenu_inactivo", &"fill_hover": &"ws_fondo", &"fill_pressed": &"ws_submenu_inactivo_banda",
		&"fill_disabled": &"arena", &"border": &"ws_madera_sombra", &"disabled_border": &"tinta",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": light_ink, &"text_disabled": dark_ink, &"focus_border": &"text_light",
		&"shadow": &"ws_madera_sombra",
	}
	var submenu_card_selected: Dictionary = {
		&"fill_normal": &"ws_submenu_activo", &"fill_hover": &"ws_submenu_activo_banda", &"fill_pressed": &"ws_submenu_activo_banda",
		&"fill_disabled": &"arena", &"border": &"ws_madera_sombra", &"disabled_border": &"tinta",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
		&"shadow": &"ws_madera_sombra",
	}
	theme.set_type_variation(&"PixelButton", &"Button")
	_apply_button_role(theme, &"PixelButton", &"Button", secondary)
	_apply_button_role(theme, &"PixelButtonPrimary", &"PixelButton", primary)
	_apply_button_role(theme, &"PixelButtonDanger", &"PixelButton", danger)
	_apply_button_role(theme, &"GameCard", &"PixelButton", card)
	_apply_button_role(theme, &"SubmenuBack", &"PixelButton", submenu_back)
	_apply_button_role(theme, &"DifficultyCard", &"PixelButton", submenu_card)
	_apply_button_role(theme, &"DifficultyCardSelected", &"PixelButton", submenu_card_selected)
	_apply_button_role(theme, &"HudActionButton", &"PixelButton", secondary)
	for type_name: StringName in [&"PixelButton", &"PixelButtonPrimary", &"PixelButtonDanger", &"GameCard", &"SubmenuBack", &"DifficultyCard", &"DifficultyCardSelected"]:
		theme.set_font(&"font", type_name, hud_font)
		theme.set_font_size(&"font_size", type_name, 16)
		theme.set_constant(&"outline_size", type_name, 0)
	var action_font: FontVariation = FontVariation.new()
	if hud_font != null:
		action_font.base_font = hud_font
	action_font.variation_embolden = 0.9
	theme.set_font(&"font", &"HudActionButton", action_font)
	theme.set_font_size(&"font_size", &"HudActionButton", 16)
	theme.set_constant(&"outline_size", &"HudActionButton", 1)
	theme.set_color(&"font_outline_color", &"HudActionButton", dark_ink)

func _set_label(theme: Theme, type_name: StringName, font: Font, size: int, color: Color, outline: Color, outline_size: int) -> void:
	theme.set_type_variation(type_name, &"Label")
	if font != null:
		theme.set_font(&"font", type_name, font)
	theme.set_font_size(&"font_size", type_name, size)
	theme.set_color(&"font_color", type_name, color)
	theme.set_color(&"font_outline_color", type_name, outline)
	theme.set_constant(&"outline_size", type_name, outline_size)

func _setup_labels(theme: Theme, ui_font: Font, bold_font: Font, display_font: Font, hud_font: Font) -> void:
	var dark_ink: Color = _c(&"text_dark")
	var ink: Color = _c(&"tinta")
	var warm_ink: Color = _c(&"ws_madera_borde", &"word_search")
	var shadow: Color = _c(&"ws_madera_sombra")
	_set_label(theme, &"ScreenTitle", display_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"MenuTitle", display_font, 15, dark_ink, shadow, 0)
	_set_label(theme, &"ScreenSubtitle", ui_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"ScreenHint", ui_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"CardTitle", bold_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"CardHint", hud_font, 14, ink, shadow, 0)
	_set_label(theme, &"MenuCardTitle", bold_font, 18, _c(&"ws_submenu_texto_claro", &"word_search"), shadow, 0)
	_set_label(theme, &"MenuCardHint", hud_font, 14, _c(&"ws_submenu_texto_claro", &"word_search"), shadow, 0)
	var title_font: FontVariation = FontVariation.new()
	if display_font != null:
		title_font.base_font = display_font
	title_font.variation_embolden = 1.0
	var subtitle_font: FontVariation = FontVariation.new()
	if hud_font != null:
		subtitle_font.base_font = hud_font
	subtitle_font.variation_embolden = 0.9
	var timer_label_font: FontVariation = FontVariation.new()
	if hud_font != null:
		timer_label_font.base_font = hud_font
	timer_label_font.variation_embolden = 0.8
	_set_label(theme, &"HudTitle", title_font, 16, ink, shadow, 0)
	_set_label(theme, &"HudSubtitle", subtitle_font, 20, warm_ink, shadow, 0)
	_set_label(theme, &"HudTimerLabel", timer_label_font, 14, warm_ink, shadow, 0)
	_set_label(theme, &"HudMetric", hud_font, 20, warm_ink, shadow, 0)
	_set_label(theme, &"HudCounter", hud_font, 16, warm_ink, shadow, 0)
	_set_label(theme, &"HudMetricLabel", hud_font, 14, warm_ink, shadow, 0)
	_set_label(theme, &"ModalTitle", display_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"ModalMessage", ui_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"ModalMetric", hud_font, 20, dark_ink, shadow, 0)
	_set_label(theme, &"SettingLabel", bold_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"StatsValue", hud_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"BannerLabel", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"SubmenuTitle", display_font, 20, _c(&"ws_submenu_titulo", &"word_search"), shadow, 0)
	theme.set_color(&"font_shadow_color", &"SubmenuTitle", shadow)
	theme.set_constant(&"shadow_offset_x", &"SubmenuTitle", 2)
	theme.set_constant(&"shadow_offset_y", &"SubmenuTitle", 2)
	_set_label(theme, &"SubmenuSubtitle", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"DifficultyCardTitle", display_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"DifficultyBestTime", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"DifficultyBestTimeIdle", hud_font, 14, _c(&"ws_submenu_banda_texto", &"word_search"), shadow, 0)
	_set_label(theme, &"SubmenuFooter", hud_font, 14, _c(&"ws_submenu_texto_claro", &"word_search"), shadow, 0)

func _setup_panels(theme: Theme) -> void:
	theme.set_stylebox(&"background", &"ProgressBar", _margins(make_box(&"ws_crema_suave", &"ws_madera_borde", 2, RADIUS, false), 0.0, 0.0, 0.0, 0.0))
	theme.set_stylebox(&"fill", &"ProgressBar", _margins(make_box(&"ws_acento", &"ws_encontrado_borde", 2, RADIUS, false), 0.0, 0.0, 0.0, 0.0))
	theme.set_type_variation(&"BootProgress", &"ProgressBar")
	theme.set_stylebox(&"background", &"BootProgress", make_box(&"ws_crema_suave", &"ws_madera_borde", 2, RADIUS, false))
	theme.set_stylebox(&"fill", &"BootProgress", make_box(&"ws_acento", &"ws_encontrado_borde", 2, RADIUS, false))
	theme.set_type_variation(&"TopHud", &"PanelContainer")
	theme.set_stylebox(&"panel", &"TopHud", empty_box())
	theme.set_type_variation(&"TopHudCard", &"PanelContainer")
	theme.set_stylebox(&"panel", &"TopHudCard", title_panel(&"word_search"))
	theme.set_type_variation(&"HudTitleBand", &"PanelContainer")
	theme.set_stylebox(&"panel", &"HudTitleBand", hud_title_band())
	theme.set_type_variation(&"HudSubtitleBand", &"PanelContainer")
	theme.set_stylebox(&"panel", &"HudSubtitleBand", subtitle_panel(&"word_search"))
	theme.set_type_variation(&"HudTimerBox", &"PanelContainer")
	theme.set_stylebox(&"panel", &"HudTimerBox", hud_timer_box())
	theme.set_type_variation(&"HudMetricBadge", &"PanelContainer")
	theme.set_stylebox(&"panel", &"HudMetricBadge", hud_metric_badge())
	theme.set_type_variation(&"ConfirmCard", &"PanelContainer")
	theme.set_stylebox(&"panel", &"ConfirmCard", confirm_card())
	theme.set_type_variation(&"ResultModal", &"PanelContainer")
	theme.set_stylebox(&"panel", &"ResultModal", modal_card())
	theme.set_type_variation(&"ResultBackdrop", &"Panel")
	theme.set_stylebox(&"panel", &"ResultBackdrop", modal_backdrop())
	theme.set_type_variation(&"WarmCard", &"PanelContainer")
	theme.set_stylebox(&"panel", &"WarmCard", warm_card())
	theme.set_type_variation(&"WarmTitlePlate", &"PanelContainer")
	theme.set_stylebox(&"panel", &"WarmTitlePlate", warm_title_plate())
	theme.set_type_variation(&"WarmBadge", &"PanelContainer")
	theme.set_stylebox(&"panel", &"WarmBadge", warm_badge())
	theme.set_type_variation(&"MenuActionPlate", &"PanelContainer")
	theme.set_stylebox(&"panel", &"MenuActionPlate", menu_action_plate())
	theme.set_type_variation(&"WoodBackdrop", &"Panel")
	theme.set_stylebox(&"panel", &"WoodBackdrop", wood_backdrop())
	theme.set_type_variation(&"TransitionCurtain", &"Panel")
	theme.set_stylebox(&"panel", &"TransitionCurtain", wood_backdrop())
	theme.set_type_variation(&"MetalPlate", &"PanelContainer")
	theme.set_stylebox(&"panel", &"MetalPlate", metal_plate())
	theme.set_type_variation(&"SubmenuBackdrop", &"Panel")
	theme.set_stylebox(&"panel", &"SubmenuBackdrop", make_box(&"ws_submenu_fondo", &"ws_madera_sombra", 0, RADIUS, false, &"word_search", &"ws_madera_sombra"))
	theme.set_type_variation(&"DifficultyBandSelected", &"PanelContainer")
	theme.set_stylebox(&"panel", &"DifficultyBandSelected", _margins(make_box(&"ws_submenu_activo_banda", &"ws_submenu_activo_banda", 0, RADIUS, false, &"word_search"), 8.0, 2.0, 8.0, 2.0))
	theme.set_type_variation(&"DifficultyBandIdle", &"PanelContainer")
	theme.set_stylebox(&"panel", &"DifficultyBandIdle", _margins(make_box(&"ws_submenu_inactivo_banda", &"ws_submenu_inactivo_banda", 0, RADIUS, false, &"word_search"), 8.0, 2.0, 8.0, 2.0))

func _setup_cells(theme: Theme, cell_font: Font) -> void:
	theme.set_type_variation(&"PixelCell", &"Button")
	if cell_font != null:
		theme.set_font(&"font", &"PixelCell", cell_font)
	theme.set_font_size(&"font_size", &"PixelCell", 18)
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		theme.set_stylebox(state, &"PixelCell", cell_state_style(state))
	theme.set_stylebox(&"hover_pressed", &"PixelCell", cell_state_style(&"pressed"))

static func cell_corner_radius(width: int, height: int) -> int:
	# One pixel tighter than the generic 6 px pixel frame clamp.
	return clampi(mini(width, height) / 5 - 1, 2, CELL_CORNER_RADIUS)


static func cell_lip_token(state: StringName) -> StringName:
	match state:
		&"selected":
			return &"trazo"
		&"found":
			return &"ws_encontrado_borde"
		&"hint":
			return &"pista_borde"
		&"disabled":
			return &"ws_crema_borde"
		&"invalid":
			return &"ws_madera_sombra"
		_:
			return &"ws_madera_borde"


static func cell_state_style(state: StringName) -> StyleBoxFlat:
	var fill_token: StringName = &"ws_celda"
	match state:
		&"pressed", &"invalid":
			fill_token = &"ws_celda_aviso"
		&"selected":
			fill_token = &"celda_seleccion"
		&"found":
			fill_token = &"ws_acento"
		&"hint":
			fill_token = &"pista_acento"
		&"hover":
			fill_token = &"ws_crema_suave"
		&"disabled":
			fill_token = &"ws_crema_borde"
	var lip_token: StringName = cell_lip_token(state)
	var box: StyleBoxFlat = make_box(fill_token, lip_token, 0, RADIUS, false, &"word_search")
	box.anti_aliasing = false
	box.corner_detail = 0
	box.border_width_left = 0
	box.border_width_top = 0
	box.border_width_right = 2
	box.border_width_bottom = 2
	box.shadow_size = 0
	box.shadow_offset = Vector2.ZERO
	box.set_meta(&"flat_cell", true)
	box.set_meta(&"non_color_cue", StringName("flat_lip"))
	return box

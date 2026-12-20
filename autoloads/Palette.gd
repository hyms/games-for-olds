extends Node
## Single color source of truth (autoload `Palette`).
## Global matrix: docs/art_direction.md §4.
## Word Search extension: docs/word_search/art_direction.md §2.2.
## Only this file may contain color literals (hex / Color values).

const TOKENS: Dictionary = {
	&"fondo": Color("#FFFFFF"),
	&"placa_header": Color("#A0BFC7"),
	&"tinta": Color("#4E6077"),
	&"arena": Color("#B0C2CC"),
	&"celda_idle": Color("#EBF2F5"),
	&"celda": Color("#FFFCFB"),
	&"placa": Color("#EFEFEE"),
	&"text_dark": Color("#101010"),
	&"turquesa": Color("#099C92"),
	&"cian": Color("#08D0DF"),
	&"amarillo": Color("#FDC109"),
	&"celda_seleccion": Color("#6095FB"),
	&"trazo": Color("#2B56B8"),
	&"encontrada_borde": Color("#06706A"),
	&"pista_acento": Color("#F9881E"),
	&"pista_borde": Color("#8A4600"),
	&"sombra": Color("#8A9AAA"),
	&"celebration_red": Color("#B45252"),
	&"cream_yellow": Color("#EDE19E"),
}

const SCOPE_WORD_SEARCH: StringName = &"word_search"

const SCOPES: Dictionary = {
	SCOPE_WORD_SEARCH: {
		&"ws_fondo": Color("#A17A5B"),
		&"ws_madera_borde": Color("#3A2A1E"),
		&"ws_madera_sombra": Color("#2E1D12"),
		&"ws_crema_borde": Color("#C4B476"),
		&"ws_crema_suave": Color("#F1EFE2"),
		&"ws_celda": Color("#F1EDE1"),
		&"ws_acento": Color("#FD6D52"),
		&"ws_encontrado_borde": Color("#8E3B33"),
		&"ws_celda_aviso": Color("#B07259"),
		&"ws_cian_titulo": Color("#65B9C4"),
		&"ws_tachado": Color("#9B4E48"),
		&"ws_submenu_fondo": Color("#8F6A50"),
		&"ws_submenu_titulo": Color("#74AAAE"),
		&"ws_submenu_activo": Color("#F99972"),
		&"ws_submenu_activo_banda": Color("#F8C69E"),
		&"ws_submenu_inactivo": Color("#765442"),
		&"ws_submenu_inactivo_banda": Color("#503D2F"),
		&"ws_submenu_boton": Color("#F0EEDC"),
		&"ws_submenu_banda_texto": Color("#B8AC9F"),
		&"ws_submenu_texto_claro": Color("#F0EEDC"),
	},
}

## Duplicate colors are token aliases, never new literals.
const ALIASES: Dictionary = {
	&"borde": &"tinta",
	&"text_light": &"fondo",
	&"bisel_claro": &"fondo",
	&"bisel_oscuro": &"tinta",
	&"background": &"fondo",
	&"header_banner": &"placa_header",
	&"subheader_banner": &"tinta",
	&"footer_text": &"text_dark",
	&"ws_crema": &"cream_yellow",
	&"ws_celda_borde": &"ws_fondo",
}

const SCOPE_ALIASES: Dictionary = {
	SCOPE_WORD_SEARCH: {
		&"fondo": &"ws_fondo",
		&"madera_borde": &"ws_madera_borde",
		&"madera_sombra": &"ws_madera_sombra",
		&"crema": &"cream_yellow",
		&"crema_borde": &"ws_crema_borde",
		&"crema_suave": &"ws_crema_suave",
		&"celda": &"ws_celda",
		&"celda_borde": &"ws_fondo",
		&"acento": &"ws_acento",
		&"encontrado": &"ws_acento",
		&"encontrado_borde": &"ws_encontrado_borde",
		&"celda_aviso": &"ws_celda_aviso",
		&"cian_titulo": &"ws_cian_titulo",
		&"tachado": &"ws_tachado",
	},
}

static func _resolve(token: StringName, scope: StringName = &"") -> StringName:
	var key: StringName = token
	if scope != &"" and SCOPE_ALIASES.has(scope):
		var scoped: Dictionary = SCOPE_ALIASES[scope]
		if scoped.has(key):
			key = scoped[key] as StringName
	if ALIASES.has(key):
		key = ALIASES[key] as StringName
	return key

static func color_of(token: StringName, scope: StringName = &"") -> Color:
	var key: StringName = _resolve(token, scope)
	if TOKENS.has(key):
		return TOKENS[key] as Color
	if SCOPES.has(scope) and (SCOPES[scope] as Dictionary).has(key):
		return (SCOPES[scope] as Dictionary)[key] as Color
	if SCOPES.has(SCOPE_WORD_SEARCH) and (SCOPES[SCOPE_WORD_SEARCH] as Dictionary).has(key):
		return (SCOPES[SCOPE_WORD_SEARCH] as Dictionary)[key] as Color
	push_error("Palette: unknown token '%s' (scope '%s')" % [token, scope])
	return TOKENS[&"text_dark"] as Color

static func luminance(color: Color) -> float:
	return 0.2126 * _channel(color.r) + 0.7152 * _channel(color.g) + 0.0722 * _channel(color.b)

static func _channel(value: float) -> float:
	if value <= 0.03928:
		return value / 12.92
	return pow((value + 0.055) / 1.055, 2.4)

static func contrast_ratio(a: Color, b: Color) -> float:
	var la: float = luminance(a)
	var lb: float = luminance(b)
	var lighter: float = maxf(la, lb)
	var darker: float = minf(la, lb)
	return (lighter + 0.05) / (darker + 0.05)

static func opaque(color: Color) -> Color:
	return Color(color.r, color.g, color.b, 1.0)

static func with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, clampf(alpha, 0.0, 1.0))

static func transparent() -> Color:
	return with_alpha(color_of(&"text_light"), 0.0)

static func text_color(fill: Color) -> Color:
	var best: Color = color_of(&"text_light")
	var best_ratio: float = contrast_ratio(best, fill)
	for candidate: Color in [color_of(&"tinta"), color_of(&"text_dark")]:
		var ratio: float = contrast_ratio(candidate, fill)
		if ratio > best_ratio:
			best = candidate
			best_ratio = ratio
	return best

static func border_color(fill: Color) -> Color:
	var ink: Color = color_of(&"tinta")
	if contrast_ratio(ink, fill) >= 3.0:
		return ink
	if contrast_ratio(color_of(&"text_dark"), fill) >= 3.0:
		return color_of(&"text_dark")
	return color_of(&"text_light")

static func found_color(theme_id: String = "classic", scope: String = "word_search") -> Color:
	if scope == "word_search":
		return color_of(&"ws_acento")
	return color_of(&"turquesa") if theme_id != "dark_contrast" else color_of(&"amarillo")

func _ready() -> void:
	validate_tokens()

func color(token: StringName, scope: StringName = &"") -> Color:
	return color_of(token, scope)

func scope_color(scope: String, token: StringName) -> Color:
	return color_of(token, StringName(scope))

func token_hex(token: StringName, scope: StringName = &"") -> String:
	return "#" + color_of(token, scope).to_html(false)

func all_tokens() -> Array[StringName]:
	var keys: Array[StringName] = []
	for key: StringName in TOKENS.keys():
		keys.append(key)
	return keys

func _is_known_token(token: StringName) -> bool:
	if TOKENS.has(token):
		return true
	for scope: StringName in SCOPES.keys():
		var scope_tokens: Dictionary = SCOPES[scope]
		if scope_tokens.has(token):
			return true
	return false

func validate_tokens() -> bool:
	for alias: StringName in ALIASES.keys():
		if not _is_known_token(_resolve(alias)):
			push_error("Palette alias unresolved: %s" % alias)
			return false
	for scope: StringName in SCOPES.keys():
		var scope_tokens: Dictionary = SCOPES[scope]
		for token: StringName in scope_tokens.keys():
			if not (scope_tokens[token] is Color):
				push_error("Palette scope token invalid: %s/%s" % [scope, token])
				return false
	for scope: StringName in SCOPE_ALIASES.keys():
		var aliases: Dictionary = SCOPE_ALIASES[scope]
		for token: StringName in aliases.keys():
			if not _is_known_token(_resolve(token, scope)):
				push_error("Palette scope alias unresolved: %s/%s" % [scope, token])
				return false
	return true

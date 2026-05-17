extends Node

const GENERATED_BASE := "res://assets/generated_ui"
const LEGACY_BASE := "res://assets/godot_dungeon_estate_reference_assets"

const COLOR_BG := Color("#07090d")
const COLOR_PANEL := Color("#12141a")
const COLOR_PANEL_ALT := Color("#181a21")
const COLOR_PANEL_SOFT := Color("#20232d")
const COLOR_GOLD := Color("#b88a2a")
const COLOR_GOLD_LIGHT := Color("#e0b14a")
const COLOR_BLUE := Color("#5d8bc9")
const COLOR_RED := Color("#c84a3a")
const COLOR_GREEN := Color("#66b36a")
const COLOR_TEXT := Color("#e7d8b4")
const COLOR_MUTED := Color("#a0a0a0")
const COLOR_DISABLED := Color("#5f6068")
const COLOR_PLACEHOLDER := Color("#22252e")

var _texture_cache: Dictionary = {}


func get_building_texture(building_id: String) -> Texture2D:
	return get_individual_texture("buildings", building_id)


func get_portrait_texture(mercenary_id: String) -> Texture2D:
	return get_individual_texture("portraits", mercenary_id)


func get_individual_texture(category: String, id: String) -> Texture2D:
	var safe_id: String = id.strip_edges()
	if safe_id == "":
		return null
	var candidates: Array[String] = [
		"%s/%s/%s.png" % [GENERATED_BASE, category, safe_id],
		"%s/%s/%s.webp" % [GENERATED_BASE, category, safe_id],
		"%s/%s/%s.jpg" % [GENERATED_BASE, category, safe_id],
		"res://assets/%s/%s.png" % [category, safe_id],
		"res://assets/%s/%s.webp" % [category, safe_id],
		"res://assets/%s/%s.jpg" % [category, safe_id],
	]
	for path in candidates:
		if ResourceLoader.exists(path):
			return _load_texture(path)
	return null


func create_dark_theme() -> Theme:
	var theme: Theme = Theme.new()
	theme.set_color("font_color", "Label", COLOR_TEXT)
	theme.set_color("font_shadow_color", "Label", Color("#00000099"))
	theme.set_color("font_color", "Button", COLOR_TEXT)
	theme.set_color("font_hover_color", "Button", COLOR_GOLD_LIGHT)
	theme.set_color("font_pressed_color", "Button", COLOR_GOLD_LIGHT)
	theme.set_color("font_disabled_color", "Button", COLOR_DISABLED)
	theme.set_color("font_color", "OptionButton", COLOR_TEXT)
	theme.set_color("font_hover_color", "OptionButton", COLOR_GOLD_LIGHT)
	theme.set_font_size("font_size", "Label", 18)
	theme.set_font_size("font_size", "Button", 17)
	theme.set_font_size("font_size", "OptionButton", 17)
	theme.set_stylebox("panel", "PanelContainer", panel_style("panel"))
	theme.set_stylebox("normal", "Button", button_style("normal"))
	theme.set_stylebox("hover", "Button", button_style("hover"))
	theme.set_stylebox("pressed", "Button", button_style("pressed"))
	theme.set_stylebox("disabled", "Button", button_style("disabled"))
	theme.set_stylebox("normal", "OptionButton", button_style("normal"))
	theme.set_stylebox("hover", "OptionButton", button_style("hover"))
	theme.set_stylebox("pressed", "OptionButton", button_style("pressed"))
	theme.set_stylebox("disabled", "OptionButton", button_style("disabled"))
	theme.set_stylebox("background", "ProgressBar", progress_background_style())
	theme.set_stylebox("fill", "ProgressBar", progress_fill_style(COLOR_GREEN))
	return theme


func panel_style(kind: String = "panel") -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	match kind:
		"screen":
			style.bg_color = COLOR_BG
			style.border_color = Color("#241b13")
			style.set_border_width_all(0)
			style.set_corner_radius_all(0)
		"card":
			style.bg_color = COLOR_PANEL_ALT
			style.border_color = COLOR_GOLD
			style.set_border_width_all(2)
			style.set_corner_radius_all(6)
		"soft":
			style.bg_color = COLOR_PANEL
			style.border_color = Color("#4b3824")
			style.set_border_width_all(1)
			style.set_corner_radius_all(6)
		"danger":
			style.bg_color = Color("#211313")
			style.border_color = COLOR_RED
			style.set_border_width_all(2)
			style.set_corner_radius_all(6)
		"top":
			style.bg_color = Color("#101015")
			style.border_color = Color("#503819")
			style.set_border_width_all(2)
			style.set_corner_radius_all(0)
		_:
			style.bg_color = COLOR_PANEL_ALT
			style.border_color = Color("#3f3326")
			style.set_border_width_all(1)
			style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_top = 10
	style.content_margin_right = 12
	style.content_margin_bottom = 10
	return style


func button_style(kind: String = "normal") -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.set_corner_radius_all(4)
	style.set_border_width_all(1)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	match kind:
		"hover":
			style.bg_color = Color("#2a2318")
			style.border_color = COLOR_GOLD_LIGHT
		"pressed":
			style.bg_color = Color("#3a2a17")
			style.border_color = COLOR_GOLD_LIGHT
		"disabled":
			style.bg_color = Color("#17181d")
			style.border_color = COLOR_DISABLED
		_:
			style.bg_color = Color("#18191f")
			style.border_color = COLOR_GOLD
	return style


func progress_background_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#0a0b0d")
	style.border_color = Color("#33343a")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style


func progress_fill_style(color: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = color.lightened(0.15)
	style.set_border_width_all(0)
	style.set_corner_radius_all(3)
	return style


func pressure_color(value: int) -> Color:
	if value >= 75:
		return COLOR_RED
	if value >= 45:
		return COLOR_GOLD
	return COLOR_GREEN


func _load_texture(path: String) -> Texture2D:
	if _texture_cache.has(path):
		return _texture_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var resource: Resource = load(path)
	var texture: Texture2D = resource as Texture2D
	if texture != null:
		_texture_cache[path] = texture
	return texture

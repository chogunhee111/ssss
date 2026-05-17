extends PanelContainer

var icon_rect: ColorRect
var title_label: Label
var value_label: Label
var resource_id: String = "gold"


func _ready() -> void:
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("soft"))
	custom_minimum_size = Vector2(185, 44)
	_build()


func setup(id: String, title: String, value: String) -> void:
	resource_id = id
	if icon_rect == null:
		_build()
	icon_rect.color = _resource_color(resource_id)
	title_label.text = title
	value_label.text = value


func _build() -> void:
	if get_child_count() > 0:
		return
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)

	icon_rect = ColorRect.new()
	icon_rect.custom_minimum_size = Vector2(28, 28)
	row.add_child(icon_rect)

	var texts: VBoxContainer = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 13)
	title_label.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
	texts.add_child(title_label)

	value_label = Label.new()
	value_label.add_theme_font_size_override("font_size", 17)
	value_label.add_theme_color_override("font_color", UIAssetDB.COLOR_TEXT)
	texts.add_child(value_label)


func _resource_color(id: String) -> Color:
	match id:
		"gold", "debt":
			return UIAssetDB.COLOR_GOLD
		"food":
			return UIAssetDB.COLOR_GREEN
		"materials":
			return UIAssetDB.COLOR_BLUE
		_:
			return UIAssetDB.COLOR_MUTED

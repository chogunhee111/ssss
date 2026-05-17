extends PanelContainer

var title_label: Label
var value_label: Label
var accent: ColorRect


func _ready() -> void:
	custom_minimum_size = Vector2(112, 46)
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("soft"))
	_build()


func setup(title: String, value: String, color: Color = UIAssetDB.COLOR_GOLD) -> void:
	if title_label == null:
		_build()
	title_label.text = title
	value_label.text = value
	accent.color = color


func _build() -> void:
	if get_child_count() > 0:
		return
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(row)

	accent = ColorRect.new()
	accent.custom_minimum_size = Vector2(5, 0)
	accent.color = UIAssetDB.COLOR_GOLD
	row.add_child(accent)

	var texts: VBoxContainer = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 0)
	row.add_child(texts)

	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 12)
	title_label.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
	texts.add_child(title_label)

	value_label = Label.new()
	value_label.add_theme_font_size_override("font_size", 16)
	value_label.add_theme_color_override("font_color", UIAssetDB.COLOR_TEXT)
	texts.add_child(value_label)

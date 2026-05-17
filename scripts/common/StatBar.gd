extends VBoxContainer

var title_label: Label
var value_bar: ProgressBar
var pending_title: String = ""
var pending_value: int = 0
var pending_max_value: int = 100


func _ready() -> void:
	custom_minimum_size = Vector2(0, 42)
	_build()
	_apply()


func setup(title: String, value: int, max_value: int = 100) -> void:
	pending_title = title
	pending_value = value
	pending_max_value = max_value
	_apply()


func _build() -> void:
	if title_label != null:
		return
	add_theme_constant_override("separation", 4)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 15)
	add_child(title_label)
	value_bar = ProgressBar.new()
	value_bar.custom_minimum_size = Vector2(0, 16)
	value_bar.show_percentage = false
	add_child(value_bar)


func _apply() -> void:
	if title_label == null:
		return
	var clamped_value: int = clampi(pending_value, 0, pending_max_value)
	title_label.text = "%s: %d" % [pending_title, pending_value]
	title_label.add_theme_color_override("font_color", UIAssetDB.pressure_color(clamped_value))
	value_bar.max_value = pending_max_value
	value_bar.value = clamped_value
	value_bar.add_theme_stylebox_override("background", UIAssetDB.progress_background_style())
	value_bar.add_theme_stylebox_override("fill", UIAssetDB.progress_fill_style(UIAssetDB.pressure_color(clamped_value)))

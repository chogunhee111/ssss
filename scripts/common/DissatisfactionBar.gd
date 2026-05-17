extends VBoxContainer

var title_label: Label
var bar: ProgressBar
var pending_label := ""
var pending_value := 0


func _ready() -> void:
	title_label = Label.new()
	add_child(title_label)
	bar = ProgressBar.new()
	bar.max_value = 100
	bar.custom_minimum_size = Vector2(0, 18)
	add_child(bar)
	_apply()


func setup(label_text: String, value: int) -> void:
	pending_label = label_text
	pending_value = value
	_apply()


func _apply() -> void:
	if title_label == null:
		return
	title_label.text = "%s: %d" % [pending_label, pending_value]
	title_label.add_theme_color_override("font_color", UIAssetDB.pressure_color(pending_value))
	bar.add_theme_stylebox_override("background", UIAssetDB.progress_background_style())
	bar.add_theme_stylebox_override("fill", UIAssetDB.progress_fill_style(UIAssetDB.pressure_color(pending_value)))
	bar.value = pending_value

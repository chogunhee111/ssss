extends PanelContainer

var report_data := {}


func _ready() -> void:
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("card"))
	_render()


func setup(data: Dictionary) -> void:
	report_data = data
	if is_inside_tree():
		_render()


func _render() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root)

	var title := Label.new()
	title.text = report_data.get("title", "최종 성적표")
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	root.add_child(title)

	for line in report_data.get("lines", []):
		var label := Label.new()
		label.text = line
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(label)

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

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(scroll)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(root)

	var title := Label.new()
	title.text = report_data.get("title", "월말 정산")
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	root.add_child(title)

	for section in report_data.get("sections", []):
		var section_title := Label.new()
		section_title.text = section.get("title", "항목")
		section_title.add_theme_font_size_override("font_size", 18)
		root.add_child(section_title)
		for line in section.get("lines", []):
			var label := Label.new()
			label.text = "- %s" % line
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			root.add_child(label)

	var warning_title := Label.new()
	warning_title.text = "다음 달 경고"
	warning_title.add_theme_font_size_override("font_size", 18)
	root.add_child(warning_title)
	for warning in report_data.get("warnings", []):
		var label := Label.new()
		label.text = "- %s" % warning
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(label)

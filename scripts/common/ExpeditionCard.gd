extends PanelContainer

func setup(result_data: Dictionary) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	add_child(root)
	var title := Label.new()
	title.text = result_data.get("summary", "원정 결과")
	title.add_theme_font_size_override("font_size", 17)
	root.add_child(title)
	var detail := Label.new()
	detail.text = "골드 +%d | 부상 %d | 사망 %d" % [
		result_data.get("gold", 0),
		result_data.get("injury_count", 0),
		result_data.get("death_count", 0),
	]
	root.add_child(detail)

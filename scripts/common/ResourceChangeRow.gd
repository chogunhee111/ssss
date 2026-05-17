extends HBoxContainer

func setup(label_text: String, before_value: int, delta_value: int, after_value: int) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var name_label := Label.new()
	name_label.text = label_text
	name_label.custom_minimum_size = Vector2(120, 0)
	add_child(name_label)
	var value_label := Label.new()
	value_label.text = "%d  %s%d  =>  %d" % [before_value, "+" if delta_value >= 0 else "", delta_value, after_value]
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(value_label)

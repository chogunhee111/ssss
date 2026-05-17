extends AcceptDialog

func show_event(event_title: String, lines: Array[String]) -> void:
	title = event_title
	var existing: Node = get_node_or_null("ContentRoot")
	if existing != null:
		remove_child(existing)
		existing.queue_free()
	var label := Label.new()
	label.name = "ContentRoot"
	label.text = "\n".join(lines)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)
	popup_centered(Vector2(460, 300))

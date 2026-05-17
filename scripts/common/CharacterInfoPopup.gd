extends AcceptDialog

var mercenary_data: Dictionary = {}


func _ready() -> void:
	min_size = Vector2(560, 720)


func setup(data: Dictionary) -> void:
	mercenary_data = data
	title = "%s 정보" % mercenary_data.get("name", "용병")
	_render()


func _render() -> void:
	var existing: Node = get_node_or_null("ContentRoot")
	if existing != null:
		remove_child(existing)
		existing.queue_free()

	var root: VBoxContainer = VBoxContainer.new()
	root.name = "ContentRoot"
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	_add_line(root, "이름", mercenary_data.get("name", ""))
	_add_line(root, "역할", mercenary_data.get("role", ""))
	_add_line(root, "레벨", str(mercenary_data.get("level", 1)))
	_add_line(root, "체력", "%d / %d" % [mercenary_data.get("hp", 0), mercenary_data.get("max_hp", 100)])
	_add_line(root, "전력", str(mercenary_data.get("power", 0)))
	_add_line(root, "급여", "%d골드" % mercenary_data.get("salary", 0))
	_add_line(root, "불만", str(mercenary_data.get("discontent", 0)))
	_add_line(root, "상태", mercenary_data.get("status", ""))
	_add_line(root, "현재 배치", mercenary_data.get("assignment", ""))
	_add_line(root, "특성", ", ".join(mercenary_data.get("traits", [])))
	var events: Array = mercenary_data.get("recent_events", [])
	_add_line(root, "최근 기록", "없음" if events.is_empty() else "\n".join(events))


func _add_line(root: VBoxContainer, label_text: String, value_text: String) -> void:
	var label: Label = Label.new()
	label.text = "%s: %s" % [label_text, value_text]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)

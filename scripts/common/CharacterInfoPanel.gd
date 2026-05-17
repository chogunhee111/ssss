extends PanelContainer

signal action_requested(action_id, mercenary_id)

var mercenary_data: Dictionary = {}
var is_built: bool = false
var portrait_texture: Texture2D


func _ready() -> void:
	is_built = true
	custom_minimum_size = Vector2(460, 0)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("card"))
	_render()


func setup(data: Dictionary) -> void:
	mercenary_data = data
	portrait_texture = UIAssetDB.get_portrait_texture(String(mercenary_data.get("id", "")))
	if is_built:
		_render()


func set_adventurer_data(data: Dictionary) -> void:
	setup(data)


func _render() -> void:
	_clear()
	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	if mercenary_data.is_empty():
		var empty: Label = Label.new()
		empty.text = "용병을 선택하세요."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(empty)
		return

	var title: Label = Label.new()
	title.text = "%s 상세" % mercenary_data.get("name", "용병")
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	root.add_child(title)

	var placeholder: PanelContainer = PanelContainer.new()
	placeholder.custom_minimum_size = Vector2(0, 120)
	placeholder.add_theme_stylebox_override("panel", UIAssetDB.panel_style("soft"))
	root.add_child(placeholder)
	if portrait_texture != null:
		var portrait: TextureRect = TextureRect.new()
		portrait.texture = portrait_texture
		portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		placeholder.add_child(portrait)
	else:
		var placeholder_label: Label = Label.new()
		placeholder_label.text = "초상화 슬롯"
		placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		placeholder_label.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
		placeholder.add_child(placeholder_label)

	_add_line(root, "역할", mercenary_data.get("role", ""))
	_add_line(root, "레벨", str(mercenary_data.get("level", 1)))
	_add_line(root, "체력", "%d / %d" % [mercenary_data.get("hp", 0), mercenary_data.get("max_hp", 100)])
	_add_line(root, "전력", str(mercenary_data.get("power", 0)))
	_add_line(root, "급여", "%d골드" % mercenary_data.get("salary", 0))
	_add_line(root, "불만", str(mercenary_data.get("discontent", 0)))
	_add_line(root, "상태", mercenary_data.get("status", ""))
	_add_line(root, "현재 배치", mercenary_data.get("assignment", ""))
	_add_line(root, "특성", ", ".join(mercenary_data.get("traits", [])))

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	var actions: GridContainer = GridContainer.new()
	actions.columns = 2
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 8)
	root.add_child(actions)
	_add_action(actions, "휴식", "rest")
	_add_action(actions, "치료", "treat")
	_add_action(actions, "훈련", "train")
	_add_action(actions, "방어 배치", "defense")
	_add_action(actions, "해고", "dismiss")


func _add_line(root: VBoxContainer, label_text: String, value_text: String) -> void:
	var label: Label = Label.new()
	label.text = "%s: %s" % [label_text, value_text]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)


func _add_action(root: GridContainer, text: String, action_id: String) -> void:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 38)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): action_requested.emit(action_id, mercenary_data.get("id", "")))
	root.add_child(button)


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

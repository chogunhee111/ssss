extends PanelContainer

signal action_requested(action_id, building_id)

var building_data: Dictionary = {}
var is_built: bool = false
var icon_texture: Texture2D


func _ready() -> void:
	is_built = true
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("card"))
	custom_minimum_size = Vector2(420, 0)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_render()


func setup(data: Dictionary) -> void:
	building_data = data
	icon_texture = UIAssetDB.get_building_texture(String(building_data.get("id", "")))
	if is_built:
		_render()


func set_building_data(data: Dictionary) -> void:
	setup(data)


func _render() -> void:
	_clear()
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root)

	if building_data.is_empty():
		var empty: Label = Label.new()
		empty.text = "건물을 선택하면 상세 정보가 표시됩니다."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(empty)
		return

	var title: Label = Label.new()
	title.text = "%s 상세" % building_data.get("name", "건물")
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	root.add_child(title)

	var art_box: PanelContainer = PanelContainer.new()
	art_box.custom_minimum_size = Vector2(0, 120)
	art_box.add_theme_stylebox_override("panel", UIAssetDB.panel_style("soft"))
	root.add_child(art_box)
	if icon_texture != null:
		var art: TextureRect = TextureRect.new()
		art.texture = icon_texture
		art.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art_box.add_child(art)
	else:
		var placeholder: Label = Label.new()
		placeholder.text = "건물 이미지 슬롯"
		placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		placeholder.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
		art_box.add_child(placeholder)

	_add_line(root, "레벨", str(building_data.get("level", 1)))
	_add_line(root, "상태", building_data.get("status", "정상"))
	_add_line(root, "설명", building_data.get("description", ""))
	_add_line(root, "월 생산", _dict_to_text(building_data.get("monthly_output", {})))
	_add_line(root, "월 유지비", _dict_to_text(building_data.get("monthly_cost", {})))
	_add_line(root, "업그레이드 비용", _dict_to_text(building_data.get("upgrade_cost", {})))
	_add_line(root, "가능 행동", ", ".join(building_data.get("available_actions", [])))

	var events: Array = building_data.get("recent_events", [])
	_add_line(root, "최근 기록", "없음" if events.is_empty() else "\n".join(events))

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	var upgrade: Button = Button.new()
	upgrade.text = "업그레이드 요청"
	upgrade.custom_minimum_size = Vector2(0, 42)
	upgrade.pressed.connect(func(): action_requested.emit("upgrade", building_data.get("id", "")))
	root.add_child(upgrade)


func _add_line(root: VBoxContainer, label_text: String, value_text: String) -> void:
	var label: Label = Label.new()
	label.text = "%s: %s" % [label_text, value_text]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)


func _dict_to_text(data: Dictionary) -> String:
	if data.is_empty():
		return "없음"
	var parts: Array[String] = []
	for key in data.keys():
		parts.append("%s %d" % [_resource_name(String(key)), int(data[key])])
	return ", ".join(parts)


func _resource_name(id: String) -> String:
	match id:
		"gold":
			return "골드"
		"food":
			return "식량"
		"materials":
			return "자재"
		_:
			return id


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

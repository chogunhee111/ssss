extends PanelContainer

signal selected(building_data)
signal action_requested(action_id, building_data)

var building_data: Dictionary = {}
var display_mode: String = "estate"
var is_built: bool = false
var icon_texture: Texture2D


func _ready() -> void:
	is_built = true
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("card"))
	custom_minimum_size = Vector2(300, 230)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render()


func setup(data: Dictionary, mode: String = "estate") -> void:
	building_data = data
	display_mode = mode
	icon_texture = UIAssetDB.get_building_texture(String(building_data.get("id", "")))
	if is_built:
		_render()


func set_building_data(data: Dictionary) -> void:
	setup(data, display_mode)


func _render() -> void:
	_clear()
	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var title: Label = Label.new()
	title.text = "%s  Lv.%d" % [building_data.get("name", "건물"), building_data.get("level", 1)]
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	root.add_child(title)

	var art_box: PanelContainer = PanelContainer.new()
	art_box.custom_minimum_size = Vector2(0, 96)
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

	var status: Label = Label.new()
	status.text = "상태: %s | 위험도: %d" % [building_data.get("status", "정상"), building_data.get("risk_level", 0)]
	status.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
	root.add_child(status)

	var desc: Label = Label.new()
	desc.text = building_data.get("description", "")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(desc)

	var output: Label = Label.new()
	output.text = "월 생산: %s" % _dict_to_text(building_data.get("monthly_output", {}))
	root.add_child(output)

	var button_row: HBoxContainer = HBoxContainer.new()
	button_row.add_theme_constant_override("separation", 6)
	root.add_child(button_row)

	var detail_button: Button = Button.new()
	detail_button.text = "상세"
	detail_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_button.pressed.connect(func(): selected.emit(building_data))
	button_row.add_child(detail_button)

	var upgrade_button: Button = Button.new()
	upgrade_button.text = "업그레이드"
	upgrade_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upgrade_button.pressed.connect(func(): action_requested.emit("upgrade", building_data))
	button_row.add_child(upgrade_button)


func _dict_to_text(data: Dictionary) -> String:
	if data.is_empty():
		return "없음"
	var parts: Array[String] = []
	for key in data.keys():
		var amount: int = int(data[key])
		parts.append("%s %s%d" % [_resource_name(String(key)), "+" if amount >= 0 else "", amount])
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

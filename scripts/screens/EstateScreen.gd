extends Control

signal turn_end_requested
signal screen_requested(screen_id)

const BuildingCardScene := preload("res://scenes/common/BuildingCard.tscn")
const BuildingInfoPanelScene := preload("res://scenes/common/BuildingInfoPanel.tscn")
const StatBarScene := preload("res://scenes/common/StatBar.tscn")

var selected_building_id: String = "dungeon"


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	GameState.state_changed.connect(_render)
	_render()


func _render() -> void:
	_clear()
	var root: HBoxContainer = HBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	_build_left_panel(root)
	_build_center_panel(root)
	_build_right_panel(root)


func _build_left_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(300, 0))
	root.add_child(panel)

	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title: Label = _title("영지 현황")
	box.add_child(title)

	_add_stat_bar(box, "용병 불만", GameState.mercenary_discontent)
	_add_stat_bar(box, "영지민 불만", GameState.citizen_discontent)
	_add_stat_bar(box, "던전 범람도", GameState.dungeon_flood)
	_add_info_line(box, "작은 습격", "%d회" % GameState.minor_raid_count)
	_add_info_line(box, "큰 습격 징조", "있음" if GameState.major_raid_warning else "없음")
	_add_info_line(box, "예상 흐름", EndingManager.forecast_title())

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)

	var turn_end: Button = Button.new()
	turn_end.text = "턴 종료"
	turn_end.custom_minimum_size = Vector2(0, 48)
	turn_end.pressed.connect(func(): turn_end_requested.emit())
	box.add_child(turn_end)


func _build_center_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(panel)

	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	box.add_child(_title("건물 목록"))

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)

	for building in GameState.get_building_list():
		var card = BuildingCardScene.instantiate()
		card.setup(building, "estate")
		card.selected.connect(_on_building_selected)
		card.action_requested.connect(_on_building_card_action)
		grid.add_child(card)


func _build_right_panel(root: HBoxContainer) -> void:
	var info_panel = BuildingInfoPanelScene.instantiate()
	info_panel.custom_minimum_size = Vector2(440, 0)
	info_panel.setup(GameState.get_building(selected_building_id))
	info_panel.action_requested.connect(_on_building_action_requested)
	root.add_child(info_panel)


func _add_stat_bar(parent: VBoxContainer, label_text: String, value: int) -> void:
	var stat = StatBarScene.instantiate()
	stat.setup(label_text, value)
	parent.add_child(stat)


func _add_info_line(parent: VBoxContainer, label_text: String, value_text: String) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 44), "soft")
	parent.add_child(panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var label: Label = Label.new()
	label.text = label_text
	label.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var value: Label = Label.new()
	value.text = value_text
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)


func _title(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	return label


func _panel(min_size: Vector2, kind: String = "panel") -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UIAssetDB.panel_style(kind))
	return panel


func _on_building_selected(building: Dictionary) -> void:
	selected_building_id = String(building.get("id", selected_building_id))
	_render()


func _on_building_card_action(action_id: String, building: Dictionary) -> void:
	_on_building_action_requested(action_id, String(building.get("id", "")))


func _on_building_action_requested(action_id: String, building_id: String) -> void:
	if action_id == "upgrade":
		BuildingManager.upgrade_building(building_id)


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

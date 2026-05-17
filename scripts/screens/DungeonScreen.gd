extends Control

signal screen_requested(screen_id)

const ExpeditionSlotScene := preload("res://scenes/common/ExpeditionSlot.tscn")
const AdventurerCardScene := preload("res://scenes/common/AdventurerCard.tscn")
const StatBarScene := preload("res://scenes/common/StatBar.tscn")

var goal_select: OptionButton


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
	var panel: PanelContainer = _panel(Vector2(420, 0))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	box.add_child(_title("던전 정보"))
	_add_stat_bar(box, "던전 범람도", GameState.dungeon_flood)

	var goal_label: Label = Label.new()
	goal_label.text = "원정 목적"
	goal_label.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
	box.add_child(goal_label)

	goal_select = OptionButton.new()
	goal_select.custom_minimum_size = Vector2(0, 44)
	for option in ExpeditionManager.get_goal_options():
		goal_select.add_item(option.get("name", "탐사"))
		goal_select.set_item_metadata(goal_select.get_item_count() - 1, option.get("id", "explore"))
	var current_goal: String = String(GameState.get_expedition(0).get("goal", "explore"))
	for index in range(goal_select.get_item_count()):
		if goal_select.get_item_metadata(index) == current_goal:
			goal_select.select(index)
			break
	goal_select.item_selected.connect(_on_goal_selected)
	box.add_child(goal_select)

	var goal: Dictionary = ExpeditionManager.get_goal(current_goal)
	_add_info_line(box, "예상 수익", "+%d골드" % int(goal.get("gold", 0)))
	_add_info_line(box, "예상 위험", str(goal.get("risk", 0)))
	var flood_delta: int = int(goal.get("flood", 0))
	_add_info_line(box, "범람 변화", "%s%d" % ["+" if flood_delta >= 0 else "", flood_delta])
	_add_info_line(box, "최종 던전", "%d%%" % GameState.final_dungeon_progress)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)

	var auto: Button = Button.new()
	auto.text = "자동 3인 편성"
	auto.custom_minimum_size = Vector2(0, 42)
	auto.pressed.connect(func(): ExpeditionManager.auto_assign_first_expedition())
	box.add_child(auto)

	var clear: Button = Button.new()
	clear.text = "편성 해제"
	clear.custom_minimum_size = Vector2(0, 42)
	clear.pressed.connect(func(): ExpeditionManager.clear_first_expedition())
	box.add_child(clear)

	var start: Button = Button.new()
	start.text = "원정 준비 완료"
	start.custom_minimum_size = Vector2(0, 46)
	start.pressed.connect(func(): screen_requested.emit("estate"))
	box.add_child(start)


func _build_center_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("원정대 슬롯"))

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)

	for expedition in GameState.expeditions:
		var slot = ExpeditionSlotScene.instantiate()
		slot.setup(expedition)
		grid.add_child(slot)


func _build_right_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(420, 0))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("출전 가능 용병"))

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	var list: VBoxContainer = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	for mercenary in GameState.get_living_mercenaries():
		var card = AdventurerCardScene.instantiate()
		card.setup(mercenary, "expedition")
		card.action_requested.connect(_on_mercenary_action)
		list.add_child(card)


func _add_stat_bar(parent: VBoxContainer, label_text: String, value: int) -> void:
	var stat = StatBarScene.instantiate()
	stat.setup(label_text, value)
	parent.add_child(stat)


func _add_info_line(parent: VBoxContainer, label_text: String, value_text: String) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 42), "soft")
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


func _on_goal_selected(index: int) -> void:
	var goal_id: String = String(goal_select.get_item_metadata(index))
	ExpeditionManager.set_expedition_goal(0, goal_id)


func _on_mercenary_action(action_id: String, mercenary: Dictionary) -> void:
	if action_id == "assign":
		ExpeditionManager.toggle_member_first_expedition(String(mercenary.get("id", "")))


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

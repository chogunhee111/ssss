extends Control

signal screen_requested(screen_id)

const AdventurerCardScene := preload("res://scenes/common/AdventurerCard.tscn")
const CharacterInfoPanelScene := preload("res://scenes/common/CharacterInfoPanel.tscn")
const StatBarScene := preload("res://scenes/common/StatBar.tscn")

var selected_mercenary_id: String = ""
var info_panel


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var living: Array[Dictionary] = GameState.get_living_mercenaries()
	if not living.is_empty():
		selected_mercenary_id = String(living[0].get("id", ""))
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

	box.add_child(_title("숙소 정보"))
	_add_info_line(box, "수용 인원", "%d / %d" % [GameState.get_living_mercenaries().size(), GameState.lodge_capacity])
	_add_info_line(box, "방어력", str(MercenaryManager.calculate_defense_power()))
	_add_info_line(box, "월 유지비", "%d골드" % _salary_total())
	_add_stat_bar(box, "용병 불만", GameState.mercenary_discontent)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)

	_add_action_button(box, "휴식 배치", "rest")
	_add_action_button(box, "부상자 치료", "treat_all")
	_add_action_button(box, "훈련 배치", "training")
	_add_action_button(box, "방어 배치", "defense")


func _build_center_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("보유 용병"))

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

	for mercenary in GameState.mercenaries:
		var card = AdventurerCardScene.instantiate()
		card.setup(mercenary, "lodge")
		card.selected.connect(_on_mercenary_selected)
		card.action_requested.connect(_on_mercenary_action)
		grid.add_child(card)


func _build_right_panel(root: HBoxContainer) -> void:
	info_panel = CharacterInfoPanelScene.instantiate()
	info_panel.custom_minimum_size = Vector2(460, 0)
	info_panel.setup(GameState.get_mercenary(selected_mercenary_id))
	info_panel.action_requested.connect(_on_detail_action_requested)
	root.add_child(info_panel)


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


func _add_action_button(parent: VBoxContainer, text: String, action_id: String) -> void:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 40)
	button.pressed.connect(func(): _handle_lodge_action(action_id))
	parent.add_child(button)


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


func _on_mercenary_selected(mercenary: Dictionary) -> void:
	selected_mercenary_id = String(mercenary.get("id", selected_mercenary_id))
	_render()


func _on_mercenary_action(action_id: String, mercenary: Dictionary) -> void:
	selected_mercenary_id = String(mercenary.get("id", selected_mercenary_id))
	if action_id == "defense":
		MercenaryManager.set_assignment(selected_mercenary_id, "defense")


func _on_detail_action_requested(action_id: String, mercenary_id: String) -> void:
	selected_mercenary_id = mercenary_id
	match action_id:
		"rest":
			MercenaryManager.set_assignment(mercenary_id, "rest")
		"defense":
			MercenaryManager.set_assignment(mercenary_id, "defense")
		"train":
			MercenaryManager.set_assignment(mercenary_id, "training")
		"treat":
			MercenaryManager.treat_all_injured()


func _handle_lodge_action(action_id: String) -> void:
	match action_id:
		"treat_all":
			MercenaryManager.treat_all_injured()
		"rest", "training", "defense":
			if selected_mercenary_id != "":
				MercenaryManager.set_assignment(selected_mercenary_id, action_id)


func _salary_total() -> int:
	var total: int = 0
	for mercenary in GameState.get_living_mercenaries():
		total += int(mercenary.get("salary", 0))
	return total


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

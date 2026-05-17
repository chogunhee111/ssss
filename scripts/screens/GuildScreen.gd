extends Control

signal screen_requested(screen_id)

const AdventurerCardScene := preload("res://scenes/common/AdventurerCard.tscn")
const CharacterInfoPopupScene := preload("res://scenes/common/CharacterInfoPopup.tscn")

var popup: AcceptDialog


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	GameState.state_changed.connect(_render)
	popup = CharacterInfoPopupScene.instantiate()
	add_child(popup)
	_render()


func _render() -> void:
	for child in get_children():
		if child != popup:
			remove_child(child)
			child.queue_free()

	var root: HBoxContainer = HBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	_build_left_panel(root)
	_build_center_panel(root)
	_build_right_panel(root)


func _build_left_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(320, 0))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	box.add_child(_title("길드장"))
	var message: Label = Label.new()
	message.text = "계약은 장부보다 오래 기억됩니다. 체납이 쌓이면 고급 용병은 오지 않습니다."
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(message)
	_add_info_line(box, "길드 평판", "보통")
	_add_info_line(box, "숙소 여유", "%d명" % max(GameState.lodge_capacity - GameState.get_living_mercenaries().size(), 0))
	_add_info_line(box, "보유 골드", "%d" % GameState.gold)


func _build_center_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("고용 후보"))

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

	for candidate in GameState.hire_candidates:
		var card = AdventurerCardScene.instantiate()
		card.setup(candidate, "hire")
		card.selected.connect(_show_character)
		card.action_requested.connect(_on_candidate_action)
		grid.add_child(card)


func _build_right_panel(root: HBoxContainer) -> void:
	var panel: PanelContainer = _panel(Vector2(460, 0))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("이번 달 의뢰"))
	_add_contract(box, "실종 상인 구조", "보상 240골드", "평판 +4", "위험 중간")
	_add_contract(box, "던전 정화 보조금", "보상 160골드", "범람 -6", "위험 높음")
	_add_contract(box, "상단 호위", "보상 120골드", "평판 +2", "위험 낮음")


func _add_contract(parent: VBoxContainer, title: String, reward: String, reputation: String, risk: String) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 126), "soft")
	parent.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title_label: Label = Label.new()
	title_label.text = title
	title_label.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	box.add_child(title_label)
	var detail: Label = Label.new()
	detail.text = "%s | %s | %s" % [reward, reputation, risk]
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(detail)
	var accept: Button = Button.new()
	accept.text = "수락"
	accept.custom_minimum_size = Vector2(0, 36)
	box.add_child(accept)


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


func _show_character(mercenary: Dictionary) -> void:
	popup.setup(mercenary)
	popup.popup_centered(Vector2(560, 720))


func _on_candidate_action(action_id: String, candidate: Dictionary) -> void:
	if action_id == "hire":
		MercenaryManager.hire_mercenary(String(candidate.get("id", "")))


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

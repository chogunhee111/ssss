extends PanelContainer

var expedition_data: Dictionary = {}


func _ready() -> void:
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("card"))
	custom_minimum_size = Vector2(360, 240)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render()


func setup(data: Dictionary) -> void:
	expedition_data = data
	if is_inside_tree():
		_render()


func _render() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root)

	var title: Label = Label.new()
	title.text = expedition_data.get("name", "원정대")
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	root.add_child(title)

	var slots: HBoxContainer = HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	root.add_child(slots)
	for index in range(3):
		var slot: PanelContainer = PanelContainer.new()
		slot.custom_minimum_size = Vector2(0, 54)
		slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot.add_theme_stylebox_override("panel", UIAssetDB.panel_style("soft"))
		slots.add_child(slot)
		var slot_label: Label = Label.new()
		slot_label.text = "빈 슬롯"
		slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		slot_label.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
		slot.add_child(slot_label)

	if not expedition_data.get("unlocked", false):
		modulate = Color(0.55, 0.55, 0.55, 1.0)
		var locked: Label = Label.new()
		locked.text = "잠김"
		root.add_child(locked)
		return
	modulate = Color.WHITE

	var goal: Dictionary = ExpeditionManager.get_goal(String(expedition_data.get("goal", "explore")))
	var goal_label: Label = Label.new()
	goal_label.text = "목적: %s" % goal.get("name", "탐사")
	root.add_child(goal_label)

	var members: Array = expedition_data.get("member_ids", [])
	var member_names: Array[String] = []
	for member_id in members:
		var mercenary: Dictionary = GameState.get_mercenary(String(member_id))
		if not mercenary.is_empty():
			member_names.append("%s Lv.%d" % [mercenary.get("name", ""), mercenary.get("level", 1)])
	for index in range(min(member_names.size(), 3)):
		var slot_panel: PanelContainer = slots.get_child(index) as PanelContainer
		var slot_text: Label = slot_panel.get_child(0) as Label
		slot_text.text = member_names[index]
		slot_text.add_theme_color_override("font_color", UIAssetDB.COLOR_TEXT)

	var members_label: Label = Label.new()
	members_label.text = "편성: %s" % ("없음" if member_names.is_empty() else ", ".join(member_names))
	members_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(members_label)

	var estimate: Label = Label.new()
	var flood_delta: int = int(goal.get("flood", 0))
	estimate.text = "예상: 골드 +%d, 위험 %d, 범람 %s%d" % [
		goal.get("gold", 0),
		goal.get("risk", 0),
		"+" if flood_delta >= 0 else "",
		flood_delta,
	]
	root.add_child(estimate)

	var result: Label = Label.new()
	result.text = "최근: %s" % expedition_data.get("last_result", "")
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(result)

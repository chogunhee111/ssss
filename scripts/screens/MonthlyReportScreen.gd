extends Control

signal proceed_requested


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_render()


func _render() -> void:
	_clear()
	var report: Dictionary = GameState.monthly_report
	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	_build_summary(root, report)
	_build_columns(root, report)
	_build_bottom(root, report)


func _build_summary(root: VBoxContainer, report: Dictionary) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 112))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_title(report.get("title", "월말 정산")))
	var summary: Label = Label.new()
	summary.text = "골드 %d | 빚 %d | 식량 %d | 자재 %d | 용병 불만 %d | 영지민 불만 %d | 범람도 %d" % [
		GameState.gold,
		GameState.debt,
		GameState.food,
		GameState.materials,
		GameState.mercenary_discontent,
		GameState.citizen_discontent,
		GameState.dungeon_flood,
	]
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(summary)


func _build_columns(root: VBoxContainer, report: Dictionary) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	root.add_child(row)

	var sections: Array = report.get("sections", [])
	_add_report_column(row, "원정 결과", _section_lines(sections, 0))
	_add_report_column(row, "생산/시장/건물", _section_lines(sections, 1) + _section_lines(sections, 3))
	_add_report_column(row, "수입/지출/불만", _section_lines(sections, 2) + _section_lines(sections, 4))


func _build_bottom(root: VBoxContainer, report: Dictionary) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 150))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_subtitle("주요 사건 로그"))
	for warning in report.get("warnings", []):
		var line: Label = Label.new()
		line.text = "- %s" % warning
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(line)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	var row_spacer: Control = Control.new()
	row_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(row_spacer)
	var next: Button = Button.new()
	next.text = "성적표 보기" if EndingManager.should_end_game() else "다음 달"
	next.custom_minimum_size = Vector2(180, 46)
	next.pressed.connect(func(): proceed_requested.emit())
	row.add_child(next)


func _add_report_column(root: HBoxContainer, title_text: String, lines: Array[String]) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(panel)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 8)
	scroll.add_child(box)
	box.add_child(_subtitle(title_text))
	if lines.is_empty():
		lines.append("기록 없음")
	for line_text in lines:
		var line: Label = Label.new()
		line.text = "- %s" % line_text
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(line)


func _section_lines(sections: Array, index: int) -> Array[String]:
	var result: Array[String] = []
	if index < 0 or index >= sections.size():
		return result
	var section: Dictionary = sections[index]
	for line in section.get("lines", []):
		result.append(String(line))
	return result


func _title(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	return label


func _subtitle(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	return label


func _panel(min_size: Vector2, kind: String = "panel") -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UIAssetDB.panel_style(kind))
	return panel


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

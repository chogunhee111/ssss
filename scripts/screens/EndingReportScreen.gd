extends Control

signal screen_requested(screen_id)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_render()


func _render() -> void:
	_clear()
	var report: Dictionary = GameState.final_report
	if report.is_empty():
		report = EndingManager.build_final_report()

	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	var content: HBoxContainer = HBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	root.add_child(content)

	_build_score_panel(content, report)
	_build_grade_panel(content, report)
	_build_ending_panel(content, report)
	_build_bottom(root)


func _build_score_panel(root: HBoxContainer, report: Dictionary) -> void:
	var panel: PanelContainer = _panel(Vector2(480, 0))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_title("최종 성적표"))
	for line in report.get("lines", []):
		var label: Label = Label.new()
		label.text = String(line)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(label)


func _build_grade_panel(root: HBoxContainer, report: Dictionary) -> void:
	var panel: PanelContainer = _panel(Vector2(0, 0))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("평가 요약"))
	var grade: Label = Label.new()
	grade.text = _grade_text(report)
	grade.add_theme_font_size_override("font_size", 72)
	grade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	grade.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	box.add_child(grade)
	_add_bar(box, "평판", GameState.reputation)
	_add_bar(box, "공포", GameState.fear)
	_add_bar(box, "명예", GameState.honor)
	_add_bar(box, "범람도", GameState.dungeon_flood)


func _build_ending_panel(root: HBoxContainer, report: Dictionary) -> void:
	var panel: PanelContainer = _panel(Vector2(460, 0))
	root.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_title("엔딩"))
	var ending_title: Label = Label.new()
	ending_title.text = report.get("title", "엔딩")
	ending_title.add_theme_font_size_override("font_size", 28)
	ending_title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	ending_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(ending_title)
	var desc: Label = Label.new()
	desc.text = "왕실 채무, 최종 던전 진행도, 불만, 사망자, 평판, 공포, 명예를 기준으로 산출된 더미 엔딩입니다."
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(desc)


func _build_bottom(root: VBoxContainer) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	root.add_child(row)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var restart: Button = Button.new()
	restart.text = "새 더미 게임"
	restart.custom_minimum_size = Vector2(180, 46)
	restart.pressed.connect(_on_restart_pressed)
	row.add_child(restart)


func _add_bar(parent: VBoxContainer, label_text: String, value: int) -> void:
	var label: Label = Label.new()
	label.text = "%s: %d" % [label_text, value]
	parent.add_child(label)
	var bar: ProgressBar = ProgressBar.new()
	bar.max_value = 100
	bar.value = clampi(value, 0, 100)
	bar.custom_minimum_size = Vector2(0, 18)
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", UIAssetDB.progress_background_style())
	bar.add_theme_stylebox_override("fill", UIAssetDB.progress_fill_style(UIAssetDB.pressure_color(value)))
	parent.add_child(bar)


func _grade_text(report: Dictionary) -> String:
	if GameState.debt <= 0 and GameState.final_dungeon_progress >= 100:
		return "A"
	if GameState.debt <= 0:
		return "B"
	if GameState.debt < 5000:
		return "C"
	return "D"


func _title(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	return label


func _panel(min_size: Vector2, kind: String = "panel") -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", UIAssetDB.panel_style(kind))
	return panel


func _on_restart_pressed() -> void:
	GameState.reset_dummy_data()
	TimeManager.awaiting_report = false
	screen_requested.emit("estate")


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

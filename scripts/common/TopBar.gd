extends PanelContainer

signal navigate_requested(screen_id)

const ResourceChipScene := preload("res://scenes/common/ResourceChip.tscn")

var chips: Dictionary = {}


func _ready() -> void:
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("top"))
	custom_minimum_size = Vector2(0, 84)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build()
	GameState.state_changed.connect(_refresh)
	_refresh()


func _build() -> void:
	var root: HBoxContainer = HBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 14)
	add_child(root)

	var title: Label = Label.new()
	title.text = "던전 영지 장부"
	title.custom_minimum_size = Vector2(250, 0)
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(title)

	var nav: HBoxContainer = HBoxContainer.new()
	nav.custom_minimum_size = Vector2(330, 0)
	nav.add_theme_constant_override("separation", 8)
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(nav)
	_add_nav_button(nav, "영지", "estate")
	_add_nav_button(nav, "던전", "dungeon")
	_add_nav_button(nav, "숙소", "lodge")
	_add_nav_button(nav, "길드", "guild")

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(spacer)

	var stats: HBoxContainer = HBoxContainer.new()
	stats.add_theme_constant_override("separation", 6)
	root.add_child(stats)

	_add_chip(stats, "gold")
	_add_chip(stats, "debt")
	_add_chip(stats, "food")
	_add_chip(stats, "materials")
	_add_chip(stats, "month")
	_add_chip(stats, "remaining")
	_add_chip(stats, "mercenary")
	_add_chip(stats, "citizen")
	_add_chip(stats, "flood")


func _add_nav_button(container: BoxContainer, text: String, screen_id: String) -> void:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(76, 42)
	button.pressed.connect(_on_nav_pressed.bind(screen_id))
	container.add_child(button)


func _add_chip(container: BoxContainer, id: String) -> void:
	var chip = ResourceChipScene.instantiate()
	chips[id] = chip
	container.add_child(chip)


func _on_nav_pressed(screen_id: String) -> void:
	navigate_requested.emit(screen_id)


func _refresh() -> void:
	if chips.is_empty():
		return
	chips["gold"].setup("골드", str(GameState.gold), UIAssetDB.COLOR_GOLD)
	chips["debt"].setup("왕실 빚", str(GameState.debt), UIAssetDB.COLOR_RED if GameState.debt > 0 else UIAssetDB.COLOR_GREEN)
	chips["food"].setup("식량", str(GameState.food), UIAssetDB.COLOR_GREEN)
	chips["materials"].setup("자재", str(GameState.materials), UIAssetDB.COLOR_BLUE)
	chips["month"].setup("년/월", "%d-%02d" % [GameState.get_year(), GameState.get_month_in_year()], UIAssetDB.COLOR_GOLD)
	chips["remaining"].setup("남은 달", str(GameState.get_remaining_months()), UIAssetDB.COLOR_GOLD)
	chips["mercenary"].setup("용병 불만", str(GameState.mercenary_discontent), UIAssetDB.pressure_color(GameState.mercenary_discontent))
	chips["citizen"].setup("영지 불만", str(GameState.citizen_discontent), UIAssetDB.pressure_color(GameState.citizen_discontent))
	chips["flood"].setup("범람도", str(GameState.dungeon_flood), UIAssetDB.pressure_color(GameState.dungeon_flood))

extends Control

const TopBarScene := preload("res://scenes/common/TopBar.tscn")
const EstateScreenScene := preload("res://scenes/screens/EstateScreen.tscn")
const DungeonScreenScene := preload("res://scenes/screens/DungeonScreen.tscn")
const LodgeScreenScene := preload("res://scenes/screens/LodgeScreen.tscn")
const GuildScreenScene := preload("res://scenes/screens/GuildScreen.tscn")
const MonthlyReportScreenScene := preload("res://scenes/screens/MonthlyReportScreen.tscn")
const EndingReportScreenScene := preload("res://scenes/screens/EndingReportScreen.tscn")

var screen_container: MarginContainer
var popup_layer: CanvasLayer
var current_screen: Node


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = UIAssetDB.create_dark_theme()
	_build_layout()
	_show_screen("estate")


func _build_layout() -> void:
	var background: ColorRect = ColorRect.new()
	background.color = UIAssetDB.COLOR_BG
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root: VBoxContainer = VBoxContainer.new()
	root.name = "RootVBox"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(root)

	var top_bar = TopBarScene.instantiate()
	top_bar.custom_minimum_size = Vector2(0, 84)
	top_bar.navigate_requested.connect(_on_navigation_requested)
	root.add_child(top_bar)

	screen_container = MarginContainer.new()
	screen_container.name = "ScreenContainer"
	screen_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen_container.add_theme_constant_override("margin_left", 20)
	screen_container.add_theme_constant_override("margin_top", 20)
	screen_container.add_theme_constant_override("margin_right", 20)
	screen_container.add_theme_constant_override("margin_bottom", 20)
	root.add_child(screen_container)

	popup_layer = CanvasLayer.new()
	popup_layer.name = "PopupLayer"
	add_child(popup_layer)


func _on_navigation_requested(screen_id: String) -> void:
	if TimeManager.awaiting_report and screen_id != "monthly_report":
		_show_screen("monthly_report")
		return
	_show_screen(screen_id)


func _show_screen(screen_id: String) -> void:
	if current_screen != null:
		screen_container.remove_child(current_screen)
		current_screen.queue_free()
		current_screen = null

	var scene: PackedScene = _screen_scene(screen_id)
	if scene == null:
		return
	current_screen = scene.instantiate()
	if current_screen is Control:
		current_screen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		current_screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	screen_container.add_child(current_screen)
	_connect_screen(current_screen)


func _screen_scene(screen_id: String) -> PackedScene:
	match screen_id:
		"estate":
			return EstateScreenScene
		"dungeon":
			return DungeonScreenScene
		"lodge":
			return LodgeScreenScene
		"guild":
			return GuildScreenScene
		"monthly_report":
			return MonthlyReportScreenScene
		"ending":
			return EndingReportScreenScene
		_:
			return EstateScreenScene


func _connect_screen(screen: Node) -> void:
	if screen.has_signal("screen_requested"):
		screen.connect("screen_requested", Callable(self, "_show_screen"))
	if screen.has_signal("turn_end_requested"):
		screen.connect("turn_end_requested", Callable(self, "_on_turn_end_requested"))
	if screen.has_signal("proceed_requested"):
		screen.connect("proceed_requested", Callable(self, "_on_report_proceed_requested"))


func _on_turn_end_requested() -> void:
	TimeManager.end_current_month()
	_show_screen("monthly_report")


func _on_report_proceed_requested() -> void:
	var result: Dictionary = TimeManager.proceed_after_report()
	if result.get("finished", false):
		_show_screen("ending")
	else:
		_show_screen("estate")

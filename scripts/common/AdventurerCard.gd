extends PanelContainer

signal selected(mercenary_data)
signal action_requested(action_id, mercenary_data)

var mercenary_data: Dictionary = {}
var display_mode: String = "compact"
var is_built: bool = false
var portrait_texture: Texture2D


func _ready() -> void:
	is_built = true
	add_theme_stylebox_override("panel", UIAssetDB.panel_style("card"))
	custom_minimum_size = Vector2(220, 150)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render()


func setup(data: Dictionary, mode: String = "compact") -> void:
	mercenary_data = data
	display_mode = mode
	portrait_texture = UIAssetDB.get_portrait_texture(String(mercenary_data.get("id", "")))
	if is_built:
		_render()


func set_adventurer_data(data: Dictionary) -> void:
	setup(data, display_mode)


func _render() -> void:
	_clear()
	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	root.add_child(header)

	var portrait_box: PanelContainer = PanelContainer.new()
	portrait_box.custom_minimum_size = Vector2(46, 46)
	portrait_box.add_theme_stylebox_override("panel", UIAssetDB.panel_style("soft"))
	header.add_child(portrait_box)
	if portrait_texture != null:
		var portrait: TextureRect = TextureRect.new()
		portrait.texture = portrait_texture
		portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait_box.add_child(portrait)

	var header_texts: VBoxContainer = VBoxContainer.new()
	header_texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_texts)

	var title: Label = Label.new()
	title.text = "%s  Lv.%d" % [mercenary_data.get("name", "용병"), mercenary_data.get("level", 1)]
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", UIAssetDB.COLOR_GOLD_LIGHT)
	header_texts.add_child(title)

	var role: Label = Label.new()
	role.text = "%s | %s | 배치: %s" % [mercenary_data.get("role", "-"), mercenary_data.get("status", "ready"), _assignment_name(mercenary_data.get("assignment", "idle"))]
	role.add_theme_color_override("font_color", UIAssetDB.COLOR_MUTED)
	header_texts.add_child(role)

	var hp: ProgressBar = ProgressBar.new()
	hp.max_value = int(mercenary_data.get("max_hp", 100))
	hp.value = int(mercenary_data.get("hp", 0))
	hp.custom_minimum_size = Vector2(0, 18)
	hp.add_theme_stylebox_override("background", UIAssetDB.progress_background_style())
	hp.add_theme_stylebox_override("fill", UIAssetDB.progress_fill_style(UIAssetDB.COLOR_GREEN))
	root.add_child(hp)

	var stats: Label = Label.new()
	stats.text = "전력 %d  급여 %d  불만 %d" % [
		mercenary_data.get("power", 0),
		mercenary_data.get("salary", 0),
		mercenary_data.get("discontent", 0),
	]
	root.add_child(stats)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	root.add_child(row)

	var detail: Button = Button.new()
	detail.text = "정보"
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.pressed.connect(func(): selected.emit(mercenary_data))
	row.add_child(detail)

	if display_mode == "hire":
		var hire: Button = Button.new()
		hire.text = "고용 %d" % mercenary_data.get("hire_cost", 0)
		hire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hire.pressed.connect(func(): action_requested.emit("hire", mercenary_data))
		row.add_child(hire)
	elif display_mode == "lodge":
		var defense: Button = Button.new()
		defense.text = "방어"
		defense.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		defense.pressed.connect(func(): action_requested.emit("defense", mercenary_data))
		row.add_child(defense)
	elif display_mode == "expedition":
		var assign: Button = Button.new()
		assign.text = "편성"
		assign.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		assign.pressed.connect(func(): action_requested.emit("assign", mercenary_data))
		row.add_child(assign)


func _assignment_name(id: String) -> String:
	match id:
		"idle":
			return "대기"
		"rest":
			return "휴식"
		"defense":
			return "방어"
		"training":
			return "훈련"
		"expedition":
			return "원정"
		"guild":
			return "길드"
		_:
			return id


func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

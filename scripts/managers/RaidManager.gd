extends Node

var rng := RandomNumberGenerator.new()
var targets: Array[String] = ["farm", "mine", "logging_camp", "market"]


func _ready() -> void:
	rng.randomize()


func process_month() -> Dictionary:
	var section: Dictionary = {
		"title": "범람과 습격",
		"lines": [],
		"citizen_discontent_delta": 0,
		"mercenary_discontent_delta": 0,
		"flood_delta": 0,
	}

	var year_key: String = str(GameState.get_year())
	if GameState.major_raid_warning and GameState.major_raid_month <= GameState.current_month and not GameState.major_raid_years.has(year_key):
		_resolve_major_raid(section, year_key)
		return section

	var chance: int = 24 + int(GameState.dungeon_flood / 3)
	if rng.randi_range(1, 100) <= chance:
		_resolve_minor_raid(section)
	else:
		section["lines"].append("이번 달에는 습격이 발생하지 않았습니다.")
		section["flood_delta"] += 1

	if GameState.minor_raid_count >= 2 and not GameState.major_raid_warning and not GameState.major_raid_years.has(year_key):
		GameState.major_raid_warning = true
		GameState.major_raid_month = GameState.current_month + 1
		section["lines"].append("작은 습격 2회 누적으로 큰 습격 징조가 관측되었습니다.")
	return section


func _resolve_minor_raid(section: Dictionary) -> void:
	var target_id: String = targets[rng.randi_range(0, targets.size() - 1)]
	var target: Dictionary = GameState.get_building(target_id)
	var defense_power: int = MercenaryManager.calculate_defense_power()
	var difficulty: int = 80 + GameState.dungeon_flood + rng.randi_range(-10, 18)
	GameState.minor_raid_count += 1
	section["flood_delta"] += 2
	if defense_power >= difficulty:
		GameState.raids_suppressed += 1
		GameState.fear += 1
		section["lines"].append("작은 습격 방어 성공: %s 피해 없음" % target.get("name", "시설"))
	else:
		var loss: int = rng.randi_range(10, 28)
		if target_id == "farm":
			GameState.food = max(GameState.food - loss, 0)
			section["lines"].append("작은 습격 피해: 농장 식량 -%d" % loss)
		elif target_id == "mine" or target_id == "logging_camp":
			GameState.materials = max(GameState.materials - loss, 0)
			section["lines"].append("작은 습격 피해: %s 자재 -%d" % [target.get("name", "시설"), loss])
		elif target_id == "market":
			GameState.gold = max(GameState.gold - loss * 3, 0)
			section["lines"].append("작은 습격 피해: 시장 골드 -%d" % (loss * 3))
		section["citizen_discontent_delta"] += 4


func _resolve_major_raid(section: Dictionary, year_key: String) -> void:
	GameState.major_raid_years[year_key] = true
	GameState.major_raid_warning = false
	GameState.major_raid_month = 0
	GameState.minor_raid_count = 0
	var defense_power: int = MercenaryManager.calculate_defense_power()
	var difficulty: int = 155 + GameState.dungeon_flood + GameState.get_year() * 20
	if defense_power >= difficulty:
		GameState.raids_suppressed += 1
		GameState.fear += 3
		GameState.reputation += 2
		section["lines"].append("큰 습격 방어 성공: 경비탑과 대기 용병이 침입을 막았습니다.")
	else:
		var food_loss: int = 30 + GameState.get_year() * 8
		var material_loss: int = 25 + GameState.get_year() * 7
		GameState.food = max(GameState.food - food_loss, 0)
		GameState.materials = max(GameState.materials - material_loss, 0)
		section["flood_delta"] += 8
		section["citizen_discontent_delta"] += 12
		section["mercenary_discontent_delta"] += 4
		section["lines"].append("큰 습격 방어 실패: 식량 -%d, 자재 -%d, 불만 상승" % [food_loss, material_loss])

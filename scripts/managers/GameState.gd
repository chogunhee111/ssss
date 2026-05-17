extends Node

signal state_changed
signal report_changed

const TOTAL_MONTHS := 36

var current_month: int = 1
var gold: int = 1200
var debt: int = 12000
var food: int = 90
var materials: int = 70
var reputation: int = 42
var fear: int = 8
var honor: int = 18
var mercenary_discontent: int = 14
var citizen_discontent: int = 16
var dungeon_flood: int = 9
var minor_raid_count: int = 0
var major_raid_warning: bool = false
var major_raid_month: int = 0
var unlocked_expeditions: int = 1
var lodge_capacity: int = 8
var final_dungeon_progress: int = 0
var death_count: int = 0
var salary_arrears: int = 0
var reward_cuts: int = 0
var raids_suppressed: int = 0
var mansion_collapsed: bool = false
var game_over_reason: String = ""

var buildings: Dictionary = {}
var building_order: Array[String] = []
var mercenaries: Array[Dictionary] = []
var hire_candidates: Array[Dictionary] = []
var expeditions: Array[Dictionary] = []
var monthly_report: Dictionary = {}
var final_report: Dictionary = {}
var major_raid_years: Dictionary = {}
var recent_events: Array[String] = []


func _ready() -> void:
	reset_dummy_data()


func reset_dummy_data() -> void:
	current_month = 1
	gold = 1200
	debt = 12000
	food = 90
	materials = 70
	reputation = 42
	fear = 8
	honor = 18
	mercenary_discontent = 14
	citizen_discontent = 16
	dungeon_flood = 9
	minor_raid_count = 0
	major_raid_warning = false
	major_raid_month = 0
	unlocked_expeditions = 1
	lodge_capacity = 8
	final_dungeon_progress = 0
	death_count = 0
	salary_arrears = 0
	reward_cuts = 0
	raids_suppressed = 0
	mansion_collapsed = false
	game_over_reason = ""
	major_raid_years = {}
	recent_events = ["왕실 채무 상환 기한이 36개월로 고정되었습니다.", "던전 사업 허가가 조건부로 승인되었습니다."]
	buildings = _make_buildings()
	building_order = [
		"dungeon",
		"lodge",
		"guild",
		"bank",
		"watchtower",
		"plaza",
		"farm",
		"mine",
		"logging_camp",
		"market",
		"blacksmith",
		"bathhouse",
		"mansion",
	]
	mercenaries = _make_starting_mercenaries()
	hire_candidates = _make_hire_candidates()
	expeditions = [
		{
			"id": "expedition_1",
			"name": "제1 원정대",
			"unlocked": true,
			"goal": "explore",
			"member_ids": [],
			"last_result": "아직 출정 기록 없음",
		},
		{
			"id": "expedition_2",
			"name": "제2 원정대",
			"unlocked": false,
			"goal": "explore",
			"member_ids": [],
			"last_result": "조건 충족 시 해금",
		},
		{
			"id": "expedition_3",
			"name": "제3 원정대",
			"unlocked": false,
			"goal": "explore",
			"member_ids": [],
			"last_result": "조건 충족 시 해금",
		},
		{
			"id": "expedition_4",
			"name": "제4 원정대",
			"unlocked": false,
			"goal": "explore",
			"member_ids": [],
			"last_result": "조건 충족 시 해금",
		},
	]
	monthly_report = _empty_report()
	final_report = {}
	emit_changed()


func emit_changed() -> void:
	clamp_pressure_values()
	state_changed.emit()


func set_monthly_report(report: Dictionary) -> void:
	monthly_report = report
	report_changed.emit()
	emit_changed()


func get_remaining_months() -> int:
	return max(TOTAL_MONTHS - current_month + 1, 0)


func get_year() -> int:
	return int(ceil(float(current_month) / 12.0))


func get_month_in_year() -> int:
	return ((current_month - 1) % 12) + 1


func get_building(building_id: String) -> Dictionary:
	return buildings.get(building_id, {})


func get_building_list() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for building_id in building_order:
		if buildings.has(building_id):
			result.append(buildings[building_id])
	return result


func get_mercenary(mercenary_id: String) -> Dictionary:
	for mercenary in mercenaries:
		if mercenary.get("id", "") == mercenary_id:
			return mercenary
	return {}


func get_living_mercenaries() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for mercenary in mercenaries:
		if mercenary.get("status", "") != "dead":
			result.append(mercenary)
	return result


func get_expedition(slot_index: int) -> Dictionary:
	if slot_index >= 0 and slot_index < expeditions.size():
		return expeditions[slot_index]
	return {}


func clamp_pressure_values() -> void:
	gold = max(gold, 0)
	debt = max(debt, 0)
	food = max(food, 0)
	materials = max(materials, 0)
	reputation = clampi(reputation, 0, 100)
	fear = clampi(fear, 0, 100)
	honor = clampi(honor, 0, 100)
	mercenary_discontent = clampi(mercenary_discontent, 0, 100)
	citizen_discontent = clampi(citizen_discontent, 0, 100)
	dungeon_flood = clampi(dungeon_flood, 0, 100)
	final_dungeon_progress = clampi(final_dungeon_progress, 0, 100)


func add_recent_event(text: String) -> void:
	recent_events.push_front(text)
	while recent_events.size() > 8:
		recent_events.pop_back()


func _empty_report() -> Dictionary:
	return {
		"title": "아직 월말 정산 없음",
		"month": current_month,
		"sections": [],
		"warnings": [],
	}


func _make_buildings() -> Dictionary:
	return {
		"dungeon": _building("dungeon", "던전", "수익과 위험의 근원입니다.", {"gold": 0}, {"gold": 0}, 35, ["explore", "plunder", "purify", "deep", "rescue"], {"gold": 500, "materials": 35}),
		"lodge": _building("lodge", "숙소", "용병 수용, 휴식, 치료, 방어 배치를 담당합니다.", {}, {"gold": 35}, 12, ["rest", "treat", "train", "defense"], {"gold": 360, "materials": 45}),
		"guild": _building("guild", "길드", "고용 후보와 의뢰를 제공합니다.", {}, {"gold": 25}, 8, ["hire", "refresh_candidates", "contract"], {"gold": 420, "materials": 30}),
		"bank": _building("bank", "은행", "왕실 빚, 상환, 긴급 대출을 관리합니다.", {}, {"gold": 15}, 6, ["repay_debt", "loan"], {"gold": 550, "materials": 25}),
		"watchtower": _building("watchtower", "경비탑", "습격 징조와 방어 보정을 제공합니다.", {}, {"gold": 20}, 22, ["predict_raid", "fortify"], {"gold": 440, "materials": 55}),
		"plaza": _building("plaza", "광장", "영지민 불만, 민원, 축제, 포고를 관리합니다.", {}, {"gold": 18}, 18, ["festival", "decree", "petition"], {"gold": 330, "materials": 25}),
		"farm": _building("farm", "농장", "식량을 생산하고 영지 안정에 영향을 줍니다.", {"food": 26}, {"gold": 12}, 16, ["normal_harvest", "rationing"], {"gold": 260, "materials": 35}),
		"mine": _building("mine", "광산", "자재를 생산하지만 사고 위험이 있습니다.", {"materials": 18}, {"gold": 18}, 28, ["normal_shift", "forced_shift"], {"gold": 360, "materials": 30}),
		"logging_camp": _building("logging_camp", "벌목장", "자재와 복구 기반을 제공합니다.", {"materials": 14}, {"gold": 14}, 20, ["logging", "repair_stock"], {"gold": 300, "materials": 30}),
		"market": _building("market", "시장", "잉여 자원 판매와 물가 이벤트를 담당합니다.", {"gold": 80}, {"gold": 20}, 18, ["sell_food", "sell_materials", "buy_supplies"], {"gold": 500, "materials": 40}),
		"blacksmith": _building("blacksmith", "대장간", "용병 전체 전력과 방어 장비를 강화합니다.", {}, {"gold": 26}, 10, ["improve_attack", "improve_defense"], {"gold": 480, "materials": 70}),
		"bathhouse": _building("bathhouse", "대욕탕", "용병 불만과 피로를 낮춥니다.", {}, {"gold": 32}, 8, ["rest_bonus", "morale_care"], {"gold": 420, "materials": 50}),
		"mansion": _building("mansion", "대저택", "정책, 명예, 행정력, 예상 엔딩을 담당합니다.", {}, {"gold": 45}, 12, ["policy", "honor_upgrade", "ending_forecast"], {"gold": 700, "materials": 80}),
	}


func _building(
	building_id: String,
	building_name: String,
	building_description: String,
	monthly_output: Dictionary,
	monthly_cost: Dictionary,
	risk_level: int,
	actions: Array,
	upgrade_cost: Dictionary
) -> Dictionary:
	return {
		"id": building_id,
		"name": building_name,
		"level": 1,
		"status": "정상",
		"description": building_description,
		"monthly_output": monthly_output,
		"monthly_cost": monthly_cost,
		"risk_level": risk_level,
		"effects": {},
		"available_actions": actions,
		"upgrade_cost": upgrade_cost,
		"recent_events": [],
	}


func _make_starting_mercenaries() -> Array[Dictionary]:
	return [
		_mercenary("merc_001", "브란", "전위", 2, 96, 18, 10, 55),
		_mercenary("merc_002", "셀린", "척후", 1, 82, 16, 13, 48),
		_mercenary("merc_003", "오르트", "사수", 1, 76, 14, 15, 44),
		_mercenary("merc_004", "마르타", "치유사", 1, 68, 12, 8, 46),
	]


func _make_hire_candidates() -> Array[Dictionary]:
	return [
		_candidate("cand_001", "다린", "방패병", 1, 90, 20, 7, 120),
		_candidate("cand_002", "니아", "검객", 1, 84, 18, 12, 110),
		_candidate("cand_003", "로웬", "궁수", 2, 72, 26, 10, 180),
	]


func _mercenary(mercenary_id: String, mercenary_name: String, role: String, level: int, hp: int, salary: int, discontent: int, power: int) -> Dictionary:
	return {
		"id": mercenary_id,
		"name": mercenary_name,
		"role": role,
		"level": level,
		"hp": hp,
		"max_hp": 100,
		"salary": salary,
		"discontent": discontent,
		"power": power,
		"xp": 0,
		"status": "ready",
		"assignment": "idle",
		"traits": ["계약 유지"],
		"recent_events": [],
	}


func _candidate(candidate_id: String, candidate_name: String, role: String, level: int, hp: int, salary: int, discontent: int, hire_cost: int) -> Dictionary:
	var candidate: Dictionary = _mercenary(candidate_id, candidate_name, role, level, hp, salary, discontent, 42 + level * 7)
	candidate["hire_cost"] = hire_cost
	candidate["status"] = "candidate"
	candidate["assignment"] = "guild"
	return candidate

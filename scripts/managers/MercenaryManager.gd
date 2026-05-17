extends Node

var candidate_serial: int = 10
var name_pool: Array[String] = ["레나", "가릭", "이셀", "토르빈", "미라", "헬렌", "카론", "브리크", "사샤", "에단"]
var role_pool: Array[String] = ["전위", "검객", "척후", "궁수", "치유사", "방패병"]


func hire_mercenary(candidate_id: String) -> bool:
	if GameState.get_living_mercenaries().size() >= GameState.lodge_capacity:
		GameState.add_recent_event("숙소 수용 인원이 부족해 고용을 보류했습니다.")
		GameState.emit_changed()
		return false

	for index in range(GameState.hire_candidates.size()):
		var candidate: Dictionary = GameState.hire_candidates[index]
		if candidate.get("id", "") != candidate_id:
			continue
		var hire_cost: int = int(candidate.get("hire_cost", 0))
		if GameState.gold < hire_cost:
			GameState.add_recent_event("골드가 부족해 %s 고용에 실패했습니다." % candidate.get("name", "후보"))
			GameState.emit_changed()
			return false
		GameState.gold -= hire_cost
		candidate["id"] = "merc_%03d" % (GameState.mercenaries.size() + candidate_serial)
		candidate["status"] = "ready"
		candidate["assignment"] = "idle"
		candidate.erase("hire_cost")
		candidate["recent_events"] = ["이번 달 길드에서 고용되었습니다."]
		GameState.mercenaries.append(candidate)
		GameState.hire_candidates.remove_at(index)
		GameState.add_recent_event("%s을(를) 고용했습니다." % candidate.get("name", "용병"))
		if GameState.hire_candidates.size() < 3:
			refresh_hire_candidates()
		GameState.emit_changed()
		return true
	return false


func refresh_hire_candidates() -> void:
	while GameState.hire_candidates.size() < 3:
		candidate_serial += 1
		var level: int = 1 + int(GameState.current_month / 12)
		var name: String = name_pool[candidate_serial % name_pool.size()]
		var role: String = role_pool[(candidate_serial + GameState.current_month) % role_pool.size()]
		var salary: int = 15 + level * 5 + (candidate_serial % 4)
		var hire_cost: int = 100 + level * 55 + (candidate_serial % 5) * 15
		var candidate: Dictionary = {
			"id": "cand_%03d" % candidate_serial,
			"name": name,
			"role": role,
			"level": level,
			"hp": 75 + (candidate_serial % 4) * 6,
			"max_hp": 100,
			"salary": salary,
			"discontent": 8 + (candidate_serial % 5),
			"power": 40 + level * 8 + (candidate_serial % 6),
			"xp": 0,
			"status": "candidate",
			"assignment": "guild",
			"traits": ["계약 검토 중"],
			"hire_cost": hire_cost,
			"recent_events": [],
		}
		GameState.hire_candidates.append(candidate)


func set_assignment(mercenary_id: String, assignment: String) -> void:
	var mercenary: Dictionary = GameState.get_mercenary(mercenary_id)
	if mercenary.is_empty() or mercenary.get("status", "") == "dead":
		return
	mercenary["assignment"] = assignment
	GameState.emit_changed()


func treat_all_injured() -> Dictionary:
	var treated: int = 0
	var cost: int = 0
	for mercenary in GameState.mercenaries:
		if mercenary.get("status", "") == "injured":
			var heal_cost: int = 30 + int(mercenary.get("level", 1)) * 8
			if GameState.gold < heal_cost:
				break
			GameState.gold -= heal_cost
			cost += heal_cost
			treated += 1
			mercenary["hp"] = min(int(mercenary.get("hp", 0)) + 35, int(mercenary.get("max_hp", 100)))
			if int(mercenary["hp"]) >= int(mercenary.get("max_hp", 100)) * 0.7:
				mercenary["status"] = "ready"
			mercenary["assignment"] = "rest"
			mercenary["recent_events"].push_front("치료를 받았습니다.")
	GameState.add_recent_event("부상자 치료 %d명, 비용 %d골드" % [treated, cost])
	GameState.emit_changed()
	return {"treated": treated, "cost": cost}


func count_defenders() -> int:
	var count: int = 0
	for mercenary in GameState.get_living_mercenaries():
		if mercenary.get("assignment", "idle") in ["defense", "idle", "rest"]:
			count += 1
	return count


func calculate_defense_power() -> int:
	var power: int = 0
	for mercenary in GameState.get_living_mercenaries():
		if mercenary.get("assignment", "idle") in ["defense", "idle", "rest"]:
			var hp_ratio: float = float(mercenary.get("hp", 0)) / float(max(mercenary.get("max_hp", 100), 1))
			var discontent_penalty: int = int(mercenary.get("discontent", 0)) / 10
			power += int(mercenary.get("power", 0) * hp_ratio) - discontent_penalty
	power += int(GameState.get_building("watchtower").get("level", 1)) * 16
	power += int(GameState.get_building("lodge").get("level", 1)) * 8
	power += int(GameState.get_building("blacksmith").get("level", 1)) * 7
	power += int(GameState.fear / 3)
	return max(power, 0)

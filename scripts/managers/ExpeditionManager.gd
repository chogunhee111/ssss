extends Node

const GOALS: Dictionary = {
	"explore": {"name": "탐사", "gold": 230, "xp": 10, "risk": 22, "flood": 4, "merc_discontent": 2, "citizen_discontent": 0, "reputation": 0, "fear": 0, "honor": 0, "final_progress": 0},
	"plunder": {"name": "약탈", "gold": 380, "xp": 8, "risk": 34, "flood": 10, "merc_discontent": 5, "citizen_discontent": 3, "reputation": -2, "fear": 2, "honor": -1, "final_progress": 0},
	"purify": {"name": "정화", "gold": 130, "xp": 11, "risk": 28, "flood": -8, "merc_discontent": 1, "citizen_discontent": -1, "reputation": 3, "fear": 0, "honor": 2, "final_progress": 0},
	"deep": {"name": "심층 진입", "gold": 220, "xp": 16, "risk": 45, "flood": 5, "merc_discontent": 6, "citizen_discontent": 0, "reputation": 1, "fear": 0, "honor": 3, "final_progress": 12},
	"rescue": {"name": "구조/의뢰", "gold": 210, "xp": 9, "risk": 30, "flood": 2, "merc_discontent": 2, "citizen_discontent": -2, "reputation": 5, "fear": 0, "honor": 2, "final_progress": 0},
}

const GOAL_ORDER: Array[String] = ["explore", "plunder", "purify", "deep", "rescue"]


func get_goal(goal_id: String) -> Dictionary:
	return GOALS.get(goal_id, GOALS["explore"]) as Dictionary


func get_goal_options() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for goal_id in GOAL_ORDER:
		var base_goal: Dictionary = GOALS[goal_id] as Dictionary
		var goal: Dictionary = base_goal.duplicate(true)
		goal["id"] = goal_id
		result.append(goal)
	return result


func set_expedition_goal(slot_index: int, goal_id: String) -> void:
	var expedition: Dictionary = GameState.get_expedition(slot_index)
	if expedition.is_empty() or not expedition.get("unlocked", false):
		return
	expedition["goal"] = goal_id if GOALS.has(goal_id) else "explore"
	GameState.emit_changed()


func auto_assign_first_expedition() -> void:
	var expedition: Dictionary = GameState.get_expedition(0)
	if expedition.is_empty():
		return
	var members: Array[String] = []
	for mercenary in GameState.get_living_mercenaries():
		if members.size() >= 3:
			break
		if mercenary.get("assignment", "idle") in ["idle", "rest", "defense", "training"]:
			members.append(String(mercenary.get("id", "")))
	for mercenary in GameState.mercenaries:
		if String(mercenary.get("id", "")) in members:
			mercenary["assignment"] = "expedition"
		elif mercenary.get("assignment", "") == "expedition":
			mercenary["assignment"] = "idle"
	expedition["member_ids"] = members
	expedition["last_result"] = "이번 달 출정 준비 완료" if members.size() == 3 else "원정대 인원이 부족합니다."
	GameState.emit_changed()


func clear_first_expedition() -> void:
	var expedition: Dictionary = GameState.get_expedition(0)
	if expedition.is_empty():
		return
	for mercenary in GameState.mercenaries:
		if mercenary.get("assignment", "") == "expedition":
			mercenary["assignment"] = "idle"
	expedition["member_ids"] = []
	expedition["last_result"] = "편성을 비웠습니다."
	GameState.emit_changed()


func toggle_member_first_expedition(mercenary_id: String) -> void:
	var expedition: Dictionary = GameState.get_expedition(0)
	var mercenary: Dictionary = GameState.get_mercenary(mercenary_id)
	if expedition.is_empty() or mercenary.is_empty():
		return
	if mercenary.get("status", "") == "dead":
		return
	var members: Array = expedition.get("member_ids", [])
	if mercenary_id in members:
		members.erase(mercenary_id)
		mercenary["assignment"] = "idle"
	elif members.size() < 3 and mercenary.get("assignment", "idle") != "expedition":
		members.append(mercenary_id)
		mercenary["assignment"] = "expedition"
	expedition["member_ids"] = members
	expedition["last_result"] = "편성 %d/3" % members.size()
	GameState.emit_changed()


func resolve_monthly_expeditions() -> Dictionary:
	var section: Dictionary = {
		"title": "던전 원정",
		"lines": [],
		"gold_delta": 0,
		"mercenary_discontent_delta": 0,
		"citizen_discontent_delta": 0,
		"flood_delta": 0,
		"reputation_delta": 0,
		"fear_delta": 0,
		"honor_delta": 0,
		"death_count": 0,
	}

	for index in range(GameState.expeditions.size()):
		var expedition: Dictionary = GameState.expeditions[index]
		if not expedition.get("unlocked", false):
			continue
		var member_ids: Array = expedition.get("member_ids", [])
		if member_ids.is_empty():
			expedition["last_result"] = "출정하지 않음"
			section["lines"].append("%s: 편성된 인원이 없어 대기했습니다." % expedition.get("name", "원정대"))
			continue
		if member_ids.size() < 3:
			expedition["last_result"] = "인원 부족으로 취소"
			section["lines"].append("%s: 3인이 모이지 않아 출정을 취소했습니다." % expedition.get("name", "원정대"))
			continue

		var result: Dictionary = BattleManager.resolve_expedition(expedition)
		GameState.gold += int(result.get("gold", 0))
		GameState.final_dungeon_progress += int(result.get("final_progress_delta", 0))
		GameState.reputation += int(result.get("reputation_delta", 0))
		GameState.fear += int(result.get("fear_delta", 0))
		GameState.honor += int(result.get("honor_delta", 0))
		GameState.death_count += int(result.get("death_count", 0))
		expedition["last_result"] = result.get("summary", "")

		section["gold_delta"] += int(result.get("gold", 0))
		section["mercenary_discontent_delta"] += int(result.get("mercenary_discontent_delta", 0))
		section["citizen_discontent_delta"] += int(result.get("citizen_discontent_delta", 0))
		section["flood_delta"] += int(result.get("flood_delta", 0))
		section["reputation_delta"] += int(result.get("reputation_delta", 0))
		section["fear_delta"] += int(result.get("fear_delta", 0))
		section["honor_delta"] += int(result.get("honor_delta", 0))
		section["death_count"] += int(result.get("death_count", 0))
		section["lines"].append("%s: %s, 골드 +%d, 부상 %d명, 사망 %d명" % [
			expedition.get("name", "원정대"),
			result.get("summary", ""),
			result.get("gold", 0),
			result.get("injury_count", 0),
			result.get("death_count", 0),
		])

	for expedition in GameState.expeditions:
		expedition["member_ids"] = []
	for mercenary in GameState.mercenaries:
		if mercenary.get("assignment", "") == "expedition":
			mercenary["assignment"] = "rest"

	if section["lines"].is_empty():
		section["lines"].append("이번 달에는 진행된 원정이 없습니다.")
	return section

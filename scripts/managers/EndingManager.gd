extends Node


func should_end_game() -> bool:
	if GameState.game_over_reason != "":
		return true
	if GameState.debt <= 0 and GameState.final_dungeon_progress >= 100:
		GameState.game_over_reason = "victory"
		return true
	return GameState.current_month >= GameState.TOTAL_MONTHS


func build_final_report() -> Dictionary:
	var ending_id: String = GameState.game_over_reason
	if ending_id == "":
		if GameState.debt > 0:
			ending_id = "debt_failure"
		elif GameState.final_dungeon_progress < 100:
			ending_id = "final_dungeon_failure"
		else:
			ending_id = "victory"

	var title: String = _pick_ending_title(ending_id)
	var lines: Array[String] = [
		"최종 월: %d / %d" % [GameState.current_month, GameState.TOTAL_MONTHS],
		"남은 빚: %d골드" % GameState.debt,
		"최종 던전 진행도: %d%%" % GameState.final_dungeon_progress,
		"최종 순자산: %d골드, 식량 %d, 자재 %d" % [GameState.gold, GameState.food, GameState.materials],
		"용병 불만: %d, 영지민 불만: %d, 범람도: %d" % [GameState.mercenary_discontent, GameState.citizen_discontent, GameState.dungeon_flood],
		"평판 %d, 공포 %d, 명예 %d" % [GameState.reputation, GameState.fear, GameState.honor],
		"용병 사망자: %d명, 습격 진압: %d회, 급여 체납: %d골드" % [GameState.death_count, GameState.raids_suppressed, GameState.salary_arrears],
	]
	var report: Dictionary = {
		"title": title,
		"ending_id": ending_id,
		"lines": lines,
		"scores": {
			"gold": GameState.gold,
			"debt": GameState.debt,
			"reputation": GameState.reputation,
			"fear": GameState.fear,
			"honor": GameState.honor,
			"mercenary_discontent": GameState.mercenary_discontent,
			"citizen_discontent": GameState.citizen_discontent,
			"dungeon_flood": GameState.dungeon_flood,
			"death_count": GameState.death_count,
		},
	}
	GameState.final_report = report
	return report


func forecast_title() -> String:
	if GameState.debt > 0 and GameState.current_month > 30:
		return "파산 위험"
	if GameState.dungeon_flood >= 75:
		return "던전 범람 위험"
	if GameState.mercenary_discontent >= 75:
		return "용병 반란 위험"
	if GameState.citizen_discontent >= 75:
		return "영지민 민란 위험"
	if GameState.debt <= 0 and GameState.final_dungeon_progress >= 100:
		return "가문 부활 가능"
	return "불안정한 재건"


func _pick_ending_title(ending_id: String) -> String:
	match ending_id:
		"victory":
			if GameState.mercenary_discontent <= 25 and GameState.citizen_discontent <= 25 and GameState.death_count <= 2:
				return "존경받는 후원자 엔딩"
			if GameState.gold >= 3000 and GameState.mercenary_discontent >= 60:
				return "냉혹한 사업가 엔딩"
			if GameState.fear >= 75:
				return "공포의 영주 엔딩"
			if GameState.death_count >= 8:
				return "피의 장부 엔딩"
			return "가문 부활 엔딩"
		"mercenary_revolt":
			return "용병 반란 엔딩"
		"citizen_revolt":
			return "영지민 민란 엔딩"
		"dungeon_flood":
			return "던전 범람 엔딩"
		"debt_failure":
			if GameState.mercenary_discontent <= 25 and GameState.citizen_discontent <= 25 and GameState.reputation >= 65:
				return "몰락한 자선가 엔딩"
			return "파산 엔딩"
		"final_dungeon_failure":
			return "미완의 재건 엔딩"
		_:
			return "파산 엔딩"

extends Node


func process_month() -> Dictionary:
	var section: Dictionary = {
		"title": "영지 생산",
		"lines": [],
		"gold_delta": 0,
		"food_delta": 0,
		"materials_delta": 0,
		"citizen_discontent_delta": 0,
	}

	for building in GameState.get_building_list():
		if building.get("status", "정상") == "파손":
			section["lines"].append("%s: 파손으로 생산 없음" % building.get("name", "건물"))
			continue
		var output: Dictionary = building.get("monthly_output", {})
		var level: int = int(building.get("level", 1))
		var produced_parts: Array[String] = []
		for resource in output.keys():
			var amount: int = int(output[resource]) + max(level - 1, 0) * 5
			match String(resource):
				"gold":
					GameState.gold += amount
					section["gold_delta"] += amount
					produced_parts.append("골드 +%d" % amount)
				"food":
					GameState.food += amount
					section["food_delta"] += amount
					produced_parts.append("식량 +%d" % amount)
				"materials":
					GameState.materials += amount
					section["materials_delta"] += amount
					produced_parts.append("자재 +%d" % amount)
		if not produced_parts.is_empty():
			section["lines"].append("%s: %s" % [building.get("name", "건물"), ", ".join(produced_parts)])

	if section["lines"].is_empty():
		section["lines"].append("이번 달 생산 변동이 없습니다.")
	return section


func upgrade_building(building_id: String) -> bool:
	var building: Dictionary = GameState.get_building(building_id)
	if building.is_empty():
		return false
	var cost: Dictionary = building.get("upgrade_cost", {})
	var gold_cost: int = int(cost.get("gold", 0))
	var material_cost: int = int(cost.get("materials", 0))
	if GameState.gold < gold_cost or GameState.materials < material_cost:
		GameState.add_recent_event("%s 업그레이드 자원이 부족합니다." % building.get("name", "건물"))
		GameState.emit_changed()
		return false
	GameState.gold -= gold_cost
	GameState.materials -= material_cost
	building["level"] = int(building.get("level", 1)) + 1
	var next_cost: Dictionary = {
		"gold": int(gold_cost * 1.55) + 40,
		"materials": int(material_cost * 1.45) + 15,
	}
	building["upgrade_cost"] = next_cost
	building["recent_events"].push_front("Lv.%d로 업그레이드됨" % building["level"])
	GameState.add_recent_event("%s이(가) Lv.%d로 업그레이드되었습니다." % [building.get("name", "건물"), building["level"]])
	GameState.emit_changed()
	return true

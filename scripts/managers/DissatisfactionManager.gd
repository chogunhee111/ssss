extends Node


func process_month(expedition_report: Dictionary, building_report: Dictionary, economy_report: Dictionary, raid_report: Dictionary) -> Dictionary:
	var merc_delta: int = int(expedition_report.get("mercenary_discontent_delta", 0))
	merc_delta += int(economy_report.get("mercenary_discontent_delta", 0))
	merc_delta += int(raid_report.get("mercenary_discontent_delta", 0))

	var citizen_delta: int = int(expedition_report.get("citizen_discontent_delta", 0))
	citizen_delta += int(building_report.get("citizen_discontent_delta", 0))
	citizen_delta += int(economy_report.get("citizen_discontent_delta", 0))
	citizen_delta += int(raid_report.get("citizen_discontent_delta", 0))

	var flood_delta: int = int(expedition_report.get("flood_delta", 0))
	flood_delta += int(raid_report.get("flood_delta", 0))

	if GameState.get_building("bathhouse").get("level", 1) > 1:
		merc_delta -= int(GameState.get_building("bathhouse").get("level", 1))
	if GameState.food > 80:
		citizen_delta -= 1

	GameState.mercenary_discontent += merc_delta
	GameState.citizen_discontent += citizen_delta
	GameState.dungeon_flood += flood_delta
	GameState.clamp_pressure_values()

	var lines: Array[String] = []
	lines.append("용병 불만 %s%d" % [_sign(merc_delta), merc_delta])
	lines.append("영지민 불만 %s%d" % [_sign(citizen_delta), citizen_delta])
	lines.append("던전 범람도 %s%d" % [_sign(flood_delta), flood_delta])

	if GameState.mercenary_discontent >= 100:
		GameState.game_over_reason = "mercenary_revolt"
		GameState.mansion_collapsed = true
		lines.append("용병 불만이 폭발해 저택 점거 위험이 현실화되었습니다.")
	elif GameState.citizen_discontent >= 100:
		GameState.game_over_reason = "citizen_revolt"
		GameState.mansion_collapsed = true
		lines.append("영지민 민란이 저택을 무너뜨렸습니다.")
	elif GameState.dungeon_flood >= 100:
		GameState.game_over_reason = "dungeon_flood"
		GameState.mansion_collapsed = true
		lines.append("던전 범람이 영지 전체를 잠식했습니다.")
	elif GameState.mercenary_discontent >= 75 and GameState.citizen_discontent >= 75:
		lines.append("용병과 영지민 불만이 동시에 높아 결합 위기 가능성이 큽니다.")

	return {
		"title": "불만과 위협",
		"lines": lines,
		"mercenary_discontent_delta": merc_delta,
		"citizen_discontent_delta": citizen_delta,
		"flood_delta": flood_delta,
	}


func _sign(value: int) -> String:
	return "+" if value >= 0 else ""

extends Node

signal month_processed(report)
signal advanced_to_new_month
signal game_finished(report)

var awaiting_report: bool = false


func end_current_month() -> Dictionary:
	if awaiting_report:
		return GameState.monthly_report

	var expedition_report: Dictionary = ExpeditionManager.resolve_monthly_expeditions()
	var building_report: Dictionary = BuildingManager.process_month()
	var economy_report: Dictionary = EconomyManager.process_month(expedition_report, building_report)
	var raid_report: Dictionary = RaidManager.process_month()
	var dissatisfaction_report: Dictionary = DissatisfactionManager.process_month(expedition_report, building_report, economy_report, raid_report)

	var report: Dictionary = {
		"title": "%d년차 %d월 월말 정산" % [GameState.get_year(), GameState.get_month_in_year()],
		"month": GameState.current_month,
		"sections": [
			expedition_report,
			building_report,
			economy_report,
			raid_report,
			dissatisfaction_report,
		],
		"warnings": _build_warnings(),
	}
	GameState.set_monthly_report(report)
	awaiting_report = true
	month_processed.emit(report)
	return report


func proceed_after_report() -> Dictionary:
	if not awaiting_report:
		return {"finished": false}
	if EndingManager.should_end_game():
		var final: Dictionary = EndingManager.build_final_report()
		awaiting_report = false
		game_finished.emit(final)
		return {"finished": true, "report": final}

	GameState.current_month += 1
	awaiting_report = false
	MercenaryManager.refresh_hire_candidates()
	GameState.add_recent_event("%d년차 %d월이 시작되었습니다." % [GameState.get_year(), GameState.get_month_in_year()])
	GameState.emit_changed()
	advanced_to_new_month.emit()
	return {"finished": false}


func _build_warnings() -> Array[String]:
	var warnings: Array[String] = []
	if GameState.get_remaining_months() <= 6 and GameState.debt > 0:
		warnings.append("빚 상환 기한이 6개월 이하로 남았습니다.")
	if GameState.major_raid_warning:
		warnings.append("큰 습격 징조가 있습니다. 다음 달 방어 배치가 중요합니다.")
	if GameState.mercenary_discontent >= 70:
		warnings.append("용병 불만이 반란 위험권입니다.")
	if GameState.citizen_discontent >= 70:
		warnings.append("영지민 불만이 민란 위험권입니다.")
	if GameState.dungeon_flood >= 70:
		warnings.append("던전 범람도가 위험권입니다.")
	if warnings.is_empty():
		warnings.append("치명적인 경고는 없습니다.")
	return warnings

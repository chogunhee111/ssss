extends Node


func process_month(expedition_report: Dictionary, building_report: Dictionary) -> Dictionary:
	var salary_total: int = 0
	for mercenary in GameState.get_living_mercenaries():
		salary_total += int(mercenary.get("salary", 0))

	var building_cost: int = 0
	for building in GameState.get_building_list():
		var cost: Dictionary = building.get("monthly_cost", {})
		building_cost += int(cost.get("gold", 0))

	var food_consumption: int = 10 + GameState.get_living_mercenaries().size() * 2
	var salary_paid: int = min(GameState.gold, salary_total)
	GameState.gold -= salary_paid
	var unpaid_salary: int = salary_total - salary_paid
	if unpaid_salary > 0:
		GameState.salary_arrears += unpaid_salary

	var building_paid: int = min(GameState.gold, building_cost)
	GameState.gold -= building_paid
	var unpaid_buildings: int = building_cost - building_paid

	var food_paid: int = min(GameState.food, food_consumption)
	GameState.food -= food_paid
	var food_shortage: int = food_consumption - food_paid

	var debt_payment: int = 0
	var scheduled_payment: int = 260
	if GameState.gold > 750 and GameState.debt > 0:
		debt_payment = min(scheduled_payment, GameState.debt, GameState.gold - 500)
		GameState.gold -= debt_payment
		GameState.debt -= debt_payment

	var merc_delta: int = 0
	var citizen_delta: int = 0
	if unpaid_salary > 0:
		merc_delta += 8
	if unpaid_buildings > 0:
		citizen_delta += 3
	if food_shortage > 0:
		citizen_delta += 7

	var lines: Array[String] = []
	lines.append("용병 급여: -%d골드%s" % [salary_paid, " (체납 %d)" % unpaid_salary if unpaid_salary > 0 else ""])
	lines.append("건물 유지비: -%d골드%s" % [building_paid, " (미지급 %d)" % unpaid_buildings if unpaid_buildings > 0 else ""])
	lines.append("식량 소비: -%d%s" % [food_paid, " (부족 %d)" % food_shortage if food_shortage > 0 else ""])
	if debt_payment > 0:
		lines.append("왕실 빚 상환: -%d골드" % debt_payment)
	else:
		lines.append("왕실 빚 상환: 이번 달 자동 상환 없음")

	return {
		"title": "수입과 지출",
		"lines": lines,
		"salary_total": salary_total,
		"salary_paid": salary_paid,
		"unpaid_salary": unpaid_salary,
		"building_cost": building_cost,
		"building_paid": building_paid,
		"unpaid_buildings": unpaid_buildings,
		"food_consumption": food_consumption,
		"food_shortage": food_shortage,
		"debt_payment": debt_payment,
		"mercenary_discontent_delta": merc_delta,
		"citizen_discontent_delta": citizen_delta,
	}


func repay_debt(amount: int) -> bool:
	var payment: int = min(amount, GameState.gold, GameState.debt)
	if payment <= 0:
		return false
	GameState.gold -= payment
	GameState.debt -= payment
	GameState.add_recent_event("왕실 빚 %d골드를 상환했습니다." % payment)
	GameState.emit_changed()
	return true

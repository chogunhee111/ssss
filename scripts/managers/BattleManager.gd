extends Node

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()


func resolve_expedition(expedition: Dictionary) -> Dictionary:
	var goal_id: String = String(expedition.get("goal", "explore"))
	var goal: Dictionary = ExpeditionManager.get_goal(goal_id)
	var members: Array = expedition.get("member_ids", [])
	var total_power := 0
	var member_summaries: Array[String] = []
	for member_id in members:
		var mercenary: Dictionary = GameState.get_mercenary(String(member_id))
		if mercenary.is_empty():
			continue
		var hp_ratio: float = float(mercenary.get("hp", 0)) / float(max(mercenary.get("max_hp", 100), 1))
		var morale_penalty: int = int(mercenary.get("discontent", 0)) / 8
		total_power += int(mercenary.get("power", 0) * hp_ratio) + int(mercenary.get("level", 1)) * 8 - morale_penalty
		member_summaries.append("%s Lv.%d" % [mercenary.get("name", ""), mercenary.get("level", 1)])

	var risk: int = int(goal.get("risk", 20))
	var success_margin: int = total_power - risk * 3 + rng.randi_range(-18, 18)
	var success: bool = success_margin >= -10
	var injury_count: int = 0
	var death_count: int = 0
	var injured_members: Array[String] = []
	var dead_members: Array[String] = []
	var gold_gain: int = int(goal.get("gold", 0))
	var xp_gain: int = int(goal.get("xp", 0))

	if success:
		gold_gain += max(success_margin, 0) * 2
	else:
		gold_gain = max(int(gold_gain * 0.45), 20)
		xp_gain = max(int(xp_gain * 0.55), 3)

	for member_id in members:
		var mercenary: Dictionary = GameState.get_mercenary(String(member_id))
		if mercenary.is_empty() or mercenary.get("status", "") == "dead":
			continue
		var injury_roll: int = rng.randi_range(1, 100)
		var injury_threshold: int = risk + (0 if success else 18)
		if injury_roll <= injury_threshold:
			var damage: int = rng.randi_range(10, 28) + int(risk / 6)
			mercenary["hp"] = max(int(mercenary.get("hp", 0)) - damage, 0)
			mercenary["status"] = "injured" if int(mercenary["hp"]) > 0 else "dead"
			if mercenary["status"] == "dead":
				death_count += 1
				dead_members.append(mercenary.get("name", ""))
			else:
				injury_count += 1
				injured_members.append(mercenary.get("name", ""))

		if mercenary.get("status", "") != "dead":
			mercenary["xp"] = int(mercenary.get("xp", 0)) + xp_gain
			if int(mercenary["xp"]) >= int(mercenary.get("level", 1)) * 20:
				mercenary["level"] = int(mercenary.get("level", 1)) + 1
				mercenary["xp"] = 0
				mercenary["power"] = int(mercenary.get("power", 0)) + 6
				mercenary["recent_events"].push_front("원정 경험으로 레벨이 올랐습니다.")

	return {
		"goal_id": goal_id,
		"goal_name": goal.get("name", goal_id),
		"success": success,
		"summary": "%s: %s" % [goal.get("name", goal_id), "목표 달성" if success else "부분 실패"],
		"members": member_summaries,
		"gold": gold_gain,
		"xp": xp_gain,
		"injury_count": injury_count,
		"death_count": death_count,
		"injured_members": injured_members,
		"dead_members": dead_members,
		"mercenary_discontent_delta": int(goal.get("merc_discontent", 0)) + (3 if not success else 0),
		"citizen_discontent_delta": int(goal.get("citizen_discontent", 0)),
		"flood_delta": int(goal.get("flood", 0)),
		"reputation_delta": int(goal.get("reputation", 0)),
		"fear_delta": int(goal.get("fear", 0)),
		"honor_delta": int(goal.get("honor", 0)),
		"final_progress_delta": int(goal.get("final_progress", 0)) if success else 0,
	}

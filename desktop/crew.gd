extends RefCounted

const ROLES = ["Manager", "Operator", "Turbineer", "AuxOp", "Electrician", "Maintenance"]
const OPERATING_ROLES = ["Operator", "Turbineer", "AuxOp"]
const SUPPORT_ROLES = ["Manager", "Electrician", "Maintenance"]
const LEVELS = ["Apprentice", "Senior", "Master"]
const WAGES = [20, 40, 65]
const BONUSES = [0.05, 0.10, 0.20]
const RESPONSE_MIN = [10.0, 5.0, 1.0]
const RESPONSE_MAX = [15.0, 10.0, 5.0]
const ACCURACY_MIN = [0.44, 0.66, 0.85]
const ACCURACY_MAX = [0.64, 0.86, 0.99]
const HIRE_PRICE = 250
const PROMOTION_PRICE = [100, 180]
const REQUIRED_SHIFTS = [3, 6]
const COURSE_SHIFTS = [1, 2]

var roster := {}

func hire(role: String) -> bool:
	if role not in ROLES or roster.has(role):
		return false
	roster[role] = {"rank": 0, "experience": 0,
		"training": 0, "adaptation": 0, "auto": false, "qualification": "PWR"}
	return true

func available(role: String) -> bool:
	return roster.has(role) and roster[role].training == 0

func autonomous(role: String) -> bool:
	return available(role) and roster[role].auto

func set_auto(role: String, enabled: bool):
	if available(role):
		roster[role].auto = enabled

func can_promote(role: String) -> bool:
	if not available(role):
		return false
	var member = roster[role]
	return member.rank < 2 and member.experience >= REQUIRED_SHIFTS[member.rank]

func promote(role: String):
	if can_promote(role):
		var member = roster[role]
		member.training = COURSE_SHIFTS[member.rank]

func adaptation_factor(role: String) -> float:
	return 1.0 - 0.1 * roster[role].adaptation

func assist(role: String) -> float:
	return BONUSES[roster[role].rank] * adaptation_factor(role) if available(role) and not autonomous(role) else 0.0

func proficiency(role: String) -> float:
	return (0.5 + 0.25 * roster[role].rank) * adaptation_factor(role) if available(role) else 0.0

func payroll() -> int:
	var total := 0
	for member in roster.values():
		total += WAGES[member.rank]
	return total

func full_auto(reactor_type := "PWR") -> bool:
	for role in ROLES:
		if not autonomous(role) or roster[role].get("qualification", "PWR") != reactor_type:
			return false
	return true

func manager_speed_bonus() -> float:
	return BONUSES[roster.Manager.rank] * adaptation_factor("Manager") if autonomous("Manager") else 0.0

func response_seconds(role: String, rng: RandomNumberGenerator) -> float:
	var rank = roster[role].rank
	var coordination = 0.0 if role == "Manager" else manager_speed_bonus()
	return rng.randf_range(RESPONSE_MIN[rank], RESPONSE_MAX[rank]) * (1.0 - coordination) / adaptation_factor(role)

func adjustment_accuracy(role: String, rng: RandomNumberGenerator) -> float:
	var rank = roster[role].rank
	return rng.randf_range(ACCURACY_MIN[rank], ACCURACY_MAX[rank]) * adaptation_factor(role)

func complete_shift(experience_gain := 1):
	for member in roster.values():
		if member.training > 0:
			member.training -= 1
			if member.training == 0:
				member.rank += 1
				member.experience = 0
		else:
			member.experience += experience_gain
			member.adaptation = maxi(0, member.adaptation - 1)

# Fleet code calls this after transferring a qualified employee to a matching slot.
func transfer_to(role: String, other) -> bool:
	if not available(role) or other.roster.has(role):
		return false
	var member = roster[role]
	roster.erase(role)
	member.adaptation = 3
	member.auto = false
	other.roster[role] = member
	return true

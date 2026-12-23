extends RefCounted

const Crew = preload("res://crew.gd")
const Infrastructure = preload("res://infrastructure.gd")
const Campaign = preload("res://first_campaign.gd")
const HZ = 60
const INTERVAL = Campaign.INTERVAL * HZ
const DURATION = 180 * HZ
enum Phase { READY, RUNNING, PAUSED, HANDOVER, TRIPPED, EMPTY }

var phase := Phase.READY
var shift := 1
var ticks := 0
var rods := 50
var flow := 60
var load := 45
var power := 50.0
var output := 45.0
var gross := 48.0
var pump_draw := 3.0
var heat := 48.0
var pressure := 50.0
var fault := false
var fuel := Campaign.CYCLE_BUDGET
# Legacy cohorts retained for save-file compatibility.
var batch_age := [0.0, 0.0, 0.0]
# Negative entries are empty positions; other entries are usage fractions.
var core_size := 3
var core_bundles := [0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0]
var fresh_storage_upgraded := false
var emergency_loans := []
var career_over := false
var outage_fee := 0.0
var fuel_retirements := 0
var fresh_bundles := 0
var spent_bundles := 0
var storage_expense := 0.0
var settled_upkeep := -1.0
var pending_reload_discount := 0.0
var active_reload_discount := 0.0
var station_infrastructure := [false,false,false,false,false,false]
var fleet_infrastructure := [false,false,false,false,false,false]
var reload_required := false
var outage := false
var reloaded := false
var sales := 0.0
var requested := 0.0
var accepted := 0.0
var tracking_score := 0.0
var tracking_time := 0.0
var target_cache_period := -1
var target_cache_conditions := []
var target_cache := {}
var reason := ""
var cash := float(Campaign.STARTING_CASH)
var sales_credited_live := true
const WARNING_LEVEL = 75.0
const TRIP_LEVEL = 95.0
var burned := 0.0
var bonus := 0
var manager_reward := 0.0
var planned_manager_rate := 0.0
var unlocked := false
var installed_this_stop := false
var efficient := false
var upgraded_rpv := false
var upgraded_steam := false
var upgraded_grid := false
# Model order is entry, efficiency, capacity. Legacy flags remain supported.
var equipment_models := [0, 0, 0, 0]
const MODEL_NAMES = ["Entry", "Efficiency", "Capacity"]
const MODEL_PRICES = [[100, 350, 450], [100, 350, 450], [75, 150, 300], [100, 350, 450]]
const MODEL_EFFECTS = [
	["88 capacity", "88 capacity, -8% fuel", "100 capacity"],
	["90 transfer", "90 transfer, less heat", "102 transfer, less heat"],
	["Standard output", "-20% fuel", "+5% generation"],
	["82 export", "82 export, half losses", "100 export"]
]
const MODEL_KEYS = ["upgraded_rpv", "upgraded_steam", "efficient", "upgraded_grid"]

func sync_equipment_flags() -> void:
	upgraded_rpv = equipment_models[0] == 2
	upgraded_steam = equipment_models[1] == 2
	efficient = equipment_models[2] == 1
	upgraded_grid = equipment_models[3] == 2

func installation_price(family: int, model: int) -> int:
	return roundi(MODEL_PRICES[family][model] * (0.9 if fleet_infrastructure[5] and family != 2 else 1.0))

const OUTAGE_BASE_FEE = 300.0
const FRESH_STORAGE_UPGRADE_PRICE = 800

func filled_bundles() -> int:
	return core_bundles.filter(func(age): return age >= 0.0).size()

func core_fraction() -> float:
	return float(filled_bundles()) / core_bundles.size()

func fuel_capacity() -> int:
	return 10 if fresh_storage_upgraded else Campaign.FRESH_BUNDLE_LIMIT

func refresh_core_fuel() -> void:
	var remaining := 0.0
	for age in core_bundles:
		if age >= 0.0:
			remaining += maxf(0.0, 1.0 - age)
	fuel = Campaign.CYCLE_BUDGET * remaining / core_bundles.size()
	reload_required = filled_bundles() == 0

func next_retirement_shifts() -> float:
	var minimum := 1.0
	if filled_bundles() == 0:
		return 0.0
	for age in core_bundles:
		if age >= 0:
			minimum = minf(minimum, 1.0 - age)
	var expected := 0.0
	for demand in profile():
		expected += (demand + 5) * Campaign.INTERVAL / 1000.0
	return minimum * Campaign.CYCLE_BUDGET * core_fraction() * (1.0 + burnup_bonus()) / (expected * burn_multiplier())

func burnup_bonus() -> float:
	var count = filled_bundles()
	if count == 0:
		return 0.0
	var middle = (core_size - 1) / 2.0
	var merit := 0.0
	for i in core_bundles.size():
		var age = core_bundles[i]
		if age >= 0.0:
			var distance = (absf(float(i / core_size) - middle) + absf(float(i % core_size) - middle)) / (2.0 * middle)
			merit += maxf(0.0, 1.0 - absf(age - distance))
	return clampf(0.05 * merit / count * core_fraction(), 0.0, 0.05)

func outage_discount() -> float:
	var result := 0.0
	for role in ["Manager", "Electrician", "Maintenance"]:
		if crew.available(role) and crew.roster[role].get("qualification", "PWR") == "PWR":
			result += [0.01, 0.02, 0.05][crew.roster[role].rank] * crew.adaptation_factor(role)
	return minf(0.15, result)

func pay_required(amount: float, required: bool) -> bool:
	if cash >= amount:
		cash -= amount
		return true
	if not required or emergency_loans.size() >= 3:
		return false
	emergency_loans.append(amount - cash)
	cash = 0.0
	return true

func can_upgrade_fresh_storage() -> bool:
	return at_report() and not career_over and not fresh_storage_upgraded and cash >= FRESH_STORAGE_UPGRADE_PRICE

func upgrade_fresh_storage() -> void:
	if can_upgrade_fresh_storage():
		cash -= FRESH_STORAGE_UPGRADE_PRICE
		fresh_storage_upgraded = true

func swap_bundles(first: int, second: int) -> void:
	if outage and first >= 0 and second >= 0 and first < core_bundles.size() and second < core_bundles.size():
		var previous = core_bundles[first]
		core_bundles[first] = core_bundles[second]
		core_bundles[second] = previous

func install_bundle(index: int) -> bool:
	if not outage or index < 0 or index >= core_bundles.size() or fresh_bundles <= 0:
		return false
	fresh_bundles -= 1
	if core_bundles[index] >= 0:
		spent_bundles += 1
	core_bundles[index] = 0.0
	reloaded = true
	refresh_core_fuel()
	return true

func advance_core(used: float) -> void:
	var count = filled_bundles()
	if count == 0:
		return
	var increase = used / Campaign.CYCLE_BUDGET / core_fraction() / (1.0 + burnup_bonus())
	for i in core_bundles.size():
		if core_bundles[i] >= 0:
			core_bundles[i] += increase
			if core_bundles[i] >= 1.0:
				core_bundles[i] = -1.0
				spent_bundles += 1
				fuel_retirements += 1
	refresh_core_fuel()

func infrastructure_price(index: int, fleet: bool) -> int:
	return (Infrastructure.FLEET_PRICES if fleet else Infrastructure.PLANT_PRICES)[index]

func can_buy_infrastructure(index: int, fleet: bool) -> bool:
	return at_report() and index >= 0 and index < 6 and not (fleet_infrastructure if fleet else station_infrastructure)[index] and cash >= infrastructure_price(index, fleet)

func buy_infrastructure(index: int, fleet: bool) -> void:
	if can_buy_infrastructure(index, fleet):
		cash -= infrastructure_price(index, fleet)
		var owned = fleet_infrastructure if fleet else station_infrastructure
		owned[index] = true

func hire_price() -> int:
	return roundi(Crew.HIRE_PRICE * (0.8 if fleet_infrastructure[2] else 1.0))

func training_price(rank: int) -> int:
	return roundi(Crew.PROMOTION_PRICE[rank] * (0.8 if fleet_infrastructure[2] else 1.0))

func can_install_model(family: int, model: int) -> bool:
	if family < 0 or family >= MODEL_KEYS.size() or model < 0 or model >= MODEL_NAMES.size():
		return false
	if equipment_models[family] == model or cash < installation_price(family, model):
		return false
	if family == 2:
		return phase == Phase.HANDOVER and unlocked and not installed_this_stop
	return at_report() and outage

func install_model(family: int, model: int) -> void:
	if not can_install_model(family, model):
		return
	cash -= installation_price(family, model)
	equipment_models[family] = model
	sync_equipment_flags()
	if family == 2:
		installed_this_stop = true
var starting_state := {}
var training := false
var cooling := false
var crew = Crew.new()
var wages := 0
var outage_wages := 0
var dispatch_target := 45
var repair_ticks := 0
var fault_ticks := 0
var crew_orders := {}
var crew_grid_target := -1
var crew_rng := RandomNumberGenerator.new()

# Events remain in the shift state so pauses and saved games preserve progress.
const CHALLENGE_TYPES = ["timing", "pattern", "diagnosis", "pump repair", "grid resync", "crew priorities", "dispatch forecast", "circuit routing", "valve sequence", "parts inspection"]
const CHALLENGE_ROLES = ["Operator", "Turbineer", "Electrician", "Maintenance", "Electrician", "Manager", "Manager", "Electrician", "Maintenance", "Maintenance"]
const PERSISTENT_CHALLENGES = [3, 4, 7, 8]
const CHALLENGE_DURATION = 20 * HZ
var event_schedule := []
var challenges := []
var challenge_results := []
var challenge_effects := []
var coordination_ticks := 0
var inspection_saved := false
var review_state := "none"
var review_countdown := -1.0
var review_reward := 0.0

func spawn_challenge(kind: int) -> void:
	if kind < 0 or kind >= CHALLENGE_TYPES.size():
		return
	for event in challenges:
		if event.kind == kind and kind in PERSISTENT_CHALLENGES:
			return
	challenges.append({"kind": kind, "age": 0, "step": 0, "response_due": -1, "dial": 30.0, "held": 0, "engaged": false, "answer": (shift + ticks) % 3})
	if kind == 3:
		fault = true

func resolve_challenge(index: int, outcome: String) -> void:
	if index < 0 or index >= challenges.size() or outcome not in ["Perfect", "Successful", "Failed"]:
		return
	var event = challenges[index]
	if event.kind in PERSISTENT_CHALLENGES and outcome == "Failed":
		event.response_due = -1
		event.held = 0
		event.step = 0
		event.last_failure = event.age
		return
	if event.kind == 3 and fault and repair_ticks == 0:
		start_repair()
	challenge_results.append({"kind": event.kind, "outcome": outcome, "tick": ticks})
	if event.kind in [5, 6] and outcome != "Failed":
		coordination_ticks = 20 * HZ
	if event.kind == 9 and outcome != "Failed":
		inspection_saved = true
	if event.kind <= 2 and outcome != "Successful":
		challenge_effects.append({"remaining": 15 * HZ, "factor": 0.03 if outcome == "Perfect" else (-0.025 if event.kind == 2 and station_infrastructure[1] else -0.05)})
	challenges.remove_at(index)

func challenge_action(index: int, choice: int) -> void:
	if phase != Phase.RUNNING or index < 0 or index >= challenges.size():
		return
	var event = challenges[index]
	match event.kind:
		0:
			var position = event.age % (2 * HZ)
			var distance = absi(position - HZ)
			resolve_challenge(index, "Perfect" if distance <= 8 else ("Successful" if distance <= 25 else "Failed"))
		1:
			var pattern = [0, 2, 1]
			if choice != pattern[event.step]:
				resolve_challenge(index, "Failed")
			else:
				event.step += 1
				if event.step == pattern.size():
					resolve_challenge(index, "Perfect" if event.age < 8 * HZ else "Successful")
		2:
			resolve_challenge(index, "Perfect" if choice == 1 and event.age < 8 * HZ else ("Successful" if choice == 1 else "Failed"))
		3:
			resolve_challenge(index, "Successful" if choice == 1 else "Failed")
		4:
			adjust_balance(index, -5 if choice == 0 else (5 if choice == 2 else 0))
		5, 8:
			var sequence = [2, 0, 1] if event.kind == 5 else [0, 2, 1]
			if choice != sequence[event.step]:
				resolve_challenge(index, "Failed")
			else:
				event.step += 1
				if event.step == sequence.size():
					resolve_challenge(index, "Successful")
		6:
			var current = profile()[period()]
			var next = profile()[mini(period() + 1, profile().size() - 1)]
			var answer = 0 if next < current else (2 if next > current else 1)
			resolve_challenge(index, "Successful" if choice == answer else "Failed")
		7, 9:
			resolve_challenge(index, "Successful" if choice == event.get("answer", 0) else "Failed")

func challenge_window(kind: int) -> int:
	var role = CHALLENGE_ROLES[kind]
	var extension = 0.0
	if crew.available(role) and not crew.autonomous(role):
		extension = [0.02,0.05,0.10][crew.roster[role].rank] * crew.adaptation_factor(role)
	return roundi(CHALLENGE_DURATION * (1.0 + extension))

func balance_width() -> float:
	return 8.0 + 100.0 * crew.assist("Electrician")

func adjust_balance(index: int, delta: float) -> void:
	if phase != Phase.RUNNING or index < 0 or index >= challenges.size():
		return
	var event = challenges[index]
	if event.kind == 4:
		event.engaged = true
		event.dial = clampf(event.dial + delta, 0, 100)

func make_event_schedule():
	event_schedule.clear()
	var count = crew_rng.randi_range(1,2) if shift < 7 else 3
	var pool = [2, 3, 4, 5, 9] if shift < 7 else [2, 3, 4, 5, 6, 7, 8, 9]
	var start = crew_rng.randi_range(0, pool.size() - 1)
	for slot in range(count):
		var second = crew_rng.randi_range(25,65) if slot == 0 else (crew_rng.randi_range(75,135) if slot == 1 else crew_rng.randi_range(80,140))
		event_schedule.append({"tick": second * HZ, "kind": pool[(start + slot) % pool.size()]})

func update_challenges() -> void:
	if not training:
		for scheduled in event_schedule:
			if ticks == scheduled.tick:
				spawn_challenge(scheduled.kind)
	for index in range(challenges.size() - 1, -1, -1):
		var event = challenges[index]
		event.age += 1
		if event.kind == 4 and event.get("engaged", false):
			event.dial = clampf(event.dial + sin(event.age / float(HZ) * 2.0) * 0.16, 0, 100)
			event.held = event.held + 1 if absf(event.dial - 50.0) <= balance_width() else 0
			if event.held >= 3 * HZ:
				resolve_challenge(index, "Successful")
				continue
		var role = CHALLENGE_ROLES[event.kind]
		if crew.autonomous(role):
			if event.get("response_due", -1) < 0:
				event.response_due = event.age + response_ticks(role) - 1
			if event.age >= event.response_due:
				var rank = crew.roster[role].rank
				var roll = (shift * 17 + event.kind * 31 + int(ticks / HZ)) % 10
				resolve_challenge(index, "Successful" if roll < [5, 7, 9][rank] * crew.adaptation_factor(role) else "Failed")
				continue
		else:
			event.response_due = -1
		if event.kind not in PERSISTENT_CHALLENGES and event.age >= challenge_window(event.kind):
			resolve_challenge(index, "Failed")

func response_ticks(role: String) -> int:
	return maxi(1, roundi(crew.response_seconds(role, crew_rng) * HZ * (0.9 if coordination_ticks > 0 else 1.0)))

func autonomous_fuel_required() -> float:
	var expected := 0.0
	for i in range(period(), profile().size()):
		var remaining_ticks = mini(INTERVAL, (i+1)*INTERVAL-ticks)
		var setting = mini(100, profile()[i] + 5)
		expected += minf(setting,thermal_capacity()) * remaining_ticks / HZ / 1000.0
	return expected * burn_multiplier()

func grid_fault() -> bool:
	return challenges.any(func(event): return event.kind == 4)

func alert_level() -> int:
	if phase not in [Phase.RUNNING, Phase.PAUSED] or outage:
		return 0
	if fault or challenges.any(func(event): return event.kind in [3,4,7,8]):
		return 2
	if maxf(heat, pressure) >= WARNING_LEVEL:
		return 1
	return 0

func cooling_factor() -> float:
	if training:
		return 1.0
	var previous = profile()[maxi(0, period() - 1)]
	var wave = ((period() + shift * 3) % 4) * 0.06
	return clampf(1.05 - previous * 0.002 - wave, 0.68, 1.0)

func steam_factor() -> float:
	if training:
		return 1.0
	var wave = ((period() + shift * 2) % 4) * 0.07
	return clampf(1.0 - target() * 0.0015 - wave, 0.68, 1.0)

func operating_target_conditions() -> Array:
	var kinds := []
	for event in challenges:
		kinds.append(event.kind)
	var factors := []
	for effect in challenge_effects:
		factors.append(effect.factor)
	return [target(), cooling_factor(), steam_factor(), floori(heat / 10.0), thermal_capacity(), steam_capacity(), export_capacity(), core_fraction(), equipment_models.duplicate(), upgraded_steam, station_infrastructure.duplicate(), crew.assist("AuxOp"), crew.assist("Electrician"), fault, kinds, factors]

func operating_targets() -> Dictionary:
	var conditions = operating_target_conditions() if phase == Phase.READY else []
	if target_cache_period != period() or target_cache.is_empty() or (phase == Phase.READY and conditions != target_cache_conditions):
		target_cache_period = period()
		target_cache_conditions = conditions
		target_cache = perfect_operating_settings()
	return target_cache

func perfect_operating_settings() -> Dictionary:
	# Evaluate settled behavior, rather than a transient simulation tick.
	var demand := float(target())
	var best := {"rods": 0, "flow": 0, "load": 0, "power": INF, "output": -1.0, "distance": INF}
	var cooling_assist = crew.assist("AuxOp")
	var electric_assist = crew.assist("Electrician")
	var factor := 1.0
	for effect in challenge_effects:
		factor += effect.factor
	var grid_factor = (0.9 if station_infrastructure[1] else 0.8) if grid_fault() else 1.0
	var route_factor = 0.8 if challenges.any(func(event): return event.kind == 7) else 1.0
	var valve_fault = challenges.any(func(event): return event.kind == 8)
	for r in range(0, 101, 5):
		var power = minf(r, thermal_capacity() * core_fraction())
		for f in range(0, 101, 5):
			var flow = maxi(0, f - ((30 if station_infrastructure[5] else 45) if fault else 0))
			flow = roundi(flow * (0.8 if valve_fault else 1.0) * cooling_factor())
			if flow < mini(roundi((100 - ((30 if station_infrastructure[5] else 45) if fault else 0)) * cooling_factor() * (0.8 if valve_fault else 1.0)), maxi(0, floori(heat / 10.0) * 10 - 30)):
				continue
			var draw = flow * 0.05 * (1.0 - cooling_assist)
			for l in range(0, 101, 5):
				if demand == 0 and l != 0:
					continue
				var excess = maxf(power - flow, 0)
				var unused = maxf(power - power * l / 100.0, 0)
				var heat_goal = 20 + power * (0.46 if upgraded_steam or equipment_models[1] == 1 else 0.54) + excess * 0.55 * (1.0 - cooling_assist) + unused * 0.15
				var pressure_goal = 17 + heat_goal * 0.63 + unused * 0.25
				if maxf(heat_goal, pressure_goal) >= TRIP_LEVEL:
					continue
				var generation = minf(steam_capacity(), minf(power, flow + 20)) * steam_factor() * l / 100.0
				if equipment_models[2] == 2:
					generation *= 1.05
				var output = maxf(0.0, minf(export_capacity(), generation - minf(draw, generation) - generation * (0.01 if equipment_models[3] == 1 else 0.02) * (1.0 - electric_assist)))
				output = minf(export_capacity(), maxf(0.0, output * factor)) * grid_factor * route_factor
				output = minf(thermal_capacity() * core_fraction(), output)
				if output > demand + 0.0001:
					continue
				var distance = absi(r - rods) + absi(f - self.flow) + absi(l - load)
				if output > best.output + 0.0001 or (is_equal_approx(output, best.output) and (power < best.power or (is_equal_approx(power, best.power) and (f < best.flow or (f == best.flow and distance < best.distance))))):
					best = {"rods": r, "flow": f, "load": l, "power": power, "output": output, "distance": distance}
	return best

func automation_blocker() -> String:
	if not crew.full_auto():
		return "Fill all six roles with qualified, available autonomous staff."
	if outage or phase not in [Phase.READY,Phase.RUNNING,Phase.PAUSED]:
		return "Plant must be online."
	if fuel <= 0 or fuel + 0.1 < autonomous_fuel_required():
		return "Insufficient fuel for unattended operation."
	if fault and not crew.autonomous("Maintenance"):
		return "Resolve the pump fault."
	return ""

func fully_automated() -> bool:
	return automation_blocker().is_empty()


const CONTROL_ROLES = {"rods": "Operator", "flow": "AuxOp", "load": "Turbineer"}

func hire(role: String):
	if at_report() and cash >= hire_price() and crew.hire(role):
		cash -= hire_price()

func promote(role: String):
	if at_report() and crew.can_promote(role):
		var price = training_price(crew.roster[role].rank)
		if cash >= price:
			cash -= price
			crew.promote(role)

func set_role_auto(role: String, enabled: bool):
	if training or not crew.available(role):
		return
	if enabled and phase not in [Phase.READY, Phase.HANDOVER, Phase.TRIPPED, Phase.EMPTY]:
		return
	crew.set_auto(role, enabled)
	crew_orders.erase(role)
	for event in challenges:
		if CHALLENGE_ROLES[event.kind] == role:
			event.response_due = -1

func delegated(key: String) -> bool:
	return not training and crew.autonomous(CONTROL_ROLES[key])

func start_repair():
	if fault and repair_ticks == 0:
		var staff_bonus = 0.5 * crew.proficiency("Maintenance") if crew.autonomous("Maintenance") else crew.assist("Maintenance")
		repair_ticks = maxi(1, roundi(3.0 * HZ * (1.0 - staff_bonus) * (0.75 if station_infrastructure[3] else 1.0)))

func update_crew():
	if training:
		return
	var demand = target()
	if demand != crew_grid_target:
		crew_grid_target = demand
		if not crew.available("Manager") or crew.autonomous("Manager"):
			dispatch_target = demand
	var desired = demand
	for role in Crew.ROLES:
		if role in ["Manager", "Electrician"] or not crew.autonomous(role):
			crew_orders.erase(role)
			continue
		var command_target = int(operating_targets()[{"Operator":"rods", "Turbineer":"load", "AuxOp":"flow"}[role]]) if role in Crew.OPERATING_ROLES else desired
		if role == "Maintenance":
			var event_active = challenges.any(func(event): return event.kind == 3)
			if event_active or not fault or repair_ticks > 0:
				crew_orders.erase(role)
				continue
			command_target = 1
		var order = crew_orders.get(role, {})
		if order.is_empty():
			order = {"target": command_target, "due": ticks + response_ticks(role)}
			crew_orders[role] = order
		elif order.target != command_target:
			order.target = command_target
			if order.due < 0:
				order.due = ticks + response_ticks(role)
		if role == "Maintenance":
			if order.due >= 0 and ticks >= order.due:
				order.due = -1
				start_repair()
			continue
		var key = {"Operator": "rods", "Turbineer": "load", "AuxOp": "flow"}[role]
		var goal = order.target
		var current = int(get(key))
		if order.due < 0 and current != goal:
			order.due = ticks + response_ticks(role)
		if order.due < 0 or ticks < order.due:
			continue
		order.due = -1
		var step = maxi(1, roundi(abs(goal - current) * crew.adjustment_accuracy(role, crew_rng) * [0.35, 0.55, 0.8][crew.roster[role].rank]))
		set(key, int(move_toward(current, goal, step)))
		if int(get(key)) != goal:
			order.due = ticks + response_ticks(role)


func _init():
	remember_plant()

func remember_plant():
	for key in ["rods","flow","load","power","output","gross","pump_draw","heat","pressure","fault"]:
		starting_state[key] = get(key)

func start_training():
	target_cache_period = -1
	target_cache.clear()
	training = true
	rods = 0
	load = 0
	power = 0
	output = 0
	gross = 0
	pump_draw = 0
	heat = 20
	pressure = 30
	phase = Phase.RUNNING

func period() -> int:
	return mini(ticks / INTERVAL, Campaign.PROFILE.size() - 1)

func profile() -> Array:
	return Campaign.EXPANSION_PROFILE if shift >= 7 else Campaign.PROFILE

func thermal_capacity() -> float:
	return 100.0 if upgraded_rpv else 88.0

func steam_capacity() -> float:
	return 102.0 if upgraded_steam else 90.0

func export_capacity() -> float:
	return 100.0 if upgraded_grid else 82.0

func equipment_owned(key: String) -> bool:
	return bool(get(key))

func can_install_equipment(key: String) -> bool:
	return at_report() and outage and key in MODEL_KEYS and not equipment_owned(key) and cash >= installation_price(MODEL_KEYS.find(key),2)

func install_equipment(key: String) -> void:
	if key not in ["upgraded_rpv", "upgraded_steam", "upgraded_grid"]:
		return
	if can_install_equipment(key):
		install_model(MODEL_KEYS.find(key), 2)

func target() -> int:
	if training:
		return 0 if cooling else 45
	return profile()[period()]

func actual_flow() -> int:
	var available = maxi(0, flow - ((30 if station_infrastructure[5] else 45) if fault else 0))
	return roundi(available * (0.8 if challenges.any(func(event): return event.kind == 8) else 1.0) * cooling_factor())

func coverage() -> float:
	return 100.0 * tracking_score / tracking_time if tracking_time > 0 else (100.0 * accepted / requested if requested > 0 else 0.0)

func at_report() -> bool:
	return not training and phase in [Phase.HANDOVER, Phase.TRIPPED, Phase.EMPTY]

func upkeep() -> float:
	return settled_upkeep if settled_upkeep >= 0 else upkeep_before_reload_discount()

func upkeep_before_reload_discount() -> float:
	return Campaign.UPKEEP * float(ticks) / DURATION * (0.9 if station_infrastructure[0] else 1.0) * (0.98 if inspection_saved else 1.0)

func profit() -> float:
	return sales + bonus + manager_reward + review_reward - upkeep() - storage_expense - wages - outage_wages - (outage_fee if outage else 0.0)

func burn_multiplier() -> float:
	return (0.8 if efficient else 1.0) * (0.92 if equipment_models[0] == 1 else 1.0) * (1.0 - crew.assist("Turbineer"))

func estimated_shifts() -> float:
	# Forecast consumption at the suggested rod settings for this contract.
	var expected := 0.0
	for demand in profile():
		expected += (demand + 5) * Campaign.INTERVAL / 1000.0
	return fuel * (1.0 + burnup_bonus()) / (expected * burn_multiplier())

func settle(result: Phase) -> void:
	if phase != Phase.RUNNING:
		return
	phase = result
	if phase == Phase.HANDOVER and not training:
		review_state = "pending"
		review_countdown = float(response_ticks("Manager")) / HZ if crew.autonomous("Manager") else -1.0
	if training:
		return
	if phase == Phase.HANDOVER and coverage() >= 90.0:
		bonus = Campaign.BONUS
	wages = crew.payroll()
	settled_upkeep = upkeep()
	storage_expense = 0.0 if fleet_infrastructure[1] else spent_bundles * Campaign.SPENT_STORAGE_PRICE * (0.5 if station_infrastructure[4] else 1.0)
	manager_reward = maxf(0.0, profit()) * planned_manager_rate
	cash += bonus + manager_reward - upkeep() - wages - storage_expense
	if not emergency_loans.is_empty():
		var due := 0.0
		for loan in emergency_loans:
			due += loan
		if cash < due:
			career_over = true
		else:
			cash -= due
			emergency_loans.clear()
	if phase == Phase.HANDOVER:
		crew.complete_shift(2 if station_infrastructure[2] else 1)
	if phase == Phase.HANDOVER and profit() > 0:
		unlocked = true

func complete_review(correct: bool) -> void:
	if phase != Phase.HANDOVER or review_state != "pending":
		return
	review_state = "complete" if correct else "failed"
	review_countdown = -1.0
	if correct:
		review_reward = 10.0
		cash += review_reward

func advance_review(delta: float) -> bool:
	if phase != Phase.HANDOVER or review_state != "pending" or review_countdown < 0 or not crew.autonomous("Manager"):
		return false
	review_countdown = maxf(0.0, review_countdown - delta)
	if review_countdown == 0:
		var rank = crew.roster.Manager.rank
		complete_review(crew_rng.randf() < [0.5, 0.7, 0.9][rank] * crew.adaptation_factor("Manager"))
		return true
	return false

func fuel_bundle_price() -> int:
	var price = Campaign.EMERGENCY_PRICE if outage and not fleet_infrastructure[3] else Campaign.RELOAD_PRICE
	return roundi(price * (0.5 if fleet_infrastructure[0] else 1.0))

func can_order() -> bool:
	return at_report() and not career_over and fresh_bundles < fuel_capacity() and (cash >= fuel_bundle_price() or (outage and reload_required and fresh_bundles == 0 and emergency_loans.size() < 3))

func order_fuel() -> void:
	if can_order() and pay_required(fuel_bundle_price(), outage and reload_required and fresh_bundles == 0):
		fresh_bundles += 1

func open_outage() -> void:
	if not at_report() or outage or career_over:
		return
	var fee = OUTAGE_BASE_FEE * (1.0 - outage_discount())
	var payroll = crew.payroll()
	if not pay_required(fee + payroll, reload_required):
		return
	outage_fee = fee
	outage_wages = payroll
	outage = true
	shift += 1
	for member in crew.roster.values():
		if member.training > 0:
			member.training -= 1
			if member.training == 0:
				member.rank += 1
				member.experience = 0
	if phase == Phase.HANDOVER:
		remember_plant()
	rods = 0
	load = 0
	power = 0
	output = 0
	gross = 0
	pump_draw = 0
	heat = 20
	pressure = 30
	fault = false

func can_refuel() -> bool:
	return outage and (fresh_bundles > 0 or can_order())

func refuel() -> void:
	if not can_refuel():
		return
	if fresh_bundles == 0:
		order_fuel()
	if fresh_bundles == 0:
		return
	var index = core_bundles.find(-1.0)
	if index < 0:
		index = core_bundles.find(core_bundles.max())
	install_bundle(index)

func adjust_dispatch(value: int) -> void:
	if not training and phase in [Phase.READY,Phase.RUNNING] and not crew.autonomous("Manager"):
		dispatch_target = clampi(value,0,100)
		crew_grid_target = target()

func adjust(key: String, value: int) -> void:
	if phase not in [Phase.READY, Phase.RUNNING] or delegated(key):
		return
	set(key, clampi(value,0,100))

func toggle() -> void:
	if at_report():
		if career_over or reload_required:
			return
		if outage:
			for key in starting_state:
				set(key, starting_state[key])
			shift += 1
			outage = false
			reloaded = false
			reason = ""
		elif phase != Phase.HANDOVER:
			for key in starting_state:
				set(key, starting_state[key])
			reason = ""
		else:
			shift += 1
			remember_plant()
		installed_this_stop = false
		ticks = 0
		target_cache_period = -1
		target_cache.clear()
		fuel_retirements = 0
		sales = 0
		burned = 0
		bonus = 0
		manager_reward = 0.0
		review_reward = 0.0
		review_state = "none"
		review_countdown = -1.0
		coordination_ticks = 0
		inspection_saved = false
		planned_manager_rate = 0.0
		wages = 0
		storage_expense = 0
		settled_upkeep = -1
		outage_wages = 0
		outage_fee = 0.0
		repair_ticks = 0
		fault_ticks = 0
		dispatch_target = profile()[0]
		crew_orders.clear()
		crew_grid_target = -1
		challenges = challenges.filter(func(event): return event.kind in PERSISTENT_CHALLENGES)
		for event in challenges:
			event.response_due = -1
			event.held = 0
			event.engaged = false
			if event.kind == 3:
				fault = true
		challenge_results.clear()
		challenge_effects.clear()
		requested = 0
		accepted = 0
		tracking_score = 0
		tracking_time = 0
		phase = Phase.READY
	elif phase in [Phase.READY, Phase.PAUSED]:
		if phase == Phase.READY:
			make_event_schedule()
			planned_manager_rate = [0.01, 0.02, 0.05][crew.roster.Manager.rank] if crew.available("Manager") and not crew.autonomous("Manager") else 0.0
		reason = ""
		phase = Phase.RUNNING
	elif phase == Phase.RUNNING:
		phase = Phase.PAUSED

func trip(cause: String, result := Phase.TRIPPED) -> void:
	if phase != Phase.RUNNING:
		return
	settle(result)
	reason = cause
	rods = 0
	load = 0
	output = 0
	gross = 0
	pump_draw = 0

func tick() -> void:
	if phase != Phase.RUNNING:
		return
	# Fictional game units. All rates use a fixed 60 Hz simulation clock.
	if coordination_ticks > 0:
		coordination_ticks -= 1
	update_crew()
	if phase != Phase.RUNNING:
		return
	update_challenges()
	if fault:
		fault_ticks += 1
		if repair_ticks > 0:
			repair_ticks -= 1
			if repair_ticks == 0:
				fault = false
				for index in range(challenges.size()-1,-1,-1):
					if challenges[index].kind == 3:
						resolve_challenge(index, "Successful")
				fault = false
				fault_ticks = 0
	var supply := actual_flow()
	power += (minf(rods, thermal_capacity() * core_fraction()) - power) / (3.0 * HZ * (1.0 - crew.assist("Operator")))
	var excess := maxf(power - supply, 0)
	var unused := maxf(power - power * load / 100.0, 0)
	var draw := supply * 0.05 * (1.0 - crew.assist("AuxOp"))
	var generation := minf(steam_capacity(), minf(power, supply + 20)) * steam_factor() * load / 100.0
	if equipment_models[2] == 2:
		generation *= 1.05
	gross += (generation - gross) / (1.5 * HZ)
	pump_draw = minf(draw, gross)
	var loss := gross * (0.01 if equipment_models[3] == 1 else 0.02) * (1.0 - crew.assist("Electrician"))
	output = maxf(0, minf(export_capacity(), gross - pump_draw - loss))
	var challenge_factor := 1.0
	for index in range(challenge_effects.size() - 1, -1, -1):
		var effect = challenge_effects[index]
		challenge_factor += effect.factor
		effect.remaining -= 1
		if effect.remaining <= 0:
			challenge_effects.remove_at(index)
	output = minf(export_capacity(), maxf(0.0, output * challenge_factor))
	if grid_fault():
		output *= 0.9 if station_infrastructure[1] else 0.8
	if challenges.any(func(event): return event.kind == 7):
		output *= 0.8
	var heat_goal := 20 + power * (0.46 if upgraded_steam or equipment_models[1] == 1 else 0.54) + excess * 0.55 * (1.0 - crew.assist("AuxOp")) + unused * 0.15
	heat += (heat_goal - heat) / (6.0 * HZ)
	pressure += (17 + heat * 0.63 + unused * 0.25 - pressure) / (4.0 * HZ)
	output = minf(output, thermal_capacity() * core_fraction())
	var delivered := minf(output, target()) / HZ
	accepted += delivered
	requested += float(target()) / HZ
	var accuracy = clampf(1.0 - absf(output - target()) / 100.0, 0.0, 1.0)
	tracking_score += accuracy / HZ
	tracking_time += 1.0 / HZ
	var sale = 6.0 * accuracy / HZ * (1.05 if fleet_infrastructure[4] else 1.0)
	sales += sale
	if not training:
		cash += sale
	var used := power * burn_multiplier() / (1000.0 * HZ)
	if training:
		fuel = maxf(0.0, fuel - used)
	else:
		advance_core(used)
	burned += used
	ticks += 1
	if maxf(heat, pressure) >= TRIP_LEVEL:
		trip("High core heat" if heat >= TRIP_LEVEL else "High pressure")
	elif fuel <= 0:
		reload_required = true
		if ticks >= DURATION - 1:
			settle(Phase.HANDOVER)
		else:
			trip("Refuelling due", Phase.EMPTY)
	elif training:
		if output >= 44:
			cooling = true
		if cooling and rods == 0 and load == 0 and power < 1 and heat < 32:
			phase = Phase.HANDOVER
	elif ticks == DURATION:
		reload_required = filled_bundles() == 0
		settle(Phase.HANDOVER)

const SAVE_PATH = "user://coastal-station-v1.save"
const FREE_PLAY_SAVE_PATH = "user://free-play-v1.save"
const MODES = ["campaign", "free-play"]
const SCENARIOS = ["starter", "established", "fleet", "medium", "large"]
var mode := "campaign"
var scenario := "starter"
var station_name := Campaign.TITLE

static func mode_save_path(game_mode: String) -> String:
	return FREE_PLAY_SAVE_PATH if game_mode == "free-play" else SAVE_PATH

func rename_station(value: String) -> void:
	var cleaned = value.strip_edges().replace("\n"," ").replace("\r"," ")
	station_name = Campaign.TITLE if cleaned.is_empty() else cleaned.left(28)

func setup_new(game_mode: String, start: String, name: String) -> bool:
	if game_mode not in MODES or start not in SCENARIOS or start == "fleet":
		return false
	if game_mode == "campaign" and start != "starter":
		return false
	mode = game_mode
	scenario = start
	rename_station(name)
	if start in ["medium", "large"]:
		core_size = 4 if start == "medium" else 5
		core_bundles = []
		for i in core_size * core_size:
			core_bundles.append(0.0)
	if start == "established":
		# Provisional free-play starting assets; operating rules remain shared.
		cash = 1500
		fuel = Campaign.CYCLE_BUDGET
		shift = 7
		unlocked = true
		efficient = true
		upgraded_rpv = true
		equipment_models = [2, 0, 1, 0]
		for role in Crew.ROLES:
			crew.hire(role)
		crew.roster["Manager"].rank = 1
		crew.roster["Operator"].rank = 1
	remember_plant()
	dispatch_target = target()
	return true

const SAVE_FIELDS = [
	"mode","scenario","station_name","phase","shift","ticks","rods","flow","load","power","output","gross","pump_draw","heat","pressure","fault",
	"fuel","batch_age","core_size","core_bundles","fresh_storage_upgraded","emergency_loans","career_over","outage_fee","fuel_retirements","fresh_bundles","spent_bundles","storage_expense","settled_upkeep","pending_reload_discount","active_reload_discount","station_infrastructure","fleet_infrastructure","reload_required","outage","reloaded",
	"sales","sales_credited_live","requested","accepted","tracking_score","tracking_time","reason","cash","burned","bonus","manager_reward","planned_manager_rate","unlocked","installed_this_stop",
	"efficient","upgraded_rpv","upgraded_steam","upgraded_grid","equipment_models","starting_state",
	"target_cache_period","target_cache","wages","outage_wages","dispatch_target","repair_ticks","fault_ticks","crew_orders","crew_grid_target","event_schedule","challenges","challenge_results","challenge_effects","coordination_ticks","inspection_saved","review_state","review_countdown","review_reward"
]

const SAVE_HISTORY_LIMIT = 5

static func valid_snapshot(snapshot: Variant) -> bool:
	if not snapshot is Dictionary or not snapshot.get("crew") is Dictionary:
		return false
	# Legacy saves may omit fields, but stored values must match the model's types.
	var defaults = new()
	for key in SAVE_FIELDS:
		if not snapshot.has(key):
			continue
		var expected = typeof(defaults.get(key))
		var actual = typeof(snapshot[key])
		if actual != expected and not (expected == TYPE_FLOAT and actual == TYPE_INT):
			return false
	if snapshot.get("phase",Phase.READY) not in [Phase.READY,Phase.RUNNING,Phase.PAUSED,Phase.HANDOVER,Phase.TRIPPED,Phase.EMPTY]:
		return false
	if snapshot.get("shift",1) < 1 or snapshot.get("ticks",0) < 0:
		return false
	if not is_finite(float(snapshot.get("cash",0))):
		return false
	if snapshot.has("mode") and snapshot.mode not in MODES:
		return false
	if snapshot.has("crew_rng_state") and not snapshot.crew_rng_state is int:
		return false
	for member in snapshot.crew.values():
		if not member is Dictionary or not member.get("rank") is int or member.rank not in [0,1,2]:
			return false
		for field in ["experience","training","adaptation"]:
			if not member.get(field) is int or member[field] < 0:
				return false
		if not member.get("auto") is bool:
			return false
	for key in ["station_infrastructure","fleet_infrastructure"]:
		if snapshot.has(key):
			if snapshot[key].size() != 6:
				return false
			for owned in snapshot[key]:
				if not owned is bool:
					return false
	if snapshot.has("batch_age") and snapshot.batch_age.size() != 3:
		return false
	if snapshot.has("core_bundles"):
		var size = snapshot.get("core_size", 3)
		if size not in [3,4,5] or snapshot.core_bundles.size() != size * size:
			return false
		for age in snapshot.core_bundles:
			if not (age is float or age is int) or not is_finite(float(age)) or age < -1.0 or age > 1.0:
				return false
	if snapshot.has("emergency_loans"):
		if snapshot.emergency_loans.size() > 3:
			return false
		for loan in snapshot.emergency_loans:
			if not (loan is int or loan is float) or not is_finite(float(loan)) or loan < 0:
				return false
	if snapshot.has("equipment_models"):
		var models = snapshot.equipment_models
		if not models is Array or models.size() != 4:
			return false
		for model in models:
			if not model is int or model < 0 or model > 2:
				return false
	return true

static func read_save_history(path: String) -> Array:
	var file = FileAccess.open(path,FileAccess.READ)
	if file == null:
		return []
	var data = file.get_var()
	file.close()
	if not data is Dictionary:
		return []
	# A legacy save contains the snapshot itself. Keep it as the first entry.
	if valid_snapshot(data):
		return [data]
	if not data.get("history") is Array:
		return []
	var history := []
	for snapshot in data.history:
		if valid_snapshot(snapshot):
			history.append(snapshot)
			if history.size() >= SAVE_HISTORY_LIMIT:
				break
	return history

func make_snapshot() -> Dictionary:
	var snapshot := {"crew": crew.roster.duplicate(true), "crew_rng_state": crew_rng.state}
	for key in SAVE_FIELDS:
		snapshot[key] = get(key)
	return snapshot.duplicate(true)

func save_campaign(path := "", replace_history := false) -> bool:
	if training:
		return false
	if path.is_empty():
		path = mode_save_path(mode)
	var history := [] if replace_history else read_save_history(path)
	# Do not overwrite an unreadable history during an ordinary autosave.
	if not replace_history and history.is_empty() and FileAccess.file_exists(path):
		return false
	var snapshot = make_snapshot()
	for index in history.size():
		var previous: Dictionary = history[index].duplicate()
		previous.erase("saved_at")
		if previous == snapshot:
			if index == 0:
				return true
			history.remove_at(index)
			break
	snapshot["saved_at"] = Time.get_datetime_string_from_system()
	history.push_front(snapshot)
	if history.size() > SAVE_HISTORY_LIMIT:
		history.resize(SAVE_HISTORY_LIMIT)
	var temporary = path + ".tmp"
	var file = FileAccess.open(temporary,FileAccess.WRITE)
	if file == null:
		return false
	file.store_var({"version": 2, "history": history})
	file.flush()
	var write_error = file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(temporary)
		return false
	return DirAccess.rename_absolute(temporary,path) == OK

func load_campaign(path := "", index := 0) -> bool:
	if path.is_empty():
		path = mode_save_path(mode)
	var history = read_save_history(path)
	if index < 0 or index >= history.size():
		return false
	return load_snapshot(history[index])

func load_snapshot(snapshot: Dictionary) -> bool:
	if not valid_snapshot(snapshot):
		return false
	snapshot = snapshot.duplicate(true)
	target_cache_period = -1
	target_cache.clear()
	target_cache_conditions.clear()
	for key in SAVE_FIELDS:
		if snapshot.has(key):
			set(key,snapshot[key])
	if not snapshot.has("sales_credited_live") and phase in [Phase.RUNNING, Phase.PAUSED] and not training:
		cash += sales
	sales_credited_live = true
	if not snapshot.has("tracking_time") and ticks > 0:
		tracking_time = float(ticks) / HZ
		tracking_score = tracking_time * (accepted / requested if requested > 0 else 0.0)
	if not snapshot.has("equipment_models"):
		equipment_models = [2 if upgraded_rpv else 0, 2 if upgraded_steam else 0, 1 if efficient else 0, 2 if upgraded_grid else 0]
	else:
		if not equipment_models is Array or equipment_models.size() != 4:
			return false
		for model in equipment_models:
			if not model is int or model < 0 or model > 2:
				return false
	sync_equipment_flags()
	if not snapshot.has("core_bundles"):
		core_size = 3
		var legacy_usage = 1.0 - clampf(fuel / Campaign.CYCLE_BUDGET, 0.0, 1.0)
		core_bundles = []
		for i in 9:
			core_bundles.append(-1.0 if fuel <= 0 else legacy_usage)
		refresh_core_fuel()
	if not snapshot.has("fresh_bundles"):
		fresh_bundles = 1 if snapshot.get("ordered", false) or snapshot.get("order_ready", false) else 0
	crew.roster = snapshot.crew
	if snapshot.has("crew_rng_state"):
		crew_rng.state = snapshot.crew_rng_state
	if phase == Phase.RUNNING:
		phase = Phase.PAUSED
	return true

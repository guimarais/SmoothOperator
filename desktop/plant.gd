extends RefCounted

const Crew = preload("res://crew.gd")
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
# Three visual cohorts. Cycle budget is a separate, abstract endurance meter.
var batch_age := [0.0, 0.0, 0.0]
var ordered := false
var order_ready := false
var order_ticks := 0
var reload_required := false
var outage := false
var reloaded := false
var sales := 0.0
var requested := 0.0
var accepted := 0.0
var reason := ""
var cash := float(Campaign.STARTING_CASH)
var burned := 0.0
var bonus := 0
var manager_reward := 0.0
var planned_manager_rate := 0.0
var unlocked := false
var installed_this_stop := false
var follower := false
var linked := false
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

func can_install_model(family: int, model: int) -> bool:
	if family < 0 or family >= MODEL_KEYS.size() or model < 0 or model >= MODEL_NAMES.size():
		return false
	if equipment_models[family] == model or cash < MODEL_PRICES[family][model]:
		return false
	if family == 2:
		return phase == Phase.HANDOVER and unlocked and not installed_this_stop
	return at_report() and outage

func install_model(family: int, model: int) -> void:
	if not can_install_model(family, model):
		return
	cash -= MODEL_PRICES[family][model]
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
var export_setting := 100
var repair_ticks := 0
var fault_ticks := 0
var crew_orders := {}
var crew_grid_target := -1
var crew_rng := RandomNumberGenerator.new()

# Events remain in the shift state so pauses and saved games preserve progress.
const CHALLENGE_TYPES = ["timing", "pattern", "diagnosis"]
const CHALLENGE_ROLES = ["Operator", "Turbineer", "Electrician"]
const CHALLENGE_DURATION = 20 * HZ
var challenges := []
var challenge_results := []
var challenge_effects := []

func spawn_challenge(kind: int) -> void:
	if kind < 0 or kind >= CHALLENGE_TYPES.size():
		return
	challenges.append({"kind": kind, "age": 0, "step": 0, "response_due": -1})

func resolve_challenge(index: int, outcome: String) -> void:
	if index < 0 or index >= challenges.size() or outcome not in ["Perfect", "Successful", "Failed"]:
		return
	var event = challenges[index]
	challenge_results.append({"kind": event.kind, "outcome": outcome, "tick": ticks})
	if outcome != "Successful":
		challenge_effects.append({"remaining": 15 * HZ, "factor": 0.03 if outcome == "Perfect" else -0.05})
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

func update_challenges() -> void:
	if training:
		return
	var times = [35 * HZ, (75 if shift >= 7 else 110) * HZ]
	for slot in times.size():
		if ticks == times[slot]:
			spawn_challenge((shift - 1 + slot) % CHALLENGE_TYPES.size())
	# Later shifts add an overlapping event.
	if shift >= 7 and ticks == 80 * HZ:
		spawn_challenge((shift + 1) % CHALLENGE_TYPES.size())
	for index in range(challenges.size() - 1, -1, -1):
		var event = challenges[index]
		event.age += 1
		var role = CHALLENGE_ROLES[event.kind]
		if crew.autonomous(role):
			if event.get("response_due", -1) < 0:
				event.response_due = event.age + response_ticks(role) - 1
			if event.age >= event.response_due:
				var rank = crew.roster[role].rank
				var roll = (shift * 17 + event.kind * 31 + int(ticks / HZ)) % 10
				resolve_challenge(index, "Successful" if roll < [5, 7, 9][rank] else "Failed")
				continue
		else:
			event.response_due = -1
		if event.age >= CHALLENGE_DURATION:
			resolve_challenge(index, "Failed")

func response_ticks(role: String) -> int:
	return maxi(1, roundi(crew.response_seconds(role, crew_rng) * HZ))

func autonomous_fuel_required() -> float:
	var expected := 0.0
	for i in range(period(), profile().size()):
		var remaining_ticks = mini(INTERVAL, (i+1)*INTERVAL-ticks)
		var setting = mini(100, profile()[i] + 5)
		expected += minf(setting,thermal_capacity()) * remaining_ticks / HZ / 1000.0
	return expected * burn_multiplier()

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
	if at_report() and cash >= Crew.HIRE_PRICE and crew.hire(role):
		cash -= Crew.HIRE_PRICE

func promote(role: String):
	if at_report() and crew.can_promote(role):
		var price = Crew.PROMOTION_PRICE[crew.roster[role].rank]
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
	if role == "Turbineer" and enabled:
		linked = false

func delegated(key: String) -> bool:
	return not training and crew.autonomous(CONTROL_ROLES[key])

func start_repair():
	if fault and repair_ticks == 0:
		repair_ticks = maxi(1, roundi(3.0 * HZ * (1.0 - crew.assist("Maintenance"))))

func update_crew():
	if training:
		return
	var demand = target()
	if demand != crew_grid_target:
		crew_grid_target = demand
		if not crew.available("Manager"):
			dispatch_target = demand
	var desired = demand if crew.autonomous("Manager") else dispatch_target
	for role in Crew.ROLES:
		if not crew.autonomous(role):
			crew_orders.erase(role)
			continue
		var command_target = desired
		if role == "Maintenance":
			if not fault or repair_ticks > 0:
				crew_orders.erase(role)
				continue
			command_target = 1
		elif role == "Manager":
			command_target = demand
		var order = crew_orders.get(role, {})
		if order.is_empty():
			order = {"target": command_target, "due": ticks + response_ticks(role)}
			crew_orders[role] = order
		elif order.target != command_target:
			order.target = command_target
			if order.due < 0:
				order.due = ticks + response_ticks(role)
		if order.due < 0 or ticks < order.due:
			continue
		order.due = -1
		if role == "Manager":
			dispatch_target = order.target
			continue
		if role == "Maintenance":
			repair_ticks = maxi(1, roundi(3.0 * HZ * (1.0 - 0.5 * crew.proficiency(role))))
			continue
		var aim = roundi(order.target * crew.adjustment_accuracy(role, crew_rng))
		match role:
			"Operator": rods = mini(100, aim + 5)
			"Turbineer": load = mini(100, aim)
			"AuxOp": flow = mini(100, maxi(aim + 22, roundi(power) + 20))
			"Electrician": export_setting = mini(100, aim + 2)
	if linked:
		load = rods


func _init():
	remember_plant()

func remember_plant():
	for key in ["rods","flow","load","power","output","gross","pump_draw","heat","pressure","fault"]:
		starting_state[key] = get(key)

func start_training():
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
	return at_report() and outage and not equipment_owned(key) and cash >= Campaign.EQUIPMENT_PRICE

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
	return maxi(0, flow - (45 if fault else 0))

func coverage() -> float:
	return 100.0 * accepted / requested if requested > 0 else 0.0

func at_report() -> bool:
	return not training and phase in [Phase.HANDOVER, Phase.TRIPPED, Phase.EMPTY]

func upkeep() -> float:
	return Campaign.UPKEEP * float(ticks) / DURATION

func profit() -> float:
	return sales + bonus + manager_reward - upkeep() - burned * Campaign.FUEL_PRICE - wages - outage_wages

func burn_multiplier() -> float:
	return (0.8 if efficient else 1.0) * (0.92 if equipment_models[0] == 1 else 1.0) * (1.0 - crew.assist("Turbineer"))

func estimated_shifts() -> float:
	# Forecast consumption at the suggested rod settings for this contract.
	var expected := 0.0
	for demand in profile():
		expected += (demand + 5) * Campaign.INTERVAL / 1000.0
	return fuel / (expected * burn_multiplier())

func settle(result: Phase) -> void:
	if phase != Phase.RUNNING:
		return
	phase = result
	if training:
		return
	if phase == Phase.HANDOVER and output > 0 and accepted >= requested * 0.9 and requested > 0:
		bonus = Campaign.BONUS
	wages = crew.payroll()
	manager_reward = maxf(0.0, profit()) * planned_manager_rate
	cash += sales + bonus + manager_reward - upkeep() - wages
	if phase == Phase.HANDOVER:
		crew.complete_shift()
	if phase == Phase.HANDOVER and profit() > 0:
		unlocked = true

func can_order() -> bool:
	return at_report() and not ordered and not outage and cash >= Campaign.RELOAD_PRICE

func order_fuel() -> void:
	if can_order():
		cash -= Campaign.RELOAD_PRICE
		ordered = true
		order_ticks = 0

func open_outage() -> void:
	if at_report() and not outage:
		outage = true
		outage_wages = crew.payroll()
		cash -= outage_wages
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
	return outage and not reloaded and (reload_required or estimated_shifts() <= 1.01) and (order_ready or cash >= Campaign.EMERGENCY_PRICE or reload_required)

func refuel() -> void:
	if not can_refuel():
		return
	if not order_ready:
		cash -= Campaign.EMERGENCY_PRICE
	else:
		ordered = false
		order_ready = false
		order_ticks = 0
	var oldest = batch_age.find(batch_age.max())
	batch_age[oldest] = 0.0
	fuel = Campaign.CYCLE_BUDGET
	reload_required = false
	reloaded = true

func can_upgrade() -> bool:
	return phase == Phase.HANDOVER and unlocked and not installed_this_stop and cash >= Campaign.UPGRADE_PRICE

func buy_follower() -> void:
	if can_upgrade() and not follower:
		cash -= Campaign.UPGRADE_PRICE
		installed_this_stop = true
		follower = true
		linked = not crew.autonomous("Turbineer")
		if linked:
			load = rods

func buy_efficiency() -> void:
	if can_upgrade() and not efficient:
		install_model(2, 1)

func set_link(enabled: bool) -> void:
	linked = enabled and follower and not crew.autonomous("Turbineer")
	if linked:
		load = rods

func adjust_dispatch(value: int) -> void:
	if not training and phase in [Phase.READY,Phase.RUNNING] and not crew.autonomous("Manager"):
		dispatch_target = clampi(value,0,100)
		crew_grid_target = target()

func adjust_export(value: int) -> void:
	if phase in [Phase.READY,Phase.RUNNING] and not crew.autonomous("Electrician"):
		export_setting = clampi(value,0,100)

func adjust(key: String, value: int) -> void:
	if phase not in [Phase.READY, Phase.RUNNING] or (linked and key == "load") or delegated(key):
		return
	set(key, clampi(value,0,100))
	if linked:
		load = rods

func toggle() -> void:
	if at_report():
		if reload_required:
			return
		if outage:
			for key in starting_state:
				set(key, starting_state[key])
			if phase == Phase.HANDOVER:
				shift += 1
			outage = false
			reloaded = false
			reason = ""
		elif phase != Phase.HANDOVER:
			for key in starting_state:
				set(key, starting_state[key])
			if linked:
				load = rods
			reason = ""
		else:
			shift += 1
			remember_plant()
		if linked:
			load = rods
		installed_this_stop = false
		ticks = 0
		sales = 0
		burned = 0
		bonus = 0
		manager_reward = 0.0
		planned_manager_rate = 0.0
		wages = 0
		outage_wages = 0
		repair_ticks = 0
		fault_ticks = 0
		dispatch_target = profile()[0]
		crew_orders.clear()
		crew_grid_target = -1
		challenges.clear()
		challenge_results.clear()
		challenge_effects.clear()
		requested = 0
		accepted = 0
		phase = Phase.READY
	elif phase in [Phase.READY, Phase.PAUSED]:
		if phase == Phase.READY:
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
				fault_ticks = 0
	var supply := actual_flow()
	power += (minf(rods, thermal_capacity()) - power) / (3.0 * HZ * (1.0 - crew.assist("Operator")))
	var excess := maxf(power - supply, 0)
	var unused := maxf(power - load, 0)
	var draw := supply * 0.05 * (1.0 - crew.assist("AuxOp"))
	var generation := minf(load + draw, minf(steam_capacity(), minf(power, supply + 20)))
	if equipment_models[2] == 2:
		generation = minf(load + draw, generation * 1.05)
	gross += (generation - gross) / (1.5 * HZ)
	pump_draw = minf(draw, gross)
	var loss := gross * (0.01 if equipment_models[3] == 1 else 0.02) * (1.0 - crew.assist("Electrician"))
	output = maxf(0, minf(minf(export_capacity(), export_setting), gross - pump_draw - loss))
	var challenge_factor := 1.0
	for index in range(challenge_effects.size() - 1, -1, -1):
		var effect = challenge_effects[index]
		challenge_factor += effect.factor
		effect.remaining -= 1
		if effect.remaining <= 0:
			challenge_effects.remove_at(index)
	output = minf(minf(export_capacity(), export_setting), maxf(0.0, output * challenge_factor))
	var heat_goal := 20 + power * (0.46 if upgraded_steam or equipment_models[1] == 1 else 0.54) + excess * 1.12 * (1.0 - crew.assist("AuxOp")) + unused * 0.42
	heat += (heat_goal - heat) / (6.0 * HZ)
	pressure += (17 + heat * 0.63 + unused * 0.66 - pressure) / (4.0 * HZ)
	var delivered := minf(output, target()) / HZ
	accepted += delivered
	requested += float(target()) / HZ
	sales += delivered * 0.1
	var used := minf(fuel, power * burn_multiplier() / (1000.0 * HZ))
	fuel -= used
	burned += used
	if not training:
		for i in batch_age.size():
			batch_age[i] += used / Campaign.CYCLE_BUDGET
		if ordered and not order_ready:
			order_ticks += 1
			if order_ticks >= DURATION:
				order_ready = true
	ticks += 1
	if not training and ticks == Campaign.FAULT_SECOND * HZ:
		fault = true
	if maxf(heat, pressure) >= 95:
		trip("High core heat" if heat >= 95 else "High pressure")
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
		reload_required = estimated_shifts() < 0.95
		settle(Phase.HANDOVER)

const SAVE_PATH = "user://coastal-station-v1.save"
const FREE_PLAY_SAVE_PATH = "user://free-play-v1.save"
const MODES = ["campaign", "free-play"]
const SCENARIOS = ["starter", "established", "fleet"]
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
	"fuel","batch_age","ordered","order_ready","order_ticks","reload_required","outage","reloaded",
	"sales","requested","accepted","reason","cash","burned","bonus","manager_reward","planned_manager_rate","unlocked","installed_this_stop",
	"follower","linked","efficient","upgraded_rpv","upgraded_steam","upgraded_grid","equipment_models","starting_state",
	"wages","outage_wages","dispatch_target","export_setting","repair_ticks","fault_ticks","crew_orders","crew_grid_target","challenges","challenge_results","challenge_effects"
]

func save_campaign(path := "") -> bool:
	if training:
		return false
	if path.is_empty():
		path = mode_save_path(mode)
	var snapshot := {"crew": crew.roster.duplicate(true), "crew_rng_state": crew_rng.state}
	for key in SAVE_FIELDS:
		snapshot[key] = get(key)
	var temporary = path + ".tmp"
	var file = FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return false
	file.store_var(snapshot)
	file.close()
	return DirAccess.rename_absolute(temporary,path) == OK

func load_campaign(path := "") -> bool:
	if path.is_empty():
		path = mode_save_path(mode)
	var file = FileAccess.open(path,FileAccess.READ)
	if file == null:
		return false
	var snapshot = file.get_var()
	if not snapshot is Dictionary or not snapshot.get("crew") is Dictionary:
		return false
	for key in SAVE_FIELDS:
		if snapshot.has(key):
			set(key,snapshot[key])
	if not snapshot.has("equipment_models"):
		equipment_models = [2 if upgraded_rpv else 0, 2 if upgraded_steam else 0, 1 if efficient else 0, 2 if upgraded_grid else 0]
	else:
		if not equipment_models is Array or equipment_models.size() != 4:
			return false
		for model in equipment_models:
			if not model is int or model < 0 or model > 2:
				return false
	sync_equipment_flags()
	crew.roster = snapshot.crew
	if snapshot.has("crew_rng_state"):
		crew_rng.state = snapshot.crew_rng_state
	if phase == Phase.RUNNING:
		phase = Phase.PAUSED
	return true

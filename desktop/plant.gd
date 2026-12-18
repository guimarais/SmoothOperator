extends RefCounted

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
var unlocked := false
var installed_this_stop := false
var follower := false
var linked := false
var efficient := false
var upgraded_rpv := false
var upgraded_steam := false
var upgraded_grid := false
var starting_state := {}
var training := false
var cooling := false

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
		cash -= Campaign.EQUIPMENT_PRICE
		set(key, true)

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
	return sales + bonus - upkeep() - burned * Campaign.FUEL_PRICE

func burn_multiplier() -> float:
	return 0.8 if efficient else 1.0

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
	cash += sales + bonus - upkeep()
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
		linked = true
		load = rods

func buy_efficiency() -> void:
	if can_upgrade() and not efficient:
		cash -= Campaign.UPGRADE_PRICE
		installed_this_stop = true
		efficient = true

func set_link(enabled: bool) -> void:
	linked = enabled and follower
	if linked:
		load = rods

func adjust(key: String, value: int) -> void:
	if phase not in [Phase.READY, Phase.RUNNING] or (linked and key == "load"):
		return
	set(key, value)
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
		requested = 0
		accepted = 0
		phase = Phase.READY
	elif phase in [Phase.READY, Phase.PAUSED]:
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
	var supply := actual_flow()
	power += (minf(rods, thermal_capacity()) - power) / (3.0 * HZ)
	var excess := maxf(power - supply, 0)
	var unused := maxf(power - load, 0)
	var draw := supply * 0.05
	var generation := minf(load + draw, minf(steam_capacity(), minf(power, supply + 20)))
	gross += (generation - gross) / (1.5 * HZ)
	pump_draw = minf(draw, gross)
	output = minf(export_capacity(), gross - pump_draw)
	var heat_goal := 20 + power * (0.46 if upgraded_steam else 0.54) + excess * 1.12 + unused * 0.42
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

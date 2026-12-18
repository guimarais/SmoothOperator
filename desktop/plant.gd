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
var fuel := Campaign.INITIAL_FUEL
var sales := 0.0
var requested := 0.0
var accepted := 0.0
var reason := ""
var training := false
var cooling := false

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

func target() -> int:
	if training:
		return 0 if cooling else 45
	return Campaign.PROFILE[period()]

func actual_flow() -> int:
	return maxi(0, flow - (45 if fault else 0))

func coverage() -> float:
	return 100.0 * accepted / requested if requested > 0 else 0.0

func toggle() -> void:
	match phase:
		Phase.READY, Phase.PAUSED:
			phase = Phase.RUNNING
		Phase.RUNNING:
			phase = Phase.PAUSED
		Phase.HANDOVER:
			shift += 1
			ticks = 0
			sales = 0
			requested = 0
			accepted = 0
			phase = Phase.READY

func trip(cause: String) -> void:
	phase = Phase.TRIPPED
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
	power += (rods - power) / (3.0 * HZ)
	var excess := maxf(power - supply, 0)
	var unused := maxf(power - load, 0)
	var draw := supply * 0.05
	var generation := minf(load + draw, minf(power, supply + 20))
	gross += (generation - gross) / (1.5 * HZ)
	pump_draw = minf(draw, gross)
	output = gross - pump_draw
	var heat_goal := 20 + power * 0.54 + excess * 1.12 + unused * 0.42
	heat += (heat_goal - heat) / (6.0 * HZ)
	pressure += (17 + heat * 0.63 + unused * 0.66 - pressure) / (4.0 * HZ)
	var delivered := minf(output, target()) / HZ
	accepted += delivered
	requested += float(target()) / HZ
	sales += delivered * 0.1
	fuel = maxf(0, fuel - power / (1000.0 * HZ))
	ticks += 1
	if not training and ticks == Campaign.FAULT_SECOND * HZ:
		fault = true
	if maxf(heat, pressure) >= 95:
		trip("High core heat" if heat >= 95 else "High pressure")
	elif fuel <= 0:
		trip("Fuel depleted")
		phase = Phase.EMPTY
	elif training:
		if output >= 44:
			cooling = true
		if cooling and rods == 0 and load == 0 and power < 1 and heat < 32:
			phase = Phase.HANDOVER
	elif ticks == DURATION:
		phase = Phase.HANDOVER
		if coverage() >= 90:
			sales += 100

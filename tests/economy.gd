extends SceneTree

const Plant = preload("res://plant.gd")

func run_shift(p):
	p.toggle()
	p.event_schedule.clear()
	for i in Plant.DURATION:
		var goal = p.operating_targets()
		p.adjust("rods", goal.rods)
		p.adjust("flow", goal.flow)
		p.adjust("load", goal.load)
		if p.fault:
			p.fault = false
		p.tick()
	assert(p.phase == Plant.Phase.HANDOVER)
	assert(p.sales <= 6.0 * Plant.DURATION / Plant.HZ + 0.00001)

func _initialize():
	for amount in [89.99,90.0]:
		var threshold = Plant.new()
		threshold.toggle()
		threshold.requested = 100
		threshold.accepted = amount
		threshold.ticks = Plant.DURATION
		threshold.settle(Plant.Phase.HANDOVER)
		assert((threshold.bonus > 0) == (amount >= 90))

	var live = Plant.new()
	live.toggle()
	live.event_schedule.clear()
	var initial = live.cash
	for i in 300:
		live.tick()
	assert(live.sales > 0 and is_equal_approx(live.cash, initial + live.sales))
	var saved = live.make_snapshot()
	var resumed = Plant.new()
	assert(resumed.load_snapshot(saved))
	assert(is_equal_approx(resumed.cash, live.cash))
	var legacy = saved.duplicate(true)
	legacy.erase("sales_credited_live")
	legacy.cash -= legacy.sales
	var migrated = Plant.new()
	assert(migrated.load_snapshot(legacy))
	assert(is_equal_approx(migrated.cash, live.cash))

	var manual = Plant.new()
	var eco = Plant.new()
	var recovery = Plant.new()
	for p in [manual,eco,recovery]:
		run_shift(p)
		assert(is_equal_approx(p.cash, p.Campaign.STARTING_CASH + p.sales + p.bonus - p.upkeep()))
		var cash = p.cash
		p.order_fuel()
		assert(p.fresh_bundles == 1)
		assert(p.cash == cash - p.Campaign.RELOAD_PRICE)
		p.settle(Plant.Phase.HANDOVER)
		assert(p.cash == cash - p.Campaign.RELOAD_PRICE)

	var before = eco.cash
	eco.install_model(2, 1)
	eco.install_model(2, 1)
	assert(eco.cash == before - eco.installation_price(2, 1))
	for p in [manual,eco,recovery]:
		p.toggle()
		run_shift(p)
		print("Sales %.2f, fuel %.3f, profit %.2f" % [p.sales,p.burned,p.profit()])
	assert(is_equal_approx(eco.burned,manual.burned * 0.8))
	assert(is_equal_approx(eco.sales,manual.sales))
	recovery.toggle()
	recovery.adjust("load",30)
	recovery.adjust("rods",60)
	assert(recovery.load == 30)
	recovery.toggle()
	for i in 300:
		recovery.tick()
	var balance = recovery.cash
	var remaining = recovery.fuel
	recovery.trip("SCRAM")
	assert(covered_trip(recovery,balance))
	recovery.toggle()
	assert(recovery.fuel == remaining)
	recovery.cash = 0
	recovery.fresh_bundles = 0
	recovery.core_bundles.fill(-1.0)
	recovery.core_bundles[0] = 0.99999
	recovery.refresh_core_fuel()
	recovery.toggle()
	recovery.adjust("rods",80)
	for i in 300:
		recovery.tick()
		if recovery.phase == Plant.Phase.EMPTY:
			break
	assert(recovery.phase == Plant.Phase.EMPTY)
	recovery.open_outage()
	assert(recovery.outage and recovery.output == 0)
	recovery.refuel()
	assert(recovery.fuel > 0 and not recovery.emergency_loans.is_empty())
	recovery.toggle()
	assert(recovery.phase == Plant.Phase.READY)
	var efficient_cycle = Plant.new()
	efficient_cycle.efficient = true
	for i in range(6):
		if i > 0:
			efficient_cycle.toggle()
		run_shift(efficient_cycle)
	assert(not efficient_cycle.reload_required and efficient_cycle.estimated_shifts() > 1)
	print("Efficiency extends fuel endurance beyond six shifts")
	print("Economy checks passed")
	quit()

func covered_trip(p, balance):
	return p.bonus == 0 and p.sales > 0 and is_equal_approx(p.cash,balance - p.upkeep())

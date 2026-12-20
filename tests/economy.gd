extends SceneTree

const Plant = preload("res://plant.gd")

func run_shift(p):
	p.toggle()
	p.event_schedule.clear()
	for i in Plant.DURATION:
		p.adjust("rods", p.target() + 5)
		p.adjust("flow", p.target() + 5)
		p.adjust("load", p.target())
		if p.fault:
			p.fault = false
		p.tick()
	assert(p.phase == Plant.Phase.HANDOVER)
	assert(p.sales <= p.requested * 0.1 + 0.00001)

func _initialize():
	for amount in [89.99,90.0]:
		var threshold = Plant.new()
		threshold.toggle()
		threshold.requested = 100
		threshold.accepted = amount
		threshold.ticks = Plant.DURATION
		threshold.settle(Plant.Phase.HANDOVER)
		assert((threshold.bonus > 0) == (amount >= 90))

	var manual = Plant.new()
	var eco = Plant.new()
	var linked = Plant.new()
	for p in [manual,eco,linked]:
		run_shift(p)
		assert(is_equal_approx(p.cash, p.Campaign.STARTING_CASH + p.sales + p.bonus - p.upkeep()))
		assert(p.can_upgrade())
		var cash = p.cash
		p.order_fuel()
		assert(p.fresh_bundles == 1)
		assert(p.cash == cash - p.Campaign.RELOAD_PRICE)
		p.settle(Plant.Phase.HANDOVER)
		assert(p.cash == cash - p.Campaign.RELOAD_PRICE)

	var before = eco.cash
	eco.buy_efficiency()
	eco.buy_efficiency()
	eco.buy_follower()
	assert(eco.cash == before - eco.Campaign.UPGRADE_PRICE and not eco.follower)
	linked.buy_follower()
	for p in [manual,eco,linked]:
		p.toggle()
		run_shift(p)
		print("Sales %.2f, fuel %.3f, profit %.2f" % [p.sales,p.burned,p.profit()])
	assert(is_equal_approx(eco.burned,manual.burned * 0.8))
	assert(is_equal_approx(eco.sales,manual.sales))
	assert(linked.load == linked.rods)
	linked.toggle()
	linked.set_link(false)
	linked.adjust("load",30)
	linked.adjust("rods",60)
	assert(linked.load == 30)
	linked.set_link(true)
	assert(linked.load == 60)
	linked.toggle()
	for i in 300:
		linked.tick()
	var balance = linked.cash
	var remaining = linked.fuel
	linked.trip("SCRAM")
	assert(covered_trip(linked,balance))
	linked.toggle()
	assert(linked.fuel == remaining and linked.follower)
	linked.cash = 0
	linked.fresh_bundles = 0
	linked.fuel = 0.0001
	linked.toggle()
	linked.tick()
	assert(linked.phase == Plant.Phase.EMPTY)
	linked.open_outage()
	assert(linked.outage and linked.output == 0)
	linked.refuel()
	assert(linked.fuel > 0 and linked.cash < 0)
	linked.toggle()
	assert(linked.phase == Plant.Phase.READY)
	var cycle = Plant.new()
	for i in range(6):
		if i > 0:
			cycle.toggle()
		run_shift(cycle)
		if i == 3:
			cycle.order_fuel()
		print("Shift ", i+1, " remaining ", cycle.estimated_shifts())
	assert(cycle.reload_required and cycle.fresh_bundles == 1)
	cycle.toggle()
	assert(cycle.at_report())
	cycle.open_outage()
	var balance_before = cycle.cash
	var oldest = cycle.batch_age.duplicate()
	cycle.refuel()
	assert(cycle.cash == balance_before and cycle.fuel == cycle.Campaign.CYCLE_BUDGET)
	assert(cycle.fresh_bundles == 0 and cycle.spent_bundles == 1)
	assert(cycle.batch_age[0] == 0 and cycle.batch_age[1] == oldest[1] and cycle.batch_age[2] == oldest[2])
	cycle.refuel()
	assert(cycle.cash == balance_before)
	cycle.toggle()
	assert(cycle.phase == Plant.Phase.READY)
	var before_storage = cycle.cash
	run_shift(cycle)
	assert(cycle.storage_expense == 10 and is_equal_approx(cycle.cash, before_storage + cycle.sales + cycle.bonus - cycle.upkeep() - 10))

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
	return p.bonus == 0 and p.sales > 0 and is_equal_approx(p.cash,balance + p.sales - p.upkeep())

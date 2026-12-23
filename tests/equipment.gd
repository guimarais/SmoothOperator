extends SceneTree

const Plant = preload("res://plant.gd")

func at_steady_state(upgrades: Array, rods: int, flow: int, load: int):
	var p = Plant.new()
	p.shift = 7
	p.phase = Plant.Phase.HANDOVER
	p.unlocked = true
	p.cash = 10000
	p.open_outage()
	for key in upgrades:
		var old_cash = p.cash
		p.install_equipment(key)
		p.install_equipment(key)
		assert(p.cash == old_cash - p.Campaign.EQUIPMENT_PRICE)
	p.toggle()
	p.toggle()
	p.event_schedule.clear()
	p.training = true
	p.adjust("rods",rods)
	p.adjust("flow",flow)
	p.adjust("load",load)
	for i in range(50 * Plant.HZ):
		p.tick()
	assert(p.phase == Plant.Phase.RUNNING)
	return p

func _initialize():
	var base = at_steady_state([],100,100,100)
	var vessel = at_steady_state(["upgraded_rpv"],100,100,100)
	var exchanger = at_steady_state(["upgraded_rpv","upgraded_steam"],100,100,100)
	var grid = at_steady_state(["upgraded_rpv","upgraded_steam","upgraded_grid"],100,100,100)
	assert(vessel.power > base.power)
	assert(exchanger.gross > vessel.gross)
	assert(exchanger.heat < vessel.heat)
	assert(grid.output > exchanger.output)
	print("Thermal: %.1f -> %.1f; gross: %.1f -> %.1f; net: %.1f -> %.1f" % [base.power,vessel.power,vessel.gross,exchanger.gross,exchanger.output,grid.output])
	var lower_flow = at_steady_state([],65,65,65)
	var higher_flow = at_steady_state([],65,100,65)
	assert(higher_flow.output < lower_flow.output)
	print("Higher pumping reduces net output")
	var p = Plant.new()
	p.cash = 1000
	p.install_equipment("upgraded_rpv")
	assert(not p.upgraded_rpv)
	p.phase = Plant.Phase.HANDOVER
	p.open_outage()
	p.cash = 0
	p.install_equipment("upgraded_rpv")
	assert(not p.upgraded_rpv)
	for order in [
		["upgraded_rpv","upgraded_steam","upgraded_grid"],
		["upgraded_grid","upgraded_steam","upgraded_rpv"]
	]:
		var fleet_test = Plant.new()
		fleet_test.shift = 7
		fleet_test.cash = 3000
		fleet_test.unlocked = true
		var results = []
		for key in order:
			fleet_test.phase = Plant.Phase.HANDOVER
			fleet_test.open_outage()
			fleet_test.install_equipment(key)
			fleet_test.toggle()
			fleet_test.toggle()
			fleet_test.event_schedule.clear()
			for i in Plant.DURATION:
				var goal = fleet_test.operating_targets()
				fleet_test.adjust("rods",goal.rods)
				fleet_test.adjust("flow",goal.flow)
				fleet_test.adjust("load",goal.load)
				if fleet_test.fault:
					fleet_test.fault = false
				fleet_test.tick()
			assert(fleet_test.phase == Plant.Phase.HANDOVER)
			results.append(fleet_test.coverage())
		assert(results[-1] > results[0])
		print(order, " coverage ", results)
	print("Equipment tests passed")
	quit()

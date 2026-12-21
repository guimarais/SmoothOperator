extends SceneTree

const Plant = preload("res://plant.gd")
const Crew = preload("res://crew.gd")

func crew_plant():
	var p = Plant.new()
	p.phase = Plant.Phase.HANDOVER
	p.unlocked = true
	p.cash = 10000
	return p

func automatic_shift(rank: int):
	var p = crew_plant()
	p.crew_rng.seed = 42
	for role in Crew.ROLES:
		p.hire(role)
		p.crew.roster[role].rank = rank
		p.set_role_auto(role,true)
	assert(p.crew.full_auto())
	p.toggle()
	p.toggle()
	for i in Plant.DURATION:
		p.tick()
	assert(p.phase == Plant.Phase.HANDOVER)
	return p

func _initialize():
	var p = crew_plant()
	p.hire("Turbineer")
	assert(p.crew.roster.Turbineer.rank == 0)
	assert(is_equal_approx(p.crew.assist("Turbineer"),0.05))
	p.hire("Turbineer")
	assert(p.cash == 10000 - Crew.HIRE_PRICE)
	p.promote("Turbineer")
	assert(p.crew.roster.Turbineer.training == 0)
	for i in 3:
		p.crew.complete_shift()
	p.promote("Turbineer")
	assert(p.crew.roster.Turbineer.training == 1 and not p.crew.available("Turbineer"))
	assert(p.crew.payroll() == 20)
	p.crew.complete_shift()
	assert(p.crew.roster.Turbineer.rank == 1)
	for i in 6:
		p.crew.complete_shift()
	p.promote("Turbineer")
	assert(p.crew.roster.Turbineer.training == 2)
	p.crew.complete_shift()
	assert(p.crew.roster.Turbineer.rank == 1)
	p.crew.complete_shift()
	assert(p.crew.roster.Turbineer.rank == 2)
	assert(is_equal_approx(p.crew.assist("Turbineer"),0.20))
	var other = Crew.new()
	assert(p.crew.transfer_to("Turbineer",other))
	for multiplier in [0.7,0.8,0.9,1.0]:
		assert(is_equal_approx(other.proficiency("Turbineer"),multiplier))
		assert(is_equal_approx(other.assist("Turbineer"),0.2*multiplier))
		other.complete_shift()
	p.hire("Operator")
	p.set_role_auto("Operator",true)
	p.toggle()
	p.toggle()
	p.adjust("rods",80)
	assert(p.rods != 80)
	p.set_role_auto("Operator",false)
	p.adjust("rods",80)
	assert(p.rods == 80)
	p.trip("Test")
	assert(p.wages == 20)
	var balance = p.cash
	p.settle(Plant.Phase.TRIPPED)
	assert(p.cash == balance)
	p.open_outage()
	assert(p.outage_wages == 20 and p.cash == balance-20-p.outage_fee)
	p.open_outage()
	assert(p.cash == balance-20-p.outage_fee)
	var path = "user://personnel-test.save"
	assert(p.save_campaign(path))
	var loaded = Plant.new()
	assert(loaded.load_campaign(path))
	assert(loaded.cash == p.cash and loaded.crew.roster == p.crew.roster and loaded.outage)
	DirAccess.remove_absolute(path)
	var assisted = crew_plant()
	for role in Crew.ROLES:
		assisted.hire(role)
		assisted.crew.roster[role].rank = 2
	var manual = Plant.new()
	for q in [assisted,manual]:
		if q.at_report():
			q.toggle()
		q.toggle()
		q.adjust("rods",80)
		q.adjust("flow",70)
		q.adjust("load",70)
		for i in 200:
			q.tick()
		assert(q.phase == Plant.Phase.RUNNING)
	assert(assisted.power > manual.power)
	assert(assisted.pump_draw < manual.pump_draw)
	assert(assisted.burn_multiplier() < manual.burn_multiplier())
	assisted.fault = true
	manual.fault = true
	assisted.start_repair()
	manual.start_repair()
	assert(assisted.repair_ticks < manual.repair_ticks)
	assisted.requested = 100
	assisted.accepted = 100
	assisted.settle(Plant.Phase.HANDOVER)
	assert(assisted.bonus == Plant.Campaign.BONUS)
	var apprentice = automatic_shift(0)
	var master = automatic_shift(2)
	print("Autonomous delivery %.2f%% (Apprentice) vs %.2f%% (Master)" % [apprentice.coverage(),master.coverage()])
	assert(master.coverage() > apprentice.coverage())
	assert(apprentice.wages == 120 and master.wages == 390)
	print("Personnel checks passed")
	quit()

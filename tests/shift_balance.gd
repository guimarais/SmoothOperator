extends SceneTree
const Plant = preload("res://plant.gd")
func run_shift(number, auto):
	var p = Plant.new()
	p.shift = number
	p.cash = 10000
	if auto:
		for role in p.Crew.ROLES:
			p.crew.hire(role)
			p.crew.roster[role].rank = 2
			p.crew.set_auto(role, true)
		p.crew_rng.seed = number
	p.toggle()
	p.event_schedule = [{"tick": 35 * p.HZ, "kind": 3}, {"tick": 110 * p.HZ, "kind": 4}]
	if number >= 7:
		p.event_schedule.append({"tick": 140 * p.HZ, "kind": 3})
	for t in Plant.DURATION:
		if not auto:
			var goal = p.operating_targets()
			p.adjust("rods", goal.rods)
			p.adjust("flow", goal.flow)
			p.adjust("load", goal.load)
			if p.fault and p.repair_ticks == 0:
				p.start_repair()
			for j in range(p.challenges.size()-1,-1,-1):
				var event = p.challenges[j]
				if event.kind == 0 and event.age % (2*Plant.HZ) == Plant.HZ:
					p.challenge_action(j,1)
				elif event.kind == 1:
					for choice in [0,2,1]:
						p.challenge_action(j,choice)
				elif event.kind in [2,3]:
					p.challenge_action(j,1)
				elif event.kind == 4:
					p.adjust_balance(j, 50.0-event.dial)
		p.tick()
		if p.phase != Plant.Phase.RUNNING:
			break
	return [p.coverage(),p.profit(),p.phase,p.challenge_results.size(),p.sales]
func _initialize():
	for shift in [1,2,3,7,8,9]:
		var manual = run_shift(shift, false)
		var master = run_shift(shift, true)
		assert(manual[2] == Plant.Phase.HANDOVER and master[2] == Plant.Phase.HANDOVER)
		assert(manual[0] >= 80 and manual[0] > master[0])
		assert(manual[1] > master[1])
		assert(manual[3] == (3 if shift >= 7 else 2))
		print("shift ",shift," manual ",manual," master ",master)
	quit()
